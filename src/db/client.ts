import { AsyncLocalStorage } from "node:async_hooks";
import { randomUUID } from "node:crypto";
import { drizzle } from "drizzle-orm/node-postgres";
import { Pool, type PoolClient } from "pg";
import * as schema from "./schema";
import { SUPABASE_ROOT_CA } from "./supabaseCa";

/** One budget covers acquisition, queries, and both read attempts. */
export const DATABASE_OPERATION_TIMEOUT_MS = 6_000;
export const DATABASE_PREFLIGHT_TIMEOUT_MS = 1_000;
// Next can evaluate the module in several server bundles in one process. The
// context must be shared with the pool, including its original connect method.
export type DatabasePhase = "acquiring" | "active-query" | "leased" | "post-query" | "unknown";
export type DatabaseFailureCategory = "operation-timeout" | "acquisition-timeout" | "query-read-timeout" | "connection-timeout" | "connection-error" | "missing-schema" | "other";
/** Timings are cumulative per deadline/attempt, not server SQL execution time.
 * Query observations stop at callback/promise settlement or lease release.
 * Concurrent intervals are summed, so they can exceed elapsedMs. */
export type DatabaseDiagnostic = Readonly<{
  category: DatabaseFailureCategory;
  code?: string;
  phase: DatabasePhase;
  operationId?: string;
  instanceId?: string;
  elapsedMs?: number;
  acquisitionWaitMs?: number;
  queryObservationMs?: number;
  leaseMs?: number;
  acquisitions?: number;
  queryObservations?: number;
  unobservedQueries?: number;
  pendingAcquisitions?: number;
  activeQueries?: number;
  activeLeases?: number;
  waiting?: number;
  total?: number;
  idle?: number;
  startWaiting?: number;
  startTotal?: number;
  startIdle?: number;
}>;
type DatabaseContext = {
  signal: AbortSignal;
  /** Nested deadlines share observations, but retain their own cancellation. */
  metrics?: DatabaseContext;
  operationId: string;
  started: number;
  acquisitions: Map<object, number>;
  leases: Map<object, number>;
  queries: Map<object, number>;
  acquisitionWaitMs: number;
  queryObservationMs: number;
  leaseMs: number;
  acquisitionCount: number;
  hadLease: boolean;
  queryCount: number;
  unobservedQueries: number;
  startWaiting: number;
  startTotal: number;
  startIdle: number;
};
const globalForDb = globalThis as unknown as {
  sailorpathPgPool?: DatabasePool;
  sailorpathDatabaseContext?: AsyncLocalStorage<DatabaseContext>;
  sailorpathDatabaseDiagnostics?: WeakMap<object, DatabaseDiagnostic>;
  sailorpathDatabaseInstanceId?: string;
};
const readContext = globalForDb.sailorpathDatabaseContext ?? new AsyncLocalStorage<DatabaseContext>();
const diagnosticStore = globalForDb.sailorpathDatabaseDiagnostics ?? new WeakMap<object, DatabaseDiagnostic>();
const instanceId = globalForDb.sailorpathDatabaseInstanceId ?? randomUUID();
globalForDb.sailorpathDatabaseContext = readContext;
globalForDb.sailorpathDatabaseDiagnostics = diagnosticStore;
globalForDb.sailorpathDatabaseInstanceId = instanceId;

// Never invoke error getters, custom toString, or unbounded cause traversal.
function errorField(value: unknown, key: string): unknown {
  if (!value || (typeof value !== "object" && typeof value !== "function")) return undefined;
  try { return Object.getOwnPropertyDescriptor(value, key)?.value; } catch { return undefined; }
}
function errorChain(error: unknown): unknown[] {
  const chain: unknown[] = [];
  const seen = new Set<unknown>();
  for (let node = error; node != null && chain.length < 6 && !seen.has(node); node = errorField(node, "cause")) {
    seen.add(node);
    chain.push(node);
  }
  return chain;
}
const safeCodes = new Set(["DB_OPERATION_TIMEOUT", "DB_PREFLIGHT_TIMEOUT", "CONNECT_TIMEOUT", "CONNECTION_DESTROYED", "CONNECTION_CLOSED", "CONNECTION_ENDED", "ETIMEDOUT", "ECONNRESET", "ECONNREFUSED", "EPIPE", "42703", "42P01", "08000", "08001", "08003", "08006", "57P01", "53300"]);
const phases = new Set<DatabasePhase>(["acquiring", "active-query", "leased", "post-query", "unknown"]);
const categories = new Set<DatabaseFailureCategory>(["operation-timeout", "acquisition-timeout", "query-read-timeout", "connection-timeout", "connection-error", "missing-schema", "other"]);
const numericDiagnosticFields = ["elapsedMs", "acquisitionWaitMs", "queryObservationMs", "leaseMs", "acquisitions", "queryObservations", "unobservedQueries", "pendingAcquisitions", "activeQueries", "activeLeases", "waiting", "total", "idle", "startWaiting", "startTotal", "startIdle"] as const;
function sanitizeDiagnostic(value: unknown): DatabaseDiagnostic | undefined {
  const category = errorField(value, "category");
  const phase = errorField(value, "phase");
  if (!categories.has(category as DatabaseFailureCategory) || !phases.has(phase as DatabasePhase)) return undefined;
  const safe: Record<string, unknown> = { category, phase };
  const code = errorField(value, "code");
  if (typeof code === "string" && safeCodes.has(code)) safe.code = code;
  for (const field of ["operationId", "instanceId"] as const) {
    const id = errorField(value, field);
    if (typeof id === "string" && /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(id)) safe[field] = id;
  }
  for (const field of numericDiagnosticFields) {
    const number = errorField(value, field);
    if (typeof number === "number" && Number.isFinite(number) && number >= 0 && number <= Number.MAX_SAFE_INTEGER) safe[field] = number;
  }
  return Object.freeze(safe) as DatabaseDiagnostic;
}
function classifyDatabaseError(error: unknown): DatabaseDiagnostic {
  let result: DatabaseDiagnostic = { category: "other", phase: "unknown" };
  // The innermost recognized cause wins over a Drizzle SQL wrapper.
  for (const node of errorChain(error)) {
    const rawCode = errorField(node, "code");
    const code = typeof rawCode === "string" && safeCodes.has(rawCode) ? rawCode : undefined;
    const rawMessage = typeof node === "string" ? node : errorField(node, "message");
    // Drizzle's wrapper contains SQL/parameters, not a transport diagnosis.
    const message = typeof rawMessage === "string" && !/^Failed query:/i.test(rawMessage.slice(0, 32)) ? rawMessage.slice(0, 4096) : "";
    let category: DatabaseFailureCategory = "other";
    if (/\bDB_(?:OPERATION|PREFLIGHT)_TIMEOUT\b/.test(message) || code === "DB_OPERATION_TIMEOUT" || code === "DB_PREFLIGHT_TIMEOUT") category = "operation-timeout";
    else if (/timeout exceeded when trying to connect/i.test(message)) category = "acquisition-timeout";
    else if (/query read timeout/i.test(message)) category = "query-read-timeout";
    else if (/connection timeout|\bCONNECT_TIMEOUT\b/i.test(message) || code === "CONNECT_TIMEOUT") category = "connection-timeout";
    else if (code === "42703" || code === "42P01") category = "missing-schema";
    else if (code || isRetryableDatabaseConnectionError(message)) category = "connection-error";
    if (category !== "other") result = { category, phase: "unknown", ...(code ? { code } : {}) };
  }
  return result;
}
/** Safe to forward to wrappers/logs. Returns only an allowlisted, bounded snapshot;
 * never includes a cause, stack, message, SQL, URL, or caller metadata. */
export function extractDatabaseDiagnostic(error: unknown): DatabaseDiagnostic {
  const chain = errorChain(error);
  for (const node of chain) {
    const stored = node && (typeof node === "object" || typeof node === "function") ? diagnosticStore.get(node) : undefined;
    const diagnostic = sanitizeDiagnostic(stored ?? errorField(node, "databaseDiagnostic"));
    if (diagnostic) return diagnostic;
  }
  const classification = classifyDatabaseError(error);
  for (const node of chain) {
    const phase = errorField(node, "databasePhase");
    if (phases.has(phase as DatabasePhase)) return { ...classification, phase: phase as DatabasePhase };
  }
  return classification;
}
function currentPhase(context: DatabaseContext): DatabasePhase {
  if (context.queries.size) return "active-query";
  if (context.leases.size) return "leased";
  if (context.acquisitions.size) return "acquiring";
  return context.hadLease ? "post-query" : "unknown";
}
function elapsed(started: number): number { return Math.max(0, Date.now() - started); }
function intervalTotal(completed: number, active: Map<object, number>): number {
  let total = completed;
  for (const started of active.values()) total += elapsed(started);
  return total;
}
function rememberDiagnostic(error: unknown, context: DatabaseContext): void {
  if (!error || (typeof error !== "object" && typeof error !== "function")) return;
  context = context.metrics ?? context;
  // A later Drizzle wrapper/release must not replace the failure-time phase.
  for (const node of errorChain(error)) {
    const previous = node && (typeof node === "object" || typeof node === "function") ? diagnosticStore.get(node) : undefined;
    if (previous) { diagnosticStore.set(error, previous); return; }
  }
  const diagnostic = Object.freeze({
    ...classifyDatabaseError(error), phase: currentPhase(context),
    operationId: context.operationId, instanceId, elapsedMs: elapsed(context.started),
    acquisitionWaitMs: intervalTotal(context.acquisitionWaitMs, context.acquisitions),
    queryObservationMs: intervalTotal(context.queryObservationMs, context.queries),
    leaseMs: intervalTotal(context.leaseMs, context.leases),
    acquisitions: context.acquisitionCount, queryObservations: context.queryCount,
    unobservedQueries: context.unobservedQueries,
    pendingAcquisitions: context.acquisitions.size, activeQueries: context.queries.size, activeLeases: context.leases.size,
    waiting: databasePool.waitingCount, total: databasePool.totalCount, idle: databasePool.idleCount,
    startWaiting: context.startWaiting, startTotal: context.startTotal, startIdle: context.startIdle,
  });
  if (!diagnosticStore.has(error)) diagnosticStore.set(error, diagnostic);
  // Legacy compatibility only; diagnostics do not depend on extensible errors.
  try { if (errorField(error, "databasePhase") === undefined) Object.defineProperty(error, "databasePhase", { value: diagnostic.phase, configurable: true }); } catch { /* frozen/revoked errors */ }
}

function cleanUrl(raw: string): string {
  let url = raw.trim();
  // Strip wrapping quotes / accidental whitespace from Vercel paste
  if (
    (url.startsWith('"') && url.endsWith('"')) ||
    (url.startsWith("'") && url.endsWith("'"))
  ) {
    url = url.slice(1, -1).trim();
  }
  // Prisma-only schemes are not valid for PostgreSQL
  if (url.startsWith("prisma+postgres://")) {
    url = "postgres://" + url.slice("prisma+postgres://".length);
  }
  if (url.startsWith("prisma+postgresql://")) {
    url = "postgresql://" + url.slice("prisma+postgresql://".length);
  }
  return url;
}

function tryParse(connectionString: string) {
  try {
    const normalized = connectionString
      .replace(/^postgresql:/i, "http:")
      .replace(/^postgres:/i, "http:");
    const u = new URL(normalized);
    if (!u.hostname) return null;
    return {
      host: u.hostname,
      port: u.port || "5432",
      user: decodeURIComponent(u.username || ""),
      isPooler: u.hostname.includes("pooler.supabase.com"),
      isTransactionPort: (u.port || "5432") === "6543",
    };
  } catch {
    return null;
  }
}

/**
 * Supabase direct `db.<ref>.supabase.co` hosts are commonly IPv6-only on the
 * Free tier. Convert only that explicit direct form to the transaction pooler
 * while retaining the already-configured user and password at runtime.
 */
export function toSupabaseTransactionPooler(
  connectionString: string,
  region: string | undefined
): string | null {
  const poolerRegion = region?.trim();
  if (!poolerRegion) return null;

  try {
    const normalized = connectionString
      .replace(/^postgresql:/i, "http:")
      .replace(/^postgres:/i, "http:");
    const source = new URL(normalized);
    const match = /^db\.([a-z0-9-]+)\.supabase\.co$/i.exec(source.hostname);
    if (!match) return null;

    const projectRef = match[1];
    const sourceUser = decodeURIComponent(source.username);
    const sourcePassword = decodeURIComponent(source.password);
    if (!sourceUser || !sourcePassword) return null;

    const poolerUser = sourceUser.includes(".")
      ? sourceUser
      : `${sourceUser}.${projectRef}`;
    const databaseName = source.pathname || "/postgres";
    const params = new URLSearchParams(source.search);
    params.set("sslmode", "require");

    return `postgresql://${encodeURIComponent(poolerUser)}:${encodeURIComponent(sourcePassword)}@aws-0-${poolerRegion}.pooler.supabase.com:6543${databaseName}?${params.toString()}`;
  } catch {
    return null;
  }
}

export function describeDatabaseUrl(connectionString: string) {
  return (
    tryParse(connectionString) || {
      host: null as string | null,
      port: null as string | null,
      user: null as string | null,
      isPooler: false,
      isTransactionPort: false,
    }
  );
}

/**
 * Resolve a PostgreSQL-compatible connection string.
 * Tries DATABASE_URL first, then Supabase/Vercel integration vars.
 */
export function resolveConnectionString(): string | null {
  const candidates = [
    process.env.DATABASE_URL,
    process.env.POSTGRES_URL,
    process.env.POSTGRES_PRISMA_URL,
    process.env.POSTGRES_URL_NON_POOLING,
  ];

  for (const raw of candidates) {
    if (!raw?.trim()) continue;
    // Skip redacted placeholders if any tool wrote them
    if (raw.includes("[SENSITIVE]") || raw.includes("YOUR_PASSWORD")) continue;
    const cleaned = cleanUrl(raw);
    if (!cleaned.startsWith("postgres")) continue;
    const poolerConnection = toSupabaseTransactionPooler(
      cleaned,
      process.env.SUPABASE_POOLER_REGION
    );
    if (poolerConnection) return poolerConnection;
    if (tryParse(cleaned)) return cleaned;
    // Password may have unencoded special chars — attempt rebuild from pieces
  }

  const user = process.env.POSTGRES_USER?.trim();
  const pass = process.env.POSTGRES_PASSWORD;
  const host = process.env.POSTGRES_HOST?.trim();
  if (user && pass != null && pass !== "" && host) {
    // Prefer session pooler host if they only set direct db.* host
    // (caller can still set DATABASE_URL to transaction pooler).
    const encUser = encodeURIComponent(user);
    const encPass = encodeURIComponent(pass);
    const rebuilt = `postgresql://${encUser}:${encPass}@${host}:5432/postgres`;
    const poolerConnection = toSupabaseTransactionPooler(
      rebuilt,
      process.env.SUPABASE_POOLER_REGION
    );
    if (poolerConnection) return poolerConnection;
    if (tryParse(rebuilt)) return rebuilt;
  }

  return null;
}

/** node-postgres serializes queries on each socket. postgres.js pipelining can
 * return mismatched rows or hang on Supavisor transaction mode:
 * https://supabase.com/docs/guides/database/postgres-js
 */
export function postgresPoolOptions(connectionString: string) {
  const url = new URL(connectionString);
  const isSupabase = url.hostname.endsWith(".supabase.co") || url.hostname.endsWith(".pooler.supabase.com");
  const customCertificate = ["sslrootcert", "sslcert", "sslkey"].some((key) => url.searchParams.has(key));
  const useSupabaseCa = isSupabase && !customCertificate;
  if (useSupabaseCa) {
    // pg-connection-string would replace the explicit CA options below when
    // sslmode=require is present. Keep encryption AND certificate verification.
    url.searchParams.delete("sslmode");
    url.searchParams.delete("ssl");
    url.searchParams.delete("uselibpqcompat");
  }
  return {
    connectionString: useSupabaseCa ? url.toString() : connectionString,
    max: 1,
    // Reuse warm connections across normal browsing gaps; keep the pool bounded.
    idleTimeoutMillis: 30_000,
    keepAlive: true,
    keepAliveInitialDelayMillis: 10_000,
    connectionTimeoutMillis: 2_000,
    query_timeout: 4_000,
    allowExitOnIdle: true,
    ssl: useSupabaseCa ? { ca: SUPABASE_ROOT_CA, rejectUnauthorized: true } : isSupabase ? true : undefined,
  };
}

type ConnectCallback = (
  error: Error | undefined,
  client: PoolClient | undefined,
  release: (error?: Error | boolean) => void
) => void;

/** Abort only this operation's lease, never other requests' connections.
 * A late acquisition is released without querying. Release is idempotent so
 * Drizzle's transaction finally block remains safe after cancellation.
 */
export class DatabasePool extends Pool {
  connect(): Promise<PoolClient>;
  connect(callback: ConnectCallback): void;
  connect(callback?: ConnectCallback): Promise<PoolClient> | void {
    const store = readContext.getStore();
    if (!store) {
      if (callback) return super.connect(callback);
      return super.connect();
    }
    const context = store.metrics ?? store;
    const { signal } = store;
    const pending = new Promise<PoolClient>((resolve, reject) => {
      if (signal.aborted) return reject(signal.reason);
      const acquisition = {};
      context.acquisitionCount += 1;
      context.acquisitions.set(acquisition, Date.now());
      const finishAcquisition = () => {
        const started = context.acquisitions.get(acquisition);
        if (started === undefined) return;
        context.acquisitionWaitMs += elapsed(started);
        context.acquisitions.delete(acquisition);
      };
      let leased: PoolClient | undefined;
      const onAbort = () => {
        // Snapshot before release/cleanup changes the phase and queue counts.
        rememberDiagnostic(signal.reason, context);
        finishAcquisition();
        leased?.release(true);
        reject(signal.reason);
      };
      signal.addEventListener("abort", onAbort, { once: true });
      super.connect((error, client, release) => {
        if (error || !client) {
          const failure = error ?? new Error("Database connection unavailable");
          rememberDiagnostic(failure, context);
          finishAcquisition();
          signal.removeEventListener("abort", onAbort);
          reject(failure);
          return;
        }
        finishAcquisition();
        if (signal.aborted) {
          signal.removeEventListener("abort", onAbort);
          release(true);
          reject(signal.reason);
          return;
        }
        let released = false;
        const lease = {};
        context.hadLease = true;
        context.leases.set(lease, Date.now());
        const originalQuery = client.query;
        const observations = new Set<() => void>();
        // Preserve pg overloads and return identity. Custom Submittable/config
        // callbacks are passed through, deliberately unmeasured, rather than
        // rewriting their transport/event semantics.
        const observedQuery = function (this: PoolClient, ...args: unknown[]) {
          if (args[0] && typeof args[0] === "object" && ("submit" in args[0] || "callback" in args[0])) {
            context.unobservedQueries += 1;
            return Reflect.apply(originalQuery, this, args);
          }
          const queryStore = readContext.getStore();
          const queryContexts = [...new Set([queryStore?.metrics ?? queryStore ?? context, context])];
          const query = {};
          for (const target of queryContexts) {
            target.queryCount += 1;
            target.queries.set(query, Date.now());
          }
          let done = false;
          const finish = (error?: unknown) => {
            if (done) return;
            done = true;
            if (error) for (const target of queryContexts) rememberDiagnostic(error, target);
            for (const target of queryContexts) {
              const started = target.queries.get(query);
              if (started !== undefined) target.queryObservationMs += elapsed(started);
              target.queries.delete(query);
            }
            observations.delete(close);
          };
          const close = () => finish();
          observations.add(close);
          const callbackIndex = typeof args[2] === "function" ? 2 : typeof args[1] === "function" ? 1 : -1;
          if (callbackIndex !== -1) {
            const queryCallback = args[callbackIndex] as (...values: unknown[]) => unknown;
            args[callbackIndex] = function (this: unknown, ...values: unknown[]) {
              finish(values[0]);
              return Reflect.apply(queryCallback, this, values);
            };
          }
          try {
            const result = Reflect.apply(originalQuery, this, args);
            if (callbackIndex === -1) {
              if (result && typeof result.then === "function") void result.then(() => finish(), (error: unknown) => finish(error));
              else { context.unobservedQueries += 1; finish(); }
            }
            return result;
          } catch (error) { finish(error); throw error; }
        } as PoolClient["query"];
        if (typeof originalQuery === "function") client.query = observedQuery;
        client.release = (releaseError?: Error | boolean) => {
          if (released) return;
          released = true;
          if (releaseError && releaseError !== true) rememberDiagnostic(releaseError, context);
          for (const finish of observations) finish();
          context.leaseMs += elapsed(context.leases.get(lease)!);
          context.leases.delete(lease);
          if (client.query === observedQuery) client.query = originalQuery;
          signal.removeEventListener("abort", onAbort);
          release(releaseError);
        };
        leased = client;
        resolve(client);
      });
    });
    if (callback) {
      void pending.then(
        (client) => callback(undefined, client, client.release),
        (error: Error) => callback(error, undefined, () => undefined)
      );
      return;
    }
    return pending;
  }
}

function buildPool() {
  const connectionString = resolveConnectionString();
  if (!connectionString) console.error("[sailorpath] No valid DATABASE_URL / POSTGRES_URL configured.");
  const pool = new DatabasePool(postgresPoolOptions(
    connectionString ?? "postgres://postgres:postgres@127.0.0.1:1/sailorpath"
  ));
  // pg removes failed idle clients itself. Do not kill the entire shared pool.
  pool.on("error", (error) => console.warn("[sailorpath] Idle database connection removed", {
    ...extractDatabaseDiagnostic(error),
  }));
  return pool;
}

export const databasePool = globalForDb.sailorpathPgPool ?? buildPool();
globalForDb.sailorpathPgPool = databasePool;
export const db = drizzle(databasePool, { schema });

/** Parameterized tag retained for aggregate and health queries. */
export async function pgSql(strings: TemplateStringsArray, ...values: unknown[]): Promise<Record<string, unknown>[]> {
  const text = strings.reduce((query, part, index) => query + (index ? `$${index}` : "") + part, "");
  return (await databasePool.query(text, values)).rows;
}

/** The aborted context remains attached to late continuations, preventing them
 * issuing queries after timeout. Parent/caller cancellation is propagated too.
 */
export async function withDatabaseDeadline<T>(operation: () => Promise<T>, timeoutMs: number, signal?: AbortSignal): Promise<T> {
  return runDatabaseDeadline(operation, timeoutMs, signal, readContext.getStore()?.operationId ?? randomUUID());
}
async function runDatabaseDeadline<T>(operation: () => Promise<T>, timeoutMs: number, signal: AbortSignal | undefined, operationId: string): Promise<T> {
  const parentContext = readContext.getStore();
  const parent = parentContext?.signal;
  const controller = new AbortController();
  const abortParent = () => controller.abort(parent?.reason);
  const abortCaller = () => controller.abort(signal?.reason);
  parent?.addEventListener("abort", abortParent, { once: true });
  signal?.addEventListener("abort", abortCaller, { once: true });
  if (parent?.aborted) abortParent();
  if (signal?.aborted) abortCaller();
  const timer = setTimeout(() => controller.abort(new Error("DB_OPERATION_TIMEOUT")), Math.max(0, timeoutMs));
  let onAbort: () => void = () => undefined;
  try {
    const context: DatabaseContext = {
      metrics: parentContext?.metrics ?? parentContext,
      signal: controller.signal, operationId, started: Date.now(),
      acquisitions: new Map(), leases: new Map(), queries: new Map(),
      acquisitionWaitMs: 0, queryObservationMs: 0, leaseMs: 0,
      acquisitionCount: 0, hadLease: false, queryCount: 0, unobservedQueries: 0,
      startWaiting: databasePool.waitingCount, startTotal: databasePool.totalCount, startIdle: databasePool.idleCount,
    };
    return await readContext.run(context, () => Promise.race([
      new Promise<never>((_, reject) => {
        onAbort = () => {
          const reason = controller.signal.reason;
          rememberDiagnostic(reason, context);
          reject(reason);
        };
        controller.signal.addEventListener("abort", onAbort, { once: true });
        if (controller.signal.aborted) onAbort();
      }),
      Promise.resolve().then(() => {
        if (controller.signal.aborted) throw controller.signal.reason;
        return operation();
      }).catch((error: unknown) => {
        rememberDiagnostic(error, context);
        throw error;
      }),
    ]));
  } finally {
    clearTimeout(timer);
    controller.signal.removeEventListener("abort", onAbort);
    controller.abort(new Error("DB_OPERATION_CLOSED"));
    parent?.removeEventListener("abort", abortParent);
    signal?.removeEventListener("abort", abortCaller);
  }
}

export async function ensureDatabaseLiveness(): Promise<void> {
  await withDatabaseDeadline(async () => { await databasePool.query("select 1 as ok"); }, DATABASE_PREFLIGHT_TIMEOUT_MS);
}

export function isRetryableDatabaseConnectionError(errorMessage: string): boolean {
  return /\b(?:DB_PREFLIGHT_TIMEOUT|DB_OPERATION_TIMEOUT|CONNECT_TIMEOUT|CONNECTION_DESTROYED|CONNECTION_CLOSED|CONNECTION_ENDED|ETIMEDOUT|ECONNRESET|ECONNREFUSED|EPIPE)\b|query read timeout|timeout exceeded when trying to connect|connection terminated|socket hang up|connection (?:closed|destroyed|terminated|reset)|write EOF|read ECONNRESET/i.test(errorMessage);
}

export type DatabaseRetryOptions = {
  /** Total budget, not a fresh timeout per attempt. */
  timeoutMs?: number;
  label?: string;
  signal?: AbortSignal;
};

// Do not accept arbitrary caller strings in logs, even identifier-shaped tokens.
const databaseLabels = new Set([
  "db.read", "public.read", "search.directory", "admin.overview",
  "auth.profile", "auth.profile_lookup", "auth.ensure-profile",
  "account.read", "account.get", "account.get.owned",
  "public.sailor.lookup", "public.sailor.results", "public.sailors.list",
  "public.regattas.list", "public.results", "public.rankings", "public.awards",
  "public.results.entries", "public.results.participants", "public.results.races",
  "public.optimist.sailorRows", "public.optimist.regattaRows", "public.optimist.resRows",
  "public.ilca.sailorRows", "public.ilca.regattaRows", "public.ilca.resultRows",
]);
function safeDatabaseLabel(label: string | undefined): string {
  if (typeof label !== "string" || label.length > 64) return "db.read";
  if (label && databaseLabels.has(label)) return label;
  if (label && /^country\.[A-Z]{2,3}\.sailors(?:\.[1-9])?$/.test(label)) return "country.sailors";
  if (label && /\.[1-9]$/.test(label) && databaseLabels.has(label.slice(0, -2))) return label;
  return "db.read";
}

/** Read-only recovery: retire only failed leases and share one total budget. */
export async function withDatabaseRetry<T>(operation: () => Promise<T>, options?: DatabaseRetryOptions): Promise<T> {
  const started = Date.now();
  const operationId = randomUUID();
  const deadline = started + (options?.timeoutMs ?? DATABASE_OPERATION_TIMEOUT_MS);
  const parentSignal = readContext.getStore()?.signal;
  for (let attempt = 0; attempt < 2; attempt += 1) {
    const remaining = deadline - Date.now();
    if (remaining <= 0) throw new Error("DB_OPERATION_TIMEOUT");
    try {
      return await runDatabaseDeadline(operation, attempt === 0 ? Math.ceil(remaining / 2) : remaining, options?.signal, operationId);
    } catch (error) {
      const remainingMs = Math.max(0, deadline - Date.now());
      if (options?.signal?.aborted || parentSignal?.aborted || attempt === 1 || remainingMs === 0 || !isRetryableDatabaseConnectionError(formatDbError(error))) {
        if (!options?.signal?.aborted && !parentSignal?.aborted) console.warn("[sailorpath] Database read failed", {
          ...extractDatabaseDiagnostic(error),
          label: safeDatabaseLabel(options?.label), operationElapsedMs: Date.now() - started, attempt: attempt + 1,
        });
        throw error;
      }
      console.warn("[sailorpath] Retrying database read", {
        ...extractDatabaseDiagnostic(error), label: safeDatabaseLabel(options?.label), attempt: attempt + 1,
        remainingMs: Math.max(0, deadline - Date.now()),
      });
    }
  }
  throw new Error("DB_OPERATION_TIMEOUT");
}

/** Run reads one after another. Each read keeps its own retry budget.
 * A single-connection pool would otherwise queue a Promise.all inside one deadline.
 */
export async function withSequentialDatabaseReads<T extends readonly unknown[]>(
  reads: { [K in keyof T]: () => Promise<T[K]> },
  options?: DatabaseRetryOptions
): Promise<T> {
  const results: unknown[] = [];
  for (let index = 0; index < reads.length; index += 1) {
    const read = reads[index] as () => Promise<unknown>;
    results.push(
      await withDatabaseRetry(read, {
        ...options,
        label: options?.label ? `${options.label}.${index + 1}` : undefined,
      })
    );
  }
  return results as unknown as T;
}

export function getDatabaseUrlMeta() {
  const cs = resolveConnectionString();
  if (!cs) return null;
  return describeDatabaseUrl(cs);
}

export function formatDbError(e: unknown): string {
  const parts: string[] = [];
  for (const node of errorChain(e)) {
    const message = typeof node === "string" ? node : errorField(node, "message");
    if (typeof message === "string") parts.push(message.slice(0, 600));
    const code = errorField(node, "code");
    if (typeof code === "string") parts.push(`code=${code.slice(0, 80)}`);
  }
  // Internal compatibility formatter, NOT safe for logging/client responses.
  // Long Drizzle SQL text must not truncate the underlying connection code.
  return parts.reverse().join(" | ").slice(0, 600);
}

/** SQL text can mention a table/column during any error; only missing-schema errors qualify. */
export function isMissingDatabaseSchemaError(error: unknown): boolean {
  return /code=(?:42703|42P01)\b|(?:column|relation) [^\n|]*does not exist/i.test(formatDbError(error));
}

export class DbUnavailableError extends Error {
  readonly status = 503;

  readonly databaseDiagnostic?: DatabaseDiagnostic;

  constructor(message = "Database unavailable", diagnostic?: DatabaseDiagnostic) {
    super(message);
    this.name = "DbUnavailableError";
    this.databaseDiagnostic = sanitizeDiagnostic(diagnostic);
  }
}

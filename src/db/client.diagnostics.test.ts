import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { PoolClient } from "pg";

const mock = vi.hoisted(() => ({ connect: vi.fn() }));
vi.mock("pg", async () => {
  const { EventEmitter } = await import("node:events");
  class Pool extends EventEmitter {
    waitingCount = 2;
    totalCount = 1;
    idleCount = 0;
    connect(callback?: unknown) { return mock.connect(callback); }
  }
  return { Pool };
});
vi.mock("drizzle-orm/node-postgres", () => ({ drizzle: vi.fn(() => ({})) }));
vi.mock("./schema", () => ({}));

import {
  databasePool, DatabasePool, DbUnavailableError, extractDatabaseDiagnostic,
  formatDbError, withDatabaseDeadline, withDatabaseRetry,
} from "./client";

type Acquire = (error: Error | undefined, client: PoolClient | undefined, release: (error?: Error | boolean) => void) => void;
type QueryMock = ReturnType<typeof vi.fn<(...args: unknown[]) => unknown>>;
function client(query: QueryMock = vi.fn(() => Promise.resolve({ rows: [] }))) {
  const release = vi.fn();
  return { value: { query, release } as unknown as PoolClient, query, release };
}
function connectNow(value: ReturnType<typeof client>) {
  mock.connect.mockImplementation((callback: Acquire) => callback(undefined, value.value, value.release));
}
function sleep(ms: number) { return new Promise<void>((resolve) => setTimeout(resolve, ms)); }
function never() { return new Promise<never>(() => undefined); }
function diagnosticOf(result: Promise<unknown>) { return result.catch((error: unknown) => extractDatabaseDiagnostic(error)); }

beforeEach(() => {
  vi.useFakeTimers();
  vi.setSystemTime(1_000);
  mock.connect.mockReset();
  vi.spyOn(console, "warn").mockImplementation(() => undefined);
});
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); });

describe("bounded database diagnostics", () => {
  it("classifies nested causes without exposing SQL or invoking malformed getters", () => {
    const underlying = { message: "Connection terminated unexpectedly", code: "ECONNRESET" };
    const wrapper = { message: `Failed query: ${"private-sql ".repeat(1000)}`, cause: underlying };
    expect(extractDatabaseDiagnostic(wrapper)).toEqual({ category: "connection-error", code: "ECONNRESET", phase: "unknown" });
    expect(formatDbError(wrapper)).toContain("ECONNRESET");
    expect(extractDatabaseDiagnostic({ message: "Failed query: select 'DB_OPERATION_TIMEOUT'", cause: new Error("invalid input") }).category).toBe("other");
    const cycle: { cause?: unknown; message: string } = { message: "Query read timeout" };
    cycle.cause = cycle;
    expect(extractDatabaseDiagnostic(cycle).category).toBe("query-read-timeout");
    const getter = vi.fn(() => { throw new Error("private-value"); });
    const malformed = Object.defineProperties({}, { cause: { get: getter }, message: { get: getter }, code: { get: getter } });
    expect(extractDatabaseDiagnostic(malformed)).toEqual({ category: "other", phase: "unknown" });
    expect(formatDbError(malformed)).toBe("");
    expect(getter).not.toHaveBeenCalled();
    const proxy = Proxy.revocable({}, {});
    proxy.revoke();
    expect(() => extractDatabaseDiagnostic(proxy.proxy)).not.toThrow();
    let deep: unknown = new Error("DB_OPERATION_TIMEOUT");
    for (let index = 0; index < 6; index += 1) deep = { cause: deep };
    expect(extractDatabaseDiagnostic(deep).category).toBe("other");
    for (const value of [undefined, null, 3, Symbol("private"), { code: { toString: getter } }]) expect(() => extractDatabaseDiagnostic(value)).not.toThrow();
  });

  it("retains backward-compatible 503 errors with an optional sanitized snapshot only", () => {
    const legacy = new DbUnavailableError("Existing message");
    expect(legacy).toMatchObject({ message: "Existing message", name: "DbUnavailableError", status: 503 });
    expect(legacy.databaseDiagnostic).toBeUndefined();
    const dirty = {
      category: "query-read-timeout", phase: "active-query", code: "secret-code", operationId: "private-token",
      elapsedMs: 42, acquisitionWaitMs: NaN, leaseMs: Infinity, queryObservationMs: -1,
      sql: "private-sql", cause: new Error("private-cause"), stack: "private-stack", parameters: ["private-token"],
    };
    const wrapped = new DbUnavailableError("Database unavailable", dirty as ConstructorParameters<typeof DbUnavailableError>[1]);
    expect(extractDatabaseDiagnostic(wrapped)).toEqual({ category: "query-read-timeout", phase: "active-query", elapsedMs: 42 });
    expect(JSON.stringify(wrapped.databaseDiagnostic)).not.toContain("private");
    expect(Object.isFrozen(wrapped.databaseDiagnostic)).toBe(true);
    expect("cause" in wrapped).toBe(false);
  });

  it("preserves acquisition-time snapshots through later Drizzle wrapping", async () => {
    const error = new Error("timeout exceeded when trying to connect");
    mock.connect.mockImplementation((callback: Acquire) => setTimeout(() => callback(error, undefined, vi.fn()), 25));
    const result = diagnosticOf(withDatabaseDeadline(async () => {
      try { await databasePool.connect(); } catch (cause) { throw new Error("Failed query: private-sql", { cause }); }
    }, 100));
    await vi.advanceTimersByTimeAsync(25);
    expect(await result).toMatchObject({ category: "acquisition-timeout", phase: "acquiring", acquisitionWaitMs: 25, acquisitions: 1, pendingAcquisitions: 1, startWaiting: 2, waiting: 2 });
  });

  it("reports a held connection as leased, not SQL execution, and retires it once", async () => {
    const value = client();
    connectNow(value);
    const result = diagnosticOf(withDatabaseDeadline(async () => { await databasePool.connect(); return never(); }, 50));
    await vi.advanceTimersByTimeAsync(50);
    expect(await result).toMatchObject({ category: "operation-timeout", phase: "leased", leaseMs: 50, queryObservationMs: 0, activeLeases: 1, activeQueries: 0 });
    expect(value.release).toHaveBeenCalledExactlyOnceWith(true);
    value.value.release();
    expect(value.release).toHaveBeenCalledTimes(1);
  });

  it("distinguishes active callback queries and tolerates their late settlement", async () => {
    let callback: ((error?: Error, result?: unknown) => void) | undefined;
    const query = vi.fn((...args: unknown[]) => { callback = args[2] as typeof callback; return undefined; });
    const value = client(query as ReturnType<typeof client>["query"]);
    connectNow(value);
    const result = diagnosticOf(withDatabaseDeadline(async () => {
      const acquired = await databasePool.connect();
      await new Promise((resolve, reject) => acquired.query("private-sql", ["private-parameter"], (error, rows) => error ? reject(error) : resolve(rows)));
      acquired.release();
    }, 50));
    await vi.advanceTimersByTimeAsync(50);
    const snapshot = await result;
    expect(snapshot).toMatchObject({ phase: "active-query", queryObservationMs: 50, leaseMs: 50, activeQueries: 1 });
    expect(value.release).toHaveBeenCalledExactlyOnceWith(true);
    callback?.(undefined, { rows: [] });
    await vi.advanceTimersByTimeAsync(0);
    expect(value.release).toHaveBeenCalledTimes(1);
    expect(snapshot).toMatchObject({ phase: "active-query", queryObservationMs: 50 });
    expect(value.value.query).toBe(query);
  });

  it("resets to post-query after release and sums distinct wait/query/lease intervals", async () => {
    const value = client(vi.fn(async () => { await sleep(20); return { rows: [] }; }));
    mock.connect.mockImplementation((callback: Acquire) => setTimeout(() => callback(undefined, value.value, value.release), 10));
    const result = diagnosticOf(withDatabaseDeadline(async () => {
      const acquired = await databasePool.connect();
      await acquired.query("private-sql");
      await sleep(10);
      acquired.release();
      return never();
    }, 50));
    await vi.advanceTimersByTimeAsync(50);
    expect(await result).toMatchObject({ phase: "post-query", acquisitionWaitMs: 10, queryObservationMs: 20, leaseMs: 30, activeQueries: 0, activeLeases: 0, queryObservations: 1 });
    expect(value.release).toHaveBeenCalledExactlyOnceWith(undefined);
  });

  it("keeps concurrent acquisitions separate and retires a late checkout without querying", async () => {
    const value = client(vi.fn(() => never()));
    const acquisitions: Acquire[] = [];
    mock.connect.mockImplementation((callback: Acquire) => {
      acquisitions.push(callback);
      if (acquisitions.length === 1) callback(undefined, value.value, value.release);
    });
    const result = diagnosticOf(withDatabaseDeadline(async () => {
      await Promise.all([
        (async () => { const acquired = await databasePool.connect(); await acquired.query("private-sql"); })(),
        (async () => { const acquired = await databasePool.connect(); await acquired.query("private-sql-2"); })(),
      ]);
    }, 50));
    await vi.advanceTimersByTimeAsync(50);
    expect(await result).toMatchObject({ phase: "active-query", acquisitions: 2, pendingAcquisitions: 1, activeQueries: 1, acquisitionWaitMs: 50 });
    const late = client();
    acquisitions[1](undefined, late.value, late.release);
    await vi.advanceTimersByTimeAsync(0);
    expect(late.release).toHaveBeenCalledExactlyOnceWith(true);
    expect(late.query).not.toHaveBeenCalled();
    expect(value.release).toHaveBeenCalledExactlyOnceWith(true);
  });

  it("does not replace leased phase merely because another acquisition queues", async () => {
    const value = client();
    let count = 0;
    mock.connect.mockImplementation((callback: Acquire) => { if (count++ === 0) callback(undefined, value.value, value.release); });
    const result = diagnosticOf(withDatabaseDeadline(async () => { await databasePool.connect(); await databasePool.connect(); }, 20));
    await vi.advanceTimersByTimeAsync(20);
    expect(await result).toMatchObject({ phase: "leased", pendingAcquisitions: 1, activeLeases: 1, activeQueries: 0 });
  });

  it("preserves promise return identity, receiver and held-lease phase after query completion", async () => {
    let settle: (value: { rows: never[] }) => void = () => undefined;
    const promise = new Promise<{ rows: never[] }>((resolve) => { settle = resolve; });
    const query = vi.fn(function (this: PoolClient, ...args: unknown[]) { expect(this).toBe(value.value); expect(args).toEqual(["private-sql", ["private-parameter"]]); return promise; });
    const value = client(query);
    connectNow(value);
    const result = diagnosticOf(withDatabaseDeadline(async () => {
      const acquired = await databasePool.connect();
      const observed = acquired.query("private-sql", ["private-parameter"]);
      expect(observed).toBe(promise);
      await observed;
      return never();
    }, 50));
    await vi.advanceTimersByTimeAsync(20);
    settle({ rows: [] });
    await vi.advanceTimersByTimeAsync(30);
    expect(await result).toMatchObject({ phase: "leased", queryObservationMs: 20, queryObservations: 1 });
  });

  it("preserves callback query/connect/release semantics and failure-time phase", async () => {
    const receiver = {};
    const failure = new Error("Query read timeout");
    const query = vi.fn(function (this: PoolClient, ...args: unknown[]) {
      expect(this).toBe(value.value);
      const callback = args[1] as (...args: unknown[]) => void;
      callback.call(receiver, failure, undefined);
      return undefined;
    });
    const value = client(query as ReturnType<typeof client>["query"]);
    connectNow(value);
    const result = withDatabaseDeadline(() => new Promise<void>((resolve, reject) => {
      const returned = databasePool.connect((error, acquired, release) => {
        expect(error).toBeUndefined();
        expect(release).toBe(acquired!.release);
        const queryReturn = acquired!.query("private-sql", function (this: unknown, error) {
          expect(this).toBe(receiver);
          release(error);
          release(error);
          reject(new Error("Failed query: private-sql", { cause: error }));
        });
        expect(queryReturn).toBeUndefined();
      });
      expect(returned).toBeUndefined();
      void resolve;
    }), 50).catch((error: unknown) => error);
    await vi.advanceTimersByTimeAsync(0);
    const error = await result;
    expect(extractDatabaseDiagnostic(error)).toMatchObject({ phase: "active-query", category: "query-read-timeout" });
    expect(value.release).toHaveBeenCalledExactlyOnceWith(failure);
    const wrapped = new DbUnavailableError("Database unavailable", extractDatabaseDiagnostic(error));
    expect(extractDatabaseDiagnostic(wrapped)).toEqual(extractDatabaseDiagnostic(error));
  });

  it("passes custom Submittable and embedded callback forms through without rewriting them", async () => {
    const custom = Object.create({ submit: vi.fn() }) as { submit: () => void };
    const embedded = { text: "private-sql", callback: vi.fn() };
    const returned = {};
    const query = vi.fn<(...args: unknown[]) => unknown>(() => returned);
    const value = client(query as ReturnType<typeof client>["query"]);
    connectNow(value);
    const result = diagnosticOf(withDatabaseDeadline(async () => {
      const acquired = await databasePool.connect();
      expect(acquired.query(custom)).toBe(returned);
      expect(Reflect.apply(acquired.query, acquired, [embedded])).toBe(returned);
      expect(query.mock.calls[0][0]).toBe(custom);
      expect(query.mock.calls[1][0]).toBe(embedded);
      return never();
    }, 20));
    await vi.advanceTimersByTimeAsync(20);
    expect(await result).toMatchObject({ phase: "leased", unobservedQueries: 2, queryObservations: 0, queryObservationMs: 0 });
  });

  it("captures synchronous query throws and frozen cancellation reasons safely", async () => {
    const value = client(vi.fn(() => { throw Object.freeze(new Error("Connection terminated unexpectedly")); }));
    connectNow(value);
    const result = diagnosticOf(withDatabaseDeadline(async () => { const acquired = await databasePool.connect(); await acquired.query("private-sql"); }, 20));
    await vi.advanceTimersByTimeAsync(0);
    expect(await result).toMatchObject({ phase: "active-query", category: "connection-error" });
    const caller = new AbortController();
    const reason = Object.freeze(new Error("private-cancellation"));
    caller.abort(reason);
    const operation = vi.fn(() => never());
    await expect(withDatabaseRetry(operation, { signal: caller.signal })).rejects.toBe(reason);
    expect(operation).not.toHaveBeenCalled();
    expect(console.warn).not.toHaveBeenCalled();
  });

  it("keeps the total retry budget and one opaque correlation without logging raw errors or labels", async () => {
    const operation = vi.fn(() => never());
    const result = withDatabaseRetry(operation, { timeoutMs: 100, label: "private-token" }).catch((error: unknown) => error);
    await vi.advanceTimersByTimeAsync(50);
    expect(operation).toHaveBeenCalledTimes(2);
    await vi.advanceTimersByTimeAsync(50);
    expect(extractDatabaseDiagnostic(await result).category).toBe("operation-timeout");
    const warnings = vi.mocked(console.warn).mock.calls;
    expect(warnings).toHaveLength(2);
    expect(warnings[0][1]).toMatchObject({ category: "operation-timeout", label: "db.read", attempt: 1 });
    expect(warnings[1][1]).toMatchObject({ category: "operation-timeout", label: "db.read", attempt: 2 });
    expect(warnings[0][1].operationId).toBe(warnings[1][1].operationId);
    const failure = new Error("private-url private-token private-cookie private-sql", { cause: Object.assign(new Error("Connection terminated unexpectedly private-token"), { code: "ECONNRESET" }) });
    await expect(withDatabaseRetry(vi.fn().mockRejectedValue(failure), { label: "private-user" })).rejects.toBe(failure);
    databasePool.emit("error", failure);
    const logged = JSON.stringify(vi.mocked(console.warn).mock.calls);
    expect(logged).not.toContain("private");
    expect(logged).not.toContain('"message"');
    expect(logged).not.toContain('"stack"');
  });

  it("does not retry invalid input or in-flight caller cancellation", async () => {
    const invalid = vi.fn().mockRejectedValue(new Error("invalid input syntax for uuid"));
    await expect(withDatabaseRetry(invalid)).rejects.toThrow("invalid input");
    expect(invalid).toHaveBeenCalledTimes(1);
    vi.mocked(console.warn).mockClear();
    const value = client(vi.fn(() => never()));
    connectNow(value);
    const caller = new AbortController();
    const operation = vi.fn(async () => { const acquired = await databasePool.connect(); await acquired.query("private-sql"); });
    const result = withDatabaseRetry(operation, { signal: caller.signal }).catch((error: unknown) => error);
    await vi.advanceTimersByTimeAsync(10);
    const reason = new Error("private-caller-cancellation");
    caller.abort(reason);
    expect(await result).toBe(reason);
    expect(operation).toHaveBeenCalledTimes(1);
    expect(value.release).toHaveBeenCalledExactlyOnceWith(true);
    expect(console.warn).not.toHaveBeenCalled();
  });

  it("shares ALS and snapshots across server module copies, with nested cancellation scoped to the lease", async () => {
    vi.resetModules();
    const secondBundle = await import("./client");
    expect(secondBundle.databasePool).toBe(databasePool);
    const timed = client(vi.fn(() => never()));
    const healthy = client();
    const values = [timed, healthy];
    mock.connect.mockImplementation((callback: Acquire) => { const value = values.shift()!; callback(undefined, value.value, value.release); });
    const timeout = diagnosticOf(withDatabaseDeadline(() => secondBundle.withDatabaseDeadline(async () => {
      const acquired = await secondBundle.databasePool.connect();
      await acquired.query("private-sql");
    }, 500), 50));
    await vi.advanceTimersByTimeAsync(0);
    const independent = withDatabaseDeadline(async () => { const acquired = await new DatabasePool().connect(); await sleep(100); acquired.release(); return "ok"; }, 200);
    await vi.advanceTimersByTimeAsync(50);
    const snapshot = await timeout;
    expect(snapshot).toMatchObject({ phase: "active-query", queryObservationMs: 50, activeLeases: 1 });
    expect(timed.release).toHaveBeenCalledExactlyOnceWith(true);
    expect(healthy.release).not.toHaveBeenCalled();
    await vi.advanceTimersByTimeAsync(50);
    await expect(independent).resolves.toBe("ok");
    expect(healthy.release).toHaveBeenCalledTimes(1);
    expect(secondBundle.extractDatabaseDiagnostic(new DbUnavailableError("Database unavailable", snapshot as ReturnType<typeof extractDatabaseDiagnostic>))).toEqual(snapshot);
  });
});

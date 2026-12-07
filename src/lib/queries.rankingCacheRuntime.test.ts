import { afterAll, afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { createHash, randomBytes, randomUUID } from "node:crypto";
import { getTableName } from "drizzle-orm";
import { calculateRankings, type Period, type RankedSailor, type RegattaRecord, type SailorRecord, type RegattaResultRecord } from "./ranking";
import { applyProjectedGoldParticipationDropped } from "./goldFleetDrop";
import { applyProjectedSilverParticipationDropped } from "./silverSeriesDrop";
import { restoreBestNettHiddenAsDnsByRegatta } from "./restoreFinisherRank";
import { decodeServerSnapshot } from "./serverSnapshotCodec";
import { normalizeSgSeriesMembership } from "./seriesMembership";
import { normalizeGender } from "./gender";

// Execute the actual installed Next 16 runtime, NOT an identity cache mock.
// Next initializes its ALS from this global when running under the framework.
const runtime = await vi.hoisted(async () => {
  const { AsyncLocalStorage } = await import("node:async_hooks");
  const { createRequire } = await import("node:module");
  const original = Object.getOwnPropertyDescriptor(globalThis, "AsyncLocalStorage");
  Object.defineProperty(globalThis, "AsyncLocalStorage", { value: AsyncLocalStorage, configurable: true });
  const require = createRequire(`${process.cwd()}/package.json`);
  return {
    original,
    unstable_cache: require("next/dist/server/web/spec-extension/unstable-cache.js").unstable_cache as typeof import("next/cache").unstable_cache,
    revalidateTag: require("next/dist/server/web/spec-extension/revalidate.js").revalidateTag as typeof import("next/cache").revalidateTag,
    work: require("next/dist/server/app-render/work-async-storage.external.js").workAsyncStorage as import("node:async_hooks").AsyncLocalStorage<TestWorkStore>,
    unit: require("next/dist/server/app-render/work-unit-async-storage.external.js").workUnitAsyncStorage as import("node:async_hooks").AsyncLocalStorage<{ type: string }>,
  };
});

const source = vi.hoisted(() => ({
  tables: {} as Record<string, Record<string, unknown>[]>,
  reads: [] as string[],
  labels: [] as string[],
  failTable: "",
  gate: undefined as Promise<void> | undefined,
  async read(table: string, columns: string[]) {
    this.reads.push(table);
    if (this.gate) await this.gate;
    if (table === this.failTable) throw new Error("synthetic source unavailable");
    return this.tables[table].map(row => Object.fromEntries(columns.map(key => [key, row[key]])));
  },
}));
vi.mock("next/cache", () => ({ unstable_cache: runtime.unstable_cache }));
vi.mock("@/db", () => ({
  db: {
    select: (projection: Record<string, unknown>) => ({
      from: (table: Parameters<typeof getTableName>[0]) => {
        const chain = {
          where: () => chain,
          then: (resolve: (rows: Record<string, unknown>[]) => unknown, reject: (error: unknown) => unknown) =>
            source.read(getTableName(table), Object.keys(projection)).then(resolve, reject),
        };
        return chain;
      },
    }),
    // Deliberately no insert/update/delete/transaction implementation.
  },
  withDatabaseRetry: (fn: () => unknown, options?: { label?: string }) => {
    source.labels.push(options?.label || "read");
    return fn();
  },
  isMissingDatabaseSchemaError: () => false,
  ensureCoreSchema: () => { throw new Error("schema access forbidden in ranking tests"); },
  formatDbError: (error: Error) => error.message,
  extractDatabaseDiagnostic: () => ({ category: "other", phase: "unknown" }),
  isRetryableDatabaseConnectionError: () => false,
  DbUnavailableError: class extends Error {},
}));
vi.mock("@/lib/superadminEmail", () => ({ superadminRoleDecision: () => { throw new Error("auth access forbidden"); } }));

import { computeFleetRankings, getCachedFleetRankings, getCachedPreviousFleetRankings, latestRankingRegattaIdForFleet } from "./queries";

interface FetchValue {
  kind: string;
  data: { body: string; headers: Record<string, string>; status: number; url: string };
  revalidate: number;
}
interface TestWorkStore {
  incrementalCache: MemoryCache;
  route: string;
  page: string;
  nextFetchId: number;
  isStaticGeneration: boolean;
  pendingRevalidates?: Record<string, Promise<unknown>>;
  pendingRevalidatedTags?: { tag: string; profile?: string | { expire?: number } }[];
  cacheLifeProfiles: Record<string, { expire: number }>;
}

// The backend is deliberately memory-only: key hashing, TTL, serialization and
// tag staleness/expiry. Callback nesting, request ALS, pending refreshes, error
// handling and cache serialization are all the installed Next implementation.
class MemoryCache {
  now = Date.UTC(2026, 11, 4, 12);
  isOnDemandRevalidate = false;
  values = new Map<string, { value: FetchValue; time: number; tags: string[]; stale: boolean }>();
  invocationKeys: string[] = [];
  gets: string[] = [];
  sets: FetchValue[] = [];
  async generateSimpleCacheKey(invocation: string) {
    this.invocationKeys.push(invocation);
    return createHash("sha256").update(invocation).digest("hex");
  }
  async get(key: string, options: { revalidate: number }) {
    this.gets.push(key);
    const entry = this.values.get(key);
    if (!entry) return null;
    return { value: entry.value, isStale: entry.stale || this.now - entry.time > options.revalidate * 1000 };
  }
  async set(key: string, value: FetchValue, options: { tags: string[] }) {
    expect(Buffer.byteLength(JSON.stringify(value))).toBeLessThan(2 * 1024 * 1024);
    this.sets.push(structuredClone(value));
    this.values.set(key, { value: structuredClone(value), time: this.now, tags: [...options.tags], stale: false });
  }
  applyTag(tag: string, expire: number) {
    for (const [key, entry] of this.values) {
      if (!entry.tags.includes(tag)) continue;
      if (expire === 0) this.values.delete(key);
      else entry.stale = true;
    }
  }
}
let cache: MemoryCache;
const period: Period = { year: 2026, half: "Jul-Dec" };
const boardCalls = () => [
  () => getCachedFleetRankings("Gold", period.year, period.half),
  () => getCachedFleetRankings("Silver", period.year, period.half),
  () => getCachedPreviousFleetRankings("Gold", period.year, period.half),
  () => getCachedPreviousFleetRankings("Silver", period.year, period.half),
];
function request<T>(load: () => Promise<T>, isStaticGeneration = false) {
  const store: TestWorkStore = {
    incrementalCache: cache, route: "/synthetic-rankings", page: "/synthetic-rankings/page",
    nextFetchId: 1, isStaticGeneration, cacheLifeProfiles: { max: { expire: 31536000 } },
  };
  const result = runtime.work.run(store, load);
  return { result, drain: async () => {
    await result.catch(() => undefined);
    await Promise.all(Object.values(store.pendingRevalidates || {}));
  }, store };
}
async function fetchBoard(load: () => Promise<RankedSailor[]>) {
  const req = request(load);
  const result = await req.result;
  await req.drain();
  return result;
}
function invalidate(profile: "max" | { expire: 0 }, tag = "fleet-rankings") {
  const req = request(async () => { runtime.revalidateTag(tag, profile); });
  return req.result.then(() => {
    expect(req.store.pendingRevalidatedTags).toHaveLength(1);
    for (const item of req.store.pendingRevalidatedTags || []) {
      const expire = typeof item.profile === "string"
        ? req.store.cacheLifeProfiles[item.profile].expire : item.profile?.expire ?? 0;
      cache.applyTag(item.tag, expire);
    }
  });
}
function sailor(id: string, fleet: "Gold" | "Silver", extra: Partial<SailorRecord> = {}): SailorRecord {
  return {
    id, name: id, handle: id, sailNumber: id, club: "Fixture Club", school: "Fixture School",
    nationality: "SGP", gender: "F", dob: "2012-05-15", currentFleet: fleet,
    goldEntryDate: fleet === "Gold" ? "2025-01-01" : null,
    silverEntryDate: "2024-01-01", dropDate: null, ...extra,
  };
}
function event(id: string, division: string, date: string, extra: Partial<RegattaRecord> = {}): RegattaRecord {
  return { id, name: id, slug: id, division, date, boatClass: "Optimist", geography: "SG",
    raceCount: 6, totalFleetSize: 40, countsForRanking: true, ...extra };
}
function fixture() {
  const sailors = [sailor("g1", "Gold"), sailor("g2", "Gold"), sailor("g-drop", "Gold"),
    sailor("s1", "Silver"), sailor("s2", "Silver"), sailor("s-drop", "Silver"),
    sailor("guest", "Gold", { currentFleet: "Guest", nationality: "GBR" }),
    sailor("old-drop", "Silver", { dropDate: "2026-07-01" })];
  const regattas = [event("before", "Both", "2026-06-01"), event("both", "Both", "2026-07-01"),
    event("gold-latest", "Gold", "2026-09-01"), event("silver-latest", "Silver", "2026-10-01"),
    event("practice", "Both", "2026-11-01", { countsForRanking: false }),
    event("short", "Both", "2026-11-02", { raceCount: 2 })];
  const results: RegattaResultRecord[] = ["g1", "g2", "s1", "s2", "guest", "old-drop"].flatMap((id, index) =>
    regattas.filter(r => r.division === "Both" || (id.startsWith("g") ? r.division === "Gold" : r.division === "Silver"))
      .map(r => ({ sailorId: id, regattaId: r.id, rank: index + 2, nettScore: index + 10, totalScore: index + 15,
        isDns: id === "g2" && r.id === "gold-latest", isOverseasCommitment: id === "g2" && r.id === "gold-latest" })));
  // Previous-half activity makes this Silver sailor eligible but projected Dropped.
  results.push({ sailorId: "s-drop", regattaId: "before", rank: 8, nettScore: 20,
    totalScore: 25, isDns: false, isOverseasCommitment: false });
  // Published source restoration: best-net winner mis-stored as last-place DNS.
  results.find(r => r.sailorId === "g1" && r.regattaId === "both")!.rank = 41;
  results.find(r => r.sailorId === "g1" && r.regattaId === "both")!.isDns = true;
  return { sailors, regattas, results };
}
function installFixture(data = fixture()) {
  source.tables = {
    sailors: data.sailors as unknown as Record<string, unknown>[],
    regattas: data.regattas as unknown as Record<string, unknown>[],
    regatta_results: data.results as unknown as Record<string, unknown>[],
  };
  return data;
}
function originalBoard(data: ReturnType<typeof fixture>, fleet: "Gold" | "Silver", previous = false) {
  const excluded = previous ? latestRankingRegattaIdForFleet(data.regattas, fleet, period) : null;
  const regattas = data.regattas.filter(r => r.id !== excluded);
  const results = restoreBestNettHiddenAsDnsByRegatta(data.results.map(row => ({
    ...row, isDns: Boolean(row.isDns), isOverseasCommitment: Boolean(row.isOverseasCommitment),
  }))).filter(r => r.regattaId !== excluded);
  const sailors = data.sailors.map(s => ({ ...s, gender: normalizeGender(s.gender),
    currentFleet: normalizeSgSeriesMembership(s.currentFleet) || s.currentFleet }));
  const ranked = calculateRankings(period, sailors, regattas, results).filter(s => s.fleet === fleet);
  return fleet === "Gold" ? applyProjectedGoldParticipationDropped(ranked, period, regattas, results)
    : applyProjectedSilverParticipationDropped(ranked, period, regattas, results);
}
beforeEach(() => {
  cache = new MemoryCache();
  source.reads = []; source.labels = []; source.failTable = ""; source.gate = undefined;
  installFixture();
  vi.spyOn(Date, "now").mockImplementation(() => cache.now);
});
afterEach(() => { vi.restoreAllMocks(); });
afterAll(() => {
  if (runtime.original) Object.defineProperty(globalThis, "AsyncLocalStorage", runtime.original);
  else Reflect.deleteProperty(globalThis, "AsyncLocalStorage");
});

// This file intentionally does not use fake timers, a database or any network.
describe("Optimist aggregate cache with installed Next unstable_cache runtime", () => {
  it("reproduces the pre-patch nested bypass: four sequential outer misses reread a warm snapshot (12 SELECTs)", async () => {
    await fetchBoard(() => computeFleetRankings("Gold", period));
    source.reads = []; cache.gets = [];
    const oldCurrent = runtime.unstable_cache(
      async (fleet: "Gold" | "Silver", year: number, half: Period["half"]) => computeFleetRankings(fleet, { year, half }),
      ["synthetic-old-current"], { revalidate: 3600, tags: ["fleet-rankings"] }
    );
    const oldPrevious = runtime.unstable_cache(
      async (fleet: "Gold" | "Silver", year: number, half: Period["half"]) => computeFleetRankings(fleet, { year, half }, true),
      ["synthetic-old-previous"], { revalidate: 3600, tags: ["fleet-rankings"] }
    );
    for (const fn of [oldCurrent, oldPrevious]) for (const fleet of ["Gold", "Silver"] as const) {
      await fetchBoard(() => fn(fleet, period.year, period.half));
    }
    expect(source.reads).toHaveLength(12);
    expect(cache.gets).toHaveLength(4); // No nested snapshot lookups.
  });

  it("shares one entry across sequential current/previous Gold/Silver and preserves original outputs (3 then 0 SELECTs)", async () => {
    const data = fixture();
    const expected = [originalBoard(data, "Gold"), originalBoard(data, "Silver"),
      originalBoard(data, "Gold", true), originalBoard(data, "Silver", true)];
    const outputs = [];
    for (const call of boardCalls()) outputs.push(await fetchBoard(call));
    expect(outputs).toEqual(expected);
    expect(source.reads).toEqual(["sailors", "regattas", "regatta_results"]);
    expect(source.labels).toEqual(["public.optimist.sailorRows", "public.optimist.regattaRows", "public.optimist.resRows"]);
    expect(cache.values.size).toBe(1); expect(cache.sets).toHaveLength(1);
    expect(outputs[0].find(s => s.id === "g-drop")?.nextPeriodSquadStatus).toBe("Drop");
    expect(outputs[1].find(s => s.id === "s-drop")?.nextPeriodSquadStatus).toBe("Dropped");
    expect(outputs.flat().some(s => s.id === "guest" || s.id === "old-drop")).toBe(false);
    expect(outputs[0].map(s => s.regattaScores)).not.toEqual(outputs[2].map(s => s.regattaScores));
    outputs[0][0].name = "changed by consumer";
    source.reads = [];
    for (let i = 0; i < boardCalls().length; i++) expect(await fetchBoard(boardCalls()[i])).toEqual(expected[i]);
    expect(source.reads).toHaveLength(0);
    expect(new Set(cache.invocationKeys).size).toBe(1);
    expect(cache.invocationKeys.every(key => key.endsWith('-[2026,"Jul-Dec"]'))).toBe(true);
    expect(cache.sets[0].revalidate).toBe(3600);
  });

  it("keeps exported computeFleetRankings outputs and exclusion semantics identical to the aggregate", async () => {
    const data = fixture();
    const before = structuredClone(source.tables);
    for (const [index, call] of boardCalls().entries()) {
      const fleet = index % 2 === 0 ? "Gold" : "Silver";
      const expected = originalBoard(data, fleet, index >= 2);
      expect(await fetchBoard(() => computeFleetRankings(fleet, period, index >= 2))).toEqual(expected);
      expect(await fetchBoard(call)).toEqual(expected);
    }
    expect(source.tables).toEqual(before); // Pure calculations never mutate source rows.
    expect(source.reads).toHaveLength(6); // Standalone snapshot and aggregate are intentionally separate.
  });

  it("coalesces cold shared concurrency across independent request stores and both periods", async () => {
    let release!: () => void;
    source.gate = new Promise<void>(resolve => { release = resolve; });
    const requests = [...boardCalls(), ...boardCalls()].map(call => request(call));
    const otherPeriod = request(() => getCachedFleetRankings("Gold", 2026, "Jan-Jun"));
    await vi.waitFor(() => expect(source.reads).toEqual(["sailors"]));
    expect(runtime.unit.getStore()).toBeUndefined();
    release();
    await Promise.all([...requests, otherPeriod].map(req => req.drain()));
    expect(source.reads).toHaveLength(3); // Existing snapshot single-flight shares overlapping periods too.
    expect(cache.values.size).toBe(2); // Independent keys, not a completed-value process cache.
    for (const req of requests) expect(await req.result).toBeInstanceOf(Array);
    expect(cache.invocationKeys.some(key => key.endsWith('-[2026,"Jan-Jun"]'))).toBe(true);
  });

  it("retains the 3600s board freshness even with a separately warmed 21600s snapshot", async () => {
    await fetchBoard(() => computeFleetRankings("Gold", period));
    const old = await fetchBoard(boardCalls()[0]);
    expect(cache.sets.map(value => value.revalidate).sort((a, b) => a - b)).toEqual([3600, 21600]);
    source.tables.sailors[0].name = "updated after one hour";
    source.reads = [];
    cache.now += 3600 * 1000 - 1;
    expect(await fetchBoard(boardCalls()[0])).toEqual(old);
    expect(source.reads).toHaveLength(0);
    cache.now += 2;
    let release!: () => void;
    source.gate = new Promise<void>(resolve => { release = resolve; });
    const staleRequests = boardCalls().map(call => request(call));
    expect(await staleRequests[0].result).toEqual(old);
    await vi.waitFor(() => expect(source.reads).toHaveLength(1));
    release();
    await Promise.all(staleRequests.map(req => req.drain()));
    source.gate = undefined;
    expect(source.reads).toHaveLength(3);
    expect((await fetchBoard(boardCalls()[0])).find(s => s.id === "g1")?.name).toBe("updated after one hour");
    // Standalone exported compute semantics remain six hours, not board semantics.
    expect((await fetchBoard(() => computeFleetRankings("Gold", period))).find(s => s.id === "g1")?.name).toBe("g1");
  });

  it("regenerates all four boards after actual revalidateTag(max), and after immediate expiry", async () => {
    const original = await fetchBoard(boardCalls()[0]);
    await invalidate("max", "unrelated-tag");
    source.reads = [];
    await fetchBoard(boardCalls()[1]);
    expect(source.reads).toHaveLength(0);
    source.tables.sailors[0].name = "tag-refreshed";
    await invalidate("max");
    const req = request(boardCalls()[0]);
    expect(await req.result).toEqual(original);
    await req.drain();
    expect(source.reads).toHaveLength(3);
    expect((await fetchBoard(boardCalls()[2])).find(s => s.id === "g1")?.name).toBe("tag-refreshed");
    await invalidate({ expire: 0 });
    source.tables.sailors[0].name = "blocking regeneration"; source.reads = [];
    expect((await fetchBoard(boardCalls()[0])).find(s => s.id === "g1")?.name).toBe("blocking regeneration");
    expect(source.reads).toHaveLength(3);
    expect(cache.values.size).toBe(1);
  });

  it.each(["sailors", "regattas", "regatta_results"])("never stores incomplete boards if %s fails on a cold source, and retries later", async table => {
    source.failTable = table;
    const req = request(boardCalls()[0]);
    await expect(req.result).rejects.toThrow("Database unavailable");
    await req.drain();
    expect(cache.sets).toHaveLength(0); expect(cache.values.size).toBe(0);
    source.failTable = ""; source.reads = [];
    expect(await fetchBoard(boardCalls()[0])).toEqual(originalBoard(fixture(), "Gold"));
    expect(source.reads).toHaveLength(3); expect(cache.sets).toHaveLength(1);
  });

  it.each([false, true])("preserves stale serialized content after a failed %s static-generation refresh", async isStaticGeneration => {
    const original = await fetchBoard(boardCalls()[0]);
    const serialized = JSON.stringify([...cache.values]);
    cache.now += 3601 * 1000; source.failTable = "regatta_results"; source.reads = [];
    const log = vi.spyOn(console, "error").mockImplementation(() => undefined);
    const req = request(boardCalls()[0], isStaticGeneration);
    expect(await req.result).toEqual(original);
    await req.drain();
    expect(source.reads).toHaveLength(3); expect(cache.sets).toHaveLength(1);
    expect(JSON.stringify([...cache.values])).toBe(serialized);
    expect(log).toHaveBeenCalledTimes(1);
    source.failTable = "";
    await fetchBoard(boardCalls()[1]);
    expect(cache.sets).toHaveLength(2);
    log.mockRestore();
  });

  it("stores an empty published-source result consistently without querying results", async () => {
    source.tables.regattas = [];
    for (const call of boardCalls()) expect(await fetchBoard(call)).toBeInstanceOf(Array);
    expect(source.reads).toEqual(["sailors", "regattas"]);
    expect(cache.sets).toHaveLength(1);
  });

  it("rejects an incompressibly oversized aggregate before any cache write", async () => {
    source.tables.sailors[0].name = randomBytes(1000000).toString("base64");
    const req = request(boardCalls()[0]);
    await expect(req.result).rejects.toThrow("Optimist ranking boards exceed the cache payload limit");
    await req.drain();
    expect(source.reads).toHaveLength(3);
    expect(cache.sets).toHaveLength(0); expect(cache.values.size).toBe(0);
    source.tables.sailors[0].name = "g1";
    expect(await fetchBoard(boardCalls()[0])).toEqual(originalBoard(fixture(), "Gold"));
    expect(cache.sets).toHaveLength(1);
  });

  it("compresses high-cardinality aggregate boards within the full serialized cache limit and keeps tiny public keys", async () => {
    const sailors = Array.from({ length: 3200 }, (_, index) => sailor(randomUUID(), index % 2 ? "Gold" : "Silver"));
    const regattas = Array.from({ length: 10 }, (_, index) => event(randomUUID(), "Both", `2026-${String(7 + index % 5).padStart(2, "0")}-01`));
    const results = sailors.flatMap((s, index) => regattas.map(r => ({ sailorId: s.id, regattaId: r.id, rank: index % 40 + 1,
      nettScore: index % 200 + 5, totalScore: index % 300 + 10, isDns: false, isOverseasCommitment: false })));
    installFixture({ sailors, regattas, results });
    const returned = await fetchBoard(boardCalls()[0]);
    const encoded = JSON.parse(cache.sets[0].data.body) as string;
    const decoded = await decodeServerSnapshot<{ current: Record<string, RankedSailor[]>; previous: Record<string, RankedSailor[]> }>(encoded);
    expect(decoded.current.Gold).toEqual(returned);
    expect(decoded.current.Gold).toHaveLength(1600); expect(decoded.current.Silver).toHaveLength(1600);
    expect(Buffer.byteLength(JSON.stringify(decoded))).toBeGreaterThan(2 * 1024 * 1024);
    expect(Buffer.byteLength(JSON.stringify(cache.sets[0]))).toBeLessThan(1024 * 1024);
    expect(Buffer.byteLength(cache.invocationKeys[0])).toBeLessThan(4096);
    expect(cache.invocationKeys[0]).not.toContain(sailors[0].id);
    expect(cache.invocationKeys[0]).not.toContain("dob");
    expect(source.reads).toHaveLength(3);
    console.info("ranking-cache synthetic payload bytes", JSON.stringify({ raw: Buffer.byteLength(JSON.stringify(decoded)),
      fetchEntry: Buffer.byteLength(JSON.stringify(cache.sets[0])), invocationKey: Buffer.byteLength(cache.invocationKeys[0]), sourceSelects: source.reads.length }));
  });
});

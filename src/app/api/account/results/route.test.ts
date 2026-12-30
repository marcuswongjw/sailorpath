import { afterAll, afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { PGlite } from "@electric-sql/pglite";
import { drizzle } from "drizzle-orm/pglite";
import { eq, getTableColumns, getTableName } from "drizzle-orm";
import {
  adminChangeLog, profiles, regattaRaceResults, regattaResultParticipants,
  regattaResults, regattas, sailorClaims, sailors,
} from "@/db/schema";

const mocks = vi.hoisted(() => ({
  db: undefined as unknown,
  getAuthContext: vi.fn(),
  revalidate: vi.fn(),
  beforeTransaction: undefined as (() => Promise<void>) | undefined,
}));

// Every route/claim-access read goes to this in-memory database. No production
// client, environment credentials, network connection, or localhost socket.
vi.mock("@/db", () => ({
  db: new Proxy({}, {
    get: (_, key) => {
      const value = (mocks.db as Record<PropertyKey, unknown>)[key];
      if (key === "transaction") {
        return async (...args: unknown[]) => {
          const before = mocks.beforeTransaction;
          mocks.beforeTransaction = undefined;
          if (before) await before();
          return (value as (...args: unknown[]) => unknown).apply(mocks.db, args);
        };
      }
      return typeof value === "function" ? value.bind(mocks.db) : value;
    },
  }),
}));
vi.mock("@/lib/auth", () => ({
  getAuthContext: mocks.getAuthContext,
  jsonError: (error: unknown) => Response.json({ error: error instanceof Error ? error.message : "Error" }, { status: 400 }),
}));
vi.mock("@/lib/revalidatePublic", () => ({ revalidatePublicRankings: mocks.revalidate }));
vi.mock("@/lib/adminChangeLog", () => ({ logAdminChange: vi.fn().mockResolvedValue({ ok: true }) }));
vi.mock("@/lib/usage", () => ({ trackUsage: vi.fn() }));

import { DELETE, GET, PATCH, POST } from "./route";

const id = (n: number) => `00000000-0000-4000-8000-${String(n).padStart(12, "0")}`;
const USER = id(1);
const MANAGER = id(2);
const SAILOR = id(10);
const REGATTA = id(20);
const RESULT = id(30);
const VERIFIED_AT = new Date("2026-02-12T08:00:00Z");
const EVIDENCE = "https://example.com/results.pdf";
const tables = [profiles, sailors, sailorClaims, regattas, regattaResults, regattaResultParticipants, regattaRaceResults, adminChangeLog];
let database: PGlite;
let testDb: ReturnType<typeof drizzle>;

function request(method: string, body: Record<string, unknown> = {}) {
  return new Request("http://localhost/api/account/results", {
    method, headers: { "Content-Type": "application/json" }, body: JSON.stringify(body),
  });
}
const patch = (body: Record<string, unknown>) => PATCH(request("PATCH", { resultId: RESULT, ...body }));
const remove = () => DELETE(request("DELETE", { resultId: RESULT }));
const create = (body: Record<string, unknown> = {}) => POST(request("POST", {
  sailorId: SAILOR, name: "Club Regatta", date: "2026-04-12", rank: 2, totalFleetSize: 20, ...body,
}));
async function result() {
  return (await testDb.select().from(regattaResults).where(eq(regattaResults.id, RESULT)))[0];
}
async function event() {
  return (await testDb.select().from(regattas).where(eq(regattas.id, REGATTA)))[0];
}
async function verify(evidenceUrl: string | null = EVIDENCE) {
  await testDb.update(regattaResults).set({
    evidenceUrl, evidenceName: evidenceUrl ? "results.pdf" : null,
    evidenceType: evidenceUrl ? "pdf" : null,
    verificationStatus: "verified", verifiedAt: VERIFIED_AT, verifiedBy: USER,
  }).where(eq(regattaResults.id, RESULT));
  await testDb.update(regattas).set({ reviewedAt: VERIFIED_AT }).where(eq(regattas.id, REGATTA));
}
async function removeProvenance() {
  await testDb.delete(adminChangeLog);
}
async function failWrites(table: string, operation: "insert" | "update" | "delete") {
  await database.exec(`
    create function fixture_failure() returns trigger language plpgsql as $$
      begin raise exception 'fixture write failure'; end;
    $$;
    create trigger fixture_failure before ${operation} on ${table}
      for each row execute function fixture_failure();
  `);
}

beforeAll(async () => {
  database = new PGlite();
  testDb = drizzle(database);
  mocks.db = testDb;
  // Use the application's actual column types and only fixture defaults/FKs.
  // No shared migration or runtime schema is changed by these tests.
  for (const table of tables) {
    const columns = Object.values(getTableColumns(table)).map(column => {
      let suffix = "";
      if (column.name === "id") suffix = " primary key default gen_random_uuid()";
      if (["created_at", "updated_at"].includes(column.name)) suffix = " default now()";
      if (column.name === "status") suffix = " default 'draft'";
      if (column.name === "counts_for_ranking") suffix = " default true";
      if (["is_dns", "is_overseas_commitment"].includes(column.name)) suffix = " default false";
      if (column.name === "verification_status") suffix = " default 'self_reported'";
      return `"${column.name}" ${column.getSQLType()}${suffix}`;
    }).join(",");
    await database.exec(`create table "${getTableName(table)}" (${columns})`);
  }
  await database.exec(`
    alter table regatta_results add foreign key (regatta_id) references regattas(id) on delete cascade;
    alter table regatta_result_participants add foreign key (regatta_result_id) references regatta_results(id) on delete cascade;
    alter table regatta_race_results add foreign key (regatta_result_id) references regatta_results(id) on delete cascade;
  `);
});
afterAll(async () => { await database.close(); });
afterEach(() => { vi.unstubAllEnvs(); vi.restoreAllMocks(); });
beforeEach(async () => {
  vi.clearAllMocks();
  mocks.beforeTransaction = undefined;
  mocks.getAuthContext.mockResolvedValue({ userId: USER, email: "parent@example.com", role: "parent" });
  await database.exec(`drop function if exists fixture_failure() cascade; truncate ${tables.map(getTableName).join(",")} cascade`);
  await testDb.insert(profiles).values([
    { id: USER, email: "parent@example.com", fullName: "Parent" },
    { id: MANAGER, email: "manager@example.com", fullName: "Manager" },
  ]);
  await testDb.insert(sailors).values({ id: SAILOR, parentId: USER, name: "Ada Sailor", handle: "ada", sailNumber: "115", club: "CSC" });
  await testDb.insert(regattas).values({
    id: REGATTA, name: "Langkawi Regatta", slug: "log-langkawi-regatta-2026-02-10",
    date: "2026-02-10", totalFleetSize: 45, geography: "MAS", boatClass: "Optimist", division: "Open", countsForRanking: false,
  });
  await testDb.insert(regattaResults).values({ id: RESULT, sailorId: SAILOR, regattaId: REGATTA, rank: 2, nettScore: 10, totalScore: 15 });
  await testDb.insert(regattaResultParticipants).values({
    id: id(40), regattaResultId: RESULT, sailorId: SAILOR,
    sourceName: "Ada Sailor", displayOrder: 1, role: "solo", matchStatus: "matched", rankingCredit: false,
  });
  await testDb.insert(adminChangeLog).values({
    actorUserId: USER, action: "result.personal.create", entityType: "regatta_result", entityId: RESULT,
    summary: "Created personal result", source: "/api/account/results",
    details: { identifiers: { regattaId: REGATTA, sailorId: SAILOR } },
  });
});

describe("/api/account/results POST", () => {
  it.each([
    [{ evidenceUrl: EVIDENCE }, "pending_review", "pdf"],
    [{ officialUrl: "https://example.com/official" }, "pending_review", "link"],
    [{}, "self_reported", null],
    [{ evidenceUrl: "https://example.com/document.pdf?token=fixture" }, "pending_review", "pdf"],
  ])("creates the expected evidence state for %j", async (body, status, type) => {
    const response = await create(body);
    expect(response.status).toBe(200);
    const data = await response.json();
    expect(data.entry.canEditPersonalResult).toBe(true);
    expect(data.result).toMatchObject({ verificationStatus: status, evidenceType: type });
    const [participant] = await testDb.select().from(regattaResultParticipants).where(eq(regattaResultParticipants.regattaResultId, data.result.id));
    expect(participant).toMatchObject({ sailorId: SAILOR, sourceName: "Ada Sailor", rankingCredit: false, role: "solo" });
    const [provenance] = await testDb.select().from(adminChangeLog).where(eq(adminChangeLog.entityId, data.result.id));
    expect(provenance).toMatchObject({
      actorUserId: USER, action: "result.personal.create", source: "/api/account/results",
      details: { identifiers: { regattaId: data.regatta.id, sailorId: SAILOR } },
    });
    expect((await PATCH(request("PATCH", { resultId: data.result.id, rank: 3 }))).status).toBe(200);
  });

  it("keeps a family upload off ranking even if the client asks for ranking", async () => {
    const response = await create({ countsForRanking: true });
    expect(response.status).toBe(200);
    const data = await response.json();
    const [created] = await testDb.select().from(regattas).where(eq(regattas.id, data.regatta.id));
    expect(created.countsForRanking).toBe(false);
    expect(created.slug.startsWith("log-")).toBe(true);
  });

  it.each(["regatta_results", "regatta_result_participants", "admin_change_log"])("rolls back the entire creation when %s fails", async (table) => {
    await failWrites(table, "insert");
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    const response = await create();
    expect(response.status).toBe(400);
    expect(await testDb.select().from(regattas)).toHaveLength(1);
    expect(await testDb.select().from(regattaResults)).toHaveLength(1);
    expect(await testDb.select().from(regattaResultParticipants)).toHaveLength(1);
    expect(await testDb.select().from(adminChangeLog)).toHaveLength(1);
    expect(mocks.revalidate).not.toHaveBeenCalled();
  });

  it("rejects unsafe evidence without creating anything", async () => {
    expect((await create({ evidenceUrl: "javascript:alert(1)" })).status).toBe(400);
    expect(await testDb.select().from(regattas)).toHaveLength(1);
  });
});

describe("/api/account/results PATCH", () => {
  it("denies score/event editing of a shared imported non-ranking result", async () => {
    await removeProvenance();
    await testDb.update(regattas).set({ slug: "snsc-2026-shared-import", status: "published" }).where(eq(regattas.id, REGATTA));
    await verify();
    expect((await patch({ rank: 3, name: "Renamed by sailor", date: "2026-05-01", evidenceUrl: "https://example.com/new.pdf" })).status).toBe(403);
    expect(await result()).toMatchObject({ rank: 2, verificationStatus: "verified", evidenceUrl: EVIDENCE });
    expect(await event()).toMatchObject({ name: "Langkawi Regatta", date: "2026-02-10" });
    expect(mocks.revalidate).not.toHaveBeenCalled();
  });

  it.each(["rank", "nettScore", "totalScore"])("denies imported %s changes even with a log-like slug", async (field) => {
    await removeProvenance();
    expect((await patch({ [field]: 50 })).status).toBe(403);
    expect(await result()).toMatchObject({ rank: 2, nettScore: 10, totalScore: 15 });
  });

  it("uses explicit creation provenance even after a personal slug is renamed", async () => {
    await testDb.update(regattas).set({ slug: "renamed-personal-event" }).where(eq(regattas.id, REGATTA));
    expect((await patch({ rank: 3, name: "Personal event" })).status).toBe(200);
    expect(await result()).toMatchObject({ rank: 3 });
    expect(await event()).toMatchObject({ name: "Personal event" });
  });

  it("recognizes existing successful POST activity provenance", async () => {
    await testDb.update(adminChangeLog).set({ action: "user.results.saved", entityType: "results" });
    expect((await patch({ rank: 3 })).status).toBe(200);
  });

  it.each([
    { action: "user.results.updated", entityType: "results" },
    { source: "/api/admin/results" },
    { entityId: id(31) },
    { actorUserId: null },
    { details: { identifiers: { regattaId: id(21), sailorId: SAILOR } } },
    { details: { identifiers: { regattaId: REGATTA, sailorId: id(11) } } },
  ])("fails closed for mismatched creation provenance %j", async (values) => {
    await testDb.update(adminChangeLog).set(values);
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await remove()).status).toBe(403);
  });

  it.each([
    { eventId: id(60) },
    { officialResultsUrl: "https://organizer.example.com/final.pdf" },
    { officialResultsSourceName: "Organiser final results" },
  ])("protects converted/imported events despite prior personal provenance %j", async (values) => {
    await testDb.update(regattas).set(values).where(eq(regattas.id, REGATTA));
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await remove()).status).toBe(403);
  });

  it("protects organiser race scores despite prior personal provenance", async () => {
    await testDb.insert(regattaRaceResults).values({ regattaResultId: RESULT, raceNumber: 1, score: 2, rawValue: "2", discarded: false });
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await remove()).status).toBe(403);
    expect(await testDb.select().from(regattaRaceResults)).toHaveLength(1);
  });

  it("allows an authorized manager to submit evidence for an imported non-ranking result with unchanged echoed facts", async () => {
    await removeProvenance();
    await verify();
    expect((await patch({
      rank: "2", nettScore: "10", totalScore: "15", name: "Langkawi Regatta", date: "2026-02-10",
      endDate: null, venue: "", division: "Open", totalFleetSize: "45", geography: "mas", boatClass: "Optimist",
      evidenceUrl: "https://example.com/new.pdf", evidenceNotes: "New corroboration",
    })).status).toBe(200);
    expect(await result()).toMatchObject({ rank: 2, nettScore: 10, totalScore: 15, verificationStatus: "pending_review", verifiedAt: null, verifiedBy: null });
    expect((await event()).reviewedAt).toEqual(VERIFIED_AT);
  });

  it("preserves imported verification when all submitted facts are unchanged", async () => {
    await removeProvenance();
    await verify();
    const previous = await result();
    const previousEvent = await event();
    expect((await patch({
      rank: 2, nettScore: 10, totalScore: 15, name: "Langkawi Regatta", date: "2026-02-10",
      totalFleetSize: 45, geography: "MAS", boatClass: "Optimist", division: "Open",
      evidenceUrl: EVIDENCE, evidenceName: "results.pdf", evidenceType: "pdf", evidenceNotes: null,
    })).status).toBe(200);
    expect(await result()).toEqual(previous);
    expect(await event()).toEqual(previousEvent);
  });

  it("preserves imported DNS/overseas and race metadata in evidence responses", async () => {
    await removeProvenance();
    await testDb.update(regattaResults).set({ isDns: true, isOverseasCommitment: true }).where(eq(regattaResults.id, RESULT));
    await testDb.update(regattas).set({ raceCount: 8 }).where(eq(regattas.id, REGATTA));
    const response = await patch({ evidenceUrl: EVIDENCE });
    expect(response.status).toBe(200);
    expect((await response.json()).entry).toMatchObject({
      isDns: true, isDNS: true, isOverseasCommitment: true, raceCount: 8, canEditPersonalResult: false,
    });
    expect(await result()).toMatchObject({ isDns: true, isOverseasCommitment: true });
  });

  it.each([
    ["rank", 3], ["nettScore", 11], ["totalScore", 16],
    ["name", "Changed event"], ["date", "2026-02-11"], ["endDate", "2026-02-12"],
    ["venue", "Changed venue"], ["division", "Silver"], ["totalFleetSize", 46],
    ["geography", "THA"], ["boatClass", "ILCA 6"],
    ["evidenceUrl", "https://example.com/new.pdf"], ["officialUrl", "https://example.com/official"],
    ["evidenceName", "corrected.pdf"], ["evidenceType", "link"], ["evidenceNotes", "Different division context"],
  ])("invalidates verification when verified fact %s actually changes", async (field, value) => {
    await verify();
    expect((await patch({ [field]: value, evidenceUrl: field === "evidenceUrl" ? value : EVIDENCE })).status).toBe(200);
    expect(await result()).toMatchObject({ verificationStatus: "pending_review", verifiedAt: null, verifiedBy: null });
    expect((await event()).reviewedAt).toBeNull();
  });

  it("invalidates verified scores without evidence to self_reported", async () => {
    await verify(null);
    expect((await patch({ rank: 3 })).status).toBe(200);
    expect(await result()).toMatchObject({ rank: 3, verificationStatus: "self_reported", verifiedAt: null, verifiedBy: null });
    expect((await event()).reviewedAt).toBeNull();
  });

  it("clears review and verifier metadata when all evidence is removed", async () => {
    await verify();
    expect((await patch({ evidenceUrl: null, evidenceName: null, evidenceType: null })).status).toBe(200);
    expect(await result()).toMatchObject({ verificationStatus: "self_reported", verifiedAt: null, verifiedBy: null });
    expect((await event()).reviewedAt).toBeNull();
  });

  it("preserves all verification on an unchanged full-form echo", async () => {
    await verify();
    const previous = await result();
    const previousEvent = await event();
    expect((await patch({
      rank: "2", nettScore: "10", totalScore: "15", name: " Langkawi Regatta ", date: "2026-02-10",
      endDate: null, venue: "", division: "Open", totalFleetSize: "45", geography: "mas", boatClass: "Optimist",
      evidenceUrl: EVIDENCE, officialUrl: null, evidenceName: " results.pdf ", evidenceType: "pdf", evidenceNotes: "",
    })).status).toBe(200);
    expect(await result()).toEqual(previous);
    expect(await event()).toEqual(previousEvent);
  });

  it("preserves verification when legacy public evidence is echoed as the private reader URL", async () => {
    vi.stubEnv("NEXT_PUBLIC_SUPABASE_URL", "https://fixture.supabase.co");
    const path = `${USER}/123_results.pdf`;
    const old = `https://fixture.supabase.co/storage/v1/object/public/regatta-evidence/${path}`;
    await verify(old);
    await testDb.update(regattaResults).set({ officialUrl: old }).where(eq(regattaResults.id, RESULT));
    const previous = await result();
    expect((await patch({ rank: 2, evidenceUrl: `/api/account/evidence?path=${encodeURIComponent(path)}`, officialUrl: `/api/account/evidence?path=${encodeURIComponent(path)}` })).status).toBe(200);
    expect(await result()).toEqual(previous);
  });

  it("does not preserve verification when rank changes and legacy URLs are unchanged", async () => {
    vi.stubEnv("NEXT_PUBLIC_SUPABASE_URL", "https://fixture.supabase.co");
    const path = `${USER}/123_results.pdf`;
    await verify(`https://fixture.supabase.co/storage/v1/object/public/regatta-evidence/${path}`);
    expect((await patch({ rank: 4, evidenceUrl: `/api/account/evidence?path=${encodeURIComponent(path)}` })).status).toBe(200);
    expect(await result()).toMatchObject({ rank: 4, verificationStatus: "pending_review", verifiedAt: null, verifiedBy: null });
  });

  it("keeps the existing fleet size and verification for a blank optional fleet echo", async () => {
    await verify();
    expect((await patch({ totalFleetSize: "" })).status).toBe(200);
    expect(await result()).toMatchObject({ verificationStatus: "verified", verifiedAt: VERIFIED_AT });
    expect((await event()).totalFleetSize).toBe(45);
  });

  it.each(["evidenceUrl", "officialUrl"])("rejects unsafe %s before any write", async (field) => {
    expect((await patch({ rank: 3, [field]: "javascript:alert(1)" })).status).toBe(400);
    expect((await result()).rank).toBe(2);
  });

  it("does not accept client-supplied verification or provenance", async () => {
    await removeProvenance();
    expect((await patch({ ownerCreated: true, verificationStatus: "verified", verifiedBy: USER, rank: 1 })).status).toBe(403);
    expect(await result()).toMatchObject({ rank: 2, verificationStatus: "self_reported" });
  });

  it("denies shared event changes without partially changing the personal result", async () => {
    await testDb.insert(regattaResults).values({ id: id(31), sailorId: id(11), regattaId: REGATTA, rank: 3 });
    expect((await patch({ rank: 4, name: "Renamed shared event" })).status).toBe(403);
    expect((await result()).rank).toBe(2);
    expect((await event()).name).toBe("Langkawi Regatta");
  });

  it("rolls back score and verification changes if the personal regatta write fails", async () => {
    await verify();
    const previous = await result();
    const previousEvent = await event();
    await failWrites("regattas", "update");
    vi.spyOn(console, "error").mockImplementation(() => undefined);
    expect((await patch({ rank: 3, name: "Updated name" })).status).toBe(400);
    expect(await result()).toEqual(previous);
    expect(await event()).toEqual(previousEvent);
    expect(mocks.revalidate).not.toHaveBeenCalled();
  });

  it("rechecks ranking promotion under lock before changing scores", async () => {
    mocks.beforeTransaction = async () => { await testDb.update(regattas).set({ countsForRanking: true }).where(eq(regattas.id, REGATTA)); };
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await result()).rank).toBe(2);
  });

  it("rejects a result reassigned to a different sailor after authorization", async () => {
    mocks.beforeTransaction = async () => { await testDb.update(regattaResults).set({ sailorId: id(11) }).where(eq(regattaResults.id, RESULT)); };
    expect((await patch({ evidenceNotes: "Changed" })).status).toBe(409);
    expect((await result()).evidenceNotes).toBeNull();
  });
});

describe("/api/account/results DELETE", () => {
  it("removes an empty explicitly personal regatta and its result/participants atomically", async () => {
    expect((await remove()).status).toBe(200);
    expect(await testDb.select().from(regattas)).toHaveLength(0);
    expect(await testDb.select().from(regattaResults)).toHaveLength(0);
    expect(await testDb.select().from(regattaResultParticipants)).toHaveLength(0);
  });

  it("denies deleting the last result of a shared imported non-ranking regatta", async () => {
    await removeProvenance();
    await testDb.update(regattas).set({ slug: "snsc-2026-optimist-gold" }).where(eq(regattas.id, REGATTA));
    expect((await remove()).status).toBe(403);
    expect(await testDb.select().from(regattas)).toHaveLength(1);
    expect(await testDb.select().from(regattaResults)).toHaveLength(1);
    expect(await testDb.select().from(regattaResultParticipants)).toHaveLength(1);
  });

  it("does not authorize deletion solely from a log-like slug", async () => {
    await removeProvenance();
    expect((await remove()).status).toBe(403);
    expect(await result()).toBeDefined();
  });

  it("allows a renamed explicitly personal result to be deleted", async () => {
    await testDb.update(regattas).set({ slug: "renamed-personal-event" }).where(eq(regattas.id, REGATTA));
    expect((await remove()).status).toBe(200);
    expect(await event()).toBeUndefined();
  });

  it("keeps the personal regatta while another result remains", async () => {
    await testDb.insert(regattaResults).values({ id: id(31), sailorId: id(11), regattaId: REGATTA, rank: 3 });
    expect((await remove()).status).toBe(200);
    expect(await event()).toBeDefined();
    expect(await testDb.select().from(regattaResults)).toHaveLength(1);
  });

  it("rolls back result/participant deletion if deleting the empty regatta fails", async () => {
    await failWrites("regattas", "delete");
    expect((await remove()).status).toBe(400);
    expect(await result()).toBeDefined();
    expect(await event()).toBeDefined();
    expect(await testDb.select().from(regattaResultParticipants)).toHaveLength(1);
    expect(mocks.revalidate).not.toHaveBeenCalled();
  });

  it("rechecks an intervening ranking promotion before deleting", async () => {
    mocks.beforeTransaction = async () => { await testDb.update(regattas).set({ countsForRanking: true }).where(eq(regattas.id, REGATTA)); };
    expect((await remove()).status).toBe(403);
    expect(await result()).toBeDefined();
  });
});

describe("manager and admin distinctions", () => {
  it.each(["pending", "rejected"] as const)("denies a %s claimant for editing/deletion/creation", async (status) => {
    mocks.getAuthContext.mockResolvedValue({ userId: MANAGER, role: "sailor" });
    await testDb.insert(sailorClaims).values({ sailorId: SAILOR, requesterId: MANAGER, status });
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await remove()).status).toBe(403);
    expect((await create()).status).toBe(403);
    expect((await result()).rank).toBe(2);
  });

  it("allows an approved manager who is not the original creator to edit a personal log", async () => {
    mocks.getAuthContext.mockResolvedValue({ userId: MANAGER, role: "sailor" });
    await testDb.insert(sailorClaims).values({ sailorId: SAILOR, requesterId: MANAGER, status: "approved" });
    expect((await patch({ rank: 3 })).status).toBe(200);
    expect((await remove()).status).toBe(200);
  });

  it("does not turn an approved manager into an official-import editor", async () => {
    mocks.getAuthContext.mockResolvedValue({ userId: MANAGER, role: "sailor" });
    await testDb.insert(sailorClaims).values({ sailorId: SAILOR, requesterId: MANAGER, status: "approved" });
    await removeProvenance();
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await remove()).status).toBe(403);
    expect((await patch({ evidenceUrl: EVIDENCE })).status).toBe(200);
  });

  it("allows a superadmin to manage a personal log without a claim", async () => {
    mocks.getAuthContext.mockResolvedValue({ userId: MANAGER, role: "superadmin" });
    expect((await patch({ rank: 3 })).status).toBe(200);
    expect((await create()).status).toBe(200);
    expect((await remove()).status).toBe(200);
  });

  it.each(["parent", "superadmin"])("keeps official-import score/deletion changes on the admin workflow for %s", async (role) => {
    mocks.getAuthContext.mockResolvedValue({ userId: USER, role });
    await removeProvenance();
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await remove()).status).toBe(403);
  });

  it.each(["parent", "superadmin"])("lets %s attach evidence to a ranking row without changing the official finish", async (role) => {
    mocks.getAuthContext.mockResolvedValue({ userId: USER, role });
    await testDb.update(regattas).set({ countsForRanking: true }).where(eq(regattas.id, REGATTA));
    await verify();
    await removeProvenance();
    expect((await patch({ rank: 3 })).status).toBe(403);
    expect((await patch({ evidenceUrl: EVIDENCE })).status).toBe(200);
    expect((await remove()).status).toBe(403);
    expect(await result()).toMatchObject({
      rank: 2,
      evidenceUrl: EVIDENCE,
      verificationStatus: "verified",
      verifiedAt: VERIFIED_AT,
    });
  });

  it("requires authentication for all methods", async () => {
    mocks.getAuthContext.mockResolvedValue(null);
    expect((await patch({ rank: 3 })).status).toBe(401);
    expect((await remove()).status).toBe(401);
    expect((await create()).status).toBe(401);
    expect((await GET(new Request(`http://localhost/api/account/results?sailorId=${SAILOR}`))).status).toBe(401);
  });
});

describe("GET results", () => {
  it("returns the managed sailor's results", async () => {
    const response = await GET(new Request(`http://localhost/api/account/results?sailorId=${SAILOR}`));
    expect(response.status).toBe(200);
    expect((await response.json()).results[0]).toMatchObject({ id: RESULT, regattaName: "Langkawi Regatta", rank: 2, canEditPersonalResult: true });
  });

  it("marks imports non-editable without exposing internal provenance fields", async () => {
    await removeProvenance();
    const response = await GET(new Request(`http://localhost/api/account/results?sailorId=${SAILOR}`));
    const row = (await response.json()).results[0];
    expect(row.canEditPersonalResult).toBe(false);
    expect(row).not.toHaveProperty("ownerCreated");
    expect(row).not.toHaveProperty("hasOfficialRaceFacts");
    expect(row).not.toHaveProperty("regattaEventId");
  });

  it("denies unrelated users", async () => {
    mocks.getAuthContext.mockResolvedValue({ userId: MANAGER, role: "parent" });
    expect((await GET(new Request(`http://localhost/api/account/results?sailorId=${SAILOR}`))).status).toBe(403);
  });
});

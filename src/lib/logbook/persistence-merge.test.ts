import { readFileSync } from "node:fs";
import { PGlite } from "@electric-sql/pglite";
import { drizzle } from "drizzle-orm/pglite";
import { getTableConfig, PgDialect, PgTable } from "drizzle-orm/pg-core";
import { is } from "drizzle-orm";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import * as schema from "@/db/schema";

const state = vi.hoisted(() => ({ db: null as unknown, connect: vi.fn() }));
// The real service executes against in-process PGlite only; no live DB/config.
vi.mock("@/db", () => ({ get db() { return state.db; }, databasePool: { connect: state.connect } }));
import { mergeSailors } from "@/lib/mergeSailors";
import { getSailorMergePlan } from "@/lib/sailorMergePlan";
import { createSession, exportLogbook, getSession } from "./service";

const OWNER = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa";
const OTHER = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb";
const KEEP = "11111111-1111-4111-8111-111111111111";
const SOURCE = "22222222-2222-4222-8222-222222222222";
const BOOK = "33333333-3333-4333-8333-333333333333";
const OTHER_BOOK = "44444444-4444-4444-8444-444444444444";
const REGATTA = "55555555-5555-4555-8555-555555555555";
const RESULT = "66666666-6666-4666-8666-666666666666";
const PARTICIPANT = "77777777-7777-4777-8777-777777777777";
const KEY = "88888888-8888-4888-8888-888888888888";
const privateTables = ["private_logbooks", "sailing_sessions", "sailing_session_focus_tags", "sailing_session_result_links", "sailing_session_personal_results"];
const publicTables = Object.values(schema).filter(t => is(t, PgTable) && !privateTables.includes(getTableConfig(t as PgTable).name));
const writes: string[] = [];
let pg: PGlite;
let session: string;

async function snapshot() {
  return Object.fromEntries(await Promise.all(privateTables.map(async table => [table, (await pg.query<{ data: Record<string, unknown> }>(`SELECT to_jsonb(t) AS data FROM ${table} t ORDER BY to_jsonb(t)::text`)).rows.map(row => row.data)])));
}
async function merge() {
  const plan = await getSailorMergePlan(KEEP, SOURCE);
  expect(plan.canMerge).toBe(true);
  return mergeSailors({ keepId: KEEP, mergeId: SOURCE, reviewToken: plan.reviewToken, identityEvidence: "Fixture source name and sail number explicitly match the survivor." });
}

beforeAll(async () => {
  pg = new PGlite();
  await pg.exec("CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role BYPASSRLS;");
  // Public fixture columns/defaults come from the existing schema; private tables
  // MUST come from the actual migration, not generated stand-ins without FKs.
  const dialect = new PgDialect();
  const quote = (value: unknown): string => value === null ? "null" : typeof value === "object" ? quote(JSON.stringify(value)) : typeof value === "string" ? `'${value.replaceAll("'", "''")}'` : String(value);
  for (const table of publicTables) {
    const config = getTableConfig(table as PgTable);
    const columns = config.columns.map(c => `"${c.name}" ${c.getSQLType()}${c.notNull ? " NOT NULL" : ""}${c.default !== undefined ? " DEFAULT " + (typeof c.default === "object" && c.default !== null && "queryChunks" in c.default ? dialect.sqlToQuery(c.default as Parameters<typeof dialect.sqlToQuery>[0]).sql : quote(c.default)) : ""}${c.primary ? " PRIMARY KEY" : ""}${c.isUnique ? " UNIQUE" : ""}`);
    for (const unique of config.uniqueConstraints) columns.push(`UNIQUE (${unique.columns.map(c => `"${c.name}"`).join(",")})`);
    await pg.exec(`CREATE TABLE "${config.name}" (${columns.join(",")})`);
  }
  await pg.exec(`
    ALTER TABLE regatta_results ADD FOREIGN KEY (sailor_id) REFERENCES sailors(id) ON DELETE CASCADE;
    ALTER TABLE regatta_results ADD FOREIGN KEY (regatta_id) REFERENCES regattas(id) ON DELETE CASCADE;
    ALTER TABLE regatta_result_participants ADD FOREIGN KEY (regatta_result_id) REFERENCES regatta_results(id) ON DELETE CASCADE;
    ALTER TABLE regatta_result_participants ADD FOREIGN KEY (sailor_id) REFERENCES sailors(id) ON DELETE SET NULL;
    ALTER TABLE regatta_race_results ADD FOREIGN KEY (regatta_result_id) REFERENCES regatta_results(id) ON DELETE CASCADE;
  `);
  await pg.exec(readFileSync("src/db/migrations/20261203093000_private_logbooks.sql", "utf8"));
  state.db = drizzle(pg, { logger: { logQuery: query => { if (/^(insert|update|delete)/i.test(query)) writes.push(query); } } });
  state.connect.mockImplementation(async () => ({ query: (text: string, values?: unknown[]) => pg.query(text, values), release() {} }));
}, 30000);

beforeEach(async () => {
  await pg.exec("TRUNCATE " + [...publicTables.map(t => `"${getTableConfig(t as PgTable).name}"`), ...privateTables].join(",") + " CASCADE");
  const database = drizzle(pg);
  await database.insert(schema.profiles).values([{ id: OWNER, email: "owner@fixture.test", fullName: "Fixture Owner" }, { id: OTHER, email: "other@fixture.test", fullName: "Fixture Other" }]);
  await database.insert(schema.sailors).values([
    { id: KEEP, name: "Fixture Full Name", handle: "fixture-full", sailNumber: "225207", club: "Club", nationality: "SGP" },
    { id: SOURCE, name: "Fixture", handle: "fixture-short", sailNumber: "225207", club: "Club", nationality: "SGP" },
  ]);
  await database.insert(schema.regattas).values({ id: REGATTA, name: "Fixture event", slug: "fixture-event", date: "2026-01-01", totalFleetSize: 10 });
  await database.insert(schema.regattaResults).values({ id: RESULT, sailorId: SOURCE, regattaId: REGATTA, rank: 2, nettScore: 7, verificationStatus: "verified" });
  await database.insert(schema.regattaResultParticipants).values({ id: PARTICIPANT, sailorId: SOURCE, regattaResultId: RESULT, sourceName: "Fixture original source", displayOrder: 1, role: "solo" });
  await pg.query("INSERT INTO private_logbooks(id,owner_profile_id,connected_sailor_id) VALUES ($1,$2,$3),($4,$5,$6)", [BOOK, OWNER, SOURCE, OTHER_BOOK, OTHER, KEEP]);
  session = (await createSession(OWNER, BOOK, KEY, {
    status: "saved", session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "training", what_happened: "Owner's private reflection.",
    focus_tags: ["starts", "tactics"], personal_result: { label: "Private practice", finish_position: 3, fleet_size: 10 },
  })).session.id;
  // Historic links are seeded directly: new official links still fail closed.
  await pg.query("INSERT INTO sailing_session_result_links(session_id,logbook_id,link_kind,regatta_id,regatta_result_id,linked_sailor_id,participant_id) VALUES ($1,$2,'personal_result',$3,$4,$5,$6)", [session, BOOK, REGATTA, RESULT, SOURCE, PARTICIPANT]);
  writes.length = 0;
});
afterAll(async () => { await pg.close(); });

describe("private FK detachment during actual public identity merge", () => {
  it("detaches only the deleted source identity, preserving diary ownership, content, children and immutable metadata", async () => {
    const before = await snapshot();
    const resourceBefore = (await getSession(OWNER, BOOK, session)).session;
    const outcome = await merge();
    expect(outcome.resultsMoved).toBe(1);
    const after = await snapshot();
    for (const table of ["sailing_sessions", "sailing_session_focus_tags", "sailing_session_personal_results"]) expect(after[table]).toEqual(before[table]);
    expect(after.private_logbooks).toEqual(before.private_logbooks.map((row: Record<string, unknown>) => row.id === BOOK ? { ...row, connected_sailor_id: null } : row));
    expect(after.sailing_session_result_links).toEqual(before.sailing_session_result_links.map((row: Record<string, unknown>) => ({ ...row, linked_sailor_id: null })));
    expect((await pg.query("SELECT id FROM sailors WHERE id=$1", [SOURCE])).rows).toHaveLength(0);
    expect((await pg.query<{ sailor_id: string }>("SELECT sailor_id FROM regatta_results WHERE id=$1", [RESULT])).rows[0].sailor_id).toBe(KEEP);
    expect((await pg.query<{ sailor_id: string }>("SELECT sailor_id FROM regatta_result_participants WHERE id=$1", [PARTICIPANT])).rows[0].sailor_id).toBe(KEEP);
    expect(writes.some(query => /"(?:private_logbooks|sailing_sessions|sailing_session_focus_tags|sailing_session_result_links|sailing_session_personal_results)"/.test(query))).toBe(false);
    expect((await getSession(OWNER, BOOK, session)).session).toEqual(resourceBefore);
    await expect(getSession(OTHER, BOOK, session)).rejects.toMatchObject({ status: 404, code: "NOT_FOUND" });
    const exported = await exportLogbook(OWNER, BOOK);
    expect(exported.sessions[0]).toEqual(resourceBefore);
    expect(JSON.stringify(exported)).not.toMatch(/create_payload_hash|create_request_id|owner_profile_id/);
    expect(exported.sessions[0].result_links[0]).toMatchObject({ available: false, label: null, rank: null, score: null });
  });

  it("rolls back private FK detachment and public movement if the source-delete transaction fails", async () => {
    const before = await snapshot();
    await pg.exec(`CREATE FUNCTION fixture_merge_failure() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'fixture merge rollback'; END; $$;
      CREATE TRIGGER fixture_merge_failure AFTER DELETE ON sailors FOR EACH ROW EXECUTE FUNCTION fixture_merge_failure();`);
    try {
      await expect(merge()).rejects.toMatchObject({ cause: { message: "fixture merge rollback" } });
    } finally {
      await pg.exec("DROP TRIGGER fixture_merge_failure ON sailors; DROP FUNCTION fixture_merge_failure()");
    }
    expect(await snapshot()).toEqual(before);
    expect((await pg.query("SELECT id FROM sailors WHERE id=$1", [SOURCE])).rows).toHaveLength(1);
    expect((await pg.query<{ sailor_id: string }>("SELECT sailor_id FROM regatta_results WHERE id=$1", [RESULT])).rows[0].sailor_id).toBe(SOURCE);
    expect((await pg.query<{ sailor_id: string }>("SELECT sailor_id FROM regatta_result_participants WHERE id=$1", [PARTICIPANT])).rows[0].sailor_id).toBe(SOURCE);
    expect((await pg.query("SELECT id FROM admin_change_log")).rows).toHaveLength(0);
  });
});

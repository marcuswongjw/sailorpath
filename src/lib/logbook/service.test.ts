import { readFileSync } from "node:fs";
import { PGlite } from "@electric-sql/pglite";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
const mocks = vi.hoisted(() => ({ auth: vi.fn(), connect: vi.fn() }));
// No real database module/auth implementation, env loading, credentials or network.
vi.mock("@/db", () => ({ databasePool: { connect: mocks.connect } }));
vi.mock("@/lib/auth", () => ({ getAuthContext: mocks.auth }));
import { GET as books, POST as ensure } from "@/app/api/account/logbooks/route";
import { PATCH as patchBook } from "@/app/api/account/logbooks/[id]/route";
import { GET as list, POST as create } from "@/app/api/account/logbooks/[id]/sessions/route";
import { DELETE as remove, GET as detail, PATCH as patch } from "@/app/api/account/logbooks/[id]/sessions/[sessionId]/route";
import { GET as options } from "@/app/api/account/logbooks/[id]/result-options/route";
import { GET as download } from "@/app/api/account/logbooks/[id]/export/route";
import type { Logbook, SailingSession } from "./types";
const id = (n: number) => `00000000-0000-4000-8000-${String(n).padStart(12, "0")}`;
const OWNER = id(1), OTHER = id(2), SAILOR = id(3), SHEET = id(4), RESULT = id(5), PARTICIPANT = id(6);
const input = { status: "saved", session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "training", what_happened: "Private reflection." };
let database: PGlite;
let book: string;
const rootUrl = "https://sailorpath.test/api/account/logbooks";
function request(method: string, path = "", body?: unknown, headers: Record<string, string> = {}) {
  return new Request(rootUrl + path, { method, headers: { Origin: "https://sailorpath.test", "Content-Type": "application/json", ...headers }, ...(body !== undefined ? { body: JSON.stringify(body) } : {}) });
}
function ctx(sessionId?: string, bookId = book) { return { params: Promise.resolve({ id: bookId, sessionId: sessionId ?? id(999) }) }; }
async function make(body: unknown = input, key = id(100)) {
  const response = await create(request("POST", `/${book}/sessions`, body, { "Idempotency-Key": key }), ctx());
  return { response, body: await response.json() as { session: SailingSession; replayed: boolean } };
}
async function sessionId() {
  const value = await make();
  expect(value.response.status).toBe(201);
  return value.body.session.id;
}
async function sqlReject(text: string, params: unknown[] = []) { await expect(database.query(text, params)).rejects.toThrow(); }
beforeAll(async () => {
  database = new PGlite();
  await database.exec(`
    CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role BYPASSRLS;
    ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon,authenticated,service_role;
    CREATE TABLE profiles(id uuid PRIMARY KEY);
    CREATE TABLE sailors(id uuid PRIMARY KEY,name text NOT NULL,parent_id uuid REFERENCES profiles(id) ON DELETE SET NULL,owner_relation text);
    CREATE TABLE sailor_claims(id uuid PRIMARY KEY,sailor_id uuid REFERENCES sailors(id) ON DELETE CASCADE,requester_id uuid REFERENCES profiles(id),status text,relation text);
    CREATE TABLE regattas(id uuid PRIMARY KEY,name text,status text,entry_type text,reviewed_at timestamptz,counts_for_ranking boolean,official_results_url text);
    CREATE TABLE regatta_results(id uuid PRIMARY KEY,regatta_id uuid REFERENCES regattas(id) ON DELETE CASCADE,sailor_id uuid REFERENCES sailors(id) ON DELETE CASCADE,entry_type text,verification_status text,rank integer,nett_score real);
    CREATE TABLE regatta_result_participants(id uuid PRIMARY KEY,regatta_result_id uuid REFERENCES regatta_results(id) ON DELETE CASCADE,sailor_id uuid REFERENCES sailors(id) ON DELETE SET NULL,match_status text);
  `);
  await database.exec(readFileSync("src/db/migrations/20261203093000_private_logbooks.sql", "utf8"));
  // PGlite has one connection: a FIFO adapter models pool leasing and avoids
  // interleaving BEGIN/COMMIT on that one connection in concurrent route tests.
  let queue = Promise.resolve();
  mocks.connect.mockImplementation(async () => {
    let release!: () => void;
    const previous = queue;
    queue = new Promise<void>((resolve) => { release = resolve; });
    await previous;
    return { query: (text: string, values?: unknown[]) => database.query(text, values), release };
  });
});
beforeEach(async () => {
  mocks.auth.mockReset();
  mocks.auth.mockResolvedValue({ userId: OWNER, role: "sailor" });
  await database.exec("TRUNCATE profiles,sailors,regattas CASCADE");
  await database.query("INSERT INTO profiles VALUES ($1),($2)", [OWNER, OTHER]);
  const response = await ensure(request("POST", "", {}));
  expect(response.status).toBe(200);
  book = ((await response.json()) as { logbook: Logbook }).logbook.id;
});
afterAll(async () => { await database.close(); });

describe("private logbook API with actual migration SQL", () => {
  it("creates a default journal exactly once, including concurrent requests and no-claim users", async () => {
    const results = await Promise.all(Array.from({ length: 4 }, () => ensure(request("POST", "", { title: "Not a second journal" }))));
    expect(results.every((r) => r.status === 200)).toBe(true);
    expect((await database.query("SELECT id FROM private_logbooks")).rows).toHaveLength(1);
    const response = await books(request("GET"));
    expect(response.headers.get("cache-control")).toBe("private, no-store");
    expect((await response.json()).logbooks[0].title).toBe("My logbook");
  });
  it("creates, reads, paginates and exports optional private children without create hashes", async () => {
    const created = await make({ ...input, focus_tags: ["starts", "tactics"], personal_result: { label: "Practice", finish_position: 2, fleet_size: 10 } });
    expect(created.response.status).toBe(201);
    expect(created.body.session.personal_result?.provenance).toBe("self_reported");
    expect(created.body.session.focus_tags).toEqual(["starts", "tactics"]);
    expect(JSON.stringify(created.body)).not.toMatch(/create_payload_hash|create_request_id|owner_profile_id/);
    await make({ ...input, status: "draft", session_date: null, session_type: null, what_happened: null }, id(101));
    const saved = await list(request("GET", `/${book}/sessions?limit=1`), ctx());
    expect((await saved.json()).sessions).toHaveLength(1);
    const drafts = await list(request("GET", `/${book}/sessions?status=draft`), ctx());
    expect((await drafts.json()).sessions[0].status).toBe("draft");
    const exported = await download(request("GET", `/${book}/export`), ctx());
    expect(exported.headers.get("content-disposition")).toContain("attachment");
    const content = JSON.stringify(await exported.json());
    expect(content).toContain('"status":"draft"');
    expect(content).not.toMatch(/create_payload_hash|create_request_id|owner_profile_id/);
  });
  it("replays the original create as the current edited resource, but rejects changed payloads", async () => {
    const first = await make();
    const updated = await patch(request("PATCH", "", { expected_revision: 1, what_happened: "Newer private reflection." }), ctx(first.body.session.id));
    expect(updated.status).toBe(200);
    const replay = await make({ ...input });
    expect(replay.response.status).toBe(200);
    expect(replay.body.replayed).toBe(true);
    expect(replay.body.session.revision).toBe(2);
    expect(replay.body.session.what_happened).toBe("Newer private reflection.");
    const changed = await make({ ...input, what_happened: "Different first payload." });
    expect(changed.response.status).toBe(409);
    expect((await database.query("SELECT id FROM sailing_sessions")).rows).toHaveLength(1);
  });
  it("replays a create across UUID path and request-key casing after later edits", async () => {
    const letterBook = "abcdefab-cdef-4abc-8def-abcdefabcdef";
    const key = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb";
    await database.query("INSERT INTO private_logbooks(id,owner_profile_id,subject_kind,subject_label) VALUES ($1,$2,'dependent','Private context')", [letterBook, OWNER]);
    book = letterBook;
    const created = await create(request("POST", `/${book.toUpperCase()}/sessions`, input, { "Idempotency-Key": key.toUpperCase() }), ctx(undefined, book.toUpperCase()));
    expect(created.status).toBe(201);
    const session = (await created.json()).session as SailingSession;
    const updated = await patch(request("PATCH", "", { expected_revision: 1, what_happened: "Later reflection." }), ctx(session.id));
    expect(updated.status).toBe(200);
    const replay = await make(input, key);
    expect(replay.response.status).toBe(200);
    expect(replay.body).toEqual({ session: (await updated.json()).session, replayed: true });
    expect((await make({ ...input, what_happened: "Different original." }, key)).response.status).toBe(409);
    expect((await database.query("SELECT id FROM sailing_sessions WHERE logbook_id=$1", [book])).rows).toHaveLength(1);
  });
  it("serializes parallel same-key creation without duplicates; same-date different keys remain distinct", async () => {
    const results = await Promise.all([make(), make()]);
    expect(results.map((v) => v.response.status).sort()).toEqual([200, 201]);
    expect(results[0].body.session.id).toBe(results[1].body.session.id);
    expect((await make(input, id(101))).response.status).toBe(201);
  });
  it("applies child-only changes through session CAS; stale patch and delete cannot mutate", async () => {
    const session = await sessionId();
    const changed = await patch(request("PATCH", "", { expected_revision: 1, focus_tags: ["upwind"], personal_result: { finish_position: 3 } }), ctx(session));
    expect(changed.status).toBe(200);
    expect((await changed.json()).session.revision).toBe(2);
    expect((await patch(request("PATCH", "", { expected_revision: 1, focus_tags: [] }), ctx(session))).status).toBe(409);
    expect((await remove(request("DELETE", "", { expected_revision: 1 }), ctx(session))).status).toBe(409);
    const current = await detail(request("GET"), ctx(session));
    expect((await current.json()).session.focus_tags).toEqual(["upwind"]);
    const clear = await patch(request("PATCH", "", { expected_revision: 2, focus_tags: [], personal_result: null }), ctx(session));
    expect(clear.status).toBe(200);
    expect((await remove(request("DELETE", "", { expected_revision: 3 }), ctx(session))).status).toBe(200);
    expect((await detail(request("GET"), ctx(session))).status).toBe(404);
    expect((await database.query("SELECT * FROM sailing_session_personal_results")).rows).toHaveLength(0);
  });
  it("finalizes one draft and forbids saved-to-draft reopening", async () => {
    const created = await make({ ...input, status: "draft", session_date: null, session_type: null, what_happened: null });
    const session = created.body.session.id;
    expect((await patch(request("PATCH", "", { expected_revision: 1, status: "saved" }), ctx(session))).status).toBe(422);
    expect((await patch(request("PATCH", "", { ...input, expected_revision: 1 }), ctx(session))).status).toBe(200);
    expect((await patch(request("PATCH", "", { expected_revision: 2, status: "draft" }), ctx(session))).status).toBe(422);
  });
  it.each(["parent", "coach", "superadmin", "sailor"])("does not grant %s access to another account's diary", async (role) => {
    const session = await sessionId();
    mocks.auth.mockResolvedValue({ userId: OTHER, role });
    const responses = await Promise.all([
      list(request("GET"), ctx()), detail(request("GET"), ctx(session)), download(request("GET"), ctx()), options(request("GET"), ctx()),
      patchBook(request("PATCH", "", { title: "Stolen" }), ctx()), create(request("POST", "", input, { "Idempotency-Key": id(103) }), ctx()),
      patch(request("PATCH", "", { expected_revision: 1, next_action: "Stolen" }), ctx(session)), remove(request("DELETE", "", { expected_revision: 1 }), ctx(session)),
    ]);
    expect(responses.every((r) => r.status === 404)).toBe(true);
    expect(responses.every((r) => r.headers.get("cache-control") === "private, no-store")).toBe(true);
    expect((await (await books(request("GET"))).json()).logbooks).toEqual([]);
  });
  it("rejects a nested session under the wrong owned logbook", async () => {
    const session = await sessionId();
    await database.query("INSERT INTO private_logbooks(id,owner_profile_id,subject_kind,subject_label) VALUES ($1,$2,'dependent','Future context')", [id(9), OWNER]);
    expect((await detail(request("GET"), ctx(session, id(9)))).status).toBe(404);
    expect((await patch(request("PATCH", "", { expected_revision: 1, what_happened: "Wrong" }), ctx(session, id(9)))).status).toBe(404);
  });
  it("allows only current self identity evidence and fails closed on official targets", async () => {
    await database.query("INSERT INTO sailors VALUES ($1,'Self',$2,'parent')", [SAILOR, OWNER]);
    expect((await patchBook(request("PATCH", "", { connected_sailor_id: SAILOR }), ctx())).status).toBe(422);
    await database.query("INSERT INTO sailor_claims VALUES ($1,$2,$3,'approved','sailor')", [id(30), SAILOR, OWNER]);
    expect((await patchBook(request("PATCH", "", { connected_sailor_id: SAILOR }), ctx())).status).toBe(200);
    let response = await options(request("GET", `/${book}/result-options?q=Race`), ctx());
    expect(await response.json()).toEqual({ identities: [{ id: SAILOR, name: "Self" }], sheets: [], results: [] });
    await database.query("UPDATE sailor_claims SET status='rejected' WHERE id=$1", [id(30)]);
    response = await options(request("GET"), ctx());
    expect((await response.json()).identities).toEqual([]);
    const linked = await make({ ...input, result_links: [{ link_kind: "personal_result", regatta_id: SHEET, regatta_result_id: RESULT }] });
    expect(linked.response.status).toBe(422);
    expect((await database.query("SELECT id FROM sailing_sessions")).rows).toHaveLength(0);
  });
  it("fails closed on conflicting self claims even with ownership", async () => {
    await database.query("INSERT INTO sailors VALUES ($1,'Self',$2,'sailor')", [SAILOR, OWNER]);
    await database.query("INSERT INTO sailor_claims VALUES ($1,$2,$3,'approved','sailor')", [id(30), SAILOR, OTHER]);
    expect((await patchBook(request("PATCH", "", { connected_sailor_id: SAILOR }), ctx())).status).toBe(422);
    expect((await (await options(request("GET"), ctx())).json()).identities).toEqual([]);
  });
  it("keeps diary and link records after public targets disappear; export never snapshots official scores", async () => {
    const session = await sessionId();
    await database.query("INSERT INTO sailors VALUES ($1,'Self',$2,'sailor')", [SAILOR, OWNER]);
    await database.query("UPDATE private_logbooks SET connected_sailor_id=$1 WHERE id=$2", [SAILOR, book]);
    await database.query("INSERT INTO regattas VALUES ($1,'Official','published','crew',now(),false,'https://example.com/results')", [SHEET]);
    await database.query("INSERT INTO regatta_results VALUES ($1,$2,$3,'crew','verified',2,7.0)", [RESULT, SHEET, SAILOR]);
    await database.query("INSERT INTO regatta_result_participants VALUES ($1,$2,$3,'matched')", [PARTICIPANT, RESULT, SAILOR]);
    await database.query("INSERT INTO sailing_session_result_links(session_id,logbook_id,link_kind,regatta_id,regatta_result_id,linked_sailor_id,participant_id) VALUES ($1,$2,'personal_result',$3,$4,$5,$6)", [session, book, SHEET, RESULT, SAILOR, PARTICIPANT]);
    let current = await detail(request("GET"), ctx(session));
    expect((await current.json()).session.result_links[0]).toMatchObject({ available: false, rank: null, score: null });
    expect((await patch(request("PATCH", "", { expected_revision: 1, next_action: "Keep reflecting" }), ctx(session))).status).toBe(200);
    await database.query("DELETE FROM sailors WHERE id=$1", [SAILOR]);
    await database.query("DELETE FROM regattas WHERE id=$1", [SHEET]);
    current = await detail(request("GET"), ctx(session));
    const value = (await current.json()).session;
    expect(value.what_happened).toBe(input.what_happened);
    expect(value.result_links[0]).toMatchObject({ regatta_id: null, regatta_result_id: null, available: false });
    expect((await (await download(request("GET"), ctx())).json()).sessions[0].result_links[0].score).toBeNull();
  });
  it("enforces database CHECKs, composite children, and immutable create metadata", async () => {
    const session = await sessionId();
    await database.query("INSERT INTO private_logbooks(id,owner_profile_id) VALUES ($1,$2)", [id(9), OTHER]);
    await sqlReject("INSERT INTO sailing_session_focus_tags VALUES ($1,$2,1,'starts')", [session, id(9)]);
    await sqlReject("INSERT INTO sailing_session_focus_tags VALUES ($1,$2,4,'starts')", [session, book]);
    await sqlReject("INSERT INTO sailing_session_personal_results(session_id,logbook_id,finish_position,fleet_size) VALUES ($1,$2,5,4)", [session, book]);
    await sqlReject("UPDATE sailing_sessions SET status='draft',revision=revision+1 WHERE id=$1", [session]);
    await sqlReject("UPDATE sailing_sessions SET create_payload_hash=repeat('b',64),revision=revision+1 WHERE id=$1", [session]);
    await sqlReject("UPDATE sailing_sessions SET logbook_id=$2,revision=revision+1 WHERE id=$1", [session, id(9)]);
    await sqlReject("UPDATE sailing_sessions SET duration_minutes=0,revision=revision+1 WHERE id=$1", [session]);
    await sqlReject("UPDATE sailing_sessions SET what_happened=' ',revision=revision+1 WHERE id=$1", [session]);
  });
  it("enables all five RLS tables and revokes direct client grants; RLS denies even accidental SELECT grants", async () => {
    const tables = ["private_logbooks", "sailing_sessions", "sailing_session_focus_tags", "sailing_session_result_links", "sailing_session_personal_results"];
    const secured = await database.query<{ relname: string; relrowsecurity: boolean }>("SELECT relname,relrowsecurity FROM pg_class WHERE relname=ANY($1::text[])", [tables]);
    expect(secured.rows).toHaveLength(5);
    expect(secured.rows.every((r) => r.relrowsecurity)).toBe(true);
    for (const role of ["anon", "authenticated", "service_role"]) {
      for (const table of tables) {
        const grant = await database.query<{ allowed: boolean }>("SELECT has_table_privilege($1,$2,'SELECT,INSERT,UPDATE,DELETE') AS allowed", [role, table]);
        expect(grant.rows[0].allowed).toBe(false);
      }
      await database.exec(`SET ROLE ${role}`);
      try { await sqlReject("SELECT * FROM private_logbooks"); } finally { await database.exec("RESET ROLE"); }
    }
    await sessionId();
    await database.exec("GRANT SELECT ON sailing_sessions TO authenticated; SET ROLE authenticated");
    try { expect((await database.query("SELECT * FROM sailing_sessions")).rows).toEqual([]); }
    finally { await database.exec("RESET ROLE; REVOKE SELECT ON sailing_sessions FROM authenticated"); }
  });
  it("rejects stale account preconditions on reads and writes without trusting the header as ownership", async () => {
    expect((await books(request("GET", "", undefined, { "X-Logbook-Account": OWNER }))).status).toBe(200);
    mocks.auth.mockResolvedValue({ userId: OTHER, role: "superadmin" });
    const staleRead = await books(request("GET", "", undefined, { "X-Logbook-Account": OWNER }));
    expect(staleRead.status).toBe(409);
    expect((await staleRead.json()).code).toBe("ACCOUNT_CHANGED");
    expect((await ensure(request("POST", "", {}, { "X-Logbook-Account": OWNER }))).status).toBe(409);
    expect((await database.query("SELECT id FROM private_logbooks WHERE owner_profile_id=$1", [OTHER])).rows).toHaveLength(0);
    expect((await detail(request("GET", "", undefined, { "X-Logbook-Account": OTHER }), ctx(id(999)))).status).toBe(404);
  });
  it("does not leak database errors or log raw private bodies", async () => {
    const consoleError = vi.spyOn(console, "error").mockImplementation(() => {});
    await database.exec("CREATE FUNCTION fixture_private_failure() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'secret private diary text'; END; $$; CREATE TRIGGER fixture_private_failure BEFORE INSERT ON sailing_sessions FOR EACH ROW EXECUTE FUNCTION fixture_private_failure();");
    try {
      const result = await make();
      expect(result.response.status).toBe(503);
      expect(JSON.stringify(result.body)).not.toContain("secret");
      expect(consoleError).not.toHaveBeenCalled();
    } finally { await database.exec("DROP TRIGGER fixture_private_failure ON sailing_sessions; DROP FUNCTION fixture_private_failure()"); consoleError.mockRestore(); }
  });
  it("fails closed on missing auth/profile and validates CSRF, unknown fields, JSON size and CAS", async () => {
    mocks.auth.mockResolvedValue(null);
    expect((await books(request("GET"))).status).toBe(401);
    mocks.auth.mockRejectedValueOnce(new Error("private provider detail"));
    expect((await books(request("GET"))).status).toBe(503);
    mocks.auth.mockResolvedValue({ userId: OWNER, role: "sailor" });
    for (const origin of ["", "https://evil.test", "null"]) {
      const result = await ensure(request("POST", "", {}, { Origin: origin }));
      expect(result.status).toBe(403);
      expect(result.headers.get("cache-control")).toBe("private, no-store");
    }
    expect((await ensure(request("POST", "", {}, { "Sec-Fetch-Site": "cross-site" }))).status).toBe(403);
    expect((await ensure(request("POST", "", { owner_profile_id: OTHER }))).status).toBe(422);
    expect((await ensure(request("POST", "", {}, { "Content-Type": "text/plain" }))).status).toBe(415);
    expect((await ensure(request("POST", "", { title: "x".repeat(66000) }))).status).toBe(413);
    expect((await remove(request("DELETE", "", {}), ctx())).status).toBe(422);
    mocks.auth.mockResolvedValue({ userId: id(999), role: "sailor" });
    expect((await ensure(request("POST", "", {}))).status).toBe(503);
  });
});

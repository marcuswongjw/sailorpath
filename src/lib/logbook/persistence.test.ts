import { createHash } from "node:crypto";
import { readFileSync } from "node:fs";
import { PGlite } from "@electric-sql/pglite";
import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import type { SessionInput } from "./types";

const mocks = vi.hoisted(() => ({ connect: vi.fn() }));
// No real database module, credentials, environment loading or network.
vi.mock("@/db", () => ({ databasePool: { connect: mocks.connect } }));
import { createPayloadHash, createSession, getSession, updateSession } from "./service";
import { normalizeSession, parseId } from "./validation";

const OWNER = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa";
const OTHER = "eeeeeeee-eeee-4eee-8eee-eeeeeeeeeeee";
const BOOK = "cccccccc-cccc-4ccc-8ccc-cccccccccccc";
const OTHER_BOOK = "dddddddd-dddd-4ddd-8ddd-dddddddddddd";
const KEY = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb";
const OTHER_KEY = "ffffffff-ffff-4fff-8fff-ffffffffffff";
const mixed = (value: string) => [...value].map((c, i) => i % 2 ? c.toUpperCase() : c).join("");
const input = {
  status: "saved", session_date: "2026-01-01", session_timezone: "Asia/Singapore",
  session_type: "training", what_happened: "Private reflection.",
  focus_tags: ["starts", "tactics"], personal_result: { label: "Practice", finish_position: 2, fleet_size: 10 },
};
let db: PGlite;
let failAfterCommit = false;

// Deliberately independent of the production helper: seed real pre-fix metadata.
function legacyHash(owner: string, book: string, body: Required<SessionInput>) {
  return createHash("sha256").update(JSON.stringify({ version: 1, method: "POST", owner, book, input: body })).digest("hex");
}
async function metadata(session: string) {
  return (await db.query<{ logbook_id: string; create_request_id: string; create_payload_hash: string }>("SELECT logbook_id,create_request_id,create_payload_hash FROM sailing_sessions WHERE id=$1", [session])).rows[0];
}
async function seedLegacy(owner: string, book: string, body: unknown) {
  const normalized = normalizeSession(body);
  const hash = legacyHash(owner, book, normalized);
  const columns = Object.keys(normalized).filter((key) => !["focus_tags", "personal_result", "result_links"].includes(key));
  const values = columns.map((key) => normalized[key as keyof typeof normalized]);
  const result = await db.query<{ id: string }>(`INSERT INTO sailing_sessions(logbook_id,create_request_id,create_payload_hash,${columns.join(",")}) VALUES ($1,$2,$3,${values.map((_, i) => `$${i + 4}`).join(",")}) RETURNING id`, [book, KEY, hash, ...values]);
  return { id: result.rows[0].id, hash };
}

beforeAll(async () => {
  db = new PGlite();
  await db.exec(`
    CREATE ROLE anon; CREATE ROLE authenticated; CREATE ROLE service_role BYPASSRLS;
    CREATE TABLE profiles(id uuid PRIMARY KEY);
    CREATE TABLE sailors(id uuid PRIMARY KEY,name text,parent_id uuid,owner_relation text);
    CREATE TABLE sailor_claims(id uuid PRIMARY KEY,sailor_id uuid,requester_id uuid,status text,relation text);
    CREATE TABLE regattas(id uuid PRIMARY KEY);
    CREATE TABLE regatta_results(id uuid PRIMARY KEY);
    CREATE TABLE regatta_result_participants(id uuid PRIMARY KEY);
  `);
  await db.exec(readFileSync("src/db/migrations/20261203093000_private_logbooks.sql", "utf8"));
  // One in-process connection; this adapter is not an independent-session race test.
  let queue = Promise.resolve();
  mocks.connect.mockImplementation(async () => {
    let release!: () => void;
    const previous = queue;
    queue = new Promise<void>((resolve) => { release = resolve; });
    await previous;
    return {
      query: async (text: string, values?: unknown[]) => {
        const result = await db.query(text, values);
        if (text === "COMMIT" && failAfterCommit) {
          failAfterCommit = false;
          throw new Error("fixture: acknowledgment lost after commit");
        }
        return result;
      },
      release,
    };
  });
});
beforeEach(async () => {
  failAfterCommit = false;
  await db.exec("TRUNCATE profiles CASCADE");
  await db.query("INSERT INTO profiles VALUES ($1),($2)", [OWNER, OTHER]);
  await db.query("INSERT INTO private_logbooks(id,owner_profile_id) VALUES ($1,$2),($3,$4)", [BOOK, OWNER, OTHER_BOOK, OTHER]);
});
afterAll(async () => { await db.close(); });

describe("immutable create identity with actual private migration SQL", () => {
  it.each([
    [OWNER, BOOK], [OWNER.toUpperCase(), BOOK], [OWNER, BOOK.toUpperCase()],
    [OWNER.toUpperCase(), BOOK.toUpperCase()], [mixed(OWNER), mixed(BOOK)],
  ])("stores canonical new scope hashes and replays all UUID spellings: %s / %s", async (owner, book) => {
    // Leave parser behavior unchanged; canonicalization belongs to hash scopes only.
    expect(parseId(book)).toBe(book);
    const normalized = normalizeSession(input);
    const expected = legacyHash(OWNER, BOOK, normalized);
    expect(createPayloadHash(owner, book, normalized)).toBe(expected);
    const created = await createSession(owner, parseId(book), KEY, input);
    const originalMetadata = await metadata(created.session.id);
    expect(originalMetadata.create_payload_hash).toBe(expected);
    for (const [retryOwner, retryBook] of [[OWNER, BOOK], [OWNER.toUpperCase(), BOOK.toUpperCase()], [mixed(OWNER), mixed(BOOK)]]) {
      const replay = await createSession(retryOwner, parseId(retryBook), KEY.toUpperCase(), input);
      expect(replay).toEqual({ session: created.session, replayed: true });
    }
    expect(await metadata(created.session.id)).toEqual(originalMetadata);
    expect((await db.query("SELECT id FROM sailing_sessions")).rows).toHaveLength(1);
  });

  it("replays a new initial draft across casing changes after scalar and child edits", async () => {
    const original = { ...input, status: "draft", session_date: null, session_type: null, what_happened: null, focus_tags: [], personal_result: null };
    const created = await createSession(mixed(OWNER), mixed(BOOK), KEY, original);
    const initialMetadata = await metadata(created.session.id);
    const edited = await updateSession(OWNER, BOOK, created.session.id, { ...normalizeSession(input), expected_revision: 1 });
    const replay = await createSession(OWNER.toUpperCase(), BOOK.toUpperCase(), KEY.toUpperCase(), original);
    expect(replay).toEqual({ session: edited.session, replayed: true });
    expect(replay.session.revision).toBe(2);
    expect(replay.session.focus_tags).toEqual(input.focus_tags);
    expect(await metadata(created.session.id)).toEqual(initialMetadata);
    await expect(createSession(OWNER, BOOK, KEY, input)).rejects.toMatchObject({ status: 409, code: "IDEMPOTENCY_PAYLOAD_CONFLICT" });
  });

  it.each([
    [OWNER, BOOK], [OWNER.toUpperCase(), BOOK], [OWNER, BOOK.toUpperCase()],
    [OWNER.toUpperCase(), BOOK.toUpperCase()], [mixed(OWNER), mixed(BOOK)],
  ])("preserves legacy immutable hashes and original-spelling retries after edits: %s / %s", async (owner, book) => {
    const original = { ...input, status: "draft", session_date: null, session_type: null, what_happened: null, focus_tags: [], personal_result: null };
    const seeded = await seedLegacy(owner, book, original);
    const initialMetadata = await metadata(seeded.id);
    const edited = await updateSession(OWNER, BOOK, seeded.id, { ...normalizeSession(input), expected_revision: 1 });
    const replay = await createSession(owner, parseId(book), KEY.toUpperCase(), original);
    expect(replay).toEqual({ session: edited.session, replayed: true });
    expect(await metadata(seeded.id)).toEqual(initialMetadata);
    expect(initialMetadata.create_payload_hash).toBe(seeded.hash);
    for (const scope of [[owner, book], [OWNER, BOOK], [OWNER.toUpperCase(), BOOK.toUpperCase()]]) {
      await expect(createSession(scope[0], scope[1], KEY, input)).rejects.toMatchObject({ status: 409, code: "IDEMPOTENCY_PAYLOAD_CONFLICT" });
    }
    expect(await metadata(seeded.id)).toEqual(initialMetadata);
  });

  it("keeps changed scalar, child contents and array order distinct from the original request", async () => {
    const created = await createSession(OWNER, BOOK, KEY, input);
    for (const changed of [
      { ...input, what_happened: "Changed" }, { ...input, focus_tags: ["tactics", "starts"] },
      { ...input, personal_result: { ...input.personal_result, finish_position: 3 } },
    ]) {
      await expect(createSession(mixed(OWNER), mixed(BOOK), KEY, changed)).rejects.toMatchObject({ status: 409, code: "IDEMPOTENCY_PAYLOAD_CONFLICT" });
    }
    expect((await getSession(OWNER, BOOK, created.session.id)).session).toEqual(created.session);
    expect((await db.query("SELECT id FROM sailing_sessions")).rows).toHaveLength(1);
  });

  it("retains owned-logbook isolation and UUID request-key scoping", async () => {
    const first = await createSession(OWNER, BOOK, KEY, input);
    await expect(createSession(mixed(OTHER), mixed(BOOK), KEY, input)).rejects.toMatchObject({ status: 404, code: "NOT_FOUND" });
    const ownOther = await createSession(OTHER, OTHER_BOOK, KEY, input);
    const differentKey = await createSession(OWNER, BOOK, OTHER_KEY, input);
    expect(new Set([first.session.id, ownOther.session.id, differentKey.session.id]).size).toBe(3);
    expect(ownOther.replayed).toBe(false);
    expect(differentKey.replayed).toBe(false);
  });

  it("recovers an acknowledged-loss create across changed scope casing without duplicates", async () => {
    failAfterCommit = true;
    await expect(createSession(mixed(OWNER), mixed(BOOK), KEY, input)).rejects.toThrow("acknowledgment lost");
    const replay = await createSession(OWNER, BOOK, KEY.toUpperCase(), input);
    expect(replay.replayed).toBe(true);
    expect((await db.query("SELECT id FROM sailing_sessions")).rows).toHaveLength(1);
  });

  it("rolls back root, first child and request-key reservation when a later create child fails", async () => {
    await db.exec(`CREATE FUNCTION fixture_child_failure() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN IF NEW.slot=2 THEN RAISE EXCEPTION 'fixture failure'; END IF; RETURN NEW; END; $$;
      CREATE TRIGGER fixture_child_failure BEFORE INSERT ON sailing_session_focus_tags FOR EACH ROW EXECUTE FUNCTION fixture_child_failure();`);
    try {
      await expect(createSession(mixed(OWNER), mixed(BOOK), KEY, input)).rejects.toThrow("fixture failure");
      expect((await db.query("SELECT id FROM sailing_sessions")).rows).toHaveLength(0);
      expect((await db.query("SELECT session_id FROM sailing_session_focus_tags")).rows).toHaveLength(0);
    } finally {
      await db.exec("DROP TRIGGER fixture_child_failure ON sailing_session_focus_tags; DROP FUNCTION fixture_child_failure()");
    }
    expect((await createSession(OWNER, BOOK, KEY, input)).replayed).toBe(false);
  });

  it("rolls back revision, scalar and earlier child replacement when a later update child fails", async () => {
    const created = await createSession(OWNER, BOOK, KEY, input);
    const originalMetadata = await metadata(created.session.id);
    await db.exec(`CREATE FUNCTION fixture_personal_failure() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'fixture failure'; END; $$;
      CREATE TRIGGER fixture_personal_failure BEFORE INSERT ON sailing_session_personal_results FOR EACH ROW EXECUTE FUNCTION fixture_personal_failure();`);
    try {
      await expect(updateSession(OWNER, BOOK, created.session.id, { expected_revision: 1, what_happened: "Changed", focus_tags: ["upwind"], personal_result: { finish_position: 3 } })).rejects.toThrow("fixture failure");
    } finally {
      await db.exec("DROP TRIGGER fixture_personal_failure ON sailing_session_personal_results; DROP FUNCTION fixture_personal_failure()");
    }
    expect((await getSession(OWNER, BOOK, created.session.id)).session).toEqual(created.session);
    expect(await metadata(created.session.id)).toEqual(originalMetadata);
  });
});

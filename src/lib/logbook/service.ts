import { createHash } from "node:crypto";
import type { PoolClient, QueryResultRow } from "pg";
import { databasePool } from "@/db";
import type { Logbook, ResultLink, ResultOptions, SailingSession, SessionInput } from "./types";
import { LogbookError, normalizeSession } from "./validation";

const notFound = () => new LogbookError(404, "NOT_FOUND", "Logbook or entry not found.");
const conflict = () => new LogbookError(409, "REVISION_CONFLICT", "This entry changed. Review the latest version before saving.");
const logbookColumns = "b.id, b.title, b.connected_sailor_id, b.created_at, b.updated_at";
const scalarKeys = ["status", "session_date", "session_timezone", "session_type", "what_happened", "next_action", "duration_minutes", "class_key", "location_label", "wind_band", "sea_state", "current_strength", "what_went_well", "what_to_improve"] as const;
type SessionRow = Pick<SailingSession, typeof scalarKeys[number] | "id" | "logbook_id" | "revision" | "created_at" | "updated_at">;
// A SQL date is a calendar value, never a driver-created local-midnight Date.
const sessionColumns = ["id", "logbook_id", "revision", "created_at", "updated_at", ...scalarKeys].map((key) => key === "session_date" ? "s.session_date::text AS session_date" : `s.${key}`).join(", ");
function timestamp(value: unknown): string { return value instanceof Date ? value.toISOString() : String(value); }
function presentLogbook(row: Logbook): Logbook { return { ...row, created_at: timestamp(row.created_at), updated_at: timestamp(row.updated_at) }; }
async function transaction<T>(operation: (client: PoolClient) => Promise<T>): Promise<T> {
  const client = await databasePool.connect();
  try {
    await client.query("BEGIN");
    // Bound lock/statement waits; do not retry ambiguous committed mutations.
    await client.query("SET LOCAL lock_timeout = '5s'");
    await client.query("SET LOCAL statement_timeout = '10s'");
    const value = await operation(client);
    await client.query("COMMIT");
    return value;
  } catch (error) {
    try { await client.query("ROLLBACK"); } catch { /* no private error logging */ }
    throw error;
  } finally { client.release(); }
}
async function ownedBook(client: PoolClient, owner: string, book: string, write = false): Promise<Logbook> {
  const { rows } = await client.query<Logbook>(`SELECT ${logbookColumns} FROM private_logbooks b WHERE b.id=$1 AND b.owner_profile_id=$2 FOR ${write ? "UPDATE" : "SHARE"}`, [book, owner]);
  if (!rows[0]) throw notFound();
  return presentLogbook(rows[0]);
}
async function ownedSession(client: PoolClient, owner: string, book: string, session: string): Promise<SessionRow> {
  const { rows } = await client.query<SessionRow>(`SELECT ${sessionColumns} FROM sailing_sessions s JOIN private_logbooks b ON b.id=s.logbook_id WHERE s.id=$1 AND s.logbook_id=$2 AND b.owner_profile_id=$3`, [session, book, owner]);
  if (!rows[0]) throw notFound();
  return rows[0];
}
/** Current self identity only; no parent/coach/admin management fallback. */
const selfIdentity = `( (s.parent_id=$1 AND s.owner_relation='sailor') OR EXISTS (
  SELECT 1 FROM sailor_claims c WHERE c.sailor_id=s.id AND c.requester_id=$1 AND c.status='approved' AND c.relation='sailor'
)) AND NOT EXISTS (
  SELECT 1 FROM sailor_claims c WHERE c.sailor_id=s.id AND c.requester_id<>$1 AND c.status='approved' AND c.relation='sailor'
) AND NOT (s.owner_relation='sailor' AND s.parent_id IS NOT NULL AND s.parent_id<>$1)`;
async function assertIdentity(client: PoolClient, owner: string, sailor: string) {
  // Lock current evidence while connecting. Later reads always re-evaluate it.
  const { rows } = await client.query(`SELECT s.id FROM sailors s WHERE s.id=$2 AND ${selfIdentity} FOR SHARE OF s`, [owner, sailor]);
  if (!rows[0]) throw new LogbookError(422, "IDENTITY_UNAVAILABLE", "Choose a currently verified self identity.");
  await client.query("SELECT id FROM sailor_claims WHERE sailor_id=$1 FOR SHARE", [sailor]);
}
/**
 * FAIL CLOSED: extraction scans are not row-level import approval, reviewed_at
 * is also used for dismissed personal suggestions, and verified status/URLs/
 * ranking/slug do not prove official origin. Until an authoritative reviewed
 * import-to-result mapping exists, no new official targets are eligible. This
 * intentionally cannot fall back to name matching or a legacy sailor anchor.
 */
function assertOfficialLinks(links: SessionInput["result_links"]) {
  if (links?.length) throw new LogbookError(422, "OFFICIAL_LINK_UNAVAILABLE", "Official result connections are not available yet. Your private entry can be saved without them.", { result_links: "Remove the connection and save your private reflection." });
}
async function hydrate(client: PoolClient, owner: string, row: SessionRow): Promise<SailingSession> {
  const scope = [row.id, row.logbook_id, owner];
  const tags = await client.query<{ focus_tag: SailingSession["focus_tags"][number] }>(`SELECT c.focus_tag FROM sailing_session_focus_tags c JOIN private_logbooks b ON b.id=c.logbook_id WHERE c.session_id=$1 AND c.logbook_id=$2 AND b.owner_profile_id=$3 ORDER BY c.slot`, scope);
  const links = await client.query<Pick<ResultLink, "id" | "link_kind" | "regatta_id" | "regatta_result_id">>(`SELECT c.id, c.link_kind, c.regatta_id, c.regatta_result_id FROM sailing_session_result_links c JOIN private_logbooks b ON b.id=c.logbook_id WHERE c.session_id=$1 AND c.logbook_id=$2 AND b.owner_profile_id=$3 ORDER BY c.created_at,c.id`, scope);
  const personal = await client.query<NonNullable<SailingSession["personal_result"]>>(`SELECT c.label, c.finish_position, c.fleet_size, c.provenance FROM sailing_session_personal_results c JOIN private_logbooks b ON b.id=c.logbook_id WHERE c.session_id=$1 AND c.logbook_id=$2 AND b.owner_profile_id=$3`, scope);
  return {
    ...row, session_date: row.session_date ? String(row.session_date).slice(0, 10) : null,
    created_at: timestamp(row.created_at), updated_at: timestamp(row.updated_at),
    focus_tags: tags.rows.map((t) => t.focus_tag), personal_result: personal.rows[0] ?? null,
    // Recomputed on every read; no permanent badge or stale copied score.
    result_links: links.rows.map((l) => ({ ...l, available: false, label: null, rank: null, score: null })),
  };
}
async function replaceChildren(client: PoolClient, owner: string, book: string, session: string, input: Partial<SessionInput>) {
  const scope = [session, book, owner];
  // All private child statements join the owner, even after the root lock.
  if (input.focus_tags !== undefined) {
    await client.query("DELETE FROM sailing_session_focus_tags c USING private_logbooks b WHERE c.session_id=$1 AND c.logbook_id=$2 AND b.id=c.logbook_id AND b.owner_profile_id=$3", scope);
    for (const [index, tag] of input.focus_tags.entries()) {
      await client.query("INSERT INTO sailing_session_focus_tags(session_id,logbook_id,slot,focus_tag) SELECT s.id,s.logbook_id,$4,$5 FROM sailing_sessions s JOIN private_logbooks b ON b.id=s.logbook_id WHERE s.id=$1 AND s.logbook_id=$2 AND b.owner_profile_id=$3", [...scope, index + 1, tag]);
    }
  }
  if (input.result_links !== undefined) {
    assertOfficialLinks(input.result_links);
    await client.query("DELETE FROM sailing_session_result_links c USING private_logbooks b WHERE c.session_id=$1 AND c.logbook_id=$2 AND b.id=c.logbook_id AND b.owner_profile_id=$3", scope);
  }
  if (input.personal_result !== undefined) {
    await client.query("DELETE FROM sailing_session_personal_results c USING private_logbooks b WHERE c.session_id=$1 AND c.logbook_id=$2 AND b.id=c.logbook_id AND b.owner_profile_id=$3", scope);
    if (input.personal_result) {
      const p = input.personal_result;
      await client.query("INSERT INTO sailing_session_personal_results(session_id,logbook_id,label,finish_position,fleet_size) SELECT s.id,s.logbook_id,$4,$5,$6 FROM sailing_sessions s JOIN private_logbooks b ON b.id=s.logbook_id WHERE s.id=$1 AND s.logbook_id=$2 AND b.owner_profile_id=$3", [...scope, p.label ?? null, p.finish_position, p.fleet_size ?? null]);
    }
  }
}
export async function listLogbooks(owner: string) {
  return transaction(async (client) => {
    const { rows } = await client.query<Logbook>(`SELECT ${logbookColumns} FROM private_logbooks b WHERE b.owner_profile_id=$1 ORDER BY b.created_at,b.id`, [owner]);
    return { logbooks: rows.map(presentLogbook) };
  });
}
export async function ensureLogbook(owner: string, title = "My logbook") {
  return transaction(async (client) => {
    const profile = await client.query("SELECT id FROM profiles WHERE id=$1 FOR KEY SHARE", [owner]);
    if (!profile.rows[0]) throw new LogbookError(503, "PROFILE_UNAVAILABLE", "Your account is not ready yet. Please retry.");
    await client.query("INSERT INTO private_logbooks(owner_profile_id,title) SELECT id,$2 FROM profiles WHERE id=$1 ON CONFLICT (owner_profile_id) WHERE subject_kind='self' DO NOTHING", [owner, title]);
    const { rows } = await client.query<Logbook>(`SELECT ${logbookColumns} FROM private_logbooks b WHERE b.owner_profile_id=$1 AND b.subject_kind='self'`, [owner]);
    return { logbook: presentLogbook(rows[0]) };
  });
}
export async function updateLogbook(owner: string, book: string, patch: { title?: string; connected_sailor_id?: string | null }) {
  return transaction(async (client) => {
    const current = await ownedBook(client, owner, book, true);
    if (patch.connected_sailor_id) await assertIdentity(client, owner, patch.connected_sailor_id);
    const { rows } = await client.query<Logbook>(`UPDATE private_logbooks b SET title=$3,connected_sailor_id=$4,updated_at=now() WHERE b.id=$1 AND b.owner_profile_id=$2 RETURNING ${logbookColumns}`, [book, owner, patch.title ?? current.title, patch.connected_sailor_id === undefined ? current.connected_sailor_id : patch.connected_sailor_id]);
    return { logbook: presentLogbook(rows[0]) };
  });
}
function legacyCreatePayloadHash(owner: string, book: string, input: Required<SessionInput>) {
  return createHash("sha256").update(JSON.stringify({ version: 1, method: "POST", owner, book, input })).digest("hex");
}
export function createPayloadHash(owner: string, book: string, input: Required<SessionInput>) {
  // UUID scope spelling is not content. Keep the v1 envelope/body normalization
  // unchanged so existing lowercase hashes remain compatible without a rewrite.
  return legacyCreatePayloadHash(owner.toLowerCase(), book.toLowerCase(), input);
}
export async function createSession(owner: string, book: string, key: string, raw: unknown) {
  const input = normalizeSession(raw);
  const hash = createPayloadHash(owner, book, input);
  return transaction(async (client) => {
    await ownedBook(client, owner, book, true);
    const previous = await client.query<{ id: string; create_payload_hash: string }>("SELECT s.id,s.create_payload_hash FROM sailing_sessions s JOIN private_logbooks b ON b.id=s.logbook_id WHERE s.logbook_id=$1 AND s.create_request_id=$2 AND b.owner_profile_id=$3", [book, key, owner]);
    if (previous.rows[0]) {
      // Pre-fix hashes included verbatim scope spelling, including mixed case.
      // Check the retry's original spelling too; never rehash the edited resource
      // or mutate immutable metadata. Unknown legacy spelling cannot be recovered
      // from a digest, so it must not be guessed or accepted without a hash match.
      if (previous.rows[0].create_payload_hash !== hash && previous.rows[0].create_payload_hash !== legacyCreatePayloadHash(owner, book, input)) throw new LogbookError(409, "IDEMPOTENCY_PAYLOAD_CONFLICT", "This create key was already used for different content.");
      return { session: await hydrate(client, owner, await ownedSession(client, owner, book, previous.rows[0].id)), replayed: true };
    }
    assertOfficialLinks(input.result_links);
    const values = scalarKeys.map((k) => input[k]);
    const { rows } = await client.query<{ id: string }>(`INSERT INTO sailing_sessions(logbook_id,create_request_id,create_payload_hash,${scalarKeys.join(",")}) SELECT b.id,$3,$4,${values.map((_, i) => `$${i + 5}`).join(",")} FROM private_logbooks b WHERE b.id=$1 AND b.owner_profile_id=$2 RETURNING id`, [book, owner, key, hash, ...values]);
    await replaceChildren(client, owner, book, rows[0].id, input);
    return { session: await hydrate(client, owner, await ownedSession(client, owner, book, rows[0].id)), replayed: false };
  });
}
export async function getSession(owner: string, book: string, session: string) {
  return transaction(async (client) => {
    await ownedBook(client, owner, book);
    return { session: await hydrate(client, owner, await ownedSession(client, owner, book, session)) };
  });
}
export async function listSessions(owner: string, book: string, options: { status: "draft" | "saved"; limit: number; offset: number }) {
  return transaction(async (client) => {
    await ownedBook(client, owner, book);
    const { rows } = await client.query<SessionRow>(`SELECT ${sessionColumns} FROM sailing_sessions s JOIN private_logbooks b ON b.id=s.logbook_id WHERE s.logbook_id=$1 AND b.owner_profile_id=$2 AND s.status=$3 ORDER BY s.session_date DESC NULLS LAST,s.created_at DESC,s.id DESC LIMIT $4 OFFSET $5`, [book, owner, options.status, options.limit + 1, options.offset]);
    const sessions: SailingSession[] = [];
    for (const row of rows.slice(0, options.limit)) sessions.push(await hydrate(client, owner, row));
    return { sessions, has_more: rows.length > options.limit };
  });
}
export async function updateSession(owner: string, book: string, session: string, patch: Partial<SessionInput> & { expected_revision: number }) {
  return transaction(async (client) => {
    await ownedBook(client, owner, book, true);
    const current = await ownedSession(client, owner, book, session);
    if (current.revision !== patch.expected_revision) throw conflict();
    if (current.status === "saved" && patch.status === "draft") throw new LogbookError(422, "STATUS_TRANSITION", "Saved entries cannot become drafts.");
    const { expected_revision, ...changes } = patch;
    // Only scalar state is merged. Unchanged links can survive revoked claims.
    const base = Object.fromEntries(scalarKeys.map((k) => [k, current[k]]));
    const input = normalizeSession({ ...base, ...changes });
    if (changes.result_links !== undefined) assertOfficialLinks(changes.result_links);
    const values = scalarKeys.map((k) => input[k]);
    const updated = await client.query(`UPDATE sailing_sessions s SET ${scalarKeys.map((k, i) => `${k}=$${i + 5}`).join(",")},revision=s.revision+1,updated_at=now() FROM private_logbooks b WHERE s.id=$1 AND s.logbook_id=$2 AND b.id=s.logbook_id AND b.owner_profile_id=$3 AND s.revision=$4 RETURNING s.id`, [session, book, owner, expected_revision, ...values]);
    if (!updated.rows[0]) throw conflict();
    const children: Partial<SessionInput> = {};
    if (changes.focus_tags !== undefined) children.focus_tags = input.focus_tags;
    if (changes.personal_result !== undefined) children.personal_result = input.personal_result;
    if (changes.result_links !== undefined) children.result_links = input.result_links;
    await replaceChildren(client, owner, book, session, children);
    return { session: await hydrate(client, owner, await ownedSession(client, owner, book, session)) };
  });
}
export async function deleteSession(owner: string, book: string, session: string, revision: number) {
  return transaction(async (client) => {
    await ownedBook(client, owner, book, true);
    const current = await ownedSession(client, owner, book, session);
    if (current.revision !== revision) throw conflict();
    const deleted = await client.query("DELETE FROM sailing_sessions s USING private_logbooks b WHERE s.id=$1 AND s.logbook_id=$2 AND b.id=s.logbook_id AND b.owner_profile_id=$3 AND s.revision=$4 RETURNING s.id", [session, book, owner, revision]);
    if (!deleted.rows[0]) throw conflict();
    // Five-table boundary: create-key deduplication ends at hard deletion.
    // Clients must retire/cancel the deleted entry's create key and pending queue.
    return { deleted: true as const };
  });
}
export async function resultOptions(owner: string, book: string, query: string): Promise<ResultOptions> {
  if (query.length > 120) throw new LogbookError(422, "VALIDATION", "Search is too long.");
  return transaction(async (client) => {
    await ownedBook(client, owner, book);
    const { rows } = await client.query<{ id: string; name: string } & QueryResultRow>(`SELECT s.id,s.name FROM sailors s WHERE ${selfIdentity} ORDER BY s.name,s.id`, [owner]);
    // Self identities remain available without q; official data fails closed.
    return { identities: rows, sheets: [], results: [] };
  });
}
export async function exportLogbook(owner: string, book: string) {
  return transaction(async (client) => {
    const logbook = await ownedBook(client, owner, book);
    const { rows } = await client.query<SessionRow>(`SELECT ${sessionColumns} FROM sailing_sessions s JOIN private_logbooks b ON b.id=s.logbook_id WHERE s.logbook_id=$1 AND b.owner_profile_id=$2 ORDER BY s.session_date DESC NULLS LAST,s.created_at DESC,s.id DESC`, [book, owner]);
    const sessions: SailingSession[] = [];
    for (const row of rows) {
      const value = await hydrate(client, owner, row);
      // References, not a snapshot of official labels/ranks/scores.
      value.result_links = value.result_links.map((l) => ({ ...l, label: null, rank: null, score: null }));
      sessions.push(value);
    }
    return { format: "sailorpath.private-logbook.v1", exported_at: new Date().toISOString(), logbook, sessions };
  });
}

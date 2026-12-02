import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { PGlite } from "@electric-sql/pglite";
import { drizzle } from "drizzle-orm/pglite";

const state = vi.hoisted(() => ({ db: null as unknown }));
vi.mock("@/db", () => ({ get db() { return state.db; } }));
vi.mock("@/lib/auth", () => ({
  getAuthContext: vi.fn(),
  requireSuperadmin: vi.fn(),
  jsonError: (error: unknown) => Response.json({
    error: error instanceof Error ? error.message : "Error",
  }, { status: 500 }),
}));
vi.mock("@/lib/notifications", () => ({ notifySuperadminAssignedRoleAccepted: vi.fn().mockResolvedValue(undefined) }));
vi.mock("@/lib/roleChangeNotify", () => ({ notifyAccountRoleChange: vi.fn().mockResolvedValue("sent") }));
vi.mock("@/lib/sailorInviteNotify", () => ({ notifySailorAssignmentInvite: vi.fn().mockResolvedValue("sent") }));
vi.mock("@/lib/coachInviteNotify", () => ({ notifyCoachInvite: vi.fn().mockResolvedValue("sent") }));
vi.mock("@/lib/adminChangeLog", () => ({ logAdminChange: vi.fn().mockResolvedValue(undefined) }));
vi.mock("@/lib/usage", () => ({ trackUsage: vi.fn().mockResolvedValue(undefined) }));
vi.mock("@/lib/revalidatePublic", () => ({ revalidatePublicRankings: vi.fn() }));

import { POST as sailorRespond } from "@/app/api/account/sailor-invites/route";
import { POST as coachRespond } from "@/app/api/account/coach-invites/route";
import { PATCH as sailorReview, POST as sailorAssign } from "@/app/api/admin/claims/route";
import { PATCH as coachReview, POST as coachAdmin } from "@/app/api/admin/coach-access/route";
import { getAuthContext, requireSuperadmin } from "@/lib/auth";
import { notifySuperadminAssignedRoleAccepted } from "@/lib/notifications";
import { notifyAccountRoleChange } from "@/lib/roleChangeNotify";
import { notifyCoachInvite } from "@/lib/coachInviteNotify";
import { notifySailorAssignmentInvite } from "@/lib/sailorInviteNotify";
import { logAdminChange } from "@/lib/adminChangeLog";
import { trackUsage } from "@/lib/usage";
import { revalidatePublicRankings } from "@/lib/revalidatePublic";

const userId = "11111111-1111-4111-8111-111111111111";
const otherId = "22222222-2222-4222-8222-222222222222";
const adminId = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa";
const sailorId = "33333333-3333-4333-8333-333333333333";
const otherSailorId = "44444444-4444-4444-8444-444444444444";
const claimId = "55555555-5555-4555-8555-555555555555";
const requestId = "66666666-6666-4666-8666-666666666666";
const token = "isolated-original-coach-token";
const pg = new PGlite();
const queries: string[] = [];
const testDb = drizzle(pg, { logger: { logQuery(query) { queries.push(query); } } });

beforeAll(async () => {
  // No external database, secrets, filesystem persistence, or listening socket.
  // Deliberately no heard_about column, like the supported legacy claim shape.
  await pg.exec(`
    CREATE TABLE profiles (
      id uuid PRIMARY KEY, email text NOT NULL, full_name text NOT NULL,
      role text NOT NULL DEFAULT 'sailor', created_at timestamp DEFAULT now(),
      updated_at timestamp NOT NULL DEFAULT now()
    );
    CREATE TABLE sailors (
      id uuid PRIMARY KEY, name text NOT NULL, parent_id uuid REFERENCES profiles(id),
      owner_relation text, updated_at timestamp NOT NULL DEFAULT now()
    );
    CREATE TABLE sailor_claims (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(), sailor_id uuid NOT NULL REFERENCES sailors(id),
      requester_id uuid NOT NULL REFERENCES profiles(id), status text NOT NULL DEFAULT 'pending',
      relation text, source text NOT NULL DEFAULT 'user', note text,
      created_at timestamp NOT NULL DEFAULT now(), updated_at timestamp NOT NULL DEFAULT now()
    );
    CREATE TABLE coach_access_requests (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(), requester_id uuid NOT NULL UNIQUE REFERENCES profiles(id),
      status text NOT NULL DEFAULT 'pending', source text NOT NULL DEFAULT 'user', invite_token text UNIQUE,
      requested_at timestamptz NOT NULL DEFAULT now(), reviewed_at timestamptz,
      reviewed_by uuid REFERENCES profiles(id), updated_at timestamptz NOT NULL DEFAULT now()
    );
    CREATE FUNCTION invite_fail_write() RETURNS trigger LANGUAGE plpgsql AS $$
      BEGIN RAISE EXCEPTION 'isolated forced invite write failure'; END;
    $$;
    CREATE FUNCTION invite_skip_write() RETURNS trigger LANGUAGE plpgsql AS $$
      BEGIN RETURN NULL; END;
    $$;
  `);
}, 30000);

beforeEach(async () => {
  vi.clearAllMocks();
  state.db = testDb;
  vi.mocked(getAuthContext).mockResolvedValue({ userId, email: "invited@example.com", role: "sailor" });
  vi.mocked(requireSuperadmin).mockResolvedValue({ userId: adminId, email: "admin@example.com", role: "superadmin" });
  await pg.exec(`
    DROP TRIGGER IF EXISTS invite_fail_write ON profiles;
    DROP TRIGGER IF EXISTS invite_fail_write ON sailors;
    DROP TRIGGER IF EXISTS invite_fail_write ON sailor_claims;
    DROP TRIGGER IF EXISTS invite_fail_write ON coach_access_requests;
    DROP TRIGGER IF EXISTS invite_skip_write ON profiles;
    DROP TRIGGER IF EXISTS invite_skip_write ON sailors;
    DROP TRIGGER IF EXISTS invite_skip_write ON sailor_claims;
    DROP TRIGGER IF EXISTS invite_skip_write ON coach_access_requests;
    TRUNCATE coach_access_requests, sailor_claims, sailors, profiles;
    INSERT INTO profiles (id, email, full_name, role) VALUES
      ('${userId}', 'invited@example.com', 'Invited Parent', 'sailor'),
      ('${otherId}', 'other@example.com', 'Other Parent', 'parent'),
      ('${adminId}', 'admin@example.com', 'Superadmin', 'superadmin');
    INSERT INTO sailors (id, name) VALUES
      ('${sailorId}', 'Invited Sailor'), ('${otherSailorId}', 'Other Sailor');
    INSERT INTO sailor_claims (id, sailor_id, requester_id, status, relation, source)
      VALUES ('${claimId}', '${sailorId}', '${userId}', 'pending', 'parent', 'admin');
    INSERT INTO coach_access_requests (id, requester_id, status, source, invite_token)
      VALUES ('${requestId}', '${userId}', 'pending', 'admin', '${token}');
  `);
  queries.length = 0;
});
afterAll(async () => { await pg.close(); });

function req(body: Record<string, unknown>, method = "POST") {
  return new Request("https://isolated.example/api/invite", {
    method, headers: { "content-type": "application/json" }, body: JSON.stringify(body),
  });
}
const respondSailor = (action = "accept") => sailorRespond(req({ id: claimId, action }));
const respondCoach = (action = "accept", inviteToken = token) => coachRespond(req({ token: inviteToken, action }));
const revokeSailor = () => sailorReview(req({ id: claimId, unclaim: true }, "PATCH"));
const revokeCoach = () => coachAdmin(req({ userId, action: "revoke" }));
const assignCoach = () => coachAdmin(req({ userId, action: "assign" }));
const reviewCoach = (action = "approve") => coachReview(req({ id: requestId, action }, "PATCH"));
const assignSailor = () => sailorAssign(req({ userId, sailorId, relation: "parent" }));

async function saved() {
  const [profile] = (await pg.query<{ role: string }>(`SELECT role FROM profiles WHERE id = '${userId}'`)).rows;
  const [owner] = (await pg.query<{ parent_id: string | null; owner_relation: string | null }>(
    `SELECT parent_id, owner_relation FROM sailors WHERE id = '${sailorId}'`
  )).rows;
  const [claim] = (await pg.query<{ status: string; relation: string | null; requester_id: string }>(
    `SELECT status, relation, requester_id FROM sailor_claims WHERE id = '${claimId}'`
  )).rows;
  const [coach] = (await pg.query<{ status: string; invite_token: string | null; requester_id: string }>(
    `SELECT status, invite_token, requester_id FROM coach_access_requests WHERE id = '${requestId}'`
  )).rows;
  return { profile, owner, claim, coach };
}
function expectNoEffects() {
  for (const effect of [notifySuperadminAssignedRoleAccepted, notifyAccountRoleChange,
    notifyCoachInvite, notifySailorAssignmentInvite, logAdminChange, trackUsage, revalidatePublicRankings]) {
    expect(effect).not.toHaveBeenCalled();
  }
}
async function failWrites(table: string, skip = false) {
  const name = skip ? "invite_skip_write" : "invite_fail_write";
  await pg.exec(`CREATE TRIGGER ${name} BEFORE UPDATE ON ${table} FOR EACH ROW EXECUTE FUNCTION ${name}()`);
}
async function expectRollback(call: () => Promise<Response>) {
  const before = await saved();
  const error = vi.spyOn(console, "error").mockImplementation(() => {});
  try {
    expect((await call()).status).toBe(500);
    expect(await saved()).toEqual(before);
    expectNoEffects();
  } finally { error.mockRestore(); }
}
function deferred() {
  let resolve!: () => void;
  const promise = new Promise<void>(done => { resolve = done; });
  return { promise, resolve };
}

// PGlite runs one session. This controls a genuine SQL transaction schedule at
// the vulnerable discovery -> lock boundary, NOT multi-session lock contention.
// All selects/updates/commits/rollbacks still execute against real PGlite SQL.
function pauseNextTransaction(afterCommit = false) {
  const entered = deferred();
  const resume = deferred();
  state.db = {
    select: testDb.select.bind(testDb),
    transaction: async (work: Parameters<typeof testDb.transaction>[0]) => {
      state.db = testDb; // Other route calls use the actual database while paused.
      if (afterCommit) {
        const result = await testDb.transaction(work);
        entered.resolve();
        await resume.promise;
        return result;
      }
      entered.resolve();
      await resume.promise;
      return testDb.transaction(work);
    },
  };
  return { entered: entered.promise, resume: resume.resolve };
}
async function interleave(call: () => Promise<Response>, intervening: () => Promise<unknown>, afterCommit = false) {
  const pause = pauseNextTransaction(afterCommit);
  const responding = call();
  try {
    await pause.entered;
    await intervening();
  } finally { pause.resume(); }
  return responding;
}

// Auth, email, audit and cache effects are mocked. Database queries and SQL
// transaction semantics are real; no mocked DB chain is used in this file.
describe("invitation transitions with isolated PGlite transactions", () => {
  it("commits sailor status, primary ownership and role together", async () => {
    expect((await respondSailor()).status).toBe(200);
    expect(await saved()).toMatchObject({
      profile: { role: "parent" }, owner: { parent_id: userId, owner_relation: "parent" },
      claim: { status: "approved", relation: "parent" },
    });
    expect(notifyAccountRoleChange).toHaveBeenCalledTimes(1);
    expect((await respondSailor()).status).toBe(200);
    expect(notifyAccountRoleChange).toHaveBeenCalledTimes(1);
    expect(notifySuperadminAssignedRoleAccepted).toHaveBeenCalledTimes(1);
  });

  it("approves a secondary sailor manager without replacing the primary owner", async () => {
    await pg.exec(`UPDATE sailors SET parent_id = '${otherId}', owner_relation = 'parent' WHERE id = '${sailorId}'`);
    expect((await respondSailor()).status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "parent" }, owner: { parent_id: otherId }, claim: { status: "approved" } });
  });

  it("leaves the role alone for other relation and reads the current role for the acceptance notice", async () => {
    await pg.exec(`UPDATE sailor_claims SET relation = 'other'; UPDATE profiles SET role = 'coach' WHERE id = '${userId}'`);
    expect((await respondSailor()).status).toBe(200);
    expect((await saved()).profile.role).toBe("coach");
    expect(notifyAccountRoleChange).not.toHaveBeenCalled();
    expect(notifySuperadminAssignedRoleAccepted).toHaveBeenCalledWith(expect.objectContaining({ assignedRole: "coach", relation: "other" }));
  });

  it.each(["coach", "superadmin"])("does not demote the current %s role when a sailor invitation is accepted", async role => {
    await pg.exec(`UPDATE profiles SET role = '${role}' WHERE id = '${userId}'`);
    expect((await respondSailor()).status).toBe(200);
    expect((await saved()).profile.role).toBe(role);
    expect(notifyAccountRoleChange).not.toHaveBeenCalled();
  });

  it("declines a sailor invite idempotently without ownership or role writes", async () => {
    expect((await respondSailor("decline")).status).toBe(200);
    expect((await respondSailor("decline")).status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, owner: { parent_id: null }, claim: { status: "rejected" } });
    expect((await respondSailor()).status).toBe(400);
    expectNoEffects();
  });

  it.each(["sailors", "profiles"])("rolls back sailor approval, owner and role if %s write fails", async table => {
    await failWrites(table);
    await expectRollback(() => respondSailor());
  });

  it.each(["sailors", "profiles"])("rolls back sailor approval if a trigger suppresses the %s write", async table => {
    await failWrites(table, true);
    await expectRollback(() => respondSailor());
  });

  it("rolls back a failed sailor decline", async () => {
    await failWrites("sailor_claims");
    await expectRollback(() => respondSailor("decline"));
  });

  it("does not grant ownership after a trigger suppresses the guarded sailor transition", async () => {
    await failWrites("sailor_claims", true);
    await expectRollback(() => respondSailor());
  });

  it("commits coach role and token consumption together, rejecting token replay", async () => {
    expect((await respondCoach()).status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "coach" }, coach: { status: "approved", invite_token: null } });
    expect((await respondCoach()).status).toBe(404);
    expect(notifyAccountRoleChange).toHaveBeenCalledTimes(1);
    expect(notifySuperadminAssignedRoleAccepted).toHaveBeenCalledTimes(1);
  });

  it("consumes a declined coach token without granting a role", async () => {
    expect((await respondCoach("decline")).status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "rejected", invite_token: null } });
    expect((await respondCoach()).status).toBe(404);
    expectNoEffects();
  });

  it("cannot respond using another signed-in account", async () => {
    vi.mocked(getAuthContext).mockResolvedValue({ userId: otherId, email: "other@example.com", role: "parent" });
    const before = await saved();
    expect((await respondCoach()).status).toBe(403);
    expect((await respondSailor()).status).toBe(404);
    expect(await saved()).toEqual(before);
    expectNoEffects();
  });

  it("preserves a superadmin role while consuming its valid coach invitation", async () => {
    await pg.exec(`UPDATE profiles SET role = 'superadmin' WHERE id = '${userId}'`);
    expect((await respondCoach()).status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "superadmin" }, coach: { status: "approved", invite_token: null } });
    expect(notifyAccountRoleChange).not.toHaveBeenCalled();
  });

  it.each([false, true])("rolls back the coach grant if the request transition fails (suppressed=%s)", async skip => {
    await failWrites("coach_access_requests", skip);
    await expectRollback(() => respondCoach());
  });

  it("rolls back a failed coach decline", async () => {
    await failWrites("coach_access_requests");
    await expectRollback(() => respondCoach("decline"));
  });

  it("does not approve a coach invitation if its profile role write is suppressed", async () => {
    await failWrites("profiles", true);
    await expectRollback(() => respondCoach());
  });

  it("rolls back coach revocation if invalidating its request fails", async () => {
    await pg.exec(`UPDATE profiles SET role = 'coach' WHERE id = '${userId}'`);
    await failWrites("coach_access_requests");
    await expectRollback(() => revokeCoach());
  });

  it.each(["profiles", "coach_access_requests"])("rolls back coach revocation if the %s write is suppressed", async table => {
    await pg.exec(`UPDATE profiles SET role = 'coach' WHERE id = '${userId}'`);
    await failWrites(table, true);
    await expectRollback(() => revokeCoach());
  });

  it("uses pending-only coach review and does not regrant a revoked user request", async () => {
    await pg.exec(`UPDATE coach_access_requests SET source = 'user', invite_token = NULL`);
    expect((await reviewCoach()).status).toBe(200);
    expect((await revokeCoach()).status).toBe(200);
    vi.clearAllMocks();
    expect((await reviewCoach()).status).toBe(400);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "rejected", invite_token: null } });
    expectNoEffects();
  });

  it("does not grant coach on a repeated already-approved user request", async () => {
    await pg.exec(`UPDATE coach_access_requests SET source = 'user', status = 'approved', invite_token = NULL`);
    expect((await reviewCoach()).status).toBe(200);
    expect((await saved()).profile.role).toBe("sailor");
    expectNoEffects();
  });

  it("rolls back admin coach review if completing the request fails", async () => {
    await pg.exec(`UPDATE coach_access_requests SET source = 'user', invite_token = NULL`);
    await failWrites("coach_access_requests");
    await expectRollback(() => reviewCoach());
  });

  it("blocks admin approval of an invitation that requires user acceptance", async () => {
    expect((await reviewCoach()).status).toBe(400);
    expect((await saved()).profile.role).toBe("sailor");
    expectNoEffects();
  });

  it("clears stale coach tokens when the target is already a coach", async () => {
    await pg.exec(`UPDATE profiles SET role = 'coach' WHERE id = '${userId}'`);
    expect((await assignCoach()).status).toBe(200);
    expect((await saved()).coach.invite_token).toBeNull();
    expect((await respondCoach()).status).toBe(404);
    expectNoEffects();
  });

  it("rolls back coach invitation reissue and sends no invite if saving it fails", async () => {
    await failWrites("coach_access_requests");
    await expectRollback(() => assignCoach());
  });

  it("does not destructively deduplicate sailor claims or reopen an approved duplicate", async () => {
    await pg.exec(`INSERT INTO sailor_claims (sailor_id, requester_id, status, relation, source)
      VALUES ('${sailorId}', '${userId}', 'approved', 'parent', 'user')`);
    expect((await assignSailor()).status).toBe(200);
    const { rows } = await pg.query<{ count: number }>("SELECT count(*)::int AS count FROM sailor_claims");
    expect(rows[0].count).toBe(2);
    expect((await saved()).claim.status).toBe("pending");
    expectNoEffects();
  });

  it("has the same sailor-first lock order for acceptance and admin unlink", async () => {
    expect((await respondSailor()).status).toBe(200);
    const acceptanceLocks = queries.filter(query => query.endsWith("for update"));
    expect(acceptanceLocks[0]).toContain('from "sailors"');
    expect(acceptanceLocks[1]).toContain('from "sailor_claims"');
    expect(acceptanceLocks[2]).toContain('from "profiles"');
    queries.length = 0;
    expect((await revokeSailor()).status).toBe(200);
    const revokeLocks = queries.filter(query => query.endsWith("for update"));
    expect(revokeLocks[0]).toContain('from "sailors"');
    expect(revokeLocks[1]).toContain('from "sailor_claims"');
  });

  it("has the same profile-first lock order for coach acceptance and revocation", async () => {
    expect((await respondCoach()).status).toBe(200);
    const acceptanceLocks = queries.filter(query => query.endsWith("for update"));
    expect(acceptanceLocks[0]).toContain('from "profiles"');
    expect(acceptanceLocks[1]).toContain('from "coach_access_requests"');
    queries.length = 0;
    expect((await revokeCoach()).status).toBe(200);
    const revokeLocks = queries.filter(query => query.endsWith("for update"));
    expect(revokeLocks[0]).toContain('from "profiles"');
    expect(revokeLocks[1]).toContain('from "coach_access_requests"');
    expect(revokeLocks[1]).toContain('order by "coach_access_requests"."id" asc');
  });

  it("sends sailor acceptance effects only after the transaction commits", async () => {
    let committed = false;
    state.db = { select: testDb.select.bind(testDb), transaction: async (work: Parameters<typeof testDb.transaction>[0]) => {
      const result = await testDb.transaction(work);
      committed = true;
      return result;
    } };
    vi.mocked(notifySuperadminAssignedRoleAccepted).mockImplementationOnce(async () => {
      expect(committed).toBe(true);
      expect(await saved()).toMatchObject({ profile: { role: "parent" }, claim: { status: "approved" }, owner: { parent_id: userId } });
    });
    expect((await respondSailor()).status).toBe(200);
    expect(notifySuperadminAssignedRoleAccepted).toHaveBeenCalledTimes(1);
  });

  it("sends coach acceptance effects only after the transaction commits", async () => {
    let committed = false;
    state.db = { select: testDb.select.bind(testDb), transaction: async (work: Parameters<typeof testDb.transaction>[0]) => {
      const result = await testDb.transaction(work);
      committed = true;
      return result;
    } };
    vi.mocked(notifySuperadminAssignedRoleAccepted).mockImplementationOnce(async () => {
      expect(committed).toBe(true);
      expect(await saved()).toMatchObject({ profile: { role: "coach" }, coach: { status: "approved", invite_token: null } });
    });
    expect((await respondCoach()).status).toBe(200);
    expect(notifySuperadminAssignedRoleAccepted).toHaveBeenCalledTimes(1);
  });
});

describe("controlled real-SQL discovery/commit interleavings (PGlite single session)", () => {
  it.each(["accept", "decline"])("re-reads sailor revocation before a stale %s can mutate", async action => {
    const result = await interleave(() => respondSailor(action), async () => {
      expect((await revokeSailor()).status).toBe(200);
      vi.clearAllMocks();
    });
    expect(result.status).toBe(action === "accept" ? 400 : 200);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, claim: { status: "rejected" }, owner: { parent_id: null } });
    expectNoEffects();
  });

  it("keeps sailor revocation final if acceptance committed first but its response is delayed", async () => {
    const result = await interleave(() => respondSailor(), async () => {
      expect((await revokeSailor()).status).toBe(200);
    }, true);
    expect(result.status).toBe(200);
    // Unlink does not demote the parent account role; it removes management access.
    expect(await saved()).toMatchObject({ profile: { role: "parent" }, claim: { status: "rejected" }, owner: { parent_id: null } });
  });

  it.each(["accept", "decline"])("re-reads coach token/status after revocation before stale %s", async action => {
    const result = await interleave(() => respondCoach(action), async () => {
      expect((await revokeCoach()).status).toBe(200);
      vi.clearAllMocks();
    });
    expect(result.status).toBe(400);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "rejected", invite_token: null } });
    expectNoEffects();
  });

  it("keeps coach revocation final if acceptance committed first but its response is delayed", async () => {
    const result = await interleave(() => respondCoach(), async () => {
      expect((await revokeCoach()).status).toBe(200);
    }, true);
    expect(result.status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "rejected", invite_token: null } });
  });

  it("does not consume a newly reissued coach token using the stale token", async () => {
    let replacement = "";
    const result = await interleave(() => respondCoach(), async () => {
      expect((await assignCoach()).status).toBe(200);
      replacement = (await saved()).coach.invite_token!;
      expect(replacement).not.toBe(token);
      vi.clearAllMocks();
    });
    expect(result.status).toBe(400);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "pending", invite_token: replacement } });
    expectNoEffects();
    expect((await respondCoach("accept", replacement)).status).toBe(200);
  });

  it("cannot approve a stale user coach request after explicit role revocation", async () => {
    await pg.exec(`UPDATE coach_access_requests SET source = 'user', invite_token = NULL`);
    const result = await interleave(() => reviewCoach(), async () => {
      expect((await revokeCoach()).status).toBe(200);
      vi.clearAllMocks();
    });
    expect(result.status).toBe(400);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "rejected" } });
    expectNoEffects();
  });

  it("refuses sailor acceptance when requester identity changes after discovery", async () => {
    const result = await interleave(() => respondSailor(), async () => {
      await pg.exec(`UPDATE sailor_claims SET requester_id = '${otherId}' WHERE id = '${claimId}'`);
    });
    expect(result.status).toBe(404);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, claim: { status: "pending", requester_id: otherId }, owner: { parent_id: null } });
    expectNoEffects();
  });

  it("refuses sailor acceptance when the claim moves after discovery", async () => {
    const result = await interleave(() => respondSailor(), async () => {
      await pg.exec(`UPDATE sailor_claims SET sailor_id = '${otherSailorId}' WHERE id = '${claimId}'`);
    });
    expect(result.status).toBe(409);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, claim: { status: "pending" }, owner: { parent_id: null } });
    expectNoEffects();
  });

  it("refuses coach acceptance when invitation identity changes after discovery", async () => {
    const result = await interleave(() => respondCoach(), async () => {
      await pg.exec(`UPDATE coach_access_requests SET requester_id = '${otherId}' WHERE id = '${requestId}'`);
    });
    expect(result.status).toBe(409);
    expect(await saved()).toMatchObject({ profile: { role: "sailor" }, coach: { status: "pending", invite_token: token, requester_id: otherId } });
    expectNoEffects();
  });

  it.each(["sailor", "coach"])("rechecks current %s invitation source under lock", async kind => {
    const result = await interleave(kind === "sailor" ? () => respondSailor() : () => respondCoach(), async () => {
      await pg.exec(`UPDATE ${kind === "sailor" ? "sailor_claims" : "coach_access_requests"} SET source = 'user'`);
    });
    expect(result.status).toBe(400);
    expect((await saved()).profile.role).toBe("sailor");
    expectNoEffects();
  });

  it("preserves a superadmin promotion committed before coach acceptance locks", async () => {
    const result = await interleave(() => respondCoach(), async () => {
      await pg.exec(`UPDATE profiles SET role = 'superadmin' WHERE id = '${userId}'`);
    });
    expect(result.status).toBe(200);
    expect(await saved()).toMatchObject({ profile: { role: "superadmin" }, coach: { status: "approved", invite_token: null } });
    expect(notifyAccountRoleChange).not.toHaveBeenCalled();
  });

  it("checks the current role under lock before admin coach revocation", async () => {
    const result = await interleave(() => revokeCoach(), async () => {
      await pg.exec(`UPDATE profiles SET role = 'superadmin' WHERE id = '${userId}'`);
    });
    expect(result.status).toBe(400);
    expect(await saved()).toMatchObject({ profile: { role: "superadmin" }, coach: { status: "pending", invite_token: token } });
    expectNoEffects();
  });
});

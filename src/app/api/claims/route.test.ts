import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { PGlite } from "@electric-sql/pglite";
import { drizzle } from "drizzle-orm/pglite";

const state = vi.hoisted(() => ({
  db: null as unknown,
  auth: { userId: "11111111-1111-4111-8111-111111111111", role: "sailor" } as { userId: string; role: string } | null,
  limited: false,
}));
vi.mock("@/db", () => ({ get db() { return state.db; } }));
vi.mock("@/lib/auth", () => ({
  getAuthContext: async () => state.auth,
  jsonError: () => Response.json({ error: "Request failed" }, { status: 500 }),
}));
vi.mock("@/lib/userChanges", () => ({
  withUserChangeTracking: (_area: string, handler: (request: Request) => Promise<Response>) => handler,
}));
vi.mock("@/lib/rateLimit", () => ({
  clientIpFromRequest: () => "127.0.0.1",
  rateLimitAsync: async () => ({ ok: !state.limited, retryAfterSec: 60 }),
  rateLimitResponse: () => Response.json({ error: "Too many requests" }, { status: 429 }),
}));
vi.mock("@/lib/usage", () => ({ trackUsage: vi.fn().mockResolvedValue({ ok: true }) }));
import { POST } from "./route";
import { trackUsage } from "@/lib/usage";

const pg = new PGlite();
const userId = "11111111-1111-4111-8111-111111111111";
const sailorId = "22222222-2222-4222-8222-222222222222";
const claimId = "33333333-3333-4333-8333-333333333333";
const otherId = "44444444-4444-4444-8444-444444444444";
const valid = { sailorId, relation: "sailor", note: "I am the fixture sailor, sail QA 100", heardAbout: "Private fixture referral", ref: "fixture-campaign", sessionId: "fixture-session", vid: "fixture-visitor", source: "Google", device: "desktop" };
const request = (body: unknown = valid) => new Request("https://sailorpath.com/api/claims", {
  method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(body),
});
async function claims() { return (await pg.query("SELECT * FROM sailor_claims")).rows; }
async function seed(status: string) {
  await pg.query("INSERT INTO sailor_claims (id, sailor_id, requester_id, status, relation, source, note) VALUES ($1, $2, $3, $4, 'sailor', 'user', 'Earlier fixture note')", [claimId, sailorId, userId, status]);
}

beforeAll(async () => {
  await pg.exec(`
    CREATE TABLE sailors (id uuid PRIMARY KEY, name text NOT NULL, parent_id uuid);
    CREATE TABLE sailor_claims (
      id uuid PRIMARY KEY DEFAULT gen_random_uuid(), sailor_id uuid NOT NULL,
      requester_id uuid NOT NULL, status text NOT NULL DEFAULT 'pending', relation text,
      source text NOT NULL DEFAULT 'user' CHECK (source IN ('user','admin')),
      heard_about text, note text, created_at timestamp NOT NULL DEFAULT now(),
      updated_at timestamp NOT NULL DEFAULT now()
    );
  `);
  state.db = drizzle(pg);
}, 30000);
beforeEach(async () => {
  state.auth = { userId, role: "sailor" };
  state.limited = false;
  vi.mocked(trackUsage).mockReset().mockResolvedValue({ ok: true });
  await pg.exec("ALTER TABLE sailor_claims ADD COLUMN IF NOT EXISTS heard_about text; TRUNCATE sailor_claims, sailors;");
  await pg.query("INSERT INTO sailors (id, name) VALUES ($1, 'Fixture Sailor')", [sailorId]);
});
afterAll(async () => { await pg.close(); });

describe("reviewed public-profile claims", () => {
  it("requires sign-in and respects the existing rate limit", async () => {
    state.auth = null;
    expect((await POST(request())).status).toBe(401);
    state.auth = { userId, role: "sailor" };
    state.limited = true;
    expect((await POST(request())).status).toBe(429);
    expect(await claims()).toHaveLength(0);
    expect(trackUsage).not.toHaveBeenCalled();
  });

  it.each([undefined, "", "   ", "short", {}, "x".repeat(2001)])("rejects a missing, insufficient or invalid verification note: %s", async (note) => {
    expect((await POST(request({ ...valid, note }))).status).toBe(400);
    expect(await claims()).toHaveLength(0);
    expect(trackUsage).not.toHaveBeenCalled();
  });

  it.each([null, [], "invalid"]) ("rejects a non-object request without saving: %s", async (body) => {
    expect((await POST(request(body))).status).toBe(400);
    expect(await claims()).toHaveLength(0);
  });

  it("does not silently default a missing or invalid relation to parent", async () => {
    expect((await POST(request({ ...valid, relation: undefined }))).status).toBe(400);
    expect((await POST(request({ ...valid, relation: "owner" }))).status).toBe(400);
    expect(await claims()).toHaveLength(0);
  });

  it("keeps the recognized legacy relation prefix working", async () => {
    const response = await POST(request({ ...valid, relation: undefined, note: "[sailor] I am the fixture sailor" }));
    expect(response.status).toBe(200);
    expect((await claims())[0]).toMatchObject({ relation: "sailor", status: "pending" });
  });

  it("saves a pending claim, preserves referral data separately, and emits only bounded correlation metadata", async () => {
    const journeyId = "00000000-0000-4000-8000-000000000001";
    const response = await POST(request({ ...valid, journeyId, submissionKind: "reopened", qa: true, trafficType: "qa", isInternal: "private identity" }));
    const data = await response.json();
    expect(data).toMatchObject({ ok: true, claim: { status: "pending", relation: "sailor" } });
    expect(trackUsage).toHaveBeenCalledOnce();
    expect(trackUsage).toHaveBeenCalledWith({ eventType: "claim_submit", path: "/api/claims", role: "sailor", sessionId: "fixture-session", meta: {
      claimId: data.claim.id, journeyId, created: true, submissionKind: "created", qa: true, trafficType: "qa", isInternal: null, status: "pending", relation: "sailor",
      source: "google", device: "desktop", vid: "fixture-visitor", ref: "fixture-campaign",
    } });
    expect(JSON.stringify(vi.mocked(trackUsage).mock.calls)).not.toMatch(/Fixture Sailor|Private fixture referral|QA 100|heardAbout|requesterId/);
    expect((await claims())[0]).toMatchObject({ heard_about: valid.heardAbout });
    expect((await pg.query("SELECT parent_id FROM sailors")).rows[0]).toMatchObject({ parent_id: null });
  });

  it("does not duplicate a pending claim or emit another submission for a retry", async () => {
    await seed("pending");
    const response = await POST(request());
    expect(await response.json()).toMatchObject({ ok: true, claim: { id: claimId }, message: "Claim already pending" });
    expect(await claims()).toHaveLength(1);
    expect(trackUsage).not.toHaveBeenCalled();
  });

  it("reopens the same rejected claim with correlated created=false and still grants no access", async () => {
    await seed("rejected");
    await pg.query("UPDATE sailors SET parent_id = $1", [otherId]);
    const response = await POST(request());
    expect(await response.json()).toMatchObject({ ok: true, claim: { id: claimId, status: "pending" } });
    expect(await claims()).toHaveLength(1);
    expect(trackUsage).toHaveBeenCalledWith(expect.objectContaining({ meta: expect.objectContaining({ claimId, created: false, submissionKind: "reopened" }) }));
    expect((await pg.query("SELECT parent_id FROM sailors")).rows[0]).toMatchObject({ parent_id: otherId });
  });

  it("rejects already-approved and already-linked claims without inflating submissions", async () => {
    await seed("approved");
    expect((await POST(request())).status).toBe(400);
    await pg.exec("TRUNCATE sailor_claims");
    await pg.query("UPDATE sailors SET parent_id = $1", [userId]);
    expect((await POST(request())).status).toBe(400);
    expect(trackUsage).not.toHaveBeenCalled();
  });

  it("rejects unknown and invalid profile identities", async () => {
    expect((await POST(request({ ...valid, sailorId: "not-an-id" }))).status).toBe(400);
    expect((await POST(request({ ...valid, sailorId: otherId }))).status).toBe(404);
    expect(await claims()).toHaveLength(0);
  });

  it.each(["new", "reopened"]) ("retains pre-referral-column compatibility for %s claims", async (mode) => {
    if (mode === "reopened") await seed("rejected");
    await pg.exec("ALTER TABLE sailor_claims DROP COLUMN heard_about");
    const response = await POST(request());
    expect(response.status).toBe(200);
    const data = await response.json();
    expect(data).toMatchObject({ ok: true, claim: { status: "pending", source: "user" } });
    expect(await claims()).toHaveLength(1);
    expect(trackUsage).toHaveBeenCalledWith(expect.objectContaining({ meta: expect.objectContaining({ claimId: data.claim.id, created: mode === "new" }) }));
  });

  it("does not report a saved claim as failed when telemetry fails", async () => {
    vi.mocked(trackUsage).mockRejectedValueOnce(new Error("fixture measurement outage"));
    expect((await POST(request())).status).toBe(200);
    expect(await claims()).toHaveLength(1);
  });
});

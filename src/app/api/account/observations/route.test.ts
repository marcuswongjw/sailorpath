import { beforeEach, describe, expect, it, vi } from "vitest";
const mocks = vi.hoisted(() => ({ revalidate: vi.fn(), manage: vi.fn(), write: vi.fn() }));
vi.mock("@/lib/userChanges", () => ({ withUserChangeTracking: (_scope: string, handler: unknown) => handler }));
vi.mock("@/lib/revalidatePublic", () => ({ revalidatePublicRankings: mocks.revalidate }));
vi.mock("@/lib/auth", () => ({ getAuthContext: async () => ({ userId: "owner", role: "parent" }), jsonError: () => Response.json({}, { status: 500 }) }));
vi.mock("@/lib/claimAccess", () => ({ canManageSailor: mocks.manage }));
const OBS_ID = "11111111-1111-4111-8111-111111111111";
const SAILOR_ID = "22222222-2222-4222-8222-222222222222";
const REGATTA_ID = "33333333-3333-4333-8333-333333333333";

vi.mock("@/db", () => ({ db: {
  select: () => ({ from: () => ({ where: () => ({
    limit: async () => [{ id: OBS_ID, sailorId: SAILOR_ID, parentId: "owner" }],
    orderBy: async () => [{ id: OBS_ID, sailorId: SAILOR_ID, regattaId: REGATTA_ID, raceNumber: 1, note: "Great start" }],
  }) }) }),
  insert: () => ({ values: () => ({ onConflictDoUpdate: () => ({ returning: mocks.write }) }) }),
  delete: () => ({ where: mocks.write }),
} }));
import { GET, POST, DELETE } from "./route";
beforeEach(() => { vi.clearAllMocks(); mocks.manage.mockResolvedValue(true); mocks.write.mockResolvedValue([{ id: OBS_ID }]); });
describe("private observation cache isolation", () => {
  it("lists reflections for a managed sailor via GET", async () => {
    const response = await GET(new Request(`https://sailorpath.com/api/account/observations?sailorId=${SAILOR_ID}`));
    expect(response.status).toBe(200);
    const body = await response.json();
    expect(body.observations).toHaveLength(1);
    expect(body.observations[0].note).toBe("Great start");
  });

  it.each([POST, DELETE])("saves private changes without flushing public ranking snapshots", async (handler) => {
    const response = await handler(new Request("https://sailorpath.com/api/account/observations", {
      method: handler === POST ? "POST" : "DELETE", headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: OBS_ID, sailorId: SAILOR_ID, regattaId: REGATTA_ID, raceNumber: 1, note: "Private note" }),
    }));
    expect(response.status).toBe(200); expect(mocks.write).toHaveBeenCalled(); expect(mocks.revalidate).not.toHaveBeenCalled();
  });

  it.each([POST, DELETE])("returns 400 instead of 500 on malformed JSON or non-UUID identifiers", async (handler) => {
    const badJson = await handler(new Request("https://sailorpath.com/api/account/observations", {
      method: handler === POST ? "POST" : "DELETE", headers: { "Content-Type": "application/json" },
      body: "{bad-json",
    }));
    expect(badJson.status).toBe(400);

    const badUuid = await handler(new Request("https://sailorpath.com/api/account/observations", {
      method: handler === POST ? "POST" : "DELETE", headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ id: "not-a-uuid", sailorId: "not-a-uuid", regattaId: "not-a-uuid", raceNumber: 1 }),
    }));
    expect(badUuid.status).toBe(400);
    expect(mocks.write).not.toHaveBeenCalled();
  });
});

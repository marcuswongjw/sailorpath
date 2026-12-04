import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
const mocks = vi.hoisted(() => ({ authorize: vi.fn(), query: vi.fn() }));
vi.mock("@/lib/auth", () => ({
  requireSuperadmin: mocks.authorize,
  jsonError: (error: Error) => Response.json({ error: error.message }, {
    status: error.message === "UNAUTHORIZED" ? 401 : 403, headers: { "Cache-Control": "private, no-store" },
  }),
}));
vi.mock("@/db", () => ({
  databasePool: { query: mocks.query },
  withDatabaseDeadline: async (operation: () => Promise<unknown>) => operation(),
}));
import { GET } from "./route";
const request = (params = "start=2026-12-01&end=2026-12-04") => new Request(`https://fixture.invalid/api/admin/claim-metrics?${params}`);
const row = () => ({
  stock: { distinctClaimIds: 2, approved: 1 },
  created: { distinctClaimIds: 1, userSource: 1, userCurrentlyApproved: 1, userCurrentlyApprovedWithoutEventEvidence: 0 },
  submissions: { serverEvents: 2, correlatedEvents: 2, distinctClaimIds: 1 },
  approvals: { serverEvents: 1, correlatedEvents: 1, validCorrelatedEvents: 1, distinctClaimIdsObserved: 1, newUserCohortApprovedObserved: 1 },
  reopened: { distinctClaimIds: 0, approvedAfterReopenObserved: 0 },
  diagnostics: { searchResults: { events: 0 }, submitErrors: { network: 0 } },
  coverage: { eventsScanned: 3 }, cohort_rows: 1, stages: [], ordered_pairs: [],
});
beforeEach(() => {
  vi.useFakeTimers(); vi.setSystemTime(new Date("2026-12-04T08:00:00Z"));
  mocks.authorize.mockReset().mockResolvedValue({ role: "superadmin" });
  mocks.query.mockReset().mockResolvedValue({ rows: [row()] });
});
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); });
describe("admin claim metrics GET", () => {
  it.each(["UNAUTHORIZED", "FORBIDDEN"])("rejects %s before any metric reads", async (code) => {
    mocks.authorize.mockRejectedValue(new Error(code));
    expect((await GET(request("start=bad"))).status).toBe(code === "UNAUTHORIZED" ? 401 : 403);
    expect(mocks.query).not.toHaveBeenCalled();
  });
  it.each(["start=bad", "start=2026-08-01&end=2026-12-04", "end=2026-12-05", "start=2026-12-04&end=2026-12-04", "start=2026-12-01&start=2026-12-02"])("rejects bounded input errors without database reads: %s", async (params) => {
    const response = await GET(request(params));
    expect(response.status).toBe(400);
    expect(response.headers.get("cache-control")).toBe("private, no-store");
    expect(mocks.query).not.toHaveBeenCalled();
  });
  it("returns only aggregate fields using existing pool, parameterization and a query deadline", async () => {
    const response = await GET(request());
    expect(response.status).toBe(200);
    expect(response.headers.get("cache-control")).toBe("private, no-store");
    const body = await response.json();
    expect(body.approvals.distinctClaimIds).toBe(1);
    expect(body.window).toMatchObject({ timezone: "UTC", endExclusive: true });
    expect(body.journeys.authBranchOptional).toBe(true);
    expect(body.diagnostics).toMatchObject({ searchResults: { events: 0 }, submitErrors: { network: 0 } });
    const query = mocks.query.mock.calls[0][0];
    expect(query.values).toEqual(["2026-12-01T00:00:00.000Z", "2026-12-04T00:00:00.000Z"]);
    expect(query.query_timeout).toBe(8000);
    expect(query.text).not.toMatch(/select\s+\*/i);
    expect(JSON.stringify(body)).not.toMatch(/requesterId|sailorId|email|note|sessionId/);
  });
  it("rejects over-cap windows with no partial metrics", async () => {
    const aggregate = row(); aggregate.coverage.eventsScanned = 100001;
    mocks.query.mockResolvedValue({ rows: [aggregate] });
    const response = await GET(request());
    expect(response.status).toBe(503);
    expect(await response.json()).toMatchObject({ metricsAvailable: false });
  });
  it("returns unavailable rather than fabricated zeros or database details when the usage table is absent", async () => {
    mocks.query.mockRejectedValue(new Error("relation usage_events missing; private database details"));
    const response = await GET(request());
    expect(response.status).toBe(503);
    expect(response.headers.get("retry-after")).toBe("2");
    expect(await response.json()).toEqual({ error: "Claim metrics temporarily unavailable", metricsAvailable: false });
  });
  it("does not query metrics when auth times out or fails", async () => {
    mocks.authorize.mockRejectedValue(new Error("DB_OPERATION_TIMEOUT"));
    expect((await GET(request())).status).toBe(503);
    expect(mocks.query).not.toHaveBeenCalled();
  });
});

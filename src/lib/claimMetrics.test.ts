import { afterAll, beforeAll, beforeEach, describe, expect, it } from "vitest";
import { PGlite } from "@electric-sql/pglite";
import {
  aggregateClaimMetrics, buildClaimMetricsQuery, parseClaimMetricsWindow,
  ClaimMetricsCapacityError, ClaimMetricsInputError, CLAIM_METRICS_EVENT_LIMIT,
  type ClaimMetricsAggregateRow,
} from "./claimMetrics";

const window = { start: "2026-12-01T00:00:00.000Z", end: "2026-12-04T00:00:00.000Z" };
const now = new Date("2026-12-04T08:00:00.000Z");
const id = (number: number) => `00000000-0000-4000-8000-${String(number).padStart(12, "0")}`;
const journey = id(9_000);
let database: PGlite;
let eventNumber = 0;

beforeAll(async () => {
  // Isolated in-memory PostgreSQL engine. Never imports the configured DB client.
  database = new PGlite();
  await database.exec(`create table sailor_claims (id uuid primary key, status text, source text, created_at timestamp, updated_at timestamp);
    create table usage_events (id uuid primary key, event_type text, path text, role text, meta text, created_at timestamptz);`);
});
afterAll(async () => { await database.close(); });
beforeEach(async () => { await database.exec("truncate sailor_claims, usage_events"); eventNumber = 0; });
async function claim(number: number, status = "pending", created = "2026-12-01T10:00:00Z", source = "user") {
  await database.query("insert into sailor_claims values ($1,$2,$3,$4,$5)", [id(number), status, source, created, "2026-12-03T22:00:00Z"]);
}
async function event(type: string, at: string, meta: Record<string, unknown> | string = {}, options: { path?: string; role?: string } = {}) {
  const admin = type === "claim_approved" || type === "claim_rejected";
  await database.query("insert into usage_events values ($1,$2,$3,$4,$5,$6)", [id(++eventNumber + 10_000), type,
    options.path ?? (admin ? "/admin" : type === "claim_submit" ? "/api/claims" : "/claim-profile"),
    options.role ?? (admin ? "superadmin" : type === "claim_submit" ? "sailor" : "public"), typeof meta === "string" ? meta : JSON.stringify(meta), at]);
}
async function result() {
  const query = buildClaimMetricsQuery(window);
  const rows = await database.query<ClaimMetricsAggregateRow>(query.text, query.values);
  return aggregateClaimMetrics(rows.rows[0], window, now);
}

describe("claim metric UTC input bounds", () => {
  it("defaults to a 30 day half-open UTC window and accepts UTC dates", () => {
    expect(parseClaimMetricsWindow(new URLSearchParams(), now)).toEqual({ start: "2026-11-04T08:00:00.000Z", end: now.toISOString() });
    expect(parseClaimMetricsWindow(new URLSearchParams("start=2026-12-01&end=2026-12-04"), now)).toEqual(window);
    expect(parseClaimMetricsWindow(new URLSearchParams("start=2026-12-01T00:00:00Z&end=2026-12-04T00:00:00.000Z"), now)).toEqual(window);
  });
  it.each([
    "start=2026-02-30&end=2026-03-01", "start=2026-12-04&end=2026-12-04", "start=2026-12-05&end=2026-12-04",
    "start=2026-08-01&end=2026-12-04", "end=2026-12-05", "start=2026-12-01T01:00:00%2B01:00",
    "start=2026-12-01T00:00:00", "start=2026-12-01&start=2026-12-02", "limit=1000000", "start=",
  ])("rejects invalid, future, unbounded or ambiguous parameters: %s", (params) => {
    expect(() => parseClaimMetricsWindow(new URLSearchParams(params), now)).toThrow(ClaimMetricsInputError);
  });
  it("allows exactly 90 days", () => {
    expect(parseClaimMetricsWindow(new URLSearchParams("start=2026-09-05&end=2026-12-04"), now).start).toBe("2026-09-05T00:00:00.000Z");
  });
});

describe("claim aggregate SQL on synthetic fixtures", () => {
  it("deduplicates claim IDs; separates new rows, reopens, retries and approval stock", async () => {
    await claim(1, "approved"); await claim(2, "rejected"); await claim(3, "pending", "2026-11-10T00:00:00Z");
    await claim(4, "approved", "2026-12-01T11:00:00Z", "admin"); await claim(5, "approved");
    for (const at of ["2026-12-01T12:00:00Z", "2026-12-01T12:01:00Z"]) {
      await event("claim_submit", at, { claimId: id(1), created: true, journeyId: journey });
      await event("claim_approved", "2026-12-02T00:00:00Z", { claimId: id(1) });
    }
    await event("claim_submit", "2026-12-02T01:00:00Z", { claimId: id(3), created: false });
    await event("claim_submit", "2026-12-02T02:00:00Z", { claimId: id(3), submissionKind: "pending_retry" });
    await event("claim_approved", "2026-12-03T00:00:00Z", { claimId: id(3) });
    await event("claim_rejected", "2026-12-03T01:00:00Z", { claimId: id(3) });
    await event("claim_approved", "2026-12-02T02:00:00Z", { claimId: id(4) });
    const metrics = await result();
    expect(metrics.stock).toMatchObject({ distinctClaimIds: 5, approved: 3, rejected: 1, pending: 1 });
    expect(metrics.created).toMatchObject({ distinctClaimIds: 4, userSource: 3, adminSource: 1 });
    expect(metrics.submissions).toMatchObject({ serverEvents: 4, distinctClaimIds: 2, createdClaimIds: 1, reopenedClaimIds: 1, pendingRetryClaimIds: 1 });
    expect(metrics.approvals).toMatchObject({ serverEvents: 4, distinctClaimIds: 3, userClaimIdsObserved: 2, adminClaimIdsObserved: 1, olderCohortApprovedObserved: 1 });
    expect(metrics.cohorts).toMatchObject({ newUserClaims: 3, approvedByWindowEndObserved: 1, currentlyApprovedWithoutInWindowApprovalEvidence: 1,
      reopened: { distinctClaimIds: 1, approvedAfterReopenObserved: 1 } });
    expect(metrics.coverage).toMatchObject({ rejectedClaimIdsObserved: 1 });
    expect(JSON.stringify(metrics)).not.toContain(id(1));
  });
  it("does not infer approval timestamps from updated_at, current stock, or unrelated approval IDs", async () => {
    await claim(1, "approved");
    await event("claim_submit", "2026-12-01T11:00:00Z", {});
    await event("claim_approved", "2026-12-02T00:00:00Z", { claimId: id(999) });
    await event("claim_approved", "2026-12-02T01:00:00Z", {});
    const metrics = await result();
    expect(metrics.stock.approved).toBe(1);
    expect(metrics.submissions.distinctClaimIds).toBeNull();
    expect(metrics.approvals.distinctClaimIds).toBeNull();
    expect(metrics.cohorts.approvedByWindowEndObserved).toBeNull();
    expect(metrics.cohorts.currentlyApprovedWithoutInWindowApprovalEvidence).toBe(1);
    expect(metrics.coverage.uncorrelatedClaimEvents).toBe(3);
  });
  it("flags approvals preceding row creation and does not use them as cohort evidence", async () => {
    await claim(1, "approved", "2026-12-03T00:00:00Z");
    await event("claim_approved", "2026-12-02T00:00:00Z", { claimId: id(1) });
    const metrics = await result();
    expect(metrics.approvals).toMatchObject({ correlatedEvents: 1, validCorrelatedEvents: 0, beforeClaimCreationEvents: 1, distinctClaimIds: null });
    expect(metrics.cohorts.approvedByWindowEndObserved).toBeNull();
  });
  it("retains approvals for now-rejected claims without inventing negative stock coverage", async () => {
    await claim(1, "rejected");
    await event("claim_approved", "2026-12-02T00:00:00Z", { claimId: id(1) });
    await event("claim_rejected", "2026-12-03T00:00:00Z", { claimId: id(1) });
    const metrics = await result();
    expect(metrics.stock.approved).toBe(0);
    expect(metrics.cohorts.approvedByWindowEndObserved).toBe(1);
    expect(metrics.cohorts.currentlyApprovedWithoutInWindowApprovalEvidence).toBe(0);
  });
  it("reports absent telemetry as absent evidence, not a measured zero approval rate", async () => {
    await claim(1, "approved");
    const metrics = await result();
    expect(metrics.approvals).toMatchObject({ serverEvents: 0, distinctClaimIds: null, evidence: "unavailable_no_correlated_approval_events" });
    expect(metrics.journeys.orderedPairs.every((p) => p.observedProgressionFraction === null)).toBe(true);
  });
  it("uses ordered same-journey stage evidence, not repeated events or session/user counts", async () => {
    await claim(1);
    await event("claim_search", "2026-12-01T09:00:00Z", { journeyId: journey }); // before landing
    await event("claim_landing_view", "2026-12-01T10:00:00Z", { journeyId: journey });
    await event("claim_landing_view", "2026-12-01T10:01:00Z", { journeyId: journey });
    await event("claim_search", "2026-12-01T10:02:00Z", { journeyId: journey }); // later retry counts once
    await event("claim_match_select", "2026-12-01T10:02:00Z", { journeyId: journey });
    await event("claim_form_view", "2026-12-01T10:03:00Z", {});
    await event("claim_form_open", "2026-12-01T10:03:00Z", { journeyId: journey }); // not silently renamed
    await event("claim_submit_attempt", "2026-12-01T10:04:00Z", { journeyId: journey });
    await event("claim_submit", "2026-12-01T10:05:00Z", { journeyId: journey, claimId: id(1), created: true });
    const metrics = await result();
    expect(metrics.journeys.stages[0]).toMatchObject({ events: 2, observedJourneys: 1 });
    expect(metrics.journeys.stages.find((s) => s.stage === "claim_form_view")).toMatchObject({ missingJourneyEvents: 1, observedJourneys: 0 });
    expect(metrics.journeys.orderedPairs[0]).toMatchObject({ fromJourneys: 1, reachedLater: 1, notObservedLater: 0 });
    expect(metrics.journeys.orderedPairs.at(-1)).toMatchObject({ fromJourneys: 1, reachedLater: 1 });
    expect(metrics.coverage.legacyFormOpenEvents).toBe(1);
  });
  it("keeps the core match-to-form path independent of the optional sign-in branch", async () => {
    const signedInJourney = id(9_001);
    await event("claim_match_select", "2026-12-01T10:00:00Z", { journeyId: journey });
    await event("claim_signin_start", "2026-12-01T10:01:00Z", { journeyId: journey });
    await event("claim_auth_return", "2026-12-01T10:02:00Z", { journeyId: journey });
    await event("claim_form_view", "2026-12-01T10:03:00Z", { journeyId: journey });
    await event("claim_match_select", "2026-12-01T11:00:00Z", { journeyId: signedInJourney });
    await event("claim_form_view", "2026-12-01T11:01:00Z", { journeyId: signedInJourney });
    for (const journeyId of [journey, signedInJourney]) await event("claim_submit_attempt", "2026-12-01T12:00:00Z", { journeyId });
    const metrics = await result();
    const pairs = metrics.journeys.orderedPairs;
    expect(pairs.find((p) => p.from === "claim_match_select" && p.to === "claim_form_view")).toMatchObject({ branch: "core", fromJourneys: 2, reachedLater: 2, notObservedLater: 0 });
    expect(pairs.find((p) => p.from === "claim_signin_start")).toMatchObject({ branch: "optional_auth", fromJourneys: 1, reachedLater: 1 });
    expect(pairs.find((p) => p.from === "claim_auth_return")).toMatchObject({ to: "claim_form_view", branch: "optional_auth", reachedLater: 1 });
    expect(pairs.find((p) => p.from === "claim_form_view")).toMatchObject({ to: "claim_submit_attempt", branch: "core", fromJourneys: 2, reachedLater: 2 });
    expect(pairs.some((p) => p.from === "claim_form_view" && p.to === "claim_signin_start")).toBe(false);
    expect(metrics.journeys.authBranchOptional).toBe(true);
  });
  it("aggregates closed search outcomes and error categories without exporting free text or QA traffic", async () => {
    await event("claim_search_result", "2026-12-01T10:00:00Z", { journeyId: journey, status: "empty" });
    await event("claim_search_result", "2026-12-01T10:01:00Z", { journeyId: journey, status: "success" });
    await event("claim_search_result", "2026-12-01T10:02:00Z", { status: "error" });
    await event("claim_search_result", "2026-12-01T10:03:00Z", { status: "private search outcome" });
    await event("claim_submit_error", "2026-12-01T10:04:00Z", { journeyId: journey, errorKind: "account_setup" });
    await event("claim_submit_error", "2026-12-01T10:05:00Z", { errorKind: "network" });
    await event("claim_submit_error", "2026-12-01T10:06:00Z", { errorKind: "private error text" });
    await event("claim_submit_error", "2026-12-01T10:07:00Z", { errorKind: "server", qa: true });
    await event("claim_search_result", "2026-12-01T10:08:00Z", { status: "error" }, { role: "superadmin" });
    const metrics = await result();
    expect(metrics.diagnostics.searchResults).toEqual({ events: 4, successEvents: 1, emptyEvents: 1, errorEvents: 1, unknownOutcomeEvents: 1, observedJourneys: 1 });
    expect(metrics.diagnostics.submitErrors).toMatchObject({ account_setup: 1, network: 1, unknown: 1, server: 0 });
    expect(JSON.stringify(metrics)).not.toMatch(/private search outcome|private error text/);
  });
  it("uses UTC boundaries and claim/event comparisons regardless of the database session timezone", async () => {
    try {
      await database.exec("set time zone 'Asia/Singapore'");
      await claim(1, "approved", "2026-12-01T00:00:00Z");
      await claim(2, "approved", window.end);
      await event("claim_submit", window.start, { claimId: id(1), submissionKind: "created" });
      await event("claim_approved", "2026-12-01T00:01:00Z", { claimId: id(1) });
      await event("claim_approved", window.end, { claimId: id(2) });
      const metrics = await result();
      expect(metrics.created.distinctClaimIds).toBe(1);
      expect(metrics.submissions.distinctClaimIds).toBe(1);
      expect(metrics.approvals).toMatchObject({ distinctClaimIds: 1, newUserCohortApprovedObserved: 1, beforeClaimCreationEvents: 0 });
    } finally { await database.exec("set time zone 'UTC'"); }
  });
  it("does not treat simultaneous or reversed events as progression", async () => {
    await event("claim_landing_view", "2026-12-01T10:00:00Z", { journeyId: journey });
    await event("claim_search", "2026-12-01T10:00:00Z", { journeyId: journey });
    await event("claim_match_select", "2026-12-01T09:00:00Z", { journeyId: journey });
    expect((await result()).journeys.orderedPairs.slice(0, 2).map((p) => p.reachedLater)).toEqual([0, 0]);
  });
  it("excludes explicit QA tags and admin journey traffic, but keeps admin-authored public-claim approvals", async () => {
    await claim(1);
    await event("claim_landing_view", "2026-12-01T10:00:00Z", { journeyId: journey, source: "qa" });
    await event("claim_landing_view", "2026-12-01T10:00:00Z", { journeyId: journey }, { role: "superadmin" });
    await event("claim_submit", "2026-12-01T11:00:00Z", { claimId: id(1), created: true, trafficType: "internal" });
    await event("claim_submit", "2026-12-01T11:00:00Z", { source: "admin" }, { path: "/admin", role: "superadmin" });
    await event("claim_approved", "2026-12-02T00:00:00Z", { claimId: id(1) });
    const metrics = await result();
    expect(metrics.journeys.stages[0].observedJourneys).toBe(0);
    expect(metrics.submissions.serverEvents).toBe(0);
    expect(metrics.approvals.distinctClaimIds).toBe(1);
    expect(metrics.coverage).toMatchObject({ taggedInternalEventsExcluded: 2, adminSubmitEvents: 1 });
  });
  it("retains ordinary source:internal referrals and excludes only dedicated internal flags", async () => {
    await claim(1);
    await event("claim_landing_view", "2026-12-01T10:00:00Z", { journeyId: journey, source: "internal" });
    await event("claim_submit", "2026-12-01T11:00:00Z", { claimId: id(1), journeyId: journey, source: "internal", submissionKind: "created" });
    await event("claim_landing_view", "2026-12-01T12:00:00Z", { journeyId: id(9_001), source: "internal", trafficType: "internal" });
    await event("claim_landing_view", "2026-12-01T13:00:00Z", { journeyId: id(9_002), isInternal: true });
    const metrics = await result();
    expect(metrics.journeys.stages[0]).toMatchObject({ events: 1, observedJourneys: 1 });
    expect(metrics.submissions).toMatchObject({ serverEvents: 1, distinctClaimIds: 1 });
    expect(metrics.coverage.taggedInternalEventsExcluded).toBe(2);
  });
  it("recovers bounded scalars from truncated metadata and rejects invalid journey/claim IDs", async () => {
    await claim(1);
    await event("claim_submit", "2026-12-01T11:00:00Z", `{"claimId":"${id(1)}","created":true,"truncated":`);
    await event("claim_submit", "2026-12-01T12:00:00Z", { claimId: "invalid", journeyId: "email@example.com" });
    await event("claim_form_view", "2026-12-01T13:00:00Z", { journeyId: "x".repeat(65) });
    await event("claim_form_view", "2026-12-01T14:00:00Z", { journeyId: "not_an_opaque_UUID_001" });
    const metrics = await result();
    expect(metrics.submissions).toMatchObject({ distinctClaimIds: 1, correlatedEvents: 1, missingJourneyEvents: 2 });
    expect(metrics.journeys.stages.find((s) => s.stage === "claim_form_view")?.observedJourneys).toBe(0);
  });
  it("uses start-inclusive end-exclusive boundaries and temporal cohort/reopen attribution", async () => {
    await claim(1, "pending", window.start); await claim(2, "pending", window.end); await claim(3, "approved", "2026-11-01");
    await event("claim_submit", window.start, { claimId: id(3), created: false });
    await event("claim_approved", "2026-12-01T01:00:00Z", { claimId: id(3) });
    await event("claim_approved", window.end, { claimId: id(1) });
    const metrics = await result();
    expect(metrics.created.distinctClaimIds).toBe(1);
    expect(metrics.approvals).toMatchObject({ distinctClaimIds: 1, newUserCohortApprovedObserved: 0, olderCohortApprovedObserved: 1 });
    expect(metrics.cohorts.reopened.approvedAfterReopenObserved).toBe(1);
  });
  it("does not associate an approval preceding the reopen with that reopened cohort", async () => {
    await claim(1, "pending", "2026-11-01");
    await event("claim_approved", "2026-12-01T01:00:00Z", { claimId: id(1) });
    await event("claim_submit", "2026-12-02T01:00:00Z", { claimId: id(1), created: false });
    expect((await result()).cohorts.reopened).toMatchObject({ distinctClaimIds: 1, approvedAfterReopenObserved: 0 });
  });
  it("rejects sentinel over-cap results rather than publishing truncated aggregates", async () => {
    const query = buildClaimMetricsQuery(window);
    expect(query.values).toEqual([window.start, window.end]);
    expect(query.text).not.toContain(window.start);
    expect(query.text).not.toMatch(/select\s+\*/i);
    const rows = await database.query<ClaimMetricsAggregateRow>(query.text, query.values);
    const row = rows.rows[0];
    expect(() => aggregateClaimMetrics({ ...row, coverage: { ...row.coverage, eventsScanned: CLAIM_METRICS_EVENT_LIMIT + 1 } }, window, now)).toThrow(ClaimMetricsCapacityError);
    expect(() => aggregateClaimMetrics({ ...row, cohort_rows: CLAIM_METRICS_EVENT_LIMIT + 1 }, window, now)).toThrow(ClaimMetricsCapacityError);
  });
});

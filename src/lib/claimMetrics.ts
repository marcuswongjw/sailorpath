/** Claim metrics: database rows are stock; correlated server events are activity.
 * This module has no database dependency and never returns row-level identifiers.
 */
export const CLAIM_METRICS_MAX_DAYS = 90;
export const CLAIM_METRICS_EVENT_LIMIT = 100_000;
export const CLAIM_METRICS_QUERY_TIMEOUT_MS = 8_000;
const DAY_MS = 86_400_000;

export const CLAIM_JOURNEY_STAGES = [
  "claim_landing_view", "claim_search", "claim_match_select", "claim_signin_start",
  "claim_auth_return", "claim_form_view", "claim_submit_attempt", "claim_submit",
] as const;
// Authentication is an optional branch, not an obligatory step after the form.
const JOURNEY_PAIRS = [
  ["claim_landing_view", "claim_search", "core"],
  ["claim_search", "claim_match_select", "core"],
  ["claim_match_select", "claim_form_view", "core"],
  ["claim_match_select", "claim_signin_start", "optional_auth"],
  ["claim_signin_start", "claim_auth_return", "optional_auth"],
  ["claim_auth_return", "claim_form_view", "optional_auth"],
  ["claim_form_view", "claim_submit_attempt", "core"],
  ["claim_submit_attempt", "claim_submit", "core"],
] as const;
const ERROR_KINDS = ["form_invalid", "account_setup", "sign_in", "rate_limited", "request_rejected", "server", "unconfirmed", "network", "unknown"] as const;
const EVENT_TYPES = [...CLAIM_JOURNEY_STAGES, "claim_search_result", "claim_submit_error", "claim_approved", "claim_rejected", "claim_cta_click", "claim_form_open"];
export type ClaimMetricsWindow = { start: string; end: string };
export class ClaimMetricsInputError extends Error {}
export class ClaimMetricsCapacityError extends Error {}

/** Date-only inputs mean midnight UTC. Timestamps must explicitly use Z. */
export function parseClaimMetricsWindow(params: URLSearchParams, now = new Date()): ClaimMetricsWindow {
  for (const key of params.keys()) {
    if (key !== "start" && key !== "end") throw new ClaimMetricsInputError("Only start and end are supported");
    if (params.getAll(key).length !== 1) throw new ClaimMetricsInputError("Repeated date parameters are not supported");
  }
  const parse = (value: string | null, fallback: Date) => {
    if (value === null) return fallback;
    if (!/^\d{4}-\d{2}-\d{2}(?:T\d{2}:\d{2}:\d{2}(?:\.\d{3})?Z)?$/.test(value)) {
      throw new ClaimMetricsInputError("Use YYYY-MM-DD or an ISO UTC timestamp ending in Z");
    }
    const canonical = value.length === 10 ? `${value}T00:00:00.000Z` : value.replace(/(?<=:\d{2})Z$/, ".000Z");
    const date = new Date(canonical);
    if (!Number.isFinite(date.getTime()) || date.toISOString() !== canonical) throw new ClaimMetricsInputError("Invalid UTC date");
    return date;
  };
  const end = parse(params.get("end"), now);
  const start = parse(params.get("start"), new Date(end.getTime() - 30 * DAY_MS));
  if (end.getTime() > now.getTime() || start >= end || end.getTime() - start.getTime() > CLAIM_METRICS_MAX_DAYS * DAY_MS) {
    throw new ClaimMetricsInputError("Window must be in the past, nonempty, and no longer than 90 days");
  }
  return { start: start.toISOString(), end: end.toISOString() };
}

/** Narrow scalar extraction from the existing flat, allowlisted text metadata.
 * No JSON cast: historic/truncated invalid JSON must not crash the whole report.
 * No free text is selected or exported; invalid/missing identifiers stay unlinked.
 */
function metaString(key: string, pattern = '[^"\\\\]*') {
  return `substring(meta from '"${key}"[[:space:]]*:[[:space:]]*"(${pattern})"')`;
}
const UUID = '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}';
const n = (expression: string) => `count(distinct ${expression})`;

/** All inputs are parameters. Each SQL read has an explicit result limit.
 * Sentinel limits reject over-cap windows instead of publishing sampled totals.
 */
export function buildClaimMetricsQuery(window: ClaimMetricsWindow): { text: string; values: string[] } {
  const stages = CLAIM_JOURNEY_STAGES.map((stage, index) => `('${stage}', ${index})`).join(", ");
  const types = EVENT_TYPES.map((name) => `'${name}'`).join(", ");
  const pairs = JOURNEY_PAIRS.map(([from, to, branch], index) => `('${from}', '${to}', '${branch}', ${index})`).join(", ");
  const errors = ERROR_KINDS.map((kind) => `'${kind}', count(*) filter (where event_type = 'claim_submit_error' and error_kind = '${kind}')::int`).join(", ");
  const cap = CLAIM_METRICS_EVENT_LIMIT + 1;
  const text = `
with raw_events as materialized (
  select created_at, event_type, path, role,
    lower(${metaString("claimId", UUID)}) as claim_id,
    lower(${metaString("journeyId", UUID)}) as journey_id,
    ${metaString("status", 'success|empty|error')} as search_outcome,
    coalesce(${metaString("errorKind", ERROR_KINDS.join("|"))}, 'unknown') as error_kind,
    coalesce(${metaString("submissionKind")}, ${metaString("submissionType")},
      case when meta ~ '"created"[[:space:]]*:[[:space:]]*true' then 'created'
           when meta ~ '"created"[[:space:]]*:[[:space:]]*false' then 'reopened' end) as submission_kind,
    (lower(coalesce(${metaString("source")}, '')) in ('qa','test')
      or lower(coalesce(${metaString("trafficType")}, '')) in ('qa','test','internal')
      or meta ~ '"(isInternal|qa)"[[:space:]]*:[[:space:]]*true') as tagged_internal
  from public.usage_events
  where created_at >= $1::timestamptz and created_at < $2::timestamptz
    and event_type in (${types})
  order by created_at, id
  limit ${cap}
), events as materialized (
  select e.created_at, e.event_type, e.path, e.role, e.claim_id, e.journey_id,
    e.search_outcome, e.error_kind,
    e.submission_kind, coalesce(e.tagged_internal, false) as tagged_internal,
    c.id as matched_claim_id, c.created_at at time zone 'UTC' as claim_created_at, c.source as claim_source
  from raw_events e left join public.sailor_claims c on c.id::text = e.claim_id
  limit ${cap}
), cohort as materialized (
  select id, status, source, created_at from public.sailor_claims
  where created_at >= ($1::timestamptz at time zone 'UTC') and created_at < ($2::timestamptz at time zone 'UTC')
  order by created_at, id limit ${cap}
), eligible as materialized (
  select created_at, event_type, path, role, claim_id, journey_id, submission_kind,
    search_outcome, error_kind,
    matched_claim_id, claim_created_at, claim_source
  from events where not tagged_internal limit ${cap}
), submits as materialized (
  select created_at, journey_id, matched_claim_id, submission_kind, claim_source
  from eligible where event_type = 'claim_submit' and path = '/api/claims'
  limit ${cap}
), approvals as materialized (
  select created_at, matched_claim_id, claim_created_at, claim_source
  from eligible where event_type = 'claim_approved' and path = '/admin' and role = 'superadmin'
  limit ${cap}
), reopened as materialized (
  select matched_claim_id, min(created_at) as reopened_at from submits
  where matched_claim_id is not null and submission_kind = 'reopened' and claim_source = 'user'
  group by matched_claim_id limit ${cap}
), journey_events as materialized (
  select journey_id, event_type, created_at from eligible
  where journey_id is not null and (
    (event_type <> 'claim_submit' and coalesce(role, 'public') <> 'superadmin')
    or (event_type = 'claim_submit' and path = '/api/claims' and matched_claim_id is not null and claim_source = 'user'))
  limit ${cap}
), stages(event_type, ordinal) as (values ${stages}),
journey_stage as materialized (
  select journey_id, event_type, min(created_at) as first_at, max(created_at) as last_at
  from journey_events group by journey_id, event_type limit ${cap}
), stage_counts as (
  select s.ordinal, s.event_type, count(e.event_type)::int as events,
    count(e.event_type) filter (where e.journey_id is null)::int as missing_journey_events,
    ${n("e.journey_id")} as observed_journeys
  from stages s left join eligible e on e.event_type = s.event_type
    and ((s.event_type <> 'claim_submit' and coalesce(e.role, 'public') <> 'superadmin')
      or (s.event_type = 'claim_submit' and e.path = '/api/claims' and e.matched_claim_id is not null and e.claim_source = 'user'))
  group by s.ordinal, s.event_type order by s.ordinal limit 8
), pair_definitions(from_stage, to_stage, branch, ordinal) as (values ${pairs})
, pairs as (
  select p.ordinal, p.from_stage, p.to_stage, p.branch,
    count(f.journey_id)::int as from_journeys,
    count(t.journey_id) filter (where t.last_at > f.first_at)::int as reached_later
  from pair_definitions p
    left join journey_stage f on f.event_type = p.from_stage
    left join journey_stage t on t.event_type = p.to_stage and t.journey_id = f.journey_id
  group by p.ordinal, p.from_stage, p.to_stage, p.branch order by p.ordinal limit 8
), stock as (
  select jsonb_build_object('distinctClaimIds', ${n("id")},
    'approved', ${n("id")} filter (where status = 'approved'),
    'pending', ${n("id")} filter (where status = 'pending'),
    'rejected', ${n("id")} filter (where status = 'rejected'),
    'userSource', ${n("id")} filter (where source = 'user'),
    'adminSource', ${n("id")} filter (where source = 'admin')) as data
  from public.sailor_claims limit 1
), created as (
  select jsonb_build_object('distinctClaimIds', ${n("c.id")},
    'userSource', ${n("c.id")} filter (where c.source = 'user'),
    'adminSource', ${n("c.id")} filter (where c.source = 'admin'),
    'userCurrentlyApproved', ${n("c.id")} filter (where c.source = 'user' and c.status = 'approved'),
    'userCurrentlyApprovedWithoutEventEvidence', ${n("c.id")} filter (where c.source = 'user' and c.status = 'approved' and a.matched_claim_id is null)) as data
  from cohort c left join approvals a on a.matched_claim_id = c.id and a.created_at >= (c.created_at at time zone 'UTC')
  limit 1
), submission_counts as (
  select jsonb_build_object('serverEvents', count(*)::int,
    'correlatedEvents', count(matched_claim_id)::int,
    'distinctClaimIds', ${n("matched_claim_id")},
    'userDistinctClaimIds', ${n("matched_claim_id")} filter (where claim_source = 'user'),
    'createdClaimIds', ${n("matched_claim_id")} filter (where submission_kind = 'created' and claim_source = 'user'),
    'reopenedClaimIds', ${n("matched_claim_id")} filter (where submission_kind = 'reopened' and claim_source = 'user'),
    'pendingRetryClaimIds', ${n("matched_claim_id")} filter (where submission_kind = 'pending_retry' and claim_source = 'user'),
    'unknownKindEvents', count(*) filter (where submission_kind is null or submission_kind not in ('created','reopened','pending_retry'))::int,
    'missingJourneyEvents', count(*) filter (where journey_id is null)::int) as data
  from submits limit 1
), approval_counts as (
  select jsonb_build_object('serverEvents', count(*)::int,
    'correlatedEvents', count(matched_claim_id)::int,
    'validCorrelatedEvents', count(*) filter (where matched_claim_id is not null and created_at >= claim_created_at)::int,
    'distinctClaimIdsObserved', ${n("matched_claim_id")} filter (where created_at >= claim_created_at),
    'userClaimIdsObserved', ${n("matched_claim_id")} filter (where claim_source = 'user' and created_at >= claim_created_at),
    'adminClaimIdsObserved', ${n("matched_claim_id")} filter (where claim_source = 'admin' and created_at >= claim_created_at),
    'newUserCohortApprovedObserved', ${n("matched_claim_id")} filter (where claim_source = 'user' and claim_created_at >= $1::timestamptz and created_at >= claim_created_at),
    'olderCohortApprovedObserved', ${n("matched_claim_id")} filter (where claim_created_at < $1::timestamptz),
    'beforeClaimCreationEvents', count(*) filter (where created_at < claim_created_at)::int) as data
  from approvals limit 1
), reopened_counts as (
  select jsonb_build_object('distinctClaimIds', ${n("r.matched_claim_id")},
    'approvedAfterReopenObserved', ${n("a.matched_claim_id")}) as data
  from reopened r left join approvals a on a.matched_claim_id = r.matched_claim_id and a.created_at >= r.reopened_at
  limit 1
), coverage as (
  select jsonb_build_object('eventsScanned', count(*)::int,
    'taggedInternalEventsExcluded', count(*) filter (where tagged_internal)::int,
    'uncorrelatedClaimEvents', count(*) filter (where event_type in ('claim_submit','claim_approved','claim_rejected') and matched_claim_id is null)::int,
    'adminSubmitEvents', count(*) filter (where event_type = 'claim_submit' and path = '/admin')::int,
    'legacyFormOpenEvents', count(*) filter (where event_type = 'claim_form_open')::int,
    'submitErrorEvents', count(*) filter (where event_type = 'claim_submit_error' and not tagged_internal)::int,
    'rejectionEvents', count(*) filter (where event_type = 'claim_rejected' and path = '/admin' and role = 'superadmin' and not tagged_internal)::int,
    'rejectedClaimIdsObserved', ${n("matched_claim_id")} filter (where event_type = 'claim_rejected' and path = '/admin' and role = 'superadmin' and not tagged_internal)) as data
  from events limit 1
), diagnostics as (
  select jsonb_build_object('searchResults', jsonb_build_object(
    'events', count(*) filter (where event_type = 'claim_search_result')::int,
    'successEvents', count(*) filter (where event_type = 'claim_search_result' and search_outcome = 'success')::int,
    'emptyEvents', count(*) filter (where event_type = 'claim_search_result' and search_outcome = 'empty')::int,
    'errorEvents', count(*) filter (where event_type = 'claim_search_result' and search_outcome = 'error')::int,
    'unknownOutcomeEvents', count(*) filter (where event_type = 'claim_search_result' and search_outcome is null)::int,
    'observedJourneys', ${n("journey_id")} filter (where event_type = 'claim_search_result')),
    'submitErrors', jsonb_build_object(${errors})) as data
  from eligible where coalesce(role, 'public') <> 'superadmin' limit 1
)
select stock.data as stock, created.data as created, submission_counts.data as submissions,
  approval_counts.data as approvals, reopened_counts.data as reopened, coverage.data as coverage, diagnostics.data as diagnostics,
  (select count(*)::int from cohort limit 1) as cohort_rows,
  (select jsonb_agg(jsonb_build_object('stage',event_type,'events',events,'missingJourneyEvents',missing_journey_events,'observedJourneys',observed_journeys) order by ordinal) from stage_counts limit 1) as stages,
  (select jsonb_agg(jsonb_build_object('from',from_stage,'to',to_stage,'branch',branch,'fromJourneys',from_journeys,'reachedLater',reached_later,'notObservedLater',from_journeys-reached_later) order by ordinal) from pairs limit 1) as ordered_pairs
from stock cross join created cross join submission_counts cross join approval_counts cross join reopened_counts cross join coverage cross join diagnostics
limit 1`;
  return { text, values: [window.start, window.end] };
}

export type ClaimMetricsAggregateRow = {
  stock: { distinctClaimIds: number; approved: number; pending: number; rejected: number; userSource: number; adminSource: number };
  created: { distinctClaimIds: number; userSource: number; adminSource: number; userCurrentlyApproved: number; userCurrentlyApprovedWithoutEventEvidence: number };
  submissions: { serverEvents: number; correlatedEvents: number; distinctClaimIds: number; userDistinctClaimIds: number; createdClaimIds: number; reopenedClaimIds: number; pendingRetryClaimIds: number; unknownKindEvents: number; missingJourneyEvents: number };
  approvals: { serverEvents: number; correlatedEvents: number; validCorrelatedEvents: number; distinctClaimIdsObserved: number; userClaimIdsObserved: number; adminClaimIdsObserved: number; newUserCohortApprovedObserved: number; olderCohortApprovedObserved: number; beforeClaimCreationEvents: number };
  reopened: { distinctClaimIds: number; approvedAfterReopenObserved: number };
  coverage: { eventsScanned: number; taggedInternalEventsExcluded: number; uncorrelatedClaimEvents: number; adminSubmitEvents: number; legacyFormOpenEvents: number; submitErrorEvents: number; rejectionEvents: number; rejectedClaimIdsObserved: number };
  diagnostics: { searchResults: { events: number; successEvents: number; emptyEvents: number; errorEvents: number; unknownOutcomeEvents: number; observedJourneys: number }; submitErrors: Record<typeof ERROR_KINDS[number], number> };
  cohort_rows: number;
  stages: { stage: string; events: number; missingJourneyEvents: number; observedJourneys: number }[];
  ordered_pairs: { from: string; to: string; branch: "core" | "optional_auth"; fromJourneys: number; reachedLater: number; notObservedLater: number }[];
};

export function aggregateClaimMetrics(row: ClaimMetricsAggregateRow, window: ClaimMetricsWindow, generatedAt = new Date()) {
  if (!row || !row.coverage || !row.approvals) throw new Error("Claim metrics aggregate is unavailable");
  if (row.coverage.eventsScanned > CLAIM_METRICS_EVENT_LIMIT || row.cohort_rows > CLAIM_METRICS_EVENT_LIMIT) {
    throw new ClaimMetricsCapacityError("Window exceeds 100000 relevant events or created claims; use a shorter window");
  }
  const approvalEvidence = row.approvals.validCorrelatedEvents > 0;
  return {
    version: 1, generatedAt: generatedAt.toISOString(), window: { ...window, timezone: "UTC", endExclusive: true },
    stock: { ...row.stock, scope: "current_all_sources_including_unidentified_QA", asOf: generatedAt.toISOString() },
    created: { ...row.created, scope: "created_rows_all_sources_including_unidentified_QA" },
    submissions: { ...row.submissions, distinctClaimIds: row.submissions.correlatedEvents > 0 ? row.submissions.distinctClaimIds : null,
      retryCoverage: "Observed only; historic pending retries were not instrumented" },
    approvals: { ...row.approvals, distinctClaimIds: approvalEvidence ? row.approvals.distinctClaimIdsObserved : null,
      evidence: approvalEvidence ? "observed_correlated_events_only" : "unavailable_no_correlated_approval_events",
      isExactTransitionCount: false },
    cohorts: { newUserClaims: row.created.userSource,
      approvedByWindowEndObserved: approvalEvidence ? row.approvals.newUserCohortApprovedObserved : null,
      currentlyApprovedWithoutInWindowApprovalEvidence: row.created.userCurrentlyApprovedWithoutEventEvidence,
      reopened: row.reopened, asOf: window.end },
    journeys: { stages: row.stages, orderedPairs: row.ordered_pairs.map((pair) => ({ ...pair,
      observedProgressionFraction: pair.fromJourneys > 0 ? pair.reachedLater / pair.fromJourneys : null })),
      unit: "anonymous_journey_not_person", authBranchOptional: true, maxEvents: CLAIM_METRICS_EVENT_LIMIT, sampled: false },
    diagnostics: row.diagnostics,
    coverage: { ...row.coverage, cohortRows: row.cohort_rows,
      metadataExtraction: "bounded_flat_scalars_including_recoverable_truncated_metadata",
      completeness: "unknown_historic_and_delivery_gaps", internalExclusion: "explicit_event_tags_only_stock_unfiltered" },
    caveats: [
      "Created claim rows are distinct claim IDs, not distinct people, sailors or submission attempts.",
      "Approval activity uses matching claimId events, never updated_at. Repeated approval writes can emit events without a new state transition.",
      "Observed event counts and journey progression are not complete conversions; missing correlation and uninstrumented retries are unknown, not zero.",
      "Core pairs allow authentication between match and form. optional_auth pairs are branch diagnostics, not required stages; direct profile entry can also skip search/match.",
      "Ordered pairs require a strictly later event in the same journey and window; multiple journeys, blockers and right-censoring can look like drop-off.",
      "No historical QA identity inference is attempted. source:internal means normal same-site referrals and is retained; explicit QA/test or dedicated internal flags are excluded. Approval actor role superadmin is not itself an exclusion.",
    ],
  };
}

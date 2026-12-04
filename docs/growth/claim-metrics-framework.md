# Claim metrics and drop-off framework

Prepared 4 December 2026. **Metrics-only release authorized; activation is recorded separately in the production release receipt.** No migration or new table is required. Read-only production SQL verification and full local validation are complete. These definitions do not claim measured growth or complete historical coverage.

## Measures with distinct meanings

| Measure | Unit and source | Meaning and limitations |
| --- | --- | --- |
| Newly created claims | DISTINCT `sailor_claims.id` created in the UTC window | Saved claim rows, split by user/admin source. Reopening an old row is not a new claim. Claims are not unique people, families or sailors. |
| Submitted claims | DISTINCT persisted IDs matched to server `claim_submit` on `/api/claims` | Observed saved submissions, not client attempts or raw event volume. New/reopened subsets can overlap across a window. Missing correlations are explicit. |
| Reopened claims | DISTINCT IDs in observed reopened server submissions | The original row creation date remains in its original cohort. |
| Pending retries | Explicitly classified historical observations only | The current handler deliberately emits no additional `claim_submit` for an already-pending acknowledgement. Retry volume is **not measured** by this release; a literal observed zero is not a complete total. |
| Current approved stock | DISTINCT IDs currently `status='approved'` | Query-time all-source stock, not approval activity during the window or past stock as of window end. No `updated_at` inference. |
| Approval activity | DISTINCT extant IDs matched to `claim_approved` on `/admin`, role superadmin | Observed event-backed activity. Repeated approved writes can emit events without a state transition; deduplication does not make this a first-ever-approval or exact transition count. |
| New-claim cohort approvals | DISTINCT new user claim IDs with an approval at/after creation and before window end | Event-backed outcome, not reconstructed full state history. A currently rejected claim may correctly have a prior observed approval. |
| Reopened cohort approvals | DISTINCT reopened IDs with approval at/after their first observed reopen in the window | Earlier approvals do not count for later reopens. Multiple status cycles remain one claim ID. |

Windows are **start inclusive, end exclusive**, UTC. The verified production schema has `usage_events.created_at` as timestamptz and `sailor_claims.created_at` as timestamp without time zone. The query explicitly interprets claim timestamps as UTC, uses timestamptz boundaries for events, and converts constant boundaries for claim reads, preserving bare indexed date columns. Non-UTC session tests cover these comparisons. `updated_at` is never read.

## Coverage before conversion

The endpoint exposes raw server event counts, correlated event counts, distinct observed IDs and coverage flags. When submission correlation is absent, `submissions.distinctClaimIds` is **null**, not zero submitted claims. Approval/cohort outcomes without correlated approval evidence are null and labeled unavailable. Fields ending in `Observed` remain literal observations, not complete totals.

Missing metadata, deleted claims, historic code, client blocking, delivery failures and rate limits create gaps. Reading a table with no matching event does not establish that no action occurred. Missing tables, database errors and exceeded safety caps return HTTP 503 without partial metrics or fabricated zeros. Current stock and created-row counts retain unidentified historical QA records and state that scope.

### Real fixed-window verification

Read-only verification on 4 December at 09:24:36 UTC used `[2026-11-04T08:29:41Z, 2026-12-04T08:29:41Z)`. It returned 25 current claim rows, 23 currently approved across sources, five new user-source rows, and five distinct correlated user approval IDs. Five historical submission events had **no claim IDs or journey IDs**. Fifteen relevant events were scanned. All new stage and diagnostic event counts were absent; ordered drop-off and historical distinct submitted claims are unavailable, not measured zero rates. This agrees with the earlier real baseline and does not activate instrumentation.

## Implemented anonymous event contract

`claimTelemetry.ts` creates a random UUID in same-tab sessionStorage only on claim actions. It expires 30 minutes after creation and is never derived from a user, email, sailor, name or note. Blocked storage/crypto silently leaves correlation unavailable. It is neither an identity nor an authorization token. The backend accepts UUID-only journey correlation and does not join sessions, visitors or users to fill historical gaps.

| Event | Actual signal | Diagnostic use |
| --- | --- | --- |
| `claim_landing_view` | Claim landing displayed | Landing to search continuity. |
| `claim_search` | First search request in the component | Search to match selection; no search text. |
| `claim_search_result` | Success, empty or error outcome, once per outcome/component | Distinguish no match from unavailable search. No names, sail numbers or result rows. |
| `claim_match_select` | Profile selected from claim search | Match to eligible form; may pass through auth. |
| `claim_signin_start` | Actual auth attempt starts with safe internal claim intent | Optional auth branch, not a required step for signed-in users. |
| `claim_auth_return` | Actual authenticated claim-flow return | One-time marker; confirmation-email initiation and unrelated profile browsing do not qualify. |
| `claim_form_view` | Eligible, non-demo claim form opens | Form to attempt; not the earlier login-required CTA. |
| `claim_submit_attempt` | Client starts preparation/request | Attempt to saved submission. Already-pending acknowledgements may lack a new server event. |
| `claim_submit_error` | Closed failure category | Identify observed account preparation, sign-in, rate-limit, request, server, confirmation or network failures. No raw response text. |
| `claim_submit` | Server saves a new claim or reopens a rejected one | Persisted claimId, valid journeyId where available, and authoritative `submissionKind: created|reopened`. |

The server decides submission kind, ignoring client-supplied kind. Pending retries retain existing no-duplicate behavior. The reader can identify explicitly classified legacy pending-retry events if they exist, but the writer does not emit them. Legacy `created:true` maps to created; `created:false` maps to reopened, matching historical server behavior.

Old `claim_cta_click` and `claim_form_open` remain separate legacy signals. They are not relabeled as landing/form stages. The public `/api/usage` endpoint rejects browser-supplied `claim_submit`, `claim_approved` and `claim_rejected` before auth or database work. Existing lifecycle handlers remain authoritative.

## Core path and optional auth branch

The **core diagnostic edges** are landing → search → match → eligible form → attempt → server save. The **optional auth edges** are match → sign-in, sign-in → authenticated return, and authenticated return → form. Each edge carries `branch: core|optional_auth`; the response declares `authBranchOptional: true`. Match → form permits authentication in between. There is no form → sign-in edge.

Already-signed-in users are not required to traverse auth. Direct profile entry can also skip landing/search/match. Each pair uses the same valid UUID and a strictly later destination event than the journey's first origin event within the window. A later retry can count even if an earlier destination occurred before the origin. Repeated events do not inflate distinct journey denominators.

`fromJourneys`, `reachedLater` and `notObservedLater` are aggregate observed counts. A progression fraction is null with no denominator. These are **recorded-journey diagnostics, not people-based conversion rates or proof of abandonment**. Optional branches, repeat journeys, missing delivery and window censoring must be considered. Do not divide raw event totals into conversions, use visitor IDs as missing journey substitutes, or claim precise growth from tiny samples.

`diagnostics.searchResults` reports closed success/empty/error/unknown outcome counts and distinct observed journeys. `diagnostics.submitErrors` reports the fixed categories `form_invalid`, `account_setup`, `sign_in`, `rate_limited`, `request_rejected`, `server`, `unconfirmed`, `network`, `unknown`. Unexpected historic error text maps to unknown; no free text is returned. Counts describe observations, not distinct failed people or independently verified causes.

## Privacy, metadata and QA

Metadata is allowlisted, scalar and serialized as valid JSON of at most 500 characters. Claim/journey correlation and explicit traffic tags have priority over optional metadata. No verification notes, private referral answers, names, contacts, raw search text, auth tokens or raw error messages are added. The aggregate endpoint returns no row-level claim, requester, sailor, visitor, session or journey identifiers. Existing coarse acquisition fields remain; this change does not broaden them.

Activity is excluded for `source: qa|test`, dedicated `trafficType: qa|test|internal`, or boolean `qa:true` / `isInternal:true`. The new writer retains only closed traffic values and actual booleans. **`source:internal` alone is retained:** existing acquisition code uses it for ordinary same-site referrals, not staff identity. Explicit tags are self-reported classification signals, not authenticated proof or a historical identity policy. Stock/created rows remain unfiltered. Superadmin client journey activity is excluded, but superadmin-authored public claim approvals remain included because approval requires an admin actor. Admin invitations are not `/api/claims` submissions.

## Bounded private endpoint

`GET /api/admin/claim-metrics?start=2026-12-01&end=2026-12-04`

The route authenticates with the existing `requireSuperadmin` pattern **before validation and metric reads**. It is dynamic, Node.js, private/no-store on success and failure. Date-only inputs mean midnight UTC; ISO inputs must end in Z (seconds, optional exactly three millisecond digits). Default end is now and default start is 30 days earlier. Invalid, future, reversed, empty, repeated and unknown parameters are rejected. Maximum window: 90 days. There is no client-controlled SQL, grouping or row limit.

One parameterized query uses the existing shared pool. Relevant events and created cohort rows use a 100,001-row sentinel; exceeding 100,000 rejects rather than publishing sampled totals. Current stock is an all-time aggregate, bounded by the operation deadline rather than a misleading row sample. Auth and query operations each have an 8-second bound; request cancellation uses existing pool lease retirement. No pool size, timeout configuration, cache tag, approval rule or account behavior is changed.

Exact-key bounded SQL scalar extraction avoids failing `meta::jsonb` casts on historic truncated JSON. It can recover intact flat correlation fields, not arbitrary nested metadata. All SQL reads have explicit result limits; only needed fields and aggregate output are selected.

## Validation and activation

Correctness tests use isolated PGlite fixtures or mocked endpoints, never production users/claims. They cover auth, date/cap bounds, UUID/metadata privacy, stock/activity/cohort distinctions, duplicate/reopen/pending semantics, orphan correlations, UTC across session timezones, QA versus ordinary internal referrals, optional auth edges, one-time real auth returns and safe diagnostic categories. They are tests, not synthetic analysis datasets.

The exact current HEAD plus the 22 source/test files is validated in an ignored snapshot; unrelated untracked auth/import/report work and real environment files are excluded, existing dependencies are reused, and dummy public configuration is used. Final full-suite/build/bundle counts belong to the validation receipt and investigation report, not an inferred passing claim here.

The user authorized deployment of this metrics-only batch on 4 December 2026, separately from the earlier claim-only release. Scope is the 22 validated code/test paths plus this framework document. The agent verifies exact-SHA CI, production deployment and live endpoint privacy before declaring activation. No automated outreach, recurring task, schema migration, dashboard UI or production setting change is included. Naturally arriving journeys provide future measurement; no live test claims or approvals are needed.

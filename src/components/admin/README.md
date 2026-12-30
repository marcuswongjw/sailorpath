# Admin UI modules

## Layout

| File | Role |
|------|------|
| `AdminDashboard.tsx` | Auth gate, area/view URL nav, hook composition, panels |
| `AdminWorkspaceLayout.tsx` | Shared sidebar, page title, skip link, and leave-guard wiring |
| `AdminSignInGate.tsx` | Guest sign-in CTA on admin host (U4 — no bare 404) |
| `adminNav.ts` | Canonical `?area=&view=` helpers; legacy `tab`/`sub` bookmarks rewrite |
| `useAdminAuth.ts` | Session, loading, `adminRole`, `isSuperadmin` |
| `useAdminData.ts` | Sailor/regatta/results lists, lazy fetch, `hasFullResults`, `refreshResultsList`, patch helpers; owns `selectedRegattaId` (fetch coupling) |
| `useAdminNotifications.ts` | Claims/support badge counts + 60s poll |
| `mergeSailorsClient.ts` | Shared `POST /api/admin/sailors/merge` + list updates (Sailors + ILCA) |
| `useAdminSailors.ts` | Filters, sort, columns, selection, duplicates, bulk, CRUD, best3, empty-series, backfill |
| `useAdminRegattas.ts` | Filters, form, CRUD (+ cascade results) |
| `useAdminResults.ts` | Result form, save/delete, DNS fills (receives selectedRegattaId from data) |
| `useAdminCompetitions.ts` | Competitions modal open/close + refresh |
| `AdminSailorsPanel.tsx` | Sailors directory (filters, bulk, form, table) |
| `AdminRegattasPanel.tsx` | Events workspace (weekend list + class detail) |
| `AdminRegattaEventList.tsx` | Scannable weekend picker with series progress and event delete |
| `AdminResultsPanel.tsx` | Results editor: searchable regatta picker, sailor filter, DNS fill |
| `AdminSelectionPanel.tsx` | Sailors → Selection (campaigns, participation drops) |
| `AdminEmptyState.tsx` | Shared empty state for list panels |
| `AdminQueueStatus.tsx` | Shared unavailable/retry banner for inbox queues |
| `AdminCompetitionsPanel.tsx` | Per-sailor results modal from Sailors |
| `AdminSuggestionsPanel.tsx` | Family result uploads queue |
| `ClaimsAdminPanel.tsx` | Profile claims review queue |
| `PromoteAdminPanel.tsx` | Fleet promotion / demotion tools |
| `SupportInboxPanel.tsx` | Support inbox |
| `AdminStatsPanel.tsx` | Insights → Platform metrics |
| `AdminAuditLogPanel.tsx` | Settings → Audit log: live `admin_change_log` trail |
| `AdminMetricsGuide.tsx` | Static KPI playbook (`/admin/metrics`) |
| `adminConstants.ts` | Sailor table column defs + localStorage keys |
| `parseApi.ts` | Shared JSON response parser for admin fetch calls |
| `../AdminDashboard.tsx` | Re-export for existing imports |
| `../ClaimsAdminPanel.tsx` etc. | Thin re-exports for old import paths |

Shared types: `src/types/{sailor,regatta,result,import}.ts`.

## Data-loading behavior (preserve)

- Ranking tabs (`analysis` / `ilca`) and Sailors → Selection load `?all=1` and set `hasFullResults`.
- Results editor loads per `regattaId` and **merges** into `resultsList`.
- `refreshResultsList({ regattaId? })` — per-regatta merge vs full replace + `hasFullResults`.
- Delete sailor/regatta cascades local results; merge updates lists via `mergeSailorsClient`.
- Destructive confirms include entity names + cascade counts; bulk sailor delete requires typing `DELETE`.

**IA:** Today, Events & results, Sailors, Inbox, Insights, Editorial, Messages,
Pathway, and Settings & audit. URL sync uses `?area=inbox&view=claims`. Legacy
`?tab=ops&sub=claims` bookmarks rewrite to the canonical address.

Claims, family uploads, coach access, and support use standalone panels.
Shell keeps auth gate, area navigation, and hook wiring only.

**Platform metrics** shows live COUNT/DISTINCT cards (`AdminStatsPanel` +
`GET /api/admin/stats`, cached ~60s), including scale and demographics.
`/admin/metrics` remains the definitions playbook. Usage events still write via
`POST /api/usage`.

**Settings → Audit log** (`?area=settings&view=audit`): live `admin_change_log` via
`GET /api/admin/change-log`.

## Cache invalidation

After result / regatta / ranking-relevant sailor writes (including
**promote** and ranking-field **bulk**), Route Handlers call
`revalidatePublicRankings()` (`src/lib/revalidatePublic.ts`). That marks shared
`unstable_cache` tags (`fleet-rankings`, `ilca-rankings`, `public-regattas`) and ISR
paths (`/sg/optimist/gold`, silver, ILCA, regatta directories, `/api/rankings`) so public
boards refresh without waiting for the 60s timer.

Heavy panels (ILCA / Claims / Promote / Support) are
`next/dynamic` loaded so opening Sailors does not pull every workspace into
the first paint.

## Data fetching

Admin list loads use **TanStack Query** (`AdminQueryProvider` + `useAdminData`):

| Key | Endpoint |
|-----|----------|
| `admin/sailors` | `GET /api/admin/sailors?all=1` |
| `admin/regattas` | `GET /api/admin/regattas?all=1` |
| `admin/results/all` | `GET /api/admin/results?all=1` (ranking tabs) |
| `admin/results/regatta/:id` | per-event results editor |
| `admin/regatta-suggestions` | `GET /api/admin/regatta-suggestions` |

Queries enable only for the active workspace. Mutations still patch the cache via
`setQueryData` helpers (`setSailorList`, `patchResultsFromImport`, …), then call
`invalidateSailors` / `invalidateRegattas` / `invalidateResults` /
`invalidateAllLists` so the next read hits the server.

## Bundle analysis

```bash
npm run analyze   # ANALYZE=true next build --webpack → .next/analyze/*.html
```

CI also runs `npm run check:bundle` after the production build. The check caps
total client JavaScript at 2.5 MB and any individual chunk at 400 KB; update a
budget only when an intentional feature justifies the measured increase.

See `docs/BUNDLE_ANALYSIS.md` for how to read reports and current findings.

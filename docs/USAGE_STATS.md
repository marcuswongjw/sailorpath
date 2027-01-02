# Stats & usage tracking

> **Live Stats:** Admin → **Stats** tab (or `GET /api/admin/stats`) — lean
> COUNT/DISTINCT cards, cached ~60s. No full-table result scans.
>
> **Metrics playbook (definitions):** [`/admin/metrics`](/admin/metrics)
> documents what to track and why. Event ingestion remains via `usage_events`.

## Goals

1. Know **what the product holds** (inventory): sailors, fleets, regattas, claims, support — via DB / metrics guide.
2. Know **how people use the site** (traffic): rankings, profiles, sample, admin, search — without stalking individuals.
3. Keep **ops history** in `logs/app.log` (builds, migrations, incidents).

## What we track

| Layer | Where | What |
|-------|--------|------|
| **Inventory** | Existing tables | Counts of sailors, regattas, results, profiles, pending claims, new support, fleet split, claimed profiles |
| **Usage events** | `usage_events` | `event_type`, `path`, optional `role`, anonymous `session_id`, small `meta` JSON |
| **Ops log** | `logs/app.log` | Manual/automated notes for tests, builds, deploys |

### Event types (current)

| Type | When |
|------|------|
| `page_view` | Generic navigation |
| `ranking_view` | Gold / Silver standings |
| `profile_view` | Public sailor handle pages |
| `search` | Search page |
| `sample_view` | `/sample` demo |
| `admin_open` | Admin shell |
| `claim_submit` / `claim_approved` / `claim_rejected` | Claim lifecycle |
| `import` | Regatta import |
| `support_submit` / `waitlist_submit` | Support / waitlist |
| `register` | Account created — email sign-up (`mode: confirm\|session`), or a first Google (`mode: google`) / Telegram (`mode: telegram`) sign-in |
| `login` | Sign-in to an existing account — email, Google or Telegram (`mode`) |
| `nav_perf` | Client navigation timing |

Google sign-in completes on `/auth/callback`. The server tags the redirect with a
one-time `sp_auth=new|returning` marker (new = `auth.users.created_at` under 5
minutes old); `AuthReturnBeacon` turns it into `register` or `login` and strips
it from the URL. Telegram sign-in (`/auth/telegram/callback`) tags the same
marker as `new.telegram` / `returning.telegram`, so the beacon records
`mode: telegram`. Linking Telegram to an existing account is not recorded.

### Privacy rules

- **No** email, full name, sail number, or free-text notes in usage events.
- Paths are **pathname only** (query strings stripped — may contain tokens).
- Session id is a **browser sessionStorage UUID**, not a login id.
- Role is coarse (`public` / profile role) when known.
- `meta` is **allowlisted** (`sanitizeUsageMeta` in `src/lib/usage.ts`) — unknown keys are dropped.

## How it works

```
Browser (UsageBeacon)
    → POST /api/usage  { eventType, path, sessionId }
    → rate-limited (IP + session)
    → trackUsage() → INSERT usage_events

Superadmin
    → Admin → Stats     (live cards via GET /api/admin/stats)
    → /admin/metrics    (static KPI playbook — definitions)
```

### One-time setup

Run in Supabase SQL Editor:

```sql
-- file: src/db/migrations/016_usage_events.sql
```

Hot-path indexes: `040_indexes_hot_paths.sql` (includes `usage_events(created_at, event_type)`).

## Rate limits

| Route | Limit |
|-------|--------|
| `POST /api/usage` | 120 / min / IP; 30 / min / session |
| `POST /api/claims` | 10 / hour / user+IP |
| `POST /api/support` | 5 / 15 min / IP |

Uses Upstash Redis when `UPSTASH_REDIS_REST_URL` + `UPSTASH_REDIS_REST_TOKEN`
are set; otherwise falls back to in-process memory (resets on cold start).
**Turn Upstash on in production** so abuse limits survive Vercel instance churn.
Check `rateLimit` on superadmin `GET /api/health?diagnostics=1`.

## Files

| Path | Role |
|------|------|
| `src/db/schema.ts` → `usageEvents` | Drizzle model |
| `src/db/migrations/016_usage_events.sql` | SQL migration |
| `src/lib/usage.ts` | `trackUsage` + event type allow-list |
| `src/lib/rateLimit.ts` | Memory + optional Upstash limiter |
| `src/app/api/usage/route.ts` | Public write |
| `src/components/UsageBeacon.tsx` | Client page tracking |
| `src/components/AuthReturnBeacon.tsx` | Google / Telegram sign-in return → `register` / `login` |
| `src/components/admin/AdminMetricsGuide.tsx` | KPI playbook UI |
| `logs/app.log` | Ops log |

The default `/api/health` is an inexpensive application liveness check and does not test the database. Detailed diagnostics require a signed-in superadmin and `?diagnostics=1`.

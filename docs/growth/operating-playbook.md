# SailorPath Growth Operator

## Purpose

Increase distinct legitimate claimed sailor records and repeat useful visits. Keep public browsing free. There is no revenue, advertising purchase or contact-harvesting goal. Start with Singapore Optimist families and their adult club/coach networks; do not expand pilot scopes automatically.

**Current owner scope — 4 December 2026:** implement increasing legitimate claims only. Use `outputs/gtm-2026-12-04/claim-improvements-status.md` for the active implementation and remaining checks. Other acquisition/retention work and proactive outreach are deferred. The owner approved focused code and tests in the existing Next/Supabase/Vercel project, not a host migration or production/outbound execution. This scope supersedes the older script-only restriction below.

One weekly Manus task executes four role-specific passes. These are operating roles, not four always-on services or four newly created account profiles. Start lean; split into independent agents only when queue volume justifies it.

## Agent responsibilities

**Growth Analyst** runs `node scripts/growth/metrics.mjs`, reads `.work/growth/metrics-latest.json`, compares successful snapshots, and reports data quality. Use only aggregate counts. Missing access is unavailable, never zero. Stock changes include reversals and merges. Event totals are not an ordered funnel. Existing anonymous browser IDs are not unique people, accounts or families. Current metrics exclude most admin/auth traffic but may still include QA/internal browsing.

**Regatta Campaign Scout** runs `node scripts/growth/run.mjs`, reads its returned brief and `.work/growth/draft-queue`, and selects at most two relevant candidates. First execution establishes a baseline rather than announcing all historical pages as new. Scanning is limited to the first current-year public results page per configured scope. Card text is not every race score or a publication ledger. Existing result-import monitors own discovery and importing: never duplicate or alter them.

**Community Editor** turns approved candidates into one concise group-share draft and one owned-channel draft. Link to the specific scorecard, with optional profile discovery and a separate private-logbook next action. Use `utm_source`, `utm_medium`, `utm_campaign` and `ref` tags from the kit. Full campaign attribution is not yet end-to-end measured; current coarse source is usable, while persistent ref propagation requires instrumentation. Do not claim delivery, reach or completed shares from drafting a message or opening a share sheet.

**Retention Planner** recommends the next useful return moment: relevant results publication/correction, next regatta planning, or a voluntary post-sail reflection. It can prepare one general private-logbook prompt without reading any diary contents. It never infers a person's sailing schedule, location, age, family relationship or private goals. If there is no useful update, recommend no send rather than manufacturing a reason to visit.

## Weekly execution

1. Read this playbook and the approved GTM plan in `outputs/gtm-2026-12-04/sailorpath-growth-plan.md`. Check for a newer owner decision in this task. Preserve unrelated repository changes.
2. While the claims-only scope is active, run the aggregate metrics script and the focused claim regression tests. Do not generate broader campaigns. Node and existing repository dependencies suffice; no global installation, daemon or laptop cron is needed. Agents may prepare and test focused local claim code within the settled existing stack. Preserve unrelated work and never treat a staged change as deployed. Run metrics only with existing authorized access; do not export secrets, weaken TLS or ask for private diary exports.
3. Follow the latest hands-off plan in `outputs/gtm-2026-12-04/hands-off-action-plan.md`: agents choose routine priorities and own diagnostics, research and preparation. Do not give Marcus a routine decision list, club-recruitment task or export request. Report completed work, measured signals and only genuine access or consequential-action exceptions. Save and link the concise brief in this task. Keep at most two source/campaign candidates; no automatic increase in cadence or spend.
4. When a candidate needs source checks, inspect at most two official organiser sources. Follow `AGENTS.md`: verify event/year/dates/class/revision; visually inspect official PDF screenshots and compare race scores/metadata before any result import or assertion of PDF verification. If no PDF can be found, state where searched and say corroboration is unavailable. Source-status labels on SailorPath alone are not independent verification.
5. Do not send, publish, create social containers, run imports, change approvals, change privacy settings, modify production, or buy anything. Ask for exact-content/destination confirmation before consequential outbound actions. An approved draft is not an approved audience or publishing action.

## Operational state and failures

`pilot.json` keeps the only pilot scope and maximum draft count. Public campaign drafts and deduplication state live in `.work/growth/`, already ignored by Git. Run reports live in `outputs/growth/runs/`. Draft IDs are stable for the card fingerprint. A prior successful metrics snapshot survives failed reads. A failed scope retains its scout state and must be reported, not counted as no changes. The scout lock prevents concurrent local runs; after a crash, inspect processes before removing a stale lock. Do not automatically erase state to rerun a campaign.

The scout creates local drafts only; it does not supply a durable delivery queue. The current cap selects at most two changed cards and does not retain all excess changes as a campaign backlog. This is acceptable for the one-cohort pilot; change queue design before expansion. Card changes may be corrections, and first-page churn can miss older rows. Manual event-led campaigns remain necessary until a canonical publication event/ledger is available.

## Prerequisites for outbound automation

Confirm the correct SailorPath social account, adult/guardian partner contacts, and opted-in delivery audiences. The Instagram connector observed in this task pointed at `@generations.fitness` and needed login; it must not be used as SailorPath's account. Do not alter that unrelated account.

Before lifecycle sends, implement dedicated notification preferences, quiet/no-update suppression, unsubscribe checks, a durable outbox, per-user idempotency and retry limits, a kill switch, and audit records. Reuse existing following email and Telegram delivery code instead of sending a second overlapping alert. Current approval welcome email is transactional and does not grant marketing consent.

## Stop and review

The initial schedule is a six-week draft-only pilot. Review its value after two runs and before expiry. Owner controls pauses in Manus Scheduled Tasks; this task's schedule can be disabled using `manus-config schedule update --enabled=false`. Runs depend on the selected desktop being reachable; no independent persistent host or cloud migration is configured. Manus executions use credits; no spending cap is enforced by this file. Do not increase cadence, fan-out or spend without an owner decision.

## Developer checks

Run `node --test scripts/growth/*.test.mjs` for the original scout/metrics kit. Focused Next.js claim routes/UI were subsequently changed locally under the current owner instruction; run the application tests listed in `claim-improvements-status.md` for those changes. Read the relevant installed Next documentation before further code changes. In-memory SQL tests are not a live baseline and no production claim data has been queried by this implementation.

## Activation receipt — 4 December 2026

The service confirmed “SailorPath weekly growth pilot — drafts only” as active and enabled at 15:08 Singapore time, repeating every 604,800 seconds. Expiry: 16 January 2027 at 00:00 Singapore time. Lite execution mode; attached skills: deep-research and data-analysis; target: this desktop and SailorPath folder. It reuses the current task rather than creating a new task per run.

The receipt reports `runMode: ask_user`. Confirmation may be needed at firing; fully unattended execution has not been demonstrated. No scheduled firing, notification delivery or public campaign execution has occurred. The two local scout runs were manual finite tests, not proof of scheduled execution. Metrics access remains unavailable. Review the first firing and this mode before describing the system as fully autonomous.

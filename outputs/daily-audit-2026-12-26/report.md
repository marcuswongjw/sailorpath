# SailorPath Daily Audit Report — 2026-12-26

- **Project:** `fdziuyexczkngvugvsbu`
- **Audit Log Source:** `daily_audit_20261226` (`4` entries in `public.admin_change_log`)
- **Scope:** Production data remediation after user approval. No source-code deployment or Git commit.
- **Previous audit:** `daily_audit_20261225` (SYSC 2027 metadata, 3 monitors marked reviewed, 1 keep-separate pair).

## 1. Snapshot after remediation

| Check | Result |
| --- | --- |
| Sailors | 8,398 (was 8,446; 48 emptied duplicates deleted) |
| Published result sheets | 680 |
| Result rows | 24,670 |
| Blank-name sailors | 1 (`9865df43-d2dc-528f-8886-d846a9a62ea0`, sail `AUS1613`) |
| 23 Dec pending-delete rows remaining | 0 |

## 2. Executed remediation

1. **Pending deletes.** Deleted all **48** emptied 23 Dec duplicate sailor rows from [`2026-12-23-pending-deletes.sql`](file:///Users/marcus/Documents/GitHub/sailorpath/scripts/audits/2026-12-23-pending-deletes.sql) after confirming 0 results, participants, claims, parent links, aliases, and other sailor references.

2. **CSC Optimist Championship 2027 metadata** from visually inspected Notices of Race (6 pages each):
   - Silver `31bc7a48-248e-43c4-ad67-45cd51663021`: `nor_url` `https://cdn.revolutionise.com.au/events/corxsze84yqijwjs.pdf`; registration `https://www.csc.org.sg/csc-optimist-championship-silver-fleet-entry-form/`; entry close 4 January 2027 1700h; scoring 1 race constitutes, <5 total, ≥5 one discard. Dates kept 16–17 January 2027.
   - Gold `8f029c9e-deb8-4d6b-9ff6-1dfc14d58527`: `nor_url` `https://cdn.revolutionise.com.au/events/vlgmqp7iir8wapkg.pdf`; registration `https://www.csc.org.sg/csc-optimist-championships-entry-form-gold-fleet/`; same entry close and fees; scoring 2 races constitute, <5 total, ≥5 one discard. Dates kept **23–24 January 2027** despite the NoR schedule table listing January 25.

3. **Result-import monitors** re-marked `reviewed` after live-source checks. The 27 Dec 01:00 UTC cron then overwrote five of those reviews: All Japan, ILCA Asian, WAIODA, and X-15 returned to `waiting`; Sail Brisbane returned to `error` (HTTP 403). Euromed and RFBYC were not in that scan batch and still show `reviewed`.

| Event | Live source check |
| --- | --- |
| 6th ILCA Asian & Open 2026 | `Result-All-Class-Final.pdf` Last-Modified 22 Dec 2026 03:47:03 GMT, sha256 `859bd2af…`, visually inspected 7 pages: 46/29/27/19/21. Header still says provisional as of 10:22 on 21 December 2026. |
| 58th All Japan Optimist 2026 | RRS `217030` still the latest results document. PDF Last-Modified 23 Nov 2026 14:15:17 GMT. Visually inspected: 90 boats, 4 races. |
| Sail Brisbane 2026 | Browser User-Agent got HTTP 200. Sailwave alpha–echo Last-Modified 18 Dec 2026. Live captions match the 14 published sheets. |
| X-15 Asian Cup 2026 | Class site still has no results PDF. Japan WingFoil Association posted a 26 Dec recap with photos only. Six published sheets unchanged. |
| WAIODA Optimist WA States 2026 | Sportspage HTML Last-Modified 18 Nov 2026. Open 23 / Intermediate 19 unchanged; pages still labelled provisional. |
| RFBYC ICR 2026 | Sportspage HTML Last-Modified 6 Dec 2026. Six sheets unchanged (9/18/6/32/14/5); pages still labelled provisional. |
| 26th MAPFRE Euromed 2026 | Official CSV still `Status: final`, last updated `2026-12-20T16:45:27`. 322 entries unchanged. No separate official PDF. |

## 3. Items intentionally left untouched

- Blank-name `AUS1613` (`9865df43-d2dc-528f-8886-d846a9a62ea0`).
- `rsyc-2026-gold` / `rsyc-2026-silver` knockout race-score backfill (`updated_at` still 9 Nov 2026).
- Other Q1 2027 events still missing deadlines/scoring: 23rd SAFYC Regatta 2027, 7th CSC ILCA Open 2027, Hong Kong Race Week 2027, 23rd Langkawi International Regatta 2027.

## 4. Public pages

After the 1-hour calendar cache expired, `/regattas/csc-optimist-championship-2027-silver` and `/gold` showed the NoR links, entry-form URLs, and 4 January 2027 deadlines. Gold dates remain 23–24 January 2027. The calendar cards now link the same NoR PDFs and entry forms.

## 5. Retained SQL

- Migration: [`20261226164000_daily_audit_csc2027_pending_deletes_and_monitors.sql`](file:///Users/marcus/Documents/GitHub/sailorpath/src/db/migrations/20261226164000_daily_audit_csc2027_pending_deletes_and_monitors.sql)
- Working files: `.work/daily-audit-2026-12-26/`

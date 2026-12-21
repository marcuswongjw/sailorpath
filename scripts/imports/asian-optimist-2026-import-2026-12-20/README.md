# 2026 Optimist Asian & Oceanian Championship — full import, 20 December 2026

## Imported live

- Reused existing parent event `2026 Optimist Asian & Oceanian Championship` (`e2af43c1-f231-431d-8b6c-b4b2f8d05cea`, slug `2026-optimist-asian-oceania-championship`), 12–19 December 2026, Colombo Port City, Sri Lanka.
- Published one Optimist overall class sheet (`6b224549-42f8-55cc-9ab7-01d629f079db`, slug `2026-optimist-asian-oceanian-championship-overall`): 131 entries, 10 races (`1Q–5Q`, `6F–10F`), 1 discard each, 1,310 individual race scores.
- All 5 pages of the official Sailti/IODA Overall Results PDF were rendered to PNG and visually inspected, then cross-checked against the official Sailti HTML table (0 mismatches across all 131 entries and 1,310 scores; gross and net scores reconciled for every competitor, including decimal DPI scores for AUS 1936).
- 98 existing sailor profiles reused (79 exact normalized name/alias matches + 19 individually reviewed matches; existing profile fields verified unchanged via `md5` check); 33 new source-faithful profiles created (`club = 'N/A'`, no invented DOB).
- Overseas sheet has `counts_for_ranking = false`, preserving Singapore ranking policy.
- Activated `2026-iod-asian-oceanian` in `asian_optimist_index_events` (`02-update-asian-index.sql`, Grade 150, 131 entries, 21 MNAs, 10 races, 1 discard, `result_status = 'verified'`), rolling over from the 2025 edition under annual series rollover.

## Official sources

- **Official Final PDF:** https://scoring.sailti.com/public/download/overall-datetime-pdf/11525/1/latest (`12/18/2026 - 14:48:05`, 5 pages, no provisional marker)
- **Source PDF SHA-256:** `31d934332ebf1b34c0af9f1ecbe8714bc2e6832410276994a0175dcc08432ca4`
- **Official Result Page:** https://2026asianoceanians.optiworld.org/en/default/races/race-resultsall
- **SailorPath Live Sheet:** https://sailorpath.com/sg/optimist/regattas/2026-optimist-asian-oceanian-championship-overall (canonical hub: https://sailorpath.com/regattas/2026-optimist-asian-oceania-championship/results/optimist)

## Verification

- Transactional dry-run (`ROLLBACK`) passed all preflight, score reconciliation, participant, and profile-immutability assertions.
- Production `COMMIT` succeeded and idempotent replay verified cleanly (`131` `regatta_results`, `131` `regatta_result_participants`, `1,310` `regatta_race_results`, `admin_change_log` audit recorded).

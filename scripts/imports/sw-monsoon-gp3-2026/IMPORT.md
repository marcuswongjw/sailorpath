# 2026 SW Monsoon GP3 WingFoil import

## Scope

Imported the official Wingfoil Fleet sheet for 2026 SW Monsoon Grand Prix Series 3 into SailorPath specialist scorecards.

- Event: 2026 SW Monsoon Grand Prix 3, 10–11 October 2026, National Sailing Centre
- SailorPath id: `sw-monsoon-series-gp3-2026`
- Storage: `wingfoil_regattas` JSON scorecard, matching the existing 2026 SW GP1/GP2 path
- Ranking: not counted (`WingFoil` has no national ranking)

## Official sources

Notice board: https://www.racingrulesofsailing.org/documents/14698/event

| Document | URL | Title | Status |
| --- | --- | --- | --- |
| GP3 event sheet | https://www.racingrulesofsailing.org/documents/212815 | GP3 Final Results.pdf | Final as of 0:30 on 19 October 2026 |
| Combined series | https://www.racingrulesofsailing.org/documents/212816 | Wingfoil Combined Series Final Results.pdf | Final as of 0:33 on 19 October 2026 |
| GPS Speed Challenge | https://www.racingrulesofsailing.org/documents/211478 | GPS Results.pdf | Results as of 10 October 2026 |

PDF pages were rendered and visually compared. Text extraction was empty, so the tables were read from screenshots.

## Visual comparison

Wingfoil Fleet: Sailed 3, Discards 0, To count 3, Entries 12, Appendix A.

Every rank, name, sail number, race score, DNF/DNC code, gross, and nett on the GP3 event sheet matches the imported scorecard. Combined-series races R17–R19 match the GP3 event sheet for all 12 sailors.

Scoring codes on the GP3 sheet: DNF 13, DNC 14. Discards: none.

## Production audit

- Parent specialist row: 1 (`sw-monsoon-series-gp3-2026`, published)
- Result rows: 12
- Race-score rows: 36
- Reconciliation exceptions: 0
- Live `/api/wingfoil` returns the completed GP3 scorecard from the database

This is a production data import. Source-code seed updates are local and uncommitted.

## Not imported

- GPS Speed Challenge: official sheet publishes speeds in knots, not Appendix A race scores. 2025 GPS was stored as notional race scores; the 2026 sheet cannot be converted without inventing scores.
- Combined series sheet: SailorPath calculates series standings from round scorecards. Official combined totals were used only as corroboration.

## Series discrepancy left unresolved

Official combined series uses a 12-boat series fleet, so GP1/GP2 DNF/DNC scores are 13/14. SailorPath GP1/GP2 scorecards keep the event-sheet fleet sizes (DNF 11). Combined also omits Sven Welak, who is on the SailorPath GP1 sheet as DNC. After GP3, SailorPath series nett scores therefore do not match the official combined nett scores. GP1/GP2 were not rewritten in this import.

# 2025 ILCA 4 Youth World Championships — Production Import Summary

- **Event:** 2025 ILCA 4 Youth World Championships (Cabrillo Beach Yacht Club, San Pedro, Los Angeles, USA)
- **Dates:** 2025-07-19 to 2025-07-26
- **Official Source:** `https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html` (Official Sailwave HTML on `2025ilca4youth.ilca-worlds.org`)
- **PDF Corroboration Status:** Unavailable. Searched `https://2025ilca4youth.ilca-worlds.org/`, `https://2025ilca4youth.ilca-worlds.org/results/`, and `https://jpvm.org/results/2025/ILCA_4_6_Youth_World_Championships/ILCA4/`; no standalone official PDF was published. Verified directly against the official Sailwave HTML hosted on `ilca-worlds.org`.
- **Retained SQL Inventory:**
  - `scripts/imports/2025-ilca4-youth-worlds/01-boys.sql`
  - `scripts/imports/2025-ilca4-youth-worlds/02-girls.sql`

## Production Verification Outcome
- **Parent events:** 1 (`2025-ilca-4-youth-world-championships`)
- **Published sheets:** 2
  - `2025-ilca-4-youth-worlds-boys`: `published`, 140 verified results, 1,680 individual race scores (12 races: Q1–Q6 + F1–F6)
  - `2025-ilca-4-youth-worlds-girls`: `published`, 100 verified results, 1,200 individual race scores (12 races: Q1–Q6 + F1–F6)
- **Sailor identity matching:** 101 existing sailors matched cleanly (99 exact/alias + `Derin Degisen` TUR, `Tayfun Türk` TUR, `Ángel Peñalver` ESP; `Ethan Lee` USA #116 kept distinct from `Ethan Lee` SGP); 139 new sailors created.
- **Reconciliation exceptions:** **0** (every row reconciled `race_count = 12`, `SUM(score) = total_score`, and `SUM(score) FILTER (WHERE NOT discarded) = nett_score`).

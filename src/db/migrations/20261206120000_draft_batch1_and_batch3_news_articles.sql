-- Migration: 20261206120000_draft_batch1_and_batch3_news_articles.sql
-- Description: Insert 4 backdate-ready editorial drafts into public.news_articles
--              (Batch 1: Cincapura 2026, Pesta Sukan 2026, SNSC 2026; Batch 3: 2027 SSF Selection & Calendar).

BEGIN;

INSERT INTO public.news_articles (
  id, slug, status, kind, title, summary, body, author_display_name,
  published_at, updated_at, related_class, related_region, source_url, source_label, tags
) VALUES
(
  gen_random_uuid(),
  'cincapura-2026-regatta-results-published',
  'draft',
  'result_report',
  'Cincapura 2026: Optimist, ILCA, 29er and Techno 293 Scorecards Published',
  'Complete race-by-race scorecards from the 2026 Cincapura Regatta at the National Sailing Centre, covering 209 entries across Optimist Gold, Optimist Silver, ILCA 4, ILCA 6, 29er, and Techno 293.',
  $body$The 2026 Cincapura Regatta brought six fleets to the National Sailing Centre in July, serving as a key early-half ranking fixture for Singapore's Optimist and ILCA sailors.

## Fleet Highlights

- **Optimist Gold (86 entries, 3 races):** Kyle Jeremy Soh Zhi Jun (SGP 3183) claimed first place on 21 points, ahead of Alyssa Wong Li Lin (SGP 3396, 26 pts) and Chen Wang Sun (MAC 20, 26 pts).
- **Optimist Silver (55 entries, 4 races):** Chiang Ziyi Adele (SGP 3120) won on 11 points, followed by Bryan Thian Tsek Lee (SGP 3508, 13 pts) and Ryan Feiran Zheng (SGP 2045, 18 pts).
- **ILCA 4 (42 entries, 2 races):** Mika Tew (SGP 3535) topped the standings on 7 points, ahead of Lucas Cao Zhihong (SGP 149, 10 pts) and Wai Zhi Tong (SGP 3458, 10 pts).
- **ILCA 6 (16 entries, 3 races):** Sarah Yong (SGP 214438) took first on 6 points, closely followed by Keira Carlyle (SGP 225225, 7 pts) and Kenan Kee Zen Tan (SGP 1, 9 pts).
- **29er (3 entries, 2 races) & Techno 293 (7 entries, 8 races):** Full race-by-race tables are live on SailorPath.

Explore every individual race score, discard, and scoring code on the Cincapura 2026 regatta hub.$body$,
  'SailorPath',
  NULL,
  clock_timestamp(),
  'Optimist',
  'Singapore',
  'https://sailorpath.com/regattas/cincapura-2026',
  'Open Cincapura 2026 scorecards',
  '["singapore", "cincapura", "optimist", "ilca4", "ilca6", "2026"]'::jsonb
),
(
  gen_random_uuid(),
  'pesta-sukan-2026-regatta-results-published',
  'draft',
  'result_report',
  'Pesta Sukan 2026: Optimist and ILCA Scorecards Live from East Coast',
  'Race-by-race scorecards from Pesta Sukan 2026 at the National Sailing Centre across Optimist Gold (77), Optimist Silver (54), ILCA 4 (43), and ILCA 6 (21).',
  $body$Pesta Sukan 2026 delivered tightly contested racing across four youth and senior dinghy fleets at the National Sailing Centre in late July and early August.

## Fleet Highlights

- **Optimist Gold (77 entries, 6 races):** Alyssa Wong Li Lin (SGP 3396) secured first place on 15 nett points, followed by Kevin Ho Jun Yi (SGP 3118, 20 pts) and Ethan Low Zhi Ren (SGP 3855, 21 pts).
- **Optimist Silver (54 entries, 4 races):** Bryan Thian Tsek Lee (SGP 3508) dominated with 4 nett points, ahead of Muhammad Rehan Bin Mohamed Salim (SGP 2059, 17 pts) and Jiaqian Wu (SGP 3424, 19 pts).
- **ILCA 4 (43 entries, 5 races):** Lucas Cao Zhihong (SGP 149, 16 pts) and Lim Yuk Jun (SGP 3377, 16 pts) featured on the podium in a 43-boat fleet.
- **ILCA 6 (21 entries, 5 races):** Kenan Kee Zen Tan (SGP 1) edged out Austin Yeo Jia Yu (SGP 221062) on tiebreak at 7 points each, with Keira Carlyle (SGP 225225) third on 11 points.

All four Pesta Sukan 2026 scorecards are available on SailorPath and feed directly into Singapore's Jul–Dec 2026 national standings.$body$,
  'SailorPath',
  NULL,
  clock_timestamp(),
  'Optimist',
  'Singapore',
  'https://sailorpath.com/regattas/pesta-sukan-2026',
  'Open Pesta Sukan 2026 scorecards',
  '["singapore", "pesta-sukan", "optimist", "ilca4", "ilca6", "2026"]'::jsonb
),
(
  gen_random_uuid(),
  'singapore-national-sailing-championships-2026-results',
  'draft',
  'result_report',
  'Singapore National Sailing Championships 2026: Full Scorecards Published',
  'Complete race-by-race results from the 2026 Singapore National Sailing Championships at the National Sailing Centre across Optimist Gold (83), Optimist Silver (51), and ILCA 4 (46).',
  $body$The 2026 Singapore National Sailing Championships (SNSC) concluded in September at the National Sailing Centre, testing fleets over seven to nine races in Singapore's premier annual domestic championship.

## Fleet Highlights

- **Optimist Gold (83 entries, 6 races):** Alyssa Wong Li Lin (SGP 3396) claimed the national title on 28 nett points, ahead of Ashlyn Tham Yan Lin (SGP 4452, 37 pts) and Rahul Rajakanth (SGP 2006, 40 pts).
- **Optimist Silver (51 entries, 7 races):** Muhammad Rehan Bin Mohamed Salim (SGP 2059) won the Silver Fleet on 21 nett points, followed by Moyan Han (SGP 2042, 23 pts) and Bryan Thian Tsek Lee (SGP 3508, 25 pts).
- **ILCA 4 (46 entries, 9 races):** Ian Goh (SGP 222713) topped the 46-boat ILCA 4 fleet on 29 nett points, ahead of Wai Zhi Tong (SGP 3458, 34 pts) and Pee Teck Woon (SGP 3146, 37 pts).

Full race-by-race scorecards and updated Singapore series rankings are live on SailorPath.$body$,
  'SailorPath',
  NULL,
  clock_timestamp(),
  'Optimist',
  'Singapore',
  'https://sailorpath.com/regattas/singapore-national-sailing-championships-2026',
  'Open SNSC 2026 scorecards',
  '["singapore", "snsc", "optimist", "ilca4", "2026"]'::jsonb
),
(
  gen_random_uuid(),
  '2027-singapore-selection-policies-and-calendar',
  'draft',
  'class_announcement',
  '2027 Singapore Selection Policies and Season Calendar Now Tracked on SailorPath',
  'Overview of the 2027 Singapore Sailing Federation selection trials, key international targets, and local ranking regattas for Optimist, ILCA 4, and ILCA 6.',
  $body$Following the Singapore Sailing Federation's release of the 2027 Selection Policies for Optimist, ILCA 4, and ILCA 6, SailorPath has updated the 2027 regatta calendar and selection trial trackers.

## Key 2027 Local Ranking & Selection Trials

- **CSC Optimist Championship 2027:** Silver Fleet (16–17 January) and Gold Fleet (23–24 January) at Changi Sailing Club — opening event for the Jan–Jun 2027 Gold Fleet ranking and selection trial for Bodrum, IODA Worlds Part A, IODA Europeans, and ROC Kosmos.
- **23rd SAFYC Regatta 2027:** ILCA 4 & ILCA 6 (30–31 January) and Optimist (13–14 February) at NSRCC Seasports Centre.
- **7th CSC ILCA Open 2027:** 13–14 February at Changi Sailing Club (ILCA 4 & ILCA 6 selection trial).
- **Pulau Ujong Regatta 2027:** 20–21 February at the National Sailing Centre.
- **Singapore Youth Sailing Championships 2027 (SYSC):** 13–21 March at the National Sailing Centre.
- **Temasek Regatta 2027:** 19–20 June at the National Sailing Centre.

Sailors, parents, and coaches can view live eligibility, trial standings, and upcoming fixtures in the 2027 Selection Trials view and the SailorPath Calendar.$body$,
  'SailorPath',
  NULL,
  clock_timestamp(),
  'Optimist',
  'Singapore',
  'https://sailorpath.com/sg/optimist/selection',
  'View 2027 selection trials & calendar',
  '["singapore", "2027", "selection", "calendar", "optimist", "ilca4", "ilca6"]'::jsonb
)
ON CONFLICT (slug) DO UPDATE SET
  title = EXCLUDED.title,
  summary = EXCLUDED.summary,
  body = EXCLUDED.body,
  related_class = EXCLUDED.related_class,
  related_region = EXCLUDED.related_region,
  source_url = EXCLUDED.source_url,
  source_label = EXCLUDED.source_label,
  tags = EXCLUDED.tags,
  updated_at = clock_timestamp();

COMMIT;

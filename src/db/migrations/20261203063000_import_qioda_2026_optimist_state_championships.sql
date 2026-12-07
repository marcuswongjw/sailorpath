-- Import 2026 QIODA Queensland Optimist State Championships (Open 10, Intermediate 9, Green 10; 6 races)
-- Sources: TopYacht Series 1543 (Open/Intermediate) & Port Denison SC Green Fleet sheet
BEGIN;

UPDATE public.regatta_events
SET venue = 'Port Denison Sailing Club, Bowen, QLD, Australia',
    organizer = 'QIODA / Port Denison Sailing Club',
    nor_url = 'https://cdn.revolutionise.com.au/cups/portdenisonsc/files/znzidjcm7pgf8tap.pdf',
    registration_url = 'https://www.pdscbowen.org.au/events',
    scoring_rules = 'Appendix A low-point system; 6 races sailed, 5 to count (1 discard).',
    updated_at = now()
WHERE id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid;

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division, race_count,
  geography, boat_class, entry_type, counts_for_ranking, is_selection_trial, venue, organizer,
  official_results_url, official_results_source_name, schedule_notes, status, reviewed_at, created_at, updated_at
) VALUES
  ('efd6f4bc-7033-5e03-8ed1-db347810a10a'::uuid, 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid, '2026 QIODA Queensland Optimist State Championships — Open Fleet', 'qioda-queensland-optimist-state-championships-2026-open', DATE '2026-11-28', DATE '2026-11-29', 10, 'Open', 6, 'AUS', 'Optimist', 'individual', false, false, 'Port Denison Sailing Club, Bowen, QLD, Australia', 'QIODA / Port Denison Sailing Club', 'https://topyacht.net/publicresults/SeriesIndex?seriesId=1543', 'TopYacht Official Results (Series 1543)', '10 entries · 6 races · 1 discard.', 'published', now(), now(), now()),
  ('9a6b3396-a378-51dc-aa6c-c29f1c27b609'::uuid, 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid, '2026 QIODA Queensland Optimist State Championships — Intermediate Fleet', 'qioda-queensland-optimist-state-championships-2026-intermediate', DATE '2026-11-28', DATE '2026-11-29', 9, 'Intermediate', 6, 'AUS', 'Optimist', 'individual', false, false, 'Port Denison Sailing Club, Bowen, QLD, Australia', 'QIODA / Port Denison Sailing Club', 'https://topyacht.net/publicresults/SeriesIndex?seriesId=1543', 'TopYacht Official Results (Series 1543)', '9 entries · 6 races · 1 discard.', 'published', now(), now(), now()),
  ('3c7fd9ec-6fcd-54aa-b6c8-ee6dc903eb2f'::uuid, 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid, '2026 QIODA Queensland Optimist State Championships — Green Fleet', 'qioda-queensland-optimist-state-championships-2026-green', DATE '2026-11-28', DATE '2026-11-29', 10, 'Green', 6, 'AUS', 'Optimist', 'individual', false, false, 'Port Denison Sailing Club, Bowen, QLD, Australia', 'QIODA / Port Denison Sailing Club', 'https://cdn.revolutionise.com.au/cups/portdenisonsc/files/hwtywj5ymzp8mnvq.png', 'Port Denison SC Official Green Fleet Sheet', '10 entries · 6 races · 1 discard.', 'published', now(), now(), now())
ON CONFLICT (slug) DO UPDATE SET
  event_id = EXCLUDED.event_id, name = EXCLUDED.name, total_fleet_size = EXCLUDED.total_fleet_size,
  race_count = 6, official_results_url = EXCLUDED.official_results_url, status = 'published', updated_at = now();

CREATE TEMP TABLE _qioda_2026_payload (
  fleet_slug text NOT NULL,
  source_rank int NOT NULL,
  sail_number text NOT NULL,
  source_name text NOT NULL,
  club text NOT NULL,
  total_score real NOT NULL,
  nett_score real NOT NULL,
  race_scores jsonb NOT NULL,
  sailor_id uuid,
  handle text NOT NULL
) ON COMMIT DROP;

INSERT INTO _qioda_2026_payload (fleet_slug, source_rank, sail_number, source_name, club, total_score, nett_score, race_scores, handle) VALUES
  ('qioda-queensland-optimist-state-championships-2026-open', 1, '1936', 'Jack McGuire', 'SYC/RQYS', 9.0, 5.0, '[{"race": 1, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 2, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 3, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 4, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 5, "score": 4.0, "code": null, "discarded": true, "raw": "[4]"}, {"race": 6, "score": 1.0, "code": null, "discarded": false, "raw": "1"}]'::jsonb, 'qioda26-open-01-jack-mcguire'),
  ('qioda-queensland-optimist-state-championships-2026-open', 2, '1728', 'Reid Martin', 'PDSC', 16.0, 10.0, '[{"race": 1, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 2, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 3, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 4, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 5, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 6, "score": 6.0, "code": null, "discarded": true, "raw": "[6]"}]'::jsonb, 'qioda26-open-02-reid-martin'),
  ('qioda-queensland-optimist-state-championships-2026-open', 3, '1685', 'Alexander Walker', 'RQYS', 18.0, 13.0, '[{"race": 1, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 2, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 3, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 4, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 5, "score": 5.0, "code": null, "discarded": true, "raw": "[5]"}, {"race": 6, "score": 2.0, "code": null, "discarded": false, "raw": "2"}]'::jsonb, 'qioda26-open-03-alexander-walker'),
  ('qioda-queensland-optimist-state-championships-2026-open', 4, '1724', 'Felix Sawers', 'PDSC', 23.0, 17.0, '[{"race": 1, "score": 6.0, "code": null, "discarded": true, "raw": "[6]"}, {"race": 2, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 3, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 4, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 5, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 6, "score": 3.0, "code": null, "discarded": false, "raw": "3"}]'::jsonb, 'qioda26-open-04-felix-sawers'),
  ('qioda-queensland-optimist-state-championships-2026-open', 5, '1937', 'Lyla Greenwood', 'SYC RQYS', 28.0, 21.0, '[{"race": 1, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 2, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 3, "score": 7.0, "code": null, "discarded": true, "raw": "[7]"}, {"race": 4, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 5, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 6, "score": 4.0, "code": null, "discarded": false, "raw": "4"}]'::jsonb, 'qioda26-open-05-lyla-greenwood'),
  ('qioda-queensland-optimist-state-championships-2026-open', 6, '911', 'Harrison Gehrke', 'RQYS', 34.0, 28.0, '[{"race": 1, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 2, "score": 6.0, "code": null, "discarded": true, "raw": "[6]"}, {"race": 3, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 4, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 5, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 6, "score": 5.0, "code": null, "discarded": false, "raw": "5"}]'::jsonb, 'qioda26-open-06-harrison-gehrke'),
  ('qioda-queensland-optimist-state-championships-2026-open', 7, '1768', 'Noah Cook', 'MSC', 42.0, 34.0, '[{"race": 1, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 2, "score": 8.0, "code": null, "discarded": true, "raw": "[8]"}, {"race": 3, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 4, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 5, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 6, "score": 7.0, "code": null, "discarded": false, "raw": "7"}]'::jsonb, 'qioda26-open-07-noah-cook'),
  ('qioda-queensland-optimist-state-championships-2026-open', 8, '1756', 'Frederick Kruger', 'PDSC', 53.0, 43.0, '[{"race": 1, "score": 10.0, "code": null, "discarded": true, "raw": "[10]"}, {"race": 2, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 3, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 4, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 5, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 6, "score": 10.0, "code": null, "discarded": false, "raw": "10"}]'::jsonb, 'qioda26-open-08-frederick-kruger'),
  ('qioda-queensland-optimist-state-championships-2026-open', 9, '877', 'Rory Martin', 'PDSC', 52.0, 43.0, '[{"race": 1, "score": 9.0, "code": null, "discarded": true, "raw": "[9]"}, {"race": 2, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 3, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 4, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 5, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 6, "score": 9.0, "code": null, "discarded": false, "raw": "9"}]'::jsonb, 'qioda26-open-09-rory-martin'),
  ('qioda-queensland-optimist-state-championships-2026-open', 10, '1934', 'Samual Naidu', 'N/A', 55.0, 45.0, '[{"race": 1, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 2, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 3, "score": 10.0, "code": null, "discarded": true, "raw": "[10]"}, {"race": 4, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 5, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 6, "score": 8.0, "code": null, "discarded": false, "raw": "8"}]'::jsonb, 'qioda26-open-10-samual-naidu'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 1, '1813', 'Jack Jones', 'MSC', 17.0, 9.0, '[{"race": 1, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 2, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 3, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 4, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 5, "score": 8.0, "code": null, "discarded": true, "raw": "[8]"}, {"race": 6, "score": 2.0, "code": null, "discarded": false, "raw": "2"}]'::jsonb, 'qioda26-intermediate-01-jack-jones'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 2, '1780', 'Ryan Keegan', 'HYC', 13.0, 10.0, '[{"race": 1, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 2, "score": 3.0, "code": null, "discarded": true, "raw": "[3]"}, {"race": 3, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 4, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 5, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 6, "score": 3.0, "code": null, "discarded": false, "raw": "3"}]'::jsonb, 'qioda26-intermediate-02-ryan-keegan'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 3, '977', 'Samuel Sawers', 'PDSC', 23.0, 15.0, '[{"race": 1, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 2, "score": 8.0, "code": null, "discarded": true, "raw": "[8]"}, {"race": 3, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 4, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 5, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 6, "score": 1.0, "code": null, "discarded": false, "raw": "1"}]'::jsonb, 'qioda26-intermediate-03-samuel-sawers'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 4, '811', 'Willow Altmann', 'PDSC', 21.0, 16.0, '[{"race": 1, "score": 5.0, "code": null, "discarded": true, "raw": "[5]"}, {"race": 2, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 3, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 4, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 5, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 6, "score": 4.0, "code": null, "discarded": false, "raw": "4"}]'::jsonb, 'qioda26-intermediate-04-willow-altmann'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 5, '1529', 'Noah Carlyon', 'PDSC', 24.0, 18.0, '[{"race": 1, "score": 6.0, "code": null, "discarded": true, "raw": "[6]"}, {"race": 2, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 3, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 4, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 5, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 6, "score": 5.0, "code": null, "discarded": false, "raw": "5"}]'::jsonb, 'qioda26-intermediate-05-noah-carlyon'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 6, '1792', 'Felix Bradley', 'MSC', 35.0, 27.0, '[{"race": 1, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 2, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 3, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 4, "score": 8.0, "code": null, "discarded": true, "raw": "[8]"}, {"race": 5, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 6, "score": 6.0, "code": null, "discarded": false, "raw": "6"}]'::jsonb, 'qioda26-intermediate-06-felix-bradley'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 7, '1725', 'Georgia Jeffrey', 'PDSC', 39.0, 32.0, '[{"race": 1, "score": 7.0, "code": null, "discarded": true, "raw": "[7]"}, {"race": 2, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 3, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 4, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 5, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 6, "score": 7.0, "code": null, "discarded": false, "raw": "7"}]'::jsonb, 'qioda26-intermediate-07-georgia-jeffrey'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 8, '960', 'Jack Thomas', 'WSC', 47.0, 38.0, '[{"race": 1, "score": 9.0, "code": null, "discarded": true, "raw": "[9]"}, {"race": 2, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 3, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 4, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 5, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 6, "score": 9.0, "code": null, "discarded": false, "raw": "9"}]'::jsonb, 'qioda26-intermediate-08-jack-thomas'),
  ('qioda-queensland-optimist-state-championships-2026-intermediate', 9, '734', 'Liam Gatkowski', 'PDSC', 51.0, 42.0, '[{"race": 1, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 2, "score": 9.0, "code": null, "discarded": true, "raw": "[9]"}, {"race": 3, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 4, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 5, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 6, "score": 8.0, "code": null, "discarded": false, "raw": "8"}]'::jsonb, 'qioda26-intermediate-09-liam-gatkowski'),
  ('qioda-queensland-optimist-state-championships-2026-green', 1, '1680', 'Alby Jones', 'PDSC', 7.0, 7.0, '[{"race": 1, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 2, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 3, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 4, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 5, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 6, "score": 1.0, "code": null, "discarded": false, "raw": "1"}]'::jsonb, 'qioda26-green-01-alby-jones'),
  ('qioda-queensland-optimist-state-championships-2026-green', 2, '677', 'Oliver Jeffrey', 'PDSC', 7.0, 7.0, '[{"race": 1, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 2, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 3, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 4, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 5, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 6, "score": 0.0, "code": null, "discarded": true, "raw": "0"}]'::jsonb, 'qioda26-green-02-oliver-jeffrey'),
  ('qioda-queensland-optimist-state-championships-2026-green', 3, '1094', 'Alice Tivendale', 'PDSC', 15.0, 15.0, '[{"race": 1, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 2, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 3, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 4, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 5, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 6, "score": 2.0, "code": null, "discarded": false, "raw": "2"}]'::jsonb, 'qioda26-green-03-alice-tivendale'),
  ('qioda-queensland-optimist-state-championships-2026-green', 4, '1728', 'Cleo Bradley', 'PDSC', 24.0, 24.0, '[{"race": 1, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 2, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 3, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 4, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 5, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 6, "score": 5.0, "code": null, "discarded": false, "raw": "5"}]'::jsonb, 'qioda26-green-04-cleo-bradley'),
  ('qioda-queensland-optimist-state-championships-2026-green', 5, 'AUS 594', 'Lucas Wilcox', 'PDSC', 26.0, 26.0, '[{"race": 1, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 2, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 3, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 4, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 5, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 6, "score": 4.0, "code": null, "discarded": false, "raw": "4"}]'::jsonb, 'qioda26-green-05-lucas-wilcox'),
  ('qioda-queensland-optimist-state-championships-2026-green', 6, '1173', 'Kieren Higgins', 'PDSC', 27.0, 27.0, '[{"race": 1, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 2, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 3, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 4, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 5, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 6, "score": 7.0, "code": null, "discarded": false, "raw": "7"}]'::jsonb, 'qioda26-green-06-kieren-higgins'),
  ('qioda-queensland-optimist-state-championships-2026-green', 7, 'AUS 812', 'Samuel Wilcox', 'PDSC', 33.0, 33.0, '[{"race": 1, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 2, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 3, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 4, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 5, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 6, "score": 9.0, "code": null, "discarded": false, "raw": "9"}]'::jsonb, 'qioda26-green-07-samuel-wilcox'),
  ('qioda-queensland-optimist-state-championships-2026-green', 8, '1169', 'Max Bodsworth', 'PDSC', 34.0, 34.0, '[{"race": 1, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 2, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 3, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 4, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 5, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 6, "score": 6.0, "code": null, "discarded": false, "raw": "6"}]'::jsonb, 'qioda26-green-08-max-bodsworth'),
  ('qioda-queensland-optimist-state-championships-2026-green', 9, '1534', 'Matilda Friend', 'PDSC', 36.0, 36.0, '[{"race": 1, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 2, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 3, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 4, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 5, "score": 0.0, "code": null, "discarded": true, "raw": "0"}, {"race": 6, "score": 8.0, "code": null, "discarded": false, "raw": "8"}]'::jsonb, 'qioda26-green-09-matilda-friend'),
  ('qioda-queensland-optimist-state-championships-2026-green', 10, '172', 'Cody Gatkowski', 'PDSC', 48.0, 48.0, '[{"race": 1, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 2, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 3, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 4, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 5, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 6, "score": 0.0, "code": null, "discarded": true, "raw": "0"}]'::jsonb, 'qioda26-green-10-cody-gatkowski');

UPDATE _qioda_2026_payload p
SET sailor_id = m.sailor_id
FROM (
  SELECT p2.fleet_slug, p2.source_rank, (array_agg(DISTINCT s.id))[1] AS sailor_id, COUNT(DISTINCT s.id) AS match_count
  FROM _qioda_2026_payload p2
  JOIN public.sailors s ON (
    lower(regexp_replace(s.name, '\s+', ' ', 'g')) = lower(p2.source_name)
    OR EXISTS (SELECT 1 FROM public.sailor_aliases sa WHERE sa.sailor_id = s.id AND lower(regexp_replace(sa.alias_name, '\s+', ' ', 'g')) = lower(p2.source_name))
  )
  WHERE (s.nationality IS NULL OR s.nationality = '' OR s.nationality = 'AUS')
  GROUP BY p2.fleet_slug, p2.source_rank
) m
WHERE p.fleet_slug = m.fleet_slug AND p.source_rank = m.source_rank AND m.match_count = 1;

INSERT INTO public.sailors (id, name, handle, sail_number, club, nationality, created_at, updated_at)
SELECT gen_random_uuid(), p.source_name, p.handle, p.sail_number, p.club, 'AUS', now(), now()
FROM _qioda_2026_payload p
WHERE p.sailor_id IS NULL
ON CONFLICT (handle) DO NOTHING;

UPDATE _qioda_2026_payload p
SET sailor_id = s.id
FROM public.sailors s
WHERE p.sailor_id IS NULL AND s.handle = p.handle;

INSERT INTO public.regatta_results (
  id, sailor_id, entry_label, entry_sail_number, entry_type, regatta_id, rank,
  nett_score, total_score, is_dns, is_overseas_commitment, gender, birth_year, nationality,
  evidence_url, evidence_name, evidence_type, official_url, evidence_notes,
  verification_status, verified_at, created_at, updated_at
)
SELECT gen_random_uuid(), p.sailor_id, p.source_name, p.sail_number, 'individual',
  r.id, p.source_rank, p.nett_score, p.total_score, false, false, s.gender,
  CASE WHEN s.dob IS NOT NULL THEN EXTRACT(YEAR FROM s.dob)::int ELSE NULL END, COALESCE(s.nationality, 'AUS'),
  r.official_results_url, r.official_results_source_name, 'link', r.official_results_url,
  'Imported from official QIODA / Port Denison SC 2026 Queensland Optimist State Championships results.',
  'verified', now(), now(), now()
FROM _qioda_2026_payload p
JOIN public.sailors s ON s.id = p.sailor_id
JOIN public.regattas r ON r.slug = p.fleet_slug
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_results rr WHERE rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
);

INSERT INTO public.regatta_result_participants (id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit, created_at, updated_at)
SELECT gen_random_uuid(), rr.id, p.sailor_id, p.source_name, 1, 'solo', 'matched', false, now(), now()
FROM _qioda_2026_payload p
JOIN public.regattas r ON r.slug = p.fleet_slug
JOIN public.regatta_results rr ON rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.regatta_result_id = rr.id AND rrp.sailor_id = p.sailor_id
);

INSERT INTO public.regatta_race_results (id, regatta_result_id, race_number, score, scoring_code, discarded, raw_value, created_at, updated_at)
SELECT gen_random_uuid(), rr.id, (rc->>'race')::int, (rc->>'score')::real, NULLIF(rc->>'code', ''), (rc->>'discarded')::boolean, rc->>'raw', now(), now()
FROM _qioda_2026_payload p
JOIN public.regattas r ON r.slug = p.fleet_slug
JOIN public.regatta_results rr ON rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
CROSS JOIN LATERAL jsonb_array_elements(p.race_scores) AS rc
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id AND rrr.race_number = (rc->>'race')::int
);

UPDATE public.result_import_monitors
SET event_url = 'https://www.pdscbowen.org.au/events',
    checked_at = now(),
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object('status', 'reviewed', 'reviewedAt', now()::text, 'note', 'Imported Open (10), Intermediate (9), Green (10) from TopYacht 1543 & PDSC sheet.')
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'import', 'regatta_event', 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid, '2026 QIODA Queensland Optimist State Championships',
  'Imported Open (10), Intermediate (9), and Green (10) fleets (6 races) from TopYacht seriesId=1543 & PDSC Bowen sheet.',
  jsonb_build_object('open_entries', 10, 'intermediate_entries', 9, 'green_entries', 10, 'races', 6),
  'daily_audit_20261203', clock_timestamp()
WHERE NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE action = 'import' AND entity_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid AND source = 'daily_audit_20261203');

COMMIT;

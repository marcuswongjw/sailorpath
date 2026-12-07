-- Import Sail Melbourne 2026 Optimist Open (40 entries, 4 races) & Optimist Intermediate (12 entries, 2 races)
-- Official source: https://sailingresults.net/?ID=82331 (overall.aspx?ID=82331.12 and 82331.13)
-- Note: Official PDF corroboration unavailable (sailmelbourne.com.au/results hosts only Para Liberty PDF).
BEGIN;

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division, race_count,
  geography, boat_class, entry_type, counts_for_ranking, is_selection_trial, venue, organizer,
  official_results_url, official_results_source_name, schedule_notes, status, reviewed_at, created_at, updated_at
) VALUES
  ('a0315336-71dc-5448-ae7d-d995c4b2bc66'::uuid, 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid, 'Sail Melbourne 2026 — Optimist Open', 'sail-melbourne-2026-optimist-open', DATE '2026-11-26', DATE '2026-11-29', 40, 'Open', 4, 'AUS', 'Optimist', 'individual', false, false, 'Royal Brighton Yacht Club, Brighton, VIC, Australia', 'Australian Sailing / Royal Brighton Yacht Club', 'https://sailingresults.net/sa/results/overall.aspx?ID=82331.12', 'SailingResults.net — Sail Melbourne 2026', '40 entries · 4 races · SailingResults.net official standings.', 'published', now(), now(), now()),
  ('c8793afc-b31a-5c7f-9094-16f729091380'::uuid, 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid, 'Sail Melbourne 2026 — Optimist Intermediate', 'sail-melbourne-2026-optimist-intermediate', DATE '2026-11-26', DATE '2026-11-29', 12, 'Intermediate', 2, 'AUS', 'Optimist', 'individual', false, false, 'Royal Brighton Yacht Club, Brighton, VIC, Australia', 'Australian Sailing / Royal Brighton Yacht Club', 'https://sailingresults.net/sa/results/overall.aspx?ID=82331.13', 'SailingResults.net — Sail Melbourne 2026', '12 entries · 2 races · SailingResults.net official standings.', 'published', now(), now(), now())
ON CONFLICT (slug) DO UPDATE SET
  event_id = EXCLUDED.event_id,
  name = EXCLUDED.name,
  total_fleet_size = EXCLUDED.total_fleet_size,
  race_count = EXCLUDED.race_count,
  official_results_url = EXCLUDED.official_results_url,
  status = 'published',
  updated_at = now();

CREATE TEMP TABLE _sm_opti_2026_payload (
  fleet_slug text NOT NULL,
  source_rank int NOT NULL,
  sail_number text NOT NULL,
  nationality text NOT NULL,
  club text NOT NULL,
  source_name text NOT NULL,
  display_name text NOT NULL,
  gender text,
  total_score real NOT NULL,
  nett_score real NOT NULL,
  race_scores jsonb NOT NULL,
  sailor_id uuid NOT NULL,
  handle text NOT NULL,
  is_new_sailor boolean NOT NULL
) ON COMMIT DROP;

INSERT INTO _sm_opti_2026_payload (fleet_slug, source_rank, sail_number, nationality, club, source_name, display_name, gender, total_score, nett_score, race_scores, sailor_id, handle, is_new_sailor) VALUES
  ('sail-melbourne-2026-optimist-open', 1, '1854', 'AUS', 'BSYC', 'Oliver JOHNSON', 'Oliver Johnson', NULL, 15.0, 15.0, '[{"score": 3.0, "code": null, "discarded": false, "raw": "3", "race": 1}, {"score": 8.0, "code": null, "discarded": false, "raw": "8", "race": 2}, {"score": 2.0, "code": null, "discarded": false, "raw": "2", "race": 3}, {"score": 2.0, "code": null, "discarded": false, "raw": "2", "race": 4}]'::jsonb, 'ca6aadd0-01cf-45c2-b95d-5b2b182e3a81'::uuid, 'sm2026-opti-01-oliver-johnson', false),
  ('sail-melbourne-2026-optimist-open', 2, '1938', 'AUS', 'WSC', 'Lucy LIN', 'Lucy Lin', 'F', 18.0, 18.0, '[{"score": 5.0, "code": null, "discarded": false, "raw": "5", "race": 1}, {"score": 4.0, "code": null, "discarded": false, "raw": "4", "race": 2}, {"score": 4.0, "code": null, "discarded": false, "raw": "4", "race": 3}, {"score": 5.0, "code": null, "discarded": false, "raw": "5", "race": 4}]'::jsonb, '1b22f933-9817-4f8b-a366-11315c5bc283'::uuid, 'sm2026-opti-02-lucy-lin', false),
  ('sail-melbourne-2026-optimist-open', 3, '743', 'AUS', 'WSC / Scots', 'Yufu WANG', 'Yufu Wang', NULL, 25.0, 25.0, '[{"score": 8.0, "code": null, "discarded": false, "raw": "8", "race": 1}, {"score": 2.0, "code": null, "discarded": false, "raw": "2", "race": 2}, {"score": 11.0, "code": null, "discarded": false, "raw": "11", "race": 3}, {"score": 4.0, "code": null, "discarded": false, "raw": "4", "race": 4}]'::jsonb, 'f5f68b83-bb5b-4523-963f-3f367d5b4771'::uuid, 'sm2026-opti-03-yufu-wang', false),
  ('sail-melbourne-2026-optimist-open', 4, '1929', 'AUS', 'WSC', 'Kalle GRAVARE', 'Kalle Gravare', NULL, 28.0, 28.0, '[{"score": 7.0, "code": null, "discarded": false, "raw": "7", "race": 1}, {"score": 3.0, "code": null, "discarded": false, "raw": "3", "race": 2}, {"score": 8.0, "code": null, "discarded": false, "raw": "8", "race": 3}, {"score": 10.0, "code": null, "discarded": false, "raw": "10", "race": 4}]'::jsonb, '7b929e9d-7925-4705-94ab-d175a82bb610'::uuid, 'sm2026-opti-04-kalle-gravare', false),
  ('sail-melbourne-2026-optimist-open', 5, '1822', 'AUS', 'BSYC', 'Oliver MORRIS', 'Oliver Morris', NULL, 28.0, 28.0, '[{"score": 6.0, "code": null, "discarded": false, "raw": "6", "race": 1}, {"score": 9.0, "code": null, "discarded": false, "raw": "9", "race": 2}, {"score": 6.0, "code": null, "discarded": false, "raw": "6", "race": 3}, {"score": 7.0, "code": null, "discarded": false, "raw": "7", "race": 4}]'::jsonb, 'ace08e16-dbb9-59e3-bb48-7c4e2fe4c0f8'::uuid, 'sm2026-opti-05-oliver-morris', false),
  ('sail-melbourne-2026-optimist-open', 6, '1304', 'AUS', 'FSC', 'Lily-May WELLER', 'Lily-May Weller', 'F', 33.0, 33.0, '[{"score": 11.0, "code": null, "discarded": false, "raw": "11", "race": 1}, {"score": 12.0, "code": null, "discarded": false, "raw": "12", "race": 2}, {"score": 9.0, "code": null, "discarded": false, "raw": "9", "race": 3}, {"score": 1.0, "code": null, "discarded": false, "raw": "1", "race": 4}]'::jsonb, 'a3082455-4079-441d-8436-478f4c9024b7'::uuid, 'sm2026-opti-06-lily-may-weller', false),
  ('sail-melbourne-2026-optimist-open', 7, '1879', 'AUS', 'WSC', 'Mac DARLINGTON', 'Mac Darlington', NULL, 33.0, 33.0, '[{"score": 12.0, "code": null, "discarded": false, "raw": "12", "race": 1}, {"score": 6.0, "code": null, "discarded": false, "raw": "6", "race": 2}, {"score": 7.0, "code": null, "discarded": false, "raw": "7", "race": 3}, {"score": 8.0, "code": null, "discarded": false, "raw": "8", "race": 4}]'::jsonb, '7411c058-0e0a-5a5d-aa05-fb3bd9edc4aa'::uuid, 'sm2026-opti-07-mac-darlington', false),
  ('sail-melbourne-2026-optimist-open', 8, '921', 'AUS', 'SYC', 'Joy SHEN', 'Joy Cheuk Yee Shen', 'F', 41.0, 41.0, '[{"score": 14.0, "code": null, "discarded": false, "raw": "14", "race": 1}, {"score": 7.0, "code": null, "discarded": false, "raw": "7", "race": 2}, {"score": 17.0, "code": null, "discarded": false, "raw": "17", "race": 3}, {"score": 3.0, "code": null, "discarded": false, "raw": "3", "race": 4}]'::jsonb, 'f4ada904-7ef1-5b3e-9c8f-9bcf7025e36f'::uuid, 'sm2026-opti-08-joy-cheuk-yee-shen', false),
  ('sail-melbourne-2026-optimist-open', 9, '1771', 'AUS', 'WSC', 'Seb TUCKER', 'Seb Tucker', NULL, 44.0, 44.0, '[{"score": 1.0, "code": null, "discarded": false, "raw": "1", "race": 1}, {"score": 1.0, "code": null, "discarded": false, "raw": "1", "race": 2}, {"score": 1.0, "code": null, "discarded": false, "raw": "1", "race": 3}, {"score": 41.0, "code": "BFD", "discarded": false, "raw": "41 BFD", "race": 4}]'::jsonb, 'a8621760-ffb6-4283-8e2e-12bb7890d8a4'::uuid, 'sm2026-opti-09-seb-tucker', false),
  ('sail-melbourne-2026-optimist-open', 10, '1846', 'AUS', 'WSC / HHSC', 'Emerald JACOBSEN', 'Emerald Jacobsen', 'F', 46.0, 46.0, '[{"score": 13.0, "code": null, "discarded": false, "raw": "13", "race": 1}, {"score": 10.0, "code": null, "discarded": false, "raw": "10", "race": 2}, {"score": 10.0, "code": null, "discarded": false, "raw": "10", "race": 3}, {"score": 13.0, "code": null, "discarded": false, "raw": "13", "race": 4}]'::jsonb, '6e620e7e-5678-525f-8760-caaacf2266a9'::uuid, 'sm2026-opti-10-emerald-jacobsen', false),
  ('sail-melbourne-2026-optimist-open', 11, '1932', 'AUS', 'WSC', 'William HARRIS', 'William Harris', NULL, 52.0, 52.0, '[{"score": 2.0, "code": null, "discarded": false, "raw": "2", "race": 1}, {"score": 41.0, "code": "BFD", "discarded": false, "raw": "41 BFD", "race": 2}, {"score": 3.0, "code": null, "discarded": false, "raw": "3", "race": 3}, {"score": 6.0, "code": null, "discarded": false, "raw": "6", "race": 4}]'::jsonb, 'b2f3bfeb-f969-518e-b631-70da18fadc0d'::uuid, 'sm2026-opti-11-william-harris', false),
  ('sail-melbourne-2026-optimist-open', 12, '1491', 'AUS', 'WSC', 'Sebastian CHENG', 'Sebastian Cheng', NULL, 52.0, 52.0, '[{"score": 9.0, "code": null, "discarded": false, "raw": "9", "race": 1}, {"score": 17.0, "code": null, "discarded": false, "raw": "17", "race": 2}, {"score": 15.0, "code": null, "discarded": false, "raw": "15", "race": 3}, {"score": 11.0, "code": null, "discarded": false, "raw": "11", "race": 4}]'::jsonb, 'e2a4b0c4-c2cc-4a03-b198-6378b590fc0b'::uuid, 'sm2026-opti-12-sebastian-cheng', false),
  ('sail-melbourne-2026-optimist-open', 13, '1931', 'AUS', 'WSC / SSCBC', 'Balthazar ROCHE', 'Balthazar Roche', NULL, 55.0, 55.0, '[{"score": 4.0, "code": null, "discarded": false, "raw": "4", "race": 1}, {"score": 5.0, "code": null, "discarded": false, "raw": "5", "race": 2}, {"score": 5.0, "code": null, "discarded": false, "raw": "5", "race": 3}, {"score": 41.0, "code": "BFD", "discarded": false, "raw": "41 BFD", "race": 4}]'::jsonb, '2e005437-68a4-51ab-bc8b-d377f51d55eb'::uuid, 'sm2026-opti-13-balthazar-roche', false),
  ('sail-melbourne-2026-optimist-open', 14, '1850', 'AUS', 'SYC / SSCBC', 'Ollie WALSTAB', 'Ollie Walstab', NULL, 55.0, 55.0, '[{"score": 17.0, "code": null, "discarded": false, "raw": "17", "race": 1}, {"score": 13.0, "code": null, "discarded": false, "raw": "13", "race": 2}, {"score": 16.0, "code": null, "discarded": false, "raw": "16", "race": 3}, {"score": 9.0, "code": null, "discarded": false, "raw": "9", "race": 4}]'::jsonb, 'dc9037eb-9773-5609-b677-013904a333c6'::uuid, 'sm2026-opti-14-ollie-walstab', false),
  ('sail-melbourne-2026-optimist-open', 15, '1899', 'AUS', 'BSYC', 'Summer NEWMAN', 'Summer Newman', 'F', 65.0, 65.0, '[{"score": 16.0, "code": null, "discarded": false, "raw": "16", "race": 1}, {"score": 15.0, "code": null, "discarded": false, "raw": "15", "race": 2}, {"score": 22.0, "code": null, "discarded": false, "raw": "22", "race": 3}, {"score": 12.0, "code": null, "discarded": false, "raw": "12", "race": 4}]'::jsonb, '223b5e00-fa91-4eb9-9fa9-83273b0760b8'::uuid, 'sm2026-opti-15-summer-newman', false),
  ('sail-melbourne-2026-optimist-open', 16, '1364', 'AUS', 'WSC', 'Heidi SINCLAIR-HILL', 'Heidi Sinclair-Hill', 'F', 66.0, 66.0, '[{"score": 21.0, "code": null, "discarded": false, "raw": "21", "race": 1}, {"score": 11.0, "code": null, "discarded": false, "raw": "11", "race": 2}, {"score": 19.0, "code": null, "discarded": false, "raw": "19", "race": 3}, {"score": 15.0, "code": null, "discarded": false, "raw": "15", "race": 4}]'::jsonb, '8ffb1e6b-203c-4bab-ac2f-18de1db064b7'::uuid, 'sm2026-opti-16-heidi-sinclair-hill', false),
  ('sail-melbourne-2026-optimist-open', 17, '1600', 'AUS', 'HHSC', 'Marin CHRISTODOULOU LE GAC', 'Marin Christodoulou Le Gac', NULL, 67.0, 67.0, '[{"score": 20.0, "code": null, "discarded": false, "raw": "20", "race": 1}, {"score": 18.0, "code": null, "discarded": false, "raw": "18", "race": 2}, {"score": 12.0, "code": null, "discarded": false, "raw": "12", "race": 3}, {"score": 17.0, "code": null, "discarded": false, "raw": "17", "race": 4}]'::jsonb, 'a0364f92-dc90-5d0c-b4db-8fc31981c619'::uuid, 'sm2026-opti-17-marin-christodoulou-le-gac', false),
  ('sail-melbourne-2026-optimist-open', 18, '1223', 'AUS', 'RBYC', 'Hugo JARRY', 'Hugo Jarry', NULL, 71.0, 71.0, '[{"score": 18.0, "code": null, "discarded": false, "raw": "18", "race": 1}, {"score": 21.0, "code": null, "discarded": false, "raw": "21", "race": 2}, {"score": 18.0, "code": null, "discarded": false, "raw": "18", "race": 3}, {"score": 14.0, "code": null, "discarded": false, "raw": "14", "race": 4}]'::jsonb, 'c68003c8-28d5-5806-8906-486b00a9c40b'::uuid, 'sm2026-opti-18-hugo-jarry', false),
  ('sail-melbourne-2026-optimist-open', 19, '1860', 'AUS', 'SSCBC', 'Fred CANTWELL', 'Fred Cantwell', NULL, 78.0, 78.0, '[{"score": 10.0, "code": null, "discarded": false, "raw": "10", "race": 1}, {"score": 14.0, "code": null, "discarded": false, "raw": "14", "race": 2}, {"score": 13.0, "code": null, "discarded": false, "raw": "13", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '0ea521ac-cf94-4f05-bd88-32e0d04c1579'::uuid, 'sm2026-opti-19-fred-cantwell', false),
  ('sail-melbourne-2026-optimist-open', 20, '1442', 'AUS', 'BSYC', 'Harley PATERSON', 'Harley Paterson', NULL, 83.0, 83.0, '[{"score": 26.0, "code": null, "discarded": false, "raw": "26", "race": 1}, {"score": 20.0, "code": null, "discarded": false, "raw": "20", "race": 2}, {"score": 21.0, "code": null, "discarded": false, "raw": "21", "race": 3}, {"score": 16.0, "code": null, "discarded": false, "raw": "16", "race": 4}]'::jsonb, '0bff44c8-1a1a-4950-94c6-e74c9bfa371a'::uuid, 'sm2026-opti-20-harley-paterson', false),
  ('sail-melbourne-2026-optimist-open', 21, '1940', 'AUS', 'SYC', 'Erik RYDIN', 'Erik Rydin', NULL, 93.0, 93.0, '[{"score": 22.0, "code": null, "discarded": false, "raw": "22", "race": 1}, {"score": 16.0, "code": null, "discarded": false, "raw": "16", "race": 2}, {"score": 14.0, "code": null, "discarded": false, "raw": "14", "race": 3}, {"score": 41.0, "code": "BFD", "discarded": false, "raw": "41 BFD", "race": 4}]'::jsonb, '35f3c2cb-2ced-494d-aa27-c5f0cf3193dd'::uuid, 'sm2026-opti-21-erik-rydin', false),
  ('sail-melbourne-2026-optimist-open', 22, '1177', 'AUS', 'RYCB', 'Finley INSERMINI', 'Finley Insermini', NULL, 95.0, 95.0, '[{"score": 29.0, "code": null, "discarded": false, "raw": "29", "race": 1}, {"score": 23.0, "code": null, "discarded": false, "raw": "23", "race": 2}, {"score": 23.0, "code": null, "discarded": false, "raw": "23", "race": 3}, {"score": 20.0, "code": null, "discarded": false, "raw": "20", "race": 4}]'::jsonb, '8c844476-f530-577e-be42-e594122444d8'::uuid, 'sm2026-opti-22-finley-insermini', false),
  ('sail-melbourne-2026-optimist-open', 23, '1885', 'AUS', 'BSYC', 'Jess HIGGINS', 'Jessica Higgins', 'F', 101.0, 101.0, '[{"score": 15.0, "code": null, "discarded": false, "raw": "15", "race": 1}, {"score": 26.0, "code": null, "discarded": false, "raw": "26", "race": 2}, {"score": 41.0, "code": "TLE", "discarded": false, "raw": "41 TLE", "race": 3}, {"score": 19.0, "code": null, "discarded": false, "raw": "19", "race": 4}]'::jsonb, 'afb1dbf7-00c9-4033-94d3-5259920e3d94'::uuid, 'sm2026-opti-23-jessica-higgins', false),
  ('sail-melbourne-2026-optimist-open', 24, '1398', 'AUS', 'SSCBC', 'Charlie McLaren MCLAREN', 'Charlie Mclaren', NULL, 111.0, 111.0, '[{"score": 24.0, "code": null, "discarded": false, "raw": "24", "race": 1}, {"score": 24.0, "code": null, "discarded": false, "raw": "24", "race": 2}, {"score": 41.0, "code": "TLE", "discarded": false, "raw": "41 TLE", "race": 3}, {"score": 22.0, "code": null, "discarded": false, "raw": "22", "race": 4}]'::jsonb, 'f9a37376-1672-5dfb-98a2-a7e5006893d1'::uuid, 'sm2026-opti-24-charlie-mclaren', false),
  ('sail-melbourne-2026-optimist-open', 25, '1221', 'AUS', 'RBYC', 'Hunter BRYANT', 'Hunter Bryant', NULL, 112.0, 112.0, '[{"score": 25.0, "code": null, "discarded": false, "raw": "25", "race": 1}, {"score": 25.0, "code": null, "discarded": false, "raw": "25", "race": 2}, {"score": 41.0, "code": "TLE", "discarded": false, "raw": "41 TLE", "race": 3}, {"score": 21.0, "code": null, "discarded": false, "raw": "21", "race": 4}]'::jsonb, 'ea5e20c7-4333-5864-9a24-89612a85aba2'::uuid, 'sm2026-opti-25-hunter-bryant', false),
  ('sail-melbourne-2026-optimist-open', 26, '1599', 'AUS', 'TYC', 'Jonathan MOLLOY', 'Jonathan Molloy', NULL, 120.0, 120.0, '[{"score": 41.0, "code": "DNS", "discarded": false, "raw": "41 DNS", "race": 1}, {"score": 41.0, "code": "BFD", "discarded": false, "raw": "41 BFD", "race": 2}, {"score": 20.0, "code": null, "discarded": false, "raw": "20", "race": 3}, {"score": 18.0, "code": null, "discarded": false, "raw": "18", "race": 4}]'::jsonb, '1f83d34f-3841-534a-b7ff-6f06e614de9a'::uuid, 'sm2026-opti-26-jonathan-molloy', false),
  ('sail-melbourne-2026-optimist-open', 27, '1907', 'AUS', 'SSCBC', 'Ace HILL', 'Ace Hill', NULL, 120.0, 120.0, '[{"score": 19.0, "code": null, "discarded": false, "raw": "19", "race": 1}, {"score": 19.0, "code": null, "discarded": false, "raw": "19", "race": 2}, {"score": 41.0, "code": "DNF", "discarded": false, "raw": "41 DNF", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '67957772-3fab-5f24-8fda-ea58259388aa'::uuid, 'sm2026-opti-27-ace-hill', false),
  ('sail-melbourne-2026-optimist-open', 28, '1111', 'AUS', 'SYC / SSCBC', 'Aubrey TAN', 'Aubrey Tan', 'F', 131.0, 131.0, '[{"score": 27.0, "code": null, "discarded": false, "raw": "27", "race": 1}, {"score": 22.0, "code": null, "discarded": false, "raw": "22", "race": 2}, {"score": 41.0, "code": "DNF", "discarded": false, "raw": "41 DNF", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '3895ee0b-423d-54b2-ab8b-ed51a60f50a6'::uuid, 'sm2026-opti-28-aubrey-tan', false),
  ('sail-melbourne-2026-optimist-open', 29, '1665', 'AUS', 'SYC / WSC', 'Tilly GIBSON', 'Tilly Gibson', 'F', 137.0, 137.0, '[{"score": 28.0, "code": null, "discarded": false, "raw": "28", "race": 1}, {"score": 27.0, "code": null, "discarded": false, "raw": "27", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'c23f1b7e-2073-524e-8a20-89af3fd18bf9'::uuid, 'sm2026-opti-29-tilly-gibson', false),
  ('sail-melbourne-2026-optimist-open', 30, '1222', 'AUS', 'SYC', 'Irida BLADON', 'Irida Bladon', 'F', 146.0, 146.0, '[{"score": 23.0, "code": null, "discarded": false, "raw": "23", "race": 1}, {"score": 41.0, "code": "BFD", "discarded": false, "raw": "41 BFD", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'd4a93122-cac6-514d-a1c3-46a63c7aa978'::uuid, 'sm2026-opti-30-irida-bladon', false),
  ('sail-melbourne-2026-optimist-open', 31, '1430', 'AUS', 'SYC', 'Alexander SOROKIN', 'Alexander Sorokin', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'c381b0a9-d3cd-59a2-b778-09f0146841be'::uuid, 'sm2026-opti-31-alexander-sorokin', false),
  ('sail-melbourne-2026-optimist-open', 31, '485', 'AUS', 'MYC', 'Nathan MAO', 'Nathan Mao', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '1eae3001-9d62-5cdc-98f1-5acbaa97e369'::uuid, 'sm2026-opti-32-nathan-mao', false),
  ('sail-melbourne-2026-optimist-open', 31, '1785', 'AUS', 'SSCBC', 'Theo ALTSON', 'Theodore Altson', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '0e4b7c7f-d18a-5551-b701-1ff02cf07f74'::uuid, 'sm2026-opti-33-theodore-altson', false),
  ('sail-melbourne-2026-optimist-open', 31, '1844', 'AUS', 'SYC', 'Grace NEWITT', 'Grace Newitt', 'F', 164.0, 164.0, '[{"score": 41.0, "code": "DNF", "discarded": false, "raw": "41 DNF", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '9a41bcbd-ac5d-56f9-9c76-709aa5f78d69'::uuid, 'sm2026-opti-34-grace-newitt', false),
  ('sail-melbourne-2026-optimist-open', 31, '1568', 'AUS', 'MYC', 'James EDWARDS', 'James Edwards', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNF", "discarded": false, "raw": "41 DNF", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '54b6d292-7c1e-4da4-990b-802e674c06e5'::uuid, 'sm2026-opti-35-james-edwards', false),
  ('sail-melbourne-2026-optimist-open', 31, '1269', 'AUS', 'MYC', 'Anne EDWARDS', 'Anne Edwards', 'F', 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, '71010fdd-6c88-5e28-b9aa-5a1648dbe7b5'::uuid, 'sm2026-opti-36-anne-edwards', false),
  ('sail-melbourne-2026-optimist-open', 31, '1509', 'AUS', 'ASC / RBYC', 'Kengo MATSUBARA', 'Kengo Matsubara', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'dfc3cb43-1647-5675-98bb-8274a25d5190'::uuid, 'sm2026-opti-37-kengo-matsubara', false),
  ('sail-melbourne-2026-optimist-open', 31, '1751', 'AUS', 'RBYC', 'Marcus HOANG', 'Marcus Hoang', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'f29883fd-c6d4-50eb-9b23-f4ef96c856c1'::uuid, 'sm2026-opti-38-marcus-hoang', false),
  ('sail-melbourne-2026-optimist-open', 31, '777', 'AUS', 'MYC', 'Edward BROWN', 'Edward Brown', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'e461cef9-b775-4d3d-9836-2c78f7b8815c'::uuid, 'sm2026-opti-39-edward-brown', false),
  ('sail-melbourne-2026-optimist-open', 31, '1914', 'AUS', 'WSC', 'Sam HARRIS', 'Sam Harris', NULL, 164.0, 164.0, '[{"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 1}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 2}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 3}, {"score": 41.0, "code": "DNC", "discarded": false, "raw": "41 DNC", "race": 4}]'::jsonb, 'ffee66ca-ee78-504e-9fac-f2c556c77843'::uuid, 'sm2026-opti-40-sam-harris', false),
  ('sail-melbourne-2026-optimist-intermediate', 1, '842', 'AUS', 'SYC', 'Alan MATA', 'Alan Mata', NULL, 14.0, 14.0, '[{"score": 13.0, "code": "NSC", "discarded": false, "raw": "13 NSC", "race": 1}, {"score": 1.0, "code": null, "discarded": false, "raw": "1", "race": 2}]'::jsonb, 'b6c1ef6a-5727-50e5-8bb9-4a571d1aaff2'::uuid, 'sm2026-opti-41-alan-mata', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '1880', 'AUS', 'SYC / CYC', 'Indigo FEORE', 'Indigo Feore', 'F', 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '50147561-8c21-58b5-881e-9b3f4e157aa8'::uuid, 'sm2026-opti-42-indigo-feore', false),
  ('sail-melbourne-2026-optimist-intermediate', 2, '730', 'AUS', 'RBYC', 'Anderson CHEUNG', 'Anderson Cheung', NULL, 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '6f5ef7ce-7eb5-5e71-bd60-30a968ffe7eb'::uuid, 'sm2026-opti-43-anderson-cheung', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '830', 'AUS', 'SYC', 'Mitchell MCDONALD', 'Mitchell Mcdonald', NULL, 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '7a95524a-d575-53b3-9ead-5a66ee74899b'::uuid, 'sm2026-opti-44-mitchell-mcdonald', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '1010', 'AUS', 'SYC / DBYC', 'Ethan EARLY', 'Ethan Early', NULL, 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, 'f1246154-ed69-5c56-b27c-1f28e62a172c'::uuid, 'sm2026-opti-45-ethan-early', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '1483', 'AUS', 'SSCBC', 'Huxley FINDLAY', 'Huxley Findlay', NULL, 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, 'a6cf0ecc-f035-555a-af71-5b451fef7ef3'::uuid, 'sm2026-opti-46-huxley-findlay', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '218', 'AUS', 'SYC', 'Thea RYDIN', 'Thea Rydin', 'F', 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, 'd164508c-c587-5c7f-9694-9b480ad61226'::uuid, 'sm2026-opti-47-thea-rydin', false),
  ('sail-melbourne-2026-optimist-intermediate', 2, '789', 'AUS', 'RYCB', 'Tamsin INSERMINI', 'Tamsin Insermini', 'F', 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '4242f41c-0e4f-5801-aa31-28328bc994ba'::uuid, 'sm2026-opti-48-tamsin-insermini', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '1562', 'AUS', 'SYC', 'Mila USTOVYTSKA', 'Mila Ustovytska', 'F', 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '274f25e3-3e7e-54f5-af64-5a6f459b87dc'::uuid, 'sm2026-opti-49-mila-ustovytska', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '847', 'AUS', 'SYC', 'Vlad USTOVYTSKI', 'Vlad Ustovytski', NULL, 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '49f4cba9-bb93-5c3b-a966-42a33075425b'::uuid, 'sm2026-opti-50-vlad-ustovytski', true),
  ('sail-melbourne-2026-optimist-intermediate', 2, '487', 'AUS', 'RBYC', 'Jensen BRYANT', 'Jensen Bryant', NULL, 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, 'abd05c89-41f1-5bf3-8137-5087f35c5ad1'::uuid, 'sm2026-opti-51-jensen-bryant', false),
  ('sail-melbourne-2026-optimist-intermediate', 2, '587', 'AUS', 'RYCV', 'Arabella BRENAN', 'Arabella Brenan', 'F', 26.0, 26.0, '[{"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 1}, {"score": 13.0, "code": "DNC", "discarded": false, "raw": "13 DNC", "race": 2}]'::jsonb, '4dd9861a-3d0a-5ba4-a711-30abb6085239'::uuid, 'sm2026-opti-52-arabella-brenan', true);

-- Insert 9 net-new Optimist Intermediate sailors
INSERT INTO public.sailors (id, name, handle, sail_number, club, gender, nationality, created_at, updated_at)
SELECT p.sailor_id, p.display_name, p.handle, p.sail_number, p.club, p.gender, p.nationality, now(), now()
FROM _sm_opti_2026_payload p
WHERE p.is_new_sailor
  AND NOT EXISTS (SELECT 1 FROM public.sailors s WHERE s.id = p.sailor_id);

-- Enrich explicit F gender on matched sailors if missing
UPDATE public.sailors s
SET gender = 'F', updated_at = now()
FROM _sm_opti_2026_payload p
WHERE s.id = p.sailor_id
  AND p.gender = 'F'
  AND (s.gender IS NULL OR s.gender = '');

-- Insert regatta_results idempotently
INSERT INTO public.regatta_results (
  id, sailor_id, entry_label, entry_sail_number, entry_type, regatta_id, rank,
  nett_score, total_score, is_dns, is_overseas_commitment, gender, birth_year, nationality,
  evidence_url, evidence_name, evidence_type, official_url, evidence_notes,
  verification_status, verified_at, created_at, updated_at
)
SELECT gen_random_uuid(), p.sailor_id, p.display_name, p.sail_number, 'individual',
  r.id, p.source_rank, p.nett_score, p.total_score, false, false, COALESCE(p.gender, s.gender),
  CASE WHEN s.dob IS NOT NULL THEN EXTRACT(YEAR FROM s.dob)::int ELSE NULL END, p.nationality,
  r.official_results_url, r.official_results_source_name, 'link', r.official_results_url,
  'Imported from SailingResults.net Sail Melbourne 2026 official overall standings (Optimist Open/Intermediate). Official PDF corroboration unavailable.',
  'verified', now(), now(), now()
FROM _sm_opti_2026_payload p
JOIN public.sailors s ON s.id = p.sailor_id
JOIN public.regattas r ON r.slug = p.fleet_slug
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_results rr WHERE rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
);

-- Insert regatta_result_participants
INSERT INTO public.regatta_result_participants (id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit, created_at, updated_at)
SELECT gen_random_uuid(), rr.id, p.sailor_id, p.source_name, 1, 'solo', 'matched', false, now(), now()
FROM _sm_opti_2026_payload p
JOIN public.regattas r ON r.slug = p.fleet_slug
JOIN public.regatta_results rr ON rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.regatta_result_id = rr.id AND rrp.sailor_id = p.sailor_id
);

-- Insert regatta_race_results
INSERT INTO public.regatta_race_results (id, regatta_result_id, race_number, score, scoring_code, discarded, raw_value, created_at, updated_at)
SELECT gen_random_uuid(), rr.id, (rc->>'race')::int, (rc->>'score')::real, NULLIF(rc->>'code', ''), (rc->>'discarded')::boolean, rc->>'raw', now(), now()
FROM _sm_opti_2026_payload p
JOIN public.regattas r ON r.slug = p.fleet_slug
JOIN public.regatta_results rr ON rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
CROSS JOIN LATERAL jsonb_array_elements(p.race_scores) AS rc
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id AND rrr.race_number = (rc->>'race')::int
);

-- Validation guards: per-row arithmetic & expected sheet counts
DO $$
DECLARE
  v_open_rows int;
  v_open_races int;
  v_inter_rows int;
  v_inter_races int;
  v_bad_rows int;
BEGIN
  SELECT count(*), COALESCE(sum(cnt), 0) INTO v_open_rows, v_open_races
  FROM (
    SELECT rr.id, count(rrr.id) AS cnt
    FROM public.regatta_results rr
    JOIN public.regattas r ON r.id = rr.regatta_id
    LEFT JOIN public.regatta_race_results rrr ON rrr.regatta_result_id = rr.id
    WHERE r.slug = 'sail-melbourne-2026-optimist-open'
    GROUP BY rr.id
  ) t;

  SELECT count(*), COALESCE(sum(cnt), 0) INTO v_inter_rows, v_inter_races
  FROM (
    SELECT rr.id, count(rrr.id) AS cnt
    FROM public.regatta_results rr
    JOIN public.regattas r ON r.id = rr.regatta_id
    LEFT JOIN public.regatta_race_results rrr ON rrr.regatta_result_id = rr.id
    WHERE r.slug = 'sail-melbourne-2026-optimist-intermediate'
    GROUP BY rr.id
  ) t;

  SELECT count(*) INTO v_bad_rows
  FROM public.regatta_results rr
  JOIN public.regattas r ON r.id = rr.regatta_id
  LEFT JOIN LATERAL (
    SELECT count(*) AS cnt, COALESCE(sum(score), 0) AS gross, COALESCE(sum(score) FILTER (WHERE NOT discarded), 0) AS nett
    FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id
  ) s ON true
  WHERE r.slug IN ('sail-melbourne-2026-optimist-open', 'sail-melbourne-2026-optimist-intermediate')
    AND (s.cnt <> r.race_count OR abs(s.gross - rr.total_score) > 0.01 OR abs(s.nett - rr.nett_score) > 0.01);

  IF v_open_rows <> 40 OR v_open_races <> 160 OR v_inter_rows <> 12 OR v_inter_races <> 24 OR v_bad_rows <> 0 THEN
    RAISE EXCEPTION 'Sail Melbourne Optimist validation failed: open_rows=% open_races=% inter_rows=% inter_races=% bad_rows=%',
      v_open_rows, v_open_races, v_inter_rows, v_inter_races, v_bad_rows;
  END IF;
END $$;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'import_regatta_results', 'regatta_event', 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid, 'Sail Melbourne 2026 (Optimist Open & Intermediate)',
  'Imported Optimist Open (40 entries, 4 races) and Optimist Intermediate (12 entries, 2 races) from SailingResults.net/?ID=82331.',
  jsonb_build_object('optimist_open_entries', 40, 'optimist_open_races', 160, 'optimist_intermediate_entries', 12, 'optimist_intermediate_races', 24),
  'daily_audit_20261204', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'import_regatta_results' AND entity_id = 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid AND source = 'daily_audit_20261204'
);

COMMIT;

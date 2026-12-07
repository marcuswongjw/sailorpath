-- Migration: 20261205230500_prepare_2027_sg_season_calendar_and_gold_fleet.sql
-- Description:
--   1) Update regatta_events from Singapore Sailing Federation local calendar
--      (https://www.sailing.org.sg/events/list?category_id%5B%5D=13957).
--   2) Prepare Jan–Jun 2027 Optimist Gold Fleet roster:
--      - Drop 3 aged-out Gold sailors (born <= 2011) effective 2027-01-01.
--      - Drop 8 Gold sailors with < 2 ranking Gold starts in Jul–Dec 2026 effective 2027-01-01.
--      - Promote top 10 Silver fleet sailors from Jul–Dec 2026 to Gold effective 2027-01-01.

BEGIN;

-- 1. Calendar updates from SSF local regatta list
INSERT INTO public.regatta_events (
  id, name, slug, start_date, end_date, venue, organizer, classes,
  nor_url, registration_url, counts_for_ranking, is_selection_trial, schedule_summary,
  created_at, updated_at
) VALUES
(
  gen_random_uuid(),
  '49th Singapore ILCA Open 2026',
  '49th-singapore-ilca-open-2026',
  '2026-12-05',
  '2026-12-06',
  'NSRCC Seasports Centre, 11 Changi Coast Walk, Singapore 499740',
  'SAF Yacht Club',
  '["ILCA 4", "ILCA 6", "ILCA 7"]'::jsonb,
  null,
  'https://www.sailing.org.sg/events/323748',
  true,
  false,
  '5–6 December 2026 at SAF Yacht Club (NSRCC Seasports Centre). Singapore Sailing Federation local ranking regatta.',
  clock_timestamp(),
  clock_timestamp()
),
(
  gen_random_uuid(),
  'Temasek Regatta 2027',
  'temasek-regatta-2027',
  '2027-06-19',
  '2027-06-20',
  'National Sailing Centre, 1500 East Coast Parkway, Singapore',
  'Singapore Sailing Federation',
  '["Optimist", "ILCA 4", "ILCA 6", "ILCA 7", "29er", "Techno 293", "iQFOiL", "WingFoil"]'::jsonb,
  null,
  'https://www.sailing.org.sg/events/368936',
  true,
  false,
  '19–20 June 2027 at the National Sailing Centre. Singapore Sailing Federation local ranking regatta.',
  clock_timestamp(),
  clock_timestamp()
)
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  start_date = EXCLUDED.start_date,
  end_date = EXCLUDED.end_date,
  venue = EXCLUDED.venue,
  organizer = EXCLUDED.organizer,
  classes = EXCLUDED.classes,
  registration_url = COALESCE(EXCLUDED.registration_url, public.regatta_events.registration_url),
  counts_for_ranking = EXCLUDED.counts_for_ranking,
  schedule_summary = EXCLUDED.schedule_summary,
  updated_at = clock_timestamp();

UPDATE public.regatta_events
SET
  nor_url = 'https://www.racingrulesofsailing.org/documents/16194/event',
  registration_url = 'https://www.sailing.org.sg/events/395138',
  updated_at = clock_timestamp()
WHERE slug = 'pulau-ujong-regatta-2027';

UPDATE public.regatta_events
SET
  end_date = '2027-03-21',
  nor_url = 'https://www.racingrulesofsailing.org/documents/16565/event',
  registration_url = 'https://www.sailing.org.sg/events/395815',
  schedule_summary = '13–21 March 2027. Official 2027 SSF selection event for Optimist Gold Fleet (IODA Worlds Part A, IODA Europeans, ROC Kosmos), ILCA 4 (China Training Camp, ILCA 4 Youth World Championships Part A), and ILCA 6 (Kieler Woche).',
  updated_at = clock_timestamp()
WHERE slug = 'sysc-2027';

-- 2. Prepare Jan–Jun 2027 Gold Fleet roster
-- 2a. Drop aged-out Gold sailors (born <= 2011, turning 16+ in 2027) effective 2027-01-01
UPDATE public.sailors
SET
  drop_date = '2027-01-01',
  updated_at = clock_timestamp()
WHERE id IN (
  '537e3303-85f9-4b8f-81f3-90999f53cc95', -- Lucas Cao Zhihong (2011-01-10, also 0 starts)
  'c4e262cc-1d16-4e95-90a0-c168b25c2de1', -- Ethan Lee (2011-02-19)
  '49951b17-f523-4f27-b5a1-b215d311ff3e'  -- Lyric Li Yuxuan (2011-07-28)
)
AND (drop_date IS NULL OR drop_date > '2027-01-01');

-- 2b. Drop Gold sailors with < 2 ranking Gold starts in Jul–Dec 2026 effective 2027-01-01
UPDATE public.sailors
SET
  drop_date = '2027-01-01',
  updated_at = clock_timestamp()
WHERE id IN (
  'aada8925-cb09-4adb-8bdc-c6b8c2d0a20d', -- Charles Kong Shing Chak (0 starts)
  'bcd018f4-ae60-4aa5-a6e5-8bee9e468def', -- Joel Ong Han Sheng (0 starts)
  '15b343a6-5f67-407e-bdda-b75d7d64533a', -- Lee Gentaro Noah (0 starts)
  '25404662-9da1-43a2-8608-9a7e82e40235', -- Lim Rui Kai, Lucas (0 starts)
  '6fcfad59-8290-463d-9575-5c28256a5f28', -- Fong Luke Tin (1 start)
  '80935e23-2023-46f7-91a8-deabb84e5aae', -- Joash Kok Jit Yin (1 start)
  '501d176d-0dfd-41fd-834e-cb7ee6e925d3', -- Matthew Chiam Qin Hao (1 start)
  '747fa344-5126-4ba1-a876-470a982620c7'  -- Shin Lin Chen Rui (1 start)
)
AND (drop_date IS NULL OR drop_date > '2027-01-01');

-- 2c. Promote top 10 Silver fleet sailors from Jul–Dec 2026 to Gold effective 2027-01-01
UPDATE public.sailors
SET
  gold_entry_date = '2027-01-01',
  current_fleet = COALESCE(NULLIF(trim(current_fleet), ''), 'Series'),
  drop_date = NULL,
  updated_at = clock_timestamp()
WHERE id IN (
  '7a162790-7afc-4100-ba2c-3900311f632a', -- 1. Bryan Thian Tsek Lee (Best 3: 4)
  '2448b5f5-ee1b-44c5-9bfa-028e7d5b83e9', -- 2. Jiaqian Wu (Best 3: 8)
  '5e7db030-5078-4344-a6d4-3a8d1a168195', -- 3. Muhammad Rehan Bin Mohamed Salim (Best 3: 9)
  'ad6c9f5a-76cf-41ee-bf5d-423d98c2ae7a', -- 4. Kiyansh Kanishk Singh (Best 3: 10)
  'a5117550-9de6-4943-90e6-01719b6d3458', -- 5. Moyan Han (Best 3: 10)
  '49544d97-9f15-4b55-9959-a4aa6a6e6fa1', -- 6. Ryan Feiran Zheng (Best 3: 14)
  '4f8f443d-6a58-4063-b70b-2f2e94fc5d88', -- 7. Chiang Ziyi Adele (Best 3: 17)
  '51285810-d850-4496-8f2c-687b41fcd61d', -- 8. Jerome Puah Yang Yi (Best 3: 17)
  'd47ce6f3-3597-4e3e-a1d1-de4752793afd', -- 9. Wai Yong Le (Best 3: 18)
  'f19887e6-8884-4573-9ebf-9c839b74559b'  -- 10. Jade Tan (Best 3: 18)
);

-- 3. Audit log
INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
) VALUES (
  'season.prepare_2027_jan_jun',
  'ranking_season',
  '00000000-0000-0000-0000-000000000000',
  'Jan–Jun 2027 Singapore Season Preparation',
  'Updated SSF local regatta calendar (added 49th Singapore ILCA Open 2026 & Temasek Regatta 2027; updated Pulau Ujong & SYSC 2027 NOR/dates) and prepared Jan–Jun 2027 Gold Fleet roster (dropped 3 aged-out, dropped 8 with <2 starts, promoted top 10 Silver).',
  '{"aged_out_dropped": 3, "low_participation_dropped": 8, "silver_promoted": 10, "effective_date": "2027-01-01"}'::jsonb,
  'migration_20261205230500',
  clock_timestamp()
);

COMMIT;

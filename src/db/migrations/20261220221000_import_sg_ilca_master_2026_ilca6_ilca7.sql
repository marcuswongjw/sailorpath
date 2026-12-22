-- Official Final Results Import: Singapore ILCA Master Open Championship 2026 (ILCA 6 & ILCA 7)
-- Source: Official Final Results PDF RRS 217047
--   URL: https://www.racingrulesofsailing.org/documents/217047
--   SHA-256: a07acd1eb47c65af1e815127cbc7fe7d57bcf423ebd2ed1d0a0237b72bd326ab
--   Status: Final as of 14:41 on November 24, 2026 (all 4 PDF pages visually verified)
-- Parent Event: e41c3c94-a519-5500-883e-f4b8c3f26112 (Singapore ILCA Master Open Championship 2026)
-- Sheets:
--   1. singapore-ilca-master-open-2026-ilca6 (ILCA 6, Open, 6 entries, 8 races, 1 discard, counts_for_ranking = true)
--   2. singapore-ilca-master-open-2026-ilca7 (ILCA 7, Open, 17 entries, 8 races, 1 discard, counts_for_ranking = false)
-- Also marks existing singapore-ilca-master-open-2026-ilca4 reviewed_at = now() after visual PDF reconciliation.

BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '90s';

-- ============================================================================
-- 1. Create 6 new ILCA 7 Master sailor profiles (no gender/nationality guessed)
-- ============================================================================
INSERT INTO public.sailors (id, name, handle, sail_number, club, nationality, gender)
VALUES
  ('c1a02026-7105-4000-8000-000000000001'::uuid, 'Raymond Ng', 'raymond-ng-170508', '170508', 'CWSS', NULL, NULL),
  ('c1a02026-7105-4000-8000-000000000002'::uuid, 'Chris Cheng', 'chris-cheng-211117', '211117', 'CWSS', NULL, NULL),
  ('c1a02026-7105-4000-8000-000000000003'::uuid, 'Shin Yamashita', 'shin-yamashita-213119', '213119', 'CWSS', NULL, NULL),
  ('c1a02026-7105-4000-8000-000000000004'::uuid, 'Ian Koo', 'ian-koo-163742', '163742', 'RSYC', NULL, NULL),
  ('c1a02026-7105-4000-8000-000000000005'::uuid, 'Wei Gao', 'wei-gao-1157', '1157', 'CWSS', NULL, NULL),
  ('c1a02026-7105-4000-8000-000000000006'::uuid, 'Michael Bebbington', 'michael-bebbington-cwss', '', 'CWSS', NULL, NULL)
ON CONFLICT (handle) DO NOTHING;

-- ============================================================================
-- 2. Upsert ILCA 6 and ILCA 7 Regatta Sheets + mark ILCA 4 reviewed_at
-- ============================================================================
UPDATE public.regattas
SET reviewed_at = COALESCE(reviewed_at, now()),
    updated_at = now()
WHERE slug = 'singapore-ilca-master-open-2026-ilca4';

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division,
  race_count, geography, boat_class, counts_for_ranking, is_selection_trial,
  venue, organizer, status, reviewed_at, entry_type, min_participants, max_participants,
  official_results_url, official_results_source_name
)
VALUES
  (
    'b71c3c94-a519-5500-883e-f4b8c3f26116'::uuid,
    'e41c3c94-a519-5500-883e-f4b8c3f26112'::uuid,
    'Singapore ILCA Master Open Championship 2026 (ILCA 6)',
    'singapore-ilca-master-open-2026-ilca6',
    '2026-11-21', '2026-11-22', 6, 'Open',
    8, 'SGP', 'ILCA 6', true, false,
    'NSRCC Seasports Centre, Singapore',
    'Constant Wind Sea Sport Centre & Singapore Sailing Federation',
    'published', now(), 'individual', 1, 1,
    'https://www.racingrulesofsailing.org/documents/217047',
    'Official Final Results PDF (Singapore ILCA Master 2026, RacingRulesOfSailing doc 217047)'
  ),
  (
    'b71c3c94-a519-5500-883e-f4b8c3f26117'::uuid,
    'e41c3c94-a519-5500-883e-f4b8c3f26112'::uuid,
    'Singapore ILCA Master Open Championship 2026 (ILCA 7)',
    'singapore-ilca-master-open-2026-ilca7',
    '2026-11-21', '2026-11-22', 17, 'Open',
    8, 'SGP', 'ILCA 7', false, false,
    'NSRCC Seasports Centre, Singapore',
    'Constant Wind Sea Sport Centre & Singapore Sailing Federation',
    'published', now(), 'individual', 1, 1,
    'https://www.racingrulesofsailing.org/documents/217047',
    'Official Final Results PDF (Singapore ILCA Master 2026, RacingRulesOfSailing doc 217047)'
  )
ON CONFLICT (slug) DO UPDATE SET
  event_id = EXCLUDED.event_id,
  name = EXCLUDED.name,
  date = EXCLUDED.date,
  end_date = EXCLUDED.end_date,
  total_fleet_size = EXCLUDED.total_fleet_size,
  division = EXCLUDED.division,
  race_count = EXCLUDED.race_count,
  geography = EXCLUDED.geography,
  boat_class = EXCLUDED.boat_class,
  counts_for_ranking = EXCLUDED.counts_for_ranking,
  venue = EXCLUDED.venue,
  organizer = EXCLUDED.organizer,
  status = EXCLUDED.status,
  reviewed_at = COALESCE(public.regattas.reviewed_at, EXCLUDED.reviewed_at),
  official_results_url = EXCLUDED.official_results_url,
  official_results_source_name = EXCLUDED.official_results_source_name,
  updated_at = now();

-- ============================================================================
-- 3. Upsert Results, Participants, and Race Scores for ILCA 6 (6 rows, 48 races)
--    and ILCA 7 (17 rows, 136 races) + Strict Reconciliation Guards
-- ============================================================================
DO $$
DECLARE
  v_now timestamptz := now();
  v_ilca6_id uuid;
  v_ilca7_id uuid;
  v_row record;
  v_race record;
  v_result_id uuid;
  v_bad_rows int;
  v_res_cnt int;
  v_race_cnt int;
  v_ev_url text := 'https://www.racingrulesofsailing.org/documents/217047';
  v_ev_name text := 'Official Final Results PDF (Singapore ILCA Master 2026, RacingRulesOfSailing doc 217047)';
BEGIN
  SELECT id INTO v_ilca6_id FROM public.regattas WHERE slug = 'singapore-ilca-master-open-2026-ilca6';
  SELECT id INTO v_ilca7_id FROM public.regattas WHERE slug = 'singapore-ilca-master-open-2026-ilca7';

  -- ILCA 6 & ILCA 7 normalized rows
  FOR v_row IN
    SELECT * FROM (VALUES
      -- ILCA 6 (6 rows, 8 races each)
      (v_ilca6_id, '17707e61-bf21-437e-a84e-6e8f90a212ca'::uuid, 1, 'MAIA KIRAN LIM LAURIE', '223201', 'F', 'CSC', 'ILCA 6 Girls', 14.0, 12.0,
        '[{"r":1,"s":1,"c":null,"d":false,"raw":"1"},{"r":2,"s":1,"c":null,"d":false,"raw":"1"},{"r":3,"s":2,"c":null,"d":true,"raw":"(2)"},{"r":4,"s":2,"c":null,"d":false,"raw":"2"},{"r":5,"s":2,"c":null,"d":false,"raw":"2"},{"r":6,"s":2,"c":null,"d":false,"raw":"2"},{"r":7,"s":2,"c":null,"d":false,"raw":"2"},{"r":8,"s":2,"c":null,"d":false,"raw":"2"}]'::jsonb),
      (v_ilca6_id, '3b802239-ec10-402e-8ced-5499c5a1ea57'::uuid, 2, 'MISA KIEN LIM LAURIE', '223202', 'F', 'CSC', 'ILCA 6 Girls', 21.0, 16.0,
        '[{"r":1,"s":4,"c":null,"d":false,"raw":"4"},{"r":2,"s":5,"c":null,"d":true,"raw":"(5)"},{"r":3,"s":4,"c":null,"d":false,"raw":"4"},{"r":4,"s":2,"c":"SCP","d":false,"raw":"2 SCP"},{"r":5,"s":1,"c":null,"d":false,"raw":"1"},{"r":6,"s":1,"c":null,"d":false,"raw":"1"},{"r":7,"s":1,"c":null,"d":false,"raw":"1"},{"r":8,"s":3,"c":null,"d":false,"raw":"3"}]'::jsonb),
      (v_ilca6_id, '8203869d-2432-48ee-bd3e-0c591aeb9fdb'::uuid, 3, 'WONG KAI LUN', '227462', 'M', 'PA', 'ILCA 6 Boys', 22.0, 17.0,
        '[{"r":1,"s":2,"c":null,"d":false,"raw":"2"},{"r":2,"s":2,"c":null,"d":false,"raw":"2"},{"r":3,"s":1,"c":null,"d":false,"raw":"1"},{"r":4,"s":3,"c":null,"d":false,"raw":"3"},{"r":5,"s":4,"c":null,"d":false,"raw":"4"},{"r":6,"s":5,"c":null,"d":true,"raw":"(5)"},{"r":7,"s":4,"c":null,"d":false,"raw":"4"},{"r":8,"s":1,"c":null,"d":false,"raw":"1"}]'::jsonb),
      (v_ilca6_id, '8065d18f-d94f-4961-b18f-d126676ce052'::uuid, 4, 'DARREN LAI', '222256', 'M', 'RVYC', 'ILCA 6 Boys', 26.0, 22.0,
        '[{"r":1,"s":3,"c":null,"d":false,"raw":"3"},{"r":2,"s":3,"c":null,"d":false,"raw":"3"},{"r":3,"s":3,"c":null,"d":false,"raw":"3"},{"r":4,"s":4,"c":null,"d":true,"raw":"(4)"},{"r":5,"s":3,"c":null,"d":false,"raw":"3"},{"r":6,"s":3,"c":null,"d":false,"raw":"3"},{"r":7,"s":3,"c":null,"d":false,"raw":"3"},{"r":8,"s":4,"c":null,"d":false,"raw":"4"}]'::jsonb),
      (v_ilca6_id, '1873b5fc-0682-4bfc-b02b-9e453e49f384'::uuid, 5, 'ELIZABETH VICTORIA SAY', '214873', 'F', 'PA', 'ILCA 6 Girls', 41.0, 34.0,
        '[{"r":1,"s":5,"c":null,"d":false,"raw":"5"},{"r":2,"s":4,"c":null,"d":false,"raw":"4"},{"r":3,"s":5,"c":null,"d":false,"raw":"5"},{"r":4,"s":5,"c":null,"d":false,"raw":"5"},{"r":5,"s":7,"c":"SCP","d":true,"raw":"(7 SCP)"},{"r":6,"s":4,"c":null,"d":false,"raw":"4"},{"r":7,"s":5,"c":null,"d":false,"raw":"5"},{"r":8,"s":6,"c":null,"d":false,"raw":"6"}]'::jsonb),
      (v_ilca6_id, '38a04183-810a-478f-bb9f-6bd63314415c'::uuid, 6, 'FOO YUEI JIT', '221686', 'M', 'PA', 'ILCA 6 Boys', 50.0, 43.0,
        '[{"r":1,"s":7,"c":"DNC","d":true,"raw":"(7 DNC)"},{"r":2,"s":7,"c":"DNC","d":false,"raw":"7 DNC"},{"r":3,"s":7,"c":"DNC","d":false,"raw":"7 DNC"},{"r":4,"s":7,"c":"DNC","d":false,"raw":"7 DNC"},{"r":5,"s":5,"c":null,"d":false,"raw":"5"},{"r":6,"s":6,"c":null,"d":false,"raw":"6"},{"r":7,"s":6,"c":null,"d":false,"raw":"6"},{"r":8,"s":5,"c":null,"d":false,"raw":"5"}]'::jsonb),

      -- ILCA 7 (17 rows, 8 races each)
      (v_ilca7_id, 'ee13d1f0-bbd2-4c2b-9f95-ceff48c978e2'::uuid, 1, 'JUSTIIN ANG', '158031', NULL, 'CWSS', 'Master', 9.0, 7.0,
        '[{"r":1,"s":1,"c":null,"d":false,"raw":"1"},{"r":2,"s":1,"c":null,"d":false,"raw":"1"},{"r":3,"s":1,"c":null,"d":false,"raw":"1"},{"r":4,"s":1,"c":null,"d":false,"raw":"1"},{"r":5,"s":1,"c":null,"d":false,"raw":"1"},{"r":6,"s":1,"c":null,"d":false,"raw":"1"},{"r":7,"s":2,"c":null,"d":true,"raw":"(2)"},{"r":8,"s":1,"c":null,"d":false,"raw":"1"}]'::jsonb),
      (v_ilca7_id, '1354dfd0-b9aa-49d2-976c-b7e8cb840d91'::uuid, 2, 'BALAZS VINCZE', '205777', NULL, 'CWSS', 'Apprentice', 22.0, 16.0,
        '[{"r":1,"s":2,"c":null,"d":false,"raw":"2"},{"r":2,"s":2,"c":null,"d":false,"raw":"2"},{"r":3,"s":3,"c":null,"d":false,"raw":"3"},{"r":4,"s":2,"c":null,"d":false,"raw":"2"},{"r":5,"s":2,"c":null,"d":false,"raw":"2"},{"r":6,"s":2,"c":null,"d":false,"raw":"2"},{"r":7,"s":3,"c":null,"d":false,"raw":"3"},{"r":8,"s":6,"c":null,"d":true,"raw":"(6)"}]'::jsonb),
      (v_ilca7_id, 'ecfc1a1e-5ebb-472f-9361-2858db21dab1'::uuid, 3, 'YEO NGAK HOE', '3939', NULL, 'CWSS', 'Great Grand Master', 31.0, 24.0,
        '[{"r":1,"s":3,"c":null,"d":false,"raw":"3"},{"r":2,"s":4,"c":null,"d":false,"raw":"4"},{"r":3,"s":4,"c":null,"d":false,"raw":"4"},{"r":4,"s":6,"c":null,"d":false,"raw":"6"},{"r":5,"s":7,"c":null,"d":true,"raw":"(7)"},{"r":6,"s":3,"c":null,"d":false,"raw":"3"},{"r":7,"s":1,"c":null,"d":false,"raw":"1"},{"r":8,"s":3,"c":null,"d":false,"raw":"3"}]'::jsonb),
      (v_ilca7_id, '4df864cc-cc08-4652-bf36-bc4ef32af4af'::uuid, 4, 'ROHIT BEHL', '224860', NULL, 'CWSS', 'Master', 47.0, 38.0,
        '[{"r":1,"s":9,"c":null,"d":true,"raw":"(9)"},{"r":2,"s":7,"c":null,"d":false,"raw":"7"},{"r":3,"s":5,"c":null,"d":false,"raw":"5"},{"r":4,"s":7,"c":null,"d":false,"raw":"7"},{"r":5,"s":6,"c":null,"d":false,"raw":"6"},{"r":6,"s":7,"c":null,"d":false,"raw":"7"},{"r":7,"s":4,"c":null,"d":false,"raw":"4"},{"r":8,"s":2,"c":null,"d":false,"raw":"2"}]'::jsonb),
      (v_ilca7_id, 'c1a02026-7105-4000-8000-000000000001'::uuid, 5, 'RAYMOND NG', '170508', NULL, 'CWSS', 'Apprentice', 60.0, 46.0,
        '[{"r":1,"s":5,"c":null,"d":false,"raw":"5"},{"r":2,"s":3,"c":null,"d":false,"raw":"3"},{"r":3,"s":6,"c":null,"d":false,"raw":"6"},{"r":4,"s":5,"c":null,"d":false,"raw":"5"},{"r":5,"s":8,"c":null,"d":false,"raw":"8"},{"r":6,"s":5,"c":null,"d":false,"raw":"5"},{"r":7,"s":14,"c":"RET","d":true,"raw":"(14 RET)"},{"r":8,"s":14,"c":"RET","d":false,"raw":"14 RET"}]'::jsonb),
      (v_ilca7_id, '6e8410d3-19cd-436b-97d7-b0e9d618159c'::uuid, 6, 'SARFRAZ KHAN', '222436', NULL, 'CWSS', 'Master', 57.0, 46.0,
        '[{"r":1,"s":11,"c":null,"d":true,"raw":"(11)"},{"r":2,"s":8,"c":null,"d":false,"raw":"8"},{"r":3,"s":9,"c":null,"d":false,"raw":"9"},{"r":4,"s":4,"c":null,"d":false,"raw":"4"},{"r":5,"s":5,"c":null,"d":false,"raw":"5"},{"r":6,"s":8,"c":null,"d":false,"raw":"8"},{"r":7,"s":7,"c":null,"d":false,"raw":"7"},{"r":8,"s":5,"c":null,"d":false,"raw":"5"}]'::jsonb),
      (v_ilca7_id, 'c1a02026-7105-4000-8000-000000000002'::uuid, 7, 'CHRIS CHENG', '211117', NULL, 'CWSS', 'Great Grand Master', 61.0, 47.0,
        '[{"r":1,"s":10,"c":null,"d":false,"raw":"10"},{"r":2,"s":11,"c":null,"d":false,"raw":"11"},{"r":3,"s":10,"c":null,"d":false,"raw":"10"},{"r":4,"s":14,"c":null,"d":true,"raw":"(14)"},{"r":5,"s":3,"c":null,"d":false,"raw":"3"},{"r":6,"s":4,"c":null,"d":false,"raw":"4"},{"r":7,"s":5,"c":null,"d":false,"raw":"5"},{"r":8,"s":4,"c":null,"d":false,"raw":"4"}]'::jsonb),
      (v_ilca7_id, '527be10b-7526-4347-b0de-e9fd0df403ec'::uuid, 8, 'LUCIEN VAN RIEL', '511', NULL, 'CWSS', 'Grand Master', 62.0, 52.0,
        '[{"r":1,"s":4,"c":null,"d":false,"raw":"4"},{"r":2,"s":6,"c":null,"d":false,"raw":"6"},{"r":3,"s":7,"c":null,"d":false,"raw":"7"},{"r":4,"s":9,"c":null,"d":false,"raw":"9"},{"r":5,"s":10,"c":null,"d":true,"raw":"(10)"},{"r":6,"s":10,"c":null,"d":false,"raw":"10"},{"r":7,"s":6,"c":null,"d":false,"raw":"6"},{"r":8,"s":10,"c":null,"d":false,"raw":"10"}]'::jsonb),
      (v_ilca7_id, 'ae3ec2c5-c6a9-4fcc-accd-724745911540'::uuid, 9, 'CARLO RAVERA', '5057', NULL, 'CWSS', 'Master', 73.0, 59.0,
        '[{"r":1,"s":7,"c":null,"d":false,"raw":"7"},{"r":2,"s":9,"c":null,"d":false,"raw":"9"},{"r":3,"s":11,"c":null,"d":false,"raw":"11"},{"r":4,"s":10,"c":null,"d":false,"raw":"10"},{"r":5,"s":4,"c":null,"d":false,"raw":"4"},{"r":6,"s":14,"c":"UFD","d":true,"raw":"(14 UFD)"},{"r":7,"s":11,"c":null,"d":false,"raw":"11"},{"r":8,"s":7,"c":null,"d":false,"raw":"7"}]'::jsonb),
      (v_ilca7_id, 'c1a02026-7105-4000-8000-000000000003'::uuid, 10, 'SHIN YAMASHITA', '213119', NULL, 'CWSS', 'Grand Master', 80.0, 65.0,
        '[{"r":1,"s":8,"c":null,"d":false,"raw":"8"},{"r":2,"s":15,"c":"NSC","d":true,"raw":"(15 NSC)"},{"r":3,"s":8,"c":null,"d":false,"raw":"8"},{"r":4,"s":13,"c":null,"d":false,"raw":"13"},{"r":5,"s":11,"c":null,"d":false,"raw":"11"},{"r":6,"s":6,"c":null,"d":false,"raw":"6"},{"r":7,"s":8,"c":null,"d":false,"raw":"8"},{"r":8,"s":11,"c":null,"d":false,"raw":"11"}]'::jsonb),
      (v_ilca7_id, '0951d7ed-7faf-4fab-a660-ca9bb034dc4d'::uuid, 11, 'OMAR AGOES', '209145', NULL, 'CWSS', 'Master', 88.0, 70.0,
        '[{"r":1,"s":6,"c":null,"d":false,"raw":"6"},{"r":2,"s":5,"c":null,"d":false,"raw":"5"},{"r":3,"s":2,"c":null,"d":false,"raw":"2"},{"r":4,"s":3,"c":null,"d":false,"raw":"3"},{"r":5,"s":18,"c":"DNC","d":true,"raw":"(18 DNC)"},{"r":6,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":7,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":8,"s":18,"c":"DNC","d":false,"raw":"18 DNC"}]'::jsonb),
      (v_ilca7_id, 'c1a02026-7105-4000-8000-000000000004'::uuid, 12, 'IAN KOO', '163742', NULL, 'RSYC', 'Master', 85.0, 72.0,
        '[{"r":1,"s":12,"c":null,"d":false,"raw":"12"},{"r":2,"s":12,"c":null,"d":false,"raw":"12"},{"r":3,"s":13,"c":null,"d":true,"raw":"(13)"},{"r":4,"s":11,"c":null,"d":false,"raw":"11"},{"r":5,"s":9,"c":null,"d":false,"raw":"9"},{"r":6,"s":11,"c":null,"d":false,"raw":"11"},{"r":7,"s":9,"c":null,"d":false,"raw":"9"},{"r":8,"s":8,"c":null,"d":false,"raw":"8"}]'::jsonb),
      (v_ilca7_id, '965d81c3-9683-4d4b-a009-4c3c7c86274c'::uuid, 13, 'ONG YEW HONG (DR.CHARLES)', '198218', NULL, 'CWSS', 'Grand Master', 94.0, 76.0,
        '[{"r":1,"s":13,"c":null,"d":false,"raw":"13"},{"r":2,"s":10,"c":null,"d":false,"raw":"10"},{"r":3,"s":12,"c":null,"d":false,"raw":"12"},{"r":4,"s":8,"c":null,"d":false,"raw":"8"},{"r":5,"s":18,"c":"DNC","d":true,"raw":"(18 DNC)"},{"r":6,"s":14,"c":"UFD","d":false,"raw":"14 UFD"},{"r":7,"s":10,"c":null,"d":false,"raw":"10"},{"r":8,"s":9,"c":null,"d":false,"raw":"9"}]'::jsonb),
      (v_ilca7_id, 'c1a02026-7105-4000-8000-000000000005'::uuid, 14, 'WEI GAO', '1157', NULL, 'CWSS', 'Master', 101.0, 86.0,
        '[{"r":1,"s":15,"c":"DNF","d":true,"raw":"(15 DNF)"},{"r":2,"s":15,"c":"NSC","d":false,"raw":"15 NSC"},{"r":3,"s":14,"c":null,"d":false,"raw":"14"},{"r":4,"s":12,"c":null,"d":false,"raw":"12"},{"r":5,"s":12,"c":null,"d":false,"raw":"12"},{"r":6,"s":9,"c":null,"d":false,"raw":"9"},{"r":7,"s":12,"c":null,"d":false,"raw":"12"},{"r":8,"s":12,"c":null,"d":false,"raw":"12"}]'::jsonb),
      (v_ilca7_id, '960fc0c2-43f1-40d9-99be-76803285444c'::uuid, 15, 'HUNTER CAMERON', '197877', NULL, 'CWSS', 'Grand Master', 144.0, 126.0,
        '[{"r":1,"s":18,"c":"DNC","d":true,"raw":"(18 DNC)"},{"r":2,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":3,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":4,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":5,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":6,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":7,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":8,"s":18,"c":"DNC","d":false,"raw":"18 DNC"}]'::jsonb),
      (v_ilca7_id, 'c1a02026-7105-4000-8000-000000000006'::uuid, 15, 'MICHAEL BEBBINGTON', NULL, NULL, 'CWSS', 'Grand Master', 144.0, 126.0,
        '[{"r":1,"s":18,"c":"DNC","d":true,"raw":"(18 DNC)"},{"r":2,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":3,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":4,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":5,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":6,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":7,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":8,"s":18,"c":"DNC","d":false,"raw":"18 DNC"}]'::jsonb),
      (v_ilca7_id, 'b3f5153d-65ba-4a34-8e68-1f9475de960a'::uuid, 15, 'ANDREW NICKEL CROMBIE', '224714', NULL, 'CWSS', 'Great Grand Master', 144.0, 126.0,
        '[{"r":1,"s":18,"c":"DNC","d":true,"raw":"(18 DNC)"},{"r":2,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":3,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":4,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":5,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":6,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":7,"s":18,"c":"DNC","d":false,"raw":"18 DNC"},{"r":8,"s":18,"c":"DNC","d":false,"raw":"18 DNC"}]'::jsonb)
    ) AS t(regatta_id, sailor_id, rank, raw_name, sail_no, gender, club, category, gross_score, nett_score, races)
  LOOP
    INSERT INTO public.regatta_results (
      sailor_id, regatta_id, rank, total_score, nett_score, gender,
      evidence_url, evidence_name, evidence_type, official_url, evidence_notes,
      verification_status, verified_at, entry_label, entry_sail_number, entry_type,
      created_at, updated_at
    )
    VALUES (
      v_row.sailor_id, v_row.regatta_id, v_row.rank, v_row.gross_score, v_row.nett_score, v_row.gender,
      v_ev_url, v_ev_name, 'pdf', v_ev_url,
      format('Official Final Results PDF RRS 217047 (Final as of 14:41 Nov 24, 2026; visually verified all 4 pages). Printed name: %s; Category: %s; Club: %s; Sail: %s.',
        v_row.raw_name, v_row.category, v_row.club, COALESCE(v_row.sail_no, 'blank')),
      'verified', v_now, v_row.raw_name, v_row.sail_no, 'individual',
      v_now, v_now
    )
    ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
      rank = EXCLUDED.rank,
      total_score = EXCLUDED.total_score,
      nett_score = EXCLUDED.nett_score,
      gender = COALESCE(EXCLUDED.gender, public.regatta_results.gender),
      evidence_url = EXCLUDED.evidence_url,
      evidence_name = EXCLUDED.evidence_name,
      evidence_type = EXCLUDED.evidence_type,
      official_url = EXCLUDED.official_url,
      evidence_notes = EXCLUDED.evidence_notes,
      verification_status = 'verified',
      verified_at = v_now,
      entry_label = EXCLUDED.entry_label,
      entry_sail_number = EXCLUDED.entry_sail_number,
      updated_at = v_now
    RETURNING id INTO v_result_id;

    INSERT INTO public.regatta_result_participants (
      regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit, created_at, updated_at
    )
    VALUES (
      v_result_id, v_row.sailor_id, v_row.raw_name, 1, 'helm', 'matched', true, v_now, v_now
    )
    ON CONFLICT (regatta_result_id, display_order) DO UPDATE SET
      sailor_id = EXCLUDED.sailor_id,
      source_name = EXCLUDED.source_name,
      match_status = 'matched',
      updated_at = v_now;

    FOR v_race IN
      SELECT
        (elem->>'r')::int AS race_number,
        (elem->>'s')::real AS score,
        NULLIF(elem->>'c', '') AS scoring_code,
        (elem->>'d')::boolean AS discarded,
        elem->>'raw' AS raw_value
      FROM jsonb_array_elements(v_row.races) AS elem
    LOOP
      INSERT INTO public.regatta_race_results (
        regatta_result_id, race_number, score, scoring_code, discarded, raw_value, created_at, updated_at
      )
      VALUES (
        v_result_id, v_race.race_number, v_race.score, v_race.scoring_code, v_race.discarded, v_race.raw_value, v_now, v_now
      )
      ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET
        score = EXCLUDED.score,
        scoring_code = EXCLUDED.scoring_code,
        discarded = EXCLUDED.discarded,
        raw_value = EXCLUDED.raw_value,
        updated_at = v_now;
    END LOOP;
  END LOOP;

  -- Sheet-level and per-row reconciliation guards for ILCA 6
  SELECT count(*) INTO v_res_cnt FROM public.regatta_results WHERE regatta_id = v_ilca6_id;
  SELECT count(*) INTO v_race_cnt FROM public.regatta_race_results rrr JOIN public.regatta_results rr ON rr.id = rrr.regatta_result_id WHERE rr.regatta_id = v_ilca6_id;
  IF v_res_cnt <> 6 OR v_race_cnt <> 48 THEN
    RAISE EXCEPTION 'ILCA 6 count guard failed: results=%, races=%', v_res_cnt, v_race_cnt;
  END IF;

  -- Sheet-level and per-row reconciliation guards for ILCA 7
  SELECT count(*) INTO v_res_cnt FROM public.regatta_results WHERE regatta_id = v_ilca7_id;
  SELECT count(*) INTO v_race_cnt FROM public.regatta_race_results rrr JOIN public.regatta_results rr ON rr.id = rrr.regatta_result_id WHERE rr.regatta_id = v_ilca7_id;
  IF v_res_cnt <> 17 OR v_race_cnt <> 136 THEN
    RAISE EXCEPTION 'ILCA 7 count guard failed: results=%, races=%', v_res_cnt, v_race_cnt;
  END IF;

  -- Arithmetic guard across both sheets
  SELECT count(*) INTO v_bad_rows
  FROM public.regatta_results rr
  WHERE rr.regatta_id IN (v_ilca6_id, v_ilca7_id)
    AND (
      (SELECT count(*) FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id) <> 8
      OR abs(rr.total_score - (SELECT sum(rrr.score) FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id)) > 0.01
      OR abs(rr.nett_score - (SELECT sum(rrr.score) FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id AND NOT rrr.discarded)) > 0.01
    );
  IF v_bad_rows > 0 THEN
    RAISE EXCEPTION 'Reconciliation arithmetic guard failed on % rows', v_bad_rows;
  END IF;

  -- Log import in admin_change_log
  INSERT INTO public.admin_change_log (
    action, entity_type, entity_id, entity_label, summary, details, source, created_at
  )
  SELECT
    'regatta_results.import', 'regatta_event', 'e41c3c94-a519-5500-883e-f4b8c3f26112'::uuid,
    'Singapore ILCA Master Open Championship 2026 (ILCA 6 & ILCA 7)',
    'Imported 2 final class sheets (ILCA 6: 6 results / 48 race scores; ILCA 7: 17 results / 136 race scores) from visually verified official final PDF RRS 217047.',
    jsonb_build_object(
      'official_results_url', v_ev_url,
      'pdf_sha256', 'a07acd1eb47c65af1e815127cbc7fe7d57bcf423ebd2ed1d0a0237b72bd326ab',
      'sheets', jsonb_build_array('singapore-ilca-master-open-2026-ilca6', 'singapore-ilca-master-open-2026-ilca7'),
      'results_imported', 23,
      'race_scores_imported', 184
    ),
    'daily_audit_20261220', v_now
  WHERE NOT EXISTS (
    SELECT 1 FROM public.admin_change_log
    WHERE action = 'regatta_results.import'
      AND entity_id = 'e41c3c94-a519-5500-883e-f4b8c3f26112'::uuid
      AND source = 'daily_audit_20261220'
  );
END $$;

COMMIT;

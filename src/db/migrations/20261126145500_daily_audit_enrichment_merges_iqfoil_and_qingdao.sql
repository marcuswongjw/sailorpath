-- Daily audit 2026-11-26:
--   2. Enrich Aaron Taunt & Kevin Whitcraft YOB/DOB; update nationalities for Karit Phrammanee, Jolin Zheng, Pinchanok Klaysomboon
--   3. Merge 9 confirmed duplicate groups, log 3 keep-separate pairs, purge 46 unreferenced non-QA orphan sailors
--   4. Add 20th Asian Games 2026 iQFOiL Men & Women podiums; publish Qingdao International Optimist Training Camp & Regatta 2025

BEGIN;

-- ============================================================================
-- 2. Demographic Enrichments & Nationality Corrections (ILCA District 2026 PDF)
-- ============================================================================

UPDATE public.sailors
SET dob = '1965-01-01', updated_at = now()
WHERE id = 'c20e174b-6d0b-54d6-9629-f5d0577d81d8' AND dob IS NULL;

UPDATE public.regatta_results
SET birth_year = 1965, updated_at = now()
WHERE sailor_id = 'c20e174b-6d0b-54d6-9629-f5d0577d81d8'
  AND regatta_id = '44eefdde-160a-59a2-98b3-8d725f288d14'
  AND birth_year IS NULL;

UPDATE public.sailors
SET dob = '1963-01-01', updated_at = now()
WHERE id = '1801ba68-f99f-5bad-83ff-fac1c0cec8fe' AND dob IS NULL;

UPDATE public.regatta_results
SET birth_year = 1963, updated_at = now()
WHERE sailor_id = '1801ba68-f99f-5bad-83ff-fac1c0cec8fe'
  AND regatta_id = '44eefdde-160a-59a2-98b3-8d725f288d14'
  AND birth_year IS NULL;

UPDATE public.sailors SET nationality = 'THA', updated_at = now()
WHERE id = '8263464a-01a9-4e55-b8f1-46d96d0173c4' AND nationality IS DISTINCT FROM 'THA';

UPDATE public.sailors SET nationality = 'HKG', updated_at = now()
WHERE id = '018b6ed4-9636-47e1-8d40-aa5e21a22f32' AND nationality IS DISTINCT FROM 'HKG';

UPDATE public.sailors SET nationality = 'THA', updated_at = now()
WHERE id = '2746f84b-a6bf-40cb-b95d-1beb6652f8e6' AND nationality IS DISTINCT FROM 'THA';

-- ============================================================================
-- 3a. Merge 9 Confirmed Active Duplicate Groups (10 dropped profiles)
-- ============================================================================

DO $audit$
BEGIN
  CREATE TEMP TABLE _daily_audit_merges (
    keep_id uuid NOT NULL,
    keep_name text NOT NULL,
    drop_id uuid NOT NULL,
    drop_name text NOT NULL,
    reason text NOT NULL
  ) ON COMMIT DROP;

  INSERT INTO _daily_audit_merges (keep_id, keep_name, drop_id, drop_name, reason) VALUES
    ('c3fd872d-5143-537e-9b7e-6d600698b8d1', 'Daiki Tanaka', 'ed724e62-5752-5327-8d54-4fcad0c02a4b', '田中 大基', 'Same JPN 420 athlete at 山口県セーリング連盟/HOPE (2025 All Japan 420 & 2026 Japan Youth Worlds Selection).'),
    ('01144665-4db3-545e-bda5-3966b8ec7372', 'Yukinaga Kajimura', '738f45d1-1082-5a56-ae80-e6b46b569f15', '梶村 幸永', 'Same JPN 420 crew at 山口県セーリング連盟/HOPE (2025 All Japan 420 & 2026 Japan Youth Worlds Selection).'),
    ('8836deed-2817-5be6-b3b5-444874678c2e', 'Athena Benou', 'cb262a5b-370b-5af4-bab5-e8634b3391aa', 'Athina Benou', 'Same GRE Optimist sailor (sail GRE1029) across 2024-2026 R.O.C. Kosmos.'),
    ('2d70fec7-c122-5e88-b339-494d0a7b5cc9', 'Angelos Pananakis', '3970d5d8-d136-5cb4-9528-a2a6bd7725e2', 'Aggelos H. Pananakis', 'Same GRE Optimist sailor (sail GRE3078) across 2024-2026 R.O.C. Kosmos.'),
    ('569cbe41-a1b3-5bbe-ac92-67157b463ef6', 'Constantino Conrad', '3f51e5dd-897d-5f00-9c26-926876745eca', 'Constantinos Conrad', 'Same USA Optimist sailor (sail USA23734) across 2024-2026 R.O.C. Kosmos & Euros.'),
    ('e03e9fe2-8958-522d-9d21-2ee12485ac3b', 'Danae Pavlatou', '83de1642-18c1-5bcf-a8fa-15c331280350', 'Danai Pavlatou', 'Same GRE Optimist sailor (sail GRE1796) across 2024-2025 R.O.C. Kosmos.'),
    ('bd00cb5b-7fe6-5d3e-b943-15a444293be2', 'Dimitris Kento Elezis', 'bfd9fb15-cb7f-5835-931f-a7be82b3d540', 'Dimitrios Kento Elezis', 'Same GRE Optimist sailor (sail GRE3181) across 2026 Optimist Worlds & R.O.C. Kosmos.'),
    ('81c4e2ce-1ebb-5963-9248-b70bbd50a072', 'Spyridon Dimitriadis', 'f25a496b-f503-539f-b994-9aff0adcf94f', 'Spyros Dimitriadis', 'Same GRE Optimist sailor (sail GRE1326) across 2025 R.O.C. Kosmos & 2026 Optimist Euros.'),
    ('81c4e2ce-1ebb-5963-9248-b70bbd50a072', 'Spyridon Dimitriadis', 'a2bf73a9-2984-5c5f-926a-fbfe42990507', 'Spiros Dimitriadis', 'Same GRE Optimist sailor (sail GRE1326) across 2024 R.O.C. Kosmos & 2026 Optimist Euros.'),
    ('0a521212-33a7-58f7-bb58-ab0a461d3012', 'Vasileia Zoumpourli', 'c228acc5-3efd-54da-b687-67911f869bc2', 'Silia Zoubourli', 'Same GRE Optimist sailor (sail GRE3096, diminutive Silia) across 2024-2025 R.O.C. Kosmos.');

  INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
  SELECT gen_random_uuid(), m.keep_id, m.drop_name, now()
  FROM _daily_audit_merges m
  WHERE NOT EXISTS (
    SELECT 1 FROM public.sailor_aliases sa
    WHERE sa.sailor_id = m.keep_id AND lower(trim(sa.alias_name)) = lower(trim(m.drop_name))
  );

  UPDATE public.regatta_results rr
  SET sailor_id = m.keep_id, updated_at = now()
  FROM _daily_audit_merges m
  WHERE rr.sailor_id = m.drop_id;

  UPDATE public.regatta_result_participants rrp
  SET sailor_id = m.keep_id, updated_at = now()
  FROM _daily_audit_merges m
  WHERE rrp.sailor_id = m.drop_id;

  INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
  SELECT
    'sailors.merge', 'sailor', m.keep_id, m.keep_name,
    format('Merged duplicate profile %s (%s) into %s (%s).', m.drop_name, m.drop_id, m.keep_name, m.keep_id),
    jsonb_build_object('survivorId', m.keep_id, 'survivorName', m.keep_name, 'mergedId', m.drop_id, 'mergedName', m.drop_name, 'reason', m.reason),
    'daily_audit_20261126', clock_timestamp()
  FROM _daily_audit_merges m
  WHERE EXISTS (SELECT 1 FROM public.sailors s WHERE s.id = m.drop_id);

  DELETE FROM public.sailors s
  USING _daily_audit_merges m
  WHERE s.id = m.drop_id;
END $audit$;

-- ============================================================================
-- 3b. Register 3 New Keep-Separate Pairs
-- ============================================================================

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT v.action, v.entity_type, v.entity_id::uuid, v.entity_label, v.summary, v.details, 'daily_audit_20261126', clock_timestamp()
FROM (VALUES
  ('sailors.duplicates.keep_separate', 'sailor', '5f5e6a00-d20a-5c8b-9016-4c26a1358cb7', '徳永 輝 / 水藤 大志', 'Confirmed separate JPN athletes sharing sail 215351.', jsonb_build_object('aId', '5f5e6a00-d20a-5c8b-9016-4c26a1358cb7', 'bId', 'a4688e02-b2de-51b2-87a5-c0e217e29fc1', 'aName', '徳永 輝', 'bName', '水藤 大志', 'pairKey', '5f5e6a00-d20a-5c8b-9016-4c26a1358cb7|a4688e02-b2de-51b2-87a5-c0e217e29fc1', 'reason', 'Confirmed separate JPN athletes sharing sail 215351.')),
  ('sailors.duplicates.keep_separate', 'sailor', 'b30ac72a-30de-535d-8c82-229903f995b6', '東川 冬磨 / 髙島 来斗', 'Confirmed separate JPN athletes sharing sail 211902.', jsonb_build_object('aId', 'b30ac72a-30de-535d-8c82-229903f995b6', 'bId', 'c3dade9c-bb75-5382-9cc1-b011261cba6d', 'aName', '東川 冬磨', 'bName', '髙島 来斗', 'pairKey', 'b30ac72a-30de-535d-8c82-229903f995b6|c3dade9c-bb75-5382-9cc1-b011261cba6d', 'reason', 'Confirmed separate JPN athletes sharing sail 211902.')),
  ('sailors.duplicates.keep_separate', 'sailor', '053dc02f-8daf-52b5-8532-db9b27eb0c59', 'Dylan Whitcraft / Kevin Whitcraft', 'Confirmed separate THA athletes sharing sail 222323.', jsonb_build_object('aId', '053dc02f-8daf-52b5-8532-db9b27eb0c59', 'bId', '1801ba68-f99f-5bad-83ff-fac1c0cec8fe', 'aName', 'Dylan Whitcraft', 'bName', 'Kevin Whitcraft', 'pairKey', '053dc02f-8daf-52b5-8532-db9b27eb0c59|1801ba68-f99f-5bad-83ff-fac1c0cec8fe', 'reason', 'Confirmed separate THA athletes sharing sail 222323.'))
) AS v(action, entity_type, entity_id, entity_label, summary, details)
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log acl WHERE acl.action = v.action AND acl.details->>'pairKey' = v.details->>'pairKey'
);

-- ============================================================================
-- 3c. Purge 46 Unreferenced Non-QA Orphan Sailors
-- ============================================================================

DELETE FROM public.sailors s
WHERE s.id <> '7cd92fe4-83dc-4fd0-ba59-723afbb94644'
  AND s.parent_id IS NULL
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa WHERE sa.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.sailor_claims sc WHERE sc.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.followed_sailors fs WHERE fs.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.asian_optimist_index_sailors aoi WHERE aoi.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.asian_optimist_index_duplicate_reviews adr WHERE adr.candidate_sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.news_articles na WHERE na.related_sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.coach_squad_members csm WHERE csm.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.coach_followed_sailors cfs WHERE cfs.sailor_id = s.id);

-- ============================================================================
-- 4a. 20th Asian Games 2026: Clarify iQFOiL Youth Boys & Add iQFOiL Men / Women
-- ============================================================================

UPDATE public.regattas
SET name = '20th Asian Games 2026 (iQFOiL Youth Boys)',
    division = 'Boys',
    updated_at = now()
WHERE id = '3e18a001-a020-4100-8001-000000000005';

INSERT INTO public.regattas (
  id, name, slug, date, end_date, boat_class, division, status,
  total_fleet_size, race_count, geography, venue, organizer,
  counts_for_ranking, is_selection_trial, official_results_url, event_id, reviewed_at
) VALUES
  (
    '3e18a001-a020-4100-8001-000000000006',
    '20th Asian Games 2026 (iQFOiL Men)',
    '20th-asian-games-2026-iqfoil-men',
    '2026-09-26', '2026-10-03', 'iQFOiL', 'Men', 'published',
    3, NULL, 'JPN',
    'Kaiyoh Yacht Harbor, Gamagori City, Aichi Prefecture, Japan',
    'Olympic Council of Asia / Asian Sailing Federation (ASAF)',
    false, false, 'https://www.aichi-nagoya2026.org',
    'ef16d8bb-9ef4-471d-b549-47229d554251', now()
  ),
  (
    '3e18a001-a020-4100-8001-000000000007',
    '20th Asian Games 2026 (iQFOiL Women)',
    '20th-asian-games-2026-iqfoil-women',
    '2026-09-26', '2026-10-03', 'iQFOiL', 'Women', 'published',
    3, NULL, 'JPN',
    'Kaiyoh Yacht Harbor, Gamagori City, Aichi Prefecture, Japan',
    'Olympic Council of Asia / Asian Sailing Federation (ASAF)',
    false, false, 'https://www.aichi-nagoya2026.org',
    'ef16d8bb-9ef4-471d-b549-47229d554251', now()
  )
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.sailors (id, name, handle, nationality, gender, sail_number, club, created_at, updated_at)
VALUES
  ('a2600001-0000-4000-8000-000000000001', 'Li Wenqi', 'li-wenqi-chn', 'CHN', 'F', '', 'N/A', now(), now()),
  ('a2600001-0000-4000-8000-000000000002', 'Rina Niijima', 'rina-niijima-jpn', 'JPN', 'F', '', 'N/A', now(), now())
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, rank, total_score, nett_score,
  gender, nationality, entry_type, verification_status,
  official_url, evidence_notes, verified_at, created_at, updated_at
) VALUES
  -- iQFOiL Men podium
  (
    'b2600001-0000-4000-8000-000000000001',
    'ccf7d778-5278-4f23-aebf-0144bbb01feb', '3e18a001-a020-4100-8001-000000000006',
    1, NULL, NULL, 'M', 'CHN', 'individual', 'pending_review',
    'https://www.aichi-nagoya2026.org',
    'Podium-only medalist entry from published 20th Asian Games 2026 summaries. Official final results PDF unavailable at import; full fleet and race scores deferred pending official PDF.',
    NULL, now(), now()
  ),
  (
    'b2600001-0000-4000-8000-000000000002',
    '4cc8b986-413f-4f70-96ad-1a5da3166db1', '3e18a001-a020-4100-8001-000000000006',
    2, NULL, NULL, 'M', 'KOR', 'individual', 'pending_review',
    'https://www.aichi-nagoya2026.org',
    'Podium-only medalist entry from published 20th Asian Games 2026 summaries. Official final results PDF unavailable at import; full fleet and race scores deferred pending official PDF.',
    NULL, now(), now()
  ),
  (
    'b2600001-0000-4000-8000-000000000003',
    'd1f44ac8-a2c8-4ef8-bb61-67eeed95251e', '3e18a001-a020-4100-8001-000000000006',
    3, NULL, NULL, 'M', 'THA', 'individual', 'pending_review',
    'https://www.aichi-nagoya2026.org',
    'Podium-only medalist entry from published 20th Asian Games 2026 summaries. Official final results PDF unavailable at import; full fleet and race scores deferred pending official PDF.',
    NULL, now(), now()
  ),
  -- iQFOiL Women podium
  (
    'b2600001-0000-4000-8000-000000000004',
    'a2600001-0000-4000-8000-000000000001', '3e18a001-a020-4100-8001-000000000007',
    1, NULL, 9.0, 'F', 'CHN', 'individual', 'pending_review',
    'https://www.aichi-nagoya2026.org',
    'Podium-only medalist entry from published 20th Asian Games 2026 summaries (9 net points). Official final results PDF unavailable at import; full fleet and race scores deferred pending official PDF.',
    NULL, now(), now()
  ),
  (
    'b2600001-0000-4000-8000-000000000005',
    '85b27d22-63dd-4d37-a8a5-d5284edf08b2', '3e18a001-a020-4100-8001-000000000007',
    2, NULL, 17.0, 'F', 'HKG', 'individual', 'pending_review',
    'https://www.aichi-nagoya2026.org',
    'Podium-only medalist entry from published 20th Asian Games 2026 summaries (17 net points). Official final results PDF unavailable at import; full fleet and race scores deferred pending official PDF.',
    NULL, now(), now()
  ),
  (
    'b2600001-0000-4000-8000-000000000006',
    'a2600001-0000-4000-8000-000000000002', '3e18a001-a020-4100-8001-000000000007',
    3, NULL, 28.0, 'F', 'JPN', 'individual', 'pending_review',
    'https://www.aichi-nagoya2026.org',
    'Podium-only medalist entry from published 20th Asian Games 2026 summaries (28 net points). Official final results PDF unavailable at import; full fleet and race scores deferred pending official PDF.',
    NULL, now(), now()
  )
ON CONFLICT (id) DO NOTHING;

-- ============================================================================
-- 4b. Publish Qingdao International Optimist Training Camp & Regatta 2025
-- ============================================================================

UPDATE public.regattas
SET status = 'published',
    reviewed_at = COALESCE(reviewed_at, now()),
    updated_at = now()
WHERE id = '08462129-1bb5-4eff-8904-ae9b7d789ded'
  AND status IS DISTINCT FROM 'published';

COMMIT;

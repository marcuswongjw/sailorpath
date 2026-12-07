-- Daily audit 2026-12-06:
--   1. Fix Yong-Fen Yang misgendering (M -> F) corroborated by 115th President's Cup ILCA 4 Girls & 6th ILCA Asian Open ILCA4 Youth U18 Girls
--   2. Register 49th Singapore ILCA Open 2026 monitor, update RFBYC ICR 2026 & Youth Thailand 2026 monitor URLs, and patch Pulau Ujong iQFOiL expired S3 URL
--   3. Merge 3 user-approved duplicate sailor pairs:
--        - Seb Behrens -> Sebastian Behrens
--        - Ethan H. W. Chia -> Ethan Chia Han Wei
--        - Lauren Lim -> Lauren Lim Xiu Qing (SAFYC & Changi Sailing Club)

BEGIN;

-- ============================================================================
-- 1. Verified Demographic Correction
-- ============================================================================

-- Yong-Fen Yang (楊詠雰, 6e1c5516-938f-44fa-9898-f997676aa998): gender M -> F
UPDATE public.sailors
SET gender = 'F',
    updated_at = now()
WHERE id = '6e1c5516-938f-44fa-9898-f997676aa998'::uuid
  AND gender IS DISTINCT FROM 'F';

UPDATE public.regatta_results
SET gender = 'F',
    updated_at = now()
WHERE sailor_id = '6e1c5516-938f-44fa-9898-f997676aa998'::uuid
  AND (gender IS NULL OR gender = '' OR gender = 'M');

-- ============================================================================
-- 2. Result Import Monitor Maintenance & Stable Official Results URLs
-- ============================================================================

-- 2a. Register 49th Singapore ILCA Open 2026 in result_import_monitors and set nor_url
UPDATE public.regatta_events
SET nor_url = COALESCE(nor_url, 'https://www.racingrulesofsailing.org/documents/16122/event'),
    updated_at = now()
WHERE id = '3a470db7-6397-4178-a69a-0055d168e032'::uuid;

INSERT INTO public.result_import_monitors (event_id, event_url, enabled)
VALUES (
  '3a470db7-6397-4178-a69a-0055d168e032'::uuid,
  'https://www.racingrulesofsailing.org/documents/16122/event',
  true
)
ON CONFLICT (event_id) DO UPDATE
SET event_url = EXCLUDED.event_url,
    enabled = true;

-- 2b. Update 2026 International Classes Regatta (RFBYC) monitor to accessible Sportspage progressive results URL
UPDATE public.result_import_monitors
SET event_url = 'https://www.sportspage.com.au/yacht_clubs/rfbyc/ICR/progresultspage.htm'
WHERE event_id = 'b723f9c3-b6c8-416e-a0d2-73717fae9748'::uuid;

-- 2c. Update Youth Thailand National Sailing Championship 2026 monitor to official RRS 15865/event & mark reviewed
UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/15865/event',
    enabled = true,
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'RRS 15865/event links to final sailingtech.in.th Optimist (58) and ILCA 4 (10) sheets; both already imported.'
    )
WHERE event_id = '2e9c6526-9c89-4d84-bca6-2aa57d87c542'::uuid;

-- 2d. Patch remaining expired S3 presigned URL on Pulau Ujong Regatta 2026 (iQFOiL)
UPDATE public.regattas
SET official_results_url = 'https://www.racingrulesofsailing.org/documents/176520',
    updated_at = now()
WHERE id = '87cf620e-9d66-4fe6-a35a-17acbe55749c'::uuid
  AND official_results_url LIKE 'https://s3.amazonaws.com/rrs.prod/%';

-- ============================================================================
-- 3. User-Approved Sailor Merges
-- ============================================================================

-- 3a. Seb Behrens (a61f4921-0e88-5cf6-9845-23978d89209f) -> Sebastian Behrens (9aa94500-7b7a-dae6-54e6-70d409e0f2fe)
UPDATE public.regatta_results
SET sailor_id = '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid,
    updated_at = now()
WHERE sailor_id = 'a61f4921-0e88-5cf6-9845-23978d89209f'::uuid;

UPDATE public.regatta_result_participants
SET sailor_id = '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid,
    updated_at = now()
WHERE sailor_id = 'a61f4921-0e88-5cf6-9845-23978d89209f'::uuid;

UPDATE public.sailors
SET club = CASE WHEN club IS NULL OR club IN ('', 'N/A') THEN 'RQYS' ELSE club END,
    updated_at = now()
WHERE id = '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid;

INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
SELECT gen_random_uuid(), '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid, 'Seb Behrens', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.sailor_aliases
  WHERE sailor_id = '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid
    AND lower(alias_name) = lower('Seb Behrens')
);

DELETE FROM public.sailors WHERE id = 'a61f4921-0e88-5cf6-9845-23978d89209f'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.merge', 'sailor', '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid, 'Sebastian Behrens',
  'Merged Seb Behrens (a61f4921-0e88-5cf6-9845-23978d89209f) into Sebastian Behrens (9aa94500-7b7a-dae6-54e6-70d409e0f2fe) per user confirmation.',
  jsonb_build_object('merged_from', 'a61f4921-0e88-5cf6-9845-23978d89209f', 'merged_into', '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'),
  'daily_audit_20261206', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.merge' AND entity_id = '9aa94500-7b7a-dae6-54e6-70d409e0f2fe'::uuid AND source = 'daily_audit_20261206'
);

-- 3b. Ethan H. W. Chia (98bf4886-08bd-5a83-852b-fa1284790731) -> Ethan Chia Han Wei (156283b1-fac6-48ba-a530-bd5a78d77114)
UPDATE public.regatta_results
SET sailor_id = '156283b1-fac6-48ba-a530-bd5a78d77114'::uuid,
    updated_at = now()
WHERE sailor_id = '98bf4886-08bd-5a83-852b-fa1284790731'::uuid;

UPDATE public.regatta_result_participants
SET sailor_id = '156283b1-fac6-48ba-a530-bd5a78d77114'::uuid,
    updated_at = now()
WHERE sailor_id = '98bf4886-08bd-5a83-852b-fa1284790731'::uuid;

INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
SELECT gen_random_uuid(), '156283b1-fac6-48ba-a530-bd5a78d77114'::uuid, 'Ethan H. W. Chia', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.sailor_aliases
  WHERE sailor_id = '156283b1-fac6-48ba-a530-bd5a78d77114'::uuid
    AND lower(alias_name) = lower('Ethan H. W. Chia')
);

DELETE FROM public.sailors WHERE id = '98bf4886-08bd-5a83-852b-fa1284790731'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.merge', 'sailor', '156283b1-fac6-48ba-a530-bd5a78d77114'::uuid, 'Ethan Chia Han Wei',
  'Merged Ethan H. W. Chia (98bf4886-08bd-5a83-852b-fa1284790731) into Ethan Chia Han Wei (156283b1-fac6-48ba-a530-bd5a78d77114) per user confirmation.',
  jsonb_build_object('merged_from', '98bf4886-08bd-5a83-852b-fa1284790731', 'merged_into', '156283b1-fac6-48ba-a530-bd5a78d77114'),
  'daily_audit_20261206', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.merge' AND entity_id = '156283b1-fac6-48ba-a530-bd5a78d77114'::uuid AND source = 'daily_audit_20261206'
);

-- 3c. Lauren Lim (96ee16c3-fbca-4a89-858d-80d73cf078c6) -> Lauren Lim Xiu Qing (5fef1999-39e8-57bd-9e60-a8a9de0eead2)
UPDATE public.regatta_results
SET sailor_id = '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid,
    updated_at = now()
WHERE sailor_id = '96ee16c3-fbca-4a89-858d-80d73cf078c6'::uuid;

UPDATE public.regatta_result_participants
SET sailor_id = '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid,
    updated_at = now()
WHERE sailor_id = '96ee16c3-fbca-4a89-858d-80d73cf078c6'::uuid;

UPDATE public.sailors
SET club = 'SAF Yacht Club / Changi Sailing Club',
    sail_number_ilca4 = '216431',
    ilca4_national_list = true,
    school = COALESCE(NULLIF(school, ''), 'WHITLEY SECONDARY SCHOOL'),
    updated_at = now()
WHERE id = '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid;

DELETE FROM public.sailor_aliases
WHERE sailor_id = '96ee16c3-fbca-4a89-858d-80d73cf078c6'::uuid;

INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
SELECT gen_random_uuid(), '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid, 'Lauren Lim', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.sailor_aliases
  WHERE sailor_id = '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid
    AND lower(alias_name) = lower('Lauren Lim')
);

DELETE FROM public.sailors WHERE id = '96ee16c3-fbca-4a89-858d-80d73cf078c6'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.merge', 'sailor', '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid, 'Lauren Lim Xiu Qing',
  'Merged Lauren Lim (96ee16c3-fbca-4a89-858d-80d73cf078c6) into Lauren Lim Xiu Qing (5fef1999-39e8-57bd-9e60-a8a9de0eead2) per user confirmation (member of both SAFYC and Changi Sailing Club; supersedes prior keep_separate entry 1a2becbf-0fa9-40fd-b26b-2511552c0df5).',
  jsonb_build_object(
    'merged_from', '96ee16c3-fbca-4a89-858d-80d73cf078c6',
    'merged_into', '5fef1999-39e8-57bd-9e60-a8a9de0eead2',
    'superseded_keep_separate', '1a2becbf-0fa9-40fd-b26b-2511552c0df5'
  ),
  'daily_audit_20261206', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.merge' AND entity_id = '5fef1999-39e8-57bd-9e60-a8a9de0eead2'::uuid AND source = 'daily_audit_20261206'
);

-- ============================================================================
-- 4. Daily Audit Remediation Summary Log
-- ============================================================================

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'daily_audit.remediation', 'regatta_event', '3a470db7-6397-4178-a69a-0055d168e032'::uuid, 'Daily Audit Remediation — 2026-12-06',
  'Corrected Yong-Fen Yang gender (M->F), registered 49th SG ILCA Open monitor, updated RFBYC ICR & Youth Thailand monitors, patched Pulau Ujong iQFOiL URL, and merged Seb Behrens, Ethan H. W. Chia, and Lauren Lim.',
  jsonb_build_object(
    'enriched_sailors', jsonb_build_array('6e1c5516-938f-44fa-9898-f997676aa998'),
    'merged_sailors', jsonb_build_array('a61f4921-0e88-5cf6-9845-23978d89209f', '98bf4886-08bd-5a83-852b-fa1284790731', '96ee16c3-fbca-4a89-858d-80d73cf078c6'),
    'monitors_updated', jsonb_build_array('3a470db7-6397-4178-a69a-0055d168e032', 'b723f9c3-b6c8-416e-a0d2-73717fae9748', '2e9c6526-9c89-4d84-bca6-2aa57d87c542')
  ),
  'daily_audit_20261206', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE action = 'daily_audit.remediation' AND source = 'daily_audit_20261206'
);

COMMIT;

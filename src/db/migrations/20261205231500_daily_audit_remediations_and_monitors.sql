-- Daily audit 2026-12-05:
--   1. Verified demographic enrichments & name normalization (Ariel Li -> Ariel Li Jiayin, Sophie Brazier)
--   2. Delete 2 zero-reference orphaned duplicate shells from 2026-12-04
--   3. Hygiene fixes (Aislyn Flynn sail_number PDF artifact, Féline VAN EDE placeholder club)
--   4. Update result_import_monitors & replace expired Pulau Ujong S3 presigned URLs

BEGIN;

-- ============================================================================
-- 1. Verified Demographic Enrichments & Name Update
-- ============================================================================

-- 1a. Ariel Li -> Ariel Li Jiayin (4912218b-e98e-4161-a8b3-8e93dc501612), gender = F
--     Corroborated via 6th ILCA Asian & Open Championships 2026 official entry list (Jiayin Li, HKG209947, ILCA4 Youth U18 Girls) and HHYC/HKSF records.
UPDATE public.sailors
SET name = 'Ariel Li Jiayin',
    gender = 'F',
    updated_at = now()
WHERE id = '4912218b-e98e-4161-a8b3-8e93dc501612'::uuid;

UPDATE public.regatta_results
SET gender = 'F',
    updated_at = now()
WHERE sailor_id = '4912218b-e98e-4161-a8b3-8e93dc501612'::uuid
  AND (gender IS NULL OR gender = '');

INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
SELECT gen_random_uuid(), '4912218b-e98e-4161-a8b3-8e93dc501612'::uuid, v.alias_name, now()
FROM (VALUES ('Ariel Li'), ('Jiayin Li')) AS v(alias_name)
WHERE NOT EXISTS (
  SELECT 1 FROM public.sailor_aliases sa
  WHERE sa.sailor_id = '4912218b-e98e-4161-a8b3-8e93dc501612'::uuid
    AND lower(sa.alias_name) = lower(v.alias_name)
);

-- 1b. Sophie Brazier (a40240ca-39bb-5fa6-b5ff-f798ed556877), gender = F
--     Corroborated via Australian Sailing, AOC Youth Olympic selection, and Fremantle Sailing Club (1st Junior Girl iQFOiL).
UPDATE public.sailors
SET gender = 'F',
    updated_at = now()
WHERE id = 'a40240ca-39bb-5fa6-b5ff-f798ed556877'::uuid
  AND (gender IS NULL OR gender = '');

UPDATE public.regatta_results
SET gender = 'F',
    updated_at = now()
WHERE sailor_id = 'a40240ca-39bb-5fa6-b5ff-f798ed556877'::uuid
  AND (gender IS NULL OR gender = '');

-- ============================================================================
-- 2. Delete Zero-Reference Orphaned Duplicate Shells from 2026-12-04
-- ============================================================================

DELETE FROM public.sailors s
WHERE s.id IN (
  '1c8df48c-96f7-50cb-a0a2-41ba005bb4ce'::uuid, -- Titouan CHRISTODOULOU LE GAC (merged into d7286bf7-53f8-519c-b5ce-6032e0d33f11)
  '688d9e84-e79f-5588-8d8e-d3d3a0d0f384'::uuid  -- Zelie GOUSSARD (merged into b7b1bcf6-76ad-5531-9327-97eb41a23b38)
)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa WHERE sa.sailor_id = s.id);

-- ============================================================================
-- 3. Data Hygiene Fixes
-- ============================================================================

UPDATE public.sailors
SET sail_number = 'USA1',
    updated_at = now()
WHERE id = '1f65a7e5-91ec-5edf-bf19-33daa143e16e'::uuid
  AND sail_number = 'US(cid:0)A1';

UPDATE public.sailors
SET club = 'N/A',
    updated_at = now()
WHERE id = '27616028-db7b-5b81-a9e2-ebd6e119b074'::uuid
  AND club = '.';

-- ============================================================================
-- 4. Result Import Monitor Maintenance & Pulau Ujong Stable Document URL
-- ============================================================================

UPDATE public.result_import_monitors
SET event_url = 'https://results.rqys.com.au/RQRegatta/SailBrisbane2026/'
WHERE event_id = '81a75209-7714-4f88-b5a2-51e0b5565f93'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Confirmed 5 PDFs on pdscbowen.org.au/events are NOR/NTC/SI; all 3 Optimist sheets (29 rows, 174 race scores) already imported and reconciled.'
    )
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid;

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/13749/event',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Official final PDF (documents/217030, 90 entries, 4 races) imported and reconciled.'
    )
WHERE event_id = 'b64dc3db-0caa-4555-8ec2-1f216344cb88'::uuid;

UPDATE public.result_import_monitors
SET event_url = 'https://sailingresults.net/?ID=82331',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'All 9 canonical sheets (251 rows, 2065 race scores) imported and verified against SailingResults.net/?ID=82331.'
    )
WHERE event_id = 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'All sheets already imported and verified.'
    )
WHERE event_id IN (
  '8f4204d1-c12e-5f93-9c88-e87f3b890a21'::uuid, -- 2026 All Japan ILCA
  'f30715c5-c80c-433a-a6e2-6f7b61e5ed2b'::uuid, -- 2026 WAIODA
  '52e16c9b-ea1a-5698-a3fa-2ba518e1bb6f'::uuid, -- 2026 Chesva R.O.C.
  '058ec35f-c7f7-4677-bd76-39ec738332c6'::uuid  -- Pulau Ujong Regatta 2026
);

UPDATE public.regattas
SET official_results_url = 'https://www.racingrulesofsailing.org/documents/176520',
    updated_at = now()
WHERE slug IN ('pulau-ujong-2026-29er', 'pulau-ujong-2026-techno293')
  AND official_results_url LIKE 'https://s3.amazonaws.com/rrs.prod/%';

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'daily_audit.remediation', 'regatta_event', 'b723f9c3-b6c8-416e-a0d2-73717fae9748'::uuid, 'Daily Audit Remediation — 2026-12-05',
  'Renamed Ariel Li to Ariel Li Jiayin (gender F + aliases), enriched Sophie Brazier (gender F), deleted 2 orphaned duplicate shells, cleaned Aislyn Flynn sail_number & Féline VAN EDE club, updated 8 monitors and Pulau Ujong stable URLs.',
  jsonb_build_object(
    'enriched_sailors', jsonb_build_array('4912218b-e98e-4161-a8b3-8e93dc501612', 'a40240ca-39bb-5fa6-b5ff-f798ed556877'),
    'deleted_orphans', jsonb_build_array('1c8df48c-96f7-50cb-a0a2-41ba005bb4ce', '688d9e84-e79f-5588-8d8e-d3d3a0d0f384'),
    'hygiene_fixes', jsonb_build_array('1f65a7e5-91ec-5edf-bf19-33daa143e16e', '27616028-db7b-5b81-a9e2-ebd6e119b074')
  ),
  'daily_audit_20261205', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE action = 'daily_audit.remediation' AND source = 'daily_audit_20261205'
);

COMMIT;

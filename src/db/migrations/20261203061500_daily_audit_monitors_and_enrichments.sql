-- Daily audit 2026-12-03:
--   1. Update result_import_monitors URLs & reviewed statuses
--   2. Enrich Yi San Huang club (RVYC) from ILCA District Championships 2026 Result Final.pdf
--   3. Backfill regatta_results.birth_year on ILCA District Championships 2026 (68 rows) from Result Final.pdf / sailors.dob

BEGIN;

-- ============================================================================
-- 1. Monitor URL & Status Updates
-- ============================================================================

UPDATE public.result_import_monitors
SET event_url = 'https://sailingresults.net/?ID=82331'
WHERE event_id = 'eb59a6be-7bba-4623-857d-7f81a66f7075';

UPDATE public.result_import_monitors
SET event_url = 'https://www.pdscbowen.org.au/events'
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117';

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/215450',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Result Final.pdf (printed 11/8/26, 2:45 PM) visually verified against all 70 imported rows; 0 score/rank/penalty discrepancies.'
    )
WHERE event_id = 'd205b6c5-2728-572a-8726-8d78e4afdb2b';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Result OP Final Day.pdf (sha256 f5859b58faa3...) and Result Final ILCA (sha256 12f62b712f5b...) unchanged since 2026-11-02; already imported.'
    )
WHERE event_id = '4e02379f-9d68-45e3-9a09-de0ff3aa4702';

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/214566',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Updated monitor URL from oversized NOR (documents/214338) to official results document (documents/214566); Boys (33) and Girls (12) already imported.'
    )
WHERE event_id = 'a9c9af76-240d-4a4b-950b-de5ea77dc495';

-- ============================================================================
-- 2. Verified Demographic Enrichments (ILCA District Championships 2026)
-- ============================================================================

UPDATE public.sailors
SET club = 'RVYC',
    updated_at = now()
WHERE id = '2bb09661-11b7-5714-a6b2-a495ed6f517f'
  AND (club IS NULL OR club IN ('', 'N/A'));

UPDATE public.regatta_results rr
SET birth_year = EXTRACT(YEAR FROM s.dob)::int,
    updated_at = now()
FROM public.regattas r, public.sailors s
WHERE rr.regatta_id = r.id
  AND s.id = rr.sailor_id
  AND r.event_id = 'd205b6c5-2728-572a-8726-8d78e4afdb2b'
  AND rr.birth_year IS NULL
  AND s.dob IS NOT NULL;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT
  'daily_audit.monitors_and_enrichments',
  'regatta_event',
  'd205b6c5-2728-572a-8726-8d78e4afdb2b'::uuid,
  'ILCA District Championships 2026 & Monitor Maintenance',
  'Updated 5 monitor URLs/statuses, enriched Yi San Huang club -> RVYC, and backfilled regatta_results.birth_year on ILCA District 2026.',
  jsonb_build_object(
    'monitors_updated', jsonb_build_array('eb59a6be-7bba-4623-857d-7f81a66f7075', 'd6ca9788-e07e-4c68-8884-399c19a8e117', 'd205b6c5-2728-572a-8726-8d78e4afdb2b', '4e02379f-9d68-45e3-9a09-de0ff3aa4702', 'a9c9af76-240d-4a4b-950b-de5ea77dc495'),
    'club_enriched_sailor_id', '2bb09661-11b7-5714-a6b2-a495ed6f517f',
    'birth_year_backfill_event_id', 'd205b6c5-2728-572a-8726-8d78e4afdb2b'
  ),
  'daily_audit_20261203',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.monitors_and_enrichments' AND source = 'daily_audit_20261203'
);

COMMIT;

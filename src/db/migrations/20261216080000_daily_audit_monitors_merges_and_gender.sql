-- Daily Audit 2026-12-15 / 2026-12-16 (User Approved):
--   1. Mark result_import_monitors reviewed for 2026 QIODA Queensland Optimist State Championships & 38th Phuket King's Cup Regatta 2026
--   2. Merge 7 verified duplicate sailor profiles (6 PKCR/Thai/RUS + 1 SGP Ilyhsa Wong Manjie -> Ilysha Wong) with sailor_aliases & cleanup
--   3. Correct Kusalin Rordboonruang gender from F to M

BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '90s';

-- ============================================================================
-- 1. Result Import Monitor Reviews
-- ============================================================================

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Confirmed all 5 PDF sha256 hashes on pdscbowen.org.au/events unchanged since 2026-12-12; all 3 QIODA 2026 sheets published.'
    )
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'note', 'Confirmed live sailingtech.in.th Optimist (59x10, 15217/18041), ILCA 4 (17x10, 1321/1537), and 420 (5x10, 133/152) totals match 2026-12-13 import. ilca67 remains provisional PY.'
    )
WHERE event_id = '4d31e21c-4667-4ed8-b88e-b96f1d58f114'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

-- ============================================================================
-- 2. Verified Duplicate Sailor Merges (7 merges into 6 canonical profiles)
-- ============================================================================

DO $$
DECLARE
  v_pair record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      ('fe165794-bfcc-5720-b55b-facbd5259ccf'::uuid, '73123936-1c40-5eb2-87bc-938caf295d0a'::uuid, 'Monica Kochetovskaya', 'Monika Kochetovskaia', 'Same athlete (sail 13, YOB 2012, F; RUS/AIN transliteration).'),
      ('967a2a35-2cb0-5b84-b080-819b3ded317f'::uuid, '0acc5235-e699-4c56-8840-72055623ca63'::uuid, 'Kittithach Thongthiam', 'Kittithach Thongthiem', 'Same THA athlete (YRAT, sail 1484, YOB 2014, M; spelling variant).'),
      ('5e346a13-f156-5c64-8944-a44980be12a1'::uuid, '965facf1-7eb4-4987-9a6b-ea92fc47df6b'::uuid, 'Teejutha Thongthiam', 'Teejutha Thongthiem', 'Same THA athlete (YRAT, sail 1495, YOB 2015, M; spelling variant).'),
      ('57c220db-9d22-51a7-a487-22b630f5e369'::uuid, 'd4015062-9510-5ecf-ae0e-030581922658'::uuid, 'Kongkidakon Phutphithak', 'Kongkidakorn Phutphithak', 'Same THA athlete (RNSC, YOB 2016, M; spelling variant).'),
      ('624ea0d2-ebb5-5104-b5b0-6d4a8d832eb1'::uuid, '70a6f3e4-0d5d-50f5-9ffe-54de3fe9811a'::uuid, 'Peeraphat Yapolha', 'Peerapat Yaponha', 'Same THA athlete (YRAT, ILCA 4 sail 222685, YOB 2012, M; spelling variant).'),
      ('4325a4f4-856e-490e-b936-afffc0b2c0bc'::uuid, '70a6f3e4-0d5d-50f5-9ffe-54de3fe9811a'::uuid, 'PEERAPUT YAPONHA', 'Peerapat Yaponha', 'Same THA athlete (Optimist sail THA 1593, M; spelling variant).'),
      ('9209f0f0-7b7a-4fc7-8cd7-d2164fa98551'::uuid, '5939f7ea-2fde-4334-bd48-c4a247ba45b5'::uuid, 'Ilyhsa Wong Manjie', 'Ilysha Wong', 'Same SGP athlete (Constant Wind, sail 2053, 22nd SAFYC Silver 2026).')
    ) AS t(old_id, new_id, old_name, new_name, reason)
  LOOP
    IF EXISTS (SELECT 1 FROM public.sailors WHERE id = v_pair.old_id)
       AND EXISTS (SELECT 1 FROM public.sailors WHERE id = v_pair.new_id) THEN

      UPDATE public.regatta_results
      SET sailor_id = v_pair.new_id, updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      UPDATE public.regatta_result_participants
      SET sailor_id = v_pair.new_id, updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      UPDATE public.sailor_claims
      SET sailor_id = v_pair.new_id, updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      -- Carry over any existing aliases from old_id without duplicating
      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, sa.alias_name, v_now
      FROM public.sailor_aliases sa
      WHERE sa.sailor_id = v_pair.old_id
        AND NOT EXISTS (
          SELECT 1 FROM public.sailor_aliases ex
          WHERE ex.sailor_id = v_pair.new_id
            AND lower(ex.alias_name) = lower(sa.alias_name)
        );

      -- Add old canonical name as alias on new_id
      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, v_pair.old_name, v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.sailor_aliases ex
        WHERE ex.sailor_id = v_pair.new_id
          AND lower(ex.alias_name) = lower(v_pair.old_name)
      );

      DELETE FROM public.sailor_aliases WHERE sailor_id = v_pair.old_id;

      DELETE FROM public.sailors
      WHERE id = v_pair.old_id
        AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = v_pair.old_id)
        AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = v_pair.old_id)
        AND NOT EXISTS (SELECT 1 FROM public.sailor_claims sc WHERE sc.sailor_id = v_pair.old_id);

      INSERT INTO public.admin_change_log (
        action, entity_type, entity_id, entity_label, summary, details, source, created_at
      )
      SELECT
        'sailors.duplicates.merge', 'sailor', v_pair.new_id, v_pair.new_name,
        format('Merged %s (%s) into %s (%s). %s', v_pair.old_name, v_pair.old_id, v_pair.new_name, v_pair.new_id, v_pair.reason),
        jsonb_build_object('merged_from', v_pair.old_id, 'merged_into', v_pair.new_id, 'alias_added', v_pair.old_name),
        'daily_audit_20261215', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.duplicates.merge'
          AND entity_id = v_pair.new_id
          AND details->>'merged_from' = v_pair.old_id::text
          AND source = 'daily_audit_20261215'
      );
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- 3. Verified Gender Correction: Kusalin Rordboonruang -> M
-- ============================================================================

UPDATE public.sailors
SET gender = 'M', updated_at = now()
WHERE id = '10ea412e-5b0c-5fee-baf0-f558e2c04084'::uuid
  AND gender IS DISTINCT FROM 'M';

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'sailors.demographics_enrichment',
  'sailor',
  '10ea412e-5b0c-5fee-baf0-f558e2c04084'::uuid,
  'Kusalin Rordboonruang',
  'Corrected gender from F to M (user confirmed; matches 5/6 official regatta sheets including PKCR 2026 ILCA 4).',
  jsonb_build_object('previous_gender', 'F', 'gender', 'M'),
  'daily_audit_20261215',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.demographics_enrichment'
    AND entity_id = '10ea412e-5b0c-5fee-baf0-f558e2c04084'::uuid
    AND source = 'daily_audit_20261215'
);

-- ============================================================================
-- 4. Summary Audit Log Entry
-- ============================================================================

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'daily_audit.remediation',
  'regatta_event',
  '00000000-0000-0000-0000-000000000000'::uuid,
  'Daily Audit Remediation — 2026-12-15',
  'Marked 2 monitors reviewed (QIODA 2026, PKCR 2026), merged 7 duplicate sailor profiles, and corrected Kusalin Rordboonruang gender to M.',
  jsonb_build_object(
    'monitors_reviewed', 2,
    'duplicates_merged', 7,
    'gender_corrections', 1
  ),
  'daily_audit_20261215',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.remediation'
    AND source = 'daily_audit_20261215'
);

COMMIT;

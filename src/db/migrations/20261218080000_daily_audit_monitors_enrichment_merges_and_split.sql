-- Daily Audit 2026-12-17 / 2026-12-18 (User Approved Items 1-4):
--   1. Mark result_import_monitors reviewed for 49th Singapore ILCA Open 2026 & 18th Eastern Seaboard Regatta 2026
--   2. Enrich Philippa WILTSHIRE club = 'Glendowie BC / Tauranga YPBC' (verified on Torbay Course C Sailwave HTML)
--   3. Merge 5 verified duplicate sailor pairs (including AOI index consolidation for Wichayaporn Saksriklom & club carryover for Maria Viktoria Waltersdorfer) and register 5 keep_separate sibling pairs
--   4. Split FIJ Paul Haynes (208546, Cakaudrove Savusavu Sailing Club) sail-melbourne-2026-ilca-6 result from AUS Paul HAYNES (SYC, 602) and register keep_separate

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
      'note', 'Visually verified all pages of RRS 218164 (ILCA 4, 42x6, sha256 5ccb8e3f...), RRS 218163 (ILCA 6, 13x7, sha256 2952de2f...), and RRS 218167 (Prize Winners). PDFs unchanged since 2026-12-07 (S3 presigned URL rotation).'
    )
WHERE event_id = '3a470db7-6397-4178-a69a-0055d168e032'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Confirmed PDF sha256 hashes (f5859b58... and 12f62b71...) unchanged since 2026-11-03 (S3 presigned URL rotation); all 4 sheets published.'
    )
WHERE event_id = '4e02379f-9d68-45e3-9a09-de0ff3aa4702'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

-- ============================================================================
-- 2. Verified Sailor Enrichment: Philippa WILTSHIRE club
-- ============================================================================

UPDATE public.sailors
SET club = 'Glendowie BC / Tauranga YPBC',
    updated_at = now()
WHERE id = '83a769c6-bcb6-4e97-acba-39e7245e0c14'::uuid
  AND COALESCE(trim(club), '') = '';

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'sailors.demographics_enrichment',
  'sailor',
  '83a769c6-bcb6-4e97-acba-39e7245e0c14'::uuid,
  'Philippa WILTSHIRE',
  'Enriched club = Glendowie BC / Tauranga YPBC from 24th Sir Peter Blake Torbay Regatta 2026 (420) official Sailwave HTML.',
  jsonb_build_object(
    'club', 'Glendowie BC / Tauranga YPBC',
    'evidence_url', 'https://www.sailwave.com/results/TorbaySC/spbr26courseC.htm'
  ),
  'daily_audit_20261217',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.demographics_enrichment'
    AND entity_id = '83a769c6-bcb6-4e97-acba-39e7245e0c14'::uuid
    AND source = 'daily_audit_20261217'
);

-- ============================================================================
-- 3A. Verified Duplicate Sailor Merges (5 pairs)
-- ============================================================================

-- Consolidate Asian Optimist Index duplicate for Wichay Yaporn -> Wichayaporn Saksriklom
UPDATE public.asian_optimist_index_results
SET index_sailor_id = 'ef8bffca-5de1-43c9-922d-9cab9386c9da'::uuid,
    updated_at = now()
WHERE index_sailor_id = 'af5f6830-741f-4b6e-bf56-2a16bea6c8b3'::uuid;

DELETE FROM public.asian_optimist_index_sailors
WHERE id = 'af5f6830-741f-4b6e-bf56-2a16bea6c8b3'::uuid
  AND NOT EXISTS (
    SELECT 1 FROM public.asian_optimist_index_results r
    WHERE r.index_sailor_id = 'af5f6830-741f-4b6e-bf56-2a16bea6c8b3'::uuid
  );

-- Carry over verified club 'Yachtclub Hard' onto canonical Maria Viktoria Waltersdorfer
UPDATE public.sailors
SET club = 'Yachtclub Hard',
    updated_at = now()
WHERE id = '6f26cf28-740c-5515-8e04-7a01b1d0e099'::uuid
  AND COALESCE(club, '') IN ('', 'Imported official result', 'N/A');

DO $$
DECLARE
  v_pair record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      ('e407f1e2-e7bb-49ec-aef0-dcdc3ad293ce'::uuid, '988b923b-6960-4d5e-be75-d53c32295492'::uuid, 'Wichay Yaporn', 'Wichayaporn Saksriklom', 'Same THA athlete (YRAT, sail THA 1794, F; split-name transcription in Langkawi 2026).'),
      ('77d1ce1d-cca9-5aef-b37b-3193b8d1970f'::uuid, '6f26cf28-740c-5515-8e04-7a01b1d0e099'::uuid, 'Maria Waltersdorfer', 'Maria Viktoria Waltersdorfer', 'Same AUT athlete (Yachtclub Hard, sail AUT 2091, F; middle-name variant from Trofeo Torboli 2026).'),
      ('c3f4b6cd-0bac-5013-818e-20d3215898fa'::uuid, '347488c5-18ea-5414-9f73-ed83525d4b94'::uuid, 'Raphael Nikolaou', 'Rafael Nicolaou', 'Same CYP athlete (sail CYP 12, M; transliteration variant from 2026 Euros).'),
      ('57c220db-9d22-51a7-a487-22b630f5e369'::uuid, 'd4015062-9510-5ecf-ae0e-030581922658'::uuid, 'Kongkidakon Phutphithak', 'Kongkidakorn Phutphithak', 'Same THA athlete (RNSC, YOB 2016, M; spelling variant from PKCR 2026).'),
      ('9209f0f0-7b7a-4fc7-8cd7-d2164fa98551'::uuid, '5939f7ea-2fde-4334-bd48-c4a247ba45b5'::uuid, 'Ilyhsa Wong Manjie', 'Ilysha Wong', 'Same SGP athlete (Constant Wind, sail 2053/2530, 22nd SAFYC Silver 2026).')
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

      UPDATE public.sailor_aliases sa
      SET sailor_id = v_pair.new_id
      WHERE sa.sailor_id = v_pair.old_id
        AND NOT EXISTS (
          SELECT 1 FROM public.sailor_aliases ex
          WHERE ex.sailor_id = v_pair.new_id
            AND lower(ex.alias_name) = lower(sa.alias_name)
        );

      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, v_pair.old_name, v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.sailor_aliases ex
        WHERE lower(ex.alias_name) = lower(v_pair.old_name)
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
        'daily_audit_20261217', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.duplicates.merge'
          AND entity_id = v_pair.new_id
          AND details->>'merged_from' = v_pair.old_id::text
          AND source = 'daily_audit_20261217'
      );
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- 4. Split Identity Collision: Paul HAYNES (FIJ 208546) vs Paul HAYNES (AUS 602)
-- ============================================================================

INSERT INTO public.sailors (
  id, name, handle, nationality, sail_number, club, created_at, updated_at
)
VALUES (
  '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085'::uuid,
  'Paul Haynes',
  'paul-haynes-fij-208546',
  'FIJ',
  '208546',
  'Cakaudrove Savusavu Sailing Club',
  now(),
  now()
)
ON CONFLICT (id) DO NOTHING;

UPDATE public.regatta_results
SET sailor_id = '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085'::uuid,
    updated_at = now()
WHERE id = '8c218e85-15f2-429e-a037-5789cbf536f1'::uuid
  AND sailor_id = 'bd14052f-485a-5120-beb1-b07d31f03642'::uuid;

UPDATE public.regatta_result_participants
SET sailor_id = '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085'::uuid,
    updated_at = now()
WHERE id = 'ea0689b9-ca6a-48c8-86ba-27957a56c2a7'::uuid
  AND sailor_id = 'bd14052f-485a-5120-beb1-b07d31f03642'::uuid;

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'sailors.split',
  'sailor',
  '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085'::uuid,
  'Paul Haynes (FIJ 208546)',
  'Split sail-melbourne-2026-ilca-6 result (FIJ, 208546, Cakaudrove Savusavu Sailing Club) off from AUS Optimist sailor Paul HAYNES (bd14052f-485a-5120-beb1-b07d31f03642, SYC, sail 602).',
  jsonb_build_object(
    'split_from', 'bd14052f-485a-5120-beb1-b07d31f03642',
    'new_sailor_id', '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085',
    'regatta_result_id', '8c218e85-15f2-429e-a037-5789cbf536f1',
    'evidence_url', 'https://sailingresults.net/sa/results/overall.aspx?ID=82331.2'
  ),
  'daily_audit_20261217',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.split'
    AND entity_id = '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085'::uuid
    AND source = 'daily_audit_20261217'
);

-- ============================================================================
-- 3B + 4B. Register 6 Keep-Separate Pairs (5 sibling/shared-sail + Paul Haynes split)
-- ============================================================================

DO $$
DECLARE
  v_ks record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_ks IN
    SELECT * FROM (VALUES
      ('1ebfc70d-f150-581f-92fd-df32debbae3e'::uuid, '2db7b7f0-d035-557c-9f76-5adb83a10664'::uuid, 'Taiyo Eda', 'Haruma Eda', 'Distinct JPN siblings at Miyazu JYC sharing family sail JPN 2767.'),
      ('a441ee16-32a6-5559-8e28-0f3f0b0abb07'::uuid, 'b1e4fd3c-5d4f-5bda-b847-848263191516'::uuid, 'Hiroshi Ou', 'Junshi Ou', 'Distinct JPN siblings at B&G Matsuyama sharing sail JPN 3102.'),
      ('51285810-d850-4496-8f2c-687b41fcd61d'::uuid, 'f275f520-5422-45ca-a384-bb7fb39de32c'::uuid, 'Jerome Puah Yang Yi', 'Xavier Puah Yang Zheng', 'Distinct SGP brothers sharing sail 2037 (Silver vs Gold fleets).'),
      ('922e1135-5c83-45cc-81cd-69c7b5a5ee65'::uuid, 'ee4ffc51-2ad1-46fd-85d1-0d100676840f'::uuid, 'Eitan Oh', 'Gabi Oh', 'Distinct SGP siblings at SAFYC sharing sail 224717 (M vs F).'),
      ('1acfd3b9-1a1e-4312-8037-0b02e57622f5'::uuid, '60f3da30-913d-4970-a8c6-cadd95c07144'::uuid, 'Anya Alessia Zahedi', 'Nadia Zahedi', 'Distinct SGP sisters at PAssion Wave sharing sail 4724 (Gold vs Silver fleets).'),
      ('bd14052f-485a-5120-beb1-b07d31f03642'::uuid, '59f0c2e6-8b7d-4e53-9f1a-6c4e2b8f2085'::uuid, 'Paul HAYNES', 'Paul Haynes', 'Distinct athletes sharing a name: AUS Optimist sailor (SYC, sail 602) vs FIJ ILCA 6 sailor (Cakaudrove Savusavu Sailing Club, sail 208546).')
    ) AS t(a_id, b_id, a_name, b_name, reason)
  LOOP
    INSERT INTO public.admin_change_log (
      action, entity_type, entity_id, entity_label, summary, details, source, created_at
    )
    SELECT
      'sailors.duplicates.keep_separate',
      'sailor',
      v_ks.a_id,
      format('%s / %s', v_ks.a_name, v_ks.b_name),
      'Confirmed these are different sailors.',
      jsonb_build_object(
        'aId', v_ks.a_id::text,
        'bId', v_ks.b_id::text,
        'aName', v_ks.a_name,
        'bName', v_ks.b_name,
        'pairKey', format('%s|%s', v_ks.a_id::text, v_ks.b_id::text),
        'reason', v_ks.reason
      ),
      'daily_audit_20261217',
      v_now
    WHERE NOT EXISTS (
      SELECT 1 FROM public.admin_change_log acl
      WHERE acl.action = 'sailors.duplicates.keep_separate'
        AND (
          (COALESCE(acl.details->>'aId', split_part(acl.details->>'pairKey','|',1)) = v_ks.a_id::text
           AND COALESCE(acl.details->>'bId', split_part(acl.details->>'pairKey','|',2)) = v_ks.b_id::text)
          OR
          (COALESCE(acl.details->>'bId', split_part(acl.details->>'pairKey','|',2)) = v_ks.a_id::text
           AND COALESCE(acl.details->>'aId', split_part(acl.details->>'pairKey','|',1)) = v_ks.b_id::text)
        )
    );
  END LOOP;
END $$;

-- ============================================================================
-- 5. Summary Audit Log Entry
-- ============================================================================

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'daily_audit.remediation',
  'regatta_event',
  '00000000-0000-0000-0000-000000000000'::uuid,
  'Daily Audit Remediation — 2026-12-17',
  'Marked 2 monitors reviewed (49th SG ILCA Open, 18th Eastern Seaboard), enriched Philippa WILTSHIRE club, merged 5 duplicate sailor pairs, split FIJ Paul Haynes (208546) from AUS Paul HAYNES (602), and registered 6 keep_separate pairs.',
  jsonb_build_object(
    'monitors_reviewed', jsonb_build_array('3a470db7-6397-4178-a69a-0055d168e032', '4e02379f-9d68-45e3-9a09-de0ff3aa4702'),
    'enriched_sailors', jsonb_build_array('83a769c6-bcb6-4e97-acba-39e7245e0c14'),
    'duplicates_merged', 5,
    'sailors_split', 1,
    'keep_separates_registered', 6
  ),
  'daily_audit_20261217',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.remediation'
    AND source = 'daily_audit_20261217'
);

COMMIT;

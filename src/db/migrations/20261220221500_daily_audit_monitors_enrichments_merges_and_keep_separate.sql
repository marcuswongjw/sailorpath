-- Daily Audit 2026-12-20 (User Approved):
--   1. Mark result_import_monitors reviewed for:
--        - Singapore ILCA Master Open Championship 2026 (ILCA 4 verified, ILCA 6 & ILCA 7 imported from RRS 217047)
--        - 49th Singapore ILCA Open 2026 (PDF hashes unchanged since 2026-12-07; S3 presigned URL rotation false positive)
--        - 24th Sir Peter Blake Torbay Regatta 2026 (8 sheets published; Yachting NZ confirmed final)
--   2. Update Joshua Dale (b6eb51a6-5190-41d7-a8c5-be1f4817428d): nationality SGP -> AUS, club N/A -> RQYS
--   3. Backfill user-authorized YYYY-01-01 dob placeholders for 18 verified regatta_results.birth_year sailors
--   4. Merge 6 approved duplicate sailor pairs cleanly and register 2 keep_separate pairs (Ethan Lee, Alessandro Caputo)

BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '90s';

-- ============================================================================
-- 1. Result Import Monitor Reviews
-- ============================================================================
UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'visually_verified_official_pdf',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Visually verified all 4 pages of official final PDF RRS 217047 (sha256 a07acd1e..., Final as of 14:41 Nov 24, 2026). Confirmed ILCA 4 (39 rows / 234 scores) matches and imported missing ILCA 6 (6 rows / 48 scores) and ILCA 7 (17 rows / 136 scores) sheets.'
    )
WHERE event_id = 'e41c3c94-a519-5500-883e-f4b8c3f26112'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'visually_verified_official_pdf',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Confirmed PDF hashes on RRS 16122 (218164: 5ccb8e3f..., 218163: 2952de2f...) unchanged since 2026-12-07; 2026-12-19 re-trigger was due solely to daily S3 presigned URL rotation.'
    )
WHERE event_id = '3a470db7-6397-4178-a69a-0055d168e032'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'All 8 published class sheets match Sailwave course files (Dec 6, 2026); confirmed final via Yachting NZ publication.'
    )
WHERE event_id = '8cc8fdb0-9109-4003-aca1-a829a071257c'::uuid;

-- ============================================================================
-- 2. Verified Profile Correction: Joshua Dale (SGP / N/A -> AUS / RQYS)
-- ============================================================================
UPDATE public.sailors
SET nationality = 'AUS',
    club = 'RQYS',
    updated_at = now()
WHERE id = 'b6eb51a6-5190-41d7-a8c5-be1f4817428d'::uuid
  AND (nationality IS DISTINCT FROM 'AUS' OR club IS DISTINCT FROM 'RQYS');

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'sailors.demographics_enrichment', 'sailor', 'b6eb51a6-5190-41d7-a8c5-be1f4817428d'::uuid, 'Joshua Dale',
  'Corrected nationality from SGP to AUS and club from N/A to RQYS (corroborated across all 7 imported regattas including 2025 Optimist Worlds NOC AUS, Sail Melbourne 2026 AUS RQYS, and Sail Brisbane 2026 AUS 226523).',
  jsonb_build_object('previous_nationality', 'SGP', 'new_nationality', 'AUS', 'previous_club', 'N/A', 'new_club', 'RQYS'),
  'daily_audit_20261220', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.demographics_enrichment'
    AND entity_id = 'b6eb51a6-5190-41d7-a8c5-be1f4817428d'::uuid
    AND source = 'daily_audit_20261220'
);

-- ============================================================================
-- 3. User-Authorized Birth-Year Backfill (YYYY-01-01) for 18 Verified Sailors
-- ============================================================================
DO $$
DECLARE
  v_row record;
  v_now timestamptz := now();
BEGIN
  FOR v_row IN
    SELECT * FROM (VALUES
      ('f197d44e-b4e8-5795-904f-564f7d3e0fcd'::uuid, 'Cyrus Kelly', 2010, 'phuket-kings-cup-2026-ilca4'),
      ('6b82474d-0f8e-56a4-8a43-02f4893c797c'::uuid, 'Filippov Simeon', 2012, 'phuket-kings-cup-2026-optimist'),
      ('14b09a5b-d777-5fd2-aa1e-9717f7069a4f'::uuid, 'Gaogato', 2013, 'phuket-kings-cup-2026-optimist'),
      ('dde9ddd6-db05-5d2f-945c-69c1c40bfefa'::uuid, 'Haruka Takahashi', 2016, 'phuket-kings-cup-2026-optimist'),
      ('cad9c640-5f64-5285-9a13-8be6b4204fe3'::uuid, 'Junxuan Pan', 2010, 'phuket-kings-cup-2026-ilca4'),
      ('2c632e1d-c35a-55b3-b30e-fdc04d8824b1'::uuid, 'Maximilian Hultin', 2015, 'phuket-kings-cup-2026-optimist'),
      ('9422e049-f10d-55f5-99a0-692c9c884eb4'::uuid, 'Nannaphatson Phetrak', 2016, 'phuket-kings-cup-2026-optimist'),
      ('acd5c1cb-51b8-57da-95e3-ee28fdf55e63'::uuid, 'Natthasiri Kitkkong', 2014, 'phuket-kings-cup-2026-optimist'),
      ('25aed28b-f14a-55e2-87ab-b19545dfc07f'::uuid, 'Parkpoom Sae-uy', 2015, 'phuket-kings-cup-2026-optimist'),
      ('338585e4-29bf-5c4d-bdb1-f12b72d08877'::uuid, 'Sombun Thawibunrungreueng', 2012, 'phuket-kings-cup-2026-optimist'),
      ('db6fab2e-40dd-569e-a371-d12d94c4a4a6'::uuid, 'Song Boan', 2013, 'phuket-kings-cup-2026-optimist'),
      ('5f402268-8adc-4605-bc2b-40a51ade384c'::uuid, 'Tanyatip Limmaneerak', 2011, 'phuket-kings-cup-2026-ilca4'),
      ('46e1b468-d253-5159-a464-9db190c99d39'::uuid, 'Tristan Hultin', 2018, 'phuket-kings-cup-2026-optimist'),
      ('3196500b-b870-5da7-9d97-d1798b17efb2'::uuid, 'Xiaohejia Song', 2016, 'phuket-kings-cup-2026-optimist'),
      ('3b42617b-f6d5-5646-9cd2-72efedf4a383'::uuid, 'Yada Hasap', 2002, 'phuket-kings-cup-2026-420'),
      ('0d7c2775-d1e8-50ad-980f-dac783483335'::uuid, 'Zubrii Andrey', 2012, 'phuket-kings-cup-2026-optimist'),
      ('ecc6c914-13eb-4e2a-994c-4a2a5eee9b46'::uuid, 'Zachary Loader', 2012, '2026-toyota-new-zealand-optimist-national-championship-optimist-gold'),
      ('d8e1cf65-fdb5-4bf8-836f-8dfb0b5bc5bf'::uuid, 'DANYAL MARCZQUI RAHMAT BIN HARON MUZAFFAR', 2010, 'langkawi-international-regatta-perdana-2026-420-men')
    ) AS t(sailor_id, sailor_name, birth_year, source_slug)
  LOOP
    UPDATE public.sailors
    SET dob = make_date(v_row.birth_year, 1, 1),
        updated_at = v_now
    WHERE id = v_row.sailor_id
      AND dob IS NULL;

    INSERT INTO public.admin_change_log (
      action, entity_type, entity_id, entity_label, summary, details, source, created_at
    )
    SELECT
      'sailor.birth_year_backfill', 'sailor', v_row.sailor_id, v_row.sailor_name,
      'Recorded verified official birth year using a user-authorized 1 January placeholder; exact month/day unknown.',
      jsonb_build_object(
        'dob', format('%s-01-01', v_row.birth_year),
        'birthYear', v_row.birth_year,
        'previousDob', NULL,
        'datePrecision', 'year',
        'sourceRegattaSlug', v_row.source_slug,
        'placeholderAuthorizedByUser', true
      ),
      'daily_audit_20261220', v_now
    WHERE NOT EXISTS (
      SELECT 1 FROM public.admin_change_log
      WHERE action = 'sailor.birth_year_backfill'
        AND entity_id = v_row.sailor_id
        AND source = 'daily_audit_20261220'
    );
  END LOOP;
END $$;

-- ============================================================================
-- 4. Merge 6 Approved Duplicate Sailor Pairs + Preserve Canonical Attributes
-- ============================================================================
DO $$
DECLARE
  v_pair record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      ('dea7cca8-2175-5ef8-973f-dbe954f9e331'::uuid, '6f39af93-0b38-5b7c-afcf-ae506b9b077d'::uuid, 'Ellie Tapper', 'Ellie Tapper', 'NZL', NULL, 'Same athlete (sail 220004 across 2025/2026 NZL ILCA Nationals & 2026 ILCA Oceania).'),
      ('7b9369d9-bcdd-54b5-8ad1-502a32f48312'::uuid, '8a4562d2-5b8d-5bef-beb6-ec51522c896c'::uuid, 'Kiera Dimock', 'Kiera Dimock', 'NZL', NULL, 'Same athlete (sail 220005 across 2026 NZL ILCA Nationals & 2026 ILCA Oceania; NZL 226538 at Torbay 2026).'),
      ('71c5d406-0c4c-5c53-852f-da229a5771d1'::uuid, '79dc7d49-7373-44e4-9d0d-b3be10d33eca'::uuid, 'Jason Lin', 'Jason Lin', NULL, NULL, 'Same athlete (sail 210325 / USA 210325 across 2024/2025 ILCA Asian Open & 2025/2026 ILCA 4 Youth Worlds).'),
      ('27ba6862-fd01-59bf-8811-2e19acf7a506'::uuid, 'f68c873c-0a99-4be3-9fd0-be6d7981363e'::uuid, 'Nathan Soper', 'Nathan Soper', NULL, 'NZL 211111', 'Same NZL youth athlete progressing from Optimist (NZL 4801, 2024-2025) to ILCA 4 (NZL 211111, Jan 2026).'),
      ('16fb68db-ddd0-5c11-b731-6cbfd3976741'::uuid, '3ecd12a0-9c8f-42e7-adfe-1094e760c0b3'::uuid, 'Zihan Liu', 'Zihan Liu', NULL, 'HKG 213323', 'Same HKG youth athlete progressing from Optimist (HKG 161/253, 2023-2024) to ILCA 4 (HKG 213323, 2025); preserves followed_sailors.'),
      ('4b5a9e09-0d0a-5a1f-a641-60d2650d0103'::uuid, 'df417030-644a-4263-b834-5a75a2037daa'::uuid, 'Niklas Ambos', 'Niklas Ambos', 'GER', NULL, 'Same athlete (GER NRV / GESS, GERNA12 in 6th ILCA Asian 2026; sailed SUI 219816 in 2023-2024 ILCA 4 Youth Worlds).')
    ) AS t(old_id, new_id, old_name, new_name, new_nat, new_ilca4_sail, reason)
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

      UPDATE public.followed_sailors fs
      SET sailor_id = v_pair.new_id
      WHERE fs.sailor_id = v_pair.old_id
        AND NOT EXISTS (
          SELECT 1 FROM public.followed_sailors ex
          WHERE ex.follower_profile_id = fs.follower_profile_id
            AND ex.sailor_id = v_pair.new_id
        );
      DELETE FROM public.followed_sailors WHERE sailor_id = v_pair.old_id;

      UPDATE public.sailor_aliases
      SET sailor_id = v_pair.new_id
      WHERE sailor_id = v_pair.old_id;

      -- Update canonical attributes where specified
      UPDATE public.sailors
      SET name = v_pair.new_name,
          nationality = COALESCE(v_pair.new_nat, nationality),
          sail_number_ilca4 = COALESCE(v_pair.new_ilca4_sail, sail_number_ilca4),
          updated_at = v_now
      WHERE id = v_pair.new_id;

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
        jsonb_build_object('merged_from', v_pair.old_id, 'merged_into', v_pair.new_id),
        'daily_audit_20261220', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.duplicates.merge'
          AND entity_id = v_pair.new_id
          AND details->>'merged_from' = v_pair.old_id::text
          AND source = 'daily_audit_20261220'
      );
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- 5. Register 2 Keep-Separate Pairs (Ethan Lee, Alessandro Caputo)
-- ============================================================================
INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'sailors.duplicates.keep_separate', 'sailor', t.a_id, t.a_name || ' / ' || t.b_name,
  'Confirmed these are different sailors.',
  jsonb_build_object(
    'aId', t.a_id::text, 'bId', t.b_id::text,
    'aName', t.a_name, 'bName', t.b_name,
    'reason', t.reason,
    'pairKey', t.a_id::text || '|' || t.b_id::text
  ),
  'daily_audit_20261220', now()
FROM (VALUES
  ('177a6688-e173-5384-967a-134f91ebdcb2'::uuid, 'c4e262cc-1d16-4e95-90a0-c168b25c2de1'::uuid, 'Ethan Lee', 'Ethan Lee', 'Distinct athletes: USA ILCA sailor (USA 197510) vs SGP sailor (PAssion Wave, SGP 4416 / 229362).'),
  ('a38fc786-f7e3-57a1-a91d-426392f4354d'::uuid, 'f03b1b49-b4e9-5f53-b972-d15baa83a3ed'::uuid, 'Alessandro Caputo', 'Alessandro Caputo', 'Distinct athletes: ITA sailor (CENTRO NAUTICO BARDOLINO, ITA-273) vs GRE sailor (GRE9075).')
) AS t(a_id, b_id, a_name, b_name, reason)
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log ex
  WHERE ex.action = 'sailors.duplicates.keep_separate'
    AND (
      (ex.details->>'aId' = t.a_id::text AND ex.details->>'bId' = t.b_id::text)
      OR (ex.details->>'aId' = t.b_id::text AND ex.details->>'bId' = t.a_id::text)
    )
);

-- ============================================================================
-- 6. Daily Audit Remediation Summary Log
-- ============================================================================
INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'daily_audit.remediation', 'regatta_event', '00000000-0000-0000-0000-000000000000'::uuid,
  'Daily Audit Remediation — 2026-12-20',
  'Imported Singapore ILCA Master Open 2026 ILCA 6 & ILCA 7 sheets (23 results, 184 race scores), marked 3 monitors reviewed, corrected Joshua Dale (AUS / RQYS), backfilled 18 verified birth-year DOB placeholders, merged 6 duplicate pairs, and registered 2 keep_separate pairs.',
  jsonb_build_object(
    'sheets_imported', 2,
    'monitors_reviewed', 3,
    'demographics_enriched', 1,
    'birth_year_backfills', 18,
    'duplicates_merged', 6,
    'keep_separates_registered', 2
  ),
  'daily_audit_20261220', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.remediation'
    AND source = 'daily_audit_20261220'
);

COMMIT;

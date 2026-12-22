-- Daily Audit 2026-12-18 (User Approved Items 1-4):
--   1. Mark result_import_monitors reviewed for Sail Melbourne 2026 (transient 503 resolved; all 9 sheets unchanged)
--   2. Apply remaining unapplied items from 20261216080000: 5 duplicate merges, Kusalin Rordboonruang gender F -> M,
--      plus cleanup of 5 emptied duplicate sailor rows left by daily_audit_20261217 (migrating followed_sailors first)
--   3. Apply 6 verified Sail Brisbane 2026 gender enrichments (Alby Jones, Hamish King, Jack Jones, Laura Davison, Louise Swart, Luke McLaughlin)
--   4. Merge 7 newly identified duplicate sailor pairs and preserve Oscar Gjerpen-Huser keep_separate on surviving Nicolai Gjerpen-Huser

BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '90s';

-- ============================================================================
-- 1. Result Import Monitor Review: Sail Melbourne 2026
-- ============================================================================

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Confirmed transient HTTP 503 from 2026-12-16 resolved (live HTTP 200 on 2026-12-18). All 9 published sheets (420, ILCA 4/6/7, iQFOiL x3, Optimist Open/Intermediate) match their 2026-11-28/29 timestamps and 2026-12-15 hashes; unscored classes remain unavailable.'
    )
WHERE event_id = 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

-- ============================================================================
-- 2. Verified Duplicate Sailor Merges (5 from 20261216080000 + 7 newly identified = 12 merges)
-- ============================================================================

DO $$
DECLARE
  v_pair record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      -- Remaining 5 from 20261216080000
      ('fe165794-bfcc-5720-b55b-facbd5259ccf'::uuid, '73123936-1c40-5eb2-87bc-938caf295d0a'::uuid, 'Monica Kochetovskaya', 'Monika Kochetovskaia', 'Same athlete (sail 13, YOB 2012, F; RUS/AIN transliteration).'),
      ('967a2a35-2cb0-5b84-b080-819b3ded317f'::uuid, '0acc5235-e699-4c56-8840-72055623ca63'::uuid, 'Kittithach Thongthiam', 'Kittithach Thongthiem', 'Same THA athlete (YRAT, sail 1484, YOB 2014, M; spelling variant).'),
      ('5e346a13-f156-5c64-8944-a44980be12a1'::uuid, '965facf1-7eb4-4987-9a6b-ea92fc47df6b'::uuid, 'Teejutha Thongthiam', 'Teejutha Thongthiem', 'Same THA athlete (YRAT, sail 1495, YOB 2015, M; spelling variant).'),
      ('624ea0d2-ebb5-5104-b5b0-6d4a8d832eb1'::uuid, '70a6f3e4-0d5d-50f5-9ffe-54de3fe9811a'::uuid, 'Peeraphat Yapolha', 'Peerapat Yaponha', 'Same THA athlete (YRAT, ILCA 4 sail 222685, YOB 2012, M; spelling variant).'),
      ('4325a4f4-856e-490e-b936-afffc0b2c0bc'::uuid, '70a6f3e4-0d5d-50f5-9ffe-54de3fe9811a'::uuid, 'PEERAPUT YAPONHA', 'Peerapat Yaponha', 'Same THA athlete (Optimist sail THA 1593, M; spelling variant).'),
      -- 7 newly identified duplicate pairs
      ('4ad54b26-d535-56a0-b654-6cfc101cd692'::uuid, '332fb986-7e53-5f08-ba41-1cf574692997'::uuid, 'Antonis Karagiannis', 'Antonios Karagiannis', 'Same GRE athlete (sail GRE 704, NCVOLOS, M; 2025 Kosmos vs 50th Trofeo Torboli 2026).'),
      ('75139f78-a4aa-5f91-b84c-409ba5cbee0d'::uuid, '8520a2dd-1cc7-56a1-b3e4-20b7071216a4'::uuid, 'Dimitra Anastasia Maragkaki', 'Dimitra Anastasia Maragaki', 'Same GRE athlete (sail GRE 194, IOPOR, F; 2025 Kosmos vs 50th Trofeo Torboli 2026).'),
      ('1bfa6741-cb12-58e1-95be-286a073deba3'::uuid, '5f402268-8adc-4605-bc2b-40a51ade384c'::uuid, 'Tanyatip', 'Tanyatip Limmaneerak', 'Same THA athlete (sail THA 723, NAC3SC, F; 37th PKCR 2025 vs 2024 Thai Nationals / 38th PKCR 2026).'),
      ('2276bdc4-1e21-5cc4-aea1-1c57d96c70f0'::uuid, 'ee7104e4-4eab-52bd-ba76-ac34b94b79fa'::uuid, 'Nicolai Andreas Gjerpen-Huser', 'Nicolai Gjerpen-Huser', 'Same NOR athlete (2026 Optimist Worlds NOR 4132 vs 2024 Euros / 2025 Worlds / 2026 R.O.C. NOR1); preserves keep_separate with Oscar Gjerpen-Huser.'),
      ('e3b3dbdb-8465-5ef3-a8c8-860c22970cce'::uuid, '999f1008-454e-5814-a91c-afebee57e7b8'::uuid, 'Guilherme M. Costa', 'Guilherme Costa', 'Same POR athlete (2026 R.O.C. POR1 vs 2025/2026 Worlds & 2025 Kosmos POR 2904).'),
      ('1a69c96a-ce00-571a-bd82-3ec4e209c713'::uuid, '513cb803-c254-5aa2-9e32-f0f84e91c476'::uuid, 'Alexandros S. Thomaidis', 'Alexandros Seiko Thomaidis', 'Same GRE athlete (2024 Kosmos GRE2901 vs 2026 Kosmos GRE3231 & 2026 R.O.C. GRE5).'),
      ('60bf2f74-27cb-5380-83c9-e37864d9978d'::uuid, 'e25592c4-89e5-5872-b5d3-57cf04ef7fed'::uuid, 'Nicolas Taboada Bastard', 'Nicolas Bastard', 'Same ESP athlete (2026 R.O.C. ESP3 vs 2026 Optimist Worlds ESP 3533).')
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

      -- Migrate followed_sailors without creating duplicate (follower_profile_id, sailor_id) pairs
      UPDATE public.followed_sailors fs
      SET sailor_id = v_pair.new_id
      WHERE fs.sailor_id = v_pair.old_id
        AND NOT EXISTS (
          SELECT 1 FROM public.followed_sailors ex
          WHERE ex.follower_profile_id = fs.follower_profile_id
            AND ex.sailor_id = v_pair.new_id
        );
      DELETE FROM public.followed_sailors WHERE sailor_id = v_pair.old_id;

      -- Transfer any existing aliases from old_id directly (alias_name is globally unique)
      UPDATE public.sailor_aliases
      SET sailor_id = v_pair.new_id
      WHERE sailor_id = v_pair.old_id;

      -- Add old canonical name as alias on new_id
      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, v_pair.old_name, v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.sailor_aliases ex
        WHERE lower(ex.alias_name) = lower(v_pair.old_name)
      )
      ON CONFLICT (alias_name) DO NOTHING;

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
        'daily_audit_20261218', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.duplicates.merge'
          AND entity_id = v_pair.new_id
          AND details->>'merged_from' = v_pair.old_id::text
          AND source = 'daily_audit_20261218'
      );
    END IF;
  END LOOP;
END $$;

-- Preserve keep_separate between surviving Nicolai Gjerpen-Huser (ee7104e4...) and Oscar Gjerpen-Huser (74330dc4...)
INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'sailors.duplicates.keep_separate',
  'sailor',
  '74330dc4-4c75-548e-975d-35754dda4c75'::uuid,
  'Oscar Gjerpen-Huser / Nicolai Gjerpen-Huser',
  'Confirmed these are different sailors.',
  jsonb_build_object(
    'pairKey', '74330dc4-4c75-548e-975d-35754dda4c75|ee7104e4-4eab-52bd-ba76-ac34b94b79fa',
    'aId', '74330dc4-4c75-548e-975d-35754dda4c75',
    'bId', 'ee7104e4-4eab-52bd-ba76-ac34b94b79fa',
    'aName', 'Oscar Gjerpen-Huser',
    'bName', 'Nicolai Gjerpen-Huser',
    'reason', 'Preserved keep_separate on surviving Nicolai Gjerpen-Huser ID after merging Nicolai Andreas Gjerpen-Huser (2276bdc4-1e21-5cc4-aea1-1c57d96c70f0); competed head-to-head in 2026 Optimist World Championship.'
  ),
  'daily_audit_20261218',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.duplicates.keep_separate'
    AND details->>'pairKey' = '74330dc4-4c75-548e-975d-35754dda4c75|ee7104e4-4eab-52bd-ba76-ac34b94b79fa'
);

-- ============================================================================
-- 3. Cleanup of 5 Emptied Duplicate Sailor Rows from daily_audit_20261217
-- ============================================================================

-- Migrate followed_sailors from Ilyhsa Wong Manjie (9209f0f0...) to Ilysha Wong (5939f7ea...) before deletion
UPDATE public.followed_sailors fs
SET sailor_id = '5939f7ea-2fde-4334-bd48-c4a247ba45b5'::uuid
WHERE fs.sailor_id = '9209f0f0-7b7a-4fc7-8cd7-d2164fa98551'::uuid
  AND NOT EXISTS (
    SELECT 1 FROM public.followed_sailors ex
    WHERE ex.follower_profile_id = fs.follower_profile_id
      AND ex.sailor_id = '5939f7ea-2fde-4334-bd48-c4a247ba45b5'::uuid
  );
DELETE FROM public.followed_sailors WHERE sailor_id = '9209f0f0-7b7a-4fc7-8cd7-d2164fa98551'::uuid;

DELETE FROM public.sailors s
WHERE s.id IN (
  '9209f0f0-7b7a-4fc7-8cd7-d2164fa98551'::uuid, -- Ilyhsa Wong Manjie (merged into Ilysha Wong)
  '57c220db-9d22-51a7-a487-22b630f5e369'::uuid, -- Kongkidakon Phutphithak (merged into Kongkidakorn Phutphithak)
  '77d1ce1d-cca9-5aef-b37b-3193b8d1970f'::uuid, -- Maria Waltersdorfer (merged into Maria Viktoria Waltersdorfer)
  'c3f4b6cd-0bac-5013-818e-20d3215898fa'::uuid, -- Raphael Nikolaou (merged into Rafael Nicolaou)
  'e407f1e2-e7bb-49ec-aef0-dcdc3ad293ce'::uuid  -- Wichay Yaporn (merged into Wichayaporn Saksriklom)
)
AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = s.id)
AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = s.id)
AND NOT EXISTS (SELECT 1 FROM public.sailor_claims sc WHERE sc.sailor_id = s.id);

-- ============================================================================
-- 4. Verified Gender Correction (Kusalin Rordboonruang) & 6 Sail Brisbane Enrichments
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
  'daily_audit_20261218',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.demographics_enrichment'
    AND entity_id = '10ea412e-5b0c-5fee-baf0-f558e2c04084'::uuid
    AND source = 'daily_audit_20261218'
);

DO $$
DECLARE
  v_row record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_row IN
    SELECT * FROM (VALUES
      ('a23b49a2-9b25-5e8c-83cd-7623f57c08c6'::uuid, 'Alby Jones', 'M', 'Sail Brisbane 2026 Echo Prizes: Green Fleet Male 3rd (AUS1680).'),
      ('966fe5d7-15d7-5bcc-8650-27a88a29c8a0'::uuid, 'Hamish King', 'M', 'Sail Brisbane 2026 Charlie Prizes: Optimist Intermediate - Male 2nd (AUS958).'),
      ('442aeca1-7757-55cd-b547-0d3985748850'::uuid, 'Jack Jones', 'M', 'Sail Brisbane 2026 Charlie Prizes: Optimist Intermediate - Male 1st (AUS1813).'),
      ('0d34c48d-8cd6-588a-8541-c4e3de4141e4'::uuid, 'Laura Davison', 'F', 'Sail Brisbane 2026 Charlie Prizes: Optimist Intermediate - Female 1st (AUS1211).'),
      ('154b862a-2ccd-576d-8628-e0d297c46bc4'::uuid, 'Louise Swart', 'F', 'Sail Brisbane 2026 Charlie Prizes: RS Feva 1st Female Skipper (RQYS).'),
      ('864a9ab1-6c75-58bf-bded-e344d88e9d25'::uuid, 'Luke McLaughlin', 'M', 'Sail Brisbane 2026 Charlie Prizes: Optimist Intermediate - Male 3rd (AUS1282).')
    ) AS t(sailor_id, sailor_name, gender, evidence)
  LOOP
    UPDATE public.sailors
    SET gender = v_row.gender, updated_at = v_now
    WHERE id = v_row.sailor_id
      AND (gender IS NULL OR trim(gender) = '');

    INSERT INTO public.admin_change_log (
      action, entity_type, entity_id, entity_label, summary, details, source, created_at
    )
    SELECT
      'sailors.demographics_enrichment',
      'sailor',
      v_row.sailor_id,
      v_row.sailor_name,
      format('Enriched gender = %s from %s', v_row.gender, v_row.evidence),
      jsonb_build_object('gender', v_row.gender, 'evidence', v_row.evidence),
      'daily_audit_20261218',
      v_now
    WHERE NOT EXISTS (
      SELECT 1 FROM public.admin_change_log
      WHERE action = 'sailors.demographics_enrichment'
        AND entity_id = v_row.sailor_id
        AND source = 'daily_audit_20261218'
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
  'Daily Audit Remediation — 2026-12-18',
  'Marked Sail Melbourne 2026 monitor reviewed, merged 12 verified duplicate sailor pairs (5 pending from 20261216080000 + 7 new), pruned 5 emptied duplicate rows from daily_audit_20261217 (preserving followed_sailors), corrected Kusalin Rordboonruang gender to M, enriched 6 Sail Brisbane 2026 sailor genders, and preserved Oscar/Nicolai Gjerpen-Huser keep_separate.',
  jsonb_build_object(
    'monitors_reviewed', 1,
    'duplicates_merged', 12,
    'emptied_duplicates_pruned', 5,
    'gender_corrections', 1,
    'gender_enrichments', 6,
    'keep_separate_registered', 1
  ),
  'daily_audit_20261218',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.remediation'
    AND source = 'daily_audit_20261218'
);

COMMIT;

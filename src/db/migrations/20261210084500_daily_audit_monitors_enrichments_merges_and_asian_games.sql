-- Daily Audit 2026-12-10 (Items 2, 4, 5):
--   2. Update result_import_monitors (Kaohsiung -> 16274/event reviewed, Phuket -> 16208/event, 49th SG ILCA Open & QIODA reviewed)
--   4. Apply 12 verified nationality enrichments, Tim Ambos SUI->GER, and 16 same-sail/same-country duplicate merges
--   5. Add missing 20th Asian Games 2026 Girls' ILCA 4 podium sheet

BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '90s';

-- ============================================================================
-- 1. Result Import Monitors
-- ============================================================================

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/16274/event',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Updated monitor URL from single document 214566 to event notice board 16274/event; Final Overall Results (documents/217126, 6 races, 1 discard) imported and verified.'
    )
WHERE event_id = 'a9c9af76-240d-4a4b-950b-de5ea77dc495'::uuid;

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/16208/event',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'waiting',
      'reviewedAt', now()::text,
      'note', 'Updated monitor URL to RRS 16208/event for dinghy classes (Optimist/ILCA); keelboat results are on sailingscoreboard.com eventhome/256. No dinghy result PDFs posted yet as of 2026-12-10.'
    )
WHERE event_id = '4d31e21c-4667-4ed8-b88e-b96f1d58f114'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Confirmed no new documents on RRS 16122/event as of 2026-12-10 (ILCA 4: 42x6, ILCA 6: 13x7).'
    )
WHERE event_id = '3a470db7-6397-4178-a69a-0055d168e032'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Verified all 5 PDFs on pdscbowen.org.au/events are NOR/SI/NTC; all 3 QIODA sheets published.'
    )
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid;

-- ============================================================================
-- 2. Verified Nationality Enrichments (12 missing + Tim Ambos SUI -> GER)
-- ============================================================================

UPDATE public.sailors AS s
SET nationality = v.nat, updated_at = now()
FROM (VALUES
  ('19ab08c4-4713-5a2e-9923-5d8e587a691c'::uuid, 'ITA'), -- Andrea Tramontano
  ('76f735b7-d2fa-5643-ba0b-8ad12115972e'::uuid, 'ITA'), -- Cristian Castellan
  ('796052b6-a021-5806-af78-1ec718b5f153'::uuid, 'SUI'), -- Edward Hirsch
  ('1dbb87f8-acb2-503c-b4df-e158cf3583d7'::uuid, 'BAH'), -- Finley Mckinney Lambert
  ('48606a93-f6da-5886-8c35-f9281e8f07aa'::uuid, 'DEN'), -- Freja Vintergaard
  ('fb5142df-65d8-5911-83ce-a1e393d4703e'::uuid, 'ITA'), -- Jesper Karlsen
  ('d2952b2a-9069-5339-88f2-90363bc5323b'::uuid, 'GER'), -- Jonny Seekamp
  ('c8a652c3-6fc6-5a86-ab44-d0abe1f97d35'::uuid, 'FRA'), -- Justine Barbarin
  ('557bb5a4-68cd-5371-aa5f-f90e7d072524'::uuid, 'ESP'), -- Mateo Carbonell
  ('bd36a2c1-e902-568e-a372-359e665da23c'::uuid, 'FRA'), -- Mathias Krauss
  ('55708c04-064d-5d08-aac3-a6a6708bc703'::uuid, 'CYP'), -- Michaella Georgiou
  ('ad66ed47-fa99-500f-808d-61219a50536d'::uuid, 'UKR')  -- Olha Lubianska
) AS v(id, nat)
WHERE s.id = v.id AND s.nationality IS NULL;

UPDATE public.sailors
SET nationality = 'GER', updated_at = now()
WHERE id = '984e9f9f-59dc-456c-85d0-64a6f12f8143'::uuid
  AND nationality = 'SUI';

-- ============================================================================
-- 3. Verified Same-Sail / Same-Country Duplicate Merges (16 pairs)
-- ============================================================================

DO $$
DECLARE
  v_pair RECORD;
  v_now timestamptz := now();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      ('cfcff65e-42a7-47fb-aab2-5f37e49e6939'::uuid, 'fad31990-f21e-4cc5-948c-0708b8e6a4eb'::uuid, 'ZI NING KATE YEH', 'Kate Yeh Zi Ning', 'Same claimed SGP sailor (sail 797 / SGP 797).'),
      ('f30ab4bf-a468-48f2-9579-6c0036e2a44d'::uuid, 'd9625b56-c8ce-5f12-966c-85b474958b55'::uuid, 'Yanbo Huang', 'Huang Yanbo', 'Name order variant (CHN 818).'),
      ('40cf261d-3fdf-421c-8420-6e89e33138ad'::uuid, '90b395b8-0ae1-5cbc-b7e4-df3dc28b168e'::uuid, 'Zhouhang Li', 'Li Zhouhang', 'Name order variant (CHN 800).'),
      ('ca1d77eb-2183-489e-946c-a7115c9b06e4'::uuid, '9362d146-9d82-57c9-b5d7-29a0fc66b082'::uuid, 'Le Chen', 'Chen Le', 'Name order variant (CHN 889).'),
      ('c4662f69-3229-460a-9787-4eb320f75a13'::uuid, '7becb7ca-c309-4220-ac6f-703500217295'::uuid, 'Herve JEAN LUC', 'Jean Luc Herve', 'Name order variant (UAE 70).'),
      ('c6edd8a1-ee50-5da1-8c80-8c340bc7094b'::uuid, '42848b82-6c26-59e3-a868-b82da349b936'::uuid, 'Ela BERNTOVÁ', 'Ela Berntova', 'Diacritic variant (CZE 724).'),
      ('69519ac9-c538-4cd6-bbee-c9db110c0666'::uuid, '981b4149-dab3-49bb-a2cc-a39da2381af8'::uuid, 'Emily LEJHANCOVÁ', 'Emily LEJHANCOVA', 'Diacritic variant (CZE 858).'),
      ('a3605926-7efc-4c07-84b8-929e1c3e4776'::uuid, '4bfd44cf-d984-4751-bf64-6e1f3831bab9'::uuid, 'Sava RADIBRATOVIĆ', 'Sava RADIBRATOVIC', 'Diacritic variant (SRB 446).'),
      ('75b25cec-6ed9-412b-ae56-491c434aa774'::uuid, '74b64104-a243-5999-91d4-8fcd9cab84eb'::uuid, 'Otto Vilnis RENESLĀCIS', 'Otto Vilnis Reneslacis', 'Diacritic variant (LAT 127).'),
      ('c13e4fd4-338c-4afd-8a01-4cb4910aab38'::uuid, '4bf6882f-634c-4e05-b781-525fb325aec6'::uuid, 'Veljko SIMONOVIĆ', 'Veljko SIMONOVIC', 'Diacritic variant (SRB 110).'),
      ('d287bbbe-4703-4dcc-869b-a52eb2faab8b'::uuid, '7bed19ed-6573-4f79-a548-9e6643623818'::uuid, 'Kosta TRAJČESKI', 'Kosta TRAJCESKI', 'Diacritic variant (SRB 401).'),
      ('6487df45-ae2b-41e6-a46b-e0aaec081cdd'::uuid, '9ae1fda8-894e-5d80-8e6b-86a7c7a2c2fc'::uuid, 'Hynek ZÁKOUCKÝ', 'Hynek Zakoucky', 'Diacritic variant (CZE 884).'),
      ('5cfd7ea7-256c-488a-869b-e3399cae17b3'::uuid, 'ad9ee8fa-975a-50fb-ab7a-9b26961ff652'::uuid, 'Valeria PÉREZ-HERMIDA', 'Valeria Perez-Hermida', 'Diacritic variant (PUR 91).'),
      ('ddd29c93-52ab-497c-bd6b-db0c2647c391'::uuid, '556c9d89-8366-5e5d-a8b5-f68e20e90831'::uuid, 'Tereza OTTOVÁ', 'Tereza Ottova', 'Diacritic variant (CZE 880).'),
      ('0d63f404-b8e3-4e1a-8de6-99a489ca18b6'::uuid, 'c30c21f4-122e-5bee-8073-f49a7008a8f2'::uuid, 'Dorota GRÁCZOVÁ', 'Dorota Graczova', 'Diacritic variant (CZE 703).'),
      ('11da541c-868e-43cb-b442-6c6b33a10014'::uuid, '75810ba9-0b4c-5465-89fb-62b8b609d8fb'::uuid, 'Janis VERNERS', 'Jānis Verners', 'Diacritic variant (LAT 171).')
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

      -- Old sailor_aliases & sailor row retained as 0-result orphan pending DELETE in scripts/audits/2026-12-10-pending-deletes.sql

      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, v_pair.old_name, v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.sailor_aliases
        WHERE sailor_id = v_pair.new_id AND lower(alias_name) = lower(v_pair.old_name)
      );

      -- (old_id pending DELETE)

      INSERT INTO public.admin_change_log (
        action, entity_type, entity_id, entity_label, summary, details, source, created_at
      )
      SELECT
        'sailors.duplicates.merge', 'sailor', v_pair.new_id, v_pair.new_name,
        format('Merged %s (%s) into %s (%s). %s', v_pair.old_name, v_pair.old_id, v_pair.new_name, v_pair.new_id, v_pair.reason),
        jsonb_build_object('merged_from', v_pair.old_id, 'merged_into', v_pair.new_id, 'alias_added', v_pair.old_name),
        'daily_audit_20261210', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.duplicates.merge' AND entity_id = v_pair.new_id AND source = 'daily_audit_20261210'
      );
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- 4. Add Missing 20th Asian Games 2026 Girls' ILCA 4 Podium Sheet
-- ============================================================================

INSERT INTO public.regattas (
  id, name, slug, date, end_date, total_fleet_size, division, race_count, geography, boat_class,
  entry_type, min_participants, max_participants, counts_for_ranking, reviewed_at, venue, organizer,
  official_results_url, official_results_source_name, schedule_notes, is_selection_trial, status, event_id
)
VALUES (
  '3e18a001-a020-4100-8001-000000000008'::uuid,
  '20th Asian Games 2026 (ILCA 4 Girls)',
  '20th-asian-games-2026-ilca4-girls',
  '2026-09-26',
  '2026-10-03',
  3,
  'Girls',
  NULL,
  'INTL',
  'ILCA 4',
  'individual',
  1,
  1,
  false,
  now(),
  'Kaiyoh Yacht Harbor, Gamagori City, Aichi Prefecture, Japan',
  '20th Asian Games Organising Committee (AINAGOC) & Asian Sailing Federation (ASAF)',
  'https://www.aichi-nagoya2026.org',
  '20th Asian Games Organising Committee (AINAGOC) — Medalists',
  'Podium-only medalist summary (Gold/Silver/Bronze); awaiting full fleet PDF.',
  false,
  'published',
  'ef16d8bb-9ef4-471d-b549-47229d554251'::uuid
)
ON CONFLICT (slug) DO NOTHING;

INSERT INTO public.regatta_results (
  sailor_id, regatta_id, rank, gender, nationality, entry_label, entry_type,
  evidence_url, evidence_name, official_url, verification_status, verified_at
)
SELECT v.sailor_id, r.id, v.rank, 'F', v.nat, v.label, 'individual',
       'https://www.aichi-nagoya2026.org', '20th Asian Games Organising Committee (AINAGOC) — Medalists',
       'https://www.aichi-nagoya2026.org', 'verified', now()
FROM public.regattas r
CROSS JOIN (VALUES
  ('2746f84b-a6bf-40cb-b95d-1beb6652f8e6'::uuid, 1, 'THA', 'Pinchanok Klaysomboon'),
  ('e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9'::uuid, 2, 'HKG', 'Huang Zixi'),
  ('d3bdd575-51a9-46c8-8b02-b254b18b100d'::uuid, 3, 'KOR', 'Lee Song-ha')
) AS v(sailor_id, rank, nat, label)
WHERE r.slug = '20th-asian-games-2026-ilca4-girls'
  AND NOT EXISTS (
    SELECT 1 FROM public.regatta_results rr WHERE rr.regatta_id = r.id AND rr.sailor_id = v.sailor_id
  );

INSERT INTO public.regatta_result_participants (regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit)
SELECT rr.id, rr.sailor_id, rr.entry_label, 1, 'solo', 'matched', false
FROM public.regatta_results rr
JOIN public.regattas reg ON reg.id = rr.regatta_id
WHERE reg.slug = '20th-asian-games-2026-ilca4-girls'
  AND NOT EXISTS (
    SELECT 1 FROM public.regatta_result_participants p WHERE p.regatta_result_id = rr.id AND p.sailor_id = rr.sailor_id
  );

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT
  'daily_audit.remediation',
  'regatta_event',
  'a9c9af76-240d-4a4b-950b-de5ea77dc495'::uuid,
  'Daily Audit Remediation — 2026-12-10',
  'Updated monitors (Kaohsiung -> 16274/event, Phuket -> 16208/event, 49th SG ILCA & QIODA reviewed), applied 12 nationality enrichments + Tim Ambos SUI->GER, merged 16 same-sail duplicate pairs, and added 20th Asian Games 2026 Girls ILCA 4 podium sheet.',
  jsonb_build_object('nationalitiesEnriched', 13, 'mergesApplied', 16, 'asianGamesIlca4GirlsAdded', 3),
  'daily_audit_20261210',
  now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE action = 'daily_audit.remediation' AND source = 'daily_audit_20261210'
);

COMMIT;

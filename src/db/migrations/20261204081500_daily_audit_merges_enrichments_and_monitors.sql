-- Daily audit 2026-12-04:
--   1. Merge 2 duplicate profiles created in 2026-12-03 Sail Melbourne import (Titouan Christodoulou-Le Gac, Zelie Goussard)
--   2. Apply 6 verified demographic/club enrichments (2 explicit F genders from Sail Melbourne 420/ILCA6; 4 clubs from RRS 216532)
--   3. Update result_import_monitors (58th All Japan Optimist, Kaohsiung) & add monitors for Dec 2026 events

BEGIN;

-- ============================================================================
-- 1. Merge Duplicate Profiles
-- ============================================================================

-- 1a. Titouan CHRISTODOULOU LE GAC (1c8df48c-96f7-50cb-a0a2-41ba005bb4ce) -> Titouan CHRISTODOULOU-LE GAC (d7286bf7-53f8-519c-b5ce-6032e0d33f11)
UPDATE public.regatta_results
SET sailor_id = 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid, updated_at = now()
WHERE sailor_id = '1c8df48c-96f7-50cb-a0a2-41ba005bb4ce'::uuid;

UPDATE public.regatta_result_participants
SET sailor_id = 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid, updated_at = now()
WHERE sailor_id = '1c8df48c-96f7-50cb-a0a2-41ba005bb4ce'::uuid;

UPDATE public.sailors
SET sail_number_ilca4 = COALESCE(NULLIF(sail_number_ilca4, ''), '216777'),
    updated_at = now()
WHERE id = 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid;

INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
SELECT gen_random_uuid(), 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid, 'Titouan CHRISTODOULOU LE GAC', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.sailor_aliases
  WHERE sailor_id = 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid
    AND lower(alias_name) = lower('Titouan CHRISTODOULOU LE GAC')
);

DELETE FROM public.sailors WHERE id = '1c8df48c-96f7-50cb-a0a2-41ba005bb4ce'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.merge', 'sailor', 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid, 'Titouan CHRISTODOULOU-LE GAC',
  'Merged duplicate Sail Melbourne ILCA 4 profile Titouan CHRISTODOULOU LE GAC (1c8df48c-96f7-50cb-a0a2-41ba005bb4ce) into Titouan CHRISTODOULOU-LE GAC (d7286bf7-53f8-519c-b5ce-6032e0d33f11).',
  jsonb_build_object('merged_from', '1c8df48c-96f7-50cb-a0a2-41ba005bb4ce', 'merged_into', 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'),
  'daily_audit_20261204', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE action = 'sailors.merge' AND entity_id = 'd7286bf7-53f8-519c-b5ce-6032e0d33f11'::uuid AND source = 'daily_audit_20261204'
);

-- 1b. Zelie GOUSSARD (688d9e84-e79f-5588-8d8e-d3d3a0d0f384) -> Zelie Goussard (b7b1bcf6-76ad-5531-9327-97eb41a23b38)
UPDATE public.regatta_results
SET sailor_id = 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid,
    gender = COALESCE(gender, 'F'),
    updated_at = now()
WHERE sailor_id = '688d9e84-e79f-5588-8d8e-d3d3a0d0f384'::uuid;

UPDATE public.regatta_result_participants
SET sailor_id = 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid, updated_at = now()
WHERE sailor_id = '688d9e84-e79f-5588-8d8e-d3d3a0d0f384'::uuid;

UPDATE public.sailors
SET gender = COALESCE(NULLIF(gender, ''), 'F'),
    updated_at = now()
WHERE id = 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid;

INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
SELECT gen_random_uuid(), 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid, 'Zelie GOUSSARD', now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.sailor_aliases
  WHERE sailor_id = 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid
    AND lower(alias_name) = lower('Zelie GOUSSARD')
);

DELETE FROM public.sailors WHERE id = '688d9e84-e79f-5588-8d8e-d3d3a0d0f384'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.merge', 'sailor', 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid, 'Zelie Goussard',
  'Merged duplicate Sail Melbourne 420 profile Zelie GOUSSARD (688d9e84-e79f-5588-8d8e-d3d3a0d0f384) into Zelie Goussard (b7b1bcf6-76ad-5531-9327-97eb41a23b38) and set verified gender F.',
  jsonb_build_object('merged_from', '688d9e84-e79f-5588-8d8e-d3d3a0d0f384', 'merged_into', 'b7b1bcf6-76ad-5531-9327-97eb41a23b38', 'gender', 'F'),
  'daily_audit_20261204', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE action = 'sailors.merge' AND entity_id = 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'::uuid AND source = 'daily_audit_20261204'
);

-- ============================================================================
-- 2. Verified Demographic & Club Enrichments
-- ============================================================================

-- Explicit F genders from Sail Melbourne 2026 (ILCA 6 & 420)
UPDATE public.sailors SET gender = 'F', updated_at = now()
WHERE id IN ('4f71bc41-3c8a-5bbd-8889-8271d37bd51b'::uuid, 'ede3bb03-d882-5aa3-a78d-b11e7894b47f'::uuid)
  AND (gender IS NULL OR gender = '');

-- Verified clubs from 58th All Japan Optimist 2026 official entry list (RRS documents/216532)
UPDATE public.sailors SET club = '海陽海洋C', updated_at = now()
WHERE id IN ('6471b3cc-1310-54f1-945c-c06115d54996'::uuid, '1ac9dc89-783e-56c9-8c8d-785a5e10cccc'::uuid)
  AND (club IS NULL OR club IN ('', 'N/A', 'Imported official result'));

UPDATE public.sailors SET club = 'HSS', updated_at = now()
WHERE id = '18e73ee3-3792-59f9-aa32-649ca6ca325d'::uuid
  AND (club IS NULL OR club IN ('', 'N/A', 'Imported official result'));

UPDATE public.sailors SET club = 'B&G兵庫J海洋C', updated_at = now()
WHERE id = '5f6d71a5-1dc3-599c-b9be-377150d4dd3a'::uuid
  AND (club IS NULL OR club IN ('', 'N/A', 'Imported official result'));

-- ============================================================================
-- 3. Result Import Monitor Maintenance & New December 2026 Monitors
-- ============================================================================

UPDATE public.result_import_monitors
SET event_url = 'https://www.racingrulesofsailing.org/documents/13749/event',
    report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Set event_url to RRS 13749/event; official final PDF (documents/217030, 90 entries, 4 races) already imported.'
    )
WHERE event_id = 'b64dc3db-0caa-4555-8ec2-1f216344cb88'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'documents/214566 PDF (sha256 ca99831c...) unchanged; Boys (33) and Girls (12) already imported.'
    )
WHERE event_id = 'a9c9af76-240d-4a4b-950b-de5ea77dc495'::uuid;

INSERT INTO public.result_import_monitors (event_id, event_url, enabled)
VALUES
  ('b723f9c3-b6c8-416e-a0d2-73717fae9748'::uuid, 'https://rfbyc.asn.au/web/pages/icr-dinghy-regatta', true),
  ('47a32d18-91c6-5ec2-9e90-c0812cf64a73'::uuid, 'https://event.ilcaasia.org/6th-ilca-asian-open-championships-2026/', true),
  ('e2af43c1-f231-431d-8b6c-b4b2f8d05cea'::uuid, 'https://www.optiworld.org/default/events/event/text/2026-optimist-asian-oceanian-championship', true)
ON CONFLICT (event_id) DO NOTHING;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'daily_audit.remediation', 'regatta_event', 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid, 'Daily Audit Remediation — 2026-12-04',
  'Merged 2 duplicate Sail Melbourne profiles, enriched 2 explicit F genders + 4 All Japan Optimist clubs, updated 2 monitors, and registered 3 December 2026 event monitors.',
  jsonb_build_object(
    'merged_profiles', 2,
    'enriched_genders', jsonb_build_array('4f71bc41-3c8a-5bbd-8889-8271d37bd51b', 'ede3bb03-d882-5aa3-a78d-b11e7894b47f', 'b7b1bcf6-76ad-5531-9327-97eb41a23b38'),
    'enriched_clubs', jsonb_build_array('6471b3cc-1310-54f1-945c-c06115d54996', '1ac9dc89-783e-56c9-8c8d-785a5e10cccc', '18e73ee3-3792-59f9-aa32-649ca6ca325d', '5f6d71a5-1dc3-599c-b9be-377150d4dd3a'),
    'new_monitors', jsonb_build_array('b723f9c3-b6c8-416e-a0d2-73717fae9748', '47a32d18-91c6-5ec2-9e90-c0812cf64a73', 'e2af43c1-f231-431d-8b6c-b4b2f8d05cea')
  ),
  'daily_audit_20261204', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE action = 'daily_audit.remediation' AND source = 'daily_audit_20261204'
);

COMMIT;

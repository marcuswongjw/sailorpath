-- Align leftover Index register copy with the published V2 roles.
-- SNSC is scored as a national championship. HKODA Main is Hong Kong's Grade 75 open.

BEGIN;

UPDATE public.asian_optimist_index_events
SET
  index_role = 'national_championship',
  updated_at = now()
WHERE id = 'snsc-gold-sep-26-2026-09-11'
  AND grade = 40
  AND index_role = 'regional_qualifier';

UPDATE public.regatta_events
SET
  schedule_summary = 'Optimist Main Fleet results: 53 competitors, nine races and two discards. Scored once as Hong Kong''s Grade 75 open on the Asian and Oceania Optimist Index.',
  updated_at = now()
WHERE slug = 'hkoda-open-and-national-championships-2026'
  AND schedule_summary = 'Optimist Main Fleet results: 53 competitors, nine races and two discards. Grade 40 for the Asian and Oceania Optimist Index.';

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT
  'asian_optimist_index.register_copy',
  'asian_optimist_index_event',
  NULL,
  'Asian Optimist Index register copy',
  'Marked SNSC 2026 Optimist Gold as a national championship and replaced leftover HKODA Grade 40 hub copy with the published Grade 75 open role.',
  jsonb_build_object(
    'snsc_event_id', 'snsc-gold-sep-26-2026-09-11',
    'snsc_index_role', 'national_championship',
    'hkoda_event_slug', 'hkoda-open-and-national-championships-2026'
  ),
  'asian_index_refinement_20261228',
  now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'asian_optimist_index.register_copy'
    AND source = 'asian_index_refinement_20261228'
);

COMMIT;

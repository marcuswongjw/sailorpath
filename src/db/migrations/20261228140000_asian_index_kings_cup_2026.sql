-- Designate 38th Phuket King's Cup 2026 Optimist as a Thailand Grade 75 open.
-- Official notice board: https://www.racingrulesofsailing.org/documents/16208/event
-- Official sheet: https://sailingtech.in.th/preview/pkcr2026/?class=optimist&view=report
-- Final as of 16:53 on 10 December 2026. 59 entries, 10 races, 6 MNAs.
-- No official PDF was published on the notice board, kingscup.com, or SailingTech.

BEGIN;

INSERT INTO public.asian_optimist_index_events (
  id, name, short_name, index_role, source_kind, host_country, host_noc,
  start_date, end_date, venue, official_results_url, official_results_source_name,
  sailorpath_regatta_slug, regatta_slugs, result_status, fleet_size, race_count,
  discard_count, is_eligible, grade, is_worlds, verified_mnas, notes
) VALUES (
  'phuket-kings-cup-2026-optimist',
  '38th Phuket King''s Cup Regatta 2026 — Optimist',
  '2026 King''s Cup',
  'regional_qualifier',
  'sailorpath_regatta',
  'Thailand',
  'THA',
  DATE '2026-12-07',
  DATE '2026-12-10',
  'Kata Beach, Phuket, Thailand',
  'https://sailingtech.in.th/preview/pkcr2026/?class=optimist&view=report',
  'PKCR 2026 Optimist Results, final as of 16:53 on 10 December 2026',
  'phuket-kings-cup-2026-optimist',
  ARRAY['phuket-kings-cup-2026-optimist'],
  'verified',
  59,
  10,
  1,
  true,
  75,
  false,
  6,
  'Thailand Grade 75 open. Official RRSA notice board links the SailingTech final HTML. No official PDF was published. Shares the Thailand host cap with Thailand International and Eastern Seaboard.'
)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  short_name = EXCLUDED.short_name,
  index_role = EXCLUDED.index_role,
  source_kind = EXCLUDED.source_kind,
  host_country = EXCLUDED.host_country,
  host_noc = EXCLUDED.host_noc,
  start_date = EXCLUDED.start_date,
  end_date = EXCLUDED.end_date,
  venue = EXCLUDED.venue,
  official_results_url = EXCLUDED.official_results_url,
  official_results_source_name = EXCLUDED.official_results_source_name,
  sailorpath_regatta_slug = EXCLUDED.sailorpath_regatta_slug,
  regatta_slugs = EXCLUDED.regatta_slugs,
  result_status = EXCLUDED.result_status,
  fleet_size = EXCLUDED.fleet_size,
  race_count = EXCLUDED.race_count,
  discard_count = EXCLUDED.discard_count,
  is_eligible = EXCLUDED.is_eligible,
  grade = EXCLUDED.grade,
  is_worlds = EXCLUDED.is_worlds,
  verified_mnas = EXCLUDED.verified_mnas,
  notes = EXCLUDED.notes,
  updated_at = now();

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT
  'asian_optimist_index.designate',
  'asian_optimist_index_event',
  NULL,
  '38th Phuket King''s Cup Regatta 2026 — Optimist',
  'Designated Phuket King''s Cup 2026 Optimist as a Thailand Grade 75 open after matching the official final HTML sheet: 59 starters, 10 races, 6 MNAs.',
  jsonb_build_object(
    'event_id', 'phuket-kings-cup-2026-optimist',
    'regatta_slug', 'phuket-kings-cup-2026-optimist',
    'grade', 75,
    'fleet_size', 59,
    'race_count', 10,
    'verified_mnas', 6,
    'official_results_url', 'https://sailingtech.in.th/preview/pkcr2026/?class=optimist&view=report',
    'notice_board', 'https://www.racingrulesofsailing.org/documents/16208/event',
    'pdf_corroboration', 'unavailable',
    'pdf_search', jsonb_build_array(
      'https://www.racingrulesofsailing.org/documents/16208/event',
      'https://kingscup.com/dinghy-results/',
      'https://sailingtech.in.th/preview/pkcr2026/',
      'https://www.results.sailingscoreboard.com/index.php/results/eventhome/PKC2026'
    )
  ),
  'asian_index_refinement_20261228',
  now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'asian_optimist_index.designate'
    AND source = 'asian_index_refinement_20261228'
    AND details->>'event_id' = 'phuket-kings-cup-2026-optimist'
);

COMMIT;

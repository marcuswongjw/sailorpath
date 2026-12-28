-- Publish one Gold/Silver rule and apply it to every 2026 split event.
-- Qualifying-split fleets combine Gold + Silver. Ranking/pathway Gold and
-- Silver fleets stay separate, and the Index scores the championship Gold fleet.

BEGIN;

UPDATE public.asian_optimist_index_events
SET
  name = '5th Langkawi International Youth Sailing Championship 2026 — Optimist (Gold & Silver)',
  regatta_slugs = ARRAY[
    'langkawi-international-youth-sailing-championship-2026-optimist-gold',
    'langkawi-international-youth-sailing-championship-2026-optimist-silver'
  ],
  fleet_size = 99,
  verified_mnas = 7,
  official_results_source_name = 'THE 5TH LYSC 2026 _ Optimist.pdf — Gold and Silver final results issued 28 June 2026',
  notes = 'Combined 99-boat Gold (50) + Silver (49) classification after the qualifying series. Visually checked against the official final PDF: Gold 50 entries / 10 races, Silver 49 entries / 10 races, both with Q1–Q6 and F1–F4.',
  updated_at = now()
WHERE id = 'lysc-2026-optimist-gold';

UPDATE public.asian_optimist_index_events
SET
  name = '2026 Musto Australian Optimist Championship — Optimist (Gold & Silver)',
  regatta_slugs = ARRAY[
    '2026-musto-australian-optimist-championship-optimist-gold',
    '2026-musto-australian-optimist-championship-optimist-silver'
  ],
  fleet_size = 90,
  verified_mnas = 4,
  official_results_source_name = 'Official Australian Optimist Championship Open Fleet Gold and Silver final results',
  notes = 'Combined 90-boat Open Fleet Gold (45) + Silver (45) classification after the qualifying series. Intermediate remains a separate development fleet and is not scored.',
  updated_at = now()
WHERE id = '2026-musto-australian-optimist-championship-optimist-gold';

UPDATE public.asian_optimist_index_events
SET
  name = '2026 Toyota New Zealand Optimist National Championship — Optimist (Gold & Silver)',
  regatta_slugs = ARRAY[
    '2026-toyota-new-zealand-optimist-national-championship-optimist-gold',
    '2026-toyota-new-zealand-optimist-national-championship-optimist-silver'
  ],
  fleet_size = 86,
  verified_mnas = 5,
  official_results_source_name = 'Official Toyota NZ Optimist National Championship Open Fleet Gold and Silver final results',
  notes = 'Combined 86-boat Open Fleet Gold (43) + Silver (43) classification after six qualifying races. Green and White fleets are not scored.',
  updated_at = now()
WHERE id = '2026-toyota-new-zealand-optimist-national-championship-optimist-gold';

UPDATE public.asian_optimist_index_events
SET
  name = '18th Eastern Seaboard Regatta 2026 — Optimist (Gold & Silver)',
  official_results_source_name = 'Royal Varuna Yacht Club final results — Optimist Gold & Silver',
  notes = 'Combined 135-boat Gold (68) + Silver (67) classification following the qualifying series.',
  updated_at = now()
WHERE id = 'eastern-seaboard-regatta-2026';

UPDATE public.asian_optimist_index_events
SET
  notes = 'Scores the Optimist Gold championship fleet only. SYSC Gold and Silver are ranking/pathway fleets, not a qualifying split of one championship fleet.',
  updated_at = now()
WHERE id = 'sysc-2026-gold';

UPDATE public.asian_optimist_index_events
SET
  notes = 'Scores the Optimist Gold championship fleet only. SNSC 2026 Gold and Silver raced on separate weekends as ranking/pathway fleets.',
  updated_at = now()
WHERE id = 'snsc-gold-sep-26-2026-09-11';

UPDATE public.asian_optimist_index_events
SET
  notes = 'Scores the published Optimist Gold sheet. No Optimist Silver sheet is published in SailorPath for this edition.',
  updated_at = now()
WHERE id = 'langkawi-international-regatta-perdana-2026';

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT
  'asian_optimist_index.split_fleet_rule',
  'asian_optimist_index_event',
  NULL,
  'Asian Optimist Index Gold/Silver rule',
  'Applied one Gold/Silver rule: combine qualifying-split fleets (LYSC 99, AUS Open 90, NZL Open 86, Eastern Seaboard 135, Kosmos 122) and keep ranking/pathway Gold fleets separate (SYSC, SNSC).',
  jsonb_build_object(
    'combined', jsonb_build_array(
      'lysc-2026-optimist-gold',
      '2026-musto-australian-optimist-championship-optimist-gold',
      '2026-toyota-new-zealand-optimist-national-championship-optimist-gold',
      'eastern-seaboard-regatta-2026',
      'roc-kosmos-2026-optimist'
    ),
    'gold_only_ranking_fleets', jsonb_build_array('sysc-2026-gold', 'snsc-gold-sep-26-2026-09-11'),
    'lysc_pdf', 'https://sailorpath.com/results/the-5th-lysc-2026-optimist-final.pdf',
    'aus_results', 'https://sailingresults.net/sa/results/overall.aspx?ID=82277.3',
    'nzl_results', 'https://www.sailwave.com/results/NPYC/2026%20Toyota%20NZ%20Optimist%20National%20Championships%20-%20Open%20Fleet.htm'
  ),
  'asian_index_refinement_20261227',
  now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'asian_optimist_index.split_fleet_rule'
    AND source = 'asian_index_refinement_20261227'
);

COMMIT;

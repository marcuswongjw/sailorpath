-- 2025 ILCA 4 Youth World Championships (Boys) - Cabrillo Beach Yacht Club, Los Angeles, USA
-- Source: https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html
-- Competitors: 140, Races: 12 (Q1-Q6 + F1-F6)
-- Note: Official PDF corroboration unavailable on 2025ilca4youth.ilca-worlds.org; verified directly against official Sailwave HTML.
BEGIN;

INSERT INTO public.regatta_events (
  id, name, slug, start_date, end_date, venue, organizer, classes,
  counts_for_ranking, is_selection_trial, schedule_summary, scoring_rules,
  nor_url, registration_url
) VALUES (
  '71ffd445-4272-5444-83b8-84f49c42f026',
  '2025 ILCA 4 Youth World Championships',
  '2025-ilca-4-youth-world-championships',
  '2025-07-19',
  '2025-07-26',
  'Cabrillo Beach Yacht Club, San Pedro, Los Angeles, USA',
  'International ILCA Association & Cabrillo Beach Yacht Club',
  '["ILCA 4"]'::jsonb,
  false,
  false,
  'Official Sailwave results published by ILCA Worlds (2025ilca4youth.ilca-worlds.org). 12 completed races (Q1-Q6 qualifying + F1-F6 finals) across Boys (140) and Girls (100) divisions.',
  'Low Point System with 1 discard (Appendix A). Qualifying & Final series.',
  'https://2025ilca4youth.ilca-worlds.org',
  'https://2025ilca4youth.ilca-worlds.org'
) ON CONFLICT (slug) DO UPDATE SET
  venue = EXCLUDED.venue,
  organizer = EXCLUDED.organizer,
  start_date = EXCLUDED.start_date,
  end_date = EXCLUDED.end_date,
  schedule_summary = EXCLUDED.schedule_summary,
  updated_at = NOW();

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division,
  race_count, geography, boat_class, entry_type, min_participants, max_participants,
  counts_for_ranking, venue, organizer, status, official_results_url, official_results_source_name
) VALUES (
  '0a5f34b6-17cd-518e-9db2-b1c939e2f094',
  (SELECT id FROM public.regatta_events WHERE slug = '2025-ilca-4-youth-world-championships'),
  '2025 ILCA 4 Youth World Championships (Boys)',
  '2025-ilca-4-youth-worlds-boys',
  '2025-07-19',
  '2025-07-26',
  140,
  'Boys',
  12,
  'USA',
  'ILCA 4',
  'individual',
  1,
  1,
  false,
  'Cabrillo Beach Yacht Club, San Pedro, Los Angeles, USA',
  'International ILCA Association & Cabrillo Beach Yacht Club',
  'published',
  'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html',
  'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)'
) ON CONFLICT (slug) DO UPDATE SET
  total_fleet_size = EXCLUDED.total_fleet_size,
  race_count = EXCLUDED.race_count,
  status = 'published',
  official_results_url = EXCLUDED.official_results_url,
  official_results_source_name = EXCLUDED.official_results_source_name,
  updated_at = NOW();

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'bd640017-c639-5757-99cf-cb834afc96db', 'Konstantinos Portosalte', 'ilca4-worlds25-gre-konstantinos-portosalte-bd6400', 'GRE 225861', 'GRE 225861',
  'N/A', 'GRE', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '54c9ccd1-50fa-5c0d-8994-0fda9888464f', 'bd640017-c639-5757-99cf-cb834afc96db', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Konstantinos Portosalte', 'GRE 225861', 'individual',
  1, 117.0, 46.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 225861. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a0a6c331-8398-5094-892a-41e0fca0332a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'bd640017-c639-5757-99cf-cb834afc96db', 'Konstantinos Portosalte', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 71.0, 'DSQ', true, '(71.0 DSQ)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd640017-c639-5757-99cf-cb834afc96db' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 10.0, NULL, false, '10.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BRA 217608'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '957117e7-e7a6-5c5a-ba61-0d6dee7fe70b', 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Erik Scheidt', 'BRA 217608', 'individual',
  2, 109.0, 77.0, 'M', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: BRA 217608. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'dfe8ebe5-5c2c-5959-bf7d-7425779c51af',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f', 'Erik Scheidt', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 32.0, NULL, true, '(32.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dd36c0ad-a674-5e8a-8bcf-300da49b4e0f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 3.0, NULL, false, '3.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '53781a21-a7d2-5353-9692-f25d85178cc3', 'Sadrihan Suer', 'ilca4-worlds25-tur-sadrihan-suer-53781a', 'TUR 210100', 'TUR 210100',
  'N/A', 'TUR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f2589d34-61ba-5d2b-bff2-6e8063dc287d', '53781a21-a7d2-5353-9692-f25d85178cc3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Sadrihan Suer', 'TUR 210100', 'individual',
  3, 106.0, 83.0, 'M', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: TUR 210100. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8181fc2b-8a37-50c6-ad19-136312e4c032',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '53781a21-a7d2-5353-9692-f25d85178cc3', 'Sadrihan Suer', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 23.0, NULL, true, '(23.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53781a21-a7d2-5353-9692-f25d85178cc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 2.0, NULL, false, '2.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a567ae1e-1c8f-5251-9392-69634f689f97', 'Emmanouil Anastasios Vomvylas', 'ilca4-worlds25-gre-emmanouil-anastasios-vomvylas-a567ae', 'GRE 223379', 'GRE 223379',
  'N/A', 'GRE', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'daa56b20-bdbd-506d-aa54-97702d8657ee', 'a567ae1e-1c8f-5251-9392-69634f689f97', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Emmanouil Anastasios Vomvylas', 'GRE 223379', 'individual',
  4, 142.0, 85.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 223379. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '7a68476c-2ceb-59fb-a886-3468383dcf35',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a567ae1e-1c8f-5251-9392-69634f689f97', 'Emmanouil Anastasios Vomvylas', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a567ae1e-1c8f-5251-9392-69634f689f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 57.0, NULL, true, '(57.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '6a0cd1fc-a315-5604-861f-837ac0fc4d75', 'Nathan Wehrle', 'ilca4-worlds25-fra-nathan-wehrle-6a0cd1', 'FRA 203863', 'FRA 203863',
  'N/A', 'FRA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f80b226c-a81b-5350-96bf-53f93f4590a4', '6a0cd1fc-a315-5604-861f-837ac0fc4d75', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Nathan Wehrle', 'FRA 203863', 'individual',
  5, 113.0, 86.0, 'M', 'FRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: FRA 203863. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '0bbf574d-533c-50bc-99d0-5df2b18b6558',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '6a0cd1fc-a315-5604-861f-837ac0fc4d75', 'Nathan Wehrle', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 27.0, NULL, true, '(27.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a0cd1fc-a315-5604-861f-837ac0fc4d75' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 4.0, NULL, false, '4.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'b4493df6-e41b-55c6-971a-0f2bcc772f1c', 'Nikko Palou', 'ilca4-worlds25-esp-nikko-palou-b4493d', 'ESP 225111', 'ESP 225111',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0c0746f8-b920-5d24-a496-52f0e99e109c', 'b4493df6-e41b-55c6-971a-0f2bcc772f1c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Nikko Palou', 'ESP 225111', 'individual',
  6, 121.0, 89.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 225111. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '5cc0c976-16e8-56cd-be5e-6a41278196b5',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'b4493df6-e41b-55c6-971a-0f2bcc772f1c', 'Nikko Palou', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 32.0, NULL, true, '(32.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b4493df6-e41b-55c6-971a-0f2bcc772f1c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 6.0, NULL, false, '6.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'GRE 226859'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '18dc2f5c-bbbc-584f-b267-79a81a8ae82c', '2c1d6eef-b58d-2022-5dcd-8aaab195538b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Stefanos Samaras', 'GRE 226859', 'individual',
  7, 154.0, 92.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 226859. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8689ce13-a24b-5e24-a5a7-46ff71e959f2',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '2c1d6eef-b58d-2022-5dcd-8aaab195538b', 'Stefanos Samaras', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2c1d6eef-b58d-2022-5dcd-8aaab195538b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 62.0, NULL, true, '(62.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'HKG 220790'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '1efbd4b8-343f-43e4-bcce-659e65a06e56';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0e434c67-725b-5365-836f-d34e4748764a', '1efbd4b8-343f-43e4-bcce-659e65a06e56', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Charalampos Velianitis', 'HKG 220790', 'individual',
  8, 179.0, 108.0, 'M', 'HKG',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: HKG 220790. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'af5ddb28-89ea-5239-b19d-37c4c5b65266',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1efbd4b8-343f-43e4-bcce-659e65a06e56', 'Charalampos Velianitis', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1efbd4b8-343f-43e4-bcce-659e65a06e56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 5.0, NULL, false, '5.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'c9b77298-6456-5f6b-b7e8-7cdb5214db64', 'Edi Jurman', 'ilca4-worlds25-cro-edi-jurman-c9b772', 'CRO 221179', 'CRO 221179',
  'N/A', 'CRO', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'bcf59b56-9071-524c-b085-cdf5b6f89fe1', 'c9b77298-6456-5f6b-b7e8-7cdb5214db64', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Edi Jurman', 'CRO 221179', 'individual',
  9, 168.0, 132.0, 'M', 'CRO',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: CRO 221179. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '0da63200-265b-55b6-8ba0-8063b214e4a1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c9b77298-6456-5f6b-b7e8-7cdb5214db64', 'Edi Jurman', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 36.0, NULL, true, '(36.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9b77298-6456-5f6b-b7e8-7cdb5214db64' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 23.0, NULL, false, '23.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SGP 222713'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '654f5e34-7470-558a-8b24-7db956a80e2f', 'd52d284f-c0d7-4a72-b86d-45c57b963c6c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Ian Goh', 'SGP 222713', 'individual',
  10, 181.0, 150.0, 'M', 'SGP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: SGP 222713. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '17ea49e5-8a69-5d1e-ba0b-ec96fa54649f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd52d284f-c0d7-4a72-b86d-45c57b963c6c', 'Ian Goh', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 31.0, NULL, true, '(31.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd52d284f-c0d7-4a72-b86d-45c57b963c6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 24.0, NULL, false, '24.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'b04732fd-dc00-5767-b8e9-67d034e3e5a3', 'Davide Bazzoni', 'ilca4-worlds25-usa-davide-bazzoni-b04732', 'USA 217341', 'USA 217341',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '15747fd2-b5c6-5c0a-91ae-49ce5c8dca4a', 'b04732fd-dc00-5767-b8e9-67d034e3e5a3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Davide Bazzoni', 'USA 217341', 'individual',
  11, 241.0, 170.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 217341. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3580a2a8-56c1-57d6-b9cf-4b0d657ff035',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'b04732fd-dc00-5767-b8e9-67d034e3e5a3', 'Davide Bazzoni', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b04732fd-dc00-5767-b8e9-67d034e3e5a3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 16.0, NULL, false, '16.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '400ed70f-7b4b-5707-b392-0199b0d7da9c', 'Tayfun Tï¿½rk', 'ilca4-worlds25-tur-tayfun-ti12rk-400ed7', 'TUR 211253', 'TUR 211253',
  'N/A', 'TUR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f3526b55-3f84-5c96-b4f2-6f9803236abb', '400ed70f-7b4b-5707-b392-0199b0d7da9c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tayfun Tï¿½rk', 'TUR 211253', 'individual',
  12, 228.0, 173.0, 'M', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: TUR 211253. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a4bc5569-de25-545a-8401-704a84c4a4d1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '400ed70f-7b4b-5707-b392-0199b0d7da9c', 'Tayfun Tï¿½rk', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 55.0, NULL, true, '(55.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '400ed70f-7b4b-5707-b392-0199b0d7da9c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 8.0, NULL, false, '8.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c', 'Toby Waggett', 'ilca4-worlds25-gbr-toby-waggett-ab909b', 'GBR 221318', 'GBR 221318',
  'N/A', 'GBR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '886c7d6c-dc03-542c-abe0-ff90c64092b8', 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Toby Waggett', 'GBR 221318', 'individual',
  13, 226.0, 177.0, 'M', 'GBR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GBR 221318. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '05e8a77d-9a2e-501f-bf0b-ac9ef88930e2',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c', 'Toby Waggett', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ab909bb7-d9cc-55a2-b0bb-d9f22d5a2f6c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 33.0, NULL, false, '33.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '020164cc-378d-5d6a-b65d-05c4bd609a7d', 'Alexandros Apiranthitis', 'ilca4-worlds25-gre-alexandros-apiranthitis-020164', 'GRE 223932', 'GRE 223932',
  'N/A', 'GRE', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9bdd1a03-0246-5d3c-86a5-796ea6da5c6f', '020164cc-378d-5d6a-b65d-05c4bd609a7d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alexandros Apiranthitis', 'GRE 223932', 'individual',
  14, 246.0, 190.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 223932. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3b408d08-9acf-5475-9933-156628e1fbe8',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '020164cc-378d-5d6a-b65d-05c4bd609a7d', 'Alexandros Apiranthitis', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 56.0, NULL, true, '(56.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '020164cc-378d-5d6a-b65d-05c4bd609a7d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 11.0, NULL, false, '11.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'baef9a90-78d9-58d3-9aa5-0cda821af0dd', 'Sinan Uslu', 'ilca4-worlds25-tur-sinan-uslu-baef9a', 'TUR 213048', 'TUR 213048',
  'N/A', 'TUR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '30d5d039-2795-5e38-b082-c5d25f7de6ea', 'baef9a90-78d9-58d3-9aa5-0cda821af0dd', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Sinan Uslu', 'TUR 213048', 'individual',
  15, 237.0, 192.0, 'M', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: TUR 213048. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '0d5805df-2dba-5f8b-90e3-80ffc751800f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'baef9a90-78d9-58d3-9aa5-0cda821af0dd', 'Sinan Uslu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'baef9a90-78d9-58d3-9aa5-0cda821af0dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 26.0, NULL, false, '26.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1d1bc253-3919-5055-b809-5667aceaf54d', 'Eleftherios Tsoukatos', 'ilca4-worlds25-gre-eleftherios-tsoukatos-1d1bc2', 'GRE 223550', 'GRE 223550',
  'N/A', 'GRE', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9d8292b4-d687-5838-b13c-399d7a85cc52', '1d1bc253-3919-5055-b809-5667aceaf54d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Eleftherios Tsoukatos', 'GRE 223550', 'individual',
  16, 250.0, 192.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 223550. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'bfb6a072-0b97-56ca-b665-9cf9b5902a70',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1d1bc253-3919-5055-b809-5667aceaf54d', 'Eleftherios Tsoukatos', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 58.0, NULL, true, '(58.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1d1bc253-3919-5055-b809-5667aceaf54d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 38.0, NULL, false, '38.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'GRE 217282'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '81da8f62-8f6d-5f9c-9942-a423ca50f752';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '34da5b88-68c5-52e2-b937-20f6d5f8aec7', '81da8f62-8f6d-5f9c-9942-a423ca50f752', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Iason Panagopoulos', 'GRE 217282', 'individual',
  17, 244.0, 197.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 217282. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3fa78554-39b2-55dc-b3d1-62fc94acc115',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '81da8f62-8f6d-5f9c-9942-a423ca50f752', 'Iason Panagopoulos', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81da8f62-8f6d-5f9c-9942-a423ca50f752' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 7.0, NULL, false, '7.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'GRE 211900'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6fc1dd39-f11b-5daa-be7c-22a888b44c11', 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Giorgos Bougiouris', 'GRE 211900', 'individual',
  18, 271.0, 211.0, 'M', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GRE 211900. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '08682967-5d5a-5163-b0d7-4a71e61a73cc',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f', 'Giorgos Bougiouris', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 60.0, NULL, true, '(60.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd3cead9c-2ffb-ddce-b4b5-74d5cdf9152f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 25.0, NULL, false, '25.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'HKG 191713'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'ad785bc0-da18-41e2-aa35-f8d90af36153';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9d83f6d0-d12e-5e6b-95f4-9913b534dbdc', 'ad785bc0-da18-41e2-aa35-f8d90af36153', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tiago Cheng De Villemor Salgado', 'HKG 191713', 'individual',
  19, 262.0, 212.0, 'M', 'HKG',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: HKG 191713. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8c1733ef-afce-56e7-b6e9-a39ec36fc6f5',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'ad785bc0-da18-41e2-aa35-f8d90af36153', 'Tiago Cheng De Villemor Salgado', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ad785bc0-da18-41e2-aa35-f8d90af36153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 15.0, NULL, false, '15.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SUI 224698'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'e47e2468-a471-05fc-46bd-5b591acd1a30';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e33cd713-d72f-5eb7-bdd7-23c3fd68b399', 'e47e2468-a471-05fc-46bd-5b591acd1a30', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Leo Gosling', 'SUI 224698', 'individual',
  20, 266.0, 213.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: SUI 224698. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a78681ed-9cab-5ea1-bb3d-1f4240851e52',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'e47e2468-a471-05fc-46bd-5b591acd1a30', 'Leo Gosling', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e47e2468-a471-05fc-46bd-5b591acd1a30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 53.0, NULL, true, '(53.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '5bdd3c6c-716b-5ab5-a1e3-9750770195cd', 'Alessandro Maria Massironi', 'ilca4-worlds25-ita-alessandro-maria-massironi-5bdd3c', 'ITA 220284', 'ITA 220284',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '41136dba-e85f-5b3a-99d7-691ff3a33f43', '5bdd3c6c-716b-5ab5-a1e3-9750770195cd', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alessandro Maria Massironi', 'ITA 220284', 'individual',
  21, 295.0, 224.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 220284. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '79eabf44-6f0f-522a-8538-e45c9011d624',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '5bdd3c6c-716b-5ab5-a1e3-9750770195cd', 'Alessandro Maria Massironi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 71.0, 'DSQ', true, '(71.0 DSQ)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bdd3c6c-716b-5ab5-a1e3-9750770195cd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 30.0, NULL, false, '30.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '0eb8dbd0-fb24-53ae-9884-5ebc1606adca', 'Felipe Fridrich', 'ilca4-worlds25-bra-felipe-fridrich-0eb8db', 'BRA 219909', 'BRA 219909',
  'N/A', 'BRA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4fead240-62a2-5ec4-967e-852b497b516d', '0eb8dbd0-fb24-53ae-9884-5ebc1606adca', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Felipe Fridrich', 'BRA 219909', 'individual',
  22, 282.0, 237.0, 'M', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: BRA 219909. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1fc0f0bf-2aed-5afc-81be-666ca950aaa8',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '0eb8dbd0-fb24-53ae-9884-5ebc1606adca', 'Felipe Fridrich', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0eb8dbd0-fb24-53ae-9884-5ebc1606adca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 13.0, NULL, false, '13.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 220011'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '49187380-5b01-020c-10af-43148781c4d6';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e6df76e3-878c-5dc7-a8e8-b4d74f6dcce3', '49187380-5b01-020c-10af-43148781c4d6', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Timothy Liu', 'USA 220011', 'individual',
  23, 291.0, 243.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 220011. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'aab45322-963f-564a-bceb-2f11bd9a373b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '49187380-5b01-020c-10af-43148781c4d6', 'Timothy Liu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 48.0, NULL, true, '(48.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '49187380-5b01-020c-10af-43148781c4d6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 31.0, NULL, false, '31.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454', 'Salvador Marchena Ortega', 'ilca4-worlds25-per-salvador-marchena-ortega-f3ecbd', 'PER 204577', 'PER 204577',
  'N/A', 'PER', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b097e80e-5c29-5c4b-9f68-9f30cad2dc4c', 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Salvador Marchena Ortega', 'PER 204577', 'individual',
  24, 298.0, 244.0, 'M', 'PER',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: PER 204577. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'cbe6b41f-35c8-5f2c-aca4-4fc82e6c3947',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454', 'Salvador Marchena Ortega', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 54.0, NULL, true, '(54.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3ecbdc7-dd94-5ab8-80cd-6b39ff2fd454' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 20.0, NULL, false, '20.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'PUR 213488'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9e1dbeb5-5fea-514c-a4bf-3444c666da43', '3f26a6aa-e627-50c8-8d6c-10fcc3a73318', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Fabian Collazo', 'PUR 213488', 'individual',
  25, 318.0, 248.0, 'M', 'PUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: PUR 213488. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'd7ffb970-5a3d-5b0f-b9fd-678679856680',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '3f26a6aa-e627-50c8-8d6c-10fcc3a73318', 'Fabian Collazo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 70.0, NULL, true, '(70.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3f26a6aa-e627-50c8-8d6c-10fcc3a73318' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 21.0, NULL, false, '21.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'TUR 224271'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9aa3b628-429d-57e7-abe3-fe518bd1eb92', '362707cd-01e1-b09e-4b1c-9f3be9e514f1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Arel Hangul', 'TUR 224271', 'individual',
  26, 307.0, 253.0, 'M', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: TUR 224271. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '26b9aa8c-5470-5f74-ade4-dc7e95cfffb6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '362707cd-01e1-b09e-4b1c-9f3be9e514f1', 'Arel Hangul', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 54.0, NULL, true, '(54.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '362707cd-01e1-b09e-4b1c-9f3be9e514f1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 9.0, NULL, false, '9.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'c9f572a5-8cf2-55f9-bc06-b756f56c3a78', 'Carlos Casanueva', 'ilca4-worlds25-esp-carlos-casanueva-c9f572', 'ESP 217792', 'ESP 217792',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4b76d78c-0617-5735-bffb-324f15c01348', 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Carlos Casanueva', 'ESP 217792', 'individual',
  27, 314.0, 258.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 217792. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'dca2812c-a3ee-54cf-aa59-cadef55b9651',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c9f572a5-8cf2-55f9-bc06-b756f56c3a78', 'Carlos Casanueva', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 56.0, NULL, true, '(56.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9f572a5-8cf2-55f9-bc06-b756f56c3a78' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 19.0, NULL, false, '19.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'b3b20de4-7df1-588d-abc3-e0e5af764407', 'Gabriele Antoniazzi', 'ilca4-worlds25-ita-gabriele-antoniazzi-b3b20d', 'ITA 224595', 'ITA 224595',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd0a7fbea-d66c-51af-9010-a31c6ee82b76', 'b3b20de4-7df1-588d-abc3-e0e5af764407', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Gabriele Antoniazzi', 'ITA 224595', 'individual',
  28, 307.3, 259.3, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 224595. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '925209e5-39a0-53d3-8887-7b0d6bc91143',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'b3b20de4-7df1-588d-abc3-e0e5af764407', 'Gabriele Antoniazzi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 48.0, NULL, true, '(48.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 18.3, 'RDG8-10', false, '18.3 RDG8-10'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3b20de4-7df1-588d-abc3-e0e5af764407' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 27.0, NULL, false, '27.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1cd70f24-fddf-5f6e-9dae-28fc120690eb', 'Han Eroglu', 'ilca4-worlds25-tur-han-eroglu-1cd70f', 'TUR 219462', 'TUR 219462',
  'N/A', 'TUR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f908d67f-3f2d-5af2-8593-6373aa393fe4', '1cd70f24-fddf-5f6e-9dae-28fc120690eb', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Han Eroglu', 'TUR 219462', 'individual',
  29, 311.0, 260.0, 'M', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: TUR 219462. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'c2f54033-c680-5088-acf8-91bcfc957279',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1cd70f24-fddf-5f6e-9dae-28fc120690eb', 'Han Eroglu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 51.0, NULL, true, '(51.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1cd70f24-fddf-5f6e-9dae-28fc120690eb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 46.0, NULL, false, '46.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '2efc3529-6fcc-5206-8239-d79e0133f62a', 'Edoardo Tripodi', 'ilca4-worlds25-ita-edoardo-tripodi-2efc35', 'ITA 220293', 'ITA 220293',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'a4ffe902-4c08-599c-9886-30456999c4b3', '2efc3529-6fcc-5206-8239-d79e0133f62a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Edoardo Tripodi', 'ITA 220293', 'individual',
  30, 317.0, 261.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 220293. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'e411e5b7-5924-5e10-907a-597cd7da154b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '2efc3529-6fcc-5206-8239-d79e0133f62a', 'Edoardo Tripodi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2efc3529-6fcc-5206-8239-d79e0133f62a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 56.0, NULL, true, '(56.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '4f8824cf-3ec4-5f83-b618-f5f6fb424eff', 'Jacob Artof', 'ilca4-worlds25-usa-jacob-artof-4f8824', 'USA 207163', 'USA 207163',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '64a51335-21f9-5a7c-aee9-080354c62ded', '4f8824cf-3ec4-5f83-b618-f5f6fb424eff', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Jacob Artof', 'USA 207163', 'individual',
  31, 315.0, 268.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 207163. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'b6ba9823-b7aa-545b-89d6-f3a7bc220034',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '4f8824cf-3ec4-5f83-b618-f5f6fb424eff', 'Jacob Artof', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8824cf-3ec4-5f83-b618-f5f6fb424eff' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 18.0, NULL, false, '18.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '5bce038a-f66f-504f-99c6-35156ef7fc62', 'Davide Cafagna', 'ilca4-worlds25-ita-davide-cafagna-5bce03', 'ITA 224075', 'ITA 224075',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd71101c4-abb6-5831-ab81-81e287a30a4d', '5bce038a-f66f-504f-99c6-35156ef7fc62', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Davide Cafagna', 'ITA 224075', 'individual',
  32, 348.0, 277.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 224075. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a567fbe3-67ce-5cc7-aca7-3520a2a49cc3',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '5bce038a-f66f-504f-99c6-35156ef7fc62', 'Davide Cafagna', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5bce038a-f66f-504f-99c6-35156ef7fc62' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 17.0, NULL, false, '17.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '6a188a3d-3eb1-57eb-99a4-80d53fb03862', 'Alessio Nessi', 'ilca4-worlds25-ita-alessio-nessi-6a188a', 'ITA 225381', 'ITA 225381',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e2e2206b-3971-5a50-b7fe-9541ce46d822', '6a188a3d-3eb1-57eb-99a4-80d53fb03862', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alessio Nessi', 'ITA 225381', 'individual',
  33, 357.0, 286.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 225381. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '236330cc-e0a0-5f0e-ac33-0d23488bb262',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '6a188a3d-3eb1-57eb-99a4-80d53fb03862', 'Alessio Nessi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6a188a3d-3eb1-57eb-99a4-80d53fb03862' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 12.0, NULL, false, '12.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 226921'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '03b1c0d1-9d43-511c-a80a-f28739921e88', '98a861a0-7bbd-4f2e-8688-d82e9bd86bde', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Leonardo Grossi', 'ITA 226921', 'individual',
  34, 357.0, 303.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 226921. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '61fb8c1e-cd33-5318-a94a-92c2f3fcc164',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '98a861a0-7bbd-4f2e-8688-d82e9bd86bde', 'Leonardo Grossi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 54.0, NULL, true, '(54.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '98a861a0-7bbd-4f2e-8688-d82e9bd86bde' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 34.0, NULL, false, '34.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 216224'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'fa712ed9-3916-54b5-a3cd-2a6320a171d9', '87b5a49b-135e-5b1f-82f2-ea37b3c109ed', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Thomas Cooper', 'AUS 216224', 'individual',
  35, 365.0, 306.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: AUS 216224. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '9e057d6a-04bf-5df3-b54c-20bdd01ddb14',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '87b5a49b-135e-5b1f-82f2-ea37b3c109ed', 'Thomas Cooper', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 59.0, NULL, true, '(59.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '87b5a49b-135e-5b1f-82f2-ea37b3c109ed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 52.0, NULL, false, '52.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '469a4a95-dadc-5661-83d9-37b535648c0d', 'Kousei Hatter', 'ilca4-worlds25-usa-kousei-hatter-469a4a', 'USA 210663', 'USA 210663',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '36885c7e-f813-51ae-b989-2af1ccf0df12', '469a4a95-dadc-5661-83d9-37b535648c0d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Kousei Hatter', 'USA 210663', 'individual',
  36, 378.0, 309.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 210663. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '6ffbfce9-0ac6-51db-9e41-f864f712610a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '469a4a95-dadc-5661-83d9-37b535648c0d', 'Kousei Hatter', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 69.0, NULL, true, '(69.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469a4a95-dadc-5661-83d9-37b535648c0d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 44.0, NULL, false, '44.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d', 'David Cabrita', 'ilca4-worlds25-por-david-cabrita-d28a45', 'POR 222820', 'POR 222820',
  'N/A', 'POR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '285747f5-5405-5031-8e33-a5bc6fbf6fbc', 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'David Cabrita', 'POR 222820', 'individual',
  37, 380.0, 309.0, 'M', 'POR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: POR 222820. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '9f6c4902-c2a8-5e05-bb40-83d5b8c48076',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d', 'David Cabrita', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd28a45b3-24c5-5493-8e48-3e0c5ccdec4d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 39.0, NULL, false, '39.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '56405220-ee65-5b75-83c3-b53660a7512a', 'Juan Fco Chumilla', 'ilca4-worlds25-esp-juan-fco-chumilla-564052', 'ESP 225053', 'ESP 225053',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '71be256e-2d83-567e-b740-ffdd14bc0ef6', '56405220-ee65-5b75-83c3-b53660a7512a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Juan Fco Chumilla', 'ESP 225053', 'individual',
  38, 380.0, 312.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 225053. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '58f65e8a-82eb-574a-a63e-869e7135bf61',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '56405220-ee65-5b75-83c3-b53660a7512a', 'Juan Fco Chumilla', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 68.0, NULL, true, '(68.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '56405220-ee65-5b75-83c3-b53660a7512a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 1.0, NULL, false, '1.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BRA 223189'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '79ebd511-8699-b497-8d9c-b5cec2813307';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '2d846c07-367e-547c-b1fb-75e17cb82c31', '79ebd511-8699-b497-8d9c-b5cec2813307', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Teodoro Guadagnin', 'BRA 223189', 'individual',
  39, 383.0, 312.0, 'M', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: BRA 223189. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '508c0746-c373-5bf8-a41b-90c86aeb23db',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '79ebd511-8699-b497-8d9c-b5cec2813307', 'Teodoro Guadagnin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79ebd511-8699-b497-8d9c-b5cec2813307' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 55.0, NULL, false, '55.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'fe453ef4-d4e5-5c93-b980-9dd8183e05bf', 'Kaya Osman Uner', 'ilca4-worlds25-gbr-kaya-osman-uner-fe453e', 'GBR 225056', 'GBR 225056',
  'N/A', 'GBR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '72df6a77-cbbe-5e91-8726-227c30d5cdad', 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Kaya Osman Uner', 'GBR 225056', 'individual',
  40, 379.0, 322.0, 'M', 'GBR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GBR 225056. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a4e258e9-9434-54d0-b9c4-51857daf0e57',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'fe453ef4-d4e5-5c93-b980-9dd8183e05bf', 'Kaya Osman Uner', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 57.0, NULL, true, '(57.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fe453ef4-d4e5-5c93-b980-9dd8183e05bf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 29.0, NULL, false, '29.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'bf4a392a-4010-5907-a7f3-a308518e0bc3', 'Oliver Holt', 'ilca4-worlds25-usa-oliver-holt-bf4a39', 'USA 216161', 'USA 216161',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '50f286e1-c3ea-5fa0-918a-19b50635569d', 'bf4a392a-4010-5907-a7f3-a308518e0bc3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Oliver Holt', 'USA 216161', 'individual',
  41, 388.0, 325.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 216161. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'dfef0b95-f04a-53a5-ad70-d8eb3c96d8dd',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'bf4a392a-4010-5907-a7f3-a308518e0bc3', 'Oliver Holt', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 63.0, NULL, true, '(63.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bf4a392a-4010-5907-a7f3-a308518e0bc3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 35.0, NULL, false, '35.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 218726'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '16434c69-3db0-5d43-b93a-b1ba81b3b457', 'e4af1b88-72c6-12c0-77f1-d408dbe160b1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Marco Emanuele Aloisi', 'ITA 218726', 'individual',
  42, 392.0, 331.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 218726. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'e99294d9-c1a2-52ae-b4e4-ae0e07814bca',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'e4af1b88-72c6-12c0-77f1-d408dbe160b1', 'Marco Emanuele Aloisi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 61.0, NULL, true, '(61.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e4af1b88-72c6-12c0-77f1-d408dbe160b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 28.0, NULL, false, '28.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '8c5d236e-0428-5027-8240-29a7c48e66fc', 'Gervasio Ferraz', 'ilca4-worlds25-esp-gervasio-ferraz-8c5d23', 'ESP 221648', 'ESP 221648',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '19615ccb-e5fe-5f1c-8e36-490b7a436d4a', '8c5d236e-0428-5027-8240-29a7c48e66fc', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Gervasio Ferraz', 'ESP 221648', 'individual',
  43, 402.0, 334.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 221648. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '2f4d20d5-b03b-5a3c-b134-79ea68ac8ebe',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '8c5d236e-0428-5027-8240-29a7c48e66fc', 'Gervasio Ferraz', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 68.0, NULL, true, '(68.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c5d236e-0428-5027-8240-29a7c48e66fc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 49.0, NULL, false, '49.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 224604'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '3cef8f8b-47a2-5aa1-8e04-16ed99ee3cdd', 'a4184509-f20c-997d-eb3b-ea6c9700b94f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Enrico Morina', 'ITA 224604', 'individual',
  44, 402.0, 335.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 224604. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'ba741359-0c71-550a-b81c-e70dc1878f0b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a4184509-f20c-997d-eb3b-ea6c9700b94f', 'Enrico Morina', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4184509-f20c-997d-eb3b-ea6c9700b94f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 45.0, NULL, false, '45.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '7ae35356-ff74-5215-8e55-dc52ba7e925e', 'Alessandro Mazzi', 'ilca4-worlds25-usa-alessandro-mazzi-7ae353', 'USA 223313', 'USA 223313',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '385f9390-14ad-52a3-ab34-e9668002b7e5', '7ae35356-ff74-5215-8e55-dc52ba7e925e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alessandro Mazzi', 'USA 223313', 'individual',
  45, 402.0, 343.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 223313. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '41d1a2c4-50b9-543e-b657-1ec3de099164',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '7ae35356-ff74-5215-8e55-dc52ba7e925e', 'Alessandro Mazzi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 59.0, NULL, true, '(59.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7ae35356-ff74-5215-8e55-dc52ba7e925e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 47.0, NULL, false, '47.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 216831'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'b7214229-e97e-4c39-b342-cc4e99ff0623';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '88622e95-f8aa-5762-9c72-d9cae77a7fab', 'b7214229-e97e-4c39-b342-cc4e99ff0623', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Che Liu', 'CHN 216831', 'individual',
  46, 421.0, 353.0, 'M', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: CHN 216831. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8dadc649-bab9-52e8-b5c8-fb05dc8a7be8',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'b7214229-e97e-4c39-b342-cc4e99ff0623', 'Che Liu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b7214229-e97e-4c39-b342-cc4e99ff0623' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 68.0, NULL, true, '(68.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ESP 225924'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '692b63e3-b854-013a-be54-27f0100d19fe';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'db0c4fc2-e48e-5051-8fe4-9aa6905ea06b', '692b63e3-b854-013a-be54-27f0100d19fe', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Vincent Krueger Amengual', 'ESP 225924', 'individual',
  47, 431.0, 368.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 225924. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a16dbd3d-4e25-52ed-8025-6769961fd7b9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '692b63e3-b854-013a-be54-27f0100d19fe', 'Vincent Krueger Amengual', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 63.0, NULL, true, '(63.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '692b63e3-b854-013a-be54-27f0100d19fe' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 60.0, NULL, false, '60.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'b0326934-c8f8-5e40-83b9-8628e5a17d0a', 'Eolann Miles', 'ilca4-worlds25-irl-eolann-miles-b03269', 'IRL 223479', 'IRL 223479',
  'N/A', 'IRL', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'cdf118ea-254e-52bf-a7a6-079f8250cfe0', 'b0326934-c8f8-5e40-83b9-8628e5a17d0a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Eolann Miles', 'IRL 223479', 'individual',
  48, 436.0, 369.0, 'M', 'IRL',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: IRL 223479. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'f29d4aeb-96a7-5bad-afaf-456d34e82de4',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'b0326934-c8f8-5e40-83b9-8628e5a17d0a', 'Eolann Miles', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b0326934-c8f8-5e40-83b9-8628e5a17d0a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 64.0, NULL, false, '64.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SUI 217597'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '796052b6-a021-5806-af78-1ec718b5f153';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6cd657a8-5cb7-55ad-9628-23585218ff94', '796052b6-a021-5806-af78-1ec718b5f153', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Edward Hirsch', 'SUI 217597', 'individual',
  49, 434.0, 369.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: SUI 217597. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'fafcd954-35f3-59cb-b9b3-a9ce29e5ff33',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '796052b6-a021-5806-af78-1ec718b5f153', 'Edward Hirsch', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '796052b6-a021-5806-af78-1ec718b5f153' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 36.0, NULL, false, '36.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a26c4713-1ba4-57c0-95df-f8a7cf923ea9', 'ï¿½ngel Peï¿½alver Pï¿½rraga', 'ilca4-worlds25-esp-i12ngel-pei12alver-pi12rraga-a26c47', 'ESP 225412', 'ESP 225412',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '53c5eb4f-08c1-5980-acf2-551f7e7516e6', 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'ï¿½ngel Peï¿½alver Pï¿½rraga', 'ESP 225412', 'individual',
  50, 437.0, 372.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 225412. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'd33f2029-2c43-5db5-b703-4042c1d2d529',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a26c4713-1ba4-57c0-95df-f8a7cf923ea9', 'ï¿½ngel Peï¿½alver Pï¿½rraga', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a26c4713-1ba4-57c0-95df-f8a7cf923ea9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 40.0, NULL, false, '40.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'JPN 217070'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '50f22e21-4d0f-5e2f-8fa5-762fc86776ea', 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Shogo Iwanami', 'JPN 217070', 'individual',
  51, 437.0, 372.0, 'M', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: JPN 217070. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'ac7946b0-58d7-50d3-82aa-7525857b2263',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4', 'Shogo Iwanami', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f82fbd5f-8a5e-4d7c-95a1-b8fb6a2f1db4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 51.0, NULL, false, '51.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '354491ff-1f8f-5eb6-9908-4ba467a38561', 'Joan Mas Mas', 'ilca4-worlds25-esp-joan-mas-mas-354491', 'ESP 216308', 'ESP 216308',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '795a379c-1e2c-5328-88ba-fc7ebf1a0363', '354491ff-1f8f-5eb6-9908-4ba467a38561', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Joan Mas Mas', 'ESP 216308', 'individual',
  52, 444.0, 373.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ESP 216308. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1ceede60-f7de-5d2d-a1d9-07d9aa29b629',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '354491ff-1f8f-5eb6-9908-4ba467a38561', 'Joan Mas Mas', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '354491ff-1f8f-5eb6-9908-4ba467a38561' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 37.0, NULL, false, '37.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 225438'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '469939e8-2215-51ea-afa9-bbc6d1157143';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '2d1f251e-d054-5416-ad58-6d498edb3434', '469939e8-2215-51ea-afa9-bbc6d1157143', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Callum Simmons', 'AUS 225438', 'individual',
  53, 440.0, 374.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: AUS 225438. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '4ad4144d-3e51-5554-a95e-91ab43978c84',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '469939e8-2215-51ea-afa9-bbc6d1157143', 'Callum Simmons', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 66.0, NULL, true, '(66.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '469939e8-2215-51ea-afa9-bbc6d1157143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 59.0, NULL, false, '59.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'THA 225985'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '735e74cd-7ea1-473f-bd4f-c181e97fa781';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0e287526-65a3-512b-a754-e29b6df24984', '735e74cd-7ea1-473f-bd4f-c181e97fa781', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Darwin Hsu', 'THA 225985', 'individual',
  54, 448.0, 377.0, 'M', 'THA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: THA 225985. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'cb652d2e-5a4c-517d-8f44-327bcb7bbbe4',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '735e74cd-7ea1-473f-bd4f-c181e97fa781', 'Darwin Hsu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '735e74cd-7ea1-473f-bd4f-c181e97fa781' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 71.0, 'DNC', true, '(71.0 DNC)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SGP 221062'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '8413583a-8ae2-519f-92a4-9669df5e06d0', 'd7ce117b-5c64-40ea-86bd-79a7a73bb833', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Austin Yeo', 'SGP 221062', 'individual',
  55, 450.0, 381.0, 'M', 'SGP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: SGP 221062. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '85954511-8be8-543b-a7c2-7e0995851aca',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd7ce117b-5c64-40ea-86bd-79a7a73bb833', 'Austin Yeo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 69.0, NULL, true, '(69.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7ce117b-5c64-40ea-86bd-79a7a73bb833' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 41.0, NULL, false, '41.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '3776a4e3-284e-5e48-9222-26e4c898e1e1', 'Filippo Bassano', 'ilca4-worlds25-ita-filippo-bassano-3776a4', 'ITA 219223', 'ITA 219223',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '27124f51-5b41-5ab8-ac50-0cac95613dc6', '3776a4e3-284e-5e48-9222-26e4c898e1e1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Filippo Bassano', 'ITA 219223', 'individual',
  56, 454.0, 383.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: ITA 219223. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '348196a5-2cf8-5ddc-86e7-9d3e39f372ca',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '3776a4e3-284e-5e48-9222-26e4c898e1e1', 'Filippo Bassano', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 71.0, 'DNF', true, '(71.0 DNF)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3776a4e3-284e-5e48-9222-26e4c898e1e1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 63.0, NULL, false, '63.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'c257dfe9-b898-59df-9246-5498310bbf94', 'Kaden Virag', 'ilca4-worlds25-usa-kaden-virag-c257df', 'USA 220952', 'USA 220952',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'a41745da-19dd-5a7d-8593-f2a5f553cb1c', 'c257dfe9-b898-59df-9246-5498310bbf94', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Kaden Virag', 'USA 220952', 'individual',
  57, 454.0, 383.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 220952. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '627a9807-3832-5e63-b41a-fef0e977926c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c257dfe9-b898-59df-9246-5498310bbf94', 'Kaden Virag', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c257dfe9-b898-59df-9246-5498310bbf94' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 42.0, NULL, false, '42.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 224223'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '776962e4-2654-5752-8638-d080186ae8dc', 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Wilbur Bright', 'AUS 224223', 'individual',
  58, 455.0, 384.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: AUS 224223. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '0333e3e5-17fd-5d6f-b6ea-afabde67ca68',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'bd4e7fae-3f4b-5edc-9a56-1164fed5486c', 'Wilbur Bright', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bd4e7fae-3f4b-5edc-9a56-1164fed5486c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 14.0, NULL, false, '14.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 222145'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd836f3ae-40f5-5fd3-866b-f7fea0555e09', 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Charles Julien', 'USA 222145', 'individual',
  59, 451.0, 385.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 222145. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'fb26415c-e5ad-52af-ba87-c2255d8244ce',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c523def4-c991-1dbb-d6ba-1c9ed8a8b513', 'Charles Julien', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 66.0, NULL, true, '(66.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c523def4-c991-1dbb-d6ba-1c9ed8a8b513' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 61.0, NULL, false, '61.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SUI 225747'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'de0a71d9-8633-46bd-b54a-267f7611b87c';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd4a4ab3d-c139-59d4-b498-959f78503bee', 'de0a71d9-8633-46bd-b54a-267f7611b87c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Yann Van De Vyver', 'SUI 225747', 'individual',
  60, 465.0, 394.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: SUI 225747. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '55d4b5ac-34e2-54e1-b014-456a12c09ebc',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'de0a71d9-8633-46bd-b54a-267f7611b87c', 'Yann Van De Vyver', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'de0a71d9-8633-46bd-b54a-267f7611b87c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 32.0, NULL, false, '32.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SGP 225176'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'ca98c637-aebd-4f38-81c7-80345846c93a';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '86b07bca-c15d-5389-ad2a-886439733020', 'ca98c637-aebd-4f38-81c7-80345846c93a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Nigel Tan', 'SGP 225176', 'individual',
  61, 469.0, 400.0, 'M', 'SGP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: SGP 225176. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '0a697bb8-a6d1-55e7-ad39-c7803fb13cbe',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'ca98c637-aebd-4f38-81c7-80345846c93a', 'Nigel Tan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ca98c637-aebd-4f38-81c7-80345846c93a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 69.0, NULL, true, '(69.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd7a83b00-4014-5a92-b366-6c4762dbeaae', 'Thomas Semmens', 'ilca4-worlds25-gbr-thomas-semmens-d7a83b', 'GBR 224335', 'GBR 224335',
  'N/A', 'GBR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '27377ec8-8a60-5286-975a-c8db11a02687', 'd7a83b00-4014-5a92-b366-6c4762dbeaae', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Thomas Semmens', 'GBR 224335', 'individual',
  62, 474.0, 405.0, 'M', 'GBR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: GBR 224335. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '13a0b6f4-8166-517b-822f-4dbb6771234c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd7a83b00-4014-5a92-b366-6c4762dbeaae', 'Thomas Semmens', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 69.0, NULL, true, '(69.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7a83b00-4014-5a92-b366-6c4762dbeaae' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 65.0, NULL, false, '65.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CRO 211911'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '6319fbd0-3101-ffe8-5ce5-105409537ff6';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '5488c225-1b82-5ad7-874c-26318960ab4f', '6319fbd0-3101-ffe8-5ce5-105409537ff6', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Lorenzo Bertolino', 'CRO 211911', 'individual',
  63, 485.0, 414.0, 'M', 'CRO',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: CRO 211911. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '158fdffc-56ce-5424-9e61-e72db6620649',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '6319fbd0-3101-ffe8-5ce5-105409537ff6', 'Lorenzo Bertolino', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6319fbd0-3101-ffe8-5ce5-105409537ff6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 66.0, NULL, false, '66.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '86a0a2de-b7c8-5432-add2-c003ba52c2b8', 'Tom Ellul', 'ilca4-worlds25-mlt-tom-ellul-86a0a2', 'MLT 220613', 'MLT 220613',
  'N/A', 'MLT', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'adeef6ac-6cea-547f-8816-c8c5bbc6332b', '86a0a2de-b7c8-5432-add2-c003ba52c2b8', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tom Ellul', 'MLT 220613', 'individual',
  64, 501.0, 434.0, 'M', 'MLT',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: MLT 220613. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1fb6047d-2a0f-5e34-a2f5-b9ee1c14338d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '86a0a2de-b7c8-5432-add2-c003ba52c2b8', 'Tom Ellul', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '86a0a2de-b7c8-5432-add2-c003ba52c2b8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 50.0, NULL, false, '50.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '4e1da63c-3fae-5e4b-90f2-99d463301f3c', 'Emilio Bocanegra Lopez', 'ilca4-worlds25-usa-emilio-bocanegra-lopez-4e1da6', 'USA 181272', 'USA 181272',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '00718e76-c9e9-534b-9e64-5fc44d8b4394', '4e1da63c-3fae-5e4b-90f2-99d463301f3c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Emilio Bocanegra Lopez', 'USA 181272', 'individual',
  65, 499.0, 437.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 181272. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '77b9022b-a168-51e8-b221-4a2d1833d673',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '4e1da63c-3fae-5e4b-90f2-99d463301f3c', 'Emilio Bocanegra Lopez', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 62.0, NULL, true, '(62.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4e1da63c-3fae-5e4b-90f2-99d463301f3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 54.0, NULL, false, '54.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'c2f8965e-5004-56ed-bbc3-d983dc95629a', 'Alan Mathisson', 'ilca4-worlds25-uru-alan-mathisson-c2f896', 'URU 216139', 'URU 216139',
  'N/A', 'URU', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '78bca07f-c212-521e-b5b3-4ba6b29bb078', 'c2f8965e-5004-56ed-bbc3-d983dc95629a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alan Mathisson', 'URU 216139', 'individual',
  66, 503.0, 438.0, 'M', 'URU',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: URU 216139. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '2dbf9292-9cdc-5e50-92bb-ac3289c6443b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c2f8965e-5004-56ed-bbc3-d983dc95629a', 'Alan Mathisson', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2f8965e-5004-56ed-bbc3-d983dc95629a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 43.0, NULL, false, '43.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '14f3c39a-577f-5d07-9c80-962cd9efa10f', 'Finnegan Cox', 'ilca4-worlds25-usa-finnegan-cox-14f3c3', 'USA 199393', 'USA 199393',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '661878b3-896d-5042-b7fc-599713e85185', '14f3c39a-577f-5d07-9c80-962cd9efa10f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Finnegan Cox', 'USA 199393', 'individual',
  67, 511.0, 440.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 199393. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'c025e84f-376f-5218-85b0-a48b17fc9e8c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '14f3c39a-577f-5d07-9c80-962cd9efa10f', 'Finnegan Cox', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '14f3c39a-577f-5d07-9c80-962cd9efa10f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 22.0, NULL, false, '22.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c', 'Franklin Chen', 'ilca4-worlds25-usa-franklin-chen-1f74cf', 'USA 224907', 'USA 224907',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e137f5ba-5500-5837-951d-0e7db9b96470', '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Franklin Chen', 'USA 224907', 'individual',
  68, 507.0, 440.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: USA 224907. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '366a9ee0-e620-5a3b-b7d0-0a20e0767b77',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c', 'Franklin Chen', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1f74cf5e-6227-5b3f-aa5a-4b6670416a3c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 67.0, NULL, false, '67.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '7f606fe8-90c5-56f7-bdec-f5c1da006ef1', 'Uthar Sotero', 'ilca4-worlds25-bra-uthar-sotero-7f606f', 'BRA 159501', 'BRA 159501',
  'N/A', 'BRA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '1aa3f89f-d482-507e-a5f0-3e873b30f957', '7f606fe8-90c5-56f7-bdec-f5c1da006ef1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Uthar Sotero', 'BRA 159501', 'individual',
  69, 517.0, 449.0, 'M', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: BRA 159501. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '86cab541-b387-5c21-9c16-fc0fdde01843',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '7f606fe8-90c5-56f7-bdec-f5c1da006ef1', 'Uthar Sotero', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 68.0, NULL, true, '(68.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f606fe8-90c5-56f7-bdec-f5c1da006ef1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 48.0, NULL, false, '48.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'HKG 215277'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '1478fb7c-ef00-50bf-9765-7a6e0046396e', '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Cyrus Yung', 'HKG 215277', 'individual',
  70, 558.0, 488.0, 'M', 'HKG',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Gold Fleet). Sail: HKG 215277. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'c4ab853c-1acc-574f-95d3-1c1a0c77e8cf',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e', 'Cyrus Yung', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 70.0, NULL, true, '(70.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7e5f2a12-3deb-5004-b89f-bc0e35c98a4e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 58.0, NULL, false, '58.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '8c09a0e3-93e6-564d-af5e-fa84078ad1e4', 'Liam Woods', 'ilca4-worlds25-esp-liam-woods-8c09a0', 'ESP 226274', 'ESP 226274',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4fd063e8-b809-5415-b1bc-38b8ea5d4bec', '8c09a0e3-93e6-564d-af5e-fa84078ad1e4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Liam Woods', 'ESP 226274', 'individual',
  71, 246.0, 201.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: ESP 226274. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'baf26d8c-d0a5-532c-9dd7-4b0a8997f7fa',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '8c09a0e3-93e6-564d-af5e-fa84078ad1e4', 'Liam Woods', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c09a0e3-93e6-564d-af5e-fa84078ad1e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 10.0, NULL, false, '10.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60', 'Antonio De Andrade', 'ilca4-worlds25-usa-antonio-de-andrade-154a4b', 'USA 217621', 'USA 217621',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0c79c736-92ad-5f58-84dd-5fdcb843d870', '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Antonio De Andrade', 'USA 217621', 'individual',
  72, 271.0, 220.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 217621. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '2494fb2c-e0bd-597b-9980-97e35826aae7',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60', 'Antonio De Andrade', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 51.0, NULL, true, '(51.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '154a4bbf-9ef9-50b2-8b41-3ad9ad9cea60' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 1.0, NULL, false, '1.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd5a4c69a-0557-5984-b71e-7505bc83d0b7', 'Emanuel Alexiou', 'ilca4-worlds25-bah-emanuel-alexiou-d5a4c6', 'BAH 210623', 'BAH 210623',
  'N/A', 'BAH', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '13d1e40d-dc45-53f5-89aa-6fa274e1513d', 'd5a4c69a-0557-5984-b71e-7505bc83d0b7', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Emanuel Alexiou', 'BAH 210623', 'individual',
  73, 276.0, 222.0, 'M', 'BAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: BAH 210623. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '93bd9936-e28c-5c21-830b-baffb4d457af',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd5a4c69a-0557-5984-b71e-7505bc83d0b7', 'Emanuel Alexiou', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 54.0, NULL, true, '(54.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5a4c69a-0557-5984-b71e-7505bc83d0b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 11.0, NULL, false, '11.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1781f7a5-2afa-5d89-9507-abd4eff557e5', 'Andrï¿½ Sorokin', 'ilca4-worlds25-sui-andri12-sorokin-1781f7', 'SUI 224253', 'SUI 224253',
  'N/A', 'SUI', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '5bf4fab1-23cb-5852-ac13-2664a7fcd249', '1781f7a5-2afa-5d89-9507-abd4eff557e5', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Andrï¿½ Sorokin', 'SUI 224253', 'individual',
  74, 309.0, 238.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: SUI 224253. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '96c70706-d419-5644-8789-7f077a9ba57f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1781f7a5-2afa-5d89-9507-abd4eff557e5', 'Andrï¿½ Sorokin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1781f7a5-2afa-5d89-9507-abd4eff557e5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 20.0, NULL, false, '20.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9159ce16-abda-57cd-81e7-a384175574a0', 'Alexander Eberle', 'ilca4-worlds25-est-alexander-eberle-9159ce', 'EST 224867', 'EST 224867',
  'N/A', 'EST', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'fbb965a8-e7d5-51f4-b598-57f8b413ee94', '9159ce16-abda-57cd-81e7-a384175574a0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alexander Eberle', 'EST 224867', 'individual',
  75, 300.0, 245.0, 'M', 'EST',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: EST 224867. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a5d9c404-d8c8-5fb4-972f-8b90d11a0c9f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '9159ce16-abda-57cd-81e7-a384175574a0', 'Alexander Eberle', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 55.0, NULL, true, '(55.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9159ce16-abda-57cd-81e7-a384175574a0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 4.0, NULL, false, '4.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BRA 177800'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b8e5126b-9531-589e-a869-10b0fa372a8b', '4f8f9c44-317c-752b-a748-32fe5f67fcb4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Martim Amaral', 'BRA 177800', 'individual',
  76, 291.0, 245.0, 'M', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: BRA 177800. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'abfaa221-c39d-5882-a8b8-115ac75af5f9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '4f8f9c44-317c-752b-a748-32fe5f67fcb4', 'Martim Amaral', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 46.0, NULL, true, '(46.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4f8f9c44-317c-752b-a748-32fe5f67fcb4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 14.0, NULL, false, '14.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc', 'William Martin', 'ilca4-worlds25-usa-william-martin-93c275', 'USA 223510', 'USA 223510',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6259f8d5-da9c-583f-a5c8-f02be2f6e7cc', '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'William Martin', 'USA 223510', 'individual',
  77, 316.0, 255.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 223510. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '4af91a0f-13b3-5541-b947-c0e4d4b54d47',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc', 'William Martin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 61.0, NULL, true, '(61.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '93c275c3-a4f9-58b8-bb9a-63a31d0a94dc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 13.0, NULL, false, '13.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 225732'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4b3914c5-3b55-57c4-b074-27447b5b77fa', 'a4a732c0-21ea-5f8b-a714-c87c398cf352', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'James Dale', 'AUS 225732', 'individual',
  78, 309.0, 259.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: AUS 225732. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '966fb80f-b91c-513f-b318-e955c9710f56',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a4a732c0-21ea-5f8b-a714-c87c398cf352', 'James Dale', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4a732c0-21ea-5f8b-a714-c87c398cf352' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 24.0, NULL, false, '24.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'JPN 221687'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd823c4d2-a8a0-5094-a542-a70221a03f76', '61334a08-e796-43d7-aeb8-ac70f6bf6f30', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Ikuto Mori', 'JPN 221687', 'individual',
  79, 335.0, 275.0, 'M', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: JPN 221687. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '11fb061f-b639-5704-b8fb-3fe633bdddc1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '61334a08-e796-43d7-aeb8-ac70f6bf6f30', 'Ikuto Mori', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 60.0, NULL, true, '(60.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '61334a08-e796-43d7-aeb8-ac70f6bf6f30' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 23.0, NULL, false, '23.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'cd0f08ba-0ea1-5483-b882-b1883dbe39b4', 'Antonio Pane', 'ilca4-worlds25-ita-antonio-pane-cd0f08', 'ITA 224107', 'ITA 224107',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4c833864-e37e-57ab-9f9f-5ae45ac72f49', 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Antonio Pane', 'ITA 224107', 'individual',
  80, 347.0, 276.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: ITA 224107. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '9650867a-3a72-5642-88a5-f43fcbff4ea6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'cd0f08ba-0ea1-5483-b882-b1883dbe39b4', 'Antonio Pane', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cd0f08ba-0ea1-5483-b882-b1883dbe39b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 5.0, NULL, false, '5.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BEL 207177'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '6f9d3c25-8000-401a-b440-13c2e1c836e7';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6fd57a0d-6250-5912-b5b5-82b576f6396c', '6f9d3c25-8000-401a-b440-13c2e1c836e7', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Emmanuel Lagrange', 'BEL 207177', 'individual',
  81, 343.0, 287.0, 'M', 'BEL',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: BEL 207177. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '85ad23c0-2cc8-5eee-ad6d-c8c17405710c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '6f9d3c25-8000-401a-b440-13c2e1c836e7', 'Emmanuel Lagrange', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 56.0, NULL, true, '(56.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6f9d3c25-8000-401a-b440-13c2e1c836e7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 25.0, NULL, false, '25.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4', 'Stan O''rourke', 'ilca4-worlds25-irl-stan-o-rourke-1bd234', 'IRL 216619', 'IRL 216619',
  'N/A', 'IRL', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ca1bb427-6dbe-5550-9629-99457859852a', '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Stan O''rourke', 'IRL 216619', 'individual',
  82, 360.0, 289.0, 'M', 'IRL',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: IRL 216619. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '5ea68400-3fa3-5357-a8a7-f8c07e72821b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4', 'Stan O''rourke', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1bd234bf-4ce5-5a64-a8c2-714eb117e5e4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 8.0, NULL, false, '8.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SUI 222938'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '984e9f9f-59dc-456c-85d0-64a6f12f8143';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '2ac61903-1b9e-559e-a827-789a5ad318e3', '984e9f9f-59dc-456c-85d0-64a6f12f8143', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tim Ambos', 'SUI 222938', 'individual',
  83, 345.0, 298.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: SUI 222938. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '6c9f5828-1045-514d-bfee-0c61b68d438f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '984e9f9f-59dc-456c-85d0-64a6f12f8143', 'Tim Ambos', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '984e9f9f-59dc-456c-85d0-64a6f12f8143' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 22.0, NULL, false, '22.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '265a226e-9a22-5c3a-862d-9c23ce21e0a9', 'Kaine Muscat', 'ilca4-worlds25-mlt-kaine-muscat-265a22', 'MLT 218238', 'MLT 218238',
  'N/A', 'MLT', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'dc12bdee-e960-51b4-9821-b20de62c07a9', '265a226e-9a22-5c3a-862d-9c23ce21e0a9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Kaine Muscat', 'MLT 218238', 'individual',
  84, 373.0, 302.0, 'M', 'MLT',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: MLT 218238. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8fc99e28-ce05-55fa-a270-67b863ded14e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '265a226e-9a22-5c3a-862d-9c23ce21e0a9', 'Kaine Muscat', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '265a226e-9a22-5c3a-862d-9c23ce21e0a9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 12.0, NULL, false, '12.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '5b4e82e9-68aa-59f0-92a0-32c9dd650f73', 'Mohamed Khalid Alowais', 'ilca4-worlds25-uae-mohamed-khalid-alowais-5b4e82', 'UAE 201504', 'UAE 201504',
  'N/A', 'UAE', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '21d20fca-f0b9-56b2-a755-eac9134c0d82', '5b4e82e9-68aa-59f0-92a0-32c9dd650f73', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Mohamed Khalid Alowais', 'UAE 201504', 'individual',
  85, 384.0, 313.0, 'M', 'UAE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: UAE 201504. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8d4dc793-a64e-5b81-b496-8fb7d6538bc2',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '5b4e82e9-68aa-59f0-92a0-32c9dd650f73', 'Mohamed Khalid Alowais', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5b4e82e9-68aa-59f0-92a0-32c9dd650f73' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 3.0, NULL, false, '3.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 210703'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '850d22a6-c404-5711-b0ab-e99507659b38';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '90d63ae4-014f-5ee9-91f0-9b6671517581', '850d22a6-c404-5711-b0ab-e99507659b38', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Yixiu Luo', 'CHN 210703', 'individual',
  86, 368.0, 314.0, 'M', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CHN 210703. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '39f1b271-fe43-5308-a0e2-79de300c2a35',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '850d22a6-c404-5711-b0ab-e99507659b38', 'Yixiu Luo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 54.0, NULL, true, '(54.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '850d22a6-c404-5711-b0ab-e99507659b38' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 15.0, NULL, false, '15.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '19911845-af5e-52ef-a95d-31909de48682', 'Eugenio Ribelles', 'ilca4-worlds25-esp-eugenio-ribelles-199118', 'ESP 223109', 'ESP 223109',
  'N/A', 'ESP', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6b6be057-f306-5a27-888e-68069b82b0a1', '19911845-af5e-52ef-a95d-31909de48682', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Eugenio Ribelles', 'ESP 223109', 'individual',
  87, 379.0, 315.0, 'M', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: ESP 223109. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a2d0d748-9a38-59c9-aa55-0e964e324f47',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '19911845-af5e-52ef-a95d-31909de48682', 'Eugenio Ribelles', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 64.0, NULL, true, '(64.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '19911845-af5e-52ef-a95d-31909de48682' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 17.0, NULL, false, '17.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 225093'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '34cb7472-c9fb-56f9-8451-3724c445e6ec', 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Saiya Lu', 'CHN 225093', 'individual',
  88, 389.0, 318.0, 'M', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CHN 225093. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'e0fb7453-b061-5dab-ad27-fe98e87cfb98',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba', 'Saiya Lu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 71.0, 'DNC', true, '(71.0 DNC)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb704cef-5d6a-5ab1-8c50-53efdc57a5ba' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 2.0, NULL, false, '2.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '0700b460-974f-5810-9261-7b881e3da2ac', 'Alvaro Ramirez Jassa', 'ilca4-worlds25-mex-alvaro-ramirez-jassa-0700b4', 'MEX 200373', 'MEX 200373',
  'N/A', 'MEX', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '29ab312f-5721-5998-bb5e-491e1c0a1370', '0700b460-974f-5810-9261-7b881e3da2ac', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Alvaro Ramirez Jassa', 'MEX 200373', 'individual',
  89, 391.0, 322.0, 'M', 'MEX',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: MEX 200373. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3f5747c4-06e5-573b-918d-a911b0db989e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '0700b460-974f-5810-9261-7b881e3da2ac', 'Alvaro Ramirez Jassa', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 69.0, NULL, true, '(69.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0700b460-974f-5810-9261-7b881e3da2ac' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 6.0, NULL, false, '6.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9a3464df-0fe0-516e-9b95-e85bc748406b', 'Tyler Logan', 'ilca4-worlds25-usa-tyler-logan-9a3464', 'USA 212599', 'USA 212599',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6bfea0e3-a610-5366-8d91-d55dd3dd870c', '9a3464df-0fe0-516e-9b95-e85bc748406b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tyler Logan', 'USA 212599', 'individual',
  90, 400.0, 342.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 212599. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '77d711ed-93f3-5a40-9b97-fa47ef5e09aa',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '9a3464df-0fe0-516e-9b95-e85bc748406b', 'Tyler Logan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 58.0, NULL, true, '(58.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a3464df-0fe0-516e-9b95-e85bc748406b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 28.0, NULL, false, '28.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 218664'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '989348bf-f191-48f2-ac6a-2cee5cec4746';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e57cd106-d6ff-5465-ae44-d60ac960f3b7', '989348bf-f191-48f2-ac6a-2cee5cec4746', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Raphael Mclachlan', 'AUS 218664', 'individual',
  91, 407.0, 348.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: AUS 218664. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3aa24097-be88-5676-98fd-d4d5cf1c9495',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '989348bf-f191-48f2-ac6a-2cee5cec4746', 'Raphael Mclachlan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 59.0, NULL, true, '(59.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '989348bf-f191-48f2-ac6a-2cee5cec4746' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 26.0, NULL, false, '26.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '6736ae03-41a5-5d38-8683-1d074efceb7b', 'Lachlan Duer', 'ilca4-worlds25-usa-lachlan-duer-6736ae', 'USA 206538', 'USA 206538',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '3911fd50-5d89-50cd-a210-67285b7a7468', '6736ae03-41a5-5d38-8683-1d074efceb7b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Lachlan Duer', 'USA 206538', 'individual',
  92, 411.0, 354.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 206538. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'cacf578d-1119-544d-b389-a4435c38b49f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '6736ae03-41a5-5d38-8683-1d074efceb7b', 'Lachlan Duer', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 57.0, NULL, true, '(57.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6736ae03-41a5-5d38-8683-1d074efceb7b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 19.0, NULL, false, '19.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '8f443d12-c483-561a-8329-7a8ffee7e8f3', 'William Liiv', 'ilca4-worlds25-est-william-liiv-8f443d', 'EST 226880', 'EST 226880',
  'N/A', 'EST', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'cece2ff2-55c2-597e-8b36-6a76ac6f1020', '8f443d12-c483-561a-8329-7a8ffee7e8f3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'William Liiv', 'EST 226880', 'individual',
  93, 413.0, 360.0, 'M', 'EST',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: EST 226880. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'fb7cca69-53ad-5eb3-9a05-3f4250c4d9de',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '8f443d12-c483-561a-8329-7a8ffee7e8f3', 'William Liiv', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 53.0, NULL, true, '(53.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8f443d12-c483-561a-8329-7a8ffee7e8f3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 53.0, NULL, false, '53.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 223595'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '34fe033f-bb33-58e5-aedb-a78fc1809851';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '30a7bff2-1d8d-57bc-a378-575d97bbb5b3', '34fe033f-bb33-58e5-aedb-a78fc1809851', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Fengziyi Fu', 'CHN 223595', 'individual',
  94, 435.0, 364.0, 'M', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CHN 223595. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '77345789-1c49-5919-8e1b-35a1e901ca36',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '34fe033f-bb33-58e5-aedb-a78fc1809851', 'Fengziyi Fu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 71.0, 'DSQ', true, '(71.0 DSQ)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34fe033f-bb33-58e5-aedb-a78fc1809851' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 29.0, NULL, false, '29.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'fa312593-0a9c-5154-8c64-5f97b2bcf6f0', 'Gabriel Giuria', 'ilca4-worlds25-per-gabriel-giuria-fa3125', 'PER 200342', 'PER 200342',
  'N/A', 'PER', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f60d8bcb-3a42-5623-8dc0-6665c0968618', 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Gabriel Giuria', 'PER 200342', 'individual',
  95, 439.0, 368.0, 'M', 'PER',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: PER 200342. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a926d187-22df-5d89-b2c9-2cdf7803b21b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'fa312593-0a9c-5154-8c64-5f97b2bcf6f0', 'Gabriel Giuria', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 71.0, 'DNF', true, '(71.0 DNF)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fa312593-0a9c-5154-8c64-5f97b2bcf6f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 27.0, NULL, false, '27.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 225591'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '56b3d091-5151-59f4-a9ad-008f6fe4bd44', 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Marcus Durlach', 'USA 225591', 'individual',
  96, 447.0, 376.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 225591. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'e347c1a4-5470-527f-b1d2-d12b994f4628',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a85ab47f-fbb5-b738-8932-07ae5af6fd1e', 'Marcus Durlach', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a85ab47f-fbb5-b738-8932-07ae5af6fd1e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 71.0, 'UFD', false, '71.0 UFD')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 214250'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'eaa1c683-3821-5f03-a018-ab4d92f10614', '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Yiming Wu', 'CHN 214250', 'individual',
  97, 450.0, 379.0, 'M', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CHN 214250. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'af30d433-79de-5b07-ba28-bf7abad6869a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c', 'Yiming Wu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 71.0, 'DSQ', false, '71.0 DSQ'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4feb0abb-02a8-5276-8afb-c1bbe5a85d7c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 34.0, NULL, false, '34.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1ab59555-16b7-5f2f-92ac-32a6eea7b311', 'Kaito Akita', 'ilca4-worlds25-jpn-kaito-akita-1ab595', 'JPN 145709', 'JPN 145709',
  'N/A', 'JPN', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b5f74ea8-73c0-5f2e-80aa-ff0043d41234', '1ab59555-16b7-5f2f-92ac-32a6eea7b311', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Kaito Akita', 'JPN 145709', 'individual',
  98, 434.0, 381.0, 'M', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: JPN 145709. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1310b060-aa7c-587a-907b-03aa16f27249',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1ab59555-16b7-5f2f-92ac-32a6eea7b311', 'Kaito Akita', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 53.0, NULL, true, '(53.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ab59555-16b7-5f2f-92ac-32a6eea7b311' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 7.0, NULL, false, '7.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '0b787342-7b8d-5dc8-b693-b79b0092266b', 'Filippo Santi', 'ilca4-worlds25-sui-filippo-santi-0b7873', 'SUI 222027', 'SUI 222027',
  'N/A', 'SUI', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'cad1ac8e-bd14-58e0-8efb-ae3302fe5ede', '0b787342-7b8d-5dc8-b693-b79b0092266b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Filippo Santi', 'SUI 222027', 'individual',
  99, 436.0, 384.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: SUI 222027. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8deae68c-59a8-5153-adf8-c3f92bc5edb1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '0b787342-7b8d-5dc8-b693-b79b0092266b', 'Filippo Santi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 52.0, NULL, true, '(52.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0b787342-7b8d-5dc8-b693-b79b0092266b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 9.0, NULL, false, '9.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd7e01b7b-6842-5fc7-8248-4021fd0436f7', 'Giulio De Felice', 'ilca4-worlds25-ita-giulio-de-felice-d7e01b', 'ITA 223223', 'ITA 223223',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '16361973-a481-5ba6-9b72-1ba8d3a41ea5', 'd7e01b7b-6842-5fc7-8248-4021fd0436f7', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Giulio De Felice', 'ITA 223223', 'individual',
  100, 459.0, 388.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: ITA 223223. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'bb491b7f-f738-5fea-ae32-9746b4f17a37',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd7e01b7b-6842-5fc7-8248-4021fd0436f7', 'Giulio De Felice', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd7e01b7b-6842-5fc7-8248-4021fd0436f7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 21.0, NULL, false, '21.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'FIN 225239'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '7cbc849c-90d1-168b-680d-d4742bd9be61';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ffdcbdc9-0031-5433-8287-710d60c2e32c', '7cbc849c-90d1-168b-680d-d4742bd9be61', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Lauri Sepponen', 'FIN 225239', 'individual',
  101, 452.0, 389.0, 'M', 'FIN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: FIN 225239. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '472884b8-eed4-5e00-acc4-7bfa4abd6c8e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '7cbc849c-90d1-168b-680d-d4742bd9be61', 'Lauri Sepponen', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 63.0, NULL, true, '(63.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7cbc849c-90d1-168b-680d-d4742bd9be61' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 43.0, NULL, false, '43.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9304cd47-c6c9-5bf5-a81a-6f4274b38d48', 'Wilbur Smith', 'ilca4-worlds25-usa-wilbur-smith-9304cd', 'USA 220014', 'USA 220014',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd78aae37-1a88-5aeb-a1cf-940aa3e8f30a', '9304cd47-c6c9-5bf5-a81a-6f4274b38d48', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Wilbur Smith', 'USA 220014', 'individual',
  102, 461.0, 390.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 220014. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'b81724c2-e932-565f-a91b-563900e6f8f1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '9304cd47-c6c9-5bf5-a81a-6f4274b38d48', 'Wilbur Smith', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9304cd47-c6c9-5bf5-a81a-6f4274b38d48' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 16.0, NULL, false, '16.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f3b8be8e-3f13-5716-b30c-b045fb36873a', 'Magno Macï¿½rio', 'ilca4-worlds25-bra-magno-maci12rio-f3b8be', 'BRA 212083', 'BRA 212083',
  'N/A', 'BRA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd26613b3-87ee-572f-8d3d-ba323cbfce41', 'f3b8be8e-3f13-5716-b30c-b045fb36873a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Magno Macï¿½rio', 'BRA 212083', 'individual',
  103, 462.2, 391.2, 'M', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: BRA 212083. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3780508d-4e90-5af8-b1d9-f5adcda88ad6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'f3b8be8e-3f13-5716-b30c-b045fb36873a', 'Magno Macï¿½rio', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 15.2, 'SCP20%', false, '15.2 SCP20%'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 71.0, 'UFD', false, '71.0 UFD'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b8be8e-3f13-5716-b30c-b045fb36873a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 71.0, 'UFD', false, '71.0 UFD')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'aef33424-282a-5b8e-a323-0369f853265a', 'Richi Paz', 'ilca4-worlds25-uru-richi-paz-aef334', 'URU 223508', 'URU 223508',
  'N/A', 'URU', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'bccfc88e-0340-5f30-b720-d193bbcaa8e2', 'aef33424-282a-5b8e-a323-0369f853265a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Richi Paz', 'URU 223508', 'individual',
  104, 461.0, 406.0, 'M', 'URU',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: URU 223508. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'e504baff-3c2c-56ac-8520-e75189069859',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'aef33424-282a-5b8e-a323-0369f853265a', 'Richi Paz', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 55.0, NULL, true, '(55.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aef33424-282a-5b8e-a323-0369f853265a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 49.0, NULL, false, '49.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 210325'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '69d98ca8-f881-5365-86fc-7925527e899b', '79dc7d49-7373-44e4-9d0d-b3be10d33eca', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Jason Lin', 'USA 210325', 'individual',
  105, 472.0, 411.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 210325. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'ac99a355-7a4b-59bf-a586-0220a65de3bb',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '79dc7d49-7373-44e4-9d0d-b3be10d33eca', 'Jason Lin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 61.0, NULL, true, '(61.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79dc7d49-7373-44e4-9d0d-b3be10d33eca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 18.0, NULL, false, '18.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 224252'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '177b4dfb-4127-5c75-8529-f10a4afc3e66', '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Murray Duthie', 'AUS 224252', 'individual',
  106, 484.0, 426.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: AUS 224252. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '56c42416-0a09-520a-a386-1825f2a59ace',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3', 'Murray Duthie', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 58.0, NULL, true, '(58.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '52cb6720-a4d6-0ad1-0a79-2b04ddba1da3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 35.0, NULL, false, '35.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '7f78bf4f-150d-5d0a-9642-d24d234cb96f', 'Daniel Guo', 'ilca4-worlds25-usa-daniel-guo-7f78bf', 'USA 226076', 'USA 226076',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'fa322f0a-4597-55fe-bd29-949ab48b82ff', '7f78bf4f-150d-5d0a-9642-d24d234cb96f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Daniel Guo', 'USA 226076', 'individual',
  107, 500.0, 429.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 226076. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '81c2848b-5d88-5a5c-a60a-f4db50a2d1f5',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '7f78bf4f-150d-5d0a-9642-d24d234cb96f', 'Daniel Guo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7f78bf4f-150d-5d0a-9642-d24d234cb96f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 45.0, NULL, false, '45.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'c2c402a5-732e-5621-9495-878ffa2ea400', 'Lorenzo Specchia', 'ilca4-worlds25-ita-lorenzo-specchia-c2c402', 'ITA 225751', 'ITA 225751',
  'N/A', 'ITA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'a6670a26-7649-5a79-b302-f9bbe4e39a92', 'c2c402a5-732e-5621-9495-878ffa2ea400', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Lorenzo Specchia', 'ITA 225751', 'individual',
  108, 504.0, 443.0, 'M', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: ITA 225751. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'ecc64195-bf90-51bb-9e49-ad3ce0204c76',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c2c402a5-732e-5621-9495-878ffa2ea400', 'Lorenzo Specchia', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 61.0, NULL, true, '(61.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c2c402a5-732e-5621-9495-878ffa2ea400' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 39.0, NULL, false, '39.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'JPN 133167'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '05561d97-4881-92b3-d50e-c9a0314929ee';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '792b951d-8a5b-5849-b7da-5321ec393a7a', '05561d97-4881-92b3-d50e-c9a0314929ee', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Kousei Nakata', 'JPN 133167', 'individual',
  109, 511.0, 448.0, 'M', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: JPN 133167. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '12ae8473-72f5-5c9f-b997-f6755248b890',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '05561d97-4881-92b3-d50e-c9a0314929ee', 'Kousei Nakata', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 63.0, NULL, true, '(63.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '05561d97-4881-92b3-d50e-c9a0314929ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 40.0, NULL, false, '40.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'c9573e44-2294-5d1b-96ae-3d9fc0c619e3', 'Thomas Weil', 'ilca4-worlds25-usa-thomas-weil-c9573e', 'USA 204767', 'USA 204767',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b9409ce1-ff7a-5633-a976-a7a4e60f35d0', 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Thomas Weil', 'USA 204767', 'individual',
  110, 530.0, 465.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 204767. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'ba108d70-a415-584d-a618-4485d5a2e224',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'c9573e44-2294-5d1b-96ae-3d9fc0c619e3', 'Thomas Weil', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c9573e44-2294-5d1b-96ae-3d9fc0c619e3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 32.0, NULL, false, '32.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 219968'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'a7274c7f-5129-9eec-433d-1db3f094681d';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '61d7821f-8cb3-55ec-b11a-973e360a5a46', 'a7274c7f-5129-9eec-433d-1db3f094681d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Jason Wang', 'USA 219968', 'individual',
  111, 542.0, 477.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 219968. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '3460294f-fea8-5bea-b322-3045b4237e26',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a7274c7f-5129-9eec-433d-1db3f094681d', 'Jason Wang', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7274c7f-5129-9eec-433d-1db3f094681d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 47.0, NULL, false, '47.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '7c19e4ea-836f-5334-8816-71d163aa81a2', 'Jesse Hu', 'ilca4-worlds25-can-jesse-hu-7c19e4', 'CAN 221889', 'CAN 221889',
  'N/A', 'CAN', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b1d9d80d-7ea1-52a9-b923-2d4ea387546e', '7c19e4ea-836f-5334-8816-71d163aa81a2', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Jesse Hu', 'CAN 221889', 'individual',
  112, 543.0, 480.0, 'M', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CAN 221889. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '664efb30-8b9c-5eaa-bd57-0f46fc2842b6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '7c19e4ea-836f-5334-8816-71d163aa81a2', 'Jesse Hu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 63.0, NULL, true, '(63.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7c19e4ea-836f-5334-8816-71d163aa81a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 38.0, NULL, false, '38.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '15488d4b-a464-586a-ae40-56e3f8e25c47', 'Pierce Weber', 'ilca4-worlds25-usa-pierce-weber-15488d', 'USA 217335', 'USA 217335',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '706ffc22-ae8c-5ea6-bd85-61d3787b4147', '15488d4b-a464-586a-ae40-56e3f8e25c47', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Pierce Weber', 'USA 217335', 'individual',
  113, 548.3, 481.3, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 217335. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '9941257e-1ce7-5c8e-bbc9-df0d0a959298',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '15488d4b-a464-586a-ae40-56e3f8e25c47', 'Pierce Weber', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 64.3, 'SCP', false, '64.3 SCP'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '15488d4b-a464-586a-ae40-56e3f8e25c47' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 33.0, NULL, false, '33.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'e5943a59-84f5-5ab7-a170-610f2a4f7099', 'Nash Cartwright', 'ilca4-worlds25-bah-nash-cartwright-e5943a', 'BAH 225146', 'BAH 225146',
  'N/A', 'BAH', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b4db8443-bf04-5d29-ac12-7e9860af9ad8', 'e5943a59-84f5-5ab7-a170-610f2a4f7099', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Nash Cartwright', 'BAH 225146', 'individual',
  114, 583.0, 517.0, 'M', 'BAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: BAH 225146. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'd9ef2b20-c493-5f55-958c-d3ef865cc106',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'e5943a59-84f5-5ab7-a170-610f2a4f7099', 'Nash Cartwright', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 66.0, NULL, true, '(66.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e5943a59-84f5-5ab7-a170-610f2a4f7099' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 41.0, NULL, false, '41.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '90731a4f-cac0-5a47-9343-b5cf04c05390', 'Ander Luisa Arroyo', 'ilca4-worlds25-mex-ander-luisa-arroyo-90731a', 'MEX 216210', 'MEX 216210',
  'N/A', 'MEX', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ae924193-ab04-5ee1-8c07-b03a3c52a625', '90731a4f-cac0-5a47-9343-b5cf04c05390', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Ander Luisa Arroyo', 'MEX 216210', 'individual',
  115, 582.0, 517.0, 'M', 'MEX',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: MEX 216210. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '598d8c48-d0e5-5a49-8279-e1c678cf4245',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '90731a4f-cac0-5a47-9343-b5cf04c05390', 'Ander Luisa Arroyo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '90731a4f-cac0-5a47-9343-b5cf04c05390' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 42.0, NULL, false, '42.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '177a6688-e173-5384-967a-134f91ebdcb2', 'Ethan Lee', 'ilca4-worlds25-usa-ethan-lee-177a66', 'USA 197510', 'USA 197510',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c1f0f2a1-c854-56f3-acd8-ca31b14be6e0', '177a6688-e173-5384-967a-134f91ebdcb2', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Ethan Lee', 'USA 197510', 'individual',
  116, 596.0, 531.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 197510. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1df43714-77ae-5c78-a53c-327f1fe19c70',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '177a6688-e173-5384-967a-134f91ebdcb2', 'Ethan Lee', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '177a6688-e173-5384-967a-134f91ebdcb2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 55.0, NULL, false, '55.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d', 'Ethan Wenokur', 'ilca4-worlds25-usa-ethan-wenokur-71cf79', 'USA 224902', 'USA 224902',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '626d2205-f858-5ca1-afa2-32d8ca003a68', '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Ethan Wenokur', 'USA 224902', 'individual',
  117, 604.0, 539.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 224902. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1cd046cc-d7c6-56f7-8292-4c08872589b5',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d', 'Ethan Wenokur', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '71cf793b-cbf3-5654-a6e1-3e38c2f51e9d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 50.0, NULL, false, '50.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 216355'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '7184d6ba-a230-51a6-b2d5-d790d4d95199', '0deba605-0d91-5f15-8ac4-c9bfdbc3281d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tucker Mckeon', 'AUS 216355', 'individual',
  118, 607.0, 541.0, 'M', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: AUS 216355. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'd710871b-5f90-53b0-9207-5d9e767e78a1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '0deba605-0d91-5f15-8ac4-c9bfdbc3281d', 'Tucker Mckeon', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 66.0, NULL, true, '(66.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0deba605-0d91-5f15-8ac4-c9bfdbc3281d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 36.0, NULL, false, '36.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'JPN 140814'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6d6a3700-f6c0-56df-af0a-391a6cfc863f', 'b3bdcadb-0d08-413f-9f25-91fba40a802a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Tomoharu Shiratori', 'JPN 140814', 'individual',
  119, 612.0, 545.0, 'M', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: JPN 140814. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1def39d2-2d52-5941-bd46-0e78c9d9707d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'b3bdcadb-0d08-413f-9f25-91fba40a802a', 'Tomoharu Shiratori', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b3bdcadb-0d08-413f-9f25-91fba40a802a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 60.0, NULL, false, '60.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'HKG 215482'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '38110f5a-aea4-45eb-90f8-3909e0445794';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '16541c73-eb73-5eb2-b2f2-70916b305cd8', '38110f5a-aea4-45eb-90f8-3909e0445794', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Jorge Wong', 'HKG 215482', 'individual',
  120, 617.0, 546.0, 'M', 'HKG',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: HKG 215482. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'bad868f8-3c58-5f02-ad37-d194cdee87a5',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '38110f5a-aea4-45eb-90f8-3909e0445794', 'Jorge Wong', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38110f5a-aea4-45eb-90f8-3909e0445794' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 44.0, NULL, false, '44.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd5eb2156-8280-5849-b51c-bd3e3bc5f858', 'Mohammed Almarzooqi', 'ilca4-worlds25-uae-mohammed-almarzooqi-d5eb21', 'UAE 201505', 'UAE 201505',
  'N/A', 'UAE', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '5a2565aa-e95e-54d5-ac6f-ffb1d53800dd', 'd5eb2156-8280-5849-b51c-bd3e3bc5f858', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Mohammed Almarzooqi', 'UAE 201505', 'individual',
  121, 617.0, 546.0, 'M', 'UAE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: UAE 201505. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a852c1dd-23ef-5089-8125-4e875434ab7b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd5eb2156-8280-5849-b51c-bd3e3bc5f858', 'Mohammed Almarzooqi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd5eb2156-8280-5849-b51c-bd3e3bc5f858' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 56.0, NULL, false, '56.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BAH 200594'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '81d88adb-2443-de6d-6014-ec323d261cc5';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f4823a37-9513-51fd-a631-dfde895bc981', '81d88adb-2443-de6d-6014-ec323d261cc5', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Armaan Manwatkar', 'BAH 200594', 'individual',
  122, 616.0, 549.0, 'M', 'BAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: BAH 200594. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a87b8824-aa42-51ce-a6db-fc6a2ffb50b4',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '81d88adb-2443-de6d-6014-ec323d261cc5', 'Armaan Manwatkar', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '81d88adb-2443-de6d-6014-ec323d261cc5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 37.0, NULL, false, '37.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '2ca82d27-7495-5434-82ae-47c449f29c5b', 'Ante Lin', 'ilca4-worlds25-usa-ante-lin-2ca82d', 'USA 208050', 'USA 208050',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0271af48-bf68-57aa-9738-cdfba6beef96', '2ca82d27-7495-5434-82ae-47c449f29c5b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Ante Lin', 'USA 208050', 'individual',
  123, 628.0, 557.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 208050. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8d547688-0f4e-5852-9800-eb25c209b336',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '2ca82d27-7495-5434-82ae-47c449f29c5b', 'Ante Lin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2ca82d27-7495-5434-82ae-47c449f29c5b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 71.0, 'RET', true, '(71.0 RET)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1452a32e-5310-591d-b60b-86583d297c1b', 'Miguel Alho', 'ilca4-worlds25-por-miguel-alho-1452a3', 'POR 226684', 'POR 226684',
  'N/A', 'POR', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '05ab7890-0f0d-572a-82e0-b005723f5363', '1452a32e-5310-591d-b60b-86583d297c1b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Miguel Alho', 'POR 226684', 'individual',
  124, 631.0, 563.0, 'M', 'POR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: POR 226684. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'ef256564-ff13-5682-ad3a-b0c8ecdd63df',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1452a32e-5310-591d-b60b-86583d297c1b', 'Miguel Alho', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 68.0, NULL, true, '(68.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1452a32e-5310-591d-b60b-86583d297c1b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 46.0, NULL, false, '46.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd852b996-240d-5864-a472-1fde04f19daf', 'Henry Day', 'ilca4-worlds25-usa-henry-day-d852b9', 'USA 219967', 'USA 219967',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '15bf258c-318e-544e-ac1b-240b388b9aa7', 'd852b996-240d-5864-a472-1fde04f19daf', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Henry Day', 'USA 219967', 'individual',
  125, 642.0, 571.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 219967. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '4f7cceaf-b7cb-5611-952b-1e88e600856b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'd852b996-240d-5864-a472-1fde04f19daf', 'Henry Day', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 71.0, 'UFD', false, '71.0 UFD'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd852b996-240d-5864-a472-1fde04f19daf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 30.0, NULL, false, '30.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1dcf7577-4f24-521c-85fc-367d091387d8', 'Teiva Bax De Keating', 'ilca4-worlds25-tah-teiva-bax-de-keating-1dcf75', 'TAH 226476', 'TAH 226476',
  'N/A', 'TAH', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd665bda8-f351-5954-bccc-5be05b64a60a', '1dcf7577-4f24-521c-85fc-367d091387d8', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Teiva Bax De Keating', 'TAH 226476', 'individual',
  126, 639.0, 573.0, 'M', 'TAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: TAH 226476. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'a43f1813-be33-5f7b-b0eb-7325582b1366',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '1dcf7577-4f24-521c-85fc-367d091387d8', 'Teiva Bax De Keating', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 66.0, NULL, true, '(66.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1dcf7577-4f24-521c-85fc-367d091387d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 48.0, NULL, false, '48.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 223610'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'ba8931d0-550c-51d0-8910-091f8a3615d4';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '72148937-d631-577e-8e3d-a8a8815c8f66', 'ba8931d0-550c-51d0-8910-091f8a3615d4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Shaohui Zhang', 'CHN 223610', 'individual',
  127, 642.0, 577.0, 'M', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CHN 223610. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1c613de2-77dc-58c8-a6e6-d2a011191151',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'ba8931d0-550c-51d0-8910-091f8a3615d4', 'Shaohui Zhang', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ba8931d0-550c-51d0-8910-091f8a3615d4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 31.0, NULL, false, '31.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 225763'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'f1293134-c948-4eef-b57f-8e8851feab28';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c3b7c8a2-0622-5002-bf42-6ee62d245c11', 'f1293134-c948-4eef-b57f-8e8851feab28', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Riley Sullivan', 'USA 225763', 'individual',
  128, 642.0, 579.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 225763. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'da6c89e3-3730-5e2a-8eb6-bc7cbec2769d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'f1293134-c948-4eef-b57f-8e8851feab28', 'Riley Sullivan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 63.0, NULL, true, '(63.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f1293134-c948-4eef-b57f-8e8851feab28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 62.0, NULL, false, '62.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '79854a09-f618-5d84-88da-a3f6b414f532', 'Nathaniel Colbert', 'ilca4-worlds25-usa-nathaniel-colbert-79854a', 'USA 224181', 'USA 224181',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6ed947cf-9318-5f42-97b3-e2263a57252b', '79854a09-f618-5d84-88da-a3f6b414f532', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Nathaniel Colbert', 'USA 224181', 'individual',
  129, 650.0, 579.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 224181. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'dbbc2cfc-44b0-53db-a039-803fc12afa68',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '79854a09-f618-5d84-88da-a3f6b414f532', 'Nathaniel Colbert', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '79854a09-f618-5d84-88da-a3f6b414f532' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 54.0, NULL, false, '54.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 131077'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '963fcffb-84e9-52e9-977b-0ee907d8767d', 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Asher Baurley', 'USA 131077', 'individual',
  130, 674.0, 607.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 131077. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '0058e4fb-5049-5db5-a2e2-da7a5304fb6d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'a16e8e6d-6f06-f121-d86b-aa44108b6ea0', 'Asher Baurley', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a16e8e6d-6f06-f121-d86b-aa44108b6ea0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 59.0, NULL, false, '59.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '97472834-053b-5ae6-8443-3ce9ea5ad20b', 'Will Ramsay', 'ilca4-worlds25-usa-will-ramsay-974728', 'USA 198692', 'USA 198692',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'fd7b85be-ff7a-5df2-84f9-c00d93e3207f', '97472834-053b-5ae6-8443-3ce9ea5ad20b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Will Ramsay', 'USA 198692', 'individual',
  131, 702.0, 631.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 198692. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '5c5cb620-a4e2-5d4c-bc97-fd4e97e386e9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '97472834-053b-5ae6-8443-3ce9ea5ad20b', 'Will Ramsay', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 71.0, 'UFD', true, '(71.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '97472834-053b-5ae6-8443-3ce9ea5ad20b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 51.0, NULL, false, '51.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '4febc320-db0b-58cd-92f1-ee4988c1f6b6', 'Oliver Johnston', 'ilca4-worlds25-usa-oliver-johnston-4febc3', 'USA 191939', 'USA 191939',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '7c7f9b4e-8597-589b-af67-53a3450797c6', '4febc320-db0b-58cd-92f1-ee4988c1f6b6', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Oliver Johnston', 'USA 191939', 'individual',
  132, 706.0, 638.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 191939. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '6d7b1a41-b5b7-5486-8c07-b114c6271a3c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '4febc320-db0b-58cd-92f1-ee4988c1f6b6', 'Oliver Johnston', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 68.0, NULL, true, '(68.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 53.0, NULL, false, '53.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4febc320-db0b-58cd-92f1-ee4988c1f6b6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 52.0, NULL, false, '52.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'TPE 221094'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'eba7a4dc-c6ae-583f-b964-7bda3d982c57', '6bb8044b-6e37-4e15-84d2-605f5fecb2b7', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Yong Liang Chuang', 'TPE 221094', 'individual',
  133, 711.0, 641.0, 'M', 'TPE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: TPE 221094. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '2a232b6d-f6a8-5e58-9fe9-d4f0cb1e8483',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '6bb8044b-6e37-4e15-84d2-605f5fecb2b7', 'Yong Liang Chuang', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 70.0, NULL, true, '(70.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 51.0, NULL, false, '51.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6bb8044b-6e37-4e15-84d2-605f5fecb2b7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 58.0, NULL, false, '58.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'da74e782-0d1f-510c-93cf-eed94bd16324', 'Benjamin Port-Louis', 'ilca4-worlds25-can-benjamin-port-louis-da74e7', 'CAN 126682', 'CAN 126682',
  'N/A', 'CAN', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '7d8ba8d0-3da3-583a-831a-e81f69694663', 'da74e782-0d1f-510c-93cf-eed94bd16324', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Benjamin Port-Louis', 'CAN 126682', 'individual',
  134, 711.0, 647.0, 'M', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CAN 126682. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '93bfd94a-aad5-5c92-b207-3384535cc817',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'da74e782-0d1f-510c-93cf-eed94bd16324', 'Benjamin Port-Louis', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 57.0, NULL, false, '57.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 64.0, NULL, true, '(64.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 52.0, NULL, false, '52.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'da74e782-0d1f-510c-93cf-eed94bd16324' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 61.0, NULL, false, '61.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'ef5e5580-a52a-54a4-b78c-3cad51a9c674', 'Hadrien Campanelli', 'ilca4-worlds25-sui-hadrien-campanelli-ef5e55', 'SUI 224614', 'SUI 224614',
  'N/A', 'SUI', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9057c44b-955d-5672-b418-75e54fa4b54d', 'ef5e5580-a52a-54a4-b78c-3cad51a9c674', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Hadrien Campanelli', 'SUI 224614', 'individual',
  135, 740.0, 675.0, 'M', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: SUI 224614. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '4a3bd857-9d38-5398-a077-ced8d50d4026',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'ef5e5580-a52a-54a4-b78c-3cad51a9c674', 'Hadrien Campanelli', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 65.0, NULL, true, '(65.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 60.0, NULL, false, '60.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 56.0, NULL, false, '56.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 58.0, NULL, false, '58.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ef5e5580-a52a-54a4-b78c-3cad51a9c674' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 64.0, NULL, false, '64.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 225762'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = 'ea9482d1-dd48-4140-b17e-da9affef197d';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4d3cb370-84e2-5083-8326-89c44a58f563', 'ea9482d1-dd48-4140-b17e-da9affef197d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Gaitan Sullivan', 'USA 225762', 'individual',
  136, 744.0, 676.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 225762. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '5ceb1f47-8e30-57b3-b862-173589f597a7',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'ea9482d1-dd48-4140-b17e-da9affef197d', 'Gaitan Sullivan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 68.0, NULL, true, '(68.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea9482d1-dd48-4140-b17e-da9affef197d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 65.0, NULL, false, '65.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c', 'Maxwell Watson', 'ilca4-worlds25-can-maxwell-watson-cb36db', 'CAN 204400', 'CAN 204400',
  'N/A', 'CAN', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '3cae4417-baa9-5864-81b1-337e62c62edd', 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Maxwell Watson', 'CAN 204400', 'individual',
  137, 752.0, 685.0, 'M', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: CAN 204400. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '9c3cfc42-7e9d-561a-804f-d7b34267441f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c', 'Maxwell Watson', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 67.0, NULL, true, '(67.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 61.0, NULL, false, '61.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 63.0, NULL, false, '63.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cb36dbb4-b54f-599b-8dff-bbf4a3f7e71c' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 57.0, NULL, false, '57.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 196858'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '27c2fc2c-16b6-53a1-a73e-3887943f9b6b', '41ab840d-2cd2-0a2b-d89b-c500a25befa4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Augie Wise', 'USA 196858', 'individual',
  138, 775.0, 704.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 196858. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '1e5c9026-5e0c-5fb6-bfb9-ae6e7c1cd5f4',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '41ab840d-2cd2-0a2b-d89b-c500a25befa4', 'Augie Wise', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'BFD', true, '(71.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 55.0, NULL, false, '55.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 70.0, NULL, false, '70.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 71.0, 'DNC', false, '71.0 DNC'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 71.0, 'DNC', false, '71.0 DNC'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 70.0, NULL, false, '70.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 71.0, 'DNS', false, '71.0 DNS'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 67.0, NULL, false, '67.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '41ab840d-2cd2-0a2b-d89b-c500a25befa4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 71.0, 'DNF', false, '71.0 DNF')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc', 'Jack Condon', 'ilca4-worlds25-usa-jack-condon-54df55', 'USA 208056', 'USA 208056',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd7248b69-a2b2-59af-9885-734c827a8a06', '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Jack Condon', 'USA 208056', 'individual',
  139, 787.0, 716.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 208056. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  '8ed7083e-0e13-532d-9424-1c995b490038',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc', 'Jack Condon', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 71.0, 'DNC', true, '(71.0 DNC)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 71.0, 'DNC', false, '71.0 DNC'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 62.0, NULL, false, '62.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 68.0, NULL, false, '68.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '54df5542-3571-5ee7-a9a4-d1b7b93ec2cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 63.0, NULL, false, '63.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f247f903-8b8f-553d-9bff-b698362dd510', 'Frederick Royall', 'ilca4-worlds25-usa-frederick-royall-f247f9', 'USA 175916', 'USA 175916',
  'N/A', 'USA', 'M', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '63d987e8-60ed-540b-8261-515a8373b744', 'f247f903-8b8f-553d-9bff-b698362dd510', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys'),
  'Frederick Royall', 'USA 175916', 'individual',
  140, 788.0, 717.0, 'M', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Boys ILCA 4 Silver Fleet). Sail: USA 175916. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
  rank = EXCLUDED.rank,
  total_score = EXCLUDED.total_score,
  nett_score = EXCLUDED.nett_score,
  entry_sail_number = EXCLUDED.entry_sail_number,
  evidence_notes = EXCLUDED.evidence_notes,
  verification_status = 'verified',
  updated_at = NOW();

INSERT INTO public.regatta_result_participants (
  id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
) VALUES (
  'c6222b1e-6a54-52e7-8520-4422ac43bea6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')),
  'f247f903-8b8f-553d-9bff-b698362dd510', 'Frederick Royall', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 1, 64.0, NULL, false, '64.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 2, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 3, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 4, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 5, 70.0, NULL, false, '70.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 6, 66.0, NULL, false, '66.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 7, 59.0, NULL, false, '59.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 8, 54.0, NULL, false, '54.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 9, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 10, 65.0, NULL, false, '65.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 11, 69.0, NULL, false, '69.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f247f903-8b8f-553d-9bff-b698362dd510' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys')), 12, 71.0, 'DNF', true, '(71.0 DNF)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

DO $$
DECLARE
  v_regatta_id uuid;
  v_results int;
  v_scores int;
  v_bad int;
BEGIN
  SELECT id INTO v_regatta_id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-boys';
  SELECT COUNT(*) INTO v_results FROM public.regatta_results WHERE regatta_id = v_regatta_id;
  SELECT COUNT(*) INTO v_scores
  FROM public.regatta_race_results rrr
  JOIN public.regatta_results rr ON rr.id = rrr.regatta_result_id
  WHERE rr.regatta_id = v_regatta_id;

  IF v_results <> 140 THEN
    RAISE EXCEPTION 'Expected 140 results for 2025-ilca-4-youth-worlds-boys, got %', v_results;
  END IF;
  IF v_scores <> 1680 THEN
    RAISE EXCEPTION 'Expected 1680 race scores for 2025-ilca-4-youth-worlds-boys, got %', v_scores;
  END IF;

  SELECT COUNT(*) INTO v_bad
  FROM (
    SELECT rr.id, rr.total_score, rr.nett_score,
      COUNT(rrr.id) AS rc,
      SUM(rrr.score) AS calc_total,
      SUM(rrr.score) FILTER (WHERE NOT rrr.discarded) AS calc_nett
    FROM public.regatta_results rr
    JOIN public.regatta_race_results rrr ON rrr.regatta_result_id = rr.id
    WHERE rr.regatta_id = v_regatta_id
    GROUP BY rr.id, rr.total_score, rr.nett_score
  ) t
  WHERE rc <> 12 OR abs(calc_total - total_score) > 0.01 OR abs(calc_nett - nett_score) > 0.01;

  IF v_bad > 0 THEN
    RAISE EXCEPTION 'Arithmetic reconciliation failed for % rows in 2025-ilca-4-youth-worlds-boys', v_bad;
  END IF;
END $$;

COMMIT;

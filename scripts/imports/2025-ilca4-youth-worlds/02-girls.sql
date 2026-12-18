-- 2025 ILCA 4 Youth World Championships (Girls) - Cabrillo Beach Yacht Club, Los Angeles, USA
-- Source: https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html
-- Competitors: 100, Races: 12 (Q1-Q6 + F1-F6)
-- Note: Official PDF corroboration unavailable on 2025ilca4youth.ilca-worlds.org; verified directly against official Sailwave HTML.
BEGIN;

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division,
  race_count, geography, boat_class, entry_type, min_participants, max_participants,
  counts_for_ranking, venue, organizer, status, official_results_url, official_results_source_name
) VALUES (
  'de802703-8bd4-555b-b1d2-391f07f1fbd2',
  (SELECT id FROM public.regatta_events WHERE slug = '2025-ilca-4-youth-world-championships'),
  '2025 ILCA 4 Youth World Championships (Girls)',
  '2025-ilca-4-youth-worlds-girls',
  '2025-07-19',
  '2025-07-26',
  100,
  'Girls',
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

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ESP 211117'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4fe228e6-c8aa-5681-a60a-7e1d184833eb', 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Blanca Ferrando Babe', 'ESP 211117', 'individual',
  1, 107.0, 56.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 211117. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'b85a10a7-5c1a-5128-b23f-3ed71f06197c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'e3eb5a2a-5945-4afc-45a6-272bf72d1b93', 'Blanca Ferrando Babe', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3eb5a2a-5945-4afc-45a6-272bf72d1b93' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 51.0, 'DNF', true, '(51.0 DNF)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a5975fcd-2477-59c3-bbdd-8a0c04174199', 'Isabella Suazo', 'ilca4-worlds25-per-isabella-suazo-a5975f', 'PER 215401', 'PER 215401',
  'N/A', 'PER', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9a86e2d6-82f3-5cff-a37b-1111ca5c4da3', 'a5975fcd-2477-59c3-bbdd-8a0c04174199', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Isabella Suazo', 'PER 215401', 'individual',
  2, 86.0, 66.0, 'F', 'PER',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: PER 215401. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '8b282be0-af7d-5261-83c2-8f53a0e68aef',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a5975fcd-2477-59c3-bbdd-8a0c04174199', 'Isabella Suazo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 20.0, NULL, true, '(20.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a5975fcd-2477-59c3-bbdd-8a0c04174199' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 1.0, NULL, false, '1.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '38fac08e-4c33-5015-910f-d129b2a4449b', 'Derin Bartan', 'ilca4-worlds25-tur-derin-bartan-38fac0', 'TUR 223940', 'TUR 223940',
  'N/A', 'TUR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '936cae53-1c82-5dc2-b923-a35a3b29fd9b', '38fac08e-4c33-5015-910f-d129b2a4449b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Derin Bartan', 'TUR 223940', 'individual',
  3, 99.0, 79.0, 'F', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: TUR 223940. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '6308d756-cf26-5ed4-95f3-264913b7e542',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '38fac08e-4c33-5015-910f-d129b2a4449b', 'Derin Bartan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 20.0, NULL, true, '(20.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '38fac08e-4c33-5015-910f-d129b2a4449b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 2.0, NULL, false, '2.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'TUR 211319'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '09de28f8-5f76-df28-8364-ca55a2eaa447';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '24ec9653-77b5-5014-b31b-6d67a975b2a4', '09de28f8-5f76-df28-8364-ca55a2eaa447', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Derin Degisen', 'TUR 211319', 'individual',
  4, 138.0, 93.0, 'F', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: TUR 211319. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'ea5e8b8e-961f-54e4-b04d-c888b70fc3b1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '09de28f8-5f76-df28-8364-ca55a2eaa447', 'Derin Degisen', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '09de28f8-5f76-df28-8364-ca55a2eaa447' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 5.0, NULL, false, '5.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'GRE 214206'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '25c4a56f-e43d-e2b2-694c-176beb073d97';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ab806935-1188-5083-bde6-9292132d332d', '25c4a56f-e43d-e2b2-694c-176beb073d97', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Eleni Alchanati', 'GRE 214206', 'individual',
  5, 122.0, 94.0, 'F', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: GRE 214206. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '5bf77f67-16d3-5e43-81e8-5a2a5646a92d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '25c4a56f-e43d-e2b2-694c-176beb073d97', 'Eleni Alchanati', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 28.0, NULL, true, '(28.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25c4a56f-e43d-e2b2-694c-176beb073d97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 11.0, NULL, false, '11.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '693a9b04-11d8-5835-876b-d2864c64b3cb', 'Beata Dokoupilova', 'ilca4-worlds25-cze-beata-dokoupilova-693a9b', 'CZE 217944', 'CZE 217944',
  'N/A', 'CZE', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '98fc0a3c-284f-5be6-996d-38d675d53c3e', '693a9b04-11d8-5835-876b-d2864c64b3cb', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Beata Dokoupilova', 'CZE 217944', 'individual',
  6, 138.0, 96.0, 'F', 'CZE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: CZE 217944. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '345c3682-90fb-578d-8cd0-46e9271bc460',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '693a9b04-11d8-5835-876b-d2864c64b3cb', 'Beata Dokoupilova', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 42.0, NULL, true, '(42.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '693a9b04-11d8-5835-876b-d2864c64b3cb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 18.0, NULL, false, '18.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SWE 213529'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '8773d99f-62ed-ba24-7621-1e3270ca83a2';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '8284f591-08ee-5f0f-8449-4d7932978539', '8773d99f-62ed-ba24-7621-1e3270ca83a2', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Adele Ramm-Ericson', 'SWE 213529', 'individual',
  7, 131.0, 100.0, 'F', 'SWE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: SWE 213529. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'd3f70708-eed0-585f-b2a4-627cf974dc4e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '8773d99f-62ed-ba24-7621-1e3270ca83a2', 'Adele Ramm-Ericson', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 31.0, NULL, true, '(31.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8773d99f-62ed-ba24-7621-1e3270ca83a2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 10.0, NULL, false, '10.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509', 'Giulia Marella', 'ilca4-worlds25-ita-giulia-marella-d67e1f', 'ITA 222032', 'ITA 222032',
  'N/A', 'ITA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6d88838a-3796-57a1-9ba0-172687cb722c', 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Giulia Marella', 'ITA 222032', 'individual',
  8, 116.0, 100.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 222032. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '7ad01a4c-5d2e-5d54-bc21-a643dd4cf19d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509', 'Giulia Marella', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 16.0, NULL, true, '(16.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd67e1fd6-86a9-5abe-a79f-1aa0c3f25509' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 14.0, NULL, false, '14.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'd2b761a6-0060-5c71-8c98-dcb645b364b1', 'Fragkiski Kosma', 'ilca4-worlds25-gre-fragkiski-kosma-d2b761', 'GRE 221187', 'GRE 221187',
  'N/A', 'GRE', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ca00dbb0-17ff-5e3b-a971-99626c2ec107', 'd2b761a6-0060-5c71-8c98-dcb645b364b1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Fragkiski Kosma', 'GRE 221187', 'individual',
  9, 168.0, 117.0, 'F', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: GRE 221187. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '5df2c53c-554b-5627-8992-ef451bc74ad9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'd2b761a6-0060-5c71-8c98-dcb645b364b1', 'Fragkiski Kosma', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'd2b761a6-0060-5c71-8c98-dcb645b364b1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 17.0, NULL, false, '17.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a', 'Nika Fornaï¿½ar', 'ilca4-worlds25-cro-nika-fornai12ar-db8c02', 'CRO 211544', 'CRO 211544',
  'N/A', 'CRO', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '7371ecf7-a2f2-5bf3-8763-4844a761f28a', 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Nika Fornaï¿½ar', 'CRO 211544', 'individual',
  10, 174.0, 130.0, 'F', 'CRO',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: CRO 211544. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '06829045-83e1-5160-a78b-630030633a30',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a', 'Nika Fornaï¿½ar', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 44.0, NULL, true, '(44.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'db8c02c0-8f9e-5220-bf36-bbf4f2bc8b7a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 4.0, NULL, false, '4.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BAH 194609'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '1094ba82-b67f-5e3f-ad25-5d6e2b4e9c34', 'fc3ea554-7661-5bcd-8073-1a46ef0979dd', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Eliza Denning', 'BAH 194609', 'individual',
  11, 178.0, 137.0, 'F', 'BAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: BAH 194609. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'd497a5a5-0cbf-5139-ab05-7a4654bdeab9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'fc3ea554-7661-5bcd-8073-1a46ef0979dd', 'Eliza Denning', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 41.0, NULL, true, '(41.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fc3ea554-7661-5bcd-8073-1a46ef0979dd' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 6.0, NULL, false, '6.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'FRA 211521'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '8fdc6512-6dfc-4673-081f-a57310978d9f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '7d6ce4cb-131c-53d1-a691-0383852fa2f5', '8fdc6512-6dfc-4673-081f-a57310978d9f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Capucine Deltel', 'FRA 211521', 'individual',
  12, 191.0, 140.0, 'F', 'FRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: FRA 211521. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'e619c7c9-26b0-5853-bf63-74a66f469e95',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '8fdc6512-6dfc-4673-081f-a57310978d9f', 'Capucine Deltel', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8fdc6512-6dfc-4673-081f-a57310978d9f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 21.0, NULL, false, '21.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc', 'Nefeli Podiadi', 'ilca4-worlds25-gre-nefeli-podiadi-fbabf9', 'GRE 221105', 'GRE 221105',
  'N/A', 'GRE', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'dd7ee762-c284-548b-a9df-bb94cdc1909a', 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Nefeli Podiadi', 'GRE 221105', 'individual',
  13, 192.3, 144.3, 'F', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: GRE 221105. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'd7c48fa8-ab0c-5d15-b673-5c3b4bb0b1c7',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc', 'Nefeli Podiadi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 17.3, 'SCP', false, '17.3 SCP'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'fbabf974-042a-5e7c-8d4f-9c5d52fd90cc' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 48.0, NULL, true, '(48.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a22b23b3-e93f-5303-a44b-c15d22245e29', 'Llucia Salas Pascual', 'ilca4-worlds25-esp-llucia-salas-pascual-a22b23', 'ESP 220409', 'ESP 220409',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '854c3cac-f90c-5539-a420-b5b6440cdd5f', 'a22b23b3-e93f-5303-a44b-c15d22245e29', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Llucia Salas Pascual', 'ESP 220409', 'individual',
  14, 193.0, 153.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 220409. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '662c4bdb-5fd5-5b0e-8728-fcabbb7217dc',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a22b23b3-e93f-5303-a44b-c15d22245e29', 'Llucia Salas Pascual', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 40.0, NULL, true, '(40.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a22b23b3-e93f-5303-a44b-c15d22245e29' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 24.0, NULL, false, '24.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '321fc29e-8d12-53ee-97ba-286e2ac811ca', 'Talia Hamlin', 'ilca4-worlds25-jpn-talia-hamlin-321fc2', 'JPN 169388', 'JPN 169388',
  'N/A', 'JPN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '60275835-b89d-55ac-8f3d-1f253c957f8f', '321fc29e-8d12-53ee-97ba-286e2ac811ca', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Talia Hamlin', 'JPN 169388', 'individual',
  15, 193.0, 157.0, 'F', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: JPN 169388. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'f6ba021b-91a4-5858-8805-2f1331d0c329',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '321fc29e-8d12-53ee-97ba-286e2ac811ca', 'Talia Hamlin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 36.0, NULL, true, '(36.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '321fc29e-8d12-53ee-97ba-286e2ac811ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 16.0, NULL, false, '16.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '538fca67-06df-5415-a0a3-a00a629a2274', 'Iiris Sepponen', 'ilca4-worlds25-fin-iiris-sepponen-538fca', 'FIN 226893', 'FIN 226893',
  'N/A', 'FIN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0dea61cb-5df1-5a91-8366-55901a614bf2', '538fca67-06df-5415-a0a3-a00a629a2274', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Iiris Sepponen', 'FIN 226893', 'individual',
  16, 189.0, 159.0, 'F', 'FIN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: FIN 226893. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'b315071b-cb4a-5469-b008-56211a024322',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '538fca67-06df-5415-a0a3-a00a629a2274', 'Iiris Sepponen', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 30.0, NULL, true, '(30.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '538fca67-06df-5415-a0a3-a00a629a2274' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 15.0, NULL, false, '15.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 226913'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '5deee915-e01e-3f76-32fa-a14e51ba96bb';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9a064587-5623-5493-a8d2-9137a0ef952f', '5deee915-e01e-3f76-32fa-a14e51ba96bb', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Martina Corno', 'ITA 226913', 'individual',
  17, 201.0, 161.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 226913. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '08d4b3c4-280c-5cbf-8e8c-d07d707f79f0',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '5deee915-e01e-3f76-32fa-a14e51ba96bb', 'Martina Corno', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5deee915-e01e-3f76-32fa-a14e51ba96bb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 40.0, NULL, true, '(40.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 223310'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd3ab5e27-254f-52ab-8af7-6dc6309732ee', 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Gabriela Mascarenhas', 'USA 223310', 'individual',
  18, 191.0, 162.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 223310. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'b75cc46a-60af-5d8b-bbac-748d20e7d1ad',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28', 'Gabriela Mascarenhas', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 29.0, NULL, true, '(29.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'c4390bce-a686-0b5d-fc21-d3fe5e3c4c28' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 23.0, NULL, false, '23.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 223201'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '17707e61-bf21-437e-a84e-6e8f90a212ca';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6bf18871-ea96-5f64-9a71-32b9fb4d7387', '17707e61-bf21-437e-a84e-6e8f90a212ca', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Maia Lim Laurie', 'USA 223201', 'individual',
  19, 199.0, 162.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 223201. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '52c65804-9079-5087-9f68-56a15e168fa9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '17707e61-bf21-437e-a84e-6e8f90a212ca', 'Maia Lim Laurie', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 37.0, NULL, true, '(37.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '17707e61-bf21-437e-a84e-6e8f90a212ca' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 20.0, NULL, false, '20.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'ea2e801f-d0fc-5424-9888-6440faa1d18e', 'Sofï¿½a Hernï¿½ndez Hernï¿½ndez', 'ilca4-worlds25-esp-sofi12a-herni12ndez-herni12ndez-ea2e80', 'ESP 220033', 'ESP 220033',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e5a3b9d9-78bf-539c-a3c9-159b7dfe80f0', 'ea2e801f-d0fc-5424-9888-6440faa1d18e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sofï¿½a Hernï¿½ndez Hernï¿½ndez', 'ESP 220033', 'individual',
  20, 201.0, 173.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 220033. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '8b43d5fd-5a75-5ff3-823d-06da0d2b18d1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'ea2e801f-d0fc-5424-9888-6440faa1d18e', 'Sofï¿½a Hernï¿½ndez Hernï¿½ndez', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ea2e801f-d0fc-5424-9888-6440faa1d18e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 28.0, NULL, true, '(28.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'THA 222687'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '37511332-1243-572e-bb86-a1a7698cdfae', '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Prin Subying', 'THA 222687', 'individual',
  21, 218.0, 181.0, 'F', 'THA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: THA 222687. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '8bee5161-51b5-5e61-a91a-8217b7f3d626',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8', 'Prin Subying', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 37.0, NULL, true, '(37.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 26.0, NULL, false, '26.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a429895c-c404-5f35-8e01-b56e36c67db0', 'Monica Osha Perez', 'ilca4-worlds25-esp-monica-osha-perez-a42989', 'ESP 225109', 'ESP 225109',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e8323c67-e157-5b35-81f8-53b0e483b1c4', 'a429895c-c404-5f35-8e01-b56e36c67db0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Monica Osha Perez', 'ESP 225109', 'individual',
  22, 232.0, 185.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 225109. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '6c3cb9a1-5aba-5ce5-a026-6b5b62dabbcb',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a429895c-c404-5f35-8e01-b56e36c67db0', 'Monica Osha Perez', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a429895c-c404-5f35-8e01-b56e36c67db0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 8.0, NULL, false, '8.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 225722'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f26385f1-636b-5cfd-8a22-69837ae40d92', 'acaae086-5eb9-fde1-e70b-9bb2596921b4', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Zala Sterni', 'ITA 225722', 'individual',
  23, 222.0, 190.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 225722. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'd6f72bb9-3911-59b8-be9c-cfa6e0c2c352',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'acaae086-5eb9-fde1-e70b-9bb2596921b4', 'Zala Sterni', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 32.0, NULL, true, '(32.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'acaae086-5eb9-fde1-e70b-9bb2596921b4' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 9.0, NULL, false, '9.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '2d05c236-2f1f-515a-85d2-4861b0b682d8', 'Jessica Powell', 'ilca4-worlds25-gbr-jessica-powell-2d05c2', 'GBR 226630', 'GBR 226630',
  'N/A', 'GBR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f0f88bef-1779-5b72-bd89-dddb6026a576', '2d05c236-2f1f-515a-85d2-4861b0b682d8', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Jessica Powell', 'GBR 226630', 'individual',
  24, 232.0, 196.0, 'F', 'GBR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: GBR 226630. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '4b47eca5-f086-5313-a401-0039b3193ce1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '2d05c236-2f1f-515a-85d2-4861b0b682d8', 'Jessica Powell', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 36.0, NULL, true, '(36.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '2d05c236-2f1f-515a-85d2-4861b0b682d8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 13.0, NULL, false, '13.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1765317d-65c5-5299-a358-bfeae74318b9', 'Leanne Turrin', 'ilca4-worlds25-sui-leanne-turrin-176531', 'SUI 223243', 'SUI 223243',
  'N/A', 'SUI', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c85939d5-58f8-53e6-8a4b-c27c3f8d28b2', '1765317d-65c5-5299-a358-bfeae74318b9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Leanne Turrin', 'SUI 223243', 'individual',
  25, 243.0, 200.0, 'F', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: SUI 223243. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '48ddb347-8ae1-5fe2-a5c5-7e0965238381',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '1765317d-65c5-5299-a358-bfeae74318b9', 'Leanne Turrin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1765317d-65c5-5299-a358-bfeae74318b9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 43.0, NULL, true, '(43.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf', 'Sydney Small', 'ilca4-worlds25-usa-sydney-small-b6d5b7', 'USA 175007', 'USA 175007',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ff5ad5fa-4373-5910-9497-60d5fe5ed1f0', 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sydney Small', 'USA 175007', 'individual',
  26, 242.0, 201.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 175007. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'ca0fb474-e27c-56bd-beb3-35be93234612',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf', 'Sydney Small', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 41.0, NULL, true, '(41.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b6d5b7f0-26cc-5180-b8d7-0c58e34c2fdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 29.0, NULL, false, '29.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '358a0968-9c37-53de-b5c5-412c9deefbed', 'Sofia Berteotti', 'ilca4-worlds25-ita-sofia-berteotti-358a09', 'ITA 226914', 'ITA 226914',
  'N/A', 'ITA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0d8da632-2d4a-5b70-a15b-d89fdf558aa0', '358a0968-9c37-53de-b5c5-412c9deefbed', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sofia Berteotti', 'ITA 226914', 'individual',
  27, 259.0, 208.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 226914. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '599087aa-9e45-55f4-ba8d-99e0d70a42d9',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '358a0968-9c37-53de-b5c5-412c9deefbed', 'Sofia Berteotti', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '358a0968-9c37-53de-b5c5-412c9deefbed' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 34.0, NULL, false, '34.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'BRA 200632'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'abc396f1-583d-4d7c-8238-81882ee6926e';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f5e2ed66-8d7c-58eb-b7ef-f423f57081e0', 'abc396f1-583d-4d7c-8238-81882ee6926e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Livia Tavares Martini Quintas', 'BRA 200632', 'individual',
  28, 261.0, 215.0, 'F', 'BRA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: BRA 200632. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '31c32566-269d-52a2-ab36-4a8e493d10eb',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'abc396f1-583d-4d7c-8238-81882ee6926e', 'Livia Tavares Martini Quintas', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 46.0, NULL, true, '(46.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'abc396f1-583d-4d7c-8238-81882ee6926e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 44.0, NULL, false, '44.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'GRE 226195'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '3003c3ca-61b8-5db2-c482-078fb4a8c839';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'bac20332-54f7-55b3-8557-201fb754205e', '3003c3ca-61b8-5db2-c482-078fb4a8c839', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Despoina Theodorakopoulou', 'GRE 226195', 'individual',
  29, 264.0, 220.0, 'F', 'GRE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: GRE 226195. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'a7268ea5-0047-5b5f-8e2c-ceea86591e33',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '3003c3ca-61b8-5db2-c482-078fb4a8c839', 'Despoina Theodorakopoulou', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 44.0, NULL, true, '(44.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3003c3ca-61b8-5db2-c482-078fb4a8c839' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 32.0, NULL, false, '32.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '0619ac3f-0755-528b-b27a-9eb3d80b57f0', 'Didem Sahin', 'ilca4-worlds25-tur-didem-sahin-0619ac', 'TUR 179810', 'TUR 179810',
  'N/A', 'TUR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0d1d8b71-ea4b-507a-9479-bb145a8b75f3', '0619ac3f-0755-528b-b27a-9eb3d80b57f0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Didem Sahin', 'TUR 179810', 'individual',
  30, 261.0, 224.0, 'F', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: TUR 179810. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '91ccee4c-b947-508e-bbf9-8d09f33fe1eb',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '0619ac3f-0755-528b-b27a-9eb3d80b57f0', 'Didem Sahin', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 37.0, NULL, true, '(37.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0619ac3f-0755-528b-b27a-9eb3d80b57f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 25.0, NULL, false, '25.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'dde5e98b-6e5f-590e-a571-b8ebe7defee6', 'Francisca Puig Bonet', 'ilca4-worlds25-esp-francisca-puig-bonet-dde5e9', 'ESP 220874', 'ESP 220874',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0429473c-ee87-5f36-8fc5-4780108c72cd', 'dde5e98b-6e5f-590e-a571-b8ebe7defee6', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Francisca Puig Bonet', 'ESP 220874', 'individual',
  31, 266.0, 227.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 220874. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '674254f8-d004-5da9-9132-38f851939cbc',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'dde5e98b-6e5f-590e-a571-b8ebe7defee6', 'Francisca Puig Bonet', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 39.0, NULL, true, '(39.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'dde5e98b-6e5f-590e-a571-b8ebe7defee6' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 35.0, NULL, false, '35.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f2f9d09a-9c74-5228-9708-932269dcb22a', 'Tatiana Belunkova', 'ilca4-worlds25-cze-tatiana-belunkova-f2f9d0', 'CZE 223388', 'CZE 223388',
  'N/A', 'CZE', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '3ed69a01-5d19-546c-bdc7-8f44bf862edb', 'f2f9d09a-9c74-5228-9708-932269dcb22a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Tatiana Belunkova', 'CZE 223388', 'individual',
  32, 290.0, 239.0, 'F', 'CZE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: CZE 223388. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'fc4d22e0-ff90-5c1b-8937-c1bb63779b22',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f2f9d09a-9c74-5228-9708-932269dcb22a', 'Tatiana Belunkova', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'UFD', false, '51.0 UFD'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f9d09a-9c74-5228-9708-932269dcb22a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 19.0, NULL, false, '19.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'PER 204572'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '8c9458a8-583f-9360-3243-bc0472c61999';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '948cb3c4-b1ee-5366-baa3-71e2c9e61f5a', '8c9458a8-583f-9360-3243-bc0472c61999', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Lara Rubini', 'PER 204572', 'individual',
  33, 292.0, 241.0, 'F', 'PER',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: PER 204572. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '6392f0d1-aa75-54c2-8075-1a926760f374',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '8c9458a8-583f-9360-3243-bc0472c61999', 'Lara Rubini', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8c9458a8-583f-9360-3243-bc0472c61999' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 7.0, NULL, false, '7.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 225400'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'cf20167d-34b9-56be-a587-0d2b30c66c8b', '12d4d973-0a73-89aa-d6a0-b07e3fadc14f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Elisa De Becker', 'USA 225400', 'individual',
  34, 285.0, 245.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 225400. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'e8cbc31d-a8de-570b-8a0a-ec12466ed9d6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '12d4d973-0a73-89aa-d6a0-b07e3fadc14f', 'Elisa De Becker', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 40.0, NULL, true, '(40.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '12d4d973-0a73-89aa-d6a0-b07e3fadc14f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 30.0, NULL, false, '30.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ESP 212111'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b85d3f09-89a6-5af0-9ebe-9c83d9dd3057', '5a76fd6a-c7bb-6be2-50a5-7f06f59622af', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Marta Ferrando Babe', 'ESP 212111', 'individual',
  35, 300.0, 249.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 212111. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '43eb9bbb-3d05-5bd5-9654-99d73ab16e3a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '5a76fd6a-c7bb-6be2-50a5-7f06f59622af', 'Marta Ferrando Babe', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5a76fd6a-c7bb-6be2-50a5-7f06f59622af' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 37.0, NULL, false, '37.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '8caa5c02-f013-5989-8b2c-19e69c77c953', 'Alice Wan', 'ilca4-worlds25-can-alice-wan-8caa5c', 'CAN 216276', 'CAN 216276',
  'N/A', 'CAN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f0aa921b-8aae-5800-931a-d84a2d373adc', '8caa5c02-f013-5989-8b2c-19e69c77c953', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Alice Wan', 'CAN 216276', 'individual',
  36, 300.0, 251.0, 'F', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: CAN 216276. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '51b2693d-d59a-5d00-9ee8-e8543f320700',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '8caa5c02-f013-5989-8b2c-19e69c77c953', 'Alice Wan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8caa5c02-f013-5989-8b2c-19e69c77c953' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 46.0, NULL, false, '46.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9530fc36-fac3-5e2c-8187-d390f0ddab36', 'Marta Tudor', 'ilca4-worlds25-cro-marta-tudor-9530fc', 'CRO 211312', 'CRO 211312',
  'N/A', 'CRO', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '689c2ac0-939f-5f06-becd-524724767a82', '9530fc36-fac3-5e2c-8187-d390f0ddab36', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Marta Tudor', 'CRO 211312', 'individual',
  37, 309.0, 258.0, 'F', 'CRO',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: CRO 211312. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'f7abd0ac-6168-505e-a3da-8ff3e8ff1e4d',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '9530fc36-fac3-5e2c-8187-d390f0ddab36', 'Marta Tudor', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9530fc36-fac3-5e2c-8187-d390f0ddab36' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 39.0, NULL, false, '39.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '6b0a1e45-b704-5b25-8d77-7481d2c6d308', 'Paloma Arrigo', 'ilca4-worlds25-usa-paloma-arrigo-6b0a1e', 'USA 220805', 'USA 220805',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b4139d73-ff39-577f-bd60-87fbe151cc4e', '6b0a1e45-b704-5b25-8d77-7481d2c6d308', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Paloma Arrigo', 'USA 220805', 'individual',
  38, 310.0, 264.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 220805. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'ed3d85fc-7b89-5373-a51f-0f7c4f7778ab',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '6b0a1e45-b704-5b25-8d77-7481d2c6d308', 'Paloma Arrigo', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 46.0, NULL, true, '(46.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b0a1e45-b704-5b25-8d77-7481d2c6d308' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 3.0, NULL, false, '3.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 220970'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ae0d69fb-8488-5601-a217-d220ebb9de60', '8475b07a-1d03-8fa5-6746-c2e29b18bda1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Gilda Nasti', 'ITA 220970', 'individual',
  39, 318.0, 274.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 220970. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '861f1120-0796-5525-a5a0-516f64e310a2',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '8475b07a-1d03-8fa5-6746-c2e29b18bda1', 'Gilda Nasti', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 44.0, NULL, true, '(44.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '8475b07a-1d03-8fa5-6746-c2e29b18bda1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 22.0, NULL, false, '22.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9856207c-66f9-53f2-8a45-bbb8075df30f', 'Maddie Nichols', 'ilca4-worlds25-usa-maddie-nichols-985620', 'USA 222746', 'USA 222746',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '06c7590c-ae3e-51af-8040-8607c9b1ac46', '9856207c-66f9-53f2-8a45-bbb8075df30f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Maddie Nichols', 'USA 222746', 'individual',
  40, 328.0, 277.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 222746. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '44ed847f-a680-524f-8bc5-155738d83bdf',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '9856207c-66f9-53f2-8a45-bbb8075df30f', 'Maddie Nichols', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9856207c-66f9-53f2-8a45-bbb8075df30f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 38.0, NULL, false, '38.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 225960'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '217d0c75-77bb-5409-be03-ac43df26811e', 'e686d1dd-9808-56ce-b22a-088ec1ae401f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Ruoxian Wu', 'CHN 225960', 'individual',
  41, 330.0, 283.0, 'F', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: CHN 225960. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '1714b6e1-3a25-5c96-8604-d77bc2e55be6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'e686d1dd-9808-56ce-b22a-088ec1ae401f', 'Ruoxian Wu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e686d1dd-9808-56ce-b22a-088ec1ae401f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 41.0, NULL, false, '41.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '77c433f0-d46e-5c38-bf14-400cdc550b19', 'Maria Luisa Silvestri', 'ilca4-worlds25-ita-maria-luisa-silvestri-77c433', 'ITA 224106', 'ITA 224106',
  'N/A', 'ITA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c05d26e7-530b-5933-acb9-1f2a226174f0', '77c433f0-d46e-5c38-bf14-400cdc550b19', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Maria Luisa Silvestri', 'ITA 224106', 'individual',
  42, 332.0, 287.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 224106. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '704e76bc-b2c2-51a8-ac32-0ec8d825580b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '77c433f0-d46e-5c38-bf14-400cdc550b19', 'Maria Luisa Silvestri', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '77c433f0-d46e-5c38-bf14-400cdc550b19' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 36.0, NULL, false, '36.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'HKG 221400'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4f04053f-db66-5575-83df-646ec98329e7', 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Zixi Huang', 'HKG 221400', 'individual',
  43, 336.0, 289.0, 'F', 'HKG',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: HKG 221400. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '41be1a86-c434-585d-8867-0cc2cbb46125',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9', 'Zixi Huang', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e3ea45d8-9cd9-4bd0-98dc-58aa3e8aaeb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 12.0, NULL, false, '12.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'TUR 221424'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '176934d8-86d3-5610-b0bf-19a0a1717eaa', 'f3531ec0-5853-69c1-b530-655a67c5f0e9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Zeynep Alpartun', 'TUR 221424', 'individual',
  44, 336.0, 291.0, 'F', 'TUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: TUR 221424. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '0e52d4c8-7be1-53a7-835a-d26f0a89e709',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f3531ec0-5853-69c1-b530-655a67c5f0e9', 'Zeynep Alpartun', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3531ec0-5853-69c1-b530-655a67c5f0e9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 42.0, NULL, false, '42.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '62d7728c-22d7-5176-8c25-51b72f93af06', 'Katherine Gunn', 'ilca4-worlds25-gbr-katherine-gunn-62d772', 'GBR 213140', 'GBR 213140',
  'N/A', 'GBR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ce1ba64d-1a36-53e6-9f87-edc9d94ebd35', '62d7728c-22d7-5176-8c25-51b72f93af06', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Katherine Gunn', 'GBR 213140', 'individual',
  45, 347.0, 296.0, 'F', 'GBR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: GBR 213140. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '45786145-3ba6-5be0-b39f-c73a1dd3d6d3',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '62d7728c-22d7-5176-8c25-51b72f93af06', 'Katherine Gunn', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '62d7728c-22d7-5176-8c25-51b72f93af06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 33.0, NULL, false, '33.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 226929'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9f9846b0-77f1-533f-87a3-bd5cac947509', '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Ludovica Bancale', 'ITA 226929', 'individual',
  46, 357.0, 306.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ITA 226929. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '66dad726-a15f-57e4-9901-3afdbece8946',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698', 'Ludovica Bancale', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 51.0, 'DSQ', true, '(51.0 DSQ)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7d01fe46-f8ce-d6ba-88ac-f9f0d022a698' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 27.0, NULL, false, '27.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '5ab4757d-ea61-5551-8cfc-789f03c25fb7', 'Leonor Soeiro', 'ilca4-worlds25-por-leonor-soeiro-5ab475', 'POR 215821', 'POR 215821',
  'N/A', 'POR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'eac8a176-bacf-5c1e-82ec-090f47c9c445', '5ab4757d-ea61-5551-8cfc-789f03c25fb7', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Leonor Soeiro', 'POR 215821', 'individual',
  47, 364.0, 314.0, 'F', 'POR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: POR 215821. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '25960245-5874-5048-b250-6bcd92025996',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '5ab4757d-ea61-5551-8cfc-789f03c25fb7', 'Leonor Soeiro', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5ab4757d-ea61-5551-8cfc-789f03c25fb7' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 31.0, NULL, false, '31.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SGP 224717'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '60f1d621-7d59-5f45-916e-28ce4407ad97', 'ee4ffc51-2ad1-46fd-85d1-0d100676840f', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Gabi Oh', 'SGP 224717', 'individual',
  48, 369.0, 318.0, 'F', 'SGP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: SGP 224717. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'ec573400-8499-5b71-a805-64400b9b6ae3',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'ee4ffc51-2ad1-46fd-85d1-0d100676840f', 'Gabi Oh', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ee4ffc51-2ad1-46fd-85d1-0d100676840f' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 51.0, 'DSQ', true, '(51.0 DSQ)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 206109'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4325981c-ff45-5e97-bafb-b126286ef6c8', 'bbc6adfb-c34a-67ab-7214-91a71849ebdf', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Elena Bazzoni', 'USA 206109', 'individual',
  49, 388.0, 338.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: USA 206109. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'b8dbe77b-f599-543c-82bb-aa45c8dc7f31',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'bbc6adfb-c34a-67ab-7214-91a71849ebdf', 'Elena Bazzoni', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'bbc6adfb-c34a-67ab-7214-91a71849ebdf' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 47.0, NULL, false, '47.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '6835adbe-5b46-5e6b-9c0d-abf524c28a6e', 'June Olazabal', 'ilca4-worlds25-esp-june-olazabal-6835ad', 'ESP 222904', 'ESP 222904',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'afaf8cf8-8ab9-5246-afdb-fc65737a1f42', '6835adbe-5b46-5e6b-9c0d-abf524c28a6e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'June Olazabal', 'ESP 222904', 'individual',
  50, 420.0, 369.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Gold Fleet). Sail: ESP 222904. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '1c572dfc-37f5-5869-8d5a-5b59b95f498f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '6835adbe-5b46-5e6b-9c0d-abf524c28a6e', 'June Olazabal', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6835adbe-5b46-5e6b-9c0d-abf524c28a6e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 45.0, NULL, false, '45.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3', 'Astrid Hedegaard', 'ilca4-worlds25-den-astrid-hedegaard-47bf81', 'DEN 221086', 'DEN 221086',
  'N/A', 'DEN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ace2e5e7-8761-545a-8e84-542242eab8b4', '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Astrid Hedegaard', 'DEN 221086', 'individual',
  51, 220.0, 181.0, 'F', 'DEN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: DEN 221086. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'bb8d8acb-cb57-511b-aae6-75a517cace6f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3', 'Astrid Hedegaard', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 39.0, NULL, true, '(39.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '47bf81b6-3cd1-54f9-b0a2-af9db8422ce3' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 6.0, NULL, false, '6.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '5599596b-4c04-5e99-a25d-8f42edcc9f6b', 'Emilia Armitage', 'ilca4-worlds25-can-emilia-armitage-559959', 'CAN 187363', 'CAN 187363',
  'N/A', 'CAN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '6756bd23-bda1-5369-90a1-17b72f4f2926', '5599596b-4c04-5e99-a25d-8f42edcc9f6b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Emilia Armitage', 'CAN 187363', 'individual',
  52, 235.0, 184.0, 'F', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CAN 187363. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '4a34a102-ef54-55e3-85df-e3b038868280',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '5599596b-4c04-5e99-a25d-8f42edcc9f6b', 'Emilia Armitage', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5599596b-4c04-5e99-a25d-8f42edcc9f6b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 4.0, NULL, false, '4.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 211487'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '070be45b-8341-5bce-967e-c250ec36448b';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '3193fc63-9a70-57a7-bf9d-929edd626195', '070be45b-8341-5bce-967e-c250ec36448b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Charlotte Jenkins', 'AUS 211487', 'individual',
  53, 231.0, 190.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 211487. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '0247e31c-0426-5170-a203-175b8d0b2133',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '070be45b-8341-5bce-967e-c250ec36448b', 'Charlotte Jenkins', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 41.0, NULL, true, '(41.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '070be45b-8341-5bce-967e-c250ec36448b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 2.0, NULL, false, '2.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 225733'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '205afda6-09a3-5aa4-bdbc-ae9695fe043e', 'ff06770a-d0e1-53d5-415c-ca42dd65e12e', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Ruby Carter', 'AUS 225733', 'individual',
  54, 236.0, 190.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 225733. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'c58f40e0-64e1-5644-96a1-33674a6dbf45',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'ff06770a-d0e1-53d5-415c-ca42dd65e12e', 'Ruby Carter', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 46.0, NULL, true, '(46.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'ff06770a-d0e1-53d5-415c-ca42dd65e12e' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 3.0, NULL, false, '3.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 224109'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '48a95245-91e6-cf39-3b76-9f6aff905ed9';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'b1bb3675-f019-54ba-b623-525a914038e3', '48a95245-91e6-cf39-3b76-9f6aff905ed9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sara Maione', 'ITA 224109', 'individual',
  55, 246.0, 195.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: ITA 224109. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '6cb0359a-019a-5b1c-9bdb-951cfd526281',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '48a95245-91e6-cf39-3b76-9f6aff905ed9', 'Sara Maione', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '48a95245-91e6-cf39-3b76-9f6aff905ed9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 1.0, NULL, false, '1.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 223202'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '3b802239-ec10-402e-8ced-5499c5a1ea57';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4113b7cf-f33b-5603-9e4a-03a92fe30dfe', '3b802239-ec10-402e-8ced-5499c5a1ea57', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Misa Lim Laurie', 'USA 223202', 'individual',
  56, 254.0, 205.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 223202. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'a43c4a19-b5a7-5d0a-be2b-c07cd683df65',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '3b802239-ec10-402e-8ced-5499c5a1ea57', 'Misa Lim Laurie', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '3b802239-ec10-402e-8ced-5499c5a1ea57' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 15.0, NULL, false, '15.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SUI 227164'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '25eaa795-db7c-425f-a7e0-08b1f1e02284';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f813073e-00fc-5fdd-931b-4a861db04aa2', '25eaa795-db7c-425f-a7e0-08b1f1e02284', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Mey Adakan', 'SUI 227164', 'individual',
  57, 261.0, 214.0, 'F', 'SUI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: SUI 227164. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'cceeaff1-f86b-5fee-95d1-f9cfa27ce53f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '25eaa795-db7c-425f-a7e0-08b1f1e02284', 'Mey Adakan', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '25eaa795-db7c-425f-a7e0-08b1f1e02284' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 5.0, NULL, false, '5.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 223482'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ad30293e-9a99-569c-9b84-a87de5ba498e', '1a03c067-51b3-1d4f-ccd3-79a9b482c429', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Olivia Aitken', 'AUS 223482', 'individual',
  58, 270.0, 223.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 223482. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'dd7dd9f2-108f-5f23-8db1-c061955e6eba',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '1a03c067-51b3-1d4f-ccd3-79a9b482c429', 'Olivia Aitken', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a03c067-51b3-1d4f-ccd3-79a9b482c429' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 17.0, NULL, false, '17.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a3a0278b-c054-5778-ad4a-0e08bfbc1a56', 'Akihei Baniel', 'ilca4-worlds25-tah-akihei-baniel-a3a027', 'TAH 226468', 'TAH 226468',
  'N/A', 'TAH', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '18b29902-7794-5b41-8400-d7c47346d1d5', 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Akihei Baniel', 'TAH 226468', 'individual',
  59, 284.0, 234.0, 'F', 'TAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: TAH 226468. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'cced9a97-0bfc-581b-b028-3fbb5507515e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a3a0278b-c054-5778-ad4a-0e08bfbc1a56', 'Akihei Baniel', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a3a0278b-c054-5778-ad4a-0e08bfbc1a56' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 10.0, NULL, false, '10.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '53316ff2-eb2e-55ef-974c-204b97562c07', 'Marï¿½a Helena Stapinska Seroczynska', 'ilca4-worlds25-esp-mari12a-helena-stapinska-seroczynska-53316f', 'ESP 220652', 'ESP 220652',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'd7ee7999-0c32-56f7-9c8b-1044e7a9db19', '53316ff2-eb2e-55ef-974c-204b97562c07', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Marï¿½a Helena Stapinska Seroczynska', 'ESP 220652', 'individual',
  60, 294.0, 251.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: ESP 220652. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '822f6ff9-3945-5054-9854-490c621d2548',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '53316ff2-eb2e-55ef-974c-204b97562c07', 'Marï¿½a Helena Stapinska Seroczynska', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 43.0, NULL, true, '(43.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '53316ff2-eb2e-55ef-974c-204b97562c07' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 22.0, NULL, false, '22.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'ITA 226932'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '72a04f83-c2d5-682e-fd04-76e01c6a072b';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e5eb2841-5ee7-5d07-bef1-d0c0576268f9', '72a04f83-c2d5-682e-fd04-76e01c6a072b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Irene Cozzolino', 'ITA 226932', 'individual',
  61, 306.0, 255.0, 'F', 'ITA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: ITA 226932. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '023ad3f8-609a-55fe-b9e9-a5109b24aed1',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '72a04f83-c2d5-682e-fd04-76e01c6a072b', 'Irene Cozzolino', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '72a04f83-c2d5-682e-fd04-76e01c6a072b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 51.0, 'DNF', true, '(51.0 DNF)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 222414'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '78c0f0aa-fdfa-52d4-8bde-c2cf4a972308', 'f2f55d93-2529-5601-b26b-649c9b8a54ee', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Zoe Jackson', 'AUS 222414', 'individual',
  62, 307.0, 263.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 222414. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '45565372-48a5-5e03-9783-c852bf8487bc',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f2f55d93-2529-5601-b26b-649c9b8a54ee', 'Zoe Jackson', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f2f55d93-2529-5601-b26b-649c9b8a54ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 44.0, NULL, true, '(44.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '1a910830-a42e-5a4b-99c9-cb6caa051b8d', 'Berta Rodado Lozano', 'ilca4-worlds25-esp-berta-rodado-lozano-1a9108', 'ESP 224042', 'ESP 224042',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c1a58ac5-60ed-5bad-b0b2-930a7eeff8a8', '1a910830-a42e-5a4b-99c9-cb6caa051b8d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Berta Rodado Lozano', 'ESP 224042', 'individual',
  63, 312.0, 266.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: ESP 224042. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'd159819e-baaf-5d62-b1af-525c68a86484',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '1a910830-a42e-5a4b-99c9-cb6caa051b8d', 'Berta Rodado Lozano', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 46.0, NULL, true, '(46.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 5.0, NULL, false, '5.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 6.0, NULL, false, '6.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1a910830-a42e-5a4b-99c9-cb6caa051b8d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 14.0, NULL, false, '14.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SGP 214636'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '1ba65410-fa86-472d-ad75-bc510bffd07b';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c87b4367-bc25-5270-95b8-c8f395879d89', '1ba65410-fa86-472d-ad75-bc510bffd07b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Jemima Chang', 'SGP 214636', 'individual',
  64, 312.0, 268.0, 'F', 'SGP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: SGP 214636. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'bbbb46ee-081c-5f98-b7de-fb19c2dc5972',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '1ba65410-fa86-472d-ad75-bc510bffd07b', 'Jemima Chang', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 44.0, NULL, true, '(44.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1ba65410-fa86-472d-ad75-bc510bffd07b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 33.0, NULL, false, '33.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '443ca0ce-5ac3-5b74-acce-72d73e22b5d1', 'Siï¿½n Nï¿½ Choistealbha', 'ilca4-worlds25-irl-sii12n-ni12-choistealbha-443ca0', 'IRL 214580', 'IRL 214580',
  'N/A', 'IRL', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'fde983f8-82d4-52ff-a7bd-175833d7175f', '443ca0ce-5ac3-5b74-acce-72d73e22b5d1', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Siï¿½n Nï¿½ Choistealbha', 'IRL 214580', 'individual',
  65, 316.0, 268.0, 'F', 'IRL',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: IRL 214580. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'a78501f6-2a08-5f1e-ad58-3f5d4a3842d6',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '443ca0ce-5ac3-5b74-acce-72d73e22b5d1', 'Siï¿½n Nï¿½ Choistealbha', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 48.0, NULL, true, '(48.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 4.0, NULL, false, '4.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '443ca0ce-5ac3-5b74-acce-72d73e22b5d1' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 27.0, NULL, false, '27.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9654e46f-417b-5a60-b61e-33d217efcf74', 'Alejandra Aldunate Naser', 'ilca4-worlds25-chi-alejandra-aldunate-naser-9654e4', 'CHI 223636', 'CHI 223636',
  'N/A', 'CHI', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '24e05d65-3908-53e2-bb42-91d11aa9122e', '9654e46f-417b-5a60-b61e-33d217efcf74', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Alejandra Aldunate Naser', 'CHI 223636', 'individual',
  66, 327.0, 276.0, 'F', 'CHI',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CHI 223636. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'cc81ce7d-2ffd-505c-951d-efd4a7fe8e0b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '9654e46f-417b-5a60-b61e-33d217efcf74', 'Alejandra Aldunate Naser', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 51.0, 'BFD', true, '(51.0 BFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 51.0, 'UFD', false, '51.0 UFD'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 2.0, NULL, false, '2.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 1.0, NULL, false, '1.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9654e46f-417b-5a60-b61e-33d217efcf74' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 19.0, NULL, false, '19.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'HKG 209310'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '34454af4-f43d-45d4-aea1-01ff9c354cb9';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '716d2df2-1653-5077-8fb8-cb1af63ccc6a', '34454af4-f43d-45d4-aea1-01ff9c354cb9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Ivy So', 'HKG 209310', 'individual',
  67, 323.0, 283.0, 'F', 'HKG',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: HKG 209310. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '7dff2f08-c772-5a50-ab39-44b9a0440328',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '34454af4-f43d-45d4-aea1-01ff9c354cb9', 'Ivy So', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 40.0, NULL, true, '(40.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '34454af4-f43d-45d4-aea1-01ff9c354cb9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 18.0, NULL, false, '18.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '88b6848a-b68f-5902-8b97-477b56762c9a', 'Charlotte Carmichael', 'ilca4-worlds25-usa-charlotte-carmichael-88b684', 'USA 222744', 'USA 222744',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '74678bdb-6b28-507f-abb7-c701ca9c60f7', '88b6848a-b68f-5902-8b97-477b56762c9a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Charlotte Carmichael', 'USA 222744', 'individual',
  68, 320.0, 284.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 222744. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'a7697170-9a72-5251-b4d8-e00b3bd5baf4',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '88b6848a-b68f-5902-8b97-477b56762c9a', 'Charlotte Carmichael', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 36.0, NULL, true, '(36.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88b6848a-b68f-5902-8b97-477b56762c9a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 11.0, NULL, false, '11.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '0558366f-68a2-5d1c-bea0-9bd44efb6285', 'Isla Mrstik', 'ilca4-worlds25-usa-isla-mrstik-055836', 'USA 180121', 'USA 180121',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '3be9829d-58f5-5042-9a51-ef75d651e0c4', '0558366f-68a2-5d1c-bea0-9bd44efb6285', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Isla Mrstik', 'USA 180121', 'individual',
  69, 345.0, 295.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 180121. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '1a22a329-804f-5a53-908e-b9a074802c29',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '0558366f-68a2-5d1c-bea0-9bd44efb6285', 'Isla Mrstik', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 3.0, NULL, false, '3.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '0558366f-68a2-5d1c-bea0-9bd44efb6285' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 12.0, NULL, false, '12.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a4352675-327f-5b76-aba8-f02fdde46831', 'Alicia Letham', 'ilca4-worlds25-can-alicia-letham-a43526', 'CAN 212631', 'CAN 212631',
  'N/A', 'CAN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '10316a57-b5dc-5734-a817-1da43d4f9b36', 'a4352675-327f-5b76-aba8-f02fdde46831', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Alicia Letham', 'CAN 212631', 'individual',
  70, 344.0, 299.0, 'F', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CAN 212631. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'b5b71899-df15-5d80-af69-5d6ab2ee526f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a4352675-327f-5b76-aba8-f02fdde46831', 'Alicia Letham', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4352675-327f-5b76-aba8-f02fdde46831' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 9.0, NULL, false, '9.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 182984'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'e44fd47b-50f6-5442-a65a-757d0f664933';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '8361f9db-9fba-5887-ab44-cd363adf240a', 'e44fd47b-50f6-5442-a65a-757d0f664933', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sophie Borner Harrison', 'AUS 182984', 'individual',
  71, 348.0, 300.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 182984. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '23d1d1d5-b66e-5945-b0ff-a1afb0c91d74',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'e44fd47b-50f6-5442-a65a-757d0f664933', 'Sophie Borner Harrison', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 48.0, NULL, true, '(48.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e44fd47b-50f6-5442-a65a-757d0f664933' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 8.0, NULL, false, '8.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'SGP 224245'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '20af3d01-7d86-4111-bad1-0c2be026e039';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '06f6944b-5398-52f9-a2de-89338eb7934c', '20af3d01-7d86-4111-bad1-0c2be026e039', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Nia Zahedi', 'SGP 224245', 'individual',
  72, 346.0, 301.0, 'F', 'SGP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: SGP 224245. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '2f3b6834-8274-5d10-8be1-5b54228cb419',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '20af3d01-7d86-4111-bad1-0c2be026e039', 'Nia Zahedi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '20af3d01-7d86-4111-bad1-0c2be026e039' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 35.0, NULL, false, '35.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '9a6460d4-3807-52e0-b6d2-0f150ce3d14b', 'Lingxi Zhang', 'ilca4-worlds25-chn-lingxi-zhang-9a6460', 'CHN 221556', 'CHN 221556',
  'N/A', 'CHN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c2afcf86-b300-5995-96d1-12657b3bc986', '9a6460d4-3807-52e0-b6d2-0f150ce3d14b', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Lingxi Zhang', 'CHN 221556', 'individual',
  73, 341.0, 303.0, 'F', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CHN 221556. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '163fe44d-a859-5b87-b6c3-8903fda3112a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '9a6460d4-3807-52e0-b6d2-0f150ce3d14b', 'Lingxi Zhang', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 38.0, NULL, true, '(38.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6460d4-3807-52e0-b6d2-0f150ce3d14b' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 21.0, NULL, false, '21.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'JPN 219178'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '7026a48b-4801-6922-b0bf-095dd0134b83';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'a02b7764-645d-5406-8fc5-fd17962e4b5b', '7026a48b-4801-6922-b0bf-095dd0134b83', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Kurumi Iijima', 'JPN 219178', 'individual',
  74, 356.0, 309.0, 'F', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: JPN 219178. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '52c17617-77d6-54d8-bf95-f439a1f0f82b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '7026a48b-4801-6922-b0bf-095dd0134b83', 'Kurumi Iijima', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7026a48b-4801-6922-b0bf-095dd0134b83' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 23.0, NULL, false, '23.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '51b19421-2917-5d6c-a177-3b035215c127', 'Lily Poindexter', 'ilca4-worlds25-usa-lily-poindexter-51b194', 'USA 226052', 'USA 226052',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '29d72da6-0580-5bfe-8ccf-294acfe5b9f1', '51b19421-2917-5d6c-a177-3b035215c127', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Lily Poindexter', 'USA 226052', 'individual',
  75, 366.0, 315.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 226052. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '86d61cb7-e301-57c7-827a-529d72e088de',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '51b19421-2917-5d6c-a177-3b035215c127', 'Lily Poindexter', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '51b19421-2917-5d6c-a177-3b035215c127' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 24.0, NULL, false, '24.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '88bc4fd9-f02c-522a-9902-8e996297d7ad', 'Gwenaelle Brod', 'ilca4-worlds25-nor-gwenaelle-brod-88bc4f', 'NOR 221235', 'NOR 221235',
  'N/A', 'NOR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'fb095cf7-b97d-573f-a3b0-ef8ece7f372d', '88bc4fd9-f02c-522a-9902-8e996297d7ad', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Gwenaelle Brod', 'NOR 221235', 'individual',
  76, 367.0, 316.0, 'F', 'NOR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: NOR 221235. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '6cff7b64-4070-5947-b61d-fe0184f4ed21',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '88bc4fd9-f02c-522a-9902-8e996297d7ad', 'Gwenaelle Brod', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 19.0, NULL, false, '19.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 12.0, NULL, false, '12.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '88bc4fd9-f02c-522a-9902-8e996297d7ad' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 26.0, NULL, false, '26.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f87b301b-7abc-5c29-965d-8d889db31237', 'Holly Cole', 'ilca4-worlds25-gbr-holly-cole-f87b30', 'GBR 215413', 'GBR 215413',
  'N/A', 'GBR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '8c11c707-bda8-5b87-8905-8b5c8e06bc56', 'f87b301b-7abc-5c29-965d-8d889db31237', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Holly Cole', 'GBR 215413', 'individual',
  77, 364.0, 319.0, 'F', 'GBR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: GBR 215413. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'afbc8c2e-4c83-53ac-9e8c-46171a021e69',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f87b301b-7abc-5c29-965d-8d889db31237', 'Holly Cole', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 45.0, NULL, true, '(45.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 14.0, NULL, false, '14.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f87b301b-7abc-5c29-965d-8d889db31237' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 16.0, NULL, false, '16.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a', 'Noelani Li', 'ilca4-worlds25-usa-noelani-li-35e7a1', 'USA 210706', 'USA 210706',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '489a6489-0909-5f08-bab5-880d166e4dd5', '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Noelani Li', 'USA 210706', 'individual',
  78, 369.0, 325.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 210706. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'ccd5d3a3-6080-502a-b25d-7f9a2cdbfcbd',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a', 'Noelani Li', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 44.0, NULL, true, '(44.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '35e7a1b8-82a0-5cf2-b886-4b1b9dcd025a' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 30.0, NULL, false, '30.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'AUS 208537'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'e32ef6b8-3b82-59d5-974c-87858ccb264b', 'e8a6eca1-7e94-40ff-951c-a75326a4cea5', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sophia Homes', 'AUS 208537', 'individual',
  79, 375.0, 329.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 208537. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'dddbfdbd-226a-5662-b656-20b40a1440d7',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'e8a6eca1-7e94-40ff-951c-a75326a4cea5', 'Sophia Homes', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 9.0, NULL, false, '9.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 46.0, NULL, true, '(46.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'e8a6eca1-7e94-40ff-951c-a75326a4cea5' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 28.0, NULL, false, '28.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '309cddd7-ffdc-5dec-a494-a023ef1e9992', 'Shiloh Mabry', 'ilca4-worlds25-usa-shiloh-mabry-309cdd', 'USA 220974', 'USA 220974',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '226ce8fc-5790-5bfa-ad53-fffdb318db0e', '309cddd7-ffdc-5dec-a494-a023ef1e9992', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Shiloh Mabry', 'USA 220974', 'individual',
  80, 382.0, 332.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 220974. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '35327a6f-641b-508b-8344-b30197a710cc',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '309cddd7-ffdc-5dec-a494-a023ef1e9992', 'Shiloh Mabry', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 11.0, NULL, false, '11.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '309cddd7-ffdc-5dec-a494-a023ef1e9992' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 29.0, NULL, false, '29.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'MLT 217728'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '1b552d85-297f-ea1b-4493-461efae1da06';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '0b143bf4-fea1-52b7-89b9-485717b019e4', '1b552d85-297f-ea1b-4493-461efae1da06', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Samantha Axisa', 'MLT 217728', 'individual',
  81, 395.0, 344.0, 'F', 'MLT',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: MLT 217728. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '56cf1969-3ff3-5b69-8624-5abc9fab78ea',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '1b552d85-297f-ea1b-4493-461efae1da06', 'Samantha Axisa', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 15.0, NULL, false, '15.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 7.0, NULL, false, '7.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '1b552d85-297f-ea1b-4493-461efae1da06' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 31.0, NULL, false, '31.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'IND 209907'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '702c94df-8b2a-5c7c-95b5-222c647c806f', 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Maanya Reddy', 'IND 209907', 'individual',
  82, 400.0, 352.0, 'F', 'IND',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: IND 209907. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '1c41ff6e-5630-5d8e-a5c1-94d617daf91a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8', 'Maanya Reddy', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 8.0, NULL, false, '8.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 13.0, NULL, false, '13.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 48.0, NULL, true, '(48.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a7b69130-87f2-59ad-a0bb-c8f5bcd3f4c8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 25.0, NULL, false, '25.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '11d17202-29e8-5646-a9dd-f2d8877610c0', 'Jeaneliz Garcia', 'ilca4-worlds25-pur-jeaneliz-garcia-11d172', 'PUR 216704', 'PUR 216704',
  'N/A', 'PUR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '03946be2-fe52-5e47-88a5-a4a5e2fc4490', '11d17202-29e8-5646-a9dd-f2d8877610c0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Jeaneliz Garcia', 'PUR 216704', 'individual',
  83, 402.0, 353.0, 'F', 'PUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: PUR 216704. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'db50909f-ee61-5eef-b22b-ed042a90cd53',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '11d17202-29e8-5646-a9dd-f2d8877610c0', 'Jeaneliz Garcia', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '11d17202-29e8-5646-a9dd-f2d8877610c0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 13.0, NULL, false, '13.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'JPN 146692'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '70724c53-978c-5254-a492-b2a6e8ef9e53', '9a6ab4fb-5243-5a4b-9875-7c28210963f2', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Shirley Ma', 'JPN 146692', 'individual',
  84, 405.0, 355.0, 'F', 'JPN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: JPN 146692. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'c1ea8f2d-750f-5573-8588-2aff3f522437',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '9a6ab4fb-5243-5a4b-9875-7c28210963f2', 'Shirley Ma', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 21.0, NULL, false, '21.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '9a6ab4fb-5243-5a4b-9875-7c28210963f2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 20.0, NULL, false, '20.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d', 'Milla Sandmo Birkeland', 'ilca4-worlds25-nor-milla-sandmo-birkeland-b9d920', 'NOR 222230', 'NOR 222230',
  'N/A', 'NOR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '2c0628bf-73ae-5a27-9a24-4923e0cb9444', 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Milla Sandmo Birkeland', 'NOR 222230', 'individual',
  85, 405.0, 358.0, 'F', 'NOR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: NOR 222230. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '71cde547-d818-5322-9d08-cce7e6792f5c',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d', 'Milla Sandmo Birkeland', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'b9d920f1-7ef7-5edd-89f1-2a73aee0a68d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 39.0, NULL, false, '39.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'UAE 207891'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '5f14d7c9-dc29-5dcc-af50-065637d5730d';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'ccc1cc65-bc1b-5ed2-9869-a9577533a85b', '5f14d7c9-dc29-5dcc-af50-065637d5730d', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Alyazya Alhammadi', 'UAE 207891', 'individual',
  86, 408.0, 361.0, 'F', 'UAE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: UAE 207891. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '4206084d-4b24-5241-aaf3-4ce97522a463',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '5f14d7c9-dc29-5dcc-af50-065637d5730d', 'Alyazya Alhammadi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 22.0, NULL, false, '22.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '5f14d7c9-dc29-5dcc-af50-065637d5730d' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 47.0, NULL, true, '(47.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '7536e79c-5172-524e-b0e3-967399346590', 'Madeleine Perdue', 'ilca4-worlds25-usa-madeleine-perdue-7536e7', 'USA 225993', 'USA 225993',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c4e61248-8a3a-5ec0-9b77-0937264c4658', '7536e79c-5172-524e-b0e3-967399346590', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Madeleine Perdue', 'USA 225993', 'individual',
  87, 425.0, 379.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 225993. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '778e8315-0186-5589-a43e-970c920c9f01',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '7536e79c-5172-524e-b0e3-967399346590', 'Madeleine Perdue', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 18.0, NULL, false, '18.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '7536e79c-5172-524e-b0e3-967399346590' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 46.0, NULL, true, '(46.0)')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'cefc749d-4acc-504f-840c-f815472ac334', 'Julia Gil', 'ilca4-worlds25-usa-julia-gil-cefc74', 'USA 222479', 'USA 222479',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '159b8e76-c6e8-51f4-a907-7f6e5d946ce3', 'cefc749d-4acc-504f-840c-f815472ac334', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Julia Gil', 'USA 222479', 'individual',
  88, 439.0, 389.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 222479. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '26967e57-fa7e-5ae7-b196-205937b14b6f',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'cefc749d-4acc-504f-840c-f815472ac334', 'Julia Gil', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 24.0, NULL, false, '24.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'cefc749d-4acc-504f-840c-f815472ac334' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 7.0, NULL, false, '7.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f3b728b5-7ab2-5060-b7f3-ea48297061d9', 'Maria Gonzalez', 'ilca4-worlds25-pur-maria-gonzalez-f3b728', 'PUR 191203', 'PUR 191203',
  'N/A', 'PUR', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'dddd6033-0e81-5340-b4b3-d9ae3c7fe1ae', 'f3b728b5-7ab2-5060-b7f3-ea48297061d9', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Maria Gonzalez', 'PUR 191203', 'individual',
  89, 440.0, 389.0, 'F', 'PUR',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: PUR 191203. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'd318cd0f-b37e-596e-9277-c82c6a12c11a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f3b728b5-7ab2-5060-b7f3-ea48297061d9', 'Maria Gonzalez', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 26.0, NULL, false, '26.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'DSQ', true, '(51.0 DSQ)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f3b728b5-7ab2-5060-b7f3-ea48297061d9' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 32.0, NULL, false, '32.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'aae24b22-4d51-5c1b-85a5-2a1e264e42f8', 'Ava Li', 'ilca4-worlds25-can-ava-li-aae24b', 'CAN 222465', 'CAN 222465',
  'N/A', 'CAN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '415b7897-feb0-538e-a5f6-bc0ccd65f2a6', 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Ava Li', 'CAN 222465', 'individual',
  90, 444.0, 393.0, 'F', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CAN 222465. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'c6cf9699-5407-5d67-9274-dbe3c875b26e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'aae24b22-4d51-5c1b-85a5-2a1e264e42f8', 'Ava Li', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 51.0, 'DNC', true, '(51.0 DNC)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 25.0, NULL, false, '25.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 10.0, NULL, false, '10.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'aae24b22-4d51-5c1b-85a5-2a1e264e42f8' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 38.0, NULL, false, '38.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'UAE 201089'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '157c0b9e-a4af-4e48-9429-1570688c6333';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'da3d95aa-0d15-59e8-a3c7-d39ad7afe57c', '157c0b9e-a4af-4e48-9429-1570688c6333', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Marwa Alhammadi', 'UAE 201089', 'individual',
  91, 451.0, 402.0, 'F', 'UAE',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: UAE 201089. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '144184a0-1a44-5c12-9ee2-cea34687f3b0',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '157c0b9e-a4af-4e48-9429-1570688c6333', 'Marwa Alhammadi', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 29.0, NULL, false, '29.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '157c0b9e-a4af-4e48-9429-1570688c6333' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 34.0, NULL, false, '34.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb', 'Zoe Allen', 'ilca4-worlds25-aus-zoe-allen-f380d2', 'AUS 207451', 'AUS 207451',
  'N/A', 'AUS', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '4951cf6c-5f43-5f91-9b0b-938df56ca0a0', 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Zoe Allen', 'AUS 207451', 'individual',
  92, 460.0, 411.0, 'F', 'AUS',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: AUS 207451. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '2636e637-0960-5624-8697-b28a8cc1ccb2',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb', 'Zoe Allen', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 23.0, NULL, false, '23.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 27.0, NULL, false, '27.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f380d2e3-53e0-53ab-9eb2-11cfcfe40bfb' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 41.0, NULL, false, '41.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '6b382578-58d6-5160-be34-a77277985f97', 'Sofia Constans', 'ilca4-worlds25-esp-sofia-constans-6b3825', 'ESP 211087', 'ESP 211087',
  'N/A', 'ESP', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '9d95c066-a6e3-5c04-a9a0-fb09287af627', '6b382578-58d6-5160-be34-a77277985f97', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Sofia Constans', 'ESP 211087', 'individual',
  93, 466.0, 415.0, 'F', 'ESP',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: ESP 211087. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'de8a96b6-e4c9-573e-853d-b5a43e6ea153',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '6b382578-58d6-5160-be34-a77277985f97', 'Sofia Constans', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 20.0, NULL, false, '20.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 33.0, NULL, false, '33.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 51.0, 'UFD', true, '(51.0 UFD)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 17.0, NULL, false, '17.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '6b382578-58d6-5160-be34-a77277985f97' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 48.0, NULL, false, '48.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'GER 224256'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'f42beff9-67de-5149-a929-b529720bfee4', '84a679c2-c78b-d3fa-f86c-8a473c5838f0', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Franziska Keil', 'GER 224256', 'individual',
  94, 476.0, 429.0, 'F', 'GER',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: GER 224256. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '98eb2336-c3cd-5286-ba58-bd11726da8c0',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '84a679c2-c78b-d3fa-f86c-8a473c5838f0', 'Franziska Keil', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 36.0, NULL, false, '36.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 32.0, NULL, false, '32.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '84a679c2-c78b-d3fa-f86c-8a473c5838f0' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 42.0, NULL, false, '42.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'USA 142588'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '44617b68-1560-2d82-4fa8-6dfabc12d741';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'a98d1682-df5c-5929-b8c4-203825080609', '44617b68-1560-2d82-4fa8-6dfabc12d741', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Flora Cole', 'USA 142588', 'individual',
  95, 497.0, 447.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 142588. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '98558839-f505-5526-9d41-fcd6adb2804a',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '44617b68-1560-2d82-4fa8-6dfabc12d741', 'Flora Cole', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 34.0, NULL, false, '34.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 28.0, NULL, false, '28.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '44617b68-1560-2d82-4fa8-6dfabc12d741' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 37.0, NULL, false, '37.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'a4cf6f26-0427-5ef2-bade-b04bb7cf3235', 'Caroline Horne', 'ilca4-worlds25-usa-caroline-horne-a4cf6f', 'USA 220967', 'USA 220967',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '340ad679-04d9-53d8-be7c-db2438be4a8e', 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Caroline Horne', 'USA 220967', 'individual',
  96, 505.0, 456.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 220967. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '481b1bd6-3921-5bdc-9684-8cd541836792',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'a4cf6f26-0427-5ef2-bade-b04bb7cf3235', 'Caroline Horne', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 49.0, NULL, true, '(49.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 31.0, NULL, false, '31.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'a4cf6f26-0427-5ef2-bade-b04bb7cf3235' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 43.0, NULL, false, '43.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '46477f7c-074c-511f-82cb-ee6aa5ebf5ee', 'Mehiti Bax De Keating', 'ilca4-worlds25-tah-mehiti-bax-de-keating-46477f', 'TAH 226469', 'TAH 226469',
  'N/A', 'TAH', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '87c0bf53-90cf-5a81-96fa-195990b9a132', '46477f7c-074c-511f-82cb-ee6aa5ebf5ee', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Mehiti Bax De Keating', 'TAH 226469', 'individual',
  97, 507.0, 457.0, 'F', 'TAH',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: TAH 226469. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '15280946-162c-5701-a3f9-1404754d416e',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '46477f7c-074c-511f-82cb-ee6aa5ebf5ee', 'Mehiti Bax De Keating', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 16.0, NULL, false, '16.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '46477f7c-074c-511f-82cb-ee6aa5ebf5ee' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 49.0, NULL, false, '49.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  '809b2dbf-9d92-57be-a4e2-556852063353', 'Diana Stedman', 'ilca4-worlds25-can-diana-stedman-809b2d', 'CAN 199772', 'CAN 199772',
  'N/A', 'CAN', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  'c023b230-e357-5900-9222-b051ec0ffdb9', '809b2dbf-9d92-57be-a4e2-556852063353', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Diana Stedman', 'CAN 199772', 'individual',
  98, 511.0, 464.0, 'F', 'CAN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CAN 199772. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '1434e173-d0ad-529a-9cea-30058ae0df8b',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '809b2dbf-9d92-57be-a4e2-556852063353', 'Diana Stedman', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 43.0, NULL, false, '43.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 42.0, NULL, false, '42.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 47.0, NULL, true, '(47.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 39.0, NULL, false, '39.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 37.0, NULL, false, '37.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '809b2dbf-9d92-57be-a4e2-556852063353' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 45.0, NULL, false, '45.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

UPDATE public.sailors
SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), 'CHN 214467'),
  gender = COALESCE(NULLIF(trim(gender), ''), 'F'),
  updated_at = NOW()
WHERE id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879';
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '95de81ab-1dce-5a64-aceb-efb2e53ceaa5', '03beb519-c2a4-45e7-a7a1-faf0d1cc0879', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Qinghua Hu', 'CHN 214467', 'individual',
  99, 516.0, 466.0, 'F', 'CHN',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: CHN 214467. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  'ece2710f-9628-5a8c-9271-d57075377191',
  (SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  '03beb519-c2a4-45e7-a7a1-faf0d1cc0879', 'Qinghua Hu', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 35.0, NULL, false, '35.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 49.0, NULL, false, '49.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 30.0, NULL, false, '30.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 40.0, NULL, false, '40.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = '03beb519-c2a4-45e7-a7a1-faf0d1cc0879' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 36.0, NULL, false, '36.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at
) VALUES (
  'f66b693b-40aa-5704-8ae9-c5f5a92b99b2', 'Siri Biswas', 'ilca4-worlds25-usa-siri-biswas-f66b69', 'USA 170402', 'USA 170402',
  'N/A', 'USA', 'F', NOW(), NOW()
) ON CONFLICT (id) DO UPDATE SET
  sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4),
  updated_at = NOW();
INSERT INTO public.regatta_results (
  id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
  rank, total_score, nett_score, gender, nationality,
  is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
  evidence_notes, verification_status, verified_at, created_at, updated_at
) VALUES (
  '1bf94c85-a9fe-551b-a00b-0c23a93a3113', 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2', (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls'),
  'Siri Biswas', 'USA 170402', 'individual',
  100, 547.0, 497.0, 'F', 'USA',
  false, false, 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'https://2025ilca4youth.ilca-worlds.org/wp-content/uploads/sites/26/2025/08/Results-25-ILCA-4-Youth-Overallx.html', 'Official Sailwave Results (2025 ILCA 4 Youth World Championships, Cabrillo Beach Yacht Club)', 'online_sheet',
  'Official 2025 ILCA 4 Youth World Championships (Girls ILCA 4 Silver Fleet). Sail: USA 170402. Official Sailwave HTML on 2025ilca4youth.ilca-worlds.org (no official PDF published).', 'verified', NOW(), NOW(), NOW()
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
  '8029b1fc-f81c-5b99-80ac-306b8590ae27',
  (SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')),
  'f66b693b-40aa-5704-8ae9-c5f5a92b99b2', 'Siri Biswas', 1, 'solo', 'matched', false
) ON CONFLICT (id) DO NOTHING;
INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value) VALUES
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 1, 50.0, NULL, true, '(50.0)'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 2, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 3, 44.0, NULL, false, '44.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 4, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 5, 46.0, NULL, false, '46.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 6, 48.0, NULL, false, '48.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 7, 38.0, NULL, false, '38.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 8, 45.0, NULL, false, '45.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 9, 47.0, NULL, false, '47.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 10, 50.0, NULL, false, '50.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 11, 41.0, NULL, false, '41.0'),
  ((SELECT id FROM public.regatta_results WHERE sailor_id = 'f66b693b-40aa-5704-8ae9-c5f5a92b99b2' AND regatta_id = (SELECT id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls')), 12, 40.0, NULL, false, '40.0')
ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;

DO $$
DECLARE
  v_regatta_id uuid;
  v_results int;
  v_scores int;
  v_bad int;
BEGIN
  SELECT id INTO v_regatta_id FROM public.regattas WHERE slug = '2025-ilca-4-youth-worlds-girls';
  SELECT COUNT(*) INTO v_results FROM public.regatta_results WHERE regatta_id = v_regatta_id;
  SELECT COUNT(*) INTO v_scores
  FROM public.regatta_race_results rrr
  JOIN public.regatta_results rr ON rr.id = rrr.regatta_result_id
  WHERE rr.regatta_id = v_regatta_id;

  IF v_results <> 100 THEN
    RAISE EXCEPTION 'Expected 100 results for 2025-ilca-4-youth-worlds-girls, got %', v_results;
  END IF;
  IF v_scores <> 1200 THEN
    RAISE EXCEPTION 'Expected 1200 race scores for 2025-ilca-4-youth-worlds-girls, got %', v_scores;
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
    RAISE EXCEPTION 'Arithmetic reconciliation failed for % rows in 2025-ilca-4-youth-worlds-girls', v_bad;
  END IF;
END $$;

COMMIT;

-- 2025 New Zealand ILCA National Championships (ILCA 4) - Nelson Yacht Club, NZL
-- Source: https://www.sailwave.com/results/nelsonYC/2025%20Scott%20Construction%20NZ%20ILCA%20Championships.htm
-- Note: Official PDF corroboration unavailable on sailwave.com/results/nelsonYC/ or ilca.nz; verified directly against official Nelson Yacht Club Sailwave HTML.

BEGIN;

INSERT INTO public.regatta_events (
  id, name, slug, start_date, end_date, venue, organizer, classes,
  counts_for_ranking, is_selection_trial, schedule_summary, scoring_rules,
  nor_url, registration_url
) VALUES (
  'e41c3c94-a519-5500-883e-f4b8c3f22501',
  '2025 New Zealand ILCA National Championships',
  '2025-new-zealand-ilca-national-championships',
  '2025-01-16',
  '2025-01-19',
  'Nelson Yacht Club, Nelson, New Zealand',
  'New Zealand Laser Association & Nelson Yacht Club',
  '["ILCA 4", "ILCA 6", "ILCA 7"]'::jsonb,
  false,
  false,
  'Scott Construction 2025 New Zealand ILCA National Championships hosted by Nelson Yacht Club. 10 completed races for ILCA 4 (1 discard).',
  'Low Point System with 1 discard (Appendix A).',
  'https://www.sailwave.com/results/nelsonYC/2025%20Scott%20Construction%20NZ%20ILCA%20Championships.htm',
  'https://www.sailwave.com/results/nelsonYC/2025%20Scott%20Construction%20NZ%20ILCA%20Championships.htm'
) ON CONFLICT (slug) DO UPDATE SET
  venue = EXCLUDED.venue,
  organizer = EXCLUDED.organizer,
  updated_at = NOW();

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division,
  race_count, geography, boat_class, entry_type, min_participants, max_participants,
  counts_for_ranking, venue, organizer, status, official_results_url, official_results_source_name
) VALUES (
  'b71c3c94-a519-5500-883e-f4b8c3f22510',
  (SELECT id FROM public.regatta_events WHERE slug = '2025-new-zealand-ilca-national-championships'),
  '2025 New Zealand ILCA National Championships (ILCA 4)',
  '2025-nzl-ilca-nationals-ilca4',
  '2025-01-16',
  '2025-01-19',
  5,
  'Open',
  10,
  'NZL',
  'ILCA 4',
  'individual',
  1,
  1,
  false,
  'Nelson Yacht Club, Nelson, New Zealand',
  'New Zealand Laser Association & Nelson Yacht Club',
  'published',
  'https://www.sailwave.com/results/nelsonYC/2025%20Scott%20Construction%20NZ%20ILCA%20Championships.htm',
  'Official Sailwave Results (Nelson Yacht Club - Scott Construction 2025 NZ ILCA Championships)'
) ON CONFLICT (slug) DO UPDATE SET
  total_fleet_size = EXCLUDED.total_fleet_size,
  race_count = EXCLUDED.race_count,
  status = 'published',
  updated_at = NOW();

DO $$
DECLARE
  v_regatta_id uuid;
  v_payload jsonb := $json$[
    [1,"NZL","184689","Brooke Mundy","NYC","F",19.0,13.0,"a11e2501-0001-5000-8000-000000000001",1,"nzl-ilca4-brooke-mundy-184689",["(6.0 UFD)","2.0","1.0","2.0","1.0","1.0","1.0","1.0","2.0","2.0"]],
    [2,"NZL","196418","Lucy Luxford","CBYC","F",20.0,14.0,"a11e2501-0001-5000-8000-000000000002",1,"nzl-ilca4-lucy-luxford-196418",["1.0","1.0","2.0","1.0","(6.0 BFD)","2.0","2.0","3.0","1.0","1.0"]],
    [3,"NZL","206030","Ellie Tapper","MYC","F",33.0,28.0,"6f39af93-0b38-5b7c-afcf-ae506b9b077d",0,"",["3.0","(5.0)","3.0","3.0","4.0","3.0","3.0","2.0","4.0","3.0"]],
    [4,"NZL","170542","Madison Smith","WYC","F",37.0,32.0,"a11e2501-0001-5000-8000-000000000004",1,"nzl-ilca4-madison-smith-170542",["2.0","4.0","(5.0)","4.0","2.0","4.0","4.0","5.0","3.0","4.0"]],
    [5,"NZL","214902","Louis Yang","MSC","M",43.0,38.0,"e1341d3d-4d8b-46f3-8a7f-1d8ff2765c31",0,"",["4.0","3.0","4.0","(5.0)","3.0","5.0","5.0","4.0","5.0","5.0"]]
  ]$json$::jsonb;
  v_item jsonb; v_sid uuid; v_res_id uuid; v_sail text; v_raw text; v_clean text; v_disc boolean; v_score real; v_code text; v_idx int;
  v_url text := 'https://www.sailwave.com/results/nelsonYC/2025%20Scott%20Construction%20NZ%20ILCA%20Championships.htm';
  v_src text := 'Official Sailwave Results (Nelson Yacht Club - Scott Construction 2025 NZ ILCA Championships)';
  v_results int; v_scores int; v_bad int;
BEGIN
  SELECT id INTO v_regatta_id FROM public.regattas WHERE slug = '2025-nzl-ilca-nationals-ilca4';
  FOR v_item IN SELECT value FROM jsonb_array_elements(v_payload) LOOP
    v_sid := (v_item->>8)::uuid;
    v_sail := (v_item->>1) || ' ' || (v_item->>2);
    IF (v_item->>9)::int = 1 THEN
      INSERT INTO public.sailors (id, name, handle, sail_number, sail_number_ilca4, club, nationality, gender, created_at, updated_at)
      VALUES (v_sid, v_item->>3, v_item->>10, v_sail, v_sail, v_item->>4, v_item->>1, v_item->>5, NOW(), NOW())
      ON CONFLICT (id) DO UPDATE SET sail_number_ilca4 = COALESCE(NULLIF(trim(sailors.sail_number_ilca4), ''), EXCLUDED.sail_number_ilca4), updated_at = NOW();
    ELSE
      UPDATE public.sailors SET sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), v_sail), gender = COALESCE(NULLIF(trim(gender), ''), v_item->>5), updated_at = NOW() WHERE id = v_sid;
    END IF;

    INSERT INTO public.regatta_results (
      sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
      rank, total_score, nett_score, gender, nationality,
      is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
      evidence_notes, verification_status, verified_at, created_at, updated_at
    ) VALUES (
      v_sid, v_regatta_id, v_item->>3, v_sail, 'individual',
      (v_item->>0)::int, (v_item->>6)::real, (v_item->>7)::real, v_item->>5, v_item->>1,
      false, false, v_url, v_url, v_src, 'online_sheet',
      'Official 2025 New Zealand ILCA National Championships (ILCA 4 Fleet, Nelson Yacht Club). Sail: ' || v_sail || '. Official Sailwave HTML (no PDF published).',
      'verified', NOW(), NOW(), NOW()
    ) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
      rank = EXCLUDED.rank, total_score = EXCLUDED.total_score, nett_score = EXCLUDED.nett_score,
      entry_sail_number = EXCLUDED.entry_sail_number, verification_status = 'verified', updated_at = NOW()
    RETURNING id INTO v_res_id;

    INSERT INTO public.regatta_result_participants (regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit)
    VALUES (v_res_id, v_sid, v_item->>3, 1, 'solo', 'matched', false) ON CONFLICT DO NOTHING;

    v_idx := 0;
    FOR v_raw IN SELECT value::text FROM jsonb_array_elements_text(v_item->11) LOOP
      v_idx := v_idx + 1;
      v_disc := (left(v_raw, 1) = '(' AND right(v_raw, 1) = ')');
      v_clean := CASE WHEN v_disc THEN trim(substr(v_raw, 2, length(v_raw) - 2)) ELSE trim(v_raw) END;
      v_score := (regexp_match(v_clean, '^([0-9]+(?:\.[0-9]+)?)'))[1]::real;
      v_code := NULLIF(trim(regexp_replace(v_clean, '^[0-9]+(?:\.[0-9]+)?\s*', '')), '');
      INSERT INTO public.regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value)
      VALUES (v_res_id, v_idx, v_score, v_code, v_disc, v_raw)
      ON CONFLICT (regatta_result_id, race_number) DO UPDATE SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value;
    END LOOP;
  END LOOP;

  SELECT COUNT(*) INTO v_results FROM public.regatta_results WHERE regatta_id = v_regatta_id AND verification_status = 'verified';
  SELECT COUNT(*) INTO v_scores FROM public.regatta_race_results rrr JOIN public.regatta_results rr ON rr.id = rrr.regatta_result_id WHERE rr.regatta_id = v_regatta_id;
  IF v_results <> 5 OR v_scores <> 50 THEN
    RAISE EXCEPTION 'Expected 5 results & 50 race scores, got % / %', v_results, v_scores;
  END IF;
  SELECT COUNT(*) INTO v_bad FROM (
    SELECT rr.id, rr.total_score, rr.nett_score, COUNT(rrr.id) AS rc, SUM(rrr.score) AS ct, SUM(rrr.score) FILTER (WHERE NOT rrr.discarded) AS cn
    FROM public.regatta_results rr JOIN public.regatta_race_results rrr ON rrr.regatta_result_id = rr.id
    WHERE rr.regatta_id = v_regatta_id GROUP BY rr.id, rr.total_score, rr.nett_score
  ) t WHERE rc <> 10 OR abs(ct - total_score) > 0.05 OR abs(cn - nett_score) > 0.05;
  IF v_bad > 0 THEN
    RAISE EXCEPTION 'Arithmetic reconciliation failed for % rows', v_bad;
  END IF;
END $$;

COMMIT;

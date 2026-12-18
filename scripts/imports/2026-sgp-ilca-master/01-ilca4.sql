-- Singapore ILCA Master Open Championship 2026 (ILCA 4) — NSRCC Seasports Centre, Singapore
-- Event: 21–22 November 2026 (Finalized 24 Nov 2026 14:41)
-- Official Final PDF: https://www.racingrulesofsailing.org/documents/217047 (Event: https://www.racingrulesofsailing.org/documents/15689/event)
-- 39 entries (37 starters + 2 DNC), 6 races, 1 discard, Appendix A. Visually verified against rendered PDF pages 1–2.

BEGIN;

INSERT INTO public.regatta_events (
  id, name, slug, start_date, end_date, venue, organizer, classes,
  counts_for_ranking, is_selection_trial, schedule_summary, scoring_rules,
  nor_url, registration_url
) VALUES (
  'e41c3c94-a519-5500-883e-f4b8c3f26112',
  'Singapore ILCA Master Open Championship 2026',
  'singapore-ilca-master-open-championship-2026',
  '2026-11-21',
  '2026-11-22',
  'NSRCC Seasports Centre, Singapore',
  'Constant Wind Sea Sport Centre & Singapore Sailing Federation',
  '["ILCA 4", "ILCA 6", "ILCA 7"]'::jsonb,
  true,
  false,
  'Singapore ILCA Master (Incorporating ILCA 6 and ILCA 4 Championships). 6 completed races for ILCA 4 (39 entries, 1 discard). Official final PDF on RacingRulesOfSailing (doc 217047).',
  'Low Point System with 1 discard (Appendix A). Counts toward SGP ILCA 4 Best 3 of 5 national ranking.',
  'https://www.racingrulesofsailing.org/documents/15689/event',
  'https://www.racingrulesofsailing.org/documents/15689/event'
) ON CONFLICT (slug) DO UPDATE SET
  venue = EXCLUDED.venue,
  organizer = EXCLUDED.organizer,
  counts_for_ranking = true,
  updated_at = NOW();

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division,
  race_count, geography, boat_class, entry_type, min_participants, max_participants,
  counts_for_ranking, venue, organizer, status, official_results_url, official_results_source_name
) VALUES (
  'b71c3c94-a519-5500-883e-f4b8c3f26114',
  (SELECT id FROM public.regatta_events WHERE slug = 'singapore-ilca-master-open-championship-2026'),
  'Singapore ILCA Master Open Championship 2026 (ILCA 4)',
  'singapore-ilca-master-open-2026-ilca4',
  '2026-11-21',
  '2026-11-22',
  39,
  'Open',
  6,
  'SGP',
  'ILCA 4',
  'individual',
  1,
  1,
  true,
  'NSRCC Seasports Centre, Singapore',
  'Constant Wind Sea Sport Centre & Singapore Sailing Federation',
  'published',
  'https://www.racingrulesofsailing.org/documents/217047',
  'Official Final Results PDF (Singapore ILCA Master 2026, RacingRulesOfSailing doc 217047)'
) ON CONFLICT (slug) DO UPDATE SET
  total_fleet_size = EXCLUDED.total_fleet_size,
  race_count = EXCLUDED.race_count,
  counts_for_ranking = true,
  status = 'published',
  updated_at = NOW();

DO $$
DECLARE
  v_regatta_id uuid;
  v_payload jsonb := $json$[[1,"Ethan Lee","229362","M","PA","SGP",22,12,0,"c4e262cc-1d16-4e95-90a0-c168b25c2de1",["6","1","(10)","1","3","1"]],[2,"Lim Yuk Jun","225182","M","SAFYC","SGP",28,12,0,"26414c39-ffe4-417d-aabc-a577d6355fd5",["1","2","3","3","(16)","3"]],[3,"Ethan Chia Han Wei","228368","M","SAFYC","SGP",37,15,0,"156283b1-fac6-48ba-a530-bd5a78d77114",["3","5","(22)","4","1","2"]],[4,"Desiree Lee Yuet Chi","226897","F","RVYC","SGP",32,19,0,"7a1b19c2-78a8-414c-8acf-a6dc6f7fb617",["4","4","1","(13)","5","5"]],[5,"Ashlea Tham Yan Shuang","228468","F","PA","SGP",50,25,0,"90b36217-ca95-4a90-b8f3-a502537842ab",["2","3","(25)","9","2","9"]],[6,"Julien Christian Petracco","221687","M","SAFYC","SGP",53,41,0,"266451eb-c8e3-4485-9e81-bcf4cff922d9",["11","(12)","6","5","11 SCP","8"]],[7,"Lyric Li Yuxuan","728","F","SAFYC","SGP",61,44,0,"49951b17-f523-4f27-b5a1-b215d311ff3e",["5","16","(17)","2","4","17"]],[8,"Jonathan Kwok Kum Loong","214808","M","CSC","SGP",69,49,0,"9850df41-2b48-4891-b2aa-c9453aa2051c",["7","13","2","(20)","17","10"]],[9,"Damien Huang","229214","M","SAFYC","SGP",70,49,0,"644b1498-1f04-4e1e-b7a0-f2bd29f874d7",["8","9","7","12","13","(21)"]],[10,"Caleb Peck Rui Kai","225221","M","PA","SGP",80,53,0,"4ddc7a93-d74c-4679-bc2f-ba7d95e8f76f",["18","6","9","10","10","(27)"]],[11,"Liao ZhiTing","21","M","SAFYC","SGP",80,55,0,"f9138c57-b669-4793-bb7e-0532eb4ad7b3",["17","8","4","7","19","(25)"]],[12,"Jayden Zi Xi Bai","225261","M","PA","SGP",85,57,0,"3b678e7c-898f-4784-b309-d092393af6b5",["9","14","24","(28)","6","4"]],[13,"Isla Lee Zhi Xi","8","F","SAFYC","SGP",95,66,0,"30aec088-71bd-46a8-b21c-bc634cba3cc6",["10","7","23","6","20","(29)"]],[14,"Amandine Zoe Pitsilis","219725","F","CSC","FRA",90,67,0,"328bdcaa-1773-4bb8-801d-c845c11f2667",["16","15","8","(23)","21","7"]],[15,"Lim Rui Kai, Lucas","223355","M","SAFYC","SGP",91,69,0,"25404662-9da1-43a2-8608-9a7e82e40235",["14","18","11","11","(22)","15"]],[16,"Isaiah Yap Chor Hong","227463","M","CSC","SGP",101,73,0,"263ef930-f0ec-4d7a-8ca9-cb19b1cc52d1",["20","11","14","14","(28)","14"]],[17,"Charles Kong Shing Chak","227676","M","CSC","SGP",109,79,0,"aada8925-cb09-4adb-8bdc-c6b8c2d0a20d",["12","10","13","29","15","(30)"]],[18,"Kong Sze Sen Cecilia","227678","F","CSC","SGP",103,81,0,"e4ec252a-fee9-40d0-9c1b-5145a55b800c",["(22)","19","19","17","14","12"]],[19,"Josh Yong Jun Ong","217034","M","SAFYC","SGP",121,83,0,"607e25ec-a16d-47e7-9782-8cc5406fdd93",["23","21","5","8","(38 UFD)","26"]],[20,"Kate Yeh Zi Ning","222437","F","CSC","SGP",118,90,0,"fad31990-f21e-4cc5-948c-0708b8e6a4eb",["21","20","(28)","19","24","6"]],[21,"Cory Loh Zhi Hang","87","M","CWSS","SGP",123,91,0,"349ab29d-e6dc-4f7c-a411-405f440292df",["13","17","27","26","8","(32)"]],[22,"Lauren Lim Xiu Qing","216431","F","CSC","SGP",120,94,0,"5fef1999-39e8-57bd-9e60-a8a9de0eead2",["24","(26)","20","25","12","13"]],[23,"Chengwei Zhao","222257","M","SAFYC","SGP",133,101,0,"657bae59-15d7-4720-917f-ac5815587e2b",["31","27","21","(32)","11","11"]],[24,"Callum Wong Joon Thang","214748","M","SAFYC","SGP",140,102,0,"a80d6ed2-6009-4b3d-9589-5f7ac6414a08",["15","34","12","16","25","(38 UFD)"]],[25,"Shin Lin Chen Rui","225176","M","SAFYC","SGP",136,104,0,"747fa344-5126-4ba1-a876-470a982620c7",["29 SCP","23","(32)","24","9","19"]],[26,"Yunosuke Ogawa","214779","M","CWSS","JPN",155,117,0,"ed3faabc-ccc0-42e5-8bad-72db72654fcf",["29","28","15","27","18","(38 UFD)"]],[27,"Tan Kai En Joel","214849","M","CSC","SGP",148,117,0,"79c4b615-7fb3-4c94-81f9-a962cf28d31e",["26","25","16","30","(31)","20"]],[28,"Xu Jiayan","16","M","SAFYC","CHN",154,119,0,"0465c273-5e02-48ab-91e8-ee1cca206f5c",["27","(35)","18","18","32","24"]],[29,"Mohamed Mikail Bin Mohamed Shahrom","220704","M","CSC","SGP",149,119,0,"d5e7f064-9541-43c7-99ae-2e29f6bf61ba",["(30)","22","29","21","29","18"]],[30,"Rayson Lee Yin Yi","208","M","SAFYC","SGP",153,120,0,"9ab9e8c2-896a-4d8f-8049-0878e7d210ba",["19","(33)","26","22","30","23"]],[31,"Kye Tang","226900","M","SAFYC","SGP",165,127,0,"3b6b57ca-a94a-43bd-ad12-5488652f7886",["32","24","30","15","26","(38 UFD)"]],[32,"Jared Soon Kit Liew","218281","M","PA","SGP",177,144,0,"85114e8d-2560-414e-a70d-f748a087922d",["28","30","(33)","33","33","20 SCP"]],[33,"Caleb Cao Zhixuan","225207","M","CSC","SGP",177,144,0,"1308ee47-a24a-4248-8040-427a48391187",["(33)","31","31","31","23","28"]],[34,"Arun John Behl","214728","M","CSC","USA",189,154,0,"c3a8a655-b076-4d42-bcac-442d764e9fa7",["(35)","29","35","34","34","22"]],[35,"Wenxin Ji","221688","F","SAFYC","SGP",208,170,0,"ed5a6443-0e84-404c-b47d-122724d68aa3",["(38 NSC)","38 RET","36","38 DNF","27","31"]],[36,"Song Boan","13","M","XH","CHN",209,171,0,"db6fab2e-40dd-569e-a371-d12d94c4a4a6",["34","32","34","(38 SCP)","38 UFD","33"]],[37,"Tristan Tham Zheng Qi","82","M","CSC","SGP",228,190,0,"a11e2612-0069-5000-8000-000000001626",["(38 NSC)","38 DNF","38 DNF","38 NSC","38 DNF","38 RET"]],[38,"Tomas Agea Maxin","221062","M","CWSS","ESP",240,200,1,"b2ac2f10-1544-406e-af54-98c92a0c9c54",["(40 DNC)","40 DNC","40 DNC","40 DNC","40 DNC","40 DNC"]],[38,"Wong Weikai Zachary","221061","M","RVYC","SGP",240,200,1,"ec69d8a1-8f12-4ca3-a99c-d3e18d096b2a",["(40 DNC)","40 DNC","40 DNC","40 DNC","40 DNC","40 DNC"]]]$json$::jsonb;
  v_item jsonb; v_sid uuid; v_res_id uuid; v_raw text; v_clean text; v_disc boolean; v_score real; v_code text; v_idx int;
  v_url text := 'https://www.racingrulesofsailing.org/documents/217047';
  v_src text := 'Official Final Results PDF (Singapore ILCA Master 2026, RacingRulesOfSailing doc 217047)';
  v_results int; v_scores int; v_bad int;
BEGIN
  SELECT id INTO v_regatta_id FROM public.regattas WHERE slug = 'singapore-ilca-master-open-2026-ilca4';
  FOR v_item IN SELECT value FROM jsonb_array_elements(v_payload) LOOP
    v_sid := (v_item->>9)::uuid;
    UPDATE public.sailors
    SET
      sail_number_ilca4 = COALESCE(NULLIF(trim(sail_number_ilca4), ''), v_item->>2),
      gender = COALESCE(NULLIF(trim(gender), ''), v_item->>3),
      updated_at = NOW()
    WHERE id = v_sid;

    INSERT INTO public.regatta_results (
      sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
      rank, total_score, nett_score, gender, nationality,
      is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name, evidence_type,
      evidence_notes, verification_status, verified_at, created_at, updated_at
    ) VALUES (
      v_sid, v_regatta_id, v_item->>1, v_item->>2, 'individual',
      (v_item->>0)::int, (v_item->>6)::real, (v_item->>7)::real, v_item->>3, v_item->>5,
      ((v_item->>8)::int = 1), false, v_url, v_url, v_src, 'official_pdf',
      'Official Final Results PDF (Singapore ILCA Master 2026, NSRCC Seasports Centre, ILCA 4 Class). Sail: ' || (v_item->>2) || ', Club: ' || (v_item->>4) || '. Visually verified against rendered PDF pages 1–2.',
      'verified', NOW(), NOW(), NOW()
    ) ON CONFLICT (sailor_id, regatta_id) DO UPDATE SET
      rank = EXCLUDED.rank, total_score = EXCLUDED.total_score, nett_score = EXCLUDED.nett_score,
      entry_sail_number = EXCLUDED.entry_sail_number, is_dns = EXCLUDED.is_dns,
      verification_status = 'verified', updated_at = NOW()
    RETURNING id INTO v_res_id;

    INSERT INTO public.regatta_result_participants (regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit)
    VALUES (v_res_id, v_sid, v_item->>1, 1, 'solo', 'matched', true) ON CONFLICT DO NOTHING;

    v_idx := 0;
    FOR v_raw IN SELECT value::text FROM jsonb_array_elements_text(v_item->10) LOOP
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
  IF v_results <> 39 OR v_scores <> 234 THEN
    RAISE EXCEPTION 'Expected 39 results & 234 race scores, got % / %', v_results, v_scores;
  END IF;
  SELECT COUNT(*) INTO v_bad FROM (
    SELECT rr.id, rr.total_score, rr.nett_score, COUNT(rrr.id) AS rc, SUM(rrr.score) AS ct, SUM(rrr.score) FILTER (WHERE NOT rrr.discarded) AS cn
    FROM public.regatta_results rr JOIN public.regatta_race_results rrr ON rrr.regatta_result_id = rr.id
    WHERE rr.regatta_id = v_regatta_id GROUP BY rr.id, rr.total_score, rr.nett_score
  ) t WHERE rc <> 6 OR abs(ct - total_score) > 0.05 OR abs(cn - nett_score) > 0.05;
  IF v_bad > 0 THEN
    RAISE EXCEPTION 'Arithmetic reconciliation failed for % rows', v_bad;
  END IF;
END $$;

COMMIT;

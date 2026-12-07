BEGIN;
DO $$
DECLARE
  v_event_id uuid;
  v_reg jsonb;
  v_regatta_id uuid;
  v_row jsonb;
  v_sailor_id uuid;
  v_cnt int;
  v_rr_id uuid;
  v_idx int;
  v_rc jsonb;
  v_rnum int;
  v_rpts real;
  v_rcode text;
  v_rdisc boolean;
  v_rraw text;
  v_res_cnt int;
  v_race_cnt int;
  v_bad_rows int;
  v_payload jsonb := '[{"slug":"sdat-asaf-india-international-youth-2026-optimist-boys","name":"11th India International Regatta / SDAT ASAF Youth 2026 (Optimist Boys)","division":"Boys","fleet_size":37,"race_count":10,"score_count":370,"rows":[[1,"IND","IND 1639","Krishna Venkitachalam","M","Royal Madras Yacht Club",16.0,23.0,[1,-7,5,1,1,1,1,1,4,1]],[2,"MAS","MAS 902","Khairulilzani Bin Mohd Afendy","M","Malaysia Sailing Association",24.0,39.0,[2,1,2,3,4,5,2,3,2,-15]],[3,"IND","IND 1644","Ravi Kumar Benneollu","M","Telangana Sailing Association",32.0,41.0,[-9,4,4,5,2,3,4,2,3,5]],[4,"IND","IND 1673","Aldrin Antony","M","Trishna Sailing Club",37.0,62.0,[3,3,-25,2,3,2,3,9,1,11]],[5,"IND","IND 1820","Virat","M","Trishna Sailing Club",76.0,114.0,[4,2,3,[4,38.0,"RET",1,"(38.0 RET)"],6,15,11,12,13,10]],[6,"IND","IND 1689","Nirudu Badrinath","M","Telangana Sailing Association",81.0,99.0,[8,13,7,16,8,4,6,13,6,-18]],[7,"IND","IND 1681","Jagrav Kumar","M","NSS",82.0,98.4,[13,12,14,6,13,6,[7,16.4,"SCP",1,"(16.4 SCP)"],6,8,4]],[8,"MAS","MAS 905","Khairuliman Bin Mohd Afendy","M","Kedah Sailing Association",90.0,111.0,[7,10,20,4,5,8,-21,15,19,2]],[9,"IRL","IRL 1691","Jamie Blennerhassett","M","Kinsale Yacht Club",92.0,114.0,[-22,9,17,15,17,9,7,10,5,3]],[10,"SRI","SRI 207","SELLAPPERUMAGE SHEM DANIEL FERNANDO","M","Royal Colombo Yatch Club",98.0,115.0,[16,11,13,14,11,-17,8,7,11,7]],[11,"IND","IND 1466","Vutla Narasimha","M","Telangana Sailing Association",102.0,120.0,[12,6,9,12,14,14,-18,8,18,9]],[12,"IND","IND 4014","Nilkondala Mani","M","Telangana Sailing Association",103.0,126.0,[10,17,12,7,19,12,14,5,7,-23]],[13,"SEY","SEY 16","Dominic Alf Esparon","M","Seychelles Yachting Association",105.0,127.0,[18,20,-22,9,9,11,9,4,9,16]],[14,"IND","IND 1626","Ayush Dipak Nikam","M","CESC",118.0,139.0,[5,15,10,-21,7,13,13,19,17,19]],[15,"IND","IND 1617","Palthya Ravi Nayak","M","Telangana Sailing Association",125.0,148.0,[19,18,-23,18,10,7,12,11,10,20]],[16,"SEY","SEY 7","MELCHIOR NATHAN GERALD CONSTANCE","M","Seychelles Yachting Association",127.0,165.0,[27,22,16,10,[5,38.0,"UFD",1,"(38.0 UFD)"],10,10,14,12,6]],[17,"IND","IND 4010","Akshay Venkat Devane","M","Telangana Sailing Association",147.0,185.0,[31,8,1,17,12,24,[7,38.0,"UFD",1,"(38.0 UFD)"],17,20,17]],[18,"IND","IND 4012","Vishal","M","Telangana Sailing Association",150.0,188.0,[15,23,8,8,16,18,[7,38.0,"UFD",1,"(38.0 UFD)"],16,[9,38.0,"NSC",0,"38.0 NSC"],8]],[19,"IND","IND 1819","Yuvraaj Sirohi","M","Trishna Sailing Club",153.0,175.0,[11,19,15,13,-22,21,15,21,16,22]],[20,"SRI","SRI 203","Dhiren Aven Perera","M","Ceylon Motor Yacht Club - Sri Lanka",167.0,195.0,[20,21,19,11,15,16,23,20,22,-28]],[21,"IND","IND 1627","Sarthak Sudhir Nalawade","M","CESC",179.0,217.0,[17,25,21,22,[5,38.0,"RET",1,"(38.0 RET)"],19,17,29,15,14]],[22,"SRI","SRI 397","HAREN DINETH WICKRAMATILLAKE","M","Royal Colombo Yacht Club",182.0,220.0,[14,5,6,[4,38.0,"DNF",1,"(38.0 DNF)"],18,27,24,24,26,[10,38.0,"DNF",0,"38.0 DNF"]]],[23,"IRL","IRL 1576","Benjamin Chaix","M","Tralee Bay Sailing Club",188.0,226.0,[21,14,18,19,[5,38.0,"UFD",1,"(38.0 UFD)"],20,19,28,23,26]],[24,"MRI","MRI 3","Desire Raitley Kyle Cristivee","M","Mauritius Yachting Association",203.0,241.0,[23,[2,38.0,"DNF",1,"(38.0 DNF)"],[3,38.0,"DNF",0,"38.0 DNF"],24,21,22,16,18,14,27]],[25,"IND","IND 1733","Ragul Nathan","M","Royal Madras Yacht Club",211.0,249.0,[28,27,27,[4,38.0,"UFD",1,"(38.0 UFD)"],24,25,20,22,25,13]],[26,"IND","IND 1642","LOKESH K","M","Telangana Sailing Association",225.0,263.0,[25,26,26,20,20,[6,38.0,"UFD",1,"(38.0 UFD)"],[7,38.0,"UFD",0,"38.0 UFD"],25,21,24]],[27,"IND","IND 4009","ASHARAF","M","Telangana Sailing Association",225.0,254.0,[26,24,24,28,23,26,27,23,24,-29]],[28,"IND","IND 1224","VYOM PRASHANT JADHAV","M","Yachting Association of Maharashtra - YA",242.0,280.0,[34,[2,38.0,"DNF",1,"(38.0 DNF)"],[3,38.0,"UFD",0,"38.0 UFD"],25,26,30,22,26,29,12]],[29,"IND","IND 639","G M Rohith Krish","M","Royal Madras Yacht Club",246.0,279.0,[29,30,31,26,28,29,25,-33,27,21]],[30,"SWE","SWE 4928","Sverre Johann Caspar Bimberg","M","Lidingö Jolleseglare",248.0,286.0,[6,16,11,[4,38.0,"DNF",1,"(38.0 DNF)"],[5,38.0,"DNF",0,"38.0 DNF"],[6,38.0,"DNF",0,"38.0 DNF"],[7,38.0,"DNC",0,"38.0 DNC"],[8,38.0,"DNC",0,"38.0 DNC"],[9,38.0,"DNC",0,"38.0 DNC"],25]],[31,"IND","IND 1734","A Asarf Ali","M","Royal Madras Yacht Club",251.0,289.0,[30,29,28,23,[5,38.0,"DNF",1,"(38.0 DNF)"],28,28,27,28,30]],[32,"IND","IND 1732","B Arnav Pillai","M","Royal Madras Yacht Club",267.0,305.0,[33,31,30,27,27,31,26,31,31,[10,38.0,"RET",1,"(38.0 RET)"]]],[33,"IND","IND 122","Mohd. Amaan Shaikh","M","Yachting Association of Maharashtra",286.0,324.0,[24,[2,38.0,"RET",1,"(38.0 RET)"],[3,38.0,"DNF",0,"38.0 DNF"],[4,38.0,"RET",0,"38.0 RET"],25,23,30,32,[9,38.0,"NSC",0,"38.0 NSC"],[10,38.0,"DNF",0,"38.0 DNF"]]],[34,"IND","IND 1736","K Dharshan","M","Royal Madras Yacht Club",292.0,330.0,[32,28,29,[4,38.0,"DNF",1,"(38.0 DNF)"],[5,38.0,"DNF",0,"38.0 DNF"],[6,38.0,"UFD",0,"38.0 UFD"],29,30,30,[10,38.0,"RET",0,"38.0 RET"]]],[35,"IND","IND 2110","Aahil Ashpak Shaikh","M","Yachting Association of Maharashtra",342.0,380.0,[[1,38.0,"DNC",1,"(38.0 DNC)"],[2,38.0,"RET",0,"38.0 RET"],[3,38.0,"DNF",0,"38.0 DNF"],[4,38.0,"DNF",0,"38.0 DNF"],[5,38.0,"DNF",0,"38.0 DNF"],[6,38.0,"DNF",0,"38.0 DNF"],[7,38.0,"RET",0,"38.0 RET"],[8,38.0,"RET",0,"38.0 RET"],[9,38.0,"DNF",0,"38.0 DNF"],[10,38.0,"DNF",0,"38.0 DNF"]]],[35,"IND","IND 1665","Shivaay Shekar","M","TNSA",342.0,380.0,[[1,38.0,"DNC",1,"(38.0 DNC)"],[2,38.0,"DNF",0,"38.0 DNF"],[3,38.0,"UFD",0,"38.0 UFD"],[4,38.0,"RET",0,"38.0 RET"],[5,38.0,"RET",0,"38.0 RET"],[6,38.0,"DNF",0,"38.0 DNF"],[7,38.0,"RET",0,"38.0 RET"],[8,38.0,"DNF",0,"38.0 DNF"],[9,38.0,"DNF",0,"38.0 DNF"],[10,38.0,"DNF",0,"38.0 DNF"]]],[35,"IND","IND 1505","Yudhveer Singh","M","EME Sailing Association",342.0,380.0,[[1,38.0,"DNF",1,"(38.0 DNF)"],[2,38.0,"DNF",0,"38.0 DNF"],[3,38.0,"DNF",0,"38.0 DNF"],[4,38.0,"DNF",0,"38.0 DNF"],[5,38.0,"DNF",0,"38.0 DNF"],[6,38.0,"DNF",0,"38.0 DNF"],[7,38.0,"DNF",0,"38.0 DNF"],[8,38.0,"DNF",0,"38.0 DNF"],[9,38.0,"DNF",0,"38.0 DNF"],[10,38.0,"DNF",0,"38.0 DNF"]]]]},{"slug":"sdat-asaf-india-international-youth-2026-optimist-girls","name":"11th India International Regatta / SDAT ASAF Youth 2026 (Optimist Girls)","division":"Girls","fleet_size":11,"race_count":10,"score_count":110,"rows":[[1,"IRL","IRL 1688","Philippa Aisling Cox Arthurs","F","Royal St George Yacht Club / LDYC",14.0,21.0,[2,2,3,1,-7,1,1,1,2,1]],[2,"IND","IND 1770","Shringhari Roy","F","Secunderabad Sailing Club",16.0,20.6,[1,1,[3,4.6,"SCP",1,"(4.6 SCP)"],3,1,2,2,2,1,3]],[3,"IRL","IRL 1596","Lilly Sheridan","F","Royal Cork Yacht Club/Waterford Harbour",26.0,31.0,[3,4,-5,2,2,3,3,3,4,2]],[4,"IND","IND 1716","Sk Rameeza Bhanu","F","Telangana Sailing Association",40.0,47.0,[6,5,2,-7,3,5,6,6,3,4]],[5,"IND","IND 1148","Vantava Raguraman","F","TNSA",44.0,56.0,[4,3,4,4,8,7,5,4,5,[10,12.0,"DNF",1,"(12.0 DNF)"]]],[6,"IND","IND 1366","Siddhi Tandon","F","NSS Bhopal",47.0,56.0,[-9,7,7,5,4,4,4,5,6,5]],[7,"IND","IND 1771","Sai Vaneesha Alampur","F","Secundenderabad Sailing Club",65.0,77.0,[[1,12.0,"DNC",1,"(12.0 DNC)"],6,6,6,5,6,7,7,10,[10,12.0,"DNF",0,"12.0 DNF"]]],[8,"IRL","IRL 1595","Lucia Rosenkowtiz","F","Waterford Harbour Sailing Club",73.0,85.0,[8,9,10,8,6,8,8,9,7,[10,12.0,"DNF",1,"(12.0 DNF)"]]],[9,"IND","IND 4001","SAKSHI KUMARI","F","Telangana Sailing Association",80.0,92.0,[5,8,9,[4,12.0,"RET",1,"(12.0 RET)"],[5,12.0,"DNF",0,"12.0 DNF"],[6,12.0,"DNF",0,"12.0 DNF"],[7,12.0,"UFD",0,"12.0 UFD"],8,8,6]],[10,"IND","IND 1156","Srishti Singh","F","Secunderabad Sailing Club",91.0,103.0,[7,[2,12.0,"DNF",1,"(12.0 DNF)"],8,[4,12.0,"RET",0,"12.0 RET"],[5,12.0,"DNF",0,"12.0 DNF"],9,10,[8,12.0,"RET",0,"12.0 RET"],9,[10,12.0,"DNF",0,"12.0 DNF"]]],[11,"IND","IND 1667","VRITIKA SANDEEP MHATRE","F","Yachting Association of Maharashtra - YA",94.0,106.0,[[1,12.0,"DNC",1,"(12.0 DNC)"],10,11,[4,12.0,"RET",0,"12.0 RET"],9,10,9,10,11,[10,12.0,"DNF",0,"12.0 DNF"]]]]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES (
    '11th India International Regatta / SDAT ASAF Youth Sailing Championship 2026',
    'sdat-asaf-india-international-youth-2026',
    '2026-01-03',
    '2026-01-10',
    'Tamil Nadu Sailing Association, Chennai, India',
    'Tamil Nadu Sailing Association / ASAF / YAI',
    '["Optimist"]'::jsonb,
    false,
    false
  )
  ON CONFLICT (slug) DO UPDATE
  SET name = EXCLUDED.name, start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date,
      venue = EXCLUDED.venue, organizer = EXCLUDED.organizer, updated_at = now()
  RETURNING id INTO v_event_id;

  FOR v_reg IN SELECT * FROM jsonb_array_elements(v_payload)
  LOOP
    INSERT INTO regattas (
      name, slug, event_id, date, end_date, total_fleet_size, division, race_count,
      geography, boat_class, counts_for_ranking, venue, organizer,
      official_results_url, official_results_source_name, status
    )
    VALUES (
      v_reg->>'name',
      v_reg->>'slug',
      v_event_id,
      '2026-01-03',
      '2026-01-10',
      (v_reg->>'fleet_size')::int,
      v_reg->>'division',
      (v_reg->>'race_count')::int,
      'IND',
      'Optimist',
      false,
      'Tamil Nadu Sailing Association, Chennai, India',
      'Tamil Nadu Sailing Association / ASAF / YAI',
      'https://api.iiregatta.in/uploads/OPTIMIST_FINAL_RESULTS_86d801ed37.pdf',
      'SDAT ASAF Indian International Youth Sailing Championship 2026 - Optimist Final Results PDF (iiregatta.in)',
      'published'
    )
    ON CONFLICT (slug) DO UPDATE
    SET name = EXCLUDED.name, event_id = EXCLUDED.event_id, date = EXCLUDED.date, end_date = EXCLUDED.end_date,
        total_fleet_size = EXCLUDED.total_fleet_size, division = EXCLUDED.division, race_count = EXCLUDED.race_count,
        boat_class = EXCLUDED.boat_class, counts_for_ranking = false,
        official_results_url = EXCLUDED.official_results_url, official_results_source_name = EXCLUDED.official_results_source_name,
        status = 'published', updated_at = now()
    RETURNING id INTO v_regatta_id;

    FOR v_row IN SELECT * FROM jsonb_array_elements(v_reg->'rows')
    LOOP
      v_sailor_id := NULL;
      SELECT id INTO v_sailor_id FROM sailors
      WHERE lower(trim(name)) = lower(trim(v_row->>3)) AND nationality = (v_row->>1)
      LIMIT 1;
      IF v_sailor_id IS NULL THEN
        SELECT s.id INTO v_sailor_id FROM sailor_aliases sa
        JOIN sailors s ON s.id = sa.sailor_id
        WHERE lower(trim(sa.alias_name)) = lower(trim(v_row->>3)) AND s.nationality = (v_row->>1)
        LIMIT 1;
      END IF;
      IF v_sailor_id IS NULL THEN
        SELECT count(*), min(id::text)::uuid INTO v_cnt, v_sailor_id
        FROM sailors WHERE lower(trim(name)) = lower(trim(v_row->>3));
        IF v_cnt <> 1 THEN v_sailor_id := NULL; END IF;
      END IF;
      IF v_sailor_id IS NULL THEN
        INSERT INTO sailors (name, handle, nationality, gender, sail_number, club)
        VALUES (
          v_row->>3,
          trim(both '-' from regexp_replace(lower(COALESCE(NULLIF(regexp_replace(v_row->>3, '[^a-zA-Z0-9]+', '-', 'g'), '-'), 'sailor')), '^-+|-+$', '', 'g')) || '-' || substr(gen_random_uuid()::text, 1, 8),
          v_row->>1,
          NULLIF(v_row->>4, ''),
          v_row->>2,
          v_row->>5
        )
        RETURNING id INTO v_sailor_id;
      END IF;

      INSERT INTO regatta_results (
        sailor_id, regatta_id, entry_sail_number, rank, nett_score, total_score,
        gender, nationality, official_url, evidence_notes, verification_status, verified_at
      )
      VALUES (
        v_sailor_id, v_regatta_id, v_row->>2, (v_row->>0)::int, (v_row->>6)::real, (v_row->>7)::real,
        NULLIF(v_row->>4, ''), v_row->>1, 'https://api.iiregatta.in/uploads/OPTIMIST_FINAL_RESULTS_86d801ed37.pdf',
        format('Visually verified against official final PDF (as of 18:31 Jan 9, 2026) from iiregatta.in (SailNo: %s, Club: %s).', v_row->>2, v_row->>5),
        'verified', now()
      )
      ON CONFLICT (sailor_id, regatta_id) DO UPDATE
      SET entry_sail_number = EXCLUDED.entry_sail_number, rank = EXCLUDED.rank, nett_score = EXCLUDED.nett_score,
          total_score = EXCLUDED.total_score, gender = EXCLUDED.gender, nationality = EXCLUDED.nationality,
          official_url = EXCLUDED.official_url, evidence_notes = EXCLUDED.evidence_notes,
          verification_status = 'verified', verified_at = now(), updated_at = now()
      RETURNING id INTO v_rr_id;

      INSERT INTO regatta_result_participants (
        regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
      )
      VALUES (v_rr_id, v_sailor_id, v_row->>3, 1, 'solo', 'matched', true)
      ON CONFLICT (regatta_result_id, display_order) DO UPDATE
      SET sailor_id = EXCLUDED.sailor_id, source_name = EXCLUDED.source_name, updated_at = now();

      v_idx := 0;
      FOR v_rc IN SELECT * FROM jsonb_array_elements(v_row->8)
      LOOP
        v_idx := v_idx + 1;
        IF jsonb_typeof(v_rc) = 'number' THEN
          v_rnum := v_idx;
          v_rdisc := (v_rc::int < 0);
          v_rpts := abs(v_rc::int)::real;
          v_rcode := NULL;
          v_rraw := CASE WHEN v_rdisc THEN format('(%s.0)', abs(v_rc::int)) ELSE format('%s.0', abs(v_rc::int)) END;
        ELSE
          v_rnum := (v_rc->>0)::int;
          v_rpts := (v_rc->>1)::real;
          v_rcode := NULLIF(v_rc->>2, '');
          v_rdisc := ((v_rc->>3)::int = 1);
          v_rraw := v_rc->>4;
        END IF;
        INSERT INTO regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value)
        VALUES (v_rr_id, v_rnum, v_rpts, v_rcode, v_rdisc, v_rraw)
        ON CONFLICT (regatta_result_id, race_number) DO UPDATE
        SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value, updated_at = now();
      END LOOP;
    END LOOP;

    SELECT count(*) INTO v_res_cnt FROM regatta_results WHERE regatta_id = v_regatta_id;
    IF v_res_cnt <> (v_reg->>'fleet_size')::int THEN
      RAISE EXCEPTION 'Expected % results for %, got %', v_reg->>'fleet_size', v_reg->>'slug', v_res_cnt;
    END IF;

    SELECT count(*) INTO v_race_cnt
    FROM regatta_race_results rrr
    JOIN regatta_results rr ON rr.id = rrr.regatta_result_id
    WHERE rr.regatta_id = v_regatta_id;
    IF v_race_cnt <> (v_reg->>'score_count')::int THEN
      RAISE EXCEPTION 'Expected % race scores for %, got %', v_reg->>'score_count', v_reg->>'slug', v_race_cnt;
    END IF;

    SELECT count(*) INTO v_bad_rows
    FROM (
      SELECT rr.id, rr.total_score, rr.nett_score,
             sum(rrr.score) AS calc_tot,
             sum(rrr.score) FILTER (WHERE NOT rrr.discarded) AS calc_nett
      FROM regatta_results rr
      JOIN regatta_race_results rrr ON rrr.regatta_result_id = rr.id
      WHERE rr.regatta_id = v_regatta_id
      GROUP BY rr.id, rr.total_score, rr.nett_score
    ) t
    WHERE abs(calc_tot - total_score) > 0.05 OR abs(calc_nett - nett_score) > 0.05;
    IF v_bad_rows > 0 THEN
      RAISE EXCEPTION 'Reconciliation failed for % rows in %', v_bad_rows, v_reg->>'slug';
    END IF;
  END LOOP;
END $$;
COMMIT;

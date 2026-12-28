BEGIN;

INSERT INTO wingfoil_regattas (id, status, data, updated_at)
VALUES (
  'sw-monsoon-series-gp3-2026',
  'published',
  $gp3${"id": "sw-monsoon-series-gp3-2026", "name": "2026 SW Monsoon Grand Prix 3 (Round 3 of 3)", "shortName": "SW Monsoon GP3", "dates": "10 - 11 October 2026", "venue": "National Sailing Centre, Singapore", "organizer": "Singapore Sailing Federation & Windsurfing Association Singapore", "format": "Slalom / Course / Marathon", "status": "Completed", "lifecycleStatus": "published", "scoringSystem": "3 races, 0 discards (Appendix A)", "seriesName": "2026 SW Monsoon Grand Prix Series", "seriesPart": "Round 3 of 3 (3 races completed)", "websiteUrl": "https://www.sailing.org.sg/events/357398", "noticeBoardUrl": "https://www.racingrulesofsailing.org/documents/14698/event", "rulesNotes": "Sailed: 3, Discards: 0, To count: 3, Entries: 12, Scoring system: Appendix A. Results are final as of 0:30 on 19 October 2026. Official sheet: GP3 Final Results.pdf, Racing Rules of Sailing document 212815. Combined series corroboration: Wingfoil Combined Series Final Results.pdf, document 212816, final as of 0:33 on 19 October 2026. Round 3 of the 2026 SW Monsoon Grand Prix Series held at National Sailing Centre.", "results": [{"rank": 1, "name": "Victoria Natasha Chew", "sailNumber": "1", "gender": "F", "ageCategory": "U16,U19", "schoolName": "", "club": "Constant Wind", "races": [{"score": 1}, {"score": 2}, {"score": 2}], "grossScore": 5, "nettScore": 5}, {"rank": 2, "name": "Ange Chew", "sailNumber": "15", "gender": "M", "ageCategory": "U16,U19", "schoolName": "", "club": "Constant Wind", "races": [{"score": 3}, {"score": 3}, {"score": 4}], "grossScore": 10, "nettScore": 10}, {"rank": 3, "name": "Ryo En Hua Bateman", "sailNumber": "23", "gender": "M", "ageCategory": "U16,U19", "schoolName": "", "club": "Windsurfing Association of Singapore", "races": [{"score": 5}, {"score": 4}, {"score": 3}], "grossScore": 12, "nettScore": 12}, {"rank": 4, "name": "Malo Pichoir", "sailNumber": "5", "gender": "M", "ageCategory": "U16,U19", "schoolName": "", "club": "Constant Wind", "races": [{"score": 2}, {"score": 1}, {"score": 13, "code": "DNF"}], "grossScore": 16, "nettScore": 16}, {"rank": 5, "name": "Mason Qifeng Lau", "sailNumber": "8", "gender": "M", "ageCategory": "U16,U19", "schoolName": "", "club": "Constant Wind", "races": [{"score": 4}, {"score": 8}, {"score": 5}], "grossScore": 17, "nettScore": 17}, {"rank": 6, "name": "Ryusai Hatano", "sailNumber": "46", "gender": "M", "ageCategory": "Open", "schoolName": "", "club": "PAssion Wave", "races": [{"score": 13, "code": "DNF"}, {"score": 7}, {"score": 1}], "grossScore": 21, "nettScore": 21}, {"rank": 7, "name": "Kate En Rui Bateman", "sailNumber": "21", "gender": "F", "ageCategory": "U16,U19", "schoolName": "CHIJ Secondary (Toa Payoh)", "club": "Windsurfing Association of Singapore", "races": [{"score": 13, "code": "DNF"}, {"score": 5}, {"score": 13, "code": "DNF"}], "grossScore": 31, "nettScore": 31}, {"rank": 8, "name": "Ker Wan Chew", "sailNumber": "18", "gender": "M", "ageCategory": "Grand Master", "schoolName": "", "club": "Constant Wind", "races": [{"score": 13, "code": "DNF"}, {"score": 6}, {"score": 13, "code": "DNF"}], "grossScore": 32, "nettScore": 32}, {"rank": 9, "name": "Cyrus Jing Yi Chiam", "sailNumber": "2", "gender": "M", "ageCategory": "U16,U19", "schoolName": "", "club": "Constant Wind", "races": [{"score": 13, "code": "DNF"}, {"score": 13, "code": "DNF"}, {"score": 13, "code": "DNF"}], "grossScore": 39, "nettScore": 39}, {"rank": 9, "name": "Tan Herng Yee", "sailNumber": "33", "gender": "M", "ageCategory": "U16,U19", "schoolName": "", "club": "SAF Yacht Club", "races": [{"score": 13, "code": "DNF"}, {"score": 13, "code": "DNF"}, {"score": 13, "code": "DNF"}], "grossScore": 39, "nettScore": 39}, {"rank": 11, "name": "Damien Gay", "sailNumber": "40", "gender": "M", "ageCategory": "Master", "schoolName": "", "club": "Constant Wind", "races": [{"score": 14, "code": "DNC"}, {"score": 14, "code": "DNC"}, {"score": 14, "code": "DNC"}], "grossScore": 42, "nettScore": 42}, {"rank": 11, "name": "Xavier Lau", "sailNumber": "42", "gender": "M", "ageCategory": "Master", "schoolName": "", "club": "Constant Wind", "races": [{"score": 14, "code": "DNC"}, {"score": 14, "code": "DNC"}, {"score": 14, "code": "DNC"}], "grossScore": 42, "nettScore": 42}]}$gp3$::jsonb,
  NOW()
)
ON CONFLICT (id) DO UPDATE
SET status = EXCLUDED.status,
    data = EXCLUDED.data,
    updated_at = NOW();

DO $$
DECLARE
  result_count integer;
  race_count integer;
  bad_rows integer;
BEGIN
  SELECT jsonb_array_length(data->'results') INTO result_count
  FROM wingfoil_regattas
  WHERE id = 'sw-monsoon-series-gp3-2026';

  IF result_count IS DISTINCT FROM 12 THEN
    RAISE EXCEPTION 'expected 12 GP3 WingFoil results, found %', result_count;
  END IF;

  SELECT COALESCE(SUM(jsonb_array_length(elem->'races')), 0) INTO race_count
  FROM wingfoil_regattas,
       LATERAL jsonb_array_elements(data->'results') elem
  WHERE id = 'sw-monsoon-series-gp3-2026';

  IF race_count IS DISTINCT FROM 36 THEN
    RAISE EXCEPTION 'expected 36 GP3 WingFoil race scores, found %', race_count;
  END IF;

  SELECT COUNT(*) INTO bad_rows
  FROM wingfoil_regattas,
       LATERAL jsonb_array_elements(data->'results') elem
  WHERE id = 'sw-monsoon-series-gp3-2026'
    AND (
      (SELECT COALESCE(SUM((race->>'score')::numeric), 0)
         FROM jsonb_array_elements(elem->'races') race)
        IS DISTINCT FROM (elem->>'grossScore')::numeric
      OR (SELECT COALESCE(SUM((race->>'score')::numeric), 0)
            FROM jsonb_array_elements(elem->'races') race
           WHERE COALESCE((race->>'isDiscarded')::boolean, false) = false)
        IS DISTINCT FROM (elem->>'nettScore')::numeric
      OR jsonb_array_length(elem->'races') IS DISTINCT FROM 3
    );

  IF bad_rows IS DISTINCT FROM 0 THEN
    RAISE EXCEPTION 'GP3 WingFoil score reconciliation failed for % rows', bad_rows;
  END IF;
END $$;

COMMIT;

BEGIN;
DO $$
DECLARE
  v_event_id uuid;
  v_regatta_id uuid;
  v_sailor_id uuid;
  v_rr_id uuid;
  v_bad_rows int;
  v_res_cnt int;
  v_race_cnt int;
  v_row jsonb;
  v_race jsonb;
  v_rows jsonb := '[{"rank": 1, "sail_no": "PHI 3", "noc": "PHI", "name": "Mark Adery M. Amadeo", "known_id": "a6963324-b0a4-56dc-94f5-f78816b28b6b", "total": 28, "nett": 15, "races": [{"race_number": 1, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 2, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 3, "score": 5.0, "scoring_code": null, "discarded": true, "raw_value": "(5)"}, {"race_number": 4, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 5, "score": 8.0, "scoring_code": null, "discarded": true, "raw_value": "(8)"}, {"race_number": 6, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 7, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 8, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 9, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}]}, {"rank": 2, "sail_no": "107", "noc": "CHN", "name": "刘浩熙", "known_id": null, "total": 55, "nett": 24, "races": [{"race_number": 1, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 2, "score": 9.0, "scoring_code": null, "discarded": true, "raw_value": "(9)"}, {"race_number": 3, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 4, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 5, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 6, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 7, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 8, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 9, "score": 22.0, "scoring_code": "RET", "discarded": true, "raw_value": "(22 RET)"}]}, {"rank": 3, "sail_no": "211116", "noc": "CHN", "name": "吕赫", "known_id": null, "total": 59, "nett": 25, "races": [{"race_number": 1, "score": 12.0, "scoring_code": null, "discarded": true, "raw_value": "(12)"}, {"race_number": 2, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 3, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 4, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 5, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 6, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 7, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 8, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}, {"race_number": 9, "score": 22.0, "scoring_code": "RET", "discarded": true, "raw_value": "(22 RET)"}]}, {"rank": 4, "sail_no": "211113", "noc": "CHN", "name": "苗家瑞", "known_id": null, "total": 55, "nett": 27, "races": [{"race_number": 1, "score": 6.0, "scoring_code": null, "discarded": true, "raw_value": "(6)"}, {"race_number": 2, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 3, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 4, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 5, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 6, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 7, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 8, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 9, "score": 22.0, "scoring_code": "RET", "discarded": true, "raw_value": "(22 RET)"}]}, {"rank": 5, "sail_no": "92", "noc": "POL", "name": "Milosz Ciechanowicz", "known_id": null, "total": 56, "nett": 35, "races": [{"race_number": 1, "score": 10.0, "scoring_code": null, "discarded": true, "raw_value": "(10)"}, {"race_number": 2, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 3, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 4, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 5, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 6, "score": 11.0, "scoring_code": null, "discarded": true, "raw_value": "(11)"}, {"race_number": 7, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 8, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 9, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}]}, {"rank": 6, "sail_no": "218805", "noc": "CHN", "name": "李明泽", "known_id": null, "total": 57, "nett": 36, "races": [{"race_number": 1, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 2, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 3, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 4, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 5, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 6, "score": 9.0, "scoring_code": null, "discarded": true, "raw_value": "(9)"}, {"race_number": 7, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 8, "score": 12.0, "scoring_code": null, "discarded": true, "raw_value": "(12)"}, {"race_number": 9, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}]}, {"rank": 7, "sail_no": "114", "noc": "CHN", "name": "曲赫", "known_id": null, "total": 72, "nett": 41, "races": [{"race_number": 1, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 2, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 3, "score": 9.0, "scoring_code": null, "discarded": true, "raw_value": "(9)"}, {"race_number": 4, "score": 9.0, "scoring_code": null, "discarded": false, "raw_value": "9"}, {"race_number": 5, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 6, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 7, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 8, "score": 1.0, "scoring_code": null, "discarded": false, "raw_value": "1"}, {"race_number": 9, "score": 22.0, "scoring_code": "RET", "discarded": true, "raw_value": "(22 RET)"}]}, {"rank": 8, "sail_no": "PHI 2", "noc": "PHI", "name": "Renzo Sanchez", "known_id": "a24f538d-5b4f-4446-bf0c-0731c4c67d80", "total": 66, "nett": 43, "races": [{"race_number": 1, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 2, "score": 13.0, "scoring_code": null, "discarded": true, "raw_value": "(13)"}, {"race_number": 3, "score": 10.0, "scoring_code": null, "discarded": true, "raw_value": "(10)"}, {"race_number": 4, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 5, "score": 9.0, "scoring_code": null, "discarded": false, "raw_value": "9"}, {"race_number": 6, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 7, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 8, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 9, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}]}, {"rank": 9, "sail_no": "221890", "noc": "CHN", "name": "张容恺", "known_id": null, "total": 82, "nett": 48, "races": [{"race_number": 1, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}, {"race_number": 2, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 3, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 4, "score": 5.0, "scoring_code": null, "discarded": false, "raw_value": "5"}, {"race_number": 5, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 6, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}, {"race_number": 7, "score": 12.0, "scoring_code": null, "discarded": true, "raw_value": "(12)"}, {"race_number": 8, "score": 9.0, "scoring_code": null, "discarded": false, "raw_value": "9"}, {"race_number": 9, "score": 22.0, "scoring_code": "RET", "discarded": true, "raw_value": "(22 RET)"}]}, {"rank": 10, "sail_no": "211111", "noc": "CHN", "name": "王鸿骏", "known_id": null, "total": 85, "nett": 51, "races": [{"race_number": 1, "score": 2.0, "scoring_code": null, "discarded": false, "raw_value": "2"}, {"race_number": 2, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 3, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 4, "score": 12.0, "scoring_code": null, "discarded": true, "raw_value": "(12)"}, {"race_number": 5, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}, {"race_number": 6, "score": 12.0, "scoring_code": null, "discarded": false, "raw_value": "12"}, {"race_number": 7, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}, {"race_number": 8, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}, {"race_number": 9, "score": 22.0, "scoring_code": "RET", "discarded": true, "raw_value": "(22 RET)"}]}, {"rank": 11, "sail_no": "224634", "noc": "AUS", "name": "Connor Inglis", "known_id": "8d536516-5a6a-535f-9ce1-cb0619a3565c", "total": 76, "nett": 51, "races": [{"race_number": 1, "score": 9.0, "scoring_code": null, "discarded": false, "raw_value": "9"}, {"race_number": 2, "score": 4.0, "scoring_code": null, "discarded": false, "raw_value": "4"}, {"race_number": 3, "score": 13.0, "scoring_code": null, "discarded": true, "raw_value": "(13)"}, {"race_number": 4, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 5, "score": 12.0, "scoring_code": null, "discarded": true, "raw_value": "(12)"}, {"race_number": 6, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}, {"race_number": 7, "score": 9.0, "scoring_code": null, "discarded": false, "raw_value": "9"}, {"race_number": 8, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 9, "score": 3.0, "scoring_code": null, "discarded": false, "raw_value": "3"}]}, {"rank": 12, "sail_no": "218804", "noc": "CHN", "name": "任展锋", "known_id": null, "total": 112, "nett": 80, "races": [{"race_number": 1, "score": 14.0, "scoring_code": null, "discarded": true, "raw_value": "(14)"}, {"race_number": 2, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}, {"race_number": 3, "score": 12.0, "scoring_code": null, "discarded": false, "raw_value": "12"}, {"race_number": 4, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}, {"race_number": 5, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}, {"race_number": 6, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}, {"race_number": 7, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}, {"race_number": 8, "score": 18.0, "scoring_code": null, "discarded": true, "raw_value": "(18)"}, {"race_number": 9, "score": 9.0, "scoring_code": null, "discarded": false, "raw_value": "9"}]}, {"rank": 13, "sail_no": "88", "noc": "RSA", "name": "Lulonke Zakumi Lenks", "known_id": null, "total": 118, "nett": 85, "races": [{"race_number": 1, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}, {"race_number": 2, "score": 19.0, "scoring_code": null, "discarded": true, "raw_value": "(19)"}, {"race_number": 3, "score": 14.0, "scoring_code": null, "discarded": true, "raw_value": "(14)"}, {"race_number": 4, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}, {"race_number": 5, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}, {"race_number": 6, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}, {"race_number": 7, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}, {"race_number": 8, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}, {"race_number": 9, "score": 7.0, "scoring_code": null, "discarded": false, "raw_value": "7"}]}, {"rank": 14, "sail_no": "KOR214401", "noc": "KOR", "name": "Junmo Kim", "known_id": null, "total": 116, "nett": 86, "races": [{"race_number": 1, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 2, "score": 15.0, "scoring_code": null, "discarded": true, "raw_value": "(15)"}, {"race_number": 3, "score": 15.0, "scoring_code": null, "discarded": true, "raw_value": "(15)"}, {"race_number": 4, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}, {"race_number": 5, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 6, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}, {"race_number": 7, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}, {"race_number": 8, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}, {"race_number": 9, "score": 6.0, "scoring_code": null, "discarded": false, "raw_value": "6"}]}, {"rank": 15, "sail_no": "202649", "noc": "THA", "name": "Tadol Ratinukulkit", "known_id": "d72c67c6-b26b-5023-8072-64dca2034616", "total": 141, "nett": 97, "races": [{"race_number": 1, "score": 22.0, "scoring_code": "BFD", "discarded": true, "raw_value": "(22 BFD)"}, {"race_number": 2, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}, {"race_number": 3, "score": 19.0, "scoring_code": null, "discarded": false, "raw_value": "19"}, {"race_number": 4, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}, {"race_number": 5, "score": 22.0, "scoring_code": "UFD", "discarded": true, "raw_value": "(22 UFD)"}, {"race_number": 6, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 7, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 8, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 9, "score": 8.0, "scoring_code": null, "discarded": false, "raw_value": "8"}]}, {"rank": 16, "sail_no": "103", "noc": "CHN", "name": "徐沛然", "known_id": null, "total": 138, "nett": 97, "races": [{"race_number": 1, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 2, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 3, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 4, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 5, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 6, "score": 22.0, "scoring_code": "UFD", "discarded": true, "raw_value": "(22 UFD)"}, {"race_number": 7, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}, {"race_number": 8, "score": 19.0, "scoring_code": null, "discarded": true, "raw_value": "(19)"}, {"race_number": 9, "score": 11.0, "scoring_code": null, "discarded": false, "raw_value": "11"}]}, {"rank": 17, "sail_no": "106", "noc": "CHN", "name": "彭浩瑜", "known_id": null, "total": 148, "nett": 109, "races": [{"race_number": 1, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}, {"race_number": 2, "score": 12.0, "scoring_code": null, "discarded": false, "raw_value": "12"}, {"race_number": 3, "score": 18.0, "scoring_code": null, "discarded": false, "raw_value": "18"}, {"race_number": 4, "score": 20.0, "scoring_code": null, "discarded": true, "raw_value": "(20)"}, {"race_number": 5, "score": 18.0, "scoring_code": null, "discarded": false, "raw_value": "18"}, {"race_number": 6, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}, {"race_number": 7, "score": 19.0, "scoring_code": null, "discarded": true, "raw_value": "(19)"}, {"race_number": 8, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 9, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}]}, {"rank": 18, "sail_no": "1", "noc": "CHN", "name": "曹煜峰", "known_id": "df71e85b-aff3-51b1-b351-9b83a52ac19a", "total": 149, "nett": 113, "races": [{"race_number": 1, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 2, "score": 18.0, "scoring_code": null, "discarded": true, "raw_value": "(18)"}, {"race_number": 3, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 4, "score": 18.0, "scoring_code": null, "discarded": true, "raw_value": "(18)"}, {"race_number": 5, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 6, "score": 18.0, "scoring_code": null, "discarded": false, "raw_value": "18"}, {"race_number": 7, "score": 18.0, "scoring_code": null, "discarded": false, "raw_value": "18"}, {"race_number": 8, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 9, "score": 10.0, "scoring_code": null, "discarded": false, "raw_value": "10"}]}, {"rank": 19, "sail_no": "224448", "noc": "CHN", "name": "王灏潼", "known_id": null, "total": 155, "nett": 113, "races": [{"race_number": 1, "score": 22.0, "scoring_code": "BFD", "discarded": true, "raw_value": "(22 BFD)"}, {"race_number": 2, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 3, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 4, "score": 17.0, "scoring_code": null, "discarded": false, "raw_value": "17"}, {"race_number": 5, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}, {"race_number": 6, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 7, "score": 20.0, "scoring_code": null, "discarded": true, "raw_value": "(20)"}, {"race_number": 8, "score": 20.0, "scoring_code": null, "discarded": false, "raw_value": "20"}, {"race_number": 9, "score": 12.0, "scoring_code": null, "discarded": false, "raw_value": "12"}]}, {"rank": 20, "sail_no": "KOR21439", "noc": "KOR", "name": "Sihoon Lee", "known_id": null, "total": 170, "nett": 126, "races": [{"race_number": 1, "score": 22.0, "scoring_code": "BFD", "discarded": true, "raw_value": "(22 BFD)"}, {"race_number": 2, "score": 20.0, "scoring_code": null, "discarded": false, "raw_value": "20"}, {"race_number": 3, "score": 22.0, "scoring_code": "DNF", "discarded": true, "raw_value": "(22 DNF)"}, {"race_number": 4, "score": 19.0, "scoring_code": null, "discarded": false, "raw_value": "19"}, {"race_number": 5, "score": 22.0, "scoring_code": "UFD", "discarded": false, "raw_value": "22 UFD"}, {"race_number": 6, "score": 22.0, "scoring_code": "UFD", "discarded": false, "raw_value": "22 UFD"}, {"race_number": 7, "score": 16.0, "scoring_code": null, "discarded": false, "raw_value": "16"}, {"race_number": 8, "score": 14.0, "scoring_code": null, "discarded": false, "raw_value": "14"}, {"race_number": 9, "score": 13.0, "scoring_code": null, "discarded": false, "raw_value": "13"}]}, {"rank": 21, "sail_no": "7", "noc": "CHN", "name": "任桐霄", "known_id": null, "total": 178, "nett": 135, "races": [{"race_number": 1, "score": 18.0, "scoring_code": null, "discarded": false, "raw_value": "18"}, {"race_number": 2, "score": 21.0, "scoring_code": null, "discarded": true, "raw_value": "(21)"}, {"race_number": 3, "score": 20.0, "scoring_code": null, "discarded": false, "raw_value": "20"}, {"race_number": 4, "score": 21.0, "scoring_code": null, "discarded": false, "raw_value": "21"}, {"race_number": 5, "score": 22.0, "scoring_code": "DNF", "discarded": true, "raw_value": "(22 DNF)"}, {"race_number": 6, "score": 19.0, "scoring_code": null, "discarded": false, "raw_value": "19"}, {"race_number": 7, "score": 21.0, "scoring_code": null, "discarded": false, "raw_value": "21"}, {"race_number": 8, "score": 21.0, "scoring_code": null, "discarded": false, "raw_value": "21"}, {"race_number": 9, "score": 15.0, "scoring_code": null, "discarded": false, "raw_value": "15"}]}]'::jsonb;
BEGIN
  INSERT INTO regatta_events (name, slug, start_date, end_date, venue, organizer, classes, counts_for_ranking, is_selection_trial)
  VALUES ('2025 Qingdao International Youth Regatta', 'qingdao-international-youth-regatta-2025', '2025-09-12', '2025-09-16', 'Qingdao, China', 'Qingdao Sailing Association', '["ILCA 4"]'::jsonb, false, false)
  ON CONFLICT (slug) DO UPDATE
  SET name = EXCLUDED.name, start_date = EXCLUDED.start_date, end_date = EXCLUDED.end_date, venue = EXCLUDED.venue, updated_at = now()
  RETURNING id INTO v_event_id;

  INSERT INTO regattas (
    name, slug, event_id, date, end_date, total_fleet_size, division, race_count,
    geography, boat_class, counts_for_ranking, venue, organizer,
    official_results_url, official_results_source_name, status
  )
  VALUES (
    'Qingdao International Youth Regatta 2025 — ILCA 4 Boys', 'qingdao-international-youth-regatta-2025-ilca4-boys', v_event_id, '2025-09-12', '2025-09-16',
    21, 'Boys', 9,
    'CHN', 'ILCA 4', false, 'Qingdao, China', 'Qingdao Sailing Association',
    NULL, '2025青岛国际青少年帆船Qingdao International Youth Regatta2025 — ILCA4男子组 (Final 2025-09-16 14:18)', 'published'
  )
  ON CONFLICT (slug) DO UPDATE
  SET name = EXCLUDED.name,
      event_id = EXCLUDED.event_id,
      date = EXCLUDED.date,
      end_date = EXCLUDED.end_date,
      total_fleet_size = EXCLUDED.total_fleet_size,
      division = EXCLUDED.division,
      race_count = EXCLUDED.race_count,
      boat_class = EXCLUDED.boat_class,
      counts_for_ranking = false,
      official_results_url = COALESCE(EXCLUDED.official_results_url, regattas.official_results_url),
      official_results_source_name = EXCLUDED.official_results_source_name,
      status = 'published',
      updated_at = now()
  RETURNING id INTO v_regatta_id;

  FOR v_row IN SELECT * FROM jsonb_array_elements(v_rows)
  LOOP
    IF (v_row->>'known_id') IS NOT NULL THEN
      v_sailor_id := (v_row->>'known_id')::uuid;
    ELSE
      SELECT id INTO v_sailor_id FROM sailors
      WHERE lower(trim(name)) = lower(trim(v_row->>'name')) AND nationality = (v_row->>'noc')
      LIMIT 1;
      IF v_sailor_id IS NULL THEN
        INSERT INTO sailors (name, handle, nationality, gender, sail_number, club)
        VALUES (
          v_row->>'name',
          trim(both '-' from regexp_replace(lower(COALESCE(NULLIF(regexp_replace(v_row->>'name', '[^a-zA-Z0-9]+', '-', 'g'), '-'), 'sailor')), '^-+|-+$', '', 'g')) || '-' || substr(gen_random_uuid()::text, 1, 8),
          v_row->>'noc',
          'M',
          v_row->>'sail_no',
          ''
        )
        RETURNING id INTO v_sailor_id;
      END IF;
    END IF;

    INSERT INTO regatta_results (
      sailor_id, regatta_id, entry_sail_number, rank, nett_score, total_score,
      gender, nationality, official_url, evidence_notes, verification_status, verified_at
    )
    VALUES (
      v_sailor_id, v_regatta_id, v_row->>'sail_no', (v_row->>'rank')::int, (v_row->>'nett')::real, (v_row->>'total')::real,
      'M', v_row->>'noc', NULL,
      format('Imported from official Sailwave PDF: %s (SailNo: %s, Nation: %s).', '2025青岛国际青少年帆船Qingdao International Youth Regatta2025 — ILCA4男子组 (Final 2025-09-16 14:18)', v_row->>'sail_no', v_row->>'noc'),
      'verified', now()
    )
    ON CONFLICT (sailor_id, regatta_id) DO UPDATE
    SET entry_sail_number = EXCLUDED.entry_sail_number,
        rank = EXCLUDED.rank,
        nett_score = EXCLUDED.nett_score,
        total_score = EXCLUDED.total_score,
        gender = EXCLUDED.gender,
        nationality = EXCLUDED.nationality,
        official_url = COALESCE(EXCLUDED.official_url, regatta_results.official_url),
        evidence_notes = EXCLUDED.evidence_notes,
        verification_status = 'verified',
        verified_at = now(),
        updated_at = now()
    RETURNING id INTO v_rr_id;

    INSERT INTO regatta_result_participants (
      regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit
    )
    VALUES (v_rr_id, v_sailor_id, v_row->>'name', 1, 'solo', 'matched', true)
    ON CONFLICT (regatta_result_id, display_order) DO UPDATE
    SET sailor_id = EXCLUDED.sailor_id, source_name = EXCLUDED.source_name, updated_at = now();

    FOR v_race IN SELECT * FROM jsonb_array_elements(v_row->'races')
    LOOP
      INSERT INTO regatta_race_results (regatta_result_id, race_number, score, scoring_code, discarded, raw_value)
      VALUES (
        v_rr_id,
        (v_race->>'race_number')::int,
        (v_race->>'score')::real,
        NULLIF(v_race->>'scoring_code', ''),
        (v_race->>'discarded')::boolean,
        v_race->>'raw_value'
      )
      ON CONFLICT (regatta_result_id, race_number) DO UPDATE
      SET score = EXCLUDED.score, scoring_code = EXCLUDED.scoring_code, discarded = EXCLUDED.discarded, raw_value = EXCLUDED.raw_value, updated_at = now();
    END LOOP;
  END LOOP;

  SELECT count(*) INTO v_res_cnt FROM regatta_results WHERE regatta_id = v_regatta_id;
  IF v_res_cnt <> 21 THEN
    RAISE EXCEPTION 'Expected 21 results, got %', v_res_cnt;
  END IF;

  SELECT count(*) INTO v_race_cnt
  FROM regatta_race_results rrr
  JOIN regatta_results rr ON rr.id = rrr.regatta_result_id
  WHERE rr.regatta_id = v_regatta_id;
  IF v_race_cnt <> 189 THEN
    RAISE EXCEPTION 'Expected 189 race scores, got %', v_race_cnt;
  END IF;

  SELECT count(*) INTO v_bad_rows
  FROM (
    SELECT rr.id, rr.total_score, rr.nett_score,
           count(rrr.id) AS rc,
           sum(rrr.score) AS calc_tot,
           sum(rrr.score) FILTER (WHERE NOT rrr.discarded) AS calc_nett
    FROM regatta_results rr
    JOIN regatta_race_results rrr ON rrr.regatta_result_id = rr.id
    WHERE rr.regatta_id = v_regatta_id
    GROUP BY rr.id, rr.total_score, rr.nett_score
  ) t
  WHERE rc <> 9 OR abs(calc_tot - total_score) > 0.01 OR abs(calc_nett - nett_score) > 0.01;
  IF v_bad_rows > 0 THEN
    RAISE EXCEPTION 'Reconciliation failed for % rows', v_bad_rows;
  END IF;
END $$;
COMMIT;

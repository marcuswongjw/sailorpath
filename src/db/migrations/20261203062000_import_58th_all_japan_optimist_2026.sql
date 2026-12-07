-- Import 58th All Japan Optimist Sailing Championship 2026 (OP Class A: 90 entries, 4 races, 1 discard)
-- Official Final Results PDF: https://www.racingrulesofsailing.org/documents/217030 (printed 2026/11/23 17:14)
-- Official Entry List PDF: https://www.racingrulesofsailing.org/documents/216532
BEGIN;

INSERT INTO public.regatta_events (
  id, name, slug, start_date, end_date, venue, organizer, classes, nor_url, registration_url, counts_for_ranking, is_selection_trial, schedule_summary, scoring_rules, created_at, updated_at
) VALUES (
  '8483e447-6fd1-5fa0-a836-f40430b916e1'::uuid, '58th All Japan Optimist Sailing Championship 2026', '58th-all-japan-optimist-sailing-championship-2026',
  DATE '2026-11-20', DATE '2026-11-23', 'Hayama Port, Kanagawa, Japan', 'Japan Optimist Dinghy Association (JODA)',
  '["Optimist"]'::jsonb, 'https://www.racingrulesofsailing.org/documents/13749/event', 'https://alljapanoptimist2026.jimdofree.com/',
  false, true, 'OP Class A (90 entries, 4 races, 1 discard). Also 2027 JODA National Team 1st Selection Trial.',
  'Appendix A low-point system; 4 races sailed, 3 to count (1 discard).', now(), now()
) ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name, venue = EXCLUDED.venue, organizer = EXCLUDED.organizer,
  nor_url = EXCLUDED.nor_url, registration_url = EXCLUDED.registration_url, updated_at = now();

INSERT INTO public.regattas (
  id, event_id, name, slug, date, end_date, total_fleet_size, division, race_count,
  geography, boat_class, counts_for_ranking, is_selection_trial, venue, organizer,
  official_results_url, official_results_source_name, schedule_notes, status, reviewed_at, created_at, updated_at
) VALUES (
  '85d526da-5a5d-5418-915d-a89dd4ffd63c'::uuid,
  (SELECT id FROM public.regatta_events WHERE slug = '58th-all-japan-optimist-sailing-championship-2026'),
  '58th All Japan Optimist Sailing Championship 2026', '58th-all-japan-optimist-sailing-championship-2026',
  DATE '2026-11-20', DATE '2026-11-23', 90, 'Open', 4, 'JPN', 'Optimist', false, true,
  'Hayama Port, Kanagawa, Japan', 'Japan Optimist Dinghy Association (JODA)',
  'https://www.racingrulesofsailing.org/documents/217030', 'JODA / RRS 13749 Official Final Results PDF (2026/11/23 17:14)',
  '90 entries · 4 races · 1 discard · official JODA final PDF.', 'published', now(), now(), now()
) ON CONFLICT (slug) DO UPDATE SET
  total_fleet_size = EXCLUDED.total_fleet_size, race_count = EXCLUDED.race_count,
  official_results_url = EXCLUDED.official_results_url, status = 'published', updated_at = now();

CREATE TEMP TABLE _aj_opti_2026_payload (
  source_rank int NOT NULL,
  sail_number text NOT NULL,
  club text NOT NULL,
  source_name text NOT NULL,
  gender text NOT NULL,
  nationality text NOT NULL,
  total_score real NOT NULL,
  nett_score real NOT NULL,
  race_scores jsonb NOT NULL,
  sailor_id uuid,
  handle text NOT NULL
) ON COMMIT DROP;

INSERT INTO _aj_opti_2026_payload (source_rank, sail_number, club, source_name, gender, nationality, total_score, nett_score, race_scores, handle) VALUES
  (1, '3351', '中央区JYC', '松永 虎汰郎', 'M', 'JPN', 35.0, 5.0, '[{"race": 1, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 2, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 3, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 4, "score": 30.0, "code": null, "discarded": true, "raw": "[30]"}]'::jsonb, 'ajopti26-01-3351'),
  (2, '3444', '夢の島YC', '中村 海翔', 'M', 'JPN', 16.0, 6.0, '[{"race": 1, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 2, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 3, "score": 2.0, "code": null, "discarded": false, "raw": "2"}, {"race": 4, "score": 10.0, "code": null, "discarded": true, "raw": "[10]"}]'::jsonb, 'ajopti26-02-3444'),
  (3, '3443', '湘南JYC', '樋口 颯希', 'M', 'JPN', 37.0, 11.0, '[{"race": 1, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 2, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 3, "score": 1.0, "code": null, "discarded": false, "raw": "1"}, {"race": 4, "score": 26.0, "code": null, "discarded": true, "raw": "[26]"}]'::jsonb, 'ajopti26-03-3443'),
  (4, '3550', '湘南JYC', '亀田 留衣', 'F', 'JPN', 29.0, 12.0, '[{"race": 1, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 2, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 3, "score": 17.0, "code": null, "discarded": true, "raw": "[17]"}, {"race": 4, "score": 1.0, "code": null, "discarded": false, "raw": "1"}]'::jsonb, 'ajopti26-04-3550'),
  (5, '3430', 'B&G別府海洋C', '笠木 蓮斗', 'M', 'JPN', 32.0, 13.0, '[{"race": 1, "score": 3.0, "code": null, "discarded": false, "raw": "3"}, {"race": 2, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 3, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 4, "score": 19.0, "code": null, "discarded": true, "raw": "[19]"}]'::jsonb, 'ajopti26-05-3430'),
  (6, '3488', 'YJYC', '石川 凛乃', 'F', 'JPN', 48.0, 23.0, '[{"race": 1, "score": 25.0, "code": null, "discarded": true, "raw": "[25]"}, {"race": 2, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 3, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 4, "score": 6.0, "code": null, "discarded": false, "raw": "6"}]'::jsonb, 'ajopti26-06-3488'),
  (7, '3154', 'EYCJ', '阪間 俊仁', 'M', 'JPN', 54.0, 26.0, '[{"race": 1, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 2, "score": 15.0, "code": null, "discarded": false, "raw": "15"}, {"race": 3, "score": 28.0, "code": null, "discarded": true, "raw": "[28]"}, {"race": 4, "score": 3.0, "code": null, "discarded": false, "raw": "3"}]'::jsonb, 'ajopti26-07-3154'),
  (8, '3400', 'EYCJ', '今井 創也', 'M', 'JPN', 120.0, 29.0, '[{"race": 1, "score": 11.0, "code": null, "discarded": false, "raw": "11"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 11.0, "code": null, "discarded": false, "raw": "11"}, {"race": 4, "score": 7.0, "code": null, "discarded": false, "raw": "7"}]'::jsonb, 'ajopti26-08-3400'),
  (9, '3355', '海陽海洋C', '角森 帆朱', 'M', 'JPN', 98.0, 36.0, '[{"race": 1, "score": 15.0, "code": null, "discarded": false, "raw": "15"}, {"race": 2, "score": 11.0, "code": null, "discarded": false, "raw": "11"}, {"race": 3, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 4, "score": 62.0, "code": null, "discarded": true, "raw": "[62]"}]'::jsonb, 'ajopti26-09-3355'),
  (10, '3394', '海陽海洋C', '山田 晟', 'M', 'JPN', 60.0, 37.0, '[{"race": 1, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 2, "score": 19.0, "code": null, "discarded": false, "raw": "19"}, {"race": 3, "score": 23.0, "code": null, "discarded": true, "raw": "[23]"}, {"race": 4, "score": 14.0, "code": null, "discarded": false, "raw": "14"}]'::jsonb, 'ajopti26-10-3394'),
  (11, '3489', '移籍期間', '井上 はる', 'F', 'JPN', 69.0, 40.0, '[{"race": 1, "score": 12.0, "code": null, "discarded": false, "raw": "12"}, {"race": 2, "score": 6.0, "code": null, "discarded": false, "raw": "6"}, {"race": 3, "score": 22.0, "code": null, "discarded": false, "raw": "22"}, {"race": 4, "score": 29.0, "code": null, "discarded": true, "raw": "[29]"}]'::jsonb, 'ajopti26-11-3489'),
  (12, '3375', 'B&G兵庫J海洋C', '久保田 夏実', 'F', 'JPN', 102.0, 48.0, '[{"race": 1, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 2, "score": 7.0, "code": null, "discarded": false, "raw": "7"}, {"race": 3, "score": 36.0, "code": null, "discarded": false, "raw": "36"}, {"race": 4, "score": 54.0, "code": null, "discarded": true, "raw": "[54]"}]'::jsonb, 'ajopti26-12-3375'),
  (13, '173', 'RHKYC', 'Rohan Maliah', 'M', 'HKG', 81.0, 50.0, '[{"race": 1, "score": 13.0, "code": null, "discarded": false, "raw": "13"}, {"race": 2, "score": 22.0, "code": null, "discarded": false, "raw": "22"}, {"race": 3, "score": 15.0, "code": null, "discarded": false, "raw": "15"}, {"race": 4, "score": 31.0, "code": null, "discarded": true, "raw": "[31]"}]'::jsonb, 'ajopti26-13-173'),
  (14, '3455', 'B&GFJYC', '安藤 果帆', 'F', 'JPN', 119.0, 53.0, '[{"race": 1, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 2, "score": 13.0, "code": null, "discarded": false, "raw": "13"}, {"race": 3, "score": 31.0, "code": null, "discarded": false, "raw": "31"}, {"race": 4, "score": 66.0, "code": null, "discarded": true, "raw": "[66]"}]'::jsonb, 'ajopti26-14-3455'),
  (15, '3365', 'EYCJ', '西村 都央子', 'F', 'JPN', 99.0, 56.0, '[{"race": 1, "score": 10.0, "code": null, "discarded": false, "raw": "10"}, {"race": 2, "score": 42.0, "code": null, "discarded": false, "raw": "42"}, {"race": 3, "score": 43.0, "code": null, "discarded": true, "raw": "[43]"}, {"race": 4, "score": 4.0, "code": null, "discarded": false, "raw": "4"}]'::jsonb, 'ajopti26-15-3365'),
  (16, '3404', '福岡SC', '今村 颯人', 'M', 'JPN', 124.0, 57.0, '[{"race": 1, "score": 19.0, "code": null, "discarded": false, "raw": "19"}, {"race": 2, "score": 33.0, "code": null, "discarded": false, "raw": "33"}, {"race": 3, "score": 5.0, "code": null, "discarded": false, "raw": "5"}, {"race": 4, "score": 67.0, "code": null, "discarded": true, "raw": "[67]"}]'::jsonb, 'ajopti26-16-3404'),
  (17, '3487', 'EYCJ', '丹波 翔叡', 'M', 'JPN', 112.0, 60.0, '[{"race": 1, "score": 32.0, "code": null, "discarded": false, "raw": "32"}, {"race": 2, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 3, "score": 52.0, "code": null, "discarded": true, "raw": "[52]"}, {"race": 4, "score": 20.0, "code": null, "discarded": false, "raw": "20"}]'::jsonb, 'ajopti26-17-3487'),
  (18, '3423', 'HSS', '登田直', 'F', 'JPN', 134.6, 61.6, '[{"race": 1, "score": 28.0, "code": null, "discarded": false, "raw": "28"}, {"race": 2, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 3, "score": 24.6, "code": "STP", "discarded": false, "raw": "24.6 (STP)"}, {"race": 4, "score": 73.0, "code": null, "discarded": true, "raw": "[73]"}]'::jsonb, 'ajopti26-18-3423'),
  (19, '3441', '博多ﾊｲｸｱｳﾂJYC', '山本 健瑚', 'M', 'JPN', 153.0, 62.0, '[{"race": 1, "score": 91.0, "code": "BFD", "discarded": true, "raw": "[91 (BFD)]"}, {"race": 2, "score": 14.0, "code": null, "discarded": false, "raw": "14"}, {"race": 3, "score": 40.0, "code": null, "discarded": false, "raw": "40"}, {"race": 4, "score": 8.0, "code": null, "discarded": false, "raw": "8"}]'::jsonb, 'ajopti26-19-3441'),
  (20, '5018', 'XFSC', 'Ni Yijia', 'F', 'CHN', 111.0, 63.0, '[{"race": 1, "score": 26.0, "code": null, "discarded": false, "raw": "26"}, {"race": 2, "score": 24.0, "code": null, "discarded": false, "raw": "24"}, {"race": 3, "score": 48.0, "code": null, "discarded": true, "raw": "[48]"}, {"race": 4, "score": 13.0, "code": null, "discarded": false, "raw": "13"}]'::jsonb, 'ajopti26-20-5018'),
  (21, '3511', 'EYCJ', '内田 海音', 'M', 'JPN', 117.0, 65.0, '[{"race": 1, "score": 50.0, "code": null, "discarded": false, "raw": "50"}, {"race": 2, "score": 52.0, "code": null, "discarded": true, "raw": "[52]"}, {"race": 3, "score": 13.0, "code": null, "discarded": false, "raw": "13"}, {"race": 4, "score": 2.0, "code": null, "discarded": false, "raw": "2"}]'::jsonb, 'ajopti26-21-3511'),
  (22, '3470', '博多ﾊｲｸｱｳﾂJYC', '井上 豊海', 'M', 'JPN', 156.0, 65.0, '[{"race": 1, "score": 49.0, "code": null, "discarded": false, "raw": "49"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 4.0, "code": null, "discarded": false, "raw": "4"}, {"race": 4, "score": 12.0, "code": null, "discarded": false, "raw": "12"}]'::jsonb, 'ajopti26-22-3470'),
  (23, '3479', '湘南JYC', '清水 優太', 'M', 'JPN', 100.0, 72.0, '[{"race": 1, "score": 21.0, "code": null, "discarded": false, "raw": "21"}, {"race": 2, "score": 28.0, "code": null, "discarded": true, "raw": "[28]"}, {"race": 3, "score": 24.0, "code": null, "discarded": false, "raw": "24"}, {"race": 4, "score": 27.0, "code": null, "discarded": false, "raw": "27"}]'::jsonb, 'ajopti26-23-3479'),
  (24, '3415', '福岡SC', '坂口 美結', 'F', 'JPN', 127.0, 75.0, '[{"race": 1, "score": 52.0, "code": null, "discarded": true, "raw": "[52]"}, {"race": 2, "score": 51.0, "code": null, "discarded": false, "raw": "51"}, {"race": 3, "score": 19.0, "code": null, "discarded": false, "raw": "19"}, {"race": 4, "score": 5.0, "code": null, "discarded": false, "raw": "5"}]'::jsonb, 'ajopti26-24-3415'),
  (25, '7317', 'XFSC', 'Zhang Qingyi', 'F', 'CHN', 160.0, 76.0, '[{"race": 1, "score": 24.0, "code": null, "discarded": false, "raw": "24"}, {"race": 2, "score": 44.0, "code": null, "discarded": false, "raw": "44"}, {"race": 3, "score": 8.0, "code": null, "discarded": false, "raw": "8"}, {"race": 4, "score": 84.0, "code": null, "discarded": true, "raw": "[84]"}]'::jsonb, 'ajopti26-25-7317'),
  (26, '3478', '湘南JYC', '樋口 楓斗', 'M', 'JPN', 173.0, 82.0, '[{"race": 1, "score": 18.0, "code": null, "discarded": false, "raw": "18"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 41.0, "code": null, "discarded": false, "raw": "41"}, {"race": 4, "score": 23.0, "code": null, "discarded": false, "raw": "23"}]'::jsonb, 'ajopti26-26-3478'),
  (27, '3458', '和歌山JYC', '栗本 悠里', 'M', 'JPN', 140.0, 86.0, '[{"race": 1, "score": 54.0, "code": null, "discarded": true, "raw": "[54]"}, {"race": 2, "score": 25.0, "code": null, "discarded": false, "raw": "25"}, {"race": 3, "score": 45.0, "code": null, "discarded": false, "raw": "45"}, {"race": 4, "score": 16.0, "code": null, "discarded": false, "raw": "16"}]'::jsonb, 'ajopti26-27-3458'),
  (28, '3449', '宮津JYC', '枝 大耀', 'M', 'JPN', 135.0, 86.0, '[{"race": 1, "score": 22.0, "code": null, "discarded": false, "raw": "22"}, {"race": 2, "score": 21.0, "code": null, "discarded": false, "raw": "21"}, {"race": 3, "score": 49.0, "code": null, "discarded": true, "raw": "[49]"}, {"race": 4, "score": 43.0, "code": null, "discarded": false, "raw": "43"}]'::jsonb, 'ajopti26-28-3449'),
  (29, '3356', 'B&G兵庫J海洋C', '村中 菜々', 'F', 'JPN', 145.0, 87.0, '[{"race": 1, "score": 14.0, "code": null, "discarded": false, "raw": "14"}, {"race": 2, "score": 37.0, "code": null, "discarded": false, "raw": "37"}, {"race": 3, "score": 58.0, "code": null, "discarded": true, "raw": "[58]"}, {"race": 4, "score": 36.0, "code": null, "discarded": false, "raw": "36"}]'::jsonb, 'ajopti26-29-3356'),
  (30, '3440', 'チーム江東', '伊藤 照真', 'M', 'JPN', 162.0, 87.0, '[{"race": 1, "score": 16.0, "code": null, "discarded": false, "raw": "16"}, {"race": 2, "score": 43.0, "code": null, "discarded": false, "raw": "43"}, {"race": 3, "score": 75.0, "code": null, "discarded": true, "raw": "[75]"}, {"race": 4, "score": 28.0, "code": null, "discarded": false, "raw": "28"}]'::jsonb, 'ajopti26-30-3440'),
  (31, '3446', 'EYCJ', '中田 琴海', 'F', 'JPN', 144.0, 89.0, '[{"race": 1, "score": 46.0, "code": null, "discarded": false, "raw": "46"}, {"race": 2, "score": 34.0, "code": null, "discarded": false, "raw": "34"}, {"race": 3, "score": 9.0, "code": null, "discarded": false, "raw": "9"}, {"race": 4, "score": 55.0, "code": null, "discarded": true, "raw": "[55]"}]'::jsonb, 'ajopti26-31-3446'),
  (32, '3463', 'B&G別府海洋C', '青山 大志', 'M', 'JPN', 178.0, 89.0, '[{"race": 1, "score": 17.0, "code": null, "discarded": false, "raw": "17"}, {"race": 2, "score": 18.0, "code": null, "discarded": false, "raw": "18"}, {"race": 3, "score": 54.0, "code": null, "discarded": false, "raw": "54"}, {"race": 4, "score": 89.0, "code": null, "discarded": true, "raw": "[89]"}]'::jsonb, 'ajopti26-32-3463'),
  (33, '3486', 'CYBCJr', '田淵 勇帆', 'M', 'JPN', 129.0, 90.0, '[{"race": 1, "score": 31.0, "code": null, "discarded": false, "raw": "31"}, {"race": 2, "score": 26.0, "code": null, "discarded": false, "raw": "26"}, {"race": 3, "score": 33.0, "code": null, "discarded": false, "raw": "33"}, {"race": 4, "score": 39.0, "code": null, "discarded": true, "raw": "[39]"}]'::jsonb, 'ajopti26-33-3486'),
  (34, '3224', 'HSS', '宮武一心', 'M', 'JPN', 163.0, 96.0, '[{"race": 1, "score": 67.0, "code": null, "discarded": true, "raw": "[67]"}, {"race": 2, "score": 49.0, "code": null, "discarded": false, "raw": "49"}, {"race": 3, "score": 32.0, "code": null, "discarded": false, "raw": "32"}, {"race": 4, "score": 15.0, "code": null, "discarded": false, "raw": "15"}]'::jsonb, 'ajopti26-34-3224'),
  (35, '3270', 'B&G兵庫J海洋C', '木下 純希', 'M', 'JPN', 157.0, 97.0, '[{"race": 1, "score": 20.0, "code": null, "discarded": false, "raw": "20"}, {"race": 2, "score": 60.0, "code": null, "discarded": true, "raw": "[60]"}, {"race": 3, "score": 60.0, "code": null, "discarded": false, "raw": "60"}, {"race": 4, "score": 17.0, "code": null, "discarded": false, "raw": "17"}]'::jsonb, 'ajopti26-35-3270'),
  (36, '3417', '福岡SC', '永見 波奈', 'F', 'JPN', 168.0, 99.0, '[{"race": 1, "score": 23.0, "code": null, "discarded": false, "raw": "23"}, {"race": 2, "score": 39.0, "code": null, "discarded": false, "raw": "39"}, {"race": 3, "score": 37.0, "code": null, "discarded": false, "raw": "37"}, {"race": 4, "score": 69.0, "code": null, "discarded": true, "raw": "[69]"}]'::jsonb, 'ajopti26-36-3417'),
  (37, '3232', 'B&G高松海洋C', '岩﨑 楓太', 'M', 'JPN', 151.0, 102.0, '[{"race": 1, "score": 48.0, "code": null, "discarded": false, "raw": "48"}, {"race": 2, "score": 20.0, "code": null, "discarded": false, "raw": "20"}, {"race": 3, "score": 34.0, "code": null, "discarded": false, "raw": "34"}, {"race": 4, "score": 49.0, "code": null, "discarded": true, "raw": "[49]"}]'::jsonb, 'ajopti26-37-3232'),
  (38, '3095', '中央区JYC', '松永 啓汰', 'M', 'JPN', 193.0, 102.0, '[{"race": 1, "score": 53.0, "code": null, "discarded": false, "raw": "53"}, {"race": 2, "score": 91.0, "code": "RET", "discarded": true, "raw": "[91 (RET)]"}, {"race": 3, "score": 27.0, "code": null, "discarded": false, "raw": "27"}, {"race": 4, "score": 22.0, "code": null, "discarded": false, "raw": "22"}]'::jsonb, 'ajopti26-38-3095'),
  (39, '3344', 'HSS', '竹内海聖', 'M', 'JPN', 147.0, 102.0, '[{"race": 1, "score": 27.0, "code": null, "discarded": false, "raw": "27"}, {"race": 2, "score": 40.0, "code": null, "discarded": false, "raw": "40"}, {"race": 3, "score": 35.0, "code": null, "discarded": false, "raw": "35"}, {"race": 4, "score": 45.0, "code": null, "discarded": true, "raw": "[45]"}]'::jsonb, 'ajopti26-39-3344'),
  (40, '3473', '三重JYYC', '松浦 悠真', 'M', 'JPN', 190.0, 106.0, '[{"race": 1, "score": 42.0, "code": null, "discarded": false, "raw": "42"}, {"race": 2, "score": 23.0, "code": null, "discarded": false, "raw": "23"}, {"race": 3, "score": 84.0, "code": null, "discarded": true, "raw": "[84]"}, {"race": 4, "score": 41.0, "code": null, "discarded": false, "raw": "41"}]'::jsonb, 'ajopti26-40-3473'),
  (41, '3467', '葉山町SA', '宇多 泰誠', 'M', 'JPN', 198.0, 107.0, '[{"race": 1, "score": 36.0, "code": null, "discarded": false, "raw": "36"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 14.0, "code": null, "discarded": false, "raw": "14"}, {"race": 4, "score": 57.0, "code": null, "discarded": false, "raw": "57"}]'::jsonb, 'ajopti26-41-3467'),
  (42, '3325', '博多ﾊｲｸｱｳﾂJYC', '朴 智勛', 'M', 'JPN', 165.0, 108.0, '[{"race": 1, "score": 40.0, "code": null, "discarded": false, "raw": "40"}, {"race": 2, "score": 12.0, "code": null, "discarded": false, "raw": "12"}, {"race": 3, "score": 57.0, "code": null, "discarded": true, "raw": "[57]"}, {"race": 4, "score": 56.0, "code": null, "discarded": false, "raw": "56"}]'::jsonb, 'ajopti26-42-3325'),
  (43, '3041', '夢の島YC', '水谷 智子', 'F', 'JPN', 186.0, 109.0, '[{"race": 1, "score": 34.0, "code": null, "discarded": false, "raw": "34"}, {"race": 2, "score": 57.0, "code": null, "discarded": false, "raw": "57"}, {"race": 3, "score": 77.0, "code": null, "discarded": true, "raw": "[77]"}, {"race": 4, "score": 18.0, "code": null, "discarded": false, "raw": "18"}]'::jsonb, 'ajopti26-43-3041'),
  (44, '3020', '葉山町SA', '田淵 隼矢', 'M', 'JPN', 201.0, 110.0, '[{"race": 1, "score": 74.0, "code": null, "discarded": false, "raw": "74"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 12.0, "code": null, "discarded": false, "raw": "12"}, {"race": 4, "score": 24.0, "code": null, "discarded": false, "raw": "24"}]'::jsonb, 'ajopti26-44-3020'),
  (45, '3153', '中央区JYC', '長堀 奨', 'M', 'JPN', 181.0, 111.0, '[{"race": 1, "score": 70.0, "code": null, "discarded": true, "raw": "[70]"}, {"race": 2, "score": 63.0, "code": null, "discarded": false, "raw": "63"}, {"race": 3, "score": 39.0, "code": null, "discarded": false, "raw": "39"}, {"race": 4, "score": 9.0, "code": null, "discarded": false, "raw": "9"}]'::jsonb, 'ajopti26-45-3153'),
  (46, '3416', '福岡SC', '山口 凌平', 'M', 'JPN', 176.0, 111.0, '[{"race": 1, "score": 39.0, "code": null, "discarded": false, "raw": "39"}, {"race": 2, "score": 17.0, "code": null, "discarded": false, "raw": "17"}, {"race": 3, "score": 55.0, "code": null, "discarded": false, "raw": "55"}, {"race": 4, "score": 65.0, "code": null, "discarded": true, "raw": "[65]"}]'::jsonb, 'ajopti26-46-3416'),
  (47, '3211', 'EYCJ', '富岡 英恵', 'F', 'JPN', 199.0, 114.0, '[{"race": 1, "score": 38.0, "code": null, "discarded": false, "raw": "38"}, {"race": 2, "score": 30.0, "code": null, "discarded": false, "raw": "30"}, {"race": 3, "score": 46.0, "code": null, "discarded": false, "raw": "46"}, {"race": 4, "score": 85.0, "code": null, "discarded": true, "raw": "[85]"}]'::jsonb, 'ajopti26-47-3211'),
  (48, '3425', 'EYCJ', '辰野 志奈乃', 'F', 'JPN', 175.0, 117.0, '[{"race": 1, "score": 58.0, "code": null, "discarded": true, "raw": "[58]"}, {"race": 2, "score": 38.0, "code": null, "discarded": false, "raw": "38"}, {"race": 3, "score": 44.0, "code": null, "discarded": false, "raw": "44"}, {"race": 4, "score": 35.0, "code": null, "discarded": false, "raw": "35"}]'::jsonb, 'ajopti26-48-3425'),
  (49, '3358', '葉山町SA', '平野 萌生', 'F', 'JPN', 202.0, 120.0, '[{"race": 1, "score": 29.0, "code": null, "discarded": false, "raw": "29"}, {"race": 2, "score": 41.0, "code": null, "discarded": false, "raw": "41"}, {"race": 3, "score": 50.0, "code": null, "discarded": false, "raw": "50"}, {"race": 4, "score": 82.0, "code": null, "discarded": true, "raw": "[82]"}]'::jsonb, 'ajopti26-49-3358'),
  (50, '3434', 'B&G兵庫J海洋C', '檜垣 菜々子', 'F', 'JPN', 171.0, 120.0, '[{"race": 1, "score": 41.0, "code": null, "discarded": false, "raw": "41"}, {"race": 2, "score": 47.0, "code": null, "discarded": false, "raw": "47"}, {"race": 3, "score": 51.0, "code": null, "discarded": true, "raw": "[51]"}, {"race": 4, "score": 32.0, "code": null, "discarded": false, "raw": "32"}]'::jsonb, 'ajopti26-50-3434'),
  (51, '3476', '博多ﾊｲｸｱｳﾂJYC', '宮崎 心桜', 'F', 'JPN', 205.0, 123.0, '[{"race": 1, "score": 35.0, "code": null, "discarded": false, "raw": "35"}, {"race": 2, "score": 16.0, "code": null, "discarded": false, "raw": "16"}, {"race": 3, "score": 82.0, "code": null, "discarded": true, "raw": "[82]"}, {"race": 4, "score": 72.0, "code": null, "discarded": false, "raw": "72"}]'::jsonb, 'ajopti26-51-3476'),
  (52, '3442', '湘南JYC', '樋口 耀紀', 'M', 'JPN', 183.0, 124.0, '[{"race": 1, "score": 55.0, "code": null, "discarded": false, "raw": "55"}, {"race": 2, "score": 58.0, "code": null, "discarded": false, "raw": "58"}, {"race": 3, "score": 59.0, "code": null, "discarded": true, "raw": "[59]"}, {"race": 4, "score": 11.0, "code": null, "discarded": false, "raw": "11"}]'::jsonb, 'ajopti26-52-3442'),
  (53, '3322', '三重JYYC', '松浦 瑛士', 'M', 'JPN', 215.0, 124.0, '[{"race": 1, "score": 66.0, "code": null, "discarded": false, "raw": "66"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 25.0, "code": null, "discarded": false, "raw": "25"}, {"race": 4, "score": 33.0, "code": null, "discarded": false, "raw": "33"}]'::jsonb, 'ajopti26-53-3322'),
  (54, '3472', '真野浜SC', '吉岡 祐月', 'M', 'JPN', 207.0, 126.0, '[{"race": 1, "score": 30.0, "code": null, "discarded": false, "raw": "30"}, {"race": 2, "score": 29.0, "code": null, "discarded": false, "raw": "29"}, {"race": 3, "score": 67.0, "code": null, "discarded": false, "raw": "67"}, {"race": 4, "score": 81.0, "code": null, "discarded": true, "raw": "[81]"}]'::jsonb, 'ajopti26-54-3472'),
  (55, '3381', 'EYCJ', '吉田 琉良', 'M', 'JPN', 219.0, 128.0, '[{"race": 1, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": false, "raw": "91 (DNF)"}, {"race": 3, "score": 16.0, "code": null, "discarded": false, "raw": "16"}, {"race": 4, "score": 21.0, "code": null, "discarded": false, "raw": "21"}]'::jsonb, 'ajopti26-55-3381'),
  (56, '3435', 'EYCJ', '髙野 光', 'M', 'JPN', 220.0, 129.0, '[{"race": 1, "score": 62.0, "code": null, "discarded": false, "raw": "62"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 21.0, "code": null, "discarded": false, "raw": "21"}, {"race": 4, "score": 46.0, "code": null, "discarded": false, "raw": "46"}]'::jsonb, 'ajopti26-56-3435'),
  (57, '3448', 'EYCJ', '椎名 悠貴', 'M', 'JPN', 210.0, 136.0, '[{"race": 1, "score": 33.0, "code": null, "discarded": false, "raw": "33"}, {"race": 2, "score": 61.0, "code": null, "discarded": false, "raw": "61"}, {"race": 3, "score": 74.0, "code": null, "discarded": true, "raw": "[74]"}, {"race": 4, "score": 42.0, "code": null, "discarded": false, "raw": "42"}]'::jsonb, 'ajopti26-57-3448'),
  (58, '3168', '葉山町SA', '坂上 雄誠', 'M', 'JPN', 228.0, 137.0, '[{"race": 1, "score": 82.0, "code": null, "discarded": false, "raw": "82"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 18.0, "code": null, "discarded": false, "raw": "18"}, {"race": 4, "score": 37.0, "code": null, "discarded": false, "raw": "37"}]'::jsonb, 'ajopti26-58-3168'),
  (59, '3456', 'EYCJ', '野村 厚太', 'M', 'JPN', 221.0, 142.0, '[{"race": 1, "score": 79.0, "code": null, "discarded": true, "raw": "[79]"}, {"race": 2, "score": 27.0, "code": null, "discarded": false, "raw": "27"}, {"race": 3, "score": 65.0, "code": null, "discarded": false, "raw": "65"}, {"race": 4, "score": 50.0, "code": null, "discarded": false, "raw": "50"}]'::jsonb, 'ajopti26-59-3456'),
  (60, '3157', 'EYCJ', '小坂 一花凜', 'F', 'JPN', 221.0, 143.0, '[{"race": 1, "score": 78.0, "code": null, "discarded": true, "raw": "[78]"}, {"race": 2, "score": 62.0, "code": null, "discarded": false, "raw": "62"}, {"race": 3, "score": 29.0, "code": null, "discarded": false, "raw": "29"}, {"race": 4, "score": 52.0, "code": null, "discarded": false, "raw": "52"}]'::jsonb, 'ajopti26-60-3157'),
  (61, '3437', 'B&G高松海洋C', '川北 華子', 'F', 'JPN', 207.0, 144.0, '[{"race": 1, "score": 59.0, "code": null, "discarded": false, "raw": "59"}, {"race": 2, "score": 55.0, "code": null, "discarded": false, "raw": "55"}, {"race": 3, "score": 30.0, "code": null, "discarded": false, "raw": "30"}, {"race": 4, "score": 63.0, "code": null, "discarded": true, "raw": "[63]"}]'::jsonb, 'ajopti26-61-3437'),
  (62, '3345', 'サウスSC', '仲山 結夏', 'F', 'JPN', 214.0, 144.0, '[{"race": 1, "score": 51.0, "code": null, "discarded": false, "raw": "51"}, {"race": 2, "score": 35.0, "code": null, "discarded": false, "raw": "35"}, {"race": 3, "score": 70.0, "code": null, "discarded": true, "raw": "[70]"}, {"race": 4, "score": 58.0, "code": null, "discarded": false, "raw": "58"}]'::jsonb, 'ajopti26-62-3345'),
  (63, '2930', '琵琶湖JYC', '廣田 士', 'M', 'JPN', 210.0, 145.0, '[{"race": 1, "score": 65.0, "code": null, "discarded": true, "raw": "[65]"}, {"race": 2, "score": 48.0, "code": null, "discarded": false, "raw": "48"}, {"race": 3, "score": 53.0, "code": null, "discarded": false, "raw": "53"}, {"race": 4, "score": 44.0, "code": null, "discarded": false, "raw": "44"}]'::jsonb, 'ajopti26-63-2930'),
  (64, '3202', '葉山町SA', '根岸 渚沙', 'F', 'JPN', 239.0, 148.0, '[{"race": 1, "score": 44.0, "code": null, "discarded": false, "raw": "44"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 79.0, "code": null, "discarded": false, "raw": "79"}, {"race": 4, "score": 25.0, "code": null, "discarded": false, "raw": "25"}]'::jsonb, 'ajopti26-64-3202'),
  (65, '3392', 'B&G高松海洋C', '山内 琉太郎', 'M', 'JPN', 226.0, 150.0, '[{"race": 1, "score": 37.0, "code": null, "discarded": false, "raw": "37"}, {"race": 2, "score": 45.0, "code": null, "discarded": false, "raw": "45"}, {"race": 3, "score": 76.0, "code": null, "discarded": true, "raw": "[76]"}, {"race": 4, "score": 68.0, "code": null, "discarded": false, "raw": "68"}]'::jsonb, 'ajopti26-65-3392'),
  (66, '3491', '石垣JYC', '宮永 聖汰朗', 'M', 'JPN', 219.0, 150.0, '[{"race": 1, "score": 64.0, "code": null, "discarded": false, "raw": "64"}, {"race": 2, "score": 46.0, "code": null, "discarded": false, "raw": "46"}, {"race": 3, "score": 69.0, "code": null, "discarded": true, "raw": "[69]"}, {"race": 4, "score": 40.0, "code": null, "discarded": false, "raw": "40"}]'::jsonb, 'ajopti26-66-3491'),
  (67, '3367', '海陽海洋C', '高橋 武尊', 'M', 'JPN', 247.0, 156.0, '[{"race": 1, "score": 91.0, "code": "DNS", "discarded": true, "raw": "[91 (DNS)]"}, {"race": 2, "score": 32.0, "code": null, "discarded": false, "raw": "32"}, {"race": 3, "score": 64.0, "code": null, "discarded": false, "raw": "64"}, {"race": 4, "score": 60.0, "code": null, "discarded": false, "raw": "60"}]'::jsonb, 'ajopti26-67-3367'),
  (68, '3282', '葉山町SA', '石井 瑠里', 'F', 'JPN', 238.0, 160.0, '[{"race": 1, "score": 45.0, "code": null, "discarded": false, "raw": "45"}, {"race": 2, "score": 53.0, "code": null, "discarded": false, "raw": "53"}, {"race": 3, "score": 62.0, "code": null, "discarded": false, "raw": "62"}, {"race": 4, "score": 78.0, "code": null, "discarded": true, "raw": "[78]"}]'::jsonb, 'ajopti26-68-3282'),
  (69, '3510', 'B&G高松海洋C', '渡邉 幹人', 'M', 'JPN', 238.0, 161.0, '[{"race": 1, "score": 76.0, "code": null, "discarded": false, "raw": "76"}, {"race": 2, "score": 59.0, "code": null, "discarded": false, "raw": "59"}, {"race": 3, "score": 26.0, "code": null, "discarded": false, "raw": "26"}, {"race": 4, "score": 77.0, "code": null, "discarded": true, "raw": "[77]"}]'::jsonb, 'ajopti26-69-3510'),
  (70, '3376', 'EYCJ', '岩波 由夏', 'F', 'JPN', 254.0, 163.0, '[{"race": 1, "score": 77.0, "code": null, "discarded": false, "raw": "77"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 38.0, "code": null, "discarded": false, "raw": "38"}, {"race": 4, "score": 48.0, "code": null, "discarded": false, "raw": "48"}]'::jsonb, 'ajopti26-70-3376'),
  (71, '3163', 'B&G兵庫J海洋C', '宮﨑 咲帆', 'F', 'JPN', 252.0, 164.0, '[{"race": 1, "score": 57.0, "code": null, "discarded": false, "raw": "57"}, {"race": 2, "score": 36.0, "code": null, "discarded": false, "raw": "36"}, {"race": 3, "score": 88.0, "code": null, "discarded": true, "raw": "[88]"}, {"race": 4, "score": 71.0, "code": null, "discarded": false, "raw": "71"}]'::jsonb, 'ajopti26-71-3163'),
  (72, '3127', 'FSSC', '川端-ダンカン あいら', 'F', 'JPN', 258.0, 171.0, '[{"race": 1, "score": 61.0, "code": null, "discarded": false, "raw": "61"}, {"race": 2, "score": 31.0, "code": null, "discarded": false, "raw": "31"}, {"race": 3, "score": 87.0, "code": null, "discarded": true, "raw": "[87]"}, {"race": 4, "score": 79.0, "code": null, "discarded": false, "raw": "79"}]'::jsonb, 'ajopti26-72-3127'),
  (73, '3231', 'YJYC', '上敷領 美海', 'F', 'JPN', 249.0, 171.0, '[{"race": 1, "score": 47.0, "code": null, "discarded": false, "raw": "47"}, {"race": 2, "score": 54.0, "code": null, "discarded": false, "raw": "54"}, {"race": 3, "score": 78.0, "code": null, "discarded": true, "raw": "[78]"}, {"race": 4, "score": 70.0, "code": null, "discarded": false, "raw": "70"}]'::jsonb, 'ajopti26-73-3231'),
  (74, '3447', '夢の島YC', '佐藤 英司', 'M', 'JPN', 262.0, 171.0, '[{"race": 1, "score": 56.0, "code": null, "discarded": false, "raw": "56"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 56.0, "code": null, "discarded": false, "raw": "56"}, {"race": 4, "score": 59.0, "code": null, "discarded": false, "raw": "59"}]'::jsonb, 'ajopti26-74-3447'),
  (75, '3275', 'B&G高松海洋C', '岡﨑 亘作', 'M', 'JPN', 240.0, 177.0, '[{"race": 1, "score": 60.0, "code": null, "discarded": false, "raw": "60"}, {"race": 2, "score": 56.0, "code": null, "discarded": false, "raw": "56"}, {"race": 3, "score": 63.0, "code": null, "discarded": true, "raw": "[63]"}, {"race": 4, "score": 61.0, "code": null, "discarded": false, "raw": "61"}]'::jsonb, 'ajopti26-75-3275'),
  (76, '3395', '琵琶湖JYC', '廣田 穣', 'M', 'JPN', 272.0, 182.0, '[{"race": 1, "score": 43.0, "code": null, "discarded": false, "raw": "43"}, {"race": 2, "score": 50.0, "code": null, "discarded": false, "raw": "50"}, {"race": 3, "score": 89.0, "code": null, "discarded": false, "raw": "89"}, {"race": 4, "score": 90.0, "code": null, "discarded": true, "raw": "[90]"}]'::jsonb, 'ajopti26-76-3395'),
  (77, '3283', 'HSS', '汐川陸人', 'M', 'JPN', 275.0, 184.0, '[{"race": 1, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": false, "raw": "91 (DNF)"}, {"race": 3, "score": 42.0, "code": null, "discarded": false, "raw": "42"}, {"race": 4, "score": 51.0, "code": null, "discarded": false, "raw": "51"}]'::jsonb, 'ajopti26-77-3283'),
  (78, '3445', '夢の島YC', '稲葉 絢圭', 'F', 'JPN', 279.0, 188.0, '[{"race": 1, "score": 84.0, "code": null, "discarded": false, "raw": "84"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 66.0, "code": null, "discarded": false, "raw": "66"}, {"race": 4, "score": 38.0, "code": null, "discarded": false, "raw": "38"}]'::jsonb, 'ajopti26-78-3445'),
  (79, '3396', 'EYCJ', '川島 美彩', 'F', 'JPN', 280.0, 189.0, '[{"race": 1, "score": 75.0, "code": null, "discarded": false, "raw": "75"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 80.0, "code": null, "discarded": false, "raw": "80"}, {"race": 4, "score": 34.0, "code": null, "discarded": false, "raw": "34"}]'::jsonb, 'ajopti26-79-3396'),
  (80, '6917', 'XFSC', 'Xue Jiayuan', 'F', 'CHN', 278.0, 192.0, '[{"race": 1, "score": 81.0, "code": null, "discarded": false, "raw": "81"}, {"race": 2, "score": 64.0, "code": null, "discarded": false, "raw": "64"}, {"race": 3, "score": 86.0, "code": null, "discarded": true, "raw": "[86]"}, {"race": 4, "score": 47.0, "code": null, "discarded": false, "raw": "47"}]'::jsonb, 'ajopti26-80-6917'),
  (81, '3239', 'B&G兵庫J海洋C', '井上 仁希', 'M', 'JPN', 293.0, 202.0, '[{"race": 1, "score": 72.0, "code": null, "discarded": false, "raw": "72"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 47.0, "code": null, "discarded": false, "raw": "47"}, {"race": 4, "score": 83.0, "code": null, "discarded": false, "raw": "83"}]'::jsonb, 'ajopti26-81-3239'),
  (82, '230', 'RHKYC', 'Daniel Shan', 'M', 'HKG', 295.0, 204.0, '[{"race": 1, "score": 80.0, "code": null, "discarded": false, "raw": "80"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 71.0, "code": null, "discarded": false, "raw": "71"}, {"race": 4, "score": 53.0, "code": null, "discarded": false, "raw": "53"}]'::jsonb, 'ajopti26-82-230'),
  (83, '125', 'RHKYC', 'Darryl Fok', 'M', 'HKG', 298.0, 207.0, '[{"race": 1, "score": 63.0, "code": null, "discarded": false, "raw": "63"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 68.0, "code": null, "discarded": false, "raw": "68"}, {"race": 4, "score": 76.0, "code": null, "discarded": false, "raw": "76"}]'::jsonb, 'ajopti26-83-125'),
  (84, '3018', '海陽海洋C', '池ヶ谷 絢真', 'M', 'JPN', 298.0, 207.0, '[{"race": 1, "score": 71.0, "code": null, "discarded": false, "raw": "71"}, {"race": 2, "score": 91.0, "code": "RET", "discarded": true, "raw": "[91 (RET)]"}, {"race": 3, "score": 72.0, "code": null, "discarded": false, "raw": "72"}, {"race": 4, "score": 64.0, "code": null, "discarded": false, "raw": "64"}]'::jsonb, 'ajopti26-84-3018'),
  (85, '3426', 'B&GFJYC', '澤村 真之介', 'M', 'JPN', 311.0, 220.0, '[{"race": 1, "score": 73.0, "code": null, "discarded": false, "raw": "73"}, {"race": 2, "score": 91.0, "code": "RET", "discarded": true, "raw": "[91 (RET)]"}, {"race": 3, "score": 61.0, "code": null, "discarded": false, "raw": "61"}, {"race": 4, "score": 86.0, "code": null, "discarded": false, "raw": "86"}]'::jsonb, 'ajopti26-85-3426'),
  (86, '3361', '葉山町SA', '竹原 円豊', 'M', 'JPN', 319.0, 228.0, '[{"race": 1, "score": 69.0, "code": null, "discarded": false, "raw": "69"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 85.0, "code": null, "discarded": false, "raw": "85"}, {"race": 4, "score": 74.0, "code": null, "discarded": false, "raw": "74"}]'::jsonb, 'ajopti26-86-3361'),
  (87, '401', 'XFSC', 'Zhang Xiaoyu', 'F', 'CHN', 322.0, 231.0, '[{"race": 1, "score": 83.0, "code": null, "discarded": false, "raw": "83"}, {"race": 2, "score": 91.0, "code": "RET", "discarded": true, "raw": "[91 (RET)]"}, {"race": 3, "score": 73.0, "code": null, "discarded": false, "raw": "73"}, {"race": 4, "score": 75.0, "code": null, "discarded": false, "raw": "75"}]'::jsonb, 'ajopti26-87-401'),
  (88, '3255', 'YJYC', '眞田 彩愛', 'F', 'JPN', 330.0, 239.0, '[{"race": 1, "score": 68.0, "code": null, "discarded": false, "raw": "68"}, {"race": 2, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 3, "score": 83.0, "code": null, "discarded": false, "raw": "83"}, {"race": 4, "score": 88.0, "code": null, "discarded": false, "raw": "88"}]'::jsonb, 'ajopti26-88-3255'),
  (89, '3378', 'EYCJ', '猪俣 汰星', 'M', 'JPN', 343.0, 252.0, '[{"race": 1, "score": 91.0, "code": "RET", "discarded": true, "raw": "[91 (RET)]"}, {"race": 2, "score": 91.0, "code": "DNC", "discarded": false, "raw": "91 (DNC)"}, {"race": 3, "score": 81.0, "code": null, "discarded": false, "raw": "81"}, {"race": 4, "score": 80.0, "code": null, "discarded": false, "raw": "80"}]'::jsonb, 'ajopti26-89-3378'),
  (90, '3021', '横浜市民YHJYC', '米倉 瑛斗', 'M', 'JPN', 359.0, 268.0, '[{"race": 1, "score": 91.0, "code": "DNF", "discarded": true, "raw": "[91 (DNF)]"}, {"race": 2, "score": 91.0, "code": "RET", "discarded": false, "raw": "91 (RET)"}, {"race": 3, "score": 90.0, "code": null, "discarded": false, "raw": "90"}, {"race": 4, "score": 87.0, "code": null, "discarded": false, "raw": "87"}]'::jsonb, 'ajopti26-90-3021');

-- Safe SQL-time matching against existing sailors & aliases (skipping ambiguous or keep_separate conflicts)
UPDATE _aj_opti_2026_payload p
SET sailor_id = m.sailor_id
FROM (
  SELECT p2.source_rank,
         (array_agg(DISTINCT s.id))[1] AS sailor_id,
         COUNT(DISTINCT s.id) AS match_count
  FROM _aj_opti_2026_payload p2
  JOIN public.sailors s ON (
    lower(regexp_replace(s.name, '[\s\u3000]+', ' ', 'g')) = lower(p2.source_name)
    OR EXISTS (
      SELECT 1 FROM public.sailor_aliases sa
      WHERE sa.sailor_id = s.id
        AND lower(regexp_replace(sa.alias_name, '[\s\u3000]+', ' ', 'g')) = lower(p2.source_name)
    )
  )
  WHERE (s.nationality IS NULL OR s.nationality = '' OR s.nationality = p2.nationality)
    AND (s.gender IS NULL OR s.gender = '' OR s.gender = p2.gender)
  GROUP BY p2.source_rank
) m
WHERE p.source_rank = m.source_rank AND m.match_count = 1;

-- Create profiles for unmatched sailors
INSERT INTO public.sailors (id, name, handle, sail_number, club, gender, nationality, created_at, updated_at)
SELECT gen_random_uuid(), p.source_name, p.handle, p.sail_number, p.club, p.gender, p.nationality, now(), now()
FROM _aj_opti_2026_payload p
WHERE p.sailor_id IS NULL
ON CONFLICT (handle) DO NOTHING;

UPDATE _aj_opti_2026_payload p
SET sailor_id = s.id
FROM public.sailors s
WHERE p.sailor_id IS NULL AND s.handle = p.handle;

-- Enrich missing gender/nationality/club on matched existing sailors
UPDATE public.sailors s
SET gender = COALESCE(NULLIF(s.gender, ''), p.gender),
    nationality = COALESCE(NULLIF(s.nationality, ''), p.nationality),
    club = CASE WHEN s.club IS NULL OR s.club IN ('', 'N/A') THEN p.club ELSE s.club END,
    updated_at = now()
FROM _aj_opti_2026_payload p
WHERE s.id = p.sailor_id
  AND (s.gender IS NULL OR s.gender = '' OR s.nationality IS NULL OR s.nationality = '' OR s.club IS NULL OR s.club IN ('', 'N/A'));

-- Insert regatta_results idempotently
INSERT INTO public.regatta_results (
  id, sailor_id, entry_label, entry_sail_number, entry_type, regatta_id, rank,
  nett_score, total_score, is_dns, is_overseas_commitment, gender, birth_year, nationality,
  evidence_url, evidence_name, evidence_type, official_url, evidence_notes,
  verification_status, verified_at, created_at, updated_at
)
SELECT gen_random_uuid(), p.sailor_id, p.source_name, p.sail_number, 'individual',
  r.id, p.source_rank, p.nett_score, p.total_score, false, false, p.gender,
  CASE WHEN s.dob IS NOT NULL THEN EXTRACT(YEAR FROM s.dob)::int ELSE NULL END, p.nationality,
  r.official_results_url, r.official_results_source_name, 'pdf', r.official_results_url,
  'Visually verified from official JODA / RRS 13749 final results PDF (documents/217030, printed 2026/11/23 17:14).',
  'verified', now(), now(), now()
FROM _aj_opti_2026_payload p
JOIN public.sailors s ON s.id = p.sailor_id
JOIN public.regattas r ON r.slug = '58th-all-japan-optimist-sailing-championship-2026'
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_results rr WHERE rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
);

INSERT INTO public.regatta_result_participants (id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit, created_at, updated_at)
SELECT gen_random_uuid(), rr.id, p.sailor_id, p.source_name, 1, 'solo', 'matched', false, now(), now()
FROM _aj_opti_2026_payload p
JOIN public.regattas r ON r.slug = '58th-all-japan-optimist-sailing-championship-2026'
JOIN public.regatta_results rr ON rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.regatta_result_id = rr.id AND rrp.sailor_id = p.sailor_id
);

INSERT INTO public.regatta_race_results (id, regatta_result_id, race_number, score, scoring_code, discarded, raw_value, created_at, updated_at)
SELECT gen_random_uuid(), rr.id, (rc->>'race')::int, (rc->>'score')::real, NULLIF(rc->>'code', ''), (rc->>'discarded')::boolean, rc->>'raw', now(), now()
FROM _aj_opti_2026_payload p
JOIN public.regattas r ON r.slug = '58th-all-japan-optimist-sailing-championship-2026'
JOIN public.regatta_results rr ON rr.regatta_id = r.id AND rr.sailor_id = p.sailor_id
CROSS JOIN LATERAL jsonb_array_elements(p.race_scores) AS rc
WHERE NOT EXISTS (
  SELECT 1 FROM public.regatta_race_results rrr WHERE rrr.regatta_result_id = rr.id AND rrr.race_number = (rc->>'race')::int
);

-- Register in asian_optimist_index_events & result_import_monitors
INSERT INTO public.asian_optimist_index_events (
  id, name, short_name, index_role, source_kind, host_country, host_noc,
  start_date, end_date, venue, official_results_url, official_results_source_name,
  sailorpath_regatta_slug, result_status, fleet_size, race_count, discard_count, is_eligible, created_at, updated_at
) VALUES (
  '610850ae-9b40-585e-9921-ccc31d093b05'::uuid, '58th All Japan Optimist Sailing Championship 2026', 'All Japan Optimist 2026',
  'national_championship', 'official_pdf', 'Japan', 'JPN',
  DATE '2026-11-20', DATE '2026-11-23', 'Hayama Port, Kanagawa, Japan',
  'https://www.racingrulesofsailing.org/documents/217030', 'JODA Official Final Results PDF',
  '58th-all-japan-optimist-sailing-championship-2026', 'verified', 90, 4, 1, true, now(), now()
) ON CONFLICT DO NOTHING;

INSERT INTO public.result_import_monitors (event_id, event_url, enabled, checked_at, report)
SELECT id, 'https://www.racingrulesofsailing.org/documents/13749/event', true, now(),
  jsonb_build_object('status', 'reviewed', 'pdfCorroboration', 'verified', 'reviewedAt', now()::text, 'note', 'Imported 90 entries, 4 races from RRS 217030.')
FROM public.regatta_events WHERE slug = '58th-all-japan-optimist-sailing-championship-2026'
ON CONFLICT (event_id) DO UPDATE SET event_url = EXCLUDED.event_url, report = EXCLUDED.report;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'import', 'regatta', r.id, r.name,
  'Imported 58th All Japan Optimist Sailing Championship 2026 (90 entries, 4 races) from official JODA RRS 217030 final PDF.',
  jsonb_build_object('entries', 90, 'races', 4, 'pdf_url', 'https://www.racingrulesofsailing.org/documents/217030'),
  'daily_audit_20261203', clock_timestamp()
FROM public.regattas r
WHERE r.slug = '58th-all-japan-optimist-sailing-championship-2026'
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE action = 'import' AND entity_id = r.id AND source = 'daily_audit_20261203');

COMMIT;

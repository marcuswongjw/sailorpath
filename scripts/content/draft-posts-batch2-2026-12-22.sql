-- Marcus: "Work on 3, 4 and draft 6 ... Let me review all" — 22 December 2026.
-- Three UNPUBLISHED drafts (status='draft'); published_at is the backdated archive date Marcus asked for.
-- ILCA Open: SSF Sailwave PDFs (provisional 6 Dec 14:56/14:57 headers; stored as post-prize-presentation), top-5 visually matched.
-- Phuket: organiser SailingTech results marked Final as of 10 Dec 2026 (stored at import).
-- Index V2: text follows commit b7c4d869 and the live /optimist/asian-index page. No result rows change.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-drafts-batch2-2026-12-22')) LIMIT 1;
DO $draft$
DECLARE n integer;
BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug IN ('singapore-ilca-open-2026-wai-zhi-tong-wins','phuket-kings-cup-2026-dinghy-final-results','optimist-index-v2')) THEN
  RAISE EXCEPTION 'Draft slug already exists; inspect before retrying';
 END IF;
 INSERT INTO public.news_articles (slug,status,kind,title,summary,body,author_display_name,published_at,updated_at,related_class,related_region,source_url,source_label,tags) VALUES
('singapore-ilca-open-2026-wai-zhi-tong-wins','draft','result_report','Wai Zhi Tong wins the 49th Singapore ILCA Open','Wai Zhi Tong, Zeph Wan and Ethan Chia finished 1-2-3 in ILCA 4, and Ian Goh and Jayden Teo went 1-2 in ILCA 6, at the 49th Singapore ILCA Open on 5–6 December.',$bsingapore_ilca_open_2026_wai_zhi_tong_wins$The 49th Singapore ILCA Open took place at NSRCC Seasports Centre on the Changi coast on 5 and 6 December, hosted by SAF Yacht Club. Fifty-five sailors raced in the ILCA 4 and ILCA 6 fleets, and the regatta counts towards the Singapore national ranking.

## Wai Zhi Tong takes ILCA 4

The ILCA 4 fleet had 42 entries. Six races were sailed with one discard, and five races counted. Wai Zhi Tong (SAF Yacht Club, SGP 225226) won on 10 points from 16, with race wins in the second and fourth races. Zeph Wan (Passion Wave, SGP 226650) was second on 13 points, winning three of the last four races. Ethan Chia (SAF Yacht Club, SGP 228368) also finished on 13 points, after a win in the first race. The organiser's tie-break put Wan ahead.

Singapore sailors filled the rest of the top ten: Pee Teck Woon, Lyric Li Yuxuan, Wong Weikai Zachary, Ethan Lee, Ashlea Tham, Lucas Cao and Damien Huang.

## Ian Goh wins ILCA 6

Thirteen sailors raced in ILCA 6 over seven races, with one discard. Ian Goh (Constant Wind, SGP 222713) won on 8 points from 22, with wins in the first, third, sixth and seventh races. Jayden Teo (SGP 228158) was second, also on 22 points before discards. Misa Lim Laurie (USA 223202) was third. Wong Kai Lun (5th), Darren Lai (6th), Tiffany Teo (7th) and Elizabeth Victoria Say (8th) completed Singapore's top ten places.

## The month that followed

Several of these sailors raced again two weeks later at the 6th ILCA Asian & Open Championships in Pattaya. Ethan Chia won ILCA 4 Boys, Ashlea Tham won ILCA 4 Girls and Wai Zhi Tong was second, while Ian Goh finished fourth in ILCA 6 Men.

The scorecards use the organiser's post-prize-presentation results of 6 December 2026. Open them to follow every race, score and discard, with links to the official source.$bsingapore_ilca_open_2026_wai_zhi_tong_wins$,'SailorPath','2026-12-07T00:00:00+08:00'::timestamptz,CURRENT_TIMESTAMP,'ILCA 4','Singapore','https://sailorpath.com/regattas/49th-singapore-ilca-open-2026','Explore the Singapore ILCA Open scorecards','["singapore", "ilca-4", "ilca-6", "ilca-open", "nsrcc", "results"]'::jsonb),
('phuket-kings-cup-2026-dinghy-final-results','draft','result_report','Final results from the Phuket King''s Cup dinghy fleets','Final results for the Optimist, ILCA 4 and 420 fleets at the 38th Phuket King''s Cup Regatta, 81 sailors off Kata Beach.',$bphuket_kings_cup_2026_dinghy_final_results$The 38th Phuket King's Cup Regatta ran from 5 to 12 December 2026, with the international dinghy classes racing for four days from 7 to 10 December off Kata Beach. Final results are now published on SailorPath for three of those fleets: Optimist, ILCA 4 and 420.

## Thailand dominates the Optimist fleet

The Optimist fleet was the largest, with 59 sailors over ten races. Dhammaporn Aruno (THA 1881) won on 31 points from 59. Chuhan Zhang (THA 926) was second on 37 points, and Wichayaporn Saksriklom (THA 1901) was third on 42.

## ILCA 4 and 420

Hussaluk Srinakorn (THA 225982) won the 17-boat ILCA 4 fleet on 20 points, ahead of Pinchanok Klaysomboon on 24 and Prapada Peeranantapanya on 27. In the 420, Pitipoom and Pailin Jaroenpon (THA 55513) won with 12 points. Pamonporn Jimkratoke (THA 6395) was second on 26.

Most of the 81 sailors across the three fleets were from Thailand. There were also entries from Russia, China, Australia, Hong Kong, Japan, Myanmar, the United States, Switzerland and Saint Kitts and Nevis. No Singapore sailors raced in these fleets.

The regatta also ran classes that are not on SailorPath yet, including ILCA 7 and Open Skiff. The scorecards use the organiser's final dinghy results of 10 December 2026. They do not count towards the Singapore national ranking.

Open the scorecards to follow every race, score and discard, with links to the official source.$bphuket_kings_cup_2026_dinghy_final_results$,'SailorPath','2026-12-11T00:00:00+08:00'::timestamptz,CURRENT_TIMESTAMP,'Optimist','Asia','https://sailorpath.com/regattas/phuket-kings-cup-2026','Explore the Phuket King''s Cup scorecards','["thailand", "phuket", "optimist", "ilca-4", "420", "kings-cup", "results"]'::jsonb),
('optimist-index-v2','draft','class_announcement','The Optimist Index moves to V2','The independent Asian & Oceania Optimist Index now uses Best-3 selection and a convex scoring curve, ranking 714 sailors across 24 events.',$boptimist_index_v2$The SailorPath Asian and Oceania Optimist Index now uses a new scoring method, V2 (Beta). The index is an independent analytical ranking of Optimist results for sailors representing Asian and Oceanian national authorities. It is not an official IODA or national federation ranking.

## Best 3 results

The biggest change is that each sailor's total now comes from their best three scoring results, down from five. Five rules limit which results can be counted:

• one World Championship result
• up to two Grade 150 continental or R.O.C. results
• at most one regional international open per host nation
• at most one national championship

With these limits, attending more regattas is always an advantage. A lower result can never reduce a sailor's total.

## A scoring curve that rewards top finishes

Points now follow a convex curve: placing near the top of a fleet earns noticeably more than finishing mid-fleet. The curve uses each fleet's effective size, which adjusts for depth:

• World Championships: ceiling 200
• Continental championships and the R.O.C.: 150. For the invite-only Regatta of Champions, the effective field is set at 150, so a mid-fleet finish against a field of national champions is not treated like the back of an open fleet
• Regional international opens: 75 plus up to 25 more for a larger, more international fleet, capped at 100
• National championships: 50 to 70, depending on fleet size

Short events with three races score at 85% rather than dropping to zero. Results count at full value for 180 days, then taper gently to 80% at one year.

## What the index looks like now

Twenty-four events currently count. They are one world championship, five continental or R.O.C. championships, nine regional opens and nine national championships. The most recent are the 58th All Japan Optimist Championship at Hayama in November, and the 2026 Asian & Oceanian Championship in Colombo in December. The index ranks 714 sailors.

At the top, Jean Luc Herve (UAE) leads on 452.82 points, ahead of Margaux Nguyen-Minh (HKG) on 441.78 and Ashlyn Tham Yan Lin (SGP) on 360.89.

The methodology page explains the scoring, with worked examples and the full points table.$boptimist_index_v2$,'SailorPath','2026-12-21T12:00:00+08:00'::timestamptz,CURRENT_TIMESTAMP,'Optimist',NULL,'https://sailorpath.com/optimist/asian-index','Open the Optimist Index','["optimist", "asian-index", "optimist-index", "methodology", "product"]'::jsonb);
 GET DIAGNOSTICS n = ROW_COUNT;
 IF n <> 3 THEN RAISE EXCEPTION 'Expected 3 drafts; got %', n; END IF;
END $draft$;
SELECT slug,status,published_at,char_length(body) chars FROM public.news_articles WHERE slug IN ('singapore-ilca-open-2026-wai-zhi-tong-wins','phuket-kings-cup-2026-dinghy-final-results','optimist-index-v2') ORDER BY published_at;
COMMIT;

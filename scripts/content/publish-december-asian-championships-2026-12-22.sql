-- Marcus: "push out priority one posts" — 22 December 2026.
-- Single guarded insert of the December 2026 Asian championships recap.
-- Results corroborated against the organiser PDFs already stored on SailorPath:
--   Optimist Asian & Oceanian Championship — Final Overall Results (18 Dec 2026, 14:48:05)
--   6th ILCA Asian & Open Championships — Result-All-Class-Final-Day-Updated-1.pdf (provisional, 20 Dec 2026, 16:32)
-- No result, sailor or regatta row is changed.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-december-asian-championships-2026-12-22')) LIMIT 1;
DO $publication$
DECLARE inserted_count integer;
BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='singapore-podiums-december-2026-asian-championships' LIMIT 1) THEN
  RAISE EXCEPTION 'Article already exists: singapore-podiums-december-2026-asian-championships';
 END IF;
 INSERT INTO public.news_articles (
  slug, status, kind, title, summary, body, author_display_name,
  published_at, updated_at, reviewed_at,
  related_class, related_region, source_url, source_label, tags
 ) VALUES (
  'singapore-podiums-december-2026-asian-championships',
  'published',
  'result_report',
  'Singapore sailors on the podium at the December Asian championships',
  'Ashlyn Tham finished second overall in Colombo, Singapore won team racing again, and 24 sailors won 23 medals at the ILCA Asian & Open Championships in Pattaya.',
  $body$The final week of the 2026 Asian youth calendar took Singapore sailors to two championships: the Optimist Asian & Oceanian Championship in Colombo and the 6th ILCA Asian & Open Championships in Pattaya. Both scorecards are now published on SailorPath.

## Singapore's girls sweep the podium in Colombo

Ashlyn Tham (SGP 100) finished second overall at Port City Colombo, Sri Lanka, in a fleet of 131 sailors from 21 nations, and won the girls' title. Anya Zahedi (SGP 159) was fourth overall and second among the girls, and Alyssa Wong (SGP 150) was eighth overall and third among the girls. All three finished inside the overall top ten.

Jedd Lam was Singapore's next-best sailor in 15th, followed by Elijah Ong (29th), Ethan Low (30th), Nathaniel Kaiden Ng (32nd), Rahul Rajakanth (34th), Kevin Ho (40th) and Elliot Goh (61st).

In the team racing championship, Singapore beat Hong Kong 2–0 in the final to win the Asian & Oceanian title for the third year running.

The Colombo scorecard follows the organiser's final overall results of 18 December 2026.

## Twenty-four sailors, 23 medals in Pattaya

At Royal Varuna Yacht Club in Pattaya, Thailand, 142 sailors from 19 nations raced across five ILCA fleets from 16 to 20 December. Singapore's team of 24 sailors won 23 medals across the open, Asian and age-group rankings.

• ILCA 4 Youth Boys: Ethan Chia won, with Zachary Wong 7th and Lucas Cao 10th and third in U16
• ILCA 4 Youth Girls: Ashlea Tham won and took the U16 title, with Wai Zhi Tong 2nd and Mika Tew 4th and third in U16
• ILCA 7: Kenan Tan finished 2nd overall and won the U21 title
• ILCA 6 Men: Ian Goh was 4th, third in the Asian ranking
• ILCA 6 Women: Nia Zahedi was 7th and took U19 bronze; Sarah Yong took bronze in the U19 Asian ranking

Counting only sailors from Asian nations, Singapore had the most podium places, and 13 of the 24 sailors finished in the top ten of their fleet.

Source note: the Pattaya scorecards use the organiser's official final-day results of 20 December 2026, which the PDF still marks as provisional. SailorPath will show the results as final once the organiser confirms them.

Open each scorecard to follow every race, discard and total, with links to the official source documents.$body$,
  'SailorPath',
  '2026-12-22T00:00:00+08:00'::timestamptz,
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP,
  'Optimist',
  'Asia',
  'https://sailorpath.com/regattas/6th-ilca-asian-championships-2026-pattaya',
  'Explore the December championship scorecards',
  '["singapore","optimist","ilca-4","ilca-6","ilca-7","asian-championships","sri-lanka","thailand","results"]'::jsonb
 );
 GET DIAGNOSTICS inserted_count = ROW_COUNT;
 IF inserted_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one inserted article; got %', inserted_count; END IF;
END $publication$;
SELECT slug,status,title,published_at,updated_at,reviewed_at,source_url,source_label,char_length(body) AS body_chars,encode(sha256(convert_to(body,'UTF8')),'hex') AS body_sha256 FROM public.news_articles WHERE slug='singapore-podiums-december-2026-asian-championships';
COMMIT;

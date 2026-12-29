-- V3 year-end Optimist Index post, 30 December 2026.
-- Inserts and publishes slug optimist-index-v3 only. Does not restore removed V2 posts.
-- Formula unchanged after the 29 December review. No result rows change.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-optimist-index-v3')) LIMIT 1;
DO $publication$
DECLARE inserted_count integer;
BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='optimist-index-v3' LIMIT 1) THEN
  RAISE EXCEPTION 'Article already exists: optimist-index-v3';
 END IF;
 INSERT INTO public.news_articles (
  slug, status, kind, title, summary, body, author_display_name,
  published_at, updated_at, reviewed_at,
  related_class, related_region, source_url, source_label, tags
 ) VALUES (
  'optimist-index-v3',
  'published',
  'product_update',
  'The Optimist Index closes 2026 at V3',
  'The Asian and Oceania Optimist Index launches its 2026 year-end V3 edition, keeping the Best-3 formula and ranking 847 sailors across 23 events.',
  $body$The SailorPath Asian and Oceania Optimist Index is now V3, the 2026 year-end edition dated 30 December 2026. It remains an independent analytical ranking built from published Optimist results for sailors representing Asian and Oceanian national authorities, and it is not an official IODA or national federation ranking.

## Same Best-3 formula

V3 keeps the Best-3 formula introduced with V2 on 21 December. Each sailor's total still comes from their best three results. Points follow a curve that rewards finishing near the top of a fleet, and the ceiling depends on the tier and depth of the event:

• World Championship: 200
• Continental championships and the Regatta of Champions: 150. The invite-only R.O.C. is scored against an effective field of 150, so a mid-fleet finish among national champions is not treated like the back of an open fleet
• Major international opens: 75 to 100, depending on fleet size and number of nations
• National championships: 50 to 70, depending on fleet size

Regional opens and national championships held over only three races score at 85%. Results count at full value for 180 days, then taper to 80% at one year. A one-off event leaves the index after 12 months, while a recognised annual series stays until the next edition has been verified.

Five rules limit what counts: at most three results overall, at most one World Championship, at most two continental or invitational championships, at most one regional open per host country and at most one national championship.

## Year-end review

The year-end review rechecked the live register against those rules. Twenty-three events currently count: one world championship, four Grade 150 championship fleets, ten international opens and eight national championships. No scoring error was found, so the formula is unchanged.

The review did correct stale candidate-register notes. The 2026 Asian & Oceanian Championship in Colombo, Mussanah Race Week and the Thailand Youth Nationals are scored on the live register. Hong Kong Race Week remains listed from the organiser's provisional Optimist sheet.

## Where it stands

On 29 December the index ranked 847 sailors, with the latest result from the Asian & Oceanian Championship in Sri Lanka on 19 December. Jean Luc Herve (UAE) led, ahead of Margaux Nguyen-Minh (HKG) and Ashlyn Tham Yan Lin (SGP). Worlds results from June have begun to taper, so live Season Points can move by a few hundredths from day to day. The live page is the current table.

On 1 January 2027 the ranking year advances. Sailors born in 2011 then age out of the Optimist Index, and the standings will change.

The methodology page explains the scoring and recency clocks, with worked examples and the full points table.$body$,
  'SailorPath',
  '2026-12-30T12:00:00+08:00'::timestamptz,
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP,
  'Optimist',
  'Asia',
  'https://sailorpath.com/optimist/asian-index',
  'Open the Asian and Oceania Optimist Index',
  '["optimist", "asian-index", "optimist-index", "v3", "methodology", "product"]'::jsonb
 );
 GET DIAGNOSTICS inserted_count = ROW_COUNT;
 IF inserted_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one inserted article; got %', inserted_count; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='optimist-index-v3') <> '9a6b35eaefe663a807fc137746c27c7c55eec8fa51870007d145b4d6db5ee1f5' THEN
  RAISE EXCEPTION 'Published body hash mismatch';
 END IF;
END $publication$;
SELECT slug,status,title,published_at,updated_at,reviewed_at,source_url,source_label,char_length(body) AS body_chars,encode(sha256(convert_to(body,'UTF8')),'hex') AS body_sha256 FROM public.news_articles WHERE slug='optimist-index-v3';
COMMIT;

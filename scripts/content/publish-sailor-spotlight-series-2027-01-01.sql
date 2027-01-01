-- Sailor Spotlight series announcement, 1 January 2027.
-- Inserts and publishes slug sailor-spotlight-series only. No result rows change.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-sailor-spotlight-series')) LIMIT 1;
DO $publication$
DECLARE inserted_count integer;
BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='sailor-spotlight-series' LIMIT 1) THEN
  RAISE EXCEPTION 'Article already exists: sailor-spotlight-series';
 END IF;
 INSERT INTO public.news_articles (
  slug, status, kind, title, summary, body, author_display_name,
  published_at, updated_at, reviewed_at,
  related_class, related_region, source_url, source_label, tags
 ) VALUES (
  'sailor-spotlight-series',
  'published',
  'class_announcement',
  'Introducing Sailor Spotlight: sailors'' seasons, told through results',
  'A new series on SailorPath: short profiles of youth sailors'' seasons, built only from verified regatta results and their SailorPath scorecards.',
  $body$SailorPath now carries results from Optimist and ILCA regattas across Asia and beyond, from Children's Day regattas to the SEA Games and the ILCA Asian & Open Championships. We are starting a new series, Sailor Spotlight, that uses them to tell a sailor's season.
## How it works
Each spotlight takes one sailor whose recent results tell a clear story: a first season in a new class, a climb up the fleet, or a run of podium finishes. Every fact comes from the scorecards published on SailorPath, and each regatta links to its official results.
We will only feature sailors who have claimed their profile on SailorPath. You can do that from any sailor page on sailorpath.com.
## What we will not include
Spotlights are about results, nothing else. We do not publish photos, quotes, schools or family details, and we do not speculate about a sailor's future unless the sailor or a parent asks us to. Many of the sailors we write about are minors, so we keep it simple and on the water.
## Want to be featured?
If you sail Optimist or ILCA 4 in Asia and have a season you are proud of, claim your profile and we will see your results as they are published. Coaches and clubs can suggest a sailor through our support page.
## First up
The first Sailor Spotlight is Adison Ein of Royal Varuna Yacht Club. In 2026 he moved from the Optimist to the ILCA 4, won two ILCA 4 regattas and took Asian silver at the ILCA Asian & Open Championships in Pattaya.$body$,
  'SailorPath',
  '2027-01-01T12:00:00+08:00'::timestamptz,
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP,
  NULL,
  'Asia',
  'https://sailorpath.com/claim-profile',
  'Claim your SailorPath profile',
  '["sailor-spotlight", "spotlight", "series", "optimist", "ilca4"]'::jsonb
 );
 GET DIAGNOSTICS inserted_count = ROW_COUNT;
 IF inserted_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one inserted article; got %', inserted_count; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='sailor-spotlight-series') <> '74aafe84af36f6e2b17b47259b31e269cc61e1294bab01c61f12f4ab53b41a06' THEN
  RAISE EXCEPTION 'Published body hash mismatch';
 END IF;
END $publication$;
SELECT slug,status,kind,title,published_at,updated_at,source_url,char_length(body) AS body_chars,encode(sha256(convert_to(body,'UTF8')),'hex') AS body_sha256 FROM public.news_articles WHERE slug='sailor-spotlight-series';
COMMIT;

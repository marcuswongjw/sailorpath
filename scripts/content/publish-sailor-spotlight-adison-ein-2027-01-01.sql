-- Sailor Spotlight posts, 1 January 2027.
-- 1) Reformats the published sailor-spotlight-series body with blank lines between blocks
--    (the news renderer only starts a new paragraph or heading after a blank line).
-- 2) Inserts and publishes slug sailor-spotlight-adison-ein.
-- No result rows change.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-sailor-spotlight')) LIMIT 1;
DO $update$
DECLARE updated_count integer;
BEGIN
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='sailor-spotlight-series' AND status='published') <> '74aafe84af36f6e2b17b47259b31e269cc61e1294bab01c61f12f4ab53b41a06' THEN
  RAISE EXCEPTION 'sailor-spotlight-series is missing, unpublished, or already changed';
 END IF;
 UPDATE public.news_articles SET body=$body$SailorPath now carries results from Optimist and ILCA regattas across Asia and beyond, from Children's Day regattas to the SEA Games and the ILCA Asian & Open Championships. We are starting a new series, Sailor Spotlight, that uses them to tell a sailor's season.

## How it works

Each spotlight takes one sailor whose recent results tell a clear story: a first season in a new class, a climb up the fleet, or a run of podium finishes. Every fact comes from the scorecards published on SailorPath, and each regatta links to its official results.

We will only feature sailors who have claimed their profile on SailorPath. You can do that from any sailor page on sailorpath.com.

## What we will not include

Spotlights are about results, nothing else. We do not publish photos, quotes, schools or family details, and we do not speculate about a sailor's future unless the sailor or a parent asks us to. Many of the sailors we write about are minors, so we keep it simple and on the water.

## Want to be featured?

If you sail Optimist or ILCA 4 in Asia and have a season you are proud of, claim your profile and we will see your results as they are published. Coaches and clubs can suggest a sailor through our support page.

## First up

The first Sailor Spotlight is Adison Ein of Royal Varuna Yacht Club. In 2026 he moved from the Optimist to the ILCA 4, won two ILCA 4 regattas and took Asian silver at the ILCA Asian & Open Championships in Pattaya.$body$, updated_at=CURRENT_TIMESTAMP WHERE slug='sailor-spotlight-series';
 GET DIAGNOSTICS updated_count = ROW_COUNT;
 IF updated_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one updated article; got %', updated_count; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='sailor-spotlight-series') <> 'ea89cf3a9f4ca82959d52f25f63df37c7bedf02b149abc3fa9278582a50a5fb3' THEN
  RAISE EXCEPTION 'Updated body hash mismatch';
 END IF;
END $update$;
DO $publication$
DECLARE inserted_count integer;
BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='sailor-spotlight-adison-ein' LIMIT 1) THEN
  RAISE EXCEPTION 'Article already exists: sailor-spotlight-adison-ein';
 END IF;
 INSERT INTO public.news_articles (
  slug, status, kind, title, summary, body, author_display_name,
  published_at, updated_at, reviewed_at,
  related_sailor_id, related_class, related_region, source_url, source_label, tags
 ) VALUES (
  'sailor-spotlight-adison-ein',
  'published',
  'class_announcement',
  'Sailor Spotlight: Adison Ein''s first ILCA 4 season',
  'Adison Ein (Royal Varuna Yacht Club) raced his last Optimist season to a SEA Games silver, then won his first two ILCA 4 regattas and took Asian silver at the ILCA Asian & Open Championships.',
  $body$Adison Ein of Royal Varuna Yacht Club raced 18 verified regattas between January 2025 and December 2026. Twelve were in the Optimist and five so far in ILCA 4, where he has started with two wins and Asian silver at the ILCA Asian & Open Championships.

## The last Optimist season

In 2025 Adison raced twelve Optimist regattas. He was third of 51 at the Admiral's Cup in February, 11th of 68 at Hong Kong Race Week, and fifth of 63 at the Thailand National Championships in April. At the Optimist World Championship in Portorož, Slovenia, he placed 74th of 281.

In July he won the Gold fleet at the ACDC Cup, first of 67 at ACDC Sailing Club in Sattahip. He was seventh of 100 at the Singapore National Sailing Championships, 16th of 170 at the Asian & Oceanian Championship in Oman, and fourth of 38 at the pre-SEA Games regatta. At the 33rd SEA Games in December he finished second of seven in the Optimist Boys fleet.

## A new boat in 2026

His last Optimist start in the records is the Children's Day Regatta in January 2026, fourth of 62. In April he raced his first ILCA 4 event, the Thailand International Sailing Championships at Samudara Kila Yachting Center, and won the 17-boat fleet.

Three months later he won again, first of 25 at the ACDC Cup in ILCA 4. In October he was 10th of 63 at the Eastern Seaboard Regatta and in November second of 45 at the ILCA District Championships, both at Royal Varuna Yacht Club. At the ILCA Asian & Open Championships on his home water in Pattaya in December, he finished third of 46 in the ILCA 4 Boys fleet, which made him Asian silver medallist, tied on points with Open silver medallist Murray Duthie of Australia.

His results page on SailorPath lists every regatta and race, with links to the official results for each event.$body$,
  'SailorPath',
  '2027-01-01T15:00:00+08:00'::timestamptz,
  CURRENT_TIMESTAMP,
  CURRENT_TIMESTAMP,
  'a6769ca7-9204-43b3-bbb5-82e0182efd7e'::uuid,
  'ILCA 4',
  'Asia',
  'https://sailorpath.com/adison-ein-f5kv46b',
  'Adison Ein''s SailorPath profile',
  '["sailor-spotlight", "spotlight", "adison-ein", "ilca4", "optimist", "thailand"]'::jsonb
 );
 GET DIAGNOSTICS inserted_count = ROW_COUNT;
 IF inserted_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one inserted article; got %', inserted_count; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='sailor-spotlight-adison-ein') <> '583c1805fc8210cc1e786dd82f1b8cfc2e4d24cd4fafbff7fe5d69c8638da9f5' THEN
  RAISE EXCEPTION 'Published body hash mismatch';
 END IF;
END $publication$;
SELECT slug,status,kind,published_at,related_class,char_length(body) body_chars,encode(sha256(convert_to(body,'UTF8')),'hex') body_sha256 FROM public.news_articles WHERE slug IN ('sailor-spotlight-series','sailor-spotlight-adison-ein') ORDER BY published_at;
COMMIT;

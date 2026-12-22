-- Marcus: "publish them both" — 22 December 2026 (X-15 Asian Cup post; RFBYC ICR post).
-- Flips ONLY these two rows from draft to published, and only if each body still matches
-- the reviewed draft hash below. published_at is kept at the backdated date set at draft time
-- (X-15: 2026-12-21 00:00 SGT; ICR: 2026-12-08 00:00 SGT). No result, sailor or regatta row changes.
-- X-15: organiser Sailwave PDF (20 Dec 2026 14:11), visually verified at import on 21 Dec 2026.
-- ICR: Sportspage tables still show "Provisional Results"; no official PDF found (22 Dec search). Copy says so.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-publish-drafts-2026-12-22')) LIMIT 1;
DO $pub$
DECLARE n integer;
BEGIN
 IF EXISTS (SELECT 1 FROM (VALUES ('x15-asian-cup-2026-singapore-u17-podium','f748249548ccb382237291506826437ed76de000bfc2c06aca7b08abe202b26f'),
('rfbyc-international-classes-regatta-2026-optimist-1-2','4349193cdcf6d678b12adb4c80dd2c15172286c853ddf568653f863e482997c5')) AS v(slug, h)
   WHERE NOT EXISTS (SELECT 1 FROM public.news_articles a WHERE a.slug=v.slug AND a.status='draft'
     AND encode(sha256(convert_to(a.body,'UTF8')),'hex')=v.h)) THEN
  RAISE EXCEPTION 'A draft is missing, already published, or its body changed since review';
 END IF;
 UPDATE public.news_articles SET status='published', updated_at=CURRENT_TIMESTAMP, reviewed_at=CURRENT_TIMESTAMP
  WHERE slug IN ('x15-asian-cup-2026-singapore-u17-podium','rfbyc-international-classes-regatta-2026-optimist-1-2') AND status='draft';
 GET DIAGNOSTICS n = ROW_COUNT;
 IF n <> 2 THEN RAISE EXCEPTION 'Expected 2 rows published; got %', n; END IF;
END $pub$;
SELECT slug,status,published_at,updated_at,reviewed_at,source_url,encode(sha256(convert_to(body,'UTF8')),'hex') body_sha256 FROM public.news_articles WHERE slug IN ('x15-asian-cup-2026-singapore-u17-podium','rfbyc-international-classes-regatta-2026-optimist-1-2') ORDER BY published_at;
COMMIT;

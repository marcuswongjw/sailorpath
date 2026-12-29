-- Move the published V3 year-end post from 30 December 2026 to 29 December 2026.
-- Updates slug optimist-index-v3 only. Does not restore removed V2 posts.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-optimist-index-v3')) LIMIT 1;
DO $update$
DECLARE updated_count integer;
BEGIN
 IF NOT EXISTS (
  SELECT 1 FROM public.news_articles
  WHERE slug='optimist-index-v3'
    AND status='published'
    AND published_at='2026-12-30T12:00:00+08:00'::timestamptz
    AND encode(sha256(convert_to(body,'UTF8')),'hex')='9a6b35eaefe663a807fc137746c27c7c55eec8fa51870007d145b4d6db5ee1f5'
 ) THEN
  RAISE EXCEPTION 'optimist-index-v3 is missing, unpublished, or already changed from the 30 December publication';
 END IF;
 UPDATE public.news_articles
 SET
  body = replace(body, 'dated 30 December 2026', 'dated 29 December 2026'),
  published_at = '2026-12-29T12:00:00+08:00'::timestamptz,
  updated_at = CURRENT_TIMESTAMP
 WHERE slug='optimist-index-v3';
 GET DIAGNOSTICS updated_count = ROW_COUNT;
 IF updated_count <> 1 THEN RAISE EXCEPTION 'Expected exactly one updated article; got %', updated_count; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='optimist-index-v3') <> '968a5f0ab4d7dc842a8fca462943999e79a4c10e10ac54120679007197e9bd56' THEN
  RAISE EXCEPTION 'Updated body hash mismatch';
 END IF;
END $update$;
SELECT slug,status,title,published_at,updated_at,char_length(body) AS body_chars,encode(sha256(convert_to(body,'UTF8')),'hex') AS body_sha256 FROM public.news_articles WHERE slug='optimist-index-v3';
COMMIT;

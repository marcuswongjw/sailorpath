-- Fix: Adison Ein spotlight Optimist count. Optimist results since 1 Jan 2025:
-- 12 in 2025 plus Children's Day Regatta (Jan 2026) = 13, plus 5 ILCA 4 = 18 total.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-sailor-spotlight')) LIMIT 1;
DO $fix$
DECLARE n integer;
BEGIN
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='sailor-spotlight-adison-ein' AND status='published') IS DISTINCT FROM '583c1805fc8210cc1e786dd82f1b8cfc2e4d24cd4fafbff7fe5d69c8638da9f5' THEN
  RAISE EXCEPTION 'Body missing, unpublished, or already changed';
 END IF;
 UPDATE public.news_articles SET body=replace(body,'Twelve were in the Optimist','Thirteen were in the Optimist'), updated_at=CURRENT_TIMESTAMP WHERE slug='sailor-spotlight-adison-ein';
 GET DIAGNOSTICS n = ROW_COUNT;
 IF n <> 1 THEN RAISE EXCEPTION 'Expected one row; got %', n; END IF;
 IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='sailor-spotlight-adison-ein') <> 'b2864e769848c62e8eacdf0815ea29984f27b037a49646e456f08ef8f72cbe68' THEN
  RAISE EXCEPTION 'New body hash mismatch';
 END IF;
END $fix$;
SELECT slug,updated_at,left(body,140) head,encode(sha256(convert_to(body,'UTF8')),'hex') body_sha256 FROM public.news_articles WHERE slug='sailor-spotlight-adison-ein';
COMMIT;

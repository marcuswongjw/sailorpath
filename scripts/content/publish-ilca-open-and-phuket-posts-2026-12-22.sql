-- Marcus: "Publish 3 and 4" — 22 December 2026 (49th Singapore ILCA Open post; Phuket King's Cup dinghy post).
-- Flips ONLY these two rows from draft to published, and only if each body still matches
-- the reviewed draft hash below. published_at is kept at the backdated date set at draft time
-- (ILCA Open: 2026-12-07 00:00 SGT; Phuket: 2026-12-11 00:00 SGT). No result, sailor or regatta row changes.
-- ILCA Open: SSF Sailwave PDFs header "provisional as of 14:56/14:57 on December 6, 2026"; top-5 visually matched.
-- Phuket: organiser SailingTech results marked Final as of 10 Dec 2026 (captured at import); no final PDF found.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-publish-drafts-2026-12-22')) LIMIT 1;
DO $pub$
DECLARE n integer;
BEGIN
 IF EXISTS (SELECT 1 FROM (VALUES ('singapore-ilca-open-2026-wai-zhi-tong-wins','35289164da033ca32fff025bd67cbfcc02657a8936007e9c074eb4b4f482ba3d'),
('phuket-kings-cup-2026-dinghy-final-results','55286f7cade7255ae7be7a16ecdc83575080bb519b2e585b334c0ff122c59633')) AS v(slug, h)
   WHERE NOT EXISTS (SELECT 1 FROM public.news_articles a WHERE a.slug=v.slug AND a.status='draft'
     AND encode(sha256(convert_to(a.body,'UTF8')),'hex')=v.h)) THEN
  RAISE EXCEPTION 'A draft is missing, already published, or its body changed since review';
 END IF;
 UPDATE public.news_articles SET status='published', updated_at=CURRENT_TIMESTAMP, reviewed_at=CURRENT_TIMESTAMP
  WHERE slug IN ('singapore-ilca-open-2026-wai-zhi-tong-wins','phuket-kings-cup-2026-dinghy-final-results') AND status='draft';
 GET DIAGNOSTICS n = ROW_COUNT;
 IF n <> 2 THEN RAISE EXCEPTION 'Expected 2 rows published; got %', n; END IF;
END $pub$;
SELECT slug,status,published_at,updated_at,reviewed_at,source_url,encode(sha256(convert_to(body,'UTF8')),'hex') body_sha256 FROM public.news_articles WHERE slug IN ('singapore-ilca-open-2026-wai-zhi-tong-wins','phuket-kings-cup-2026-dinghy-final-results') ORDER BY published_at;
COMMIT;

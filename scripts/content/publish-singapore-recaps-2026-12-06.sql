-- Marcus: "Do a final fact check. If all in order, publish these three posts" — 6 December 2026.
-- Guarded update of the three reviewed drafts only, preserving their bodies and metadata.
-- Archive dates follow the latest official final sheets; actual publication is CURRENT_TIMESTAMP.
-- This is not a regatta result import. No result, sailor or other news rows are changed.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-singapore-recaps-2026-12-06')) LIMIT 1;
DO $publication$
DECLARE changed_count integer;
BEGIN
 PERFORM id FROM public.news_articles WHERE id IN ('cc89603b-1307-4dbf-8b44-d144e7f54bba'::uuid,'e231412c-e684-427e-affb-3b82e83633c7'::uuid,'5cc1133c-be38-456b-b0a7-a403609b7926'::uuid) LIMIT 3 FOR UPDATE;
 IF NOT EXISTS (SELECT 1 FROM public.news_articles WHERE id='cc89603b-1307-4dbf-8b44-d144e7f54bba'::uuid AND slug='singapore-national-sailing-championships-2026-results' AND status='draft' AND published_at IS NULL AND updated_at='2026-12-06 06:36:17.198226+00'::timestamptz AND encode(sha256(convert_to(body,'UTF8')),'hex')='f4e99ea03795e483a4d1ee1e848925a2ac53c0b5af8a69f03726fd7da02423d3' AND title='Singapore National Sailing Championships 2026: Optimist and ILCA 4 Recap' AND summary='A look back at the Optimist Gold, Optimist Silver and ILCA 4 podiums from September’s championships at the National Sailing Centre.' AND source_url='https://sailorpath.com/regattas/singapore-national-sailing-championships-2026' AND source_label='View SNSC 2026 scorecards' LIMIT 1) THEN
  RAISE EXCEPTION 'Approved draft changed or no longer unpublished: singapore-national-sailing-championships-2026-results';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM public.news_articles WHERE id='e231412c-e684-427e-affb-3b82e83633c7'::uuid AND slug='pesta-sukan-2026-regatta-results-published' AND status='draft' AND published_at IS NULL AND updated_at='2026-12-06 06:36:17.20893+00'::timestamptz AND encode(sha256(convert_to(body,'UTF8')),'hex')='72c804d7b11b5a666abc5f72a6e1b717ab7886b09c2fd8cc498a950f48cf57cc' AND title='Pesta Sukan 2026: Optimist and ILCA Results from Singapore' AND summary='A look back at the Optimist and ILCA podiums from Pesta Sukan 2026 at the National Sailing Centre, including Caleb Peck’s ILCA 4 win.' AND source_url='https://sailorpath.com/regattas/pesta-sukan-2026' AND source_label='View Pesta Sukan 2026 scorecards' LIMIT 1) THEN
  RAISE EXCEPTION 'Approved draft changed or no longer unpublished: pesta-sukan-2026-regatta-results-published';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM public.news_articles WHERE id='5cc1133c-be38-456b-b0a7-a403609b7926'::uuid AND slug='cincapura-2026-regatta-results-published' AND status='draft' AND published_at IS NULL AND updated_at='2026-12-06 06:36:17.212879+00'::timestamptz AND encode(sha256(convert_to(body,'UTF8')),'hex')='5b0f3074ea29a195cb64b80efc71a4a24f06f9c4ada3330388ca7ac977c35e31' AND title='Cincapura Regatta 2026: Optimist and ILCA Results in Review' AND summary='A look back at the Optimist and ILCA podiums from 18–19 July, with SailorPath scorecards also available for 29er and Techno 293.' AND source_url='https://sailorpath.com/regattas/cincapura-regatta-2026' AND source_label='Open Cincapura 2026 scorecards' LIMIT 1) THEN
  RAISE EXCEPTION 'Approved draft changed or no longer unpublished: cincapura-2026-regatta-results-published';
 END IF;
 UPDATE public.news_articles SET status='published', published_at=CASE slug
  WHEN 'singapore-national-sailing-championships-2026-results' THEN '2026-09-15T00:00:00+08:00'::timestamptz
  WHEN 'pesta-sukan-2026-regatta-results-published' THEN '2026-08-03T00:00:00+08:00'::timestamptz
  WHEN 'cincapura-2026-regatta-results-published' THEN '2026-07-21T00:00:00+08:00'::timestamptz
 END, updated_at=CURRENT_TIMESTAMP, reviewed_at=CURRENT_TIMESTAMP
 WHERE id IN ('cc89603b-1307-4dbf-8b44-d144e7f54bba'::uuid,'e231412c-e684-427e-affb-3b82e83633c7'::uuid,'5cc1133c-be38-456b-b0a7-a403609b7926'::uuid) AND status='draft' AND published_at IS NULL;
 GET DIAGNOSTICS changed_count = ROW_COUNT;
 IF changed_count <> 3 THEN RAISE EXCEPTION 'Expected exactly three reviewed draft updates; got %', changed_count; END IF;
END $publication$;
SELECT id,slug,status,title,published_at,updated_at,reviewed_at,source_url,source_label,encode(sha256(convert_to(body,'UTF8')),'hex') AS body_sha256 FROM public.news_articles WHERE id IN ('cc89603b-1307-4dbf-8b44-d144e7f54bba'::uuid,'e231412c-e684-427e-affb-3b82e83633c7'::uuid,'5cc1133c-be38-456b-b0a7-a403609b7926'::uuid) ORDER BY published_at DESC LIMIT 3;
COMMIT;

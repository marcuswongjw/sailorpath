-- Marcus: "draft a post for the optimist index v2, incorporating the latest changes" — 28 December 2026.
-- Updates the existing UNPUBLISHED draft (slug optimist-index-v2) only, guarded on the 22 Dec body hash.
-- Backdate moved to 2026-12-28 12:00 SGT to match the V2.3 graduation. status stays 'draft'. No result rows change.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-news-draft-optimist-index-v2')) LIMIT 1;
DO $d$ DECLARE n integer; BEGIN
 IF NOT EXISTS (SELECT 1 FROM public.news_articles WHERE slug='optimist-index-v2' AND status='draft'
   AND encode(sha256(convert_to(body,'UTF8')),'hex')='4798003684cad76ad2cac31ed372a0364314487e4bf4fcd2d0e465020e9c54e0') THEN
  RAISE EXCEPTION 'optimist-index-v2 is missing, published, or changed since 22 Dec';
 END IF;
 UPDATE public.news_articles SET title='The Optimist Index leaves Beta at V2.3', summary='The Asian and Oceania Optimist Index has graduated out of Beta at V2.3, ranking 847 sailors across 23 events.', body=$b$The SailorPath Asian and Oceania Optimist Index has graduated out of Beta. The live index is now V2.3, dated 28 December 2026. It remains an independent analytical ranking built from published Optimist results for sailors representing Asian and Oceanian national authorities, and it is not an official IODA or national federation ranking.

## Best 3 results on a convex curve

Since V2 launched on 21 December, each sailor's total has come from their best three results. Points follow a curve that rewards finishing near the top of a fleet, and the ceiling depends on the tier and depth of the event:

• World Championship: 200
• Continental championships and the Regatta of Champions: 150. The invite-only R.O.C. is scored against an effective field of 150, so a mid-fleet finish among national champions is not treated like the back of an open fleet
• Major international opens: 75 to 100, depending on fleet size and number of nations
• National championships: 50 to 70, depending on fleet size

Events with only three races score at 85%. Results count at full value for 180 days, then taper to 80% at one year. A one-off event leaves the index after 12 months, while a recognised annual series stays until the next edition has been verified.

Five rules limit what counts: at most one World Championship, two continental or invitational championships, one regional open per host country and one national championship.

## What changed since launch

Several rules have been settled since 21 December. Every event that runs a qualifying series and then splits into Gold and Silver fleets is now scored as one combined fleet, including Eastern Seaboard (135 boats), Kosmos (122), the Langkawi Youth Championship (99), and the Australian and New Zealand national championships. Ranking fleets such as SYSC and SNSC stay separate.

Two events were added to the register. The 38th Phuket King's Cup Optimist fleet is now a Grade 75 open for Thailand, after the organiser's official notice board was matched to the published results. The HKODA Open and National Championships is scored once as Hong Kong's Grade 75 open, so a Hong Kong Race Week result cannot also count for the same sailor.

The standings now show the calculation date, the latest result date and each result's recency weight. Sailors without a recorded birth year are marked as unconfirmed, and a missing sex is shown as unknown rather than assumed to be male.

## Where it stands

Twenty-three events currently count: one world championship, four Grade 150 championship fleets, ten international opens and eight national championships. The index ranks 847 sailors, calculated on 28 December, with the latest result from the Asian & Oceanian Championship in Sri Lanka on 19 December.

Jean Luc Herve (UAE) still leads on 452.24 points, ahead of Margaux Nguyen-Minh (HKG) on 441.12 and Ashlyn Tham Yan Lin (SGP) on 360.48. All three totals are slightly below their launch values, because the Worlds result from June has begun to taper.

The methodology page explains the scoring and recency clocks, with worked examples and the full points table.$b$,
  published_at='2026-12-28T12:00:00+08:00'::timestamptz, updated_at=CURRENT_TIMESTAMP,
  tags='["optimist", "asian-index", "optimist-index", "v2", "methodology", "product"]'::jsonb
  WHERE slug='optimist-index-v2' AND status='draft';
 GET DIAGNOSTICS n = ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'Expected 1 row; got %',n; END IF;
END $d$;
SELECT slug,status,title,published_at,char_length(body) chars,encode(sha256(convert_to(body,'UTF8')),'hex') h FROM public.news_articles WHERE slug='optimist-index-v2';
COMMIT;

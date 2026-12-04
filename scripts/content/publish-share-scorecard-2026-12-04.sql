-- Marcus approved this exact post, its caption-free cover and the 18 November archive date on 4 December 2026.
-- Archive date only: midnight SGT represents the selected date, not a historical publication time.
-- updated_at and reviewed_at record this transaction's actual timestamp; retain RETURNING output as the first-publication receipt.
-- Publish only this article. No regatta, sailor, account or private-workspace rows are changed.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-publish-share-scorecard-2026-12-04'));
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='a-better-way-to-share-a-sailing-result') THEN
  RAISE EXCEPTION 'Sharing article slug already exists; inspect before retrying publication';
 END IF;
END $$;
INSERT INTO public.news_articles (slug,kind,title,summary,body,author_display_name,source_url,source_label,tags,status,published_at,updated_at,reviewed_at)
VALUES ('a-better-way-to-share-a-sailing-result','product_update','A better way to share a sailing result','Send the whole fleet scorecard—not just a cropped finishing position.',$article$A result often travels through a family chat or a message to a teammate. A screenshot is quick, but it can leave out the event, fleet or scoring notes that help someone understand what they are looking at.

Sharing the public scorecard page gives everyone the same place to start. Here is a simple way to do it on SailorPath.

## Start with the right fleet

Open Results, find the event and choose the relevant fleet scorecard. Check the event dates and class before passing it along: two fleets at the same regatta can have different results.

The page keeps the event information alongside the available scores and organiser links. Where race-by-race scores and discards are shown, those details give a fuller picture than a single finishing position.

## Send the page address

Copy the scorecard’s address from your browser and paste it into your message. Add a short line naming the event and fleet so the recipient knows what the link opens.

Public results can be browsed without a SailorPath account. A family member or teammate can open the page without signing in or claiming a profile.

## Find the right sailor record

For a broader record, use the Sailors directory to search by name, sail number or club, then open the matching public profile to explore linked results.

Check the identifying details rather than relying on a name alone. Sharing a public result or profile link is separate from access to private account tools.

## Keep the source in view

Check the result’s status label and organiser references. If it says “Final status not confirmed,” do not describe it as confirmed final. SailorPath is not a live race-timing service; use the organiser’s current information for official decisions or amendments.

The next time someone asks how a regatta went, send the fleet scorecard with a little context. It is a straightforward way to start a more useful conversation about the racing.$article$,'SailorPath','https://sailorpath.com/results','Browse published scorecards','["product", "results", "scorecards", "sharing", "public-records"]'::jsonb,'published','2026-11-18 00:00:00+08'::timestamptz,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP)
RETURNING slug,status,title,published_at,updated_at,reviewed_at,source_url,source_label;
COMMIT;

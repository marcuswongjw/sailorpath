-- Marcus approved this exact post and requested removal of its visible image caption on 4 December 2026.
-- Publish only this article. No regatta, sailor, account or private-logbook rows are changed.
-- published_at is the actual insertion timestamp; 3 December is the feature release date in the body.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-publish-private-logbook-2026-12-04'));
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug='your-next-sail-starts-with-the-last-one') THEN
  RAISE EXCEPTION 'Logbook article slug already exists; inspect before retrying publication';
 END IF;
END $$;
INSERT INTO public.news_articles (slug,kind,title,summary,body,author_display_name,source_url,source_label,tags,status,published_at,updated_at,reviewed_at)
VALUES ('your-next-sail-starts-with-the-last-one','product_update','Your next sail starts with the last one','A private sailing logbook for training, racing and time on the water.','A good session leaves you with something worth remembering: a start that clicked, a change that helped, or one thing to try next time. Now you can keep those moments in your own private logbook on SailorPath.

Introduced on 3 December 2026, Log a sail gives you a simple place to reflect after training, racing or an afternoon on the water. Sign in, choose your session type and write what happened. A sentence is enough. Add a next step with “Next time I will…” when you have one.

You don’t need to claim a sailor profile, register equipment or have an official result to get started. The logbook belongs to your account, whether you’re building a training habit, returning to sailing or working towards your next regatta.

## Keep it simple—or add context

Start with your sailing date, session type and reflection. Add duration, boat or class, location, conditions and focus areas when they help tell the story. There’s also room for what went well and what you want to improve.

For racing, you can record a remembered finish as a private, self-reported note. It isn’t an official result and never changes public rankings. Official-result linking is not available in this release.

## Pick up where you left off

Save an online draft if your reflection isn’t finished. Drafts stay separate from saved sessions and your sailing-time summary. When you’re ready, save the entry to your logbook, then revisit, edit or delete it later.

Your notes stay separate from public results, rankings and follower updates. You can export your private logbook as JSON, including drafts, to keep a copy somewhere you trust. If you choose to keep a draft on your device, use a trusted device: browser storage is not encrypted, and a device copy is not an online save.

One reflection. One next step. Something to build on next time.

Open your private logbook using the link below.','SailorPath','https://sailorpath.com/logbook','Open your private logbook','["product", "logbook", "private-notes", "training", "release-2026-12-03"]'::jsonb,'published',CURRENT_TIMESTAMP,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP)
RETURNING slug,status,title,published_at,updated_at,source_url,source_label;
COMMIT;

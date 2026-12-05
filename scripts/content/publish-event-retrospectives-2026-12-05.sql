-- Marcus approved publication of all three prepared event posts on 5 December 2026.
-- Archive dates are the prepared date-only editorial choices, represented as midnight SGT.
-- updated_at/reviewed_at and retained RETURNING output record the actual transaction time.
-- Insert these three news rows only. No result imports, other articles, accounts or private data change.
BEGIN;
SELECT pg_advisory_xact_lock(hashtext('sailorpath-publish-event-retrospectives-2026-12-05')) LIMIT 1;
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM public.news_articles WHERE slug IN ('all-japan-optimist-2026-hayama-championship-scorecard','queensland-optimist-2026-three-fleets-from-bowen','sail-melbourne-2026-explore-class-scorecards') LIMIT 1) THEN
  RAISE EXCEPTION 'An approved event article slug already exists; inspect before retrying publication';
 END IF;
END $$;
INSERT INTO public.news_articles (slug,kind,title,summary,body,author_display_name,source_url,source_label,related_class,related_region,tags,status,published_at,updated_at,reviewed_at)
VALUES ('all-japan-optimist-2026-hayama-championship-scorecard','result_report','All Japan Optimist 2026: the Hayama championship scorecard','Revisit the Hayama championship through its dedicated Optimist scorecard and organiser-source link.',$hayama$The 58th All Japan Optimist Class Sailing Championship took place at Hayama Port, Kanagawa, from 20 to 23 November 2026. The Japan Optimist Dinghy Association was the organising authority, with Hayama Sailing Association managing the regatta.

The published programme reserved the opening day for registration, measurement and opening events, with racing scheduled for the following three days. The official website also highlighted the Hayama Clean Program, placing environmental care alongside the championship’s sailing programme.

### Revisit the Hayama scorecard

SailorPath now has a dedicated Optimist scorecard for the championship. For sailors, families and coaches returning to the event, it offers a direct way to find an entry and read its race-by-race record, rather than relying on a short event summary.

The Optimist scorecard currently carries SailorPath’s Final label. Readers can also follow the organiser-source link on the scorecard when they want to check the underlying championship record.

Start with the sailor you want to follow, then read across the race columns and the published totals. Keeping the complete scorecard in view makes the record more useful than a finishing place alone.

Whether you sailed at Hayama or are following from home, the championship now has a specific event record to return to on SailorPath.$hayama$,'SailorPath','https://sailorpath.com/regattas/58th-all-japan-optimist-sailing-championship-2026/results/optimist','Open the Hayama Optimist scorecard','Optimist','Asia','["japan", "hayama", "optimist", "championship", "scorecards"]'::jsonb,'published','2026-11-23T00:00:00+08:00'::timestamptz,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP),
('queensland-optimist-2026-three-fleets-from-bowen','result_report','Queensland Optimist 2026: three fleets from Bowen','Explore the separate Open, Intermediate and Green scorecards from Bowen, with final-status caveats kept in view.',$queensland$The Queensland Optimist State Championships brought the event to Bowen on 28–29 November 2026. Port Denison Sailing Club was the organising authority, working in conjunction with the Queensland International Optimist Dinghy Association.

The event was organised around Open, Intermediate and Green fleets. Its notice of race described Green as an opportunity for younger or less experienced sailors, with a separate course planned for that fleet. These are distinct fleet records, not a single combined championship table.

### Choose your fleet

SailorPath’s Queensland event page links to separate Optimist Open, Intermediate and Green scorecards. Start with the fleet you want to follow, then find the sailor or entry you are looking for within that card.

At the time of this review, all three SailorPath fleet pages display Final status not confirmed. The scorecards are available to browse, but they should not be described as confirmed final results. Check the organiser source linked from the relevant card when you need the official record.

### A state event beyond the scorecards

Before the regatta, QIODA asked the sailing community for help finding Optimist hulls and arranging boat transport to Bowen. That request gives a glimpse of the practical work behind bringing sailors and boats together for a state championship.

For families following the event, the three-fleet view keeps the next step simple: choose the right fleet, open its scorecard and keep that context when reading or sharing the record.$queensland$,'SailorPath','https://sailorpath.com/regattas/qioda-queensland-optimist-state-championships-2026','Explore the Queensland event and choose a fleet','Optimist','Oceania','["australia", "queensland", "bowen", "optimist", "scorecards"]'::jsonb,'published','2026-11-29T00:00:00+08:00'::timestamptz,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP),
('sail-melbourne-2026-explore-class-scorecards','result_report','Sail Melbourne 2026: explore the class scorecards','Find the available ILCA, 420, iQFOiL and Optimist scorecard views from Sail Melbourne, one class or fleet at a time.',$sail_melbourne$Sail Melbourne 2026 ran from 26 to 29 November on Port Phillip Bay, hosted by Royal Brighton Yacht Club on behalf of Australian Sailing. The regatta brought several classes together, and its record is best explored one class or fleet at a time.

In its post-event recap, RBYC described conditions ranging from pleasant sailing to winds too light to race in, with a blustery weekend. The club also recognised volunteers from across Port Phillip and race-management teams sharing their experience. That is the host’s account of the event as a whole, rather than a description of every class’s racing.

### Find the class you follow

SailorPath’s event page currently links scorecard views for ILCA 4, ILCA 6 and ILCA 7, alongside 420 and iQFOiL. Optimist Open and Optimist Intermediate have their own views too.

Choose the class or fleet you are following before opening its table. Keeping those records separate matters: an Optimist fleet, a two-person dinghy class and a sailboard view do not form one combined regatta classification.

### Check the status alongside the scores

The linked SailorPath fleet pages currently display Final status not confirmed. They are available scorecard views, not a claim that every fleet’s final status has been independently settled. Check the relevant organiser source before treating a table as final.

The overall regatta dates also do not establish that every class raced on all four days. Use the class-specific information when looking back at a particular fleet’s programme.

For sailors and supporters revisiting the event, the Sail Melbourne page is a starting point: choose your class, find the entry you want to follow and read its record in context.$sail_melbourne$,'SailorPath','https://sailorpath.com/regattas/sail-melbourne-2026','Browse Sail Melbourne’s class scorecards',NULL,'Oceania','["australia", "melbourne", "ilca", "420", "iqfoil", "optimist", "scorecards"]'::jsonb,'published','2026-12-01T00:00:00+08:00'::timestamptz,CURRENT_TIMESTAMP,CURRENT_TIMESTAMP)
RETURNING slug,status,title,published_at,updated_at,reviewed_at,source_url,source_label;
COMMIT;

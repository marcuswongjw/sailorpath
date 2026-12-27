-- Daily Audit Remediation — 2026-12-26 (User Approved)
-- Scope:
--   1. Delete 48 emptied 23 Dec duplicate sailor rows queued in
--      scripts/audits/2026-12-23-pending-deletes.sql
--   2. Fill CSC Optimist Championship 2027 Silver and Gold metadata from
--      visually inspected Notices of Race. Keep Gold dates at 23–24 January 2027
--      despite the NoR schedule table listing January 25.
--   3. Re-mark 7 waiting/error result_import_monitors as reviewed after
--      confirming published sheets and live sources are unchanged.
-- Excluded per user instruction:
--   - Blank-name AUS1613 (9865df43-d2dc-528f-8886-d846a9a62ea0)
--   - RSYC 2026 Gold/Silver knockout race-score backfill

BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '120s';

-- 1. Delete 48 emptied duplicate sailor rows
DO $$
DECLARE
  v_ids uuid[] := ARRAY[
    '0343273a-b873-5e58-a41d-2d7739fb3aa4'::uuid,
    '9f64682a-284d-59c2-954f-330df05f7b76'::uuid,
    'e85bfda6-c836-511f-8c3c-7f7040e16fd3'::uuid,
    '52b62e63-6d62-5103-a565-3be43a89cfc9'::uuid,
    'd8106019-45d7-55cd-9f4a-ee8b9ca80b97'::uuid,
    'fa3dd3d5-37eb-5ed7-84e8-b090272363ec'::uuid,
    '3b8d0f65-324c-5563-943b-6688a6e8f354'::uuid,
    '0ef27aa4-ccb1-5c8f-a3eb-46afbd91d35a'::uuid,
    'ac36fc85-2985-52f2-9e88-f5811043014f'::uuid,
    'faf9be88-4e29-5aca-8556-40067531a81d'::uuid,
    '765aaa39-f5b4-58a5-ae68-9a7824d79ad3'::uuid,
    'c21b6c56-1b6c-56f7-bd80-6d92ea4ac162'::uuid,
    '1fa436cc-5c4e-541f-8af3-43f74040fde6'::uuid,
    '3443bd64-c144-57e5-a8ad-5c2dc1cbd20f'::uuid,
    '61af5441-4115-5316-ad43-831b3fddecbb'::uuid,
    '2a28852f-c539-5299-9e11-fa8f6d7b98b6'::uuid,
    'd279a7e3-c5bf-554c-bc71-a0231cc66a0f'::uuid,
    'e65d87c1-52de-5f43-b9de-8b64b012e7bc'::uuid,
    'c4af33d8-28fd-5e4c-b92e-488faf89cf6b'::uuid,
    'f1d3fa14-25c7-5b28-80c3-c7a7823d18e7'::uuid,
    'dcd50a3d-bbf9-57ba-90dd-97f915c15494'::uuid,
    '2ca91328-698e-5cf5-8e75-fa3df26f0c09'::uuid,
    '7775700d-0e0e-52b9-85bb-2000eb41e62b'::uuid,
    '46f184e6-9a5c-5636-a990-7154297e8a5a'::uuid,
    '5a7e81a2-9075-5847-81ef-c39d666bad63'::uuid,
    '218f8f20-9567-5a36-9ed4-d98d9fec283c'::uuid,
    '091c591a-51ed-53a1-8e5b-90099e8a1e02'::uuid,
    '20bdc4cc-9e5f-51a1-9f3a-3dc9c0dce04b'::uuid,
    '33c5c4e1-6f37-5709-8303-e21cb2cf07f0'::uuid,
    'b808ad4b-b842-5fbb-b900-b99ec28746e5'::uuid,
    'a4c2dc35-30b6-5480-aa0d-708ec6bc019c'::uuid,
    '101ec32d-e1bd-586b-b456-4892ab806fdb'::uuid,
    'b2932cf9-5b13-5517-a075-bafe762efd09'::uuid,
    'd063868c-657b-5605-8035-709e9c5b8b5a'::uuid,
    '6a74bc99-af89-58d5-a6a7-9b6dbf905c6d'::uuid,
    '7dca1393-10bd-5509-b476-1269429e64fe'::uuid,
    '648ba3ee-9065-5b52-b8ef-e16eec0bb2eb'::uuid,
    '7f06e26e-d447-51fd-b4ae-badab62b9d70'::uuid,
    'c3e4c759-da1d-5410-b301-62cb11c5212f'::uuid,
    '925b7bd8-9787-5ec6-8812-f04412761bc9'::uuid,
    '9e5e5674-974c-5d70-800f-3dc038ab7497'::uuid,
    '433ea03a-e448-573f-b081-caad69df453e'::uuid,
    '38e57cd0-b399-54d6-a9e6-49e679772dba'::uuid,
    '7d8237b2-4b1a-510f-b46b-f65940e83b1a'::uuid,
    '3dc33ec4-a394-5403-9b0f-3a5e5c406ffd'::uuid,
    '20f1fa47-bd3a-5e78-85d7-f1b495bef74d'::uuid,
    '410d2374-4d23-5fd7-b8a3-800093d8df2e'::uuid,
    '916ee511-3753-58c8-8c28-317a04fbb068'::uuid
  ];
  v_present integer;
  v_blocked integer;
  v_deleted integer;
BEGIN
  SELECT count(*) INTO v_present FROM public.sailors WHERE id = ANY (v_ids);
  IF v_present <> 48 THEN
    RAISE EXCEPTION 'Expected 48 pending-delete sailors, found %', v_present;
  END IF;

  SELECT count(*) INTO v_blocked
  FROM public.sailors s
  WHERE s.id = ANY (v_ids)
    AND (
      s.parent_id IS NOT NULL
      OR EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.regatta_result_participants p WHERE p.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.sailor_claims sc WHERE sc.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.sailor_aliases a WHERE a.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.race_observations o WHERE o.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.equipment_logs e WHERE e.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.equipment_items e WHERE e.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.equipment_usages e WHERE e.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.parent_notes n WHERE n.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.coach_squad_members c WHERE c.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.coach_sailor_notes c WHERE c.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.coach_followed_sailors c WHERE c.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.coach_development_records c WHERE c.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.coach_action_reviews c WHERE c.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.followed_sailors f WHERE f.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.asian_optimist_index_sailors i WHERE i.sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.asian_optimist_index_duplicate_reviews i WHERE i.candidate_sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.news_articles n WHERE n.related_sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.private_logbooks l WHERE l.connected_sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.sailing_session_result_links l WHERE l.linked_sailor_id = s.id)
      OR EXISTS (SELECT 1 FROM public.admin_pathway_plans p WHERE p.sailor_id = s.id)
    );
  IF v_blocked <> 0 THEN
    RAISE EXCEPTION 'Pending-delete sailors still have dependent rows: %', v_blocked;
  END IF;

  DELETE FROM public.sailor_aliases WHERE sailor_id = ANY (v_ids);
  DELETE FROM public.sailors WHERE id = ANY (v_ids);
  GET DIAGNOSTICS v_deleted = ROW_COUNT;
  IF v_deleted <> 48 THEN
    RAISE EXCEPTION 'Expected to delete 48 sailors, deleted %', v_deleted;
  END IF;
END $$;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.pending_delete',
       'system',
       NULL,
       '2026-12-23 pending deletes',
       'Deleted 48 emptied duplicate sailor rows queued on 23 Dec after confirming 0 results, participants, claims, parent links, and other sailor references.',
       jsonb_build_object('deleted', 48, 'queue', 'scripts/audits/2026-12-23-pending-deletes.sql'),
       'daily_audit_20261226',
       now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.pending_delete'
    AND source = 'daily_audit_20261226'
);

-- 2. CSC Optimist Championship 2027 metadata from visually inspected NoRs
UPDATE public.regatta_events
SET nor_url = 'https://cdn.revolutionise.com.au/events/corxsze84yqijwjs.pdf',
    registration_url = 'https://www.csc.org.sg/csc-optimist-championship-silver-fleet-entry-form/',
    schedule_summary = '16–17 January 2027 at Changi Sailing Club, Loyang Basin. Competitor briefing 0930h on 16 January; first warning signal 1200h on both days; prize giving 1730h on 17 January. Seven races scheduled (3 per day, maximum 4). No warning signal after 1600h on the last day. Source: CSC Optimist Championships Silver Fleet Notice of Race.',
    key_deadlines = 'Entry closing: 4 January 2027, 1700h. Early-bird entry fee ended 16 December 2026, 2359h (CSC members $81.75 / non-members $103.55 incl. GST). Standard fee from 17 December 2026: CSC members $103.55 / non-members $125.35 incl. GST. Sailing instructions available after 4 January 2027. Online registration: https://www.csc.org.sg/csc-optimist-championship-silver-fleet-entry-form/. Source: CSC Optimist Championships Silver Fleet Notice of Race.',
    scoring_rules = 'At least 1 race is required to constitute a regatta. When fewer than 5 races have been completed, a boat''s series score is the total of her race scores. When 5 or more races have been completed, a boat''s series score is the total excluding her worst excludable score. Source: CSC Optimist Championships Silver Fleet Notice of Race Section 10.',
    updated_at = now()
WHERE id = '31bc7a48-248e-43c4-ad67-45cd51663021'::uuid
  AND start_date = '2027-01-16'
  AND end_date = '2027-01-17';

UPDATE public.regatta_events
SET nor_url = 'https://cdn.revolutionise.com.au/events/vlgmqp7iir8wapkg.pdf',
    registration_url = 'https://www.csc.org.sg/csc-optimist-championships-entry-form-gold-fleet/',
    schedule_summary = '23–24 January 2027 at Changi Sailing Club, Check Jawa. Competitor briefing 0930h on 23 January; first warning signal 1200h on both racing days; prize presentation 1800h. Seven races scheduled (3 per day, maximum 4). No warning signal after 1600h on the last day. The Notice of Race title, Changi Sailing Club, Singapore Sailing Federation, and SailorPath dates are 23–24 January 2027; the NoR schedule table lists January 25 for day 2, so dates stay 23–24 until CSC confirms. Gold Fleet ranking event and official 2027 SSF Optimist selection event (15th Bodrum International Optimist Regatta / Europe Training Camp, IODA Worlds Part A, IODA Europeans, and ROC Kosmos 2027). Source: CSC Optimist Championships Gold Fleet Notice of Race.',
    key_deadlines = 'Entry closing: 4 January 2027, 1700h. Early-bird entry fee ended 16 December 2026, 2359h (CSC members $81.75 / non-members $103.55 incl. GST). Standard fee from 17 December 2026: CSC members $103.55 / non-members $125.35 incl. GST. Sailing instructions available after 8 January 2027. Online registration: https://www.csc.org.sg/csc-optimist-championships-entry-form-gold-fleet/. Source: CSC Optimist Championships Gold Fleet Notice of Race.',
    scoring_rules = 'At least 2 races are required to constitute a series. When fewer than 5 races have been completed, a boat''s series score is the total of her race scores. When 5 or more races have been completed, a boat''s series score is the total excluding her worst score. Source: CSC Optimist Championships Gold Fleet Notice of Race Section 10.',
    updated_at = now()
WHERE id = '8f029c9e-deb8-4d6b-9ff6-1dfc14d58527'::uuid
  AND start_date = '2027-01-23'
  AND end_date = '2027-01-24';

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'regatta_event.metadata_update',
       'regatta_event',
       '31bc7a48-248e-43c4-ad67-45cd51663021'::uuid,
       'CSC Optimist Championship 2027 (Silver Fleet)',
       'Filled nor_url, registration_url, schedule_summary, key_deadlines, and scoring_rules from the visually inspected Silver Fleet Notice of Race. Dates kept at 16–17 January 2027.',
       jsonb_build_object(
         'nor_url', 'https://cdn.revolutionise.com.au/events/corxsze84yqijwjs.pdf',
         'ssf_url', 'https://www.sailing.org.sg/events/368830',
         'registration_url', 'https://www.csc.org.sg/csc-optimist-championship-silver-fleet-entry-form/'
       ),
       'daily_audit_20261226',
       now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'regatta_event.metadata_update'
    AND entity_id = '31bc7a48-248e-43c4-ad67-45cd51663021'::uuid
    AND source = 'daily_audit_20261226'
);

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'regatta_event.metadata_update',
       'regatta_event',
       '8f029c9e-deb8-4d6b-9ff6-1dfc14d58527'::uuid,
       'CSC Optimist Championship 2027 (Gold Fleet)',
       'Filled nor_url, registration_url, schedule_summary, key_deadlines, and scoring_rules from the visually inspected Gold Fleet Notice of Race. Dates kept at 23–24 January 2027 despite the NoR schedule table listing January 25.',
       jsonb_build_object(
         'nor_url', 'https://cdn.revolutionise.com.au/events/vlgmqp7iir8wapkg.pdf',
         'ssf_url', 'https://www.sailing.org.sg/events/368833',
         'registration_url', 'https://www.csc.org.sg/csc-optimist-championships-entry-form-gold-fleet/',
         'dates_kept', '2027-01-23 to 2027-01-24',
         'nor_schedule_table_day2', 'January 25'
       ),
       'daily_audit_20261226',
       now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'regatta_event.metadata_update'
    AND entity_id = '8f029c9e-deb8-4d6b-9ff6-1dfc14d58527'::uuid
    AND source = 'daily_audit_20261226'
);

-- 3. Re-mark verified result_import_monitors as reviewed
UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Confirmed live Result-All-Class-Final.pdf (Last-Modified: Tue, 22 Dec 2026 03:47:03 GMT, sha256 859bd2af3e369493e7ce6c37a73def0348e511d9f11e95397363323086549b7c) unchanged. Visually inspected all 7 pages: ILCA 4 Boys 46, ILCA 4 Girls 29, ILCA 6 Men 27, ILCA 6 Women 19, ILCA 7 Men 21. PDF header still reads provisional as of 10:22 on 21 December 2026.'
    )
WHERE event_id = '47a32d18-91c6-5ec2-9e90-c0812cf64a73'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Confirmed RRS 13749/event still lists documents/217030 as the latest results document (2026-11-23). PDF Last-Modified: Mon, 23 Nov 2026 14:15:17 GMT, sha256 a12617d6d962849740124834a96bd12f77e4522236c15ccb4c3744a905ff2f52. Visually inspected the 1-page final table: 90 boats, 4 races, last updated 2026/11/23 17:14.'
    )
WHERE event_id = 'b64dc3db-0caa-4555-8ec2-1f216344cb88'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Monitor HTTP 403 caused by bot User-Agent filter on results.rqys.com.au. Verified HTTP 200 with browser User-Agent: Sailwave HTML sheets alpha–echo Last-Modified 18 Dec 2026 unchanged. Published fleet sizes match live captions: 29er 9, ILCA 4 22, ILCA 6 26, ILCA 7 7, Optimist Intermediate 14, Optimist Open 14, Techno 293 2, Optimist Green 11, Wingfoil 15, iQFOiL Open Men 10, Open Women 2, U17 Max 3, U19 Men 6, U19 Women 2.'
    )
WHERE event_id = '81a75209-7714-4f88-b5a2-51e0b5565f93'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'X-15 Class event page still has no results PDF. Japan WingFoil Association posted a 26 Dec 2026 recap with photos and no result tables or PDF. Six published sheets remain unchanged (Junior 7, Senior Men Gold 10, Senior Men Silver 15, Senior Women 5, U17 7, U19 4). Official import source remains the user-supplied Sailwave PDF stamped 20 Dec 2026 14:11.'
    )
WHERE event_id = '98274317-25c7-4ad3-a217-2406b4a48790'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Sportspage HTML still Last-Modified 18 Nov 2026. Open Fleet 23 entries and Intermediate Fleet 19 entries unchanged; pages still labelled provisional after 10 races.'
    )
WHERE event_id = 'f30715c5-c80c-433a-a6e2-6f7b61e5ed2b'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Sportspage ICR HTML still Last-Modified 6 Dec 2026. Six published sheets unchanged: 29er 9, ILCA 4 18, ILCA 6 6, Optimist Open 32, Optimist Intermediate 14, Windfoil 5. Pages still labelled provisional.'
    )
WHERE event_id = 'b723f9c3-b6c8-416e-a0d2-73717fae9748'::uuid;

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'errors', '[]'::jsonb,
      'note', 'Official madmin CSV still Status: final, Last updated: 2026-12-20T16:45:27.594880. Fleet counts unchanged: Beginners 16, Optimist Senior/Cadet 155, ILCA 4 57, ILCA 6 68, ILCA 7 26 (322 total). No separate official PDF published.'
    )
WHERE event_id = 'fd1d1655-5567-500d-b5e7-32996ab220b4'::uuid;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'daily_audit.remediation',
       'system',
       NULL,
       'Daily Audit 2026-12-26',
       'Deleted 48 emptied 23 Dec duplicate sailor rows, filled CSC Optimist 2027 Silver and Gold metadata from inspected Notices of Race (Gold dates kept at 23–24 January 2027), and marked 7 waiting/error monitors reviewed after confirming published sheets were unchanged.',
       jsonb_build_object(
         'sailors_deleted', 48,
         'events_updated', 2,
         'monitors_reviewed', 7
       ),
       'daily_audit_20261226',
       now()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'daily_audit.remediation'
    AND source = 'daily_audit_20261226'
);

COMMIT;

-- Daily audit 2026-12-08 (Approved Items 1-3):
--   1. Mark result_import_monitors reviewed for 49th SG ILCA Open, QIODA 2026, RFBYC ICR 2026, 58th All Japan Optimist, Sail Melbourne 2026
--   2. Apply 23 verified demographic enrichments (12 gender, 11 nationality) from official regatta_results
--   3. Consolidate 100 verified duplicate sailor pairs (preserving claimed & keep_separate canonical IDs),
--      register 5 new keep_separate pairs, and prune 19 zero-result duplicate rows from 2026-12-07

BEGIN;

-- ============================================================================
-- 1. Result Import Monitor Reviews
-- ============================================================================

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'No new documents on RRS 16122/event since 2026-12-07 import (ILCA 4: 42x6, ILCA 6: 13x7).'
    )
WHERE event_id = '3a470db7-6397-4178-a69a-0055d168e032'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Verified all 5 PDFs on pdscbowen.org.au/events are NOR/SI/NTC; all 3 QIODA sheets already published.'
    )
WHERE event_id = 'd6ca9788-e07e-4c68-8884-399c19a8e117'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'note', 'Sportspage & RFBYC notice board unchanged; all 6 supported ICR 2026 sheets imported and published 2026-12-07.'
    )
WHERE event_id = 'b723f9c3-b6c8-416e-a0d2-73717fae9748'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'verified',
      'reviewedAt', now()::text,
      'note', 'Final results PDF (documents/217030, 90x4) already imported and verified; no newer documents on RRS 13749/event.'
    )
WHERE event_id = 'b64dc3db-0caa-4555-8ec2-1f216344cb88'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

UPDATE public.result_import_monitors
SET report = COALESCE(report, '{}'::jsonb) || jsonb_build_object(
      'status', 'reviewed',
      'pdfCorroboration', 'not_found_in_checked_pages',
      'reviewedAt', now()::text,
      'note', 'All 9 Sail Melbourne 2026 sheets published; 29er (ID=82331.6) confirmed empty stub.'
    )
WHERE event_id = 'eb59a6be-7bba-4623-857d-7f81a66f7075'::uuid
  AND COALESCE(report->>'status', '') <> 'reviewed';

-- ============================================================================
-- 2. Verified Sailor Demographic Enrichments (12 gender, 11 nationality)
-- ============================================================================

UPDATE public.sailors SET gender = 'F', updated_at = now()
WHERE id IN (
  'fd90fe6e-5071-5e32-90c3-a15e20de2d58'::uuid, -- Bingjinrong Song
  '8d01c0ff-f163-55fe-b538-2d5ece68fa04'::uuid, -- Norah Bonjean
  'eaac9fd4-025a-58ef-872f-ecffb8bc4953'::uuid, -- Sophie Prior
  '81f07d35-7187-5d92-a817-e8ea2fa767e2'::uuid, -- Stephanie Johnson
  'fc0907cf-6040-514b-92f3-b9bfaff2728b'::uuid  -- Victoria Chernoff
) AND gender IS NULL;

UPDATE public.sailors SET gender = 'M', updated_at = now()
WHERE id IN (
  '2763312e-4580-50b0-9dbc-d644916f8d75'::uuid, -- Aaveer Patil-Chaudhari
  '649ed262-0ae9-5464-ba52-fe8007c641a3'::uuid, -- Emmanuel Gioutlou
  '40dc6cb6-3a95-54ca-8f3e-511f869e45a9'::uuid, -- Henry WALKER
  '4a7772d3-f623-514a-b534-44ffee6e7698'::uuid, -- Jules DE PALMAS
  '5937f561-9c88-4279-b811-a91787ef6835'::uuid, -- Levy Wiedmann
  'db21fa45-b99f-5c59-80d6-53f20d41a6e5'::uuid, -- Paul GODEAU
  'a24f538d-5b4f-4446-bf0c-0731c4c67d80'::uuid  -- Renzo Sanchez
) AND gender IS NULL;

UPDATE public.sailors AS s
SET nationality = v.nat, updated_at = now()
FROM (VALUES
  ('19ab08c4-4713-5a2e-9923-5d8e587a691c'::uuid, 'ITA'), -- Andrea Tramontano
  ('76f735b7-d2fa-5643-ba0b-8ad12115972e'::uuid, 'ITA'), -- Cristian Castellan
  ('796052b6-a021-5806-af78-1ec718b5f153'::uuid, 'SUI'), -- Edward Hirsch
  ('48606a93-f6da-5886-8c35-f9281e8f07aa'::uuid, 'DEN'), -- Freja Vintergaard
  ('fb5142df-65d8-5911-83ce-a1e393d4703e'::uuid, 'ITA'), -- Jesper Karlsen
  ('d2952b2a-9069-5339-88f2-90363bc5323b'::uuid, 'GER'), -- Jonny Seekamp
  ('c8a652c3-6fc6-5a86-ab44-d0abe1f97d35'::uuid, 'FRA'), -- Justine Barbarin
  ('557bb5a4-68cd-5371-aa5f-f90e7d072524'::uuid, 'ESP'), -- Mateo Carbonell
  ('bd36a2c1-e902-568e-a372-359e665da23c'::uuid, 'FRA'), -- Mathias Krauss
  ('55708c04-064d-5d08-aac3-a6a6708bc703'::uuid, 'CYP'), -- Michaella Georgiou
  ('ad66ed47-fa99-500f-808d-61219a50536d'::uuid, 'UKR')  -- Olha Lubianska
) AS v(id, nat)
WHERE s.id = v.id AND s.nationality IS NULL;

-- ============================================================================
-- 3. Verified Duplicate Sailor Merges (100 pairs)
-- ============================================================================

DO $$
DECLARE
  v_pair record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_pair IN
    SELECT * FROM (VALUES
      -- Claimed profile collision
      ('cfcff65e-42a7-47fb-aab2-5f37e49e6939'::uuid, 'fad31990-f21e-4cc5-948c-0708b8e6a4eb'::uuid, 'ZI NING KATE YEH', 'Kate Yeh Zi Ning', 'Same SGP athlete (sail 797, Changi Sailing Club); merged into claimed profile.'),
      -- Keep-separate target preservation
      ('39ef30f5-4dbc-43f1-b9cc-07488f3915fb'::uuid, '3a2198bc-fe35-49c3-a5ba-2a32a35c81c6'::uuid, 'MUHAMMAD BIN SYAHRIZAN', 'Muhammad Yaasin Bin Syahrizan', 'Same MAS athlete (MSA/MSN, sail MAS 89); preserves keep_separate with Muhammad Yusri Bin Syahrizan.'),
      ('e0a85d27-722c-4061-a280-09f0615fb7e9'::uuid, '3a2198bc-fe35-49c3-a5ba-2a32a35c81c6'::uuid, 'MUHAMMAD YASSIN BIN SYAHRIZAN', 'Muhammad Yaasin Bin Syahrizan', 'Same MAS athlete (MSA/MSN, sail MAS 89); preserves keep_separate with Muhammad Yusri Bin Syahrizan.'),
      ('986dca1a-b2d8-44eb-9ba8-c6a35d8986a8'::uuid, 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid, 'MUHAMMAD ISKANDAR ZULQARNAIN BIN DANIEL TAY A', 'Muhammad Iskandar Zulqarnain Bin Daniel Tay Abdullah', 'Truncated name variant (MAS 9022, KSA); preserves keep_separate with Abdullah Mohamed.'),
      ('2fc71267-a08c-4509-bb6d-d1d174cfb7c8'::uuid, '07bf0465-389d-5487-b6f7-b248a3cb859b'::uuid, 'Aran Klangmueng', 'Aran Klangmueang', 'Spelling variant (THA, YRAT); preserves keep_separate with Aranya Klangmueang.'),
      -- SGP / HKG / AUS / NZL / IND
      ('4560be3d-ec6a-4268-9044-a6770e73fdb3'::uuid, '122e6875-e9e7-4ea3-9989-8049f67f373e'::uuid, 'RACHEL LIM QIAN HUI LIM', 'Rachel Lim Qian Hui', 'Same SGP athlete (sail 3197, SAFYC).'),
      ('e0adfc67-efb5-4adc-b5bf-2b99931f2c6a'::uuid, '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid, 'Jing Chen Nicole Wong', 'Nicole Wong Jing Chen', 'Same SGP athlete (sail 3006, SAFYC).'),
      ('46d0722a-8c63-441c-8c99-8172651442d3'::uuid, '266451eb-c8e3-4485-9e81-bcf4cff922d9'::uuid, 'JULIEN', 'Julien Christian Petracco', 'Same SGP athlete (sail 3102, SAFYC).'),
      ('a4028a9d-2a82-4223-a338-668f48176d4b'::uuid, '243d158e-38d3-4b9c-8a92-edf468d0719b'::uuid, 'KAELYN SOH', 'Kaelyn Dayna Soh Zhi Yi', 'Same SGP athlete (sail 3113, SAFYC).'),
      ('0cb902d3-f723-4ae7-a49b-8293a1927540'::uuid, '590ce5d7-150a-4a35-8c4b-4516e2284ebc'::uuid, 'YI JIE LUKE LOH', 'Loh Yi Jie Luke', 'Same SGP athlete (sail 3322, SAFYC).'),
      ('02651302-6245-48bc-8294-48f393bb4cdf'::uuid, '10551e9d-b8dc-5c75-a372-f5cdcaf7f6ba'::uuid, 'Hoi Kiu Matthias Leung', 'Matthias Leung', 'Same HKG athlete (HHYC, source_name match in HKODA 2026).'),
      ('0bd9df78-3631-57c8-a9c6-d50e87c8cbf0'::uuid, '665872a8-f55e-4ba8-83f0-777e0c983a95'::uuid, 'Tsz FungWong', 'Tsz Fung Wong', 'Spacing variant (HKG 922).'),
      ('df1e556a-78ad-479d-a0ae-b5be1816d991'::uuid, '2763312e-4580-50b0-9dbc-d644916f8d75'::uuid, 'AAVEER PATIL CHAUDHARI', 'Aaveer Patil-Chaudhari', 'Same AUS athlete (Optimist AUS 1666 -> 420 54351).'),
      ('6f018639-08e1-4a2f-ac7e-3a45e7963cda'::uuid, 'a0364f92-dc90-5d0c-b4db-8fc31981c619'::uuid, 'Marin Christodoulou-Le Gac', 'Marin Christodoulou Le Gac', 'Hyphen variant (AUS, sail 1753 -> 1600, HHSC).'),
      ('03f04457-a858-540e-9478-35339fc99427'::uuid, '89745788-1227-515c-8c63-538568b3386c'::uuid, 'Tahn Griffiths', 'Tahn Griffith', 'Same AUS 29er athlete (SoPYC).'),
      ('ed974195-aafd-4991-995e-e9d1716c9bc1'::uuid, '078bc565-17ae-461c-a08d-1330f11517a8'::uuid, 'SAM DARBYSHIRE', 'Samuel Darbyshire', 'Same AUS athlete (AUS 1620, RQYS).'),
      ('178826d6-722e-4ea9-9c17-d3157412797e'::uuid, 'e2a4b0c4-c2cc-4a03-b198-6378b590fc0b'::uuid, 'Seb Cheng', 'Sebastian Cheng', 'Same AUS athlete (AUS 1491).'),
      ('989348bf-f191-48f2-ac6a-2cee5cec4746'::uuid, '6ba51448-8af3-4777-b5bc-e866ac8d7541'::uuid, 'Raphael Mclaughlan', 'Raphael McLachlan', 'Spelling variant (AUS 1772).'),
      ('54993c8c-28c9-596d-bcaf-21b07fa8e9b3'::uuid, 'ecc6c914-13eb-4e2a-994c-4a2a5eee9b46'::uuid, 'Zac Loader', 'Zachary Loader', 'Same NZL athlete (NZL 4800, Napier SC).'),
      ('bfe252c4-ea08-4358-b64a-5e2261ba4954'::uuid, 'c6719190-4ee8-4073-930b-befc06896ed8'::uuid, 'Zac Tan', 'Zachary Tan', 'Same NZL athlete (NZL 4627, Kohimarama YC).'),
      ('28a393d4-3e65-577a-ba93-8faf6448b79d'::uuid, '47163775-f00d-43bc-92c1-caa7cee92b29'::uuid, 'Tom Hall', 'Thomas Hall', 'Same NZL athlete (NZL 4684, Murrays Bay SC).'),
      ('3dc4a472-b851-426f-beb3-be539fc40745'::uuid, '1f09d988-da1b-47fe-a9c4-8d3584da81cc'::uuid, 'Sean Poon', 'Sean Sebastian Poon', 'Same NZL athlete (NZL 4490, Royal Akarana YC).'),
      ('ae839e7f-da23-4d71-8a0b-c8399d0efcac'::uuid, 'affe3c7c-58c4-4e2c-8cba-55cb9522f8ea'::uuid, 'Eason Lan', 'Eason (Yixi) Lan', 'Same NZL athlete (NZL 4562, Royal Akarana YC).'),
      ('99594275-10e4-4cf0-8c7a-d7d478820f68'::uuid, 'f381d00f-cd7e-4418-98af-04d9bdfe9d7d'::uuid, 'Sk Rameeza Bhanu', 'S K Rameeza Bhanu', 'Spacing variant (IND 1716).'),
      ('d0d3c6bb-51f2-4813-a4a4-33e105852b98'::uuid, 'dd011e46-ad3c-5859-8af8-306cb5642310'::uuid, 'Aldrin Antony', 'Antony Aldrin', 'Name order variant (IND).'),
      ('1ae965c3-c980-4905-9fe4-f498d952396e'::uuid, '6808bfda-3c71-4f2f-b348-3e033d6fd86c'::uuid, 'Nirudu Badrinath', 'Badrinath Nirudu', 'Name order variant (IND).'),
      ('b36fb4f5-5be9-4695-a4b8-f2810e892a16'::uuid, '03c7c2ab-41fc-4896-befa-bbeb1aa6ab44'::uuid, 'Vutla Narasimha', 'Narasimha Vutla', 'Name order variant (IND 1466).'),
      -- THA / MAS / MYA / TPE
      ('9fd3956b-9584-4613-8b27-a2bc91b03080'::uuid, '5937f561-9c88-4279-b811-a91787ef6835'::uuid, 'Levy Wiedmann Apichai', 'Levy Wiedmann', 'Same THA athlete (RVYC).'),
      ('11bde547-a464-4378-8722-60d4307de279'::uuid, 'b5748418-b045-44a6-a48b-53a3b30ffa5c'::uuid, 'SCARLETTTAO', 'Scarlett Tao Xinran', 'Same HKG athlete (sail 259, RHKYC).'),
      ('37f3f2bc-4960-4a7e-80bd-2f28b06303b4'::uuid, '988b923b-6960-4d5e-be75-d53c32295492'::uuid, 'WichayapornI Saksriklom', 'Wichayaporn Saksriklom', 'Typo variant (THA, YRAT).'),
      ('a0563fce-308d-4b69-bcc7-41f310115754'::uuid, '7b4c39c9-4e3c-511a-ad83-3d2871065992'::uuid, 'Alisa Eangsantea Auuging', 'Alisa Eangsantea', 'Same THA athlete (YRAT).'),
      ('0a29e423-5b80-4dbd-8ba2-7fa8940c20ff'::uuid, 'f0c0a422-d4d1-45c1-a824-86cd58aa3a7c'::uuid, 'ANANTACHAI TAITHONGCHAI', 'Anantachai Taitongchai', 'Spelling variant (THA, ACDC.SC).'),
      ('9479c81c-6d50-4fed-90ea-cf727483f571'::uuid, '6333c43d-c279-5dcd-bc41-3f247a3afbc9'::uuid, 'Atthakrit Thuaythong', 'Atthakit Thuaythong', 'Spelling variant (THA, YRAT).'),
      ('cafc2aa4-b4b5-49cf-99b5-ad356e97ada3'::uuid, '863b5d54-6357-50d0-b16e-75e44de37e41'::uuid, 'CHANYACHARD ITTIVORAKUL', 'Chanyachart Ittivorakul', 'Spelling variant (THA 1887).'),
      ('02e1a41e-b5cd-471c-96eb-d0108d32ad58'::uuid, '206dd2e4-8f98-44d1-ac2b-3e46f5dcf272'::uuid, 'CHAYAKORN WATNAKHON', 'Chayakorn Wattanakorn', 'Spelling variant (THA, RNSC).'),
      ('3b8e681b-2953-42c3-86a5-1d6678cc3246'::uuid, '04f1c65e-eeb7-4c89-9f6e-16298c33be02'::uuid, 'KAOCHANOK CHATAWATTANASOPAKUN', 'Klaochanok Chatawattanasopakun', 'Spelling variant (THA, ACDC.SC).'),
      ('e1d6a744-459d-4f86-8447-c72e50953d76'::uuid, '04f1c65e-eeb7-4c89-9f6e-16298c33be02'::uuid, 'Kaochanok Chatawathanasophakun', 'Klaochanok Chatawattanasopakun', 'Spelling variant (THA 3935, ACDC.SC).'),
      ('cd56d24c-f1c5-4a22-8184-dcb12eacc224'::uuid, '433063e8-3178-50b1-8b3e-68470a3e8cc6'::uuid, 'KITTTIPHAT SACHATO', 'Kittiphat Sachato', 'Typo variant (THA, NZL 4529, ACDC.SC).'),
      ('332bb249-fcf0-4721-9492-bc55abe91b93'::uuid, '5bb555f5-7fc1-5f20-90fe-c532baba5351'::uuid, 'MASTER PITTAYUT WATTANAKIRI', 'Pittayut Wattanakiri', 'Title-prefixed variant (THA, SSC).'),
      ('3009c19b-2131-44cc-b13c-d1aca1144b2a'::uuid, '415e383a-0bee-4a69-a00c-84efb0428508'::uuid, 'Naimakorn Jangkittiyarat', 'Naimakron Jangkittiyarat', 'Spelling variant (THA).'),
      ('3eda4895-4e2e-4e92-8b5e-b247cf684cbe'::uuid, 'e0c694d1-6e8c-5fef-85b8-14263e35dc02'::uuid, 'Nantiphat. Kerdsakul', 'Nantiphat Kerdsakul', 'Punctuation variant (THA).'),
      ('08aeaab2-4f6e-4d25-865d-d71babfde0d2'::uuid, '39f63d3e-5e9b-4643-9261-bccc97cfd343'::uuid, 'Nattapong Neelasavee', 'Natthapong Neelasavee', 'Spelling variant (THA, YRAT).'),
      ('846f1489-10c1-4571-b527-f55171a57e0d'::uuid, 'e3d1a118-7f20-4f3d-851d-1dfa857566f2'::uuid, 'Natthanan Chaiya-O-Cha', 'Nattanan Chaiya-o-Cha', 'Spelling variant (THA, YRAT).'),
      ('00febca1-724b-4cb7-af18-c7220326acd9'::uuid, 'd59b71a8-3b63-44b6-ba3a-40c63812c134'::uuid, 'NOPPADOL TOPHO', 'Nopadol Tohpho', 'Spelling variant (THA).'),
      ('e2bbb557-3c31-4fb1-8038-9f84e2a47525'::uuid, '9fe16e38-700a-4ba6-8618-5f6779a9b23f'::uuid, 'Pattararakorn Poonpat', 'Pattarakorn Poonpat', 'Spelling variant (THA 88).'),
      ('c5f4c1fb-182f-43d6-a24d-5fdc19b87fd9'::uuid, 'e60aa575-112f-5d20-911e-68618a35669d'::uuid, 'PATTHARAKORN PHADUNGTEE', 'Pattharakorn Phadungyotee', 'Spelling variant (THA, ACDC.SC).'),
      ('74458d8c-96c2-4aac-9c6c-cdba7674b6fe'::uuid, '1a6a3369-0a69-54cb-a556-a5fbaff24454'::uuid, 'Pitchayut Jareonphat', 'Pitchayut Jaroenphat', 'Spelling variant (THA, YRAT).'),
      ('471c4968-0328-46e8-b79f-9a9ea0d0eef2'::uuid, '8d54107d-d292-5e13-9616-cf53bbd41c87'::uuid, 'PRAPASSORN KAEPROM', 'Prapassorn Kaewprom', 'Spelling variant (THA, YRAT).'),
      ('dc2171e8-d095-4873-b74c-e14683d0411e'::uuid, '8d54107d-d292-5e13-9616-cf53bbd41c87'::uuid, 'PRAPASSORN KAEWPRON', 'Prapassorn Kaewprom', 'Spelling variant (THA, YRAT).'),
      ('5ab9b05a-de36-4162-88e6-38cdf30d67d1'::uuid, '4f1eb555-5b44-517d-8d05-9ff0fd18f5ec'::uuid, 'Pumitus Meeiamsin', 'Pumitus Mee-Iamsin', 'Hyphen variant (THA, YRAT).'),
      ('19470ce5-6e79-402c-bc66-74c6b59d5992'::uuid, '34e51da7-60d4-5918-8e02-8545a554ea46'::uuid, 'Thanh Teeraphasiri', 'Thanh Theerapasiri', 'Spelling variant (THA 1609, RTFYC).'),
      ('c2f3ef81-e7e3-4c2b-9294-62ea001ef5e4'::uuid, '87248310-cc92-4094-accd-afe96addeeef'::uuid, 'Thitiworrada Johnjaitrong', 'Thitiworada Johnjaitrong', 'Spelling variant (THA, YRAT).'),
      ('b222fa88-772d-43b9-beda-aef4d7fcf080'::uuid, 'cdf9cbf1-798c-4caa-814b-df07993d944c'::uuid, 'Aqil Hafiz Bin Mohd Khairul Zawawi', 'Aqil Hafiz Bin Mohd Khairulzawawi', 'Spacing variant (MAS).'),
      ('9ab6cba2-69ff-5905-b4c5-cb4dcd8e6ade'::uuid, 'd8e1cf65-fdb5-4bf8-836f-8dfb0b5bc5bf'::uuid, 'Danyal Marczqui Rahmat Haron Muzaffar', 'DANYAL MARCZQUI RAHMAT BIN HARON MUZAFFAR', 'Same MAS athlete (MSA/MSN).'),
      ('6838dbda-464a-4b24-a794-37e667ffa681'::uuid, 'd8e1cf65-fdb5-4bf8-836f-8dfb0b5bc5bf'::uuid, 'Danyal Marczqui Rahmatbin Haron', 'DANYAL MARCZQUI RAHMAT BIN HARON MUZAFFAR', 'Same MAS athlete (MSA/MSN, sail 32).'),
      ('aa3f0d16-77a5-41e0-b711-6841e9830454'::uuid, 'e7045456-266c-5f5a-a7b9-4f95ac17f66c'::uuid, 'Dhaifina Natalia Shazlisham', 'Dhaifina Natallia Binti Shazlisham', 'Same MAS athlete (TSA).'),
      ('f4e2d674-03fa-4e95-9a0b-f2fb816bf227'::uuid, '3f8e7331-d3fe-56d2-b62d-14b9f485452b'::uuid, 'Haziq Mustaqim Mohd Husni', 'Haziq Mustaqim Bin Mohd Husni', 'Same MAS athlete (TSA).'),
      ('bfa7108e-a192-41f3-a14e-f3b89186dbed'::uuid, 'ff0a1516-6b16-4ba7-a9c5-7959ae9f50e7'::uuid, 'Khairul Ilzani', 'Khairul Ilzani Bin Mohd Afendy', 'Same MAS athlete (Kedah SA).'),
      ('9054e91b-9cb2-486e-9194-9c1dfe4fcb67'::uuid, 'ff0a1516-6b16-4ba7-a9c5-7959ae9f50e7'::uuid, 'KHAIRULILZANI MOHD AFENDY', 'Khairul Ilzani Bin Mohd Afendy', 'Same MAS athlete (KSA).'),
      ('96693526-dd22-448e-8d3d-c5fd0dbde533'::uuid, 'd4115422-92eb-49c1-b0fe-92da82fd4957'::uuid, 'LYDIA HANNAH JASMIN BINTI LUKMAN', 'Lydia Hannah Jasmine Binti Lukman', 'Same MAS athlete (MSNPS).'),
      ('d4c61a32-14f5-426e-869b-ce0fc578e5ee'::uuid, 'd4115422-92eb-49c1-b0fe-92da82fd4957'::uuid, 'LYDIA HANNAH JAMSINE BINTI LUKMAN', 'Lydia Hannah Jasmine Binti Lukman', 'Same MAS athlete (MSA/MSN).'),
      ('8c68d4b8-5b8e-43aa-841f-60a844ba5486'::uuid, 'a7815125-889c-491f-a57a-61d512911c1a'::uuid, 'Mia Azrania Binti Mohd Azrald', 'MIA AZRANIA BINTI MOHD ARZALD', 'Spelling variant (MAS, Kedah SA).'),
      ('3714b34c-4312-472d-8918-24eaf8a9b599'::uuid, '2bda4fc0-b72c-4b0b-b21f-597107dc5ca8'::uuid, 'MUAZ MUJAHID KHAMARUL AZWAN', 'Muaz Mujahid Bin Khamarul Azwan', 'Same MAS athlete (MSA/MSN).'),
      ('cf4c9537-df5a-4fb8-85b9-cc2262b814b4'::uuid, '2bda4fc0-b72c-4b0b-b21f-597107dc5ca8'::uuid, 'Muaz Mujahid Khamarul', 'Muaz Mujahid Bin Khamarul Azwan', 'Same MAS athlete (MSA/MSN).'),
      ('5baecab4-1b93-488b-a55e-2b586e6bfd4b'::uuid, '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid, 'MUHAMMAD ANAS ARYAN BIN MOHD NOOR RIDZUAN', 'Muhammad Anas Aryan Bin Mohd Noor Ridzua', 'Same MAS athlete (MSNPS).'),
      ('9fcab8f4-0839-4e2d-b42c-6641a5b25e40'::uuid, 'b7e64db8-0d81-4b8b-8904-f4e6b57735e1'::uuid, 'MUHAMMAD HARITH QAISER BIN AHAMD MOKHDAS', 'Muhammad Harith Qaiser Bin Ahmad Mokhdas', 'Typo variant (MAS).'),
      ('7204e8a0-b155-45fa-b311-8fc1881ec71b'::uuid, '6b9c77fe-5a8d-490a-bc66-34f60695132b'::uuid, 'MUHAMMAD ZAHIR NAIMAN BINN LSMAIL', 'Muhammad Zahir Naiman Bin Ismail', 'OCR typo variant (MAS 29, MSA/MSN).'),
      ('aa7e2357-2dd3-4b49-a1e3-389d427d76b7'::uuid, '126eaba9-16e6-40ef-9f4b-822df0550b41'::uuid, 'SARA AMAMDA BINTI MOHD NOOR AZMAN', 'Sara Amanda Binti Mohd Noor Azman', 'Typo variant (MAS 20, MSA/MSN).'),
      ('c537e1e2-49d7-49a6-b14a-64016b4fb773'::uuid, '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid, 'EAINT CHUE ZAY YAR', 'Eaint Chue Zayar', 'Spacing variant (MYA).'),
      ('36ea7c0e-f581-4d54-a0ae-9b19e4d3b927'::uuid, 'ce7ef22b-a1b0-4e50-8a7e-7e2342e2b252'::uuid, 'Lin Khant Kyaw', 'Lin Khant Kyaw @William', 'Same MYA athlete (MYA 19).'),
      ('299a5523-7c57-474d-b957-382bc248aaf2'::uuid, '6d053bcf-7741-5ee8-8028-e14d1a4f4396'::uuid, 'Wang Yen-Chen', 'Wang Yenchen', 'Same TPE female athlete (TPE 303, Lotus Pond).'),
      -- EUR / CHN / JPN
      ('17d7ed24-8071-4c21-97b6-cca99dc1ac04'::uuid, '594f84a2-689b-5aec-a5d8-8a9ae54bf568'::uuid, 'Agnes HADZI JANEV', 'Agnes H. Janev', 'Same ESP athlete (ESP 3245).'),
      ('fe9734ea-7f9e-424d-97f9-a692d10c90ae'::uuid, 'c714b7fd-ab4d-5a83-a0e1-71741028f66b'::uuid, 'Alexander GAVELFÄLT FORSSÉN', 'Alexander Forssen', 'Same SWE athlete (SWE 4921).'),
      ('426bc62e-f662-4e4b-b4e7-3c5a26d0dd7f'::uuid, 'b926ed70-c495-57d6-b225-c164f1aaaff7'::uuid, 'Alize Duru BIRINKULU', 'Alize Birinkulu', 'Same TUR athlete (TUR 1773).'),
      ('81d4bff8-1f65-4516-90c1-d280c634aa0e'::uuid, 'd9f008df-7305-4798-9e8e-45663be5e004'::uuid, 'Antonina DZIEKANSKA', 'Antonina DZIEKAŃSKA', 'Diacritic variant (POL 2006).'),
      ('0bd3b886-67f0-54e2-9c11-fc995040b0c6'::uuid, '0a5850a3-11a5-4005-bde2-648a2ba9525b'::uuid, 'Barnabas Gareben', 'Barnabás GEREBEN', 'Spelling/diacritic variant (HUN 1659).'),
      ('b2aca0ba-e462-4566-b1cb-b8cabc04f69a'::uuid, '0a5850a3-11a5-4005-bde2-648a2ba9525b'::uuid, 'Barnabas GEREBEN', 'Barnabás GEREBEN', 'Diacritic variant (HUN 1659).'),
      ('eb8e97b5-a32c-4cd8-b40c-2ae6fbb5e073'::uuid, '950f3af6-d38a-4c36-9eb7-7d1bd18d85ba'::uuid, 'Carla Marie WALTERSDORFER', 'Carla WALTERSDORFER', 'Middle-name variant (AUT 2055).'),
      ('be6029c5-8321-42c9-a194-2b35a4bdfa03'::uuid, '4742a067-9be3-590b-a712-473d0caf4ecb'::uuid, 'Chrysoula KANELLOU KOKKINAKI', 'Celia Kokkinaki', 'Same GRE female athlete (GRE 3164).'),
      ('8febc625-e19a-4cb2-bc27-8e8e6fe5c910'::uuid, 'cb631d4c-1172-58cc-94d5-c83d314c00d8'::uuid, 'Cornelia BALDOCK FROST', 'Cornelia B. Frost', 'Same SWE athlete (SWE 4920).'),
      ('65091166-5704-4266-9ed3-35a132c0c574'::uuid, '437c31a6-c719-5cac-8bf0-cfa276d78bc4'::uuid, 'Dylan O''''SULLIVAN', 'Dylan O''Sullivan', 'Double-apostrophe variant (IRL 1686).'),
      ('6f4dd52c-0ef4-44e6-adcb-ca59e312752e'::uuid, '2c8d99fa-190c-5824-a885-49a7eaa7cb39'::uuid, 'Epameinondas VENTOURIS LADAS', 'Epameinondas V. Ladas', 'Same GRE athlete (GRE 3088).'),
      ('3764a4de-e927-436c-a3f5-0bb9eb9e13dd'::uuid, '36dcb12e-9ddb-53d5-abfd-e8c606f1e04b'::uuid, 'Ernst ÅKESSON', 'Ernst Akesson', 'Diacritic variant (SWE 4922).'),
      ('22e8e065-17fb-40bf-ac8c-5909367cac72'::uuid, 'ac0e395b-2bcd-5ec5-917b-59b35e0a0891'::uuid, 'Lale Şirin GOCA', 'Lale S. Goca', 'Same TUR athlete (TUR 1026).'),
      ('1d6db049-da44-4e74-a6d2-b2f709152baf'::uuid, '386e507d-95cb-4341-ab7d-f06d3a25ee4f'::uuid, 'Laura LEIRIA PINTO', 'Laura PINTO', 'Same POR athlete (POR 2809).'),
      ('7d7d919c-95f3-4845-9a61-1dc942e3400f'::uuid, 'd8c89b49-0a28-5a42-ac6a-c2d4ea83f28d'::uuid, 'Lizzie HUDSON', 'Elizabeth Hudson', 'Same GBR athlete (GBR 6682).'),
      ('60f4c6dd-99c4-4092-8521-231d4761a7e8'::uuid, 'b6558d59-577a-45ee-a008-5d7de19ce759'::uuid, 'Mihaly VARGA', 'Mihály VARGA', 'Diacritic variant (HUN 1663).'),
      ('8fbaa03f-156e-4036-90a7-555ac29c2921'::uuid, '232739bd-1de0-58fe-8df1-1613ec604dfd'::uuid, 'Milan PUŠKAR', 'Milan Puskar', 'Diacritic variant (POL 2078).'),
      ('be71cb3a-d218-4e18-88e8-53815bb7a432'::uuid, '265bf7c3-bd8e-5be2-8cb3-9a21cd69488d'::uuid, 'Paraskevas KOLOKOTRONIS', 'Paris Kolokotronis', 'Same GRE athlete (GRE 3102).'),
      ('ad1996f9-3808-44a4-b889-cfa0d9920133'::uuid, 'ae201856-26e5-52e0-9b86-8d6dbf9687cb'::uuid, 'Philippa Aisling Cox Arthurs', 'Philippa Arthurs', 'Same IRL athlete (IRL 1688).'),
      ('99501ec0-0c47-48c1-9ae6-4012cc2158c9'::uuid, 'c02163ad-d235-5a90-a19e-932ce57c3047'::uuid, 'Stanislaw MANECKI', 'Stanisław Manecki', 'Diacritic variant (POL 3976).'),
      ('439c9b7f-8197-4641-98ae-a60c43b75229'::uuid, '7c1d4db3-2452-5383-89d1-c07791550760'::uuid, 'Teo LOLIC', 'Teo Lolić', 'Diacritic variant (CRO 1405).'),
      ('ca0f5dec-94f3-4cdb-9c86-82536b920711'::uuid, 'd56bc69c-043c-5d1f-a361-a5667241cc9d'::uuid, 'Tim BAILE', 'Tim Baïle', 'Diacritic variant (SUI 2044).'),
      ('8b52838f-f719-53de-a968-b658097f1751'::uuid, 'ccc2a097-2fb8-48b0-b6d9-abb9000b49c0'::uuid, 'Wiktor Kruszyński', 'Wiktor KRUSZYNSKI', 'Diacritic variant (POL 3444).'),
      ('d245886b-7e96-4d72-95e4-9a7a3a10b64b'::uuid, '4ea7704c-a106-47d1-b424-6565e8dd9c3f'::uuid, 'JIN YUEYAN', 'Yueyan Jin', 'Name order variant (CHN 7709).'),
      ('ca1d77eb-2183-489e-946c-a7115c9b06e4'::uuid, '9362d146-9d82-57c9-b5d7-29a0fc66b082'::uuid, 'Le Chen', 'Chen Le', 'Name order variant (CHN 889).'),
      ('6143980b-0632-4119-8495-56414b63eb52'::uuid, '933ba515-355b-5b6c-9578-71478df0694a'::uuid, 'Wang MingHan', 'Minghan Wang', 'Name order variant (CHN 6001).'),
      ('f30ab4bf-a468-48f2-9579-6c0036e2a44d'::uuid, 'd9625b56-c8ce-5f12-966c-85b474958b55'::uuid, 'Yanbo Huang', 'Huang Yanbo', 'Name order variant (CHN 818).'),
      ('40cf261d-3fdf-421c-8420-6e89e33138ad'::uuid, '90b395b8-0ae1-5cbc-b7e4-df3dc28b168e'::uuid, 'Zhouhang Li', 'Li Zhouhang', 'Name order variant (CHN 800).'),
      ('9250b8bd-573e-4920-81f8-aa01949acdcd'::uuid, 'f1a6a3cc-314a-47e5-ad1e-df92ba5bf9a2'::uuid, 'Rongkai ZHANG', 'ZHANG RONGKAI', 'Name order variant (CHN 3837 / Worlds CHN 5005).'),
      ('4476eeac-dbbd-4528-9bb6-2209a86ea6a7'::uuid, '4bead8fd-b351-4622-b9dd-9b13ac76576d'::uuid, '加原 賢人', 'Kento Kahara', 'Cross-script JPN match (JPN 3378, EYC).'),
      ('883c467f-33ec-428f-9ae1-997eab70c240'::uuid, 'ff62d4d8-c48a-587d-ab98-b19b551126cb'::uuid, '岩崎 楓太', 'Futa Iwasaki', 'Cross-script JPN match (JPN 3232, B&G Takamatsu).'),
      ('be131b39-4cc1-476c-9107-9ada561919d3'::uuid, '5bdade67-cf8f-4223-bd09-eed8f5483100'::uuid, '斉脇 侑祐', 'Yusuke Saiwaki', 'Cross-script JPN match (JPN 3347).'),
      ('c16238bd-8eba-4b1e-88e0-577f5df39bd5'::uuid, '5d4e06ad-b9fd-5a31-b594-5552e75d738d'::uuid, '王正涵', 'Wang Zhenghan', 'Cross-script CHN match (221551, Qingdao).')
    ) AS t(old_id, new_id, old_name, new_name, reason)
  LOOP
    IF EXISTS (SELECT 1 FROM public.sailors WHERE id = v_pair.old_id)
       AND EXISTS (SELECT 1 FROM public.sailors WHERE id = v_pair.new_id) THEN

      UPDATE public.regatta_results
      SET sailor_id = v_pair.new_id,
          updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      UPDATE public.regatta_result_participants
      SET sailor_id = v_pair.new_id,
          updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      UPDATE public.sailor_claims
      SET sailor_id = v_pair.new_id,
          updated_at = v_now
      WHERE sailor_id = v_pair.old_id;

      DELETE FROM public.sailor_aliases WHERE sailor_id = v_pair.old_id;

      INSERT INTO public.sailor_aliases (id, sailor_id, alias_name, created_at)
      SELECT gen_random_uuid(), v_pair.new_id, v_pair.old_name, v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.sailor_aliases
        WHERE sailor_id = v_pair.new_id AND lower(alias_name) = lower(v_pair.old_name)
      );

      DELETE FROM public.sailors WHERE id = v_pair.old_id;

      INSERT INTO public.admin_change_log (
        action, entity_type, entity_id, entity_label, summary, details, source, created_at
      )
      SELECT
        'sailors.merge', 'sailor', v_pair.new_id, v_pair.new_name,
        format('Merged %s (%s) into %s (%s). %s',
               v_pair.old_name, v_pair.old_id, v_pair.new_name, v_pair.new_id, v_pair.reason),
        jsonb_build_object('merged_from', v_pair.old_id, 'merged_into', v_pair.new_id, 'alias_added', v_pair.old_name),
        'daily_audit_20261208', v_now
      WHERE NOT EXISTS (
        SELECT 1 FROM public.admin_change_log
        WHERE action = 'sailors.merge'
          AND entity_id = v_pair.new_id
          AND details->>'merged_from' = v_pair.old_id::text
      );
    END IF;
  END LOOP;
END $$;

-- ============================================================================
-- 4. Register 5 New Keep-Separate Pairs
-- ============================================================================

DO $$
DECLARE
  v_ks record;
  v_now timestamptz := clock_timestamp();
BEGIN
  FOR v_ks IN
    SELECT * FROM (VALUES
      ('6d053bcf-7741-5ee8-8028-e14d1a4f4396'::uuid, 'b393c33b-604a-44a2-a38f-8007c7c7864c'::uuid, 'Wang Yenchen', 'Yen-Chen Wang', 'Distinct TPE athletes: Wang Yenchen (F, TPE 303, Lotus Pond) vs Yen-Chen Wang (M, 163120, Penghu SA).'),
      ('ff0a1516-6b16-4ba7-a9c5-7959ae9f50e7'::uuid, 'e8d57d7a-4bfb-451e-a661-11c8ecaf805d'::uuid, 'Khairul Ilzani Bin Mohd Afendy', 'Khairul Iman Bin Mohd Afendy', 'Distinct MAS brothers sharing sail MAS 1850.'),
      ('3e4ce0b2-ce22-4963-a1ef-abc81f30b96e'::uuid, 'fa7fd5f8-9a27-471e-8e42-f36670969bb1'::uuid, 'THANATHEP JANLAMOON', 'Tharathep Janlamoon', 'Distinct THA athletes (THA 1878 vs THA 7).'),
      ('28b87530-589c-474e-a5f4-f2b08dd61f9a'::uuid, 'e6b88544-3b8f-57a1-8a74-6b56b95b3f9f'::uuid, 'PLOY WONGSARAPANCHAI', 'Pailin Wongsarapanchai', 'Distinct THA sisters/teammates (SSCTSC / SST).'),
      ('31f8506e-f1f1-4fb3-99c3-37c896b651bb'::uuid, '8888bd11-925f-4fb7-b1e4-44dd51e8a99d'::uuid, 'Margarita Konstantinova', 'Victoria Konstantinova', 'Distinct NZL sisters at Manly SC (NZL 43 vs NZL 4).')
    ) AS t(a_id, b_id, a_name, b_name, reason)
  LOOP
    INSERT INTO public.admin_change_log (
      action, entity_type, entity_id, entity_label, summary, details, source, created_at
    )
    SELECT
      'sailors.duplicates.keep_separate',
      'sailor',
      v_ks.a_id,
      format('%s / %s', v_ks.a_name, v_ks.b_name),
      'Confirmed these are different sailors.',
      jsonb_build_object(
        'aId', v_ks.a_id::text,
        'bId', v_ks.b_id::text,
        'aName', v_ks.a_name,
        'bName', v_ks.b_name,
        'pairKey', format('%s|%s', v_ks.a_id::text, v_ks.b_id::text),
        'reason', v_ks.reason
      ),
      'daily_audit_20261208',
      v_now
    WHERE NOT EXISTS (
      SELECT 1 FROM public.admin_change_log acl
      WHERE acl.action = 'sailors.duplicates.keep_separate'
        AND (
          (COALESCE(acl.details->>'aId', split_part(acl.details->>'pairKey','|',1)) = v_ks.a_id::text
           AND COALESCE(acl.details->>'bId', split_part(acl.details->>'pairKey','|',2)) = v_ks.b_id::text)
          OR
          (COALESCE(acl.details->>'bId', split_part(acl.details->>'pairKey','|',2)) = v_ks.a_id::text
           AND COALESCE(acl.details->>'aId', split_part(acl.details->>'pairKey','|',1)) = v_ks.b_id::text)
        )
    );
  END LOOP;
END $$;

-- ============================================================================
-- 5. Prune 19 Emptied Zero-Result Duplicate Rows from 2026-12-07 Migration
-- ============================================================================

DELETE FROM public.sailors s
WHERE s.id IN (
  '3b10db54-7fe7-54d1-909f-e1447259a7d9'::uuid,
  '05ef05ed-de03-5ef3-99ff-ea5a5a2c400c'::uuid,
  'a8618d22-2b63-54e5-8e4e-7e23988e21d4'::uuid,
  'f88432d8-b989-5739-96da-f97c08264576'::uuid,
  '3f9a1820-0782-5cff-85ca-76b6e3f15b41'::uuid,
  'bbb68309-cdee-5f16-a30d-f4abb363b2bb'::uuid,
  '8071ecc3-e9f1-5d49-a060-1ad493757457'::uuid,
  'bfa0219a-67e5-5946-9961-2d4ca239fb12'::uuid,
  '860d4273-515d-5f09-9cec-809b3bce8f05'::uuid,
  '1863a8e3-e5f0-550e-8699-0851567d3dba'::uuid,
  '24b5a6da-af4a-5013-8370-8a6979339211'::uuid,
  '3d3bd969-eb52-540b-9e7d-90749216f05e'::uuid,
  '5ed0c271-87f9-57c1-9005-bd5875abf12b'::uuid,
  'fcb2c685-1ce3-553e-810c-57c49ef33f59'::uuid,
  'e849c925-7f09-5f76-ac43-fa9fc38c6cbc'::uuid,
  '18f812e6-5fdf-54fb-87cd-060a377a21e6'::uuid,
  'd7176cef-2d33-5031-b533-c8d4f96536e3'::uuid,
  '112f4dc1-5ace-5548-9d2b-f78427d4f11a'::uuid,
  '0f06d2ea-ec04-5a9b-9866-1041a90d98b6'::uuid
)
AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = s.id)
AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = s.id)
AND NOT EXISTS (SELECT 1 FROM public.sailor_claims sc WHERE sc.sailor_id = s.id);

-- ============================================================================
-- 6. Summary Audit Log Entry
-- ============================================================================

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
) VALUES (
  'daily_audit.remediation',
  'regatta_event',
  '00000000-0000-0000-0000-000000000000'::uuid,
  'Daily Audit Remediation — 2026-12-08',
  'Marked 5 monitors reviewed, applied 23 verified demographic enrichments (12 gender, 11 nationality), consolidated 100 duplicate sailor pairs, registered 5 keep_separate pairs, and pruned 19 emptied 2026-12-07 duplicate rows.',
  jsonb_build_object(
    'monitors_reviewed', 5,
    'gender_enrichments', 12,
    'nationality_enrichments', 11,
    'duplicates_merged', 100,
    'keep_separates_registered', 5,
    'pruned_20261207_rows', 19
  ),
  'daily_audit_20261208',
  clock_timestamp()
);

COMMIT;

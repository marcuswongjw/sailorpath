-- Migration: 20261119104000_daily_audit_lysc_merges_enrichments_and_monitors.sql
-- Description: Daily audit (2026-11-19) approved items 3A-3D, 4.2, and 4.4:
--   3A: Delete 27 empty pending-delete duplicate sailor rows from daily_audit_20261118
--   3B: Backfill verified birth years for 2 merged 2026 survivors
--   3C: Backfill verified gender (49 distinct sailors + 99 regatta_results) & nationality (7 MAS) from official 5th LYSC 2026 PDF
--   3D: Merge 18 unambiguous LYSC 2026 duplicate sailor pairs
--   4.2: Register 2 new keep-separate pairs in admin_change_log
--   4.4: Mark 3 needs_review monitors as reviewed and add 2026 All Japan ILCA 4/6/7 Championships monitor

BEGIN;

-- ============================================================================
-- 1. (3A) DELETE 27 EMPTY PENDING-DELETE DUPLICATE SAILOR ROWS (2026-11-18)
-- ============================================================================

DELETE FROM public.sailors s
WHERE s.id IN (
  'cfb4eb58-8611-5931-a847-b7e5d61f9d38'::uuid, -- Agis C. Angelopoulos
  'f64c17d3-dbd0-57b1-a8dc-24c13826fbe0'::uuid, -- Alexandros Thomaidis Seiko
  '618bac98-6dcb-5c94-b553-3b827d12f461'::uuid, -- Carl Birgersson
  '5771a286-e87a-56c8-8d83-829b9b410335'::uuid, -- Christos Diangelakis
  'd00ec375-6dc8-55f8-8b0e-9505719e0f4e'::uuid, -- Ethan Kiu
  '1e650ba8-9500-5942-972b-7b5e6e7ac8c4'::uuid, -- Giorgos Papavasileiou
  '29ddfa4f-539c-562f-a972-71323cabb063'::uuid, -- Hilda Wallstrom
  '602a2ecb-bafd-5d5e-8922-402e75ec72b4'::uuid, -- Hugo Gonzalez
  '4383d548-cb49-53d2-be7f-4fca586de4de'::uuid, -- Jorge Munoz
  '5f64c816-b5fb-53e9-b2ac-e4aec68abce9'::uuid, -- Juan Pablo Laconico
  '6884967e-5f08-59ac-82dd-05f8a1e04465'::uuid, -- Luca Nueschen
  'ddc9bd35-9933-57de-a19f-50ee7e70afd9'::uuid, -- Lucia P. Cabrera
  'a78c773b-f55f-526c-8396-d792eaeaa191'::uuid, -- Magdalini D. Papagiotopoulou
  'eb850c44-35bf-5aa5-95c1-c2312c02a071'::uuid, -- Maria P. Kelli
  '0decba07-172c-5fb3-9218-9d153f63eb6b'::uuid, -- Marios Panagiotis Moschos
  'beb0f823-82d4-595b-af29-0592606fefc9'::uuid, -- Mark Slotboom
  'b14c9b83-610d-5762-ba00-99b8b05d52d9'::uuid, -- Maryam Consolini
  'e239a714-2ba4-5e49-9263-2cec118db750'::uuid, -- Nicolas R. Charalambous
  '0179f2ce-0a77-5da6-bd83-9e98b6ec9101'::uuid, -- Nikole Victoria Douglass
  '2b943667-c7f5-5062-ae20-baf70f413538'::uuid, -- Odysseas Moschos
  '03e7d6d9-6b80-568f-b591-747cbc88b7a5'::uuid, -- Rafael Nikolaou
  '4f29a097-e2e5-519d-80d8-9e0f02ffeba5'::uuid, -- Theodoros Georghios Eracleous
  'e3728eba-92fc-5234-a431-2bede3a04c8d'::uuid, -- Thodoris Andritsopoulos
  'eacd5ff6-0d47-5ab6-94bd-56fcf198a233'::uuid, -- Tomas Carbonnell
  'b8a5d0ac-8d18-4dde-b5d8-a21d950c75fe'::uuid, -- Toprak Caglayan
  '7ec7f344-b352-5fb5-beb1-324dfe74025e'::uuid, -- Youjia Xu
  '042e1398-2b8b-5dc5-943c-9b5024b549a7'::uuid -- Zihan Liu
)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM public.sailor_claims sc WHERE sc.sailor_id = s.id);

-- ============================================================================
-- 2. (3B) VERIFIED BIRTH-YEAR BACKFILLS FOR 2 MERGED 2026 SURVIVORS
-- ============================================================================

-- Odysseas Apostolos Moschos (GRE1030): birth_year 2015 in regatta_results & merged profile
UPDATE public.sailors SET dob = DATE '2015-01-01', updated_at = clock_timestamp()
WHERE id = '8cdc808c-126e-5b0d-b612-5dbecfc9c160'::uuid AND dob IS NULL;

-- Juan Pablo Garcia Laconico (CYP 46): birth_year 2013 in regatta_results & merged profile
UPDATE public.sailors SET dob = DATE '2013-01-01', updated_at = clock_timestamp()
WHERE id = '9e2d9e84-b37b-5c44-a92b-3b761b515cfd'::uuid AND dob IS NULL;

-- ============================================================================
-- 3. (3D) MERGE 18 UNAMBIGUOUS LYSC 2026 DUPLICATE SAILOR PAIRS
-- ============================================================================

-- Merge Ahmad Irfan Danial b. Ahmad Zulma: 9c91216c-ec53-4a48-9e67-746126795362 -> b2466558-aae0-408e-b010-627a53932752
UPDATE public.regatta_results
SET sailor_id = 'b2466558-aae0-408e-b010-627a53932752'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '9c91216c-ec53-4a48-9e67-746126795362'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = 'b2466558-aae0-408e-b010-627a53932752'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = 'b2466558-aae0-408e-b010-627a53932752'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '9c91216c-ec53-4a48-9e67-746126795362'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = 'b2466558-aae0-408e-b010-627a53932752'::uuid
WHERE sailor_id = '9c91216c-ec53-4a48-9e67-746126795362'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = 'b2466558-aae0-408e-b010-627a53932752'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = 'b2466558-aae0-408e-b010-627a53932752'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '9c91216c-ec53-4a48-9e67-746126795362'::uuid;
DELETE FROM public.sailors WHERE id = '9c91216c-ec53-4a48-9e67-746126795362'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', 'b2466558-aae0-408e-b010-627a53932752'::uuid, 'Ahmad Irfan Danial b. Ahmad Zulma',
  'Merged duplicate LYSC 2026 profile 9c91216c-ec53-4a48-9e67-746126795362 into b2466558-aae0-408e-b010-627a53932752.',
  jsonb_build_object('survivorId', 'b2466558-aae0-408e-b010-627a53932752', 'mergedId', '9c91216c-ec53-4a48-9e67-746126795362', 'reason', 'Same MAS 227 athlete (BIN vs b. at LYSC 2026 Silver vs Perdana 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = 'b2466558-aae0-408e-b010-627a53932752'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '9c91216c-ec53-4a48-9e67-746126795362');

-- Merge Ashleigh Li Ying Teh: bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec -> 6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61
UPDATE public.regatta_results
SET sailor_id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid
WHERE sailor_id = 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec'::uuid;
DELETE FROM public.sailors WHERE id = 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid, 'Ashleigh Li Ying Teh',
  'Merged duplicate LYSC 2026 profile bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec into 6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61.',
  jsonb_build_object('survivorId', '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61', 'mergedId', 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec', 'reason', 'Same SGP 788 athlete (name order variant at LYSC 2026 Silver).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '6c0e0dbc-cf02-41f9-bb9d-7bc5eb202f61'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'bbe827bf-9a38-4bd6-b297-b4d6ee9be6ec');

-- Merge Eaint Chue Zayar: 6b988e0a-c3fb-4c5a-8284-a9ed9065310e -> 6319ae29-7ef6-53f0-aa9b-1770d73ed55c
UPDATE public.regatta_results
SET sailor_id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '6b988e0a-c3fb-4c5a-8284-a9ed9065310e'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '6b988e0a-c3fb-4c5a-8284-a9ed9065310e'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid
WHERE sailor_id = '6b988e0a-c3fb-4c5a-8284-a9ed9065310e'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '6b988e0a-c3fb-4c5a-8284-a9ed9065310e'::uuid;
DELETE FROM public.sailors WHERE id = '6b988e0a-c3fb-4c5a-8284-a9ed9065310e'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid, 'Eaint Chue Zayar',
  'Merged duplicate LYSC 2026 profile 6b988e0a-c3fb-4c5a-8284-a9ed9065310e into 6319ae29-7ef6-53f0-aa9b-1770d73ed55c.',
  jsonb_build_object('survivorId', '6319ae29-7ef6-53f0-aa9b-1770d73ed55c', 'mergedId', '6b988e0a-c3fb-4c5a-8284-a9ed9065310e', 'reason', 'Same MYA 391 athlete (ZAY YAR vs Zayar at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '6319ae29-7ef6-53f0-aa9b-1770d73ed55c'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '6b988e0a-c3fb-4c5a-8284-a9ed9065310e');

-- Merge Shu-Ya Hsu: e06e0ef1-85e8-4c16-ae47-a7c0c30f757c -> 8c4d48e7-2178-51f9-be51-63a857d51159
UPDATE public.regatta_results
SET sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid
WHERE sailor_id = 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c'::uuid;
DELETE FROM public.sailors WHERE id = 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid, 'Shu-Ya Hsu',
  'Merged duplicate LYSC 2026 profile e06e0ef1-85e8-4c16-ae47-a7c0c30f757c into 8c4d48e7-2178-51f9-be51-63a857d51159.',
  jsonb_build_object('survivorId', '8c4d48e7-2178-51f9-be51-63a857d51159', 'mergedId', 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c', 'reason', 'Same CTSA/TPE athlete (HSU SHU-YA at LYSC 2026 Silver vs Shu-Ya Hsu at ASAF Cup & President''s Cup 2026).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'e06e0ef1-85e8-4c16-ae47-a7c0c30f757c');

-- Merge Imanina Raisya bt Izhar: a5327b12-d78d-4e11-9e7b-6bc1fc0acb65 -> 241af289-a3d3-4054-8f9a-a874c1a62471
UPDATE public.regatta_results
SET sailor_id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid
WHERE sailor_id = 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65'::uuid;
DELETE FROM public.sailors WHERE id = 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid, 'Imanina Raisya bt Izhar',
  'Merged duplicate LYSC 2026 profile a5327b12-d78d-4e11-9e7b-6bc1fc0acb65 into 241af289-a3d3-4054-8f9a-a874c1a62471.',
  jsonb_build_object('survivorId', '241af289-a3d3-4054-8f9a-a874c1a62471', 'mergedId', 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65', 'reason', 'Same MAS athlete (BINTI vs bt at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '241af289-a3d3-4054-8f9a-a874c1a62471'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'a5327b12-d78d-4e11-9e7b-6bc1fc0acb65');

-- Merge Jae Guan Yu Toh: 97d20e18-5c87-46e3-a211-fd7143432c92 -> 1bc09832-78c8-4648-bcd8-3e2f835d617f
UPDATE public.regatta_results
SET sailor_id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '97d20e18-5c87-46e3-a211-fd7143432c92'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '97d20e18-5c87-46e3-a211-fd7143432c92'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid
WHERE sailor_id = '97d20e18-5c87-46e3-a211-fd7143432c92'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '97d20e18-5c87-46e3-a211-fd7143432c92'::uuid;
DELETE FROM public.sailors WHERE id = '97d20e18-5c87-46e3-a211-fd7143432c92'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid, 'Jae Guan Yu Toh',
  'Merged duplicate LYSC 2026 profile 97d20e18-5c87-46e3-a211-fd7143432c92 into 1bc09832-78c8-4648-bcd8-3e2f835d617f.',
  jsonb_build_object('survivorId', '1bc09832-78c8-4648-bcd8-3e2f835d617f', 'mergedId', '97d20e18-5c87-46e3-a211-fd7143432c92', 'reason', 'Same SGP 3311 athlete (name order variant at LYSC 2026 Silver).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '1bc09832-78c8-4648-bcd8-3e2f835d617f'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '97d20e18-5c87-46e3-a211-fd7143432c92');

-- Merge Mohammad Nur Iskandar Bin Marwan: 4dd89d12-f2d3-4066-82dc-101e6877378e -> 0bfe2ed2-e79b-49d2-a67b-da605602638f
UPDATE public.regatta_results
SET sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '4dd89d12-f2d3-4066-82dc-101e6877378e'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '4dd89d12-f2d3-4066-82dc-101e6877378e'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid
WHERE sailor_id = '4dd89d12-f2d3-4066-82dc-101e6877378e'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '4dd89d12-f2d3-4066-82dc-101e6877378e'::uuid;
DELETE FROM public.sailors WHERE id = '4dd89d12-f2d3-4066-82dc-101e6877378e'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid, 'Mohammad Nur Iskandar Bin Marwan',
  'Merged duplicate LYSC 2026 profile 4dd89d12-f2d3-4066-82dc-101e6877378e into 0bfe2ed2-e79b-49d2-a67b-da605602638f.',
  jsonb_build_object('survivorId', '0bfe2ed2-e79b-49d2-a67b-da605602638f', 'mergedId', '4dd89d12-f2d3-4066-82dc-101e6877378e', 'reason', 'Same MAS/WIPERS 501 athlete (case duplicate at LYSC 2026 Silver).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '4dd89d12-f2d3-4066-82dc-101e6877378e');

-- Merge Muhd Aiman Bin Mangsor: f5150561-e96e-438b-b198-598c2e330253 -> 7bc7e78d-3d88-4162-a998-efb20c21e40a
UPDATE public.regatta_results
SET sailor_id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'f5150561-e96e-438b-b198-598c2e330253'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'f5150561-e96e-438b-b198-598c2e330253'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid
WHERE sailor_id = 'f5150561-e96e-438b-b198-598c2e330253'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'f5150561-e96e-438b-b198-598c2e330253'::uuid;
DELETE FROM public.sailors WHERE id = 'f5150561-e96e-438b-b198-598c2e330253'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid, 'Muhd Aiman Bin Mangsor',
  'Merged duplicate LYSC 2026 profile f5150561-e96e-438b-b198-598c2e330253 into 7bc7e78d-3d88-4162-a998-efb20c21e40a.',
  jsonb_build_object('survivorId', '7bc7e78d-3d88-4162-a998-efb20c21e40a', 'mergedId', 'f5150561-e96e-438b-b198-598c2e330253', 'reason', 'Same MAS athlete (Muhammad vs Muhd at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '7bc7e78d-3d88-4162-a998-efb20c21e40a'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'f5150561-e96e-438b-b198-598c2e330253');

-- Merge Muhammad Anas Aryan Bin Mohd Noor Ridzua: a466a091-8266-470e-bfeb-5928b1e8d357 -> 77c4d782-8203-40be-a939-7e97a69de7c6
UPDATE public.regatta_results
SET sailor_id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a466a091-8266-470e-bfeb-5928b1e8d357'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a466a091-8266-470e-bfeb-5928b1e8d357'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid
WHERE sailor_id = 'a466a091-8266-470e-bfeb-5928b1e8d357'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a466a091-8266-470e-bfeb-5928b1e8d357'::uuid;
DELETE FROM public.sailors WHERE id = 'a466a091-8266-470e-bfeb-5928b1e8d357'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid, 'Muhammad Anas Aryan Bin Mohd Noor Ridzua',
  'Merged duplicate LYSC 2026 profile a466a091-8266-470e-bfeb-5928b1e8d357 into 77c4d782-8203-40be-a939-7e97a69de7c6.',
  jsonb_build_object('survivorId', '77c4d782-8203-40be-a939-7e97a69de7c6', 'mergedId', 'a466a091-8266-470e-bfeb-5928b1e8d357', 'reason', 'Same MAS 121 athlete (Rizduan vs Ridzua typo; sailed MAS 121 at LYSC 2026 Gold & Eastern Seaboard 2026).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '77c4d782-8203-40be-a939-7e97a69de7c6'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'a466a091-8266-470e-bfeb-5928b1e8d357');

-- Merge Muhammad Hikmy Qhalif b. Mohd Hafiz: 824861ed-3497-4fc6-8848-e9de4e83e40a -> 0e694abb-d4e1-4cd5-b306-df873651d5b1
UPDATE public.regatta_results
SET sailor_id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '824861ed-3497-4fc6-8848-e9de4e83e40a'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '824861ed-3497-4fc6-8848-e9de4e83e40a'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid
WHERE sailor_id = '824861ed-3497-4fc6-8848-e9de4e83e40a'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '824861ed-3497-4fc6-8848-e9de4e83e40a'::uuid;
DELETE FROM public.sailors WHERE id = '824861ed-3497-4fc6-8848-e9de4e83e40a'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid, 'Muhammad Hikmy Qhalif b. Mohd Hafiz',
  'Merged duplicate LYSC 2026 profile 824861ed-3497-4fc6-8848-e9de4e83e40a into 0e694abb-d4e1-4cd5-b306-df873651d5b1.',
  jsonb_build_object('survivorId', '0e694abb-d4e1-4cd5-b306-df873651d5b1', 'mergedId', '824861ed-3497-4fc6-8848-e9de4e83e40a', 'reason', 'Same MAS athlete (BIN vs b. at LYSC 2026 Gold; distinct from twin brother Hizmy).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '824861ed-3497-4fc6-8848-e9de4e83e40a');

-- Merge Muhammad Hizmy Qhalif b. Mohd Hafiz: e90c0557-7d1b-4bbb-828a-282d9d76309c -> ef1612bf-6d44-445c-9aa3-54a8da76eea2
UPDATE public.regatta_results
SET sailor_id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e90c0557-7d1b-4bbb-828a-282d9d76309c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e90c0557-7d1b-4bbb-828a-282d9d76309c'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid
WHERE sailor_id = 'e90c0557-7d1b-4bbb-828a-282d9d76309c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e90c0557-7d1b-4bbb-828a-282d9d76309c'::uuid;
DELETE FROM public.sailors WHERE id = 'e90c0557-7d1b-4bbb-828a-282d9d76309c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid, 'Muhammad Hizmy Qhalif b. Mohd Hafiz',
  'Merged duplicate LYSC 2026 profile e90c0557-7d1b-4bbb-828a-282d9d76309c into ef1612bf-6d44-445c-9aa3-54a8da76eea2.',
  jsonb_build_object('survivorId', 'ef1612bf-6d44-445c-9aa3-54a8da76eea2', 'mergedId', 'e90c0557-7d1b-4bbb-828a-282d9d76309c', 'reason', 'Same MAS athlete (BIN vs b. at LYSC 2026 Gold; distinct from twin brother Hikmy).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = 'ef1612bf-6d44-445c-9aa3-54a8da76eea2'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'e90c0557-7d1b-4bbb-828a-282d9d76309c');

-- Merge Muhammad Iskandar Zulqarnain Bin Daniel Tay Abdullah: 4d4f82f2-ce4e-4624-87c8-fbdbdab69c47 -> d5420b7d-7c56-5026-8bc1-c3c568b26bce
UPDATE public.regatta_results
SET sailor_id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid
WHERE sailor_id = '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47'::uuid;
DELETE FROM public.sailors WHERE id = '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid, 'Muhammad Iskandar Zulqarnain Bin Daniel Tay Abdullah',
  'Merged duplicate LYSC 2026 profile 4d4f82f2-ce4e-4624-87c8-fbdbdab69c47 into d5420b7d-7c56-5026-8bc1-c3c568b26bce.',
  jsonb_build_object('survivorId', 'd5420b7d-7c56-5026-8bc1-c3c568b26bce', 'mergedId', '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47', 'reason', 'Same MAS 9022 athlete (short vs full name at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = 'd5420b7d-7c56-5026-8bc1-c3c568b26bce'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '4d4f82f2-ce4e-4624-87c8-fbdbdab69c47');

-- Merge Nicole Wong Jing Chen: 937b00d0-162d-4f3d-894d-a4a09747b23c -> 122fd80b-c96b-43ea-b6b1-8860bc60e3a1
UPDATE public.regatta_results
SET sailor_id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '937b00d0-162d-4f3d-894d-a4a09747b23c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '937b00d0-162d-4f3d-894d-a4a09747b23c'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid
WHERE sailor_id = '937b00d0-162d-4f3d-894d-a4a09747b23c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '937b00d0-162d-4f3d-894d-a4a09747b23c'::uuid;
DELETE FROM public.sailors WHERE id = '937b00d0-162d-4f3d-894d-a4a09747b23c'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid, 'Nicole Wong Jing Chen',
  'Merged duplicate LYSC 2026 profile 937b00d0-162d-4f3d-894d-a4a09747b23c into 122fd80b-c96b-43ea-b6b1-8860bc60e3a1.',
  jsonb_build_object('survivorId', '122fd80b-c96b-43ea-b6b1-8860bc60e3a1', 'mergedId', '937b00d0-162d-4f3d-894d-a4a09747b23c', 'reason', 'Same SGP 3006 athlete (short vs full name at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '122fd80b-c96b-43ea-b6b1-8860bc60e3a1'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '937b00d0-162d-4f3d-894d-a4a09747b23c');

-- Merge Nur Damia Binti Khairul Qahhar: feb22b8b-f290-406b-9b19-8ead1cc582a4 -> 8c161009-f875-411d-8935-52f9f153ffeb
UPDATE public.regatta_results
SET sailor_id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'feb22b8b-f290-406b-9b19-8ead1cc582a4'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'feb22b8b-f290-406b-9b19-8ead1cc582a4'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid
WHERE sailor_id = 'feb22b8b-f290-406b-9b19-8ead1cc582a4'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'feb22b8b-f290-406b-9b19-8ead1cc582a4'::uuid;
DELETE FROM public.sailors WHERE id = 'feb22b8b-f290-406b-9b19-8ead1cc582a4'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '8c161009-f875-411d-8935-52f9f153ffeb'::uuid, 'Nur Damia Binti Khairul Qahhar',
  'Merged duplicate LYSC 2026 profile feb22b8b-f290-406b-9b19-8ead1cc582a4 into 8c161009-f875-411d-8935-52f9f153ffeb.',
  jsonb_build_object('survivorId', '8c161009-f875-411d-8935-52f9f153ffeb', 'mergedId', 'feb22b8b-f290-406b-9b19-8ead1cc582a4', 'reason', 'Same MAS 373 athlete (Qahher vs Qahhar typo at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '8c161009-f875-411d-8935-52f9f153ffeb'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'feb22b8b-f290-406b-9b19-8ead1cc582a4');

-- Merge Cheong Ting Jia Olivia: 7a25c736-7f7a-47c1-b644-30852cb9ea4d -> 87729379-5818-422b-a299-6e934d910c63
UPDATE public.regatta_results
SET sailor_id = '87729379-5818-422b-a299-6e934d910c63'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '7a25c736-7f7a-47c1-b644-30852cb9ea4d'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '87729379-5818-422b-a299-6e934d910c63'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '87729379-5818-422b-a299-6e934d910c63'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '7a25c736-7f7a-47c1-b644-30852cb9ea4d'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '87729379-5818-422b-a299-6e934d910c63'::uuid
WHERE sailor_id = '7a25c736-7f7a-47c1-b644-30852cb9ea4d'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '87729379-5818-422b-a299-6e934d910c63'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '87729379-5818-422b-a299-6e934d910c63'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = '7a25c736-7f7a-47c1-b644-30852cb9ea4d'::uuid;
DELETE FROM public.sailors WHERE id = '7a25c736-7f7a-47c1-b644-30852cb9ea4d'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '87729379-5818-422b-a299-6e934d910c63'::uuid, 'Cheong Ting Jia Olivia',
  'Merged duplicate LYSC 2026 profile 7a25c736-7f7a-47c1-b644-30852cb9ea4d into 87729379-5818-422b-a299-6e934d910c63.',
  jsonb_build_object('survivorId', '87729379-5818-422b-a299-6e934d910c63', 'mergedId', '7a25c736-7f7a-47c1-b644-30852cb9ea4d', 'reason', 'Same SGP 3002 athlete (sailed SGP 3002 in 2023 SNSC, 2025 Eastern Seaboard, and LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '87729379-5818-422b-a299-6e934d910c63'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = '7a25c736-7f7a-47c1-b644-30852cb9ea4d');

-- Merge Tan Qi: a116336f-555a-4778-a2c6-d8e265d24865 -> 6adf9146-b88d-41f9-aa69-43ee63af736b
UPDATE public.regatta_results
SET sailor_id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a116336f-555a-4778-a2c6-d8e265d24865'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a116336f-555a-4778-a2c6-d8e265d24865'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid
WHERE sailor_id = 'a116336f-555a-4778-a2c6-d8e265d24865'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'a116336f-555a-4778-a2c6-d8e265d24865'::uuid;
DELETE FROM public.sailors WHERE id = 'a116336f-555a-4778-a2c6-d8e265d24865'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid, 'Tan Qi',
  'Merged duplicate LYSC 2026 profile a116336f-555a-4778-a2c6-d8e265d24865 into 6adf9146-b88d-41f9-aa69-43ee63af736b.',
  jsonb_build_object('survivorId', '6adf9146-b88d-41f9-aa69-43ee63af736b', 'mergedId', 'a116336f-555a-4778-a2c6-d8e265d24865', 'reason', 'Same SGP 3026 athlete (QI TAN vs Tan Qi at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '6adf9146-b88d-41f9-aa69-43ee63af736b'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'a116336f-555a-4778-a2c6-d8e265d24865');

-- Merge Sofiyyah Binti Hussein: f0b0f7a9-f67e-48f4-913d-76f911ab78a3 -> 67623351-f076-437b-82ec-62aa6c8b3c0a
UPDATE public.regatta_results
SET sailor_id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid
WHERE sailor_id = 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3'::uuid;
DELETE FROM public.sailors WHERE id = 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid, 'Sofiyyah Binti Hussein',
  'Merged duplicate LYSC 2026 profile f0b0f7a9-f67e-48f4-913d-76f911ab78a3 into 67623351-f076-437b-82ec-62aa6c8b3c0a.',
  jsonb_build_object('survivorId', '67623351-f076-437b-82ec-62aa6c8b3c0a', 'mergedId', 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3', 'reason', 'Same MAS 934 athlete (with/without Binti at LYSC 2026 Gold).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '67623351-f076-437b-82ec-62aa6c8b3c0a'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'f0b0f7a9-f67e-48f4-913d-76f911ab78a3');

-- Merge Yasin Yusuf Yusfianshah: e787bc4c-a50c-4a61-ae20-03274d6b9169 -> 1bbc2828-04a0-43b5-87eb-ef4f1e92514b
UPDATE public.regatta_results
SET sailor_id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e787bc4c-a50c-4a61-ae20-03274d6b9169'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results r2 WHERE r2.sailor_id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid AND r2.regatta_id = regatta_results.regatta_id);
UPDATE public.regatta_result_participants
SET sailor_id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e787bc4c-a50c-4a61-ae20-03274d6b9169'::uuid;
UPDATE public.sailor_aliases
SET sailor_id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid
WHERE sailor_id = 'e787bc4c-a50c-4a61-ae20-03274d6b9169'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.sailor_aliases sa2 WHERE sa2.sailor_id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid AND sa2.alias_name = sailor_aliases.alias_name);
UPDATE public.asian_optimist_index_sailors
SET sailor_id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid, updated_at = clock_timestamp()
WHERE sailor_id = 'e787bc4c-a50c-4a61-ae20-03274d6b9169'::uuid;
DELETE FROM public.sailors WHERE id = 'e787bc4c-a50c-4a61-ae20-03274d6b9169'::uuid
  AND NOT EXISTS (SELECT 1 FROM public.regatta_results rr WHERE rr.sailor_id = sailors.id)
  AND NOT EXISTS (SELECT 1 FROM public.regatta_result_participants rrp WHERE rrp.sailor_id = sailors.id);
INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.merge', 'sailor', '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid, 'Yasin Yusuf Yusfianshah',
  'Merged duplicate LYSC 2026 profile e787bc4c-a50c-4a61-ae20-03274d6b9169 into 1bbc2828-04a0-43b5-87eb-ef4f1e92514b.',
  jsonb_build_object('survivorId', '1bbc2828-04a0-43b5-87eb-ef4f1e92514b', 'mergedId', 'e787bc4c-a50c-4a61-ae20-03274d6b9169', 'reason', 'Same SGP 3575 athlete (with/without BIN at LYSC 2026 Silver).'),
  'daily_audit_20261119', clock_timestamp()
WHERE EXISTS (SELECT 1 FROM public.sailors WHERE id = '1bbc2828-04a0-43b5-87eb-ef4f1e92514b'::uuid)
  AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'daily_audit_20261119' AND action = 'sailors.duplicates.merge' AND details->>'mergedId' = 'e787bc4c-a50c-4a61-ae20-03274d6b9169');

-- ============================================================================
-- 4. (3C) VERIFIED GENDER & NATIONALITY BACKFILLS FROM OFFICIAL LYSC 2026 PDF
--         (public/results/the-5th-lysc-2026-optimist-final.pdf)
-- ============================================================================

-- 4a. Backfill sailors.gender for the 49 remaining distinct LYSC 2026 sailors
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '55bd26fa-7f39-4a3f-a1a8-514146bf99f6'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ADAM HAIDAR BIN MOHAMAD AQMAL HAKAM
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '0ba3874f-6e56-4e92-a146-24354ac6c9d9'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AFFAN MIKHAIEL BIN AMIR WADY
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'f41a70fd-f5a6-4f0a-ba25-432776b12c56'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AHMAD AKIL HAIKAL BIN MOHD SHAH
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '2f202ff5-9560-4735-9a62-1c96105ce5cb'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AHMAD WAFIY AXZAM BIN MOHD RESAL
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'ca29e359-c89e-4ced-9b3c-25949165c5b1'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AIDYL EIBRAHIM BIN LUKMAN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '1aa81a0e-6251-4dda-94b3-a100c37746cb'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AIDYL EUSOFF BIN LUKMAN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '70926120-189b-4bf5-ad4c-5284fd9c7577'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ATIF RAYYAN ALAUDDIN BIN MOHAMAD HASHIM
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'b8f9b64d-92bd-46e6-a5bc-d04b95dc46cb'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AYSFA ZAHIRA BINTI NORASHIDDIN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '8d37ddf7-eca4-4f27-ba06-f85271714d16'::uuid AND (gender IS NULL OR trim(gender) = ''); -- CHENYONGQI
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '30207ddb-b6bf-4401-8951-5adba5468dec'::uuid AND (gender IS NULL OR trim(gender) = ''); -- DHIA RAIIHANAH BINTI ABDUL RAHIM
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '822d2b45-62ff-4fa7-af95-24f0f7d0ecb4'::uuid AND (gender IS NULL OR trim(gender) = ''); -- FARIS DANISH BIN ZULFADLI
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '1b6e4e38-d003-4b1e-a62e-2725bdc54065'::uuid AND (gender IS NULL OR trim(gender) = ''); -- HADQINA QASHYARA BINTI MUHAMAD ARIEF
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'f60df551-6654-4a34-9187-cfbef3d80927'::uuid AND (gender IS NULL OR trim(gender) = ''); -- HAWA MAHIRAH MOHD HUSNI
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '9f79d951-e60b-424d-9723-a270d67b4979'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ISYQ DARYA KHALYSA BINTI MOHAMAD BASRI
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '255e5245-ea94-4e9b-a45f-ef473fb11fd5'::uuid AND (gender IS NULL OR trim(gender) = ''); -- IZZ QAIREEN BINTI CHAIRULLAH
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '451e43f5-d363-4cd0-93ce-3f28bc15734a'::uuid AND (gender IS NULL OR trim(gender) = ''); -- JAZEL QALISH BIN IZWANI HASDANIZAM
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '76e5d3ef-22a4-4142-a87f-9247511ed242'::uuid AND (gender IS NULL OR trim(gender) = ''); -- LONGZHITAO
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'd4c61a32-14f5-426e-869b-ce0fc578e5ee'::uuid AND (gender IS NULL OR trim(gender) = ''); -- LYDIA HANNAH JAMSINE BINTI LUKMAN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '14804240-eff2-462c-b87c-0877086d6238'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MALIQUE ANAQI BIN MOHD NORHAIFIY
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '94aa738e-6bdd-4b29-bb2b-3ec8e8aca01c'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MARYAM BINTI RIYATUDIN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '409b8994-69f2-4420-b984-fce01652fc5f'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MASRY BIN ABDULLAH
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'a9ee7a24-9966-42a5-b556-8640d565f1de'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MOHAMMAD AZRI BIN AMZI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'e3e48d18-51cb-4109-be1f-8e1f576e4d19'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMAD ADAM MUQRIS BIN SAMSADEN140125
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '97e695b7-79e8-41c9-8c2d-5591ac4afd70'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMAD AL HAAQID B SHERI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4d92c0e8-0585-4d0b-8252-1a32b7913df7'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD ANIQ BIN MOHD ZAINURIHISAM
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '17c6c715-1ff0-43cd-a5ec-6ccd1ae1157b'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD AQEEF AMZAR BIN MOHD AZLAN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '299bd59c-3148-4960-8e55-f6a834e5792a'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD AZIF NAQIB B. MUHAMMAD AZIZI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'cf546671-4007-4662-84d2-c7b675120ee5'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD FAIRUZ BIN MUHAMAD
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'a4024efe-1537-400d-aeb3-4f630440c8aa'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD HARRAZ FARHAN BIN AMZI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '7696e067-1f8f-4085-afbe-a35759975366'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD NAFIS BIN AHMAD NAJMI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '167c3408-b796-4ca3-995f-66141f1cff36'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD NAWFAL BIN NORHISAM
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '0daaabc8-b266-4039-96f7-f5d2e972cff3'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD QHALIFF IMAN BIN MOHD ADILFITRI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '74ead190-a7fc-4bbf-9a31-00d8f1418f7b'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHD ISMA RIFQIE B MOHD RIDHWAN
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '1c0976b5-1cf5-4433-bb47-efcb44fbbfb4'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ALISHA MARDHIYAH BINTI KHAIRUL ANUAR
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'a76461a3-56f8-46df-8b12-3c1068b31793'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ALISYA SOFIA BINTI MOHD NASROL
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'e036b01e-c214-44b8-b0d6-43f89a643b3c'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR AQEELA BINTI MUHAMMAD ALBAR
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '817bd5f1-f41d-41b9-bf41-1d7dc274c27d'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ASMA ATHIRAH BINTI MOHD SHAH
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '92bae239-f9f9-406e-900e-0e95a8a2c8ec'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR FARISYA SYAFIAH BINTI RODIE
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '894b0bbd-fb07-45ab-8808-4dfe864aaee0'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR HANI QHAISYARAH BINTI ABDUL SAID
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '15e0bef5-cb35-4a2d-a800-93134a55f0ef'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ZAHRA BT MUHAMAD
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '9ac43359-84ed-4c9a-beb4-8fd66c542719'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NURFARHANA ATHIRAH BINTI KHAIRUL NIZAM
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '2749a9a3-381b-45f9-bd1d-f656641ef404'::uuid AND (gender IS NULL OR trim(gender) = ''); -- RADZI RUZAIN BIN MOHD AZRUL
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '0b3f3af5-5c00-4a33-9983-51a46e4a2939'::uuid AND (gender IS NULL OR trim(gender) = ''); -- VIRAT
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'a4ac510a-cf3c-4622-9c66-e9c727c2aee2'::uuid AND (gender IS NULL OR trim(gender) = ''); -- WAN FISHA QISMINA BINTI WAN FADLI AZIZI
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '3a2c33c8-89fe-469e-9d58-1c1d2002e765'::uuid AND (gender IS NULL OR trim(gender) = ''); -- WAN MUHAMMAD IMAN AL HAKIM BIN WAN KAMRO
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = '0c3c4e83-6319-43fd-a53b-ec25374d14c7'::uuid AND (gender IS NULL OR trim(gender) = ''); -- WANGZHIYAO
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '4f4e8abb-3688-4310-ac89-c28af696a85c'::uuid AND (gender IS NULL OR trim(gender) = ''); -- YEJINYAN
UPDATE public.sailors SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'f250d6fe-02c8-49b4-902c-3183d4b3d267'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ZAID BIN SHAIFUL FADZLI
UPDATE public.sailors SET gender = 'F', updated_at = clock_timestamp() WHERE id = '794da05b-b948-4f11-9c12-2e52edc9acf8'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ZAINAB BINTI MUHAMMAD NULHAKIM

-- 4b. Sync regatta_results.gender for all 99 LYSC 2026 Gold & Silver rows
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4a7b0878-ee3c-4680-ae34-75814b7c2bc2'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD YAASIN BIN SYAHRIZAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '001ffb29-d53b-40df-9b85-bffd843c97c1'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD ANAS ARYAN BIN MOHD NOOR RIZDUAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '2fefcb7a-95ba-416f-be86-28aabef7d4a8'::uuid AND (gender IS NULL OR trim(gender) = ''); -- IRFAN YUSRAN BIN MD SAID
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'e084335f-b9b4-4c5d-9fb5-b21eae216e2e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- SITT MAY CHIT PO
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '08a094a8-61ab-4deb-8d8f-6db190586e4e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ARIANA SOFEA BINTI ADZARUL FADZLIE
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '560b5626-8125-4707-879b-5ebbe6b6bb79'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUFAEL HAKIMI IZHAR
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '05ee63e7-bc2b-4979-8e83-1af1dd435496'::uuid AND (gender IS NULL OR trim(gender) = ''); -- THUN PYAE ZAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'f0effc1a-7eb5-4a94-a9c6-c8984d1af893'::uuid AND (gender IS NULL OR trim(gender) = ''); -- LONGZHITAO
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'fa1cd067-1396-4732-ada9-a2d17fa956db'::uuid AND (gender IS NULL OR trim(gender) = ''); -- KHAIRUL ILZANI MOHD AFENDY
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '1642c1be-27c5-4d9d-90e5-111641f43b31'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MIA AZRANIA BT MOHD AZRALD
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'd5089a6f-c75c-41ca-b650-d105a1feedec'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD IZZ IZDIHAR BIN MOHD HUSNEY
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '872fadad-301f-4c05-86b2-afedbc204ae1'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD ZULFAN AKIF BIN MOHD ZULKIFLY
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '153d9ad7-54c3-4467-a050-988847cf0953'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD HIKMY QHALIF BIN MOHD HAFIZ
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'c2a39f47-2b88-413c-93c0-1b3746cfa82f'::uuid AND (gender IS NULL OR trim(gender) = ''); -- PORNYAMOL SAWAENGKHUN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '52107c84-7143-4623-986f-2b3318fed69f'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD AMSHA DANISH BIN RUZAKI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '21e0c637-bdcc-4bd0-a4aa-dcb74ebabbf0'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR DAMIA BINTI KHAIRUL QAHHER
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '6d19fe47-145b-437f-8226-777016a5b469'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD RAYYAN BIN MOHD YUSOF
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '18c5f5d1-aae7-4f8b-aac3-72b361ba8576'::uuid AND (gender IS NULL OR trim(gender) = ''); -- OLIVIA CHEONG
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '20f5203c-3ebf-43a1-a7b2-f4bf780164f2'::uuid AND (gender IS NULL OR trim(gender) = ''); -- PUTRA HASIEF HAIQAL BIN ERWANZEE
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'd174c82c-a7d6-4c3b-9d21-0a0e03a3e404'::uuid AND (gender IS NULL OR trim(gender) = ''); -- RUQAYYAH BINTI MUHAMMAD NULHAKIM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '2e9e9356-e5f1-4349-bb9c-3318caeb0885'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AMZAR SYAABAN BIN MOHD NOOR AZMAN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '85069cad-6f67-4966-a4c5-4767c2a2b02e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- IMANINA RAISYA BINTI IZHAR
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '8f9f3247-b183-48ef-b5f5-42b1821b2846'::uuid AND (gender IS NULL OR trim(gender) = ''); -- LYDIA HANNAH JAMSINE BINTI LUKMAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '55265876-3f86-447e-952f-1eaf5581b6ea'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD IMRAN DANIAL BIN SHAHRIZ
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '276d4d01-e29d-4e46-81a4-0480762f05a1'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD NAWFAL BIN NORHISAM
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '0d4b5e70-f5a1-4930-a318-5284f64e2a54'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR IMAN SOFIA BINTI MOHD SHAZWAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '38df82a3-7f3f-4f3b-a3db-16d7b0c900fc'::uuid AND (gender IS NULL OR trim(gender) = ''); -- VIRAT
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'df6ab756-db40-45ef-a36a-1a40400fa5ee'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD AIMAN BIN MANGSOR
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '96a8bb78-2ec8-418c-a4d5-ef31d0c27253'::uuid AND (gender IS NULL OR trim(gender) = ''); -- KAUNG KHANT KHANT THU
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'faa49c42-a24e-4eda-b2d0-38d3b2c20450'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD HIZMY QHALIF BIN MOHD HAFIZ
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '10da1985-cfbc-463c-abda-0caf34c1ed22'::uuid AND (gender IS NULL OR trim(gender) = ''); -- CHIANG ZHIYI AARON
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'fef546da-d942-4a8c-83ea-d46573038ff0'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ASMA ATHIRAH BINTI MOHD SHAH
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'd099e67e-cc11-4afb-ac81-55e130adc3c1'::uuid AND (gender IS NULL OR trim(gender) = ''); -- SOFIYYAH HUSSEIN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'dbb9b2f4-09b3-468f-ac5c-95317f324dae'::uuid AND (gender IS NULL OR trim(gender) = ''); -- GON YEE ZAW
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'ed51601e-67c4-4571-a48a-7006f77d1a15'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NICOLE WONG
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '99344673-4d97-4352-ac73-9576f95af922'::uuid AND (gender IS NULL OR trim(gender) = ''); -- EAINT CHUE ZAY YAR
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '249e2f87-1233-46d5-8f88-a445cbdcab63'::uuid AND (gender IS NULL OR trim(gender) = ''); -- CHENYONGQI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4ec250bd-7e12-44d4-9c22-0f47ba2d880b'::uuid AND (gender IS NULL OR trim(gender) = ''); -- THIRAWAT HANKHAM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4f6fe035-f9c4-4fee-9ad1-8222b0b9e42e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MOHAMAD IKHLAS REDZKI NAJIB BIN BOHANI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '9907b964-9ea5-45dc-8bc1-c5b27aa5fb1e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- QI TAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4a3bbe84-6194-4473-9da1-a8aed0a73799'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AQIL RAYYAN RAMADHAN BIN MOHAMAD HASHIM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'fe4e9fc4-fac5-43f7-9c89-6379d43ceb56'::uuid AND (gender IS NULL OR trim(gender) = ''); -- RADZI RUZAIN BIN MOHD AZRUL
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '57efc49a-5301-4dc9-9f8e-9872b5db3c39'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR QISYA QAISARAH BINTI MOHD RUZAINI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4c248e31-a2b8-4723-b29f-35cb04a08031'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD NAFIS BIN AHMAD NAJMI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '559c6d29-f3f5-4bbf-a9e4-e8d4023498b0'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ZAINAB BINTI MUHAMMAD NULHAKIM
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '5f676172-7990-4b99-a505-1e435efccc42'::uuid AND (gender IS NULL OR trim(gender) = ''); -- HAWA MAHIRAH MOHD HUSNI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '7b235338-b8bf-445e-b146-954cd7953f3a'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD HARRAZ FARHAN BIN AMZI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'c4fc4867-c773-42c4-997a-ff5ef19c50db'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD ISKANDAR ZULQARNAIN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '703400ba-6be8-4d35-bfe1-67d26f362c2f'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NURFARHANA ATHIRAH BINTI KHAIRUL NIZAM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '30cd2d1d-0ec1-410a-81cb-84df59d9463e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD QHALIFF IMAN BIN MOHD ADILFITRI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '2fe72a1e-8a48-4948-9eec-11a45ad3602c'::uuid AND (gender IS NULL OR trim(gender) = ''); -- YEJINYAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'da719e40-ffdc-4fd9-962b-05b6537a836c'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ZAID BIN SHAIFUL FADZLI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '1cefe786-1b5a-485d-9489-61a040672c7a'::uuid AND (gender IS NULL OR trim(gender) = ''); -- WANGZHIYAO
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '204ece94-d7e6-4ff8-8b5b-d2a4f101acfb'::uuid AND (gender IS NULL OR trim(gender) = ''); -- DAN TOH GUAN YOU
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '2d3c9a79-0f14-4288-ae39-3814e713d3f7'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MOHAMMAD NUR ISKANDAR BIN MARWAN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '209b1bc7-c937-4751-80f1-ededbc398eb6'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ANDRE BAOU MARTIN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '62358460-4b54-4194-b317-ba0455b9694f'::uuid AND (gender IS NULL OR trim(gender) = ''); -- HSU SHU-YA
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '11beddd7-bcca-455c-b46b-f1f1f82975cb'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AHMAD IRFAN DANIAL BIN AHMAD ZULMA
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'd1ea3730-6222-4f68-a7e4-08ca20a6cf72'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AHMAD AKIL HAIKAL BIN MOHD SHAH
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '6834fcf9-b2bf-4a2e-b541-e4cbb9dfda29'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ASHLEIGH TEH LI YING
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '9e5a3588-5cdf-4aec-94bc-1025eb794973'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AHMAD WAFIY AXZAM BIN MOHD RESAL
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'b04efd3f-e246-4eb3-bea6-e0bf9f58d9fe'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD ADAM FARINA BIN GUIDO FARINA
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '9b5a7f04-9884-4d9b-8344-60935930f665'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MASRY BIN ABDULLAH
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '2d29b751-bf8f-42cc-a599-ab86c3fd74bd'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ATIF RAYYAN ALAUDDIN BIN MOHAMAD HASHIM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'a7d3801e-8daf-4483-bc9d-76eeb27a92c0'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD FAIRUZ BIN MUHAMAD
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '7839b9d7-bdba-4ba2-a536-a637a00af774'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR FARISYA SYAFIAH BINTI RODIE
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'ca2f0eba-0b2d-4201-9aec-353bf0ae12af'::uuid AND (gender IS NULL OR trim(gender) = ''); -- JAZEL QALISH BIN IZWANI HASDANIZAM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'b93b6b92-2b96-4e66-89ca-a7736fbbfb0d'::uuid AND (gender IS NULL OR trim(gender) = ''); -- YASIN YUSUF BIN YUSFIANSHAH
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '25b2de88-b231-442a-b154-036371be3eda'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMAD ADAM MUQRIS BIN SAMSADEN140125
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '65830325-740a-4ad0-af54-b4a32ba2a65b'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AIDYL EUSOFF BIN LUKMAN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'b6f07853-0613-405f-8311-45ae4528a993'::uuid AND (gender IS NULL OR trim(gender) = ''); -- HADQINA QASHYARA BINTI MUHAMAD ARIEF
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '0a395446-bf27-403e-b311-79820ad4e8e3'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AYSFA ZAHIRA BINTI NORASHIDDIN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '7607678b-e639-44cd-aad4-abc47ceefec2'::uuid AND (gender IS NULL OR trim(gender) = ''); -- KYAN TAN CHUN HONG
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '23f9e074-d324-44b9-a220-7a2a43474031'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMAD AL HAAQID B SHERI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'b005bd79-503f-4b40-9054-17e13bc9fe88'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD AZIF NAQIB B. MUHAMMAD AZIZI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '2e4131db-5c93-450e-9fc8-7a5fc16b6329'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MARYAM BINTI RIYATUDIN
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'cfbbbab4-9130-403e-a5c6-55b735f525e8'::uuid AND (gender IS NULL OR trim(gender) = ''); -- WAN MUHAMMAD IMAN AL HAKIM BIN WAN KAMRO
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'db28940c-8839-44ec-b6e9-96872785df25'::uuid AND (gender IS NULL OR trim(gender) = ''); -- CLARA NG SIEW NING
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '4b6cbdbd-a0f8-4422-9a4e-65612ff7e198'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MALIQUE ANAQI BIN MOHD NORHAIFIY
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '9fa89ff0-312f-41bc-b25e-efa7c3ea6331'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ADAM HAIDAR BIN MOHAMAD AQMAL HAKAM
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '93ec074e-372e-4c7c-9eca-1dce9dc85285'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ZAHRA BT MUHAMAD
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '9c7f56bd-4ac0-45e6-864e-1decf2b8bd74'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MOHAMMAD AZRI BIN AMZI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '82f17e69-f330-40a6-be10-93b5117df266'::uuid AND (gender IS NULL OR trim(gender) = ''); -- CHIANG ZIYI ADELE
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'd6cb257a-4539-43c5-981c-00731ed70b7a'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD ANIQ BIN MOHD ZAINURIHISAM
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '5d33f6b0-17c6-4d7f-9425-f435d3f7221e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR AQEELA BINTI MUHAMMAD ALBAR
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'b25f5420-7f55-4ffd-be45-ce8152663668'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ALISYA SOFIA BINTI MOHD NASROL
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'cfccb33b-1568-4629-aa8b-14b4d5458932'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AFFAN MIKHAIEL BIN AMIR WADY
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '0938dc11-7110-412d-8490-20869090f7d0'::uuid AND (gender IS NULL OR trim(gender) = ''); -- JAE TOH GUAN YU
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'b67482b6-9409-4612-93d6-c94308fde77b'::uuid AND (gender IS NULL OR trim(gender) = ''); -- ISYQ DARYA KHALYSA BINTI MOHAMAD BASRI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '7748279c-98da-4314-bf96-79540f03aa2f'::uuid AND (gender IS NULL OR trim(gender) = ''); -- JADE TAN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '93608a56-cf1f-46c9-9f31-f33dea73f43e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR HANI QHAISYARAH BINTI ABDUL SAID
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '109c127b-c2ee-4d2e-9ed0-a512bce13689'::uuid AND (gender IS NULL OR trim(gender) = ''); -- NUR ALISHA MARDHIYAH BINTI KHAIRUL ANUAR
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '282faf8d-550d-4bd7-a6bb-eedb63999df1'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHAMMAD AQEEF AMZAR BIN MOHD AZLAN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '79078fef-d432-4fe5-ad19-bfe79f79d0c4'::uuid AND (gender IS NULL OR trim(gender) = ''); -- WAN FISHA QISMINA BINTI WAN FADLI AZIZI
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '9d552662-ff2a-4c36-89b0-2d2796f50cdd'::uuid AND (gender IS NULL OR trim(gender) = ''); -- FARIS DANISH BIN ZULFADLI
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = '4578b9ea-3bab-4e58-9e82-d1a109ee6cf8'::uuid AND (gender IS NULL OR trim(gender) = ''); -- DHIA RAIIHANAH BINTI ABDUL RAHIM
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = '77f79e82-06d4-4dbc-b50a-37f624ed88a2'::uuid AND (gender IS NULL OR trim(gender) = ''); -- AIDYL EIBRAHIM BIN LUKMAN
UPDATE public.regatta_results SET gender = 'F', updated_at = clock_timestamp() WHERE id = 'b310532f-fcc8-4c68-bb0f-a6d8f53a4a7e'::uuid AND (gender IS NULL OR trim(gender) = ''); -- IZZ QAIREEN BINTI CHAIRULLAH
UPDATE public.regatta_results SET gender = 'M', updated_at = clock_timestamp() WHERE id = 'b9045a4a-24a0-4abf-a775-082c2f72b538'::uuid AND (gender IS NULL OR trim(gender) = ''); -- MUHD ISMA RIFQIE B MOHD RIDHWAN

-- 4c. Backfill nationality = 'MAS' for 7 remaining LYSC 2026 Silver Malaysian club sailors
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = '0ba3874f-6e56-4e92-a146-24354ac6c9d9'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- AFFAN MIKHAIEL BIN AMIR WADY (KSA-MSNK (Kedah Sailing Association / MSN Kedah))
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = '0ba3874f-6e56-4e92-a146-24354ac6c9d9'::uuid AND (nationality IS NULL OR trim(nationality) = '');
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = 'b8f9b64d-92bd-46e6-a5bc-d04b95dc46cb'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- AYSFA ZAHIRA BINTI NORASHIDDIN (WIPERS (Wilayah Persekutuan Sailing Association))
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = 'b8f9b64d-92bd-46e6-a5bc-d04b95dc46cb'::uuid AND (nationality IS NULL OR trim(nationality) = '');
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = '822d2b45-62ff-4fa7-af95-24f0f7d0ecb4'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- FARIS DANISH BIN ZULFADLI (KSA-MSNK (Kedah Sailing Association / MSN Kedah))
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = '822d2b45-62ff-4fa7-af95-24f0f7d0ecb4'::uuid AND (nationality IS NULL OR trim(nationality) = '');
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = '9f79d951-e60b-424d-9723-a270d67b4979'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- ISYQ DARYA KHALYSA BINTI MOHAMAD BASRI (MSP (Majlis Sukan Pahang))
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = '9f79d951-e60b-424d-9723-a270d67b4979'::uuid AND (nationality IS NULL OR trim(nationality) = '');
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = '255e5245-ea94-4e9b-a45f-ef473fb11fd5'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- IZZ QAIREEN BINTI CHAIRULLAH (MSN SARAWAK)
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = '255e5245-ea94-4e9b-a45f-ef473fb11fd5'::uuid AND (nationality IS NULL OR trim(nationality) = '');
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = '17c6c715-1ff0-43cd-a5ec-6ccd1ae1157b'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- MUHAMMAD AQEEF AMZAR BIN MOHD AZLAN (TSA-MSNT (Terengganu Sailing Association / MSN Terengganu))
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = '17c6c715-1ff0-43cd-a5ec-6ccd1ae1157b'::uuid AND (nationality IS NULL OR trim(nationality) = '');
UPDATE public.sailors SET nationality = 'MAS', updated_at = clock_timestamp() WHERE id = 'e036b01e-c214-44b8-b0d6-43f89a643b3c'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- NUR AQEELA BINTI MUHAMMAD ALBAR (MSP (Majlis Sukan Pahang))
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = 'e036b01e-c214-44b8-b0d6-43f89a643b3c'::uuid AND (nationality IS NULL OR trim(nationality) = '');
-- Also sync regatta_results.nationality for the 2 merged Silver sailors whose LYSC result rows had NULL nationality
UPDATE public.regatta_results SET nationality = 'MAS', updated_at = clock_timestamp() WHERE sailor_id = '0bfe2ed2-e79b-49d2-a67b-da605602638f'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- Mohammad Nur Iskandar Bin Marwan (WIPERS)
UPDATE public.regatta_results SET nationality = 'TPE', updated_at = clock_timestamp() WHERE sailor_id = '8c4d48e7-2178-51f9-be51-63a857d51159'::uuid AND (nationality IS NULL OR trim(nationality) = ''); -- Shu-Ya Hsu (CTSA)

-- ============================================================================
-- 5. (4.2) REGISTER 2 NEW KEEP-SEPARATE PAIRS IN admin_change_log
-- ============================================================================

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.keep_separate', 'sailor',
  '30e7b208-fac8-4798-8ac6-75b5a019de23'::uuid,
  'Badrul Bakhtiar Bin Rowl / Muhd Aiman Bin Mangsor',
  'Confirmed these are different sailors.',
  jsonb_build_object('pairKey', '30e7b208-fac8-4798-8ac6-75b5a019de23|7bc7e78d-3d88-4162-a998-efb20c21e40a', 'reason', 'Distinct Malaysian sailors sharing sail number MAS 931.'),
  'daily_audit_20261119', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.duplicates.keep_separate'
    AND details->>'pairKey' = '30e7b208-fac8-4798-8ac6-75b5a019de23|7bc7e78d-3d88-4162-a998-efb20c21e40a'
);

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source, created_at)
SELECT 'sailors.duplicates.keep_separate', 'sailor',
  '0e694abb-d4e1-4cd5-b306-df873651d5b1'::uuid,
  'Muhammad Hikmy Qhalif b. Mohd Hafiz / Nur Damia Binti Khairul Qahhar',
  'Confirmed these are different sailors.',
  jsonb_build_object('pairKey', '0e694abb-d4e1-4cd5-b306-df873651d5b1|8c161009-f875-411d-8935-52f9f153ffeb', 'reason', 'Distinct Malaysian sailors sharing sail number MAS 373.'),
  'daily_audit_20261119', clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log
  WHERE action = 'sailors.duplicates.keep_separate'
    AND details->>'pairKey' = '0e694abb-d4e1-4cd5-b306-df873651d5b1|8c161009-f875-411d-8935-52f9f153ffeb'
);

-- ============================================================================
-- 6. (4.4) RESULT IMPORT MONITORS HOUSEKEEPING
-- ============================================================================

-- Mark Japan Youth Worlds Selection Regatta 2026 as reviewed (all 8 sheets published)
UPDATE public.result_import_monitors
SET report = jsonb_set(jsonb_set(COALESCE(report, '{}'::jsonb), '{status}', '"reviewed"'::jsonb), '{pdfCorroboration}', '"verified"'::jsonb)
WHERE event_id = 'dd16f02b-2b0a-48bd-b058-5b5ee9f39b11'::uuid;

-- Mark 22nd Botchan Cup 2026 as reviewed (all 4 sheets published)
UPDATE public.result_import_monitors
SET report = jsonb_set(jsonb_set(COALESCE(report, '{}'::jsonb), '{status}', '"reviewed"'::jsonb), '{pdfCorroboration}', '"verified"'::jsonb)
WHERE event_id = '8d8bbdc1-a75a-4d3b-ab7c-275bc078b6b9'::uuid;

-- Mark X-15 World Championships 2026 as reviewed (all 5 sheets published on 23eastevents.com)
UPDATE public.result_import_monitors
SET event_url = 'https://23eastevents.com/results/2026_X15Worlds_SeniorMen.html',
    report = jsonb_set(jsonb_set(COALESCE(report, '{}'::jsonb), '{status}', '"reviewed"'::jsonb), '{pdfCorroboration}', '"not_found_in_checked_pages"'::jsonb)
WHERE event_id = '25eaa021-d579-4db6-adef-8450d57ca77f'::uuid;

-- Add 2026 All Japan ILCA 4 / 6 / 7 Championships (Nov 20-23) to result_import_monitors
INSERT INTO public.result_import_monitors (event_id, event_url, enabled)
VALUES ('8f4204d1-c12e-5f93-9c88-e87f3b890a21'::uuid, 'https://www.laserjapan.org/archives/category/infomation/raceresult', true)
ON CONFLICT (event_id) DO UPDATE
SET event_url = EXCLUDED.event_url, enabled = true;

COMMIT;

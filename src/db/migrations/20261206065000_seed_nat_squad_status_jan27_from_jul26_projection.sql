-- Migration: 20261206065000_seed_nat_squad_status_jan27_from_jul26_projection.sql
-- Description: Seed sailors.nat_squad_status_jan_27 from the Jul–Dec 2026
--              Gold Fleet "Proj. Squad Jan 27" calculation (16 Nat A + 16 Nat B).
--              Admins can subsequently edit actual Jan 2027 squad status via
--              the rankings board inline selector or /admin Sailors.

BEGIN;

-- Nat A (16 sailors: top 8 M + top 8 F from Jul–Dec 2026 Gold ranking, <=15 in 2027, SGP, >=2 starts)
UPDATE public.sailors
SET
  nat_squad_status_jan_27 = 'Nat A',
  updated_at = clock_timestamp()
WHERE id IN (
  'bd4018cd-2bd7-4a5d-bf15-5ea37f71ef21', -- Alyssa Wong Li Lin (F, 3)
  '3310f5f2-8b8e-4f71-9ad7-2e03f1202cd9', -- Kevin Ho Jun Yi (M, 9)
  '1acfd3b9-1a1e-4312-8037-0b02e57622f5', -- Anya Alessia Zahedi (F, 10)
  'f6fdc628-334e-4b4c-80d0-137741381922', -- Ashlyn Tham Yan Lin (F, 10)
  '85b13b47-1e45-462b-b214-870e38a706c9', -- Nathaniel Kaiden Ng (M, 12)
  '20a011f0-320f-4c70-86e4-660de7a7438e', -- Elijah Ong (M, 18)
  'bd38a1f4-5a06-4b4d-a92c-c73d51266b6c', -- Darian Huang (M, 23)
  '2e6a637e-e182-41c3-b6b9-33a89fb0090e', -- Kyle Jeremy Soh Zhi Jun (M, 24)
  '8970d5bb-30d1-48ab-88f2-3003bc0efbfd', -- Ng Kai Zhe Timothy (M, 24)
  '5439be9a-9c0f-455f-80e5-9ea30658aa2e', -- Ethan Low Zhi Ren (M, 25)
  'c5cabcd3-8962-4c14-aa93-f8b754908fc0', -- Jedd Lam Zhi Hao (M, 25)
  '0210e990-5406-42dc-b0de-e9a9ac7ca272', -- Teo Rui Ling (F, 46)
  '122fd80b-c96b-43ea-b6b1-8860bc60e3a1', -- Nicole Wong Jing Chen (F, 48)
  '0d971067-83db-4e61-b1d4-c4122e74d33b', -- Jaye Low Xi En (F, 48)
  '59729500-d864-4394-888d-30e4adda5557', -- Lim Rui Xuan Lavene (F, 50)
  '243d158e-38d3-4b9c-8a92-edf468d0719b'  -- Kaelyn Dayna Soh Zhi Yi (F, 51)
);

-- Nat B (16 sailors: age 13 / 12 / <=11 buckets from remaining Jul–Dec 2026 Gold ranking)
UPDATE public.sailors
SET
  nat_squad_status_jan_27 = 'Nat B',
  updated_at = clock_timestamp()
WHERE id IN (
  'ca9d6a05-61c6-4fd1-ba51-2482ce21e2a6', -- Padmaeja Rajakanth (F, 57)
  '8c1ef4d7-ccc9-422e-b921-8f5b30125329', -- Tan En Ting, Kirsten (F, 57)
  'cc440855-238a-49c6-972b-c5dee8cc586f', -- Edrei Ong En Xu (M, 61)
  '7da044cf-8d59-4547-84a7-05d5a737f8e2', -- Jeremiah Ong Rui Feng (M, 63)
  '7bead077-410f-4f39-9d90-16664ae81c81', -- Mikaela Hui Ting Wong (F, 64)
  '122e6875-e9e7-4ea3-9989-8049f67f373e', -- Rachel Lim Qian Hui (F, 64)
  '35ca0452-cc45-4115-846c-f47377335437', -- Joshua Zhi Kai Tan (M, 64)
  '6adf9146-b88d-41f9-aa69-43ee63af736b', -- Tan Qi (F, 67)
  '165560d0-d029-4580-bc7e-5b7e46cd2b20', -- Chiang Zhiyi Aaron (M, 85)
  '434b1159-f466-49dc-b20c-aef801b6350a', -- Dan Toh Guan You (M, 86)
  '7d04fd25-e8e7-453b-bb27-d5936262b9fd', -- Meera Srihari (F, 95)
  '8f3409cf-5476-4d8a-89ef-4e0b8b86cfd9', -- Chow Yi Min, Yvette (F, 101)
  '615b7b93-cbf3-4f4f-8fe4-e5ce701ba424', -- Abby Yan Ying Chen (F, 103)
  '1a887b11-45b2-4ec6-a8a9-91f81663ba57', -- Chen-Yi Kai (M, 135)
  'f7ba11d8-a9b5-46f4-9631-0ee14da57c90', -- Poh Hao Xuan Euan (M, 139)
  '8f32febd-325c-40b7-9096-064bea31cb7f'  -- Matthias Kai Lun Lee (M, 147)
);

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
) VALUES (
  'season.seed_squad_jan27',
  'ranking_season',
  '00000000-0000-0000-0000-000000000000',
  'Jan–Jun 2027 National Squad (from Jul–Dec 2026 Projection)',
  'Seeded nat_squad_status_jan_27 for 16 Nat A and 16 Nat B sailors from Jul–Dec 2026 Gold Proj. Squad Jan 27.',
  '{"nat_a": 16, "nat_b": 16}'::jsonb,
  'migration_20261206065000',
  clock_timestamp()
);

COMMIT;

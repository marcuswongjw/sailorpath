-- Migration: 20270102105000_sync_2027_1h_sg_gold_fleet_to_ssf.sql
-- Description:
--   Sync Jan–Jun 2027 SG Optimist Gold Fleet roster to the official SSF 2027 1H
--   Gold ranking (100 sailors: 86 retained + 14 promoted from 2026 2H Silver):
--   1) Drop 5 additional Gold sailors absent from SSF 2027 1H Gold effective 2027-01-01.
--   2) Restore 2 Gold sailors retained on SSF 2027 1H Gold (cleared 2027-01-01 drop_date).
--   3) Promote 3 additional Silver sailors (#12–#14 in 2026 2H Silver) to Gold effective 2027-01-01.

BEGIN;

-- 1. Drop 5 Gold sailors absent from SSF 2027 1H Gold effective 2027-01-01
UPDATE public.sailors
SET
  drop_date = '2027-01-01',
  updated_at = clock_timestamp()
WHERE id IN (
  '4119a66c-a149-446c-ac98-719ce8fe1b1b', -- Dylan Yue Teng Goh (2026 2H Gold #32)
  '2bef1064-0ac4-4ff0-80e0-c3d6e96979e7', -- Tan Herng Yee (2026 2H Gold #43)
  'ff1b3505-26b9-4245-8207-2a84a26ef1e1', -- Su Yuan (2026 2H Gold #75)
  '3fc96893-9b7d-4c97-9c64-3c7086f077ea', -- Seah Yong Zhen Denzel (2026 2H Gold #88)
  '4c9f1855-72aa-4ff1-9740-362841b88ff7'  -- Teo Shen Jie (2026 2H Gold #94)
)
AND (drop_date IS NULL OR drop_date > '2027-01-01');

-- 2. Restore 2 Gold sailors retained by SSF on the 2027 1H Gold ranking
UPDATE public.sailors
SET
  drop_date = NULL,
  updated_at = clock_timestamp()
WHERE id IN (
  '6fcfad59-8290-463d-9575-5c28256a5f28', -- Fong Luke Tin (SSF 2027 1H Gold #80)
  '501d176d-0dfd-41fd-834e-cb7ee6e925d3'  -- Matthew Chiam Qin Hao (SSF 2027 1H Gold #83)
)
AND drop_date = '2027-01-01';

-- 3. Promote 3 additional Silver sailors (#12–#14 in 2026 2H Silver) to Gold effective 2027-01-01
UPDATE public.sailors
SET
  gold_entry_date = '2027-01-01',
  current_fleet = COALESCE(NULLIF(trim(current_fleet), ''), 'Series'),
  drop_date = NULL,
  updated_at = clock_timestamp()
WHERE id IN (
  '027aca92-1839-451a-82a9-6d1bf40a11be', -- 12. Henry Shayan Mittelhauser (2026 2H Silver Best 3: 23)
  '0d2c1b34-d31f-41d2-9696-d694cb8a66a6', -- 13. Hongren Wang (2026 2H Silver Best 3: 29)
  '6e3b13e6-3c6e-4bf1-a688-814395bbeca7'  -- 14. Skyler Kang (2026 2H Silver Best 3: 31)
);

-- 4. Audit log (idempotent on source)
INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'season.sync_2027_1h_gold_to_ssf',
  'ranking_season',
  '00000000-0000-0000-0000-000000000000',
  'Jan–Jun 2027 SG Optimist Gold Fleet Sync (SSF Official)',
  'Synced Jan–Jun 2027 Gold Fleet roster to SSF official 2027 1H ranking: dropped 5 additional sailors (Dylan Yue Teng Goh, Tan Herng Yee, Su Yuan, Seah Yong Zhen Denzel, Teo Shen Jie), restored 2 retained sailors (Fong Luke Tin, Matthew Chiam Qin Hao), and promoted 3 additional Silver sailors (#12 Henry Shayan Mittelhauser, #13 Hongren Wang, #14 Skyler Kang) to keep Gold at 100 sailors (86 retained + 14 promoted).',
  '{"dropped_additional": 5, "restored_retained": 2, "promoted_additional": 3, "effective_date": "2027-01-01", "total_gold": 100, "retained_gold": 86, "promoted_silver": 14}'::jsonb,
  'migration_20270102105000',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE source = 'migration_20270102105000'
);

COMMIT;

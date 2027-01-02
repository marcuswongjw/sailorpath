-- Migration: 20270102111500_sync_2027_1h_sg_silver_fleet_to_ssf.sql
-- Description:
--   Sync Jan–Jun 2027 SG Optimist Silver Fleet roster to the official SSF 2027 1H
--   Silver ranking (56 sailors):
--   1) Restore 2 SG Silver sailors previously marked Guest:
--      - Goh Siak Yiak Ian (SSF #12): set current_fleet = 'Series', club = 'SAF Yacht Club',
--        and clear stale dob = '2009-01-01' inherited from the older ILCA sailor Ian Goh.
--      - Dylan Cheng (SSF #48): set current_fleet = 'Series'.
--   2) Mark 6 visiting/foreign sailors as current_fleet = 'Guest' (and clear silver_entry_date),
--      and restore Khairul Adam Bin Khairulnizam's nationality to 'MAS'.
--   (Yahe Wang's gender is intentionally left unchanged for monitoring in future regattas.)

BEGIN;

-- 1a. Restore Goh Siak Yiak Ian to SG Series Silver, fix club, clear wrong 2009 DOB
UPDATE public.sailors
SET
  current_fleet = 'Series',
  club = 'SAF Yacht Club',
  dob = CASE WHEN dob = '2009-01-01' THEN NULL ELSE dob END,
  drop_date = NULL,
  updated_at = clock_timestamp()
WHERE id = 'acba22d7-62e5-4da9-8fe1-237f264d2fc7';

-- 1b. Restore Dylan Cheng to SG Series Silver
UPDATE public.sailors
SET
  current_fleet = 'Series',
  drop_date = NULL,
  updated_at = clock_timestamp()
WHERE id = 'ffb4fd29-b27b-4922-9dc1-60020ae79efa';

-- 2a. Mark 5 visiting foreign sailors (CHN / THA) as Guest
UPDATE public.sailors
SET
  current_fleet = 'Guest',
  silver_entry_date = NULL,
  updated_at = clock_timestamp()
WHERE id IN (
  '36728c68-ca5e-4a66-99d7-0f51977c6c4e', -- Changqi Tao (CHN, Wuxi Schonst Sailing Club)
  'd28f2f5d-eeb4-4d4a-8c4e-a8614e190b70', -- Yiyi Wu (CHN, Wuxi Schonst Sailing Club)
  '47b98dfe-5f9d-4ee5-8188-494a4115633c', -- Vincent Ni (CHN, Wuxi Schonst Sailing Club)
  'a4efed69-2d40-49e9-9e4b-9c3189a2cdb3', -- Henry Ji (CHN, Wuxi Schonst Sailing Club)
  '8a200ad6-5c43-4b86-97bb-d0905a158577'  -- Theerakan Klaysomboon (THA, ACDC.SC)
);

-- 2b. Mark Khairul Adam Bin Khairulnizam (MAS 9123, KSA) as Guest and restore nationality = 'MAS'
UPDATE public.sailors
SET
  current_fleet = 'Guest',
  nationality = 'MAS',
  silver_entry_date = NULL,
  updated_at = clock_timestamp()
WHERE id = '5ebb1878-2c04-4f90-b5e7-d01c6ae59ee3';

-- 3. Audit log (idempotent on source)
INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
)
SELECT
  'season.sync_2027_1h_silver_to_ssf',
  'ranking_season',
  '00000000-0000-0000-0000-000000000000',
  'Jan–Jun 2027 SG Optimist Silver Fleet Sync (SSF Official)',
  'Synced Jan–Jun 2027 Silver Fleet roster to SSF official 2027 1H ranking (56 sailors): restored Goh Siak Yiak Ian (Series, SAF Yacht Club, cleared wrong 2009 DOB) and Dylan Cheng (Series); marked 6 visiting sailors as Guest (Changqi Tao, Yiyi Wu, Vincent Ni, Henry Ji, Khairul Adam Bin Khairulnizam with nationality restored to MAS, and Theerakan Klaysomboon).',
  '{"restored_series": 2, "marked_guest": 6, "nationality_fixed": ["5ebb1878-2c04-4f90-b5e7-d01c6ae59ee3"], "total_silver": 56}'::jsonb,
  'migration_20270102111500',
  clock_timestamp()
WHERE NOT EXISTS (
  SELECT 1 FROM public.admin_change_log WHERE source = 'migration_20270102111500'
);

COMMIT;

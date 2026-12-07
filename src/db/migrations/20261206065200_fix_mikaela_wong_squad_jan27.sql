-- Migration: 20261206065200_fix_mikaela_wong_squad_jan27.sql
-- Description: Set nat_squad_status_jan_27 = 'Nat B' for Mikaela Hui Ting Wong
--              (correcting UUID 7bead077-410f-4f39-9d90-16664ae8e81c).

UPDATE public.sailors
SET
  nat_squad_status_jan_27 = 'Nat B',
  updated_at = clock_timestamp()
WHERE id = '7bead077-410f-4f39-9d90-16664ae8e81c';

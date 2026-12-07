-- Migration: 20261205231000_promote_11th_silver_sailor_axel_lin.sql
-- Description: Promote the 11th-ranked Silver fleet sailor (Axel Lin, Best 3 = 19)
--              to Optimist Gold effective 2027-01-01 so promotions match the 11 drops
--              and keep the Jan–Jun 2027 Gold Fleet at 100 sailors.

BEGIN;

UPDATE public.sailors
SET
  gold_entry_date = '2027-01-01',
  current_fleet = COALESCE(NULLIF(trim(current_fleet), ''), 'Series'),
  drop_date = NULL,
  updated_at = clock_timestamp()
WHERE id = 'c68d9ae2-4456-46bb-a733-cc027c1cefb2'; -- 11. Axel Lin (Best 3: 19)

INSERT INTO public.admin_change_log (
  action, entity_type, entity_id, entity_label, summary, details, source, created_at
) VALUES (
  'season.promote_11th_silver_2027_jan_jun',
  'ranking_season',
  '00000000-0000-0000-0000-000000000000',
  'Jan–Jun 2027 Singapore Season Preparation (11th Promotion)',
  'Promoted 11th-ranked Jul–Dec 2026 Silver sailor Axel Lin to Gold effective 2027-01-01 to match the 11 Gold drops (100 Gold sailors total).',
  '{"sailor_id": "c68d9ae2-4456-46bb-a733-cc027c1cefb2", "sailor_name": "Axel Lin", "effective_date": "2027-01-01", "promoted_total": 11}'::jsonb,
  'migration_20261205231000',
  clock_timestamp()
);

COMMIT;

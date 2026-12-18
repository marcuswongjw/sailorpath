-- ILCA 4 database hygiene migration:
-- 1. Add lookup index on sailors.sail_number_ilca4.
-- 2. Backfill sailors.sail_number_ilca4 from each sailor's latest ILCA 4 regatta_results.entry_sail_number.
-- 3. Publish 2 verified 2025 Malaysian ILCA 4 regatta sheets stuck in non-enum status = 'verified'.

CREATE INDEX IF NOT EXISTS sailors_sail_number_ilca4_idx
  ON public.sailors (sail_number_ilca4);

WITH latest_ilca4_sail AS (
  SELECT DISTINCT ON (rr.sailor_id)
    rr.sailor_id,
    trim(rr.entry_sail_number) AS latest_sail_number
  FROM public.regatta_results rr
  JOIN public.regattas r ON r.id = rr.regatta_id
  WHERE r.boat_class = 'ILCA 4'
    AND rr.entry_sail_number IS NOT NULL
    AND trim(rr.entry_sail_number) <> ''
  ORDER BY rr.sailor_id, r.date DESC, rr.id DESC
)
UPDATE public.sailors s
SET
  sail_number_ilca4 = l.latest_sail_number,
  updated_at = NOW()
FROM latest_ilca4_sail l
WHERE s.id = l.sailor_id
  AND (s.sail_number_ilca4 IS NULL OR trim(s.sail_number_ilca4) = '');

UPDATE public.regattas
SET
  status = 'published',
  updated_at = NOW()
WHERE slug IN (
  '39th-msa-nsc-milo-national-open-championship-2025-ilca-4-men',
  '39th-msa-nsc-milo-national-open-championship-2025-ilca-4-women'
)
  AND boat_class = 'ILCA 4'
  AND status = 'verified';

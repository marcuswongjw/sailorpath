-- Normalize legacy boat_class casing across regattas and regatta_events.classes
-- Ensures consistent canonical casing for iQFOiL, WingFoil, and Windfoil.

UPDATE regattas
SET boat_class = 'iQFOiL', updated_at = now()
WHERE boat_class = 'iQFoil';

UPDATE regattas
SET boat_class = 'WingFoil', updated_at = now()
WHERE boat_class = 'Wingfoil';

UPDATE regattas
SET boat_class = 'Windfoil', updated_at = now()
WHERE boat_class = 'WindFoil';

UPDATE regatta_events e
SET classes = sub.normalized_classes,
    updated_at = now()
FROM (
  SELECT
    re.id,
    COALESCE(
      (
        SELECT jsonb_agg(elem ORDER BY first_ord)
        FROM (
          SELECT
            CASE value
              WHEN 'iQFoil' THEN 'iQFOiL'
              WHEN 'Wingfoil' THEN 'WingFoil'
              WHEN 'WindFoil' THEN 'Windfoil'
              ELSE value
            END AS elem,
            MIN(ord) AS first_ord
          FROM jsonb_array_elements_text(re.classes) WITH ORDINALITY AS t(value, ord)
          GROUP BY 1
        ) dedup
      ),
      '[]'::jsonb
    ) AS normalized_classes
  FROM regatta_events re
  WHERE jsonb_typeof(re.classes) = 'array'
    AND (
      re.classes ? 'iQFoil'
      OR re.classes ? 'Wingfoil'
      OR re.classes ? 'WindFoil'
    )
) sub
WHERE e.id = sub.id;

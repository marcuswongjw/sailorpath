-- Correct 8 foreign ILCA 4 sailors mis-tagged as SGP (nationality_from_sail = true)
-- whose official ILCA 4 sail numbers and national-association clubs confirm CHN (CYA) or THA (YRAT).

UPDATE public.sailors
SET
  nationality = 'CHN',
  nationality_from_sail = false,
  updated_at = NOW()
WHERE id IN (
  '73569ef7-6cdf-4bf6-894d-8d6ce2e9ea6b', -- Bingnan Li (CHN 220428, CYA)
  '55cc12bf-492e-4067-a154-19bfd68e3b9d', -- Haoying He (CHN 220078, CYA)
  'cd54414f-3108-4f1f-87c7-45b12ba3b4d9', -- Jiale Yang (CHN 220808, CYA)
  '38849cd4-7f1d-4567-8118-050b46c89ca6', -- Keyin Ren (CHN 226328, CYA)
  '422049de-c8a8-4b8f-9505-e0fce3fdd86a', -- Lixin Wei (CHN 220055, CYA)
  '0b38013a-9d6f-484e-8021-fe864f35a8ff'  -- Yuan Feng (CHN 220505, CYA)
)
  AND nationality = 'SGP'
  AND nationality_from_sail = true;

UPDATE public.sailors
SET
  nationality = 'THA',
  nationality_from_sail = false,
  updated_at = NOW()
WHERE id IN (
  '735e74cd-7ea1-473f-bd4f-c181e97fa781', -- Darwin Hsu (THA225985, YRAT)
  '4bd6cf62-ca39-4324-8fe8-8bd5b6573ef8'  -- Prin Subying (THA 222687, YRAT)
)
  AND nationality = 'SGP'
  AND nationality_from_sail = true;

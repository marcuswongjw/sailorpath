-- Reconcile sailors.ilca4_national_list against the official 70-sailor SSF ILCA 4 National Ranking list (Dec 2026):
-- 1. Enable ilca4_national_list = true for 5 existing matched sailors (Damien Huang, Arun John Behl, Jade Yeh Zi Yu, Zachary Low Zhi En, Morris Bugel).
-- 2. Add alias 'Morris Beugel' and gender = 'M' for Morris Bugel.
-- 3. Insert #69 Tristan Tham Zheng Qi (Changi Sailing Club, SGP, M) with ilca4_national_list = true.
-- 4. Disable ilca4_national_list = false for 17 sailors no longer on the current 70-sailor SSF list (10 foreign guests + 7 inactive/graduated SGP sailors).

UPDATE public.sailors
SET
  ilca4_national_list = true,
  updated_at = NOW()
WHERE id IN (
  '644b1498-1f04-4e1e-b7a0-f2bd29f874d7', -- Damien Huang (#29)
  'c3a8a655-b076-4d42-bcac-442d764e9fa7', -- Arun John Behl (#57)
  'b644dd47-331b-4452-be98-e4b8815c4186', -- Jade Yeh Zi Yu (#60)
  '4a731554-00dc-4ff3-8a80-86ea66378be8', -- Zachary Low Zhi En (#64)
  '9e1ce58b-035c-469f-a51b-c8ea8cc613f7'  -- Morris Bugel / Beugel (#68)
);

UPDATE public.sailors
SET
  gender = COALESCE(NULLIF(trim(gender), ''), 'M'),
  updated_at = NOW()
WHERE id = '9e1ce58b-035c-469f-a51b-c8ea8cc613f7';

INSERT INTO public.sailor_aliases (sailor_id, alias_name)
VALUES ('9e1ce58b-035c-469f-a51b-c8ea8cc613f7', 'Morris Beugel')
ON CONFLICT DO NOTHING;

INSERT INTO public.sailors (
  id, name, handle, sail_number, sail_number_ilca4, ilca4_national_list,
  club, nationality, gender, created_at, updated_at
) VALUES (
  'a11e2612-0069-5000-8000-000000001626',
  'Tristan Tham Zheng Qi',
  'tristan-tham-zheng-qi-sgp',
  'TBC',
  NULL,
  true,
  'Changi Sailing Club',
  'SGP',
  'M',
  NOW(),
  NOW()
) ON CONFLICT (id) DO UPDATE SET
  ilca4_national_list = true,
  updated_at = NOW();

UPDATE public.sailors
SET
  ilca4_national_list = false,
  updated_at = NOW()
WHERE id IN (
  '75f10506-9163-486d-858a-27730adc0d47', -- Ruiqiao Bu
  'd41014b8-67ad-4e56-9e87-55d51612d5a8', -- Preet Siwal (IND)
  'b9f10a70-b588-40b0-bb05-97116e5278df', -- Ethan Goy
  '3b802239-ec10-402e-8ced-5499c5a1ea57', -- Misa Lim Laurie (USA)
  '65696312-8374-428b-85ef-e46dfbaafc40', -- Aastha Pandey (IND)
  '4dadff72-b3fe-4c5e-9b30-fbb6a47b25f5', -- Vasu Chandrawanshi (IND)
  '52b4742c-b3f5-4667-8e44-fabd5c0a9fae', -- Nicholas Jiang En Ng
  '448629c9-4150-4b57-a991-2721ad070d18', -- Mahi Verma (IND)
  'c3964c71-ae91-4215-91e4-f035597ccf14', -- Tulsi Patle (IND)
  'bfad6ebf-0948-4bf2-b65e-8cc8bccb7824', -- Judy Zhang Sudjana
  '55b6a2bc-3e2e-4ec6-adb3-4e849d8c8380', -- Thanaporn Phokaew (THA)
  'e164bdfd-0bbc-46fd-8f2b-46570366aacf', -- Lukas Kiesselbach (GER)
  '37d98dd9-3749-45ce-8195-c1b9cce74f60', -- Nicholette Lee Wee Wen
  '97297f2f-45a3-4a42-bb8b-7de07d9a5cde', -- Febe Wong Qi Ke
  '1161a90f-29b8-44cb-9b89-35b81011b2b8', -- Pailin Jaroenpon (THA)
  '511e15d5-2823-47e3-b915-7e398bcc1ae8', -- Germaine Sim
  '8663b84c-2a24-4fc7-ab61-6598b3ff1fa3'  -- Pacharapol Rumvisai (THA)
);

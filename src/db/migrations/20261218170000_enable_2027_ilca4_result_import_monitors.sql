-- Enable result_import_monitors on all upcoming 2027 ILCA 4 calendar events.
INSERT INTO public.result_import_monitors (event_id, event_url, enabled)
SELECT
  re.id,
  COALESCE(NULLIF(trim(re.nor_url), ''), NULLIF(trim(re.registration_url), '')),
  true
FROM public.regatta_events re
WHERE re.start_date >= '2027-01-01'
  AND re.classes::text ILIKE '%ILCA 4%'
ON CONFLICT (event_id) DO UPDATE SET
  event_url = COALESCE(NULLIF(trim(result_import_monitors.event_url), ''), EXCLUDED.event_url),
  enabled = true;

-- Merge 50th Trofeo Torboli 2026 Gold/Silver/Bronze Optimist flights into one 184-boat overall fleet
-- Gold (1-61), Silver (62-122), Bronze (123-184); Cadets (55 boats) stays separate.
BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '60s';

DO $$
DECLARE
  v_gold uuid;
  v_silver uuid;
  v_bronze uuid;
  v_cnt int;
  v_min int;
  v_max int;
BEGIN
  SELECT id INTO v_gold FROM public.regattas WHERE slug = '50th-trofeo-torboli-2026-optimist-gold';
  SELECT id INTO v_silver FROM public.regattas WHERE slug = '50th-trofeo-torboli-2026-optimist-silver';
  SELECT id INTO v_bronze FROM public.regattas WHERE slug = '50th-trofeo-torboli-2026-optimist-bronze';

  IF v_gold IS NOT NULL AND v_silver IS NOT NULL AND v_bronze IS NOT NULL THEN
    UPDATE public.regatta_results
    SET evidence_notes = 'Flight: Gold Fleet (rank ' || rank || '/61 in Gold). ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_gold;

    UPDATE public.regatta_results
    SET regatta_id = v_gold,
        rank = rank + 61,
        evidence_notes = 'Flight: Silver Fleet (rank ' || rank || '/61 in Silver). ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_silver;

    UPDATE public.regatta_results
    SET regatta_id = v_gold,
        rank = rank + 122,
        evidence_notes = 'Flight: Bronze Fleet (rank ' || rank || '/62 in Bronze). ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_bronze;

    DELETE FROM public.regattas WHERE id IN (v_silver, v_bronze);

    UPDATE public.regattas
    SET slug = '50th-trofeo-torboli-2026-optimist',
        name = '50th Trofeo Torboli 2026 — Optimist',
        division = 'Open',
        total_fleet_size = 184,
        race_count = 9,
        schedule_notes = 'Combined Optimist fleet (184 boats across Gold 1–61, Silver 62–122, Bronze 123–184; Gold & Silver sailed 9 races, Bronze sailed 8 races). Fraglia Vela Riva official PDF (RRS Doc 213016).',
        updated_at = now()
    WHERE id = v_gold;

    SELECT count(*), min(rank), max(rank) INTO v_cnt, v_min, v_max
    FROM public.regatta_results WHERE regatta_id = v_gold;
    IF v_cnt != 184 OR v_min != 1 OR v_max != 184 THEN
      RAISE EXCEPTION '50th Trofeo Torboli 2026 merge check failed: count=% min=% max=%', v_cnt, v_min, v_max;
    END IF;
  END IF;
END $$;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source)
SELECT 'regatta.merge_flights', 'regatta_event', id, name, 'Merged Gold/Silver/Bronze Optimist flights into one 184-boat fleet.', jsonb_build_object('note', 'Ranks offset continuously: Gold 1-61, Silver 62-122, Bronze 123-184; original flight ranks preserved in evidence_notes.'), 'torboli-2026-merge-optimist-flights-2026-12-28'
FROM public.regatta_events WHERE slug = '50th-trofeo-torboli-2026'
AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'torboli-2026-merge-optimist-flights-2026-12-28');

COMMIT;

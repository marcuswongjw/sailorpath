-- Merge Gold/Silver/Bronze Optimist flights into one overall fleet per Euromed edition
-- 26th MAPFRE Euromed 2026: Gold (1-52) + Silver (53-104) + Bronze (105-155) = 155 boats
-- 25th MAPFRE Euromed 2025: Gold (1-54) + Silver (55-107) = 107 boats
BEGIN;
SET LOCAL lock_timeout = '8s';
SET LOCAL statement_timeout = '60s';

DO $$
DECLARE
  v_2026_gold uuid;
  v_2026_silver uuid;
  v_2026_bronze uuid;
  v_2025_gold uuid;
  v_2025_silver uuid;
  v_cnt int;
  v_min int;
  v_max int;
BEGIN
  -- === 2026 ===
  SELECT id INTO v_2026_gold FROM public.regattas WHERE slug = 'euromed-2026-optimist-gold';
  SELECT id INTO v_2026_silver FROM public.regattas WHERE slug = 'euromed-2026-optimist-silver';
  SELECT id INTO v_2026_bronze FROM public.regattas WHERE slug = 'euromed-2026-optimist-bronze';

  IF v_2026_gold IS NOT NULL AND v_2026_silver IS NOT NULL AND v_2026_bronze IS NOT NULL THEN
    UPDATE public.regatta_results
    SET evidence_notes = 'Flight: Gold Fleet. ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_2026_gold;

    UPDATE public.regatta_results
    SET regatta_id = v_2026_gold,
        evidence_notes = 'Flight: Silver Fleet. ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_2026_silver;

    UPDATE public.regatta_results
    SET regatta_id = v_2026_gold,
        evidence_notes = 'Flight: Bronze Fleet. ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_2026_bronze;

    DELETE FROM public.regattas WHERE id IN (v_2026_silver, v_2026_bronze);

    UPDATE public.regattas
    SET slug = 'euromed-2026-optimist',
        name = '26th MAPFRE Euromed 2026 — Optimist',
        division = 'Open',
        total_fleet_size = 155,
        schedule_notes = 'Combined Optimist Senior/Cadet fleet (155 boats across Gold 1–52, Silver 53–104, Bronze 105–151). Official final results exported 20 Dec 2026 from euromed2026.madmin.app.',
        updated_at = now()
    WHERE id = v_2026_gold;

    SELECT count(*), min(rank), max(rank) INTO v_cnt, v_min, v_max
    FROM public.regatta_results WHERE regatta_id = v_2026_gold;
    IF v_cnt != 155 OR v_min != 1 OR v_max != 151 THEN
      RAISE EXCEPTION 'Euromed 2026 Optimist merge check failed: count=% min=% max=%', v_cnt, v_min, v_max;
    END IF;
  END IF;

  -- === 2025 ===
  SELECT id INTO v_2025_gold FROM public.regattas WHERE slug = 'euromed-2025-optimist-gold';
  SELECT id INTO v_2025_silver FROM public.regattas WHERE slug = 'euromed-2025-optimist-silver';

  IF v_2025_gold IS NOT NULL AND v_2025_silver IS NOT NULL THEN
    UPDATE public.regatta_results
    SET evidence_notes = 'Flight: Gold Fleet (rank ' || rank || '/54 in Gold). ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_2025_gold;

    UPDATE public.regatta_results
    SET regatta_id = v_2025_gold,
        rank = rank + 54,
        evidence_notes = 'Flight: Silver Fleet (rank ' || rank || '/53 in Silver). ' || COALESCE(evidence_notes, ''),
        updated_at = now()
    WHERE regatta_id = v_2025_silver;

    DELETE FROM public.regattas WHERE id = v_2025_silver;

    UPDATE public.regattas
    SET slug = 'euromed-2025-optimist',
        name = '25th MAPFRE Euromed 2025 — Optimist',
        division = 'Open',
        total_fleet_size = 107,
        schedule_notes = 'Combined Optimist fleet (107 boats across Gold 1–54, Silver 55–107). Official MYSC Sailwave results (Euromed2025.htm, 21 Dec 2025).',
        updated_at = now()
    WHERE id = v_2025_gold;

    SELECT count(*), min(rank), max(rank) INTO v_cnt, v_min, v_max
    FROM public.regatta_results WHERE regatta_id = v_2025_gold;
    IF v_cnt != 107 OR v_min != 1 OR v_max != 107 THEN
      RAISE EXCEPTION 'Euromed 2025 Optimist merge check failed: count=% min=% max=%', v_cnt, v_min, v_max;
    END IF;
  END IF;
END $$;

INSERT INTO public.admin_change_log (action, entity_type, entity_id, entity_label, summary, details, source)
SELECT 'regatta.merge_flights', 'regatta_event', id, name, 'Merged Gold/Silver/Bronze Optimist flights into one overall fleet.', jsonb_build_object('note', 'Ranks offset continuously across final flights; original flight ranks preserved in evidence_notes.'), 'euromed-merge-optimist-flights-2026-12-22'
FROM public.regatta_events WHERE slug = '26th-mapfre-euromed-2026'
AND NOT EXISTS (SELECT 1 FROM public.admin_change_log WHERE source = 'euromed-merge-optimist-flights-2026-12-22');

COMMIT;

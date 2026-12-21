-- Activate 2026 Optimist Asian & Oceanian Championship in the live Asian & Oceania Optimist Index.
-- Single transaction, idempotent, audited in admin_change_log.
begin;
set local lock_timeout = '8s';
set local statement_timeout = '30s';

do $idx$
declare
  v_regatta_id uuid;
  v_entries int;
  v_mnas int;
  v_races int;
  v_before jsonb;
begin
  select id, race_count into v_regatta_id, v_races
  from regattas
  where slug = '2026-optimist-asian-oceanian-championship-overall'
    and status = 'published';

  if v_regatta_id is null then
    raise exception 'Published 2026 Asian & Oceanian sheet not found';
  end if;

  select count(*)::int, count(distinct nationality)::int
  into v_entries, v_mnas
  from regatta_results
  where regatta_id = v_regatta_id;

  if v_entries <> 131 or v_mnas <> 21 or v_races <> 10 then
    raise exception 'Unexpected 2026 sheet counts: entries=%, mnas=%, races=%', v_entries, v_mnas, v_races;
  end if;

  select to_jsonb(e) into v_before
  from asian_optimist_index_events e
  where e.id = '2026-iod-asian-oceanian'
  for update;

  if v_before is null then
    raise exception 'Index event 2026-iod-asian-oceanian not found';
  end if;

  update asian_optimist_index_events
  set
    name = '2026 Optimist Asian & Oceanian Championship',
    source_kind = 'sailorpath_regatta',
    venue = 'Colombo Port City, Sri Lanka',
    official_results_url = 'https://scoring.sailti.com/public/download/overall-datetime-pdf/11525/1/latest',
    official_results_source_name = '2026 Optimist Asian & Oceanian Championship — Final Overall Results (18 December 2026, 14:48:05).pdf',
    sailorpath_regatta_slug = '2026-optimist-asian-oceanian-championship-overall',
    regatta_slugs = ARRAY['2026-optimist-asian-oceanian-championship-overall'],
    result_status = 'verified',
    fleet_size = 131,
    race_count = 10,
    discard_count = 1,
    verified_mnas = 21,
    is_eligible = true,
    notes = 'Official final overall results imported (131 entries, 21 MNAs, 10 races, 1 discard); replaces 2025 edition under annual series rollover.',
    updated_at = now()
  where id = '2026-iod-asian-oceanian';

  if not exists(
    select 1 from admin_change_log
    where source = 'asian-optimist-2026-import-2026-12-20'
      and action = 'asian_index.activate_event'
      and entity_id = v_regatta_id
  ) then
    insert into admin_change_log(action, entity_type, entity_id, entity_label, summary, details, source)
    values(
      'asian_index.activate_event',
      'asian_optimist_index_event',
      v_regatta_id,
      '2026 Optimist Asian & Oceanian Championship',
      'Activated 2026 Optimist Asian & Oceanian Championship (Grade 150, 131 entries, 21 MNAs, 10 races) in Asian & Oceania Optimist Index.',
      jsonb_build_object(
        'indexEventId', '2026-iod-asian-oceanian',
        'regattaSlug', '2026-optimist-asian-oceanian-championship-overall',
        'fleetSize', 131,
        'verifiedMnas', 21,
        'raceCount', 10,
        'discardCount', 1,
        'before', v_before
      ),
      'asian-optimist-2026-import-2026-12-20'
    );
  end if;
end
$idx$;

commit;

-- Register 58th All Japan Optimist Sailing Championship 2026 in asian_optimist_index_events
-- so it replaces the 2025 edition under annual series rollover.
begin;
set local lock_timeout = '8s';
set local statement_timeout = '30s';

do $reg$
declare
  v_regatta_id uuid;
  v_rows int;
begin
  select r.id, (select count(*)::int from regatta_results rr where rr.regatta_id = r.id)
  into v_regatta_id, v_rows
  from regattas r
  where r.slug = '58th-all-japan-optimist-sailing-championship-2026'
    and r.status = 'published';

  if v_regatta_id is null or v_rows <> 90 then
    raise exception 'Expected published 58th All Japan 2026 regatta with 90 rows, got id=% rows=%', v_regatta_id, v_rows;
  end if;

  insert into asian_optimist_index_events (
    id, name, short_name, index_role, source_kind, host_country, host_noc,
    start_date, end_date, venue, official_results_url, official_results_source_name,
    sailorpath_regatta_slug, regatta_slugs, result_status, fleet_size, race_count,
    discard_count, verified_mnas, grade, is_worlds, is_eligible, notes, created_at, updated_at
  ) values (
    '58th-all-japan-optimist-2026',
    '58th All Japan Optimist Sailing Championship 2026',
    '2026 All Japan',
    'national_championship',
    'sailorpath_regatta',
    'Japan',
    'JPN',
    DATE '2026-11-20',
    DATE '2026-11-23',
    'Hayama Port, Kanagawa, Japan',
    'https://www.racingrulesofsailing.org/documents/217030',
    '2026全日本OP 最終成績 (58th All Japan Optimist Sailing Championship 2026)',
    '58th-all-japan-optimist-sailing-championship-2026',
    ARRAY['58th-all-japan-optimist-sailing-championship-2026'],
    'verified',
    90,
    4,
    1,
    3,
    40,
    false,
    true,
    '58th All Japan Optimist Sailing Championship (90 entries, 4 races, 1 discard); replaces 57th All Japan 2025 under annual series rollover.',
    now(),
    now()
  )
  on conflict (id) do update set
    name = excluded.name,
    short_name = excluded.short_name,
    sailorpath_regatta_slug = excluded.sailorpath_regatta_slug,
    regatta_slugs = excluded.regatta_slugs,
    result_status = excluded.result_status,
    fleet_size = excluded.fleet_size,
    race_count = excluded.race_count,
    discard_count = excluded.discard_count,
    verified_mnas = excluded.verified_mnas,
    grade = excluded.grade,
    is_eligible = excluded.is_eligible,
    notes = excluded.notes,
    updated_at = now();

  if not exists (
    select 1 from admin_change_log
    where source = 'asian-index-v2-2026-12-21'
      and action = 'asian_index.register_event'
      and entity_id = v_regatta_id
  ) then
    insert into admin_change_log(action, entity_type, entity_id, entity_label, summary, details, source)
    values (
      'asian_index.register_event',
      'asian_optimist_index_event',
      v_regatta_id,
      '58th All Japan Optimist Sailing Championship 2026',
      'Registered 58th All Japan Optimist Sailing Championship 2026 (90 entries, 4 races, 3 MNAs) in Asian & Oceania Optimist Index.',
      jsonb_build_object('indexEventId', '58th-all-japan-optimist-2026', 'regattaSlug', '58th-all-japan-optimist-sailing-championship-2026', 'fleetSize', 90, 'raceCount', 4),
      'asian-index-v2-2026-12-21'
    );
  end if;
end
$reg$;

commit;

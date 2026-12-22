-- Update 6th ILCA Asian & Open Championships 2026 racing dates (16–20 Dec 2026)
-- and set explicit Official Final Results status on all 5 published fleets.
begin;
set local lock_timeout = '8s';
set local statement_timeout = '30s';

do $fix$
declare
  v_event_id uuid;
  v_sheet_count int;
begin
  select id into v_event_id
  from regatta_events
  where slug = '6th-ilca-asian-championships-2026-pattaya'
  for update;

  if v_event_id is null then
    raise exception 'Parent event 6th-ilca-asian-championships-2026-pattaya not found';
  end if;

  update regatta_events
  set
    start_date = DATE '2026-12-16',
    end_date = DATE '2026-12-20',
    schedule_summary = 'Racing 16–20 December 2026 at Royal Varuna Yacht Club, Pattaya (registration & equipment inspection 11–15 December 2026).',
    updated_at = now()
  where id = v_event_id;

  update regattas
  set
    date = DATE '2026-12-16',
    end_date = DATE '2026-12-20',
    official_results_source_name = '6th ILCA Asian & Open Championships 2026 — Official Final Results PDF (Result-All-Class-Final.pdf, uploaded 22 Dec 2026)',
    schedule_notes = 'Official final results. Racing 16–20 Dec 2026 at Royal Varuna Yacht Club, Pattaya (registration & inspection 11–15 Dec 2026).',
    updated_at = now()
  where event_id = v_event_id;

  get diagnostics v_sheet_count = row_count;
  if v_sheet_count <> 5 then
    raise exception 'Expected 5 fleets for 6th ILCA Asian 2026, updated %', v_sheet_count;
  end if;

  if not exists (
    select 1 from admin_change_log
    where source = 'ilca-asian-2026-fixes-2026-12-22'
      and action = 'regatta.update_dates_and_final_status'
      and entity_id = v_event_id
  ) then
    insert into admin_change_log(action, entity_type, entity_id, entity_label, summary, details, source)
    values (
      'regatta.update_dates_and_final_status',
      'regatta_event',
      v_event_id,
      '6th ILCA Asian & Open Championships 2026',
      'Updated racing dates to 16–20 Dec 2026 and confirmed Official Final Results status across all 5 fleets.',
      jsonb_build_object('startDate', '2026-12-16', 'endDate', '2026-12-20', 'fleetsUpdated', v_sheet_count),
      'ilca-asian-2026-fixes-2026-12-22'
    );
  end if;
end
$fix$;

commit;

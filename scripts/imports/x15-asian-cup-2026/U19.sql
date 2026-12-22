-- Reviewed official result sheet. Full source fields remain in the manifest and evidence.
begin;
set local lock_timeout='8s';
set local statement_timeout='90s';
do $import$
declare
 m jsonb := $manifest${"officialSource":{"url":"https://x-15class.org/events/","title":"X-15 Asian Cup 2026 Thailand — U19 Class (Sailwave official results PDF, 20 Dec 2026 14:11)","type":"pdf","visuallyReviewed":true,"pdfCorroboration":true,"checkedOn":"2026-12-21","review":"User-supplied Sailwave results PDF visually verified. Nationalities read from flag icons (HKG, HKG, NOR, HKG). All 4 U19 Male rows, 3 races (R1-R3, 0 discards), codes, totals and nett totals reconciled.","status":"final results (Sailwave PDF stamped 14:11 20 Dec 2026)"},"event":{"slug":"x15-asian-cup-2026","name":"X-15 Asian Cup 2026","startDate":"2026-12-18","endDate":"2026-12-20","venue":"Amara Watersports Club, Jomtien, Pattaya, Thailand","organizer":"X-15 Class","classes":["X-15"],"geography":"THA","norUrl":"https://x-15class.org/events/","noticeBoardUrl":"https://wingfoil.or.jp/x-15-asian-championships-2026/","isSelectionTrial":false},"sheet":{"slug":"x15-asian-cup-2026-u19","name":"X-15 Asian Cup 2026 (U19)","boatClass":"X-15","division":"U19","raceCount":3,"totalFleetSize":4,"countsForRanking":false,"status":"published","scheduleNotes":"Official Sailwave PDF results (U19 Class — Male, 4 riders; 3 races: R1-R3, 0 discards). Outside Singapore national rankings."},"results":[{"rank":1,"name":"Mack Wong","officialName":"Mack Wong","sailOrBoardNumber":"11","nationality":"HKG","gender":"M","club":null,"sourceDivision":"U19 Class","ageGroup":"U19","grossScore":3.0,"nettScore":3.0,"races":[{"raceNumber":1,"score":1.0,"code":null,"discarded":false,"raw":"1.0"},{"raceNumber":2,"score":1.0,"code":null,"discarded":false,"raw":"1.0"},{"raceNumber":3,"score":1.0,"code":null,"discarded":false,"raw":"1.0"}],"sailorId":"983252bf-8a99-5f85-a6ea-837957551ac6","participants":[{"name":"Mack Wong","sailorId":"983252bf-8a99-5f85-a6ea-837957551ac6","role":"solo"}]},{"rank":2,"name":"Alvin Lo","officialName":"Alvin Lo","sailOrBoardNumber":"43","nationality":"HKG","gender":"M","club":null,"sourceDivision":"U19 Class","ageGroup":"U19","grossScore":6.0,"nettScore":6.0,"races":[{"raceNumber":1,"score":2.0,"code":null,"discarded":false,"raw":"2.0"},{"raceNumber":2,"score":2.0,"code":null,"discarded":false,"raw":"2.0"},{"raceNumber":3,"score":2.0,"code":null,"discarded":false,"raw":"2.0"}],"sailorId":"7709e1c5-db2b-59cb-bb23-10b53327db7a","participants":[{"name":"Alvin Lo","sailorId":"7709e1c5-db2b-59cb-bb23-10b53327db7a","role":"solo","newProfile":{"id":"7709e1c5-db2b-59cb-bb23-10b53327db7a","name":"Alvin Lo","handle":"alvinlo-x15","sailNumber":"","boardNumber":"43","club":null,"nationality":"HKG","gender":"M"}}],"newProfile":{"id":"7709e1c5-db2b-59cb-bb23-10b53327db7a","name":"Alvin Lo","handle":"alvinlo-x15","sailNumber":"","boardNumber":"43","club":null,"nationality":"HKG","gender":"M"}},{"rank":3,"name":"Idan Shubin","officialName":"Idan Shubin","sailOrBoardNumber":"27","nationality":"NOR","gender":"M","club":null,"sourceDivision":"U19 Class","ageGroup":"U19","grossScore":11.0,"nettScore":11.0,"races":[{"raceNumber":1,"score":5.0,"code":"UFD","discarded":false,"raw":"5.0 UFD"},{"raceNumber":2,"score":3.0,"code":null,"discarded":false,"raw":"3.0"},{"raceNumber":3,"score":3.0,"code":null,"discarded":false,"raw":"3.0"}],"sailorId":"ce0857fc-426e-5273-a084-fa037dd46dfe","participants":[{"name":"Idan Shubin","sailorId":"ce0857fc-426e-5273-a084-fa037dd46dfe","role":"solo"}]},{"rank":4,"name":"Chun Kiu Curtis, Ho","officialName":"Chun Kiu Curtis, Ho","sailOrBoardNumber":"87","nationality":"HKG","gender":"M","club":null,"sourceDivision":"U19 Class","ageGroup":"U19","grossScore":15.0,"nettScore":15.0,"races":[{"raceNumber":1,"score":5.0,"code":"DNC","discarded":false,"raw":"5.0 DNC"},{"raceNumber":2,"score":5.0,"code":"DNC","discarded":false,"raw":"5.0 DNC"},{"raceNumber":3,"score":5.0,"code":"DNC","discarded":false,"raw":"5.0 DNC"}],"sailorId":"d411e37b-87de-5d11-9875-e748b09a2707","participants":[{"name":"Chun Kiu Curtis, Ho","sailorId":"d411e37b-87de-5d11-9875-e748b09a2707","role":"solo","newProfile":{"id":"d411e37b-87de-5d11-9875-e748b09a2707","name":"Chun Kiu Curtis Ho","handle":"chunkiucurtisho-x15","sailNumber":"","boardNumber":"87","club":null,"nationality":"HKG","gender":"M"}}],"newProfile":{"id":"d411e37b-87de-5d11-9875-e748b09a2707","name":"Chun Kiu Curtis Ho","handle":"chunkiucurtisho-x15","sailNumber":"","boardNumber":"87","club":null,"nationality":"HKG","gender":"M"}}]}$manifest$::jsonb;
 e jsonb := m->'event'; sh jsonb := m->'sheet';
 item jsonb; member jsonb; race jsonb; np jsonb;
 eid uuid; rid uuid; sid uuid; rrid uuid;
 n integer; expected integer; gross double precision; net double precision; disc integer;
 crew boolean := coalesce(sh->>'entryType','individual')='crew';
 board boolean := true;
begin
 if e->>'slug'<>'x15-asian-cup-2026' or sh->>'boatClass'<>'X-15' or (sh->>'countsForRanking')::boolean then raise exception 'Unexpected X-15 import scope';end if;
 perform pg_advisory_xact_lock(hashtext(e->>'slug'));
 update regatta_events
 set schedule_summary='Final official results for X-15 Asian Cup 2026 at Amara Watersports Club, Jomtien, Thailand (18-20 Dec 2026): Senior Men (Gold & Silver fleets), Senior Women, U19, U17, and Junior (U15 & U13).',
     scoring_rules='Official scores, scoring codes, printed discards and ties retained. Senior Men scored across 4 races (Q1, Q2, Q3, F1) with 1 discard; Senior Women, U19, U17, and Junior scored across 3 races (R1-R3) with 0 discards. Outside Singapore national rankings.'
 where slug=e->>'slug';
 select id into eid from regatta_events where slug=e->>'slug' for update;
 if eid is null then raise exception 'Missing parent event: %',e->>'slug'; end if;
 insert into regattas(name,slug,event_id,date,end_date,total_fleet_size,division,race_count,geography,boat_class,entry_type,min_participants,max_participants,counts_for_ranking,reviewed_at,venue,organizer,nor_url,official_results_url,official_results_source_name,schedule_notes,is_selection_trial,status)
 values(sh->>'name',sh->>'slug',eid,(e->>'startDate')::date,(e->>'endDate')::date,(sh->>'totalFleetSize')::int,sh->>'division',(sh->>'raceCount')::int,e->>'geography',sh->>'boatClass',
 case when crew then 'crew' else 'individual' end,case when crew then 2 else 1 end,case when crew then 2 else 1 end,false,now(),e->>'venue',e->>'organizer',e->>'norUrl',m->'officialSource'->>'url',m->'officialSource'->>'title',
 sh->>'scheduleNotes',coalesce((e->>'isSelectionTrial')::boolean,false),sh->>'status')
 on conflict(slug) do update set name=excluded.name,event_id=excluded.event_id,date=excluded.date,end_date=excluded.end_date,
 total_fleet_size=excluded.total_fleet_size,division=excluded.division,race_count=excluded.race_count,geography=excluded.geography,
 boat_class=excluded.boat_class,entry_type=excluded.entry_type,min_participants=excluded.min_participants,max_participants=excluded.max_participants,
 counts_for_ranking=false,reviewed_at=now(),venue=excluded.venue,organizer=excluded.organizer,nor_url=excluded.nor_url,
 official_results_url=excluded.official_results_url,official_results_source_name=excluded.official_results_source_name,
 schedule_notes=excluded.schedule_notes,is_selection_trial=excluded.is_selection_trial,status=excluded.status,updated_at=now()
 returning id into rid;
 for item in select value from jsonb_array_elements(m->'results') loop
  for member in select value from jsonb_array_elements(item->'participants') loop
   sid=(member->>'sailorId')::uuid;np=member->'newProfile';
   if np is not null then
    insert into sailors(id,name,handle,sail_number,sail_number_ilca4,board_number,club,nationality,gender)
    values(sid,np->>'name',np->>'handle',coalesce(np->>'sailNumber',''),np->>'sailNumberIlca4',np->>'boardNumber',coalesce(np->>'club',''),np->>'nationality',np->>'gender')
    on conflict(id) do update set nationality=coalesce(nullif(sailors.nationality,''),excluded.nationality);
    if not exists(select 1 from sailors where id=sid and name=np->>'name' and handle=np->>'handle' and nationality=np->>'nationality' and board_number=np->>'boardNumber') then raise exception 'New profile identity conflict %',sid;end if;
   end if;
   if not exists(select 1 from sailors where id=sid) then raise exception 'Missing matched sailor %',sid;end if;
  end loop;
  sid=(item->>'sailorId')::uuid;
  insert into regatta_results(sailor_id,regatta_id,rank,total_score,nett_score,gender,nationality,entry_label,entry_sail_number,entry_board_number,entry_type,evidence_url,evidence_name,evidence_type,official_url,evidence_notes,verification_status,verified_at)
  values(sid,rid,(item->>'rank')::int,(item->>'grossScore')::real,(item->>'nettScore')::real,item->>'gender',item->>'nationality',
  item->>'name',case when not board then item->>'sailOrBoardNumber' end,case when board then item->>'sailOrBoardNumber' end,case when crew then 'crew' else 'individual' end,
  m->'officialSource'->>'url',m->'officialSource'->>'title','pdf',m->'officialSource'->>'url',
  jsonb_build_object('officialSource',m->'officialSource','noticeBoard',e->>'noticeBoardUrl','review',m->'officialSource'->>'review',
   'sourceRow',(item-'newProfile'-'participants'),'sourceParticipants',(select jsonb_agg(value-'newProfile') from jsonb_array_elements(item->'participants')))::text,
  'verified',now())
  on conflict(sailor_id,regatta_id) do update set rank=excluded.rank,total_score=excluded.total_score,nett_score=excluded.nett_score,
  gender=excluded.gender,nationality=excluded.nationality,entry_label=excluded.entry_label,entry_sail_number=excluded.entry_sail_number,
  entry_board_number=excluded.entry_board_number,entry_type=excluded.entry_type,evidence_url=excluded.evidence_url,evidence_name=excluded.evidence_name,
  evidence_type=excluded.evidence_type,official_url=excluded.official_url,evidence_notes=excluded.evidence_notes,verification_status='verified',verified_at=now(),updated_at=now()
  returning id into rrid;
  n=0;
  for member in select value from jsonb_array_elements(item->'participants') loop
   n=n+1;
   insert into regatta_result_participants(regatta_result_id,sailor_id,source_name,display_order,role,match_status,ranking_credit)
   values(rrid,(member->>'sailorId')::uuid,member->>'name',n,member->>'role','matched',false)
   on conflict(regatta_result_id,display_order) do update set sailor_id=excluded.sailor_id,source_name=excluded.source_name,role=excluded.role,match_status='matched',ranking_credit=false,updated_at=now();
  end loop;
  if n<>(case when crew then 2 else 1 end) then raise exception 'Participant count mismatch';end if;
  for race in select value from jsonb_array_elements(item->'races') loop
   insert into regatta_race_results(regatta_result_id,race_number,score,scoring_code,discarded,raw_value)
   values(rrid,(race->>'raceNumber')::int,(race->>'score')::real,race->>'code',(race->>'discarded')::boolean,race->>'raw')
   on conflict(regatta_result_id,race_number) do update set score=excluded.score,scoring_code=excluded.scoring_code,discarded=excluded.discarded,raw_value=excluded.raw_value,updated_at=now();
  end loop;
  select count(*),sum(score::double precision),sum(score::double precision) filter(where not discarded),count(*) filter(where discarded) into n,gross,net,disc from regatta_race_results where regatta_result_id=rrid;
  if n<>(sh->>'raceCount')::int or abs(gross-(item->>'grossScore')::double precision)>0.0001 or abs(net-(item->>'nettScore')::double precision)>0.0001
   or disc<>(select count(*) from jsonb_array_elements(item->'races') where (value->>'discarded')::boolean) then raise exception 'Score reconciliation failed: % %',sh->>'slug',item->>'name';end if;
 end loop;
 expected=jsonb_array_length(m->'results');
 select count(*) into n from regatta_results where regatta_id=rid;
 if n<>expected then raise exception 'Result count mismatch % / %',n,expected;end if;
 select count(*) into n from regatta_race_results x join regatta_results r on r.id=x.regatta_result_id where r.regatta_id=rid;
 if n<>expected*(sh->>'raceCount')::int then raise exception 'Race count mismatch %',n;end if;
 select count(*) into n from regatta_result_participants p join regatta_results r on r.id=p.regatta_result_id where r.regatta_id=rid;
 if n<>expected*(case when crew then 2 else 1 end) then raise exception 'Participant count mismatch %',n;end if;
end $import$;
commit;

import json, re, unicodedata, uuid
from pathlib import Path

SCRATCH = Path("/home/antigravity/.gemini/jetski/brain/v1/default/jetski_remote_agents_3p_devbox/ec8f2a18-539d-4a46-a08b-3523c1f98874/scratch")
OUT = Path("/home/antigravity/marcuswongjw/sailorpath/scripts/imports/asian-optimist-2026-import-2026-12-20")
OUT.mkdir(parents=True, exist_ok=True)

pre = json.loads((SCRATCH / "preflight.json").read_text())
parsed = json.loads((SCRATCH / "parsed-2026.json").read_text())

NS = uuid.UUID("a2026a0c-1219-4c00-9000-202612200001")
uid = lambda key: str(uuid.uuid5(NS, key))

def strip_accents(s):
    return "".join(c for c in unicodedata.normalize("NFKD", s) if not unicodedata.combining(c))

def norm(s):
    return re.sub(r"[^a-z0-9]", "", strip_accents(s).lower())

def tokens(s):
    return sorted(re.findall(r"[a-z0-9]+", strip_accents(s).lower()))

def title_name(html_name):
    parts = html_name.split()
    out = []
    for p in parts:
        if p.isupper() and len(p) > 1:
            out.append("-".join(sub.capitalize() for sub in p.split("-")))
        else:
            out.append(p)
    return " ".join(out)

sailors = pre["sailors"]
by_id = {s["id"]: s for s in sailors}
by_norm = {}
by_tokens = {}
for s in sailors:
    by_norm.setdefault(norm(s["name"]), []).append(s)
    by_tokens.setdefault(" ".join(tokens(s["name"])), []).append(s)
for a in pre["aliases"]:
    s = by_id.get(a["sailorId"])
    if not s:
        continue
    if s not in by_norm.get(norm(a["alias"]), []):
        by_norm.setdefault(norm(a["alias"]), []).append(s)
    tk = " ".join(tokens(a["alias"]))
    if s not in by_tokens.get(tk, []):
        by_tokens.setdefault(tk, []).append(s)

# Individually reviewed identity matches (rank -> (sailor_id, basis))
REVIEWED_MATCHES = {
    14: ("d5866bfe-8e21-585d-b8e7-2b76cb8feba7", "Reviewed variant: Kotomi Nakata matches Kotami Nakada with exact sail JPN 3446, JPN, F."),
    22: ("82a97410-99ec-49b8-8eb7-95b023cbe6f8", "Reviewed variant: Nur Ariana Sofea Adzarul Fadzlie matches Nur Ariana Sofea Binti Adzarul Fadzlie (MAS, F)."),
    25: ("77c4d782-8203-40be-a939-7e97a69de7c6", "Reviewed variant: Muhammad Anas Aryan Mohd Noor Ridzuan matches Muhammad Anas Aryan Bin Mohd Noor Ridzua (MAS, M)."),
    31: ("1a1019d0-2967-5f1f-9c50-d0e628b7d5f1", "Reviewed variant: Seren (Soleil) Sonner matches Soleil Sonner with exact sail USA 41, USA, F."),
    32: ("85b13b47-1e45-462b-b214-870e38a706c9", "Reviewed variant: Nathaniel Ng (SGP 68, M) matches active SGP Optimist sailor Nathaniel Kaiden Ng."),
    48: ("796bc25b-e641-4630-8c8d-20241e73f843", "Reviewed variant: Mia Azrania Mohd Azrald matches Mia Azrania bt Mohd Azrald with exact sail 114, MAS, F."),
    54: ("ea811525-cc53-577b-8e59-1f1cba644792", "Reviewed variant: Hei Lum Karisse Hah matches Karisse Hah (HKG, F)."),
    56: ("eba0deb0-10e4-4d3e-a5e5-5e3fa6287288", "Reviewed variant: Yoki Higuchi matches Soki Higuchi with exact sail JPN 3443, JPN, M."),
    60: ("bade8bf5-70d2-4e22-ac85-4d72e4ac45de", "Reviewed spelling variant: Pornyamol Sawanengkhun matches Pornyamol Sawaengkhun (THA, F)."),
    74: ("241af289-a3d3-4054-8f9a-a874c1a62471", "Reviewed variant: Imanina Raisya Izhar matches Imanina Raisya bt Izhar (MAS, F)."),
    78: ("7b929e9d-7925-4705-94ab-d175a82bb610", "Reviewed exact match: Kalle Gravare with exact sail 1929, M; existing profile nationality SGP preserved unchanged while result records AUS."),
    81: ("6c2afa7d-2cd5-4eec-8869-3cbc3c2fcede", "Reviewed variant: Meghan Liz Cohen-Addad matches Meghan Cohen-Addad (HKG, F)."),
    82: ("1c5900eb-e05a-4376-a668-e3cd7cf3a2db", "Reviewed variant: Nande Li matches Nathan, Nande Li (HKG, M)."),
    87: ("100dcee9-386b-5359-9d65-4408c1be5974", "Reviewed variant: Rodrigo Hiroshi Sakai Leitao matches Rodrigo Hiroshi with exact sail BRA 4383, BRA, M."),
    98: ("fc53a6c0-0009-467a-98a0-ea29e9a14561", "Reviewed variant: Gabriel Purisima matches Gabriel Meightone Purisima with exact sail NZL 4656, NZL, M."),
    99: ("2acc8f84-9322-4c4b-bd6c-6bd84c6fb136", "Reviewed variant: Muhammad Rayyan Mohd Yusof matches Muhammad Rayyan Bin Mohd Yusof (MAS, M)."),
    105: ("1b22f933-9817-4f8b-a366-11315c5bc283", "Reviewed exact match: Lucy Lin with exact sail 1938, F; existing profile nationality SGP preserved unchanged while result records AUS."),
    109: ("316add3d-ac5f-4a77-965f-29cd77aec688", "Reviewed exact match: Wenbo Yan (Hebe Haven Yacht Club, M); existing profile nationality CHN preserved unchanged while result records HKG."),
    110: ("a51b8da2-b452-4c68-8c65-22d439799473", "Reviewed variant: Dhiren Perera matches Dhiren Aven Perera (SRI, M)."),
}

SHEET_ID = uid("sheet:2026-optimist-asian-oceanian-championship-overall")
EVENT_ID = "e2af43c1-f231-431d-8b6c-b4b2f8d05cea"

results = []
new_profiles = []
used_profile_ids = set()
existing_handles = {s["handle"] for s in sailors if s.get("handle")}

for e in parsed["entries"]:
    disp = title_name(e["htmlName"])
    rank = e["rank"]
    sailor_id = None
    basis = None

    if rank in REVIEWED_MATCHES:
        sailor_id, basis = REVIEWED_MATCHES[rank]
        assert sailor_id in by_id, f"Missing reviewed sailor {sailor_id}"
    else:
        k = norm(disp)
        tk = " ".join(tokens(disp))
        cands = by_norm.get(k, []) or by_tokens.get(tk, [])
        if len(cands) > 1:
            cands = [s for s in cands if s["nationality"] == e["nationality"]]
        if len(cands) == 1:
            s = cands[0]
            if (not s["nationality"] or s["nationality"] == e["nationality"]) and (not s["gender"] or s["gender"] == e["gender"]):
                sailor_id = s["id"]
                basis = "Exact normalized name/alias match with compatible nationality and gender; existing profile preserved unchanged."

    if sailor_id is None:
        sailor_id = uid(f"sailor:{e['nationality']}:{norm(disp)}")
        base_handle = re.sub(r"[^a-z0-9]+", "-", strip_accents(disp).lower()).strip("-")
        handle = f"{base_handle}-aoc26-{sailor_id[:6]}"
        assert handle not in existing_handles
        existing_handles.add(handle)
        new_profiles.append({
            "id": sailor_id,
            "name": disp,
            "handle": handle,
            "sail_number": e["sail"],
            "nationality": e["nationality"],
            "gender": e["gender"],
            "club": "N/A",
        })
        basis = "No existing exact or compatible reviewed match found; created source-faithful profile without inventing DOB or club."
    else:
        used_profile_ids.add(sailor_id)

    result_id = uid(f"result:{SHEET_ID}:{sailor_id}")
    participant_id = uid(f"participant:{result_id}")
    evidence_notes = (
        f"Official final overall PDF, page {e['page']}/5, dated 18 December 2026 14:48:05; "
        f"all 5 pages visually inspected and cross-checked with official Sailti HTML table (0 mismatches). "
        f"Source name: {e['htmlName']}; source NOC/sail: {e['sail']}. "
        f"Race mapping R1–R10: 1Q,2Q,3Q,4Q,5Q,6F,7F,8F,9F,10F. "
        f"Retain official overall position across Gold/Silver final fleets; do not re-sort by net points. {basis}"
    )

    results.append({
        "rank": rank,
        "ordinal": rank,
        "sourceName": e["htmlName"],
        "name": disp,
        "sailOrBoardNumber": e["sail"],
        "nationality": e["nationality"],
        "gender": e["gender"],
        "grossScore": e["grossScore"],
        "nettScore": e["nettScore"],
        "races": e["races"],
        "page": e["page"],
        "sailorId": sailor_id,
        "resultId": result_id,
        "participantId": participant_id,
        "identityBasis": basis,
        "evidenceNotes": evidence_notes,
    })

assert len(results) == 131
assert len({r["sailorId"] for r in results}) == 131, "Duplicate sailorId detected!"
print(f"Matched existing: {len(used_profile_ids)}, New profiles: {len(new_profiles)}, Total: {len(results)}")

profile_preflight = [by_id[sid] for sid in sorted(used_profile_ids)]

manifest = {
    "batch": "asian-optimist-2026-import-2026-12-20",
    "officialSource": {
        "url": "https://scoring.sailti.com/public/download/overall-datetime-pdf/11525/1/latest",
        "title": "2026 Optimist Asian & Oceanian Championship — Final Overall Results (18 December 2026, 14:48:05).pdf",
        "website": "https://2026asianoceanians.optiworld.org/en/default/races/race-resultsall",
        "visuallyReviewed": True,
        "pages": 5,
        "printedHeading": "Overall Results",
        "publicationStatus": "final",
        "statusBasis": "Official IODA/Sailti 5-page Overall Results PDF timestamped 12/18/2026 - 14:48:05 after all 10 races (5Q + 5F); no provisional marker; event concluded 18 Dec 2026.",
        "sha256": parsed["sha256"],
    },
    "event": {
        "id": EVENT_ID,
        "slug": "2026-optimist-asian-oceania-championship",
        "name": "2026 Optimist Asian & Oceanian Championship",
        "existing": True,
        "startDate": "2026-12-12",
        "endDate": "2026-12-19",
        "venue": "Colombo Port City, Sri Lanka",
        "organizer": "IODA / Yachting Association of Sri Lanka",
    },
    "sheet": {
        "id": SHEET_ID,
        "existing": False,
        "slug": "2026-optimist-asian-oceanian-championship-overall",
        "name": "2026 Optimist Asian & Oceanian Championship (Optimist Overall)",
        "boatClass": "Optimist",
        "division": "Open",
        "raceCount": 10,
        "discardCount": 1,
        "totalFleetSize": 131,
        "countsForRanking": False,
        "status": "published",
        "date": "2026-12-12",
        "endDate": "2026-12-19",
        "venue": "Colombo Port City, Sri Lanka",
        "organizer": "IODA / Yachting Association of Sri Lanka",
        "geography": "SRI",
    },
    "publicSummary": "Official final Optimist overall results (131 entries, 10 races: 1Q–5Q and 6F–10F, 1 discard) from the 2026 Optimist Asian & Oceanian Championship in Colombo, Sri Lanka.",
    "profilePreflight": profile_preflight,
    "newProfiles": new_profiles,
    "results": results,
}

(OUT / "overall-2026.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")

SQL_BODY = r"""-- 2026 Optimist Asian & Oceanian Championship (Optimist Overall) — final official import, 20 December 2026.
-- Single transaction, explicit per-entry identity preflight, safe idempotent replay.
begin;
set local lock_timeout = '8s';
set local statement_timeout = '45s';
do $import$
declare
 m jsonb := $manifest$__MANIFEST__$manifest$::jsonb;
 p jsonb; r jsonb; race jsonb; s regattas%rowtype; replay boolean;
 before_profiles text; after_profiles text; expected_count int; expected_races int; sid uuid; rid uuid;
begin
 perform pg_advisory_xact_lock(hashtextextended(m#>>'{sheet,slug}', 0));
 expected_count := jsonb_array_length(m->'results');
 expected_races := (m#>>'{sheet,raceCount}')::int;
 if expected_count <> (m#>>'{sheet,totalFleetSize}')::int
    or (select count(distinct x->>'sailorId') from jsonb_array_elements(m->'results') x) <> expected_count then
  raise exception 'Manifest entry identity/count invalid';
 end if;

 select exists(
  select 1 from admin_change_log
  where source = m->>'batch'
    and action = 'results.import_asian_overall'
    and entity_id = (m#>>'{sheet,id}')::uuid
 ) into replay;

 perform 1 from regatta_events where id = (m#>>'{event,id}')::uuid for update;
 if not exists(
  select 1 from regatta_events
  where id = (m#>>'{event,id}')::uuid
    and slug = m#>>'{event,slug}'
    and start_date = (m#>>'{event,startDate}')::date
    and end_date = (m#>>'{event,endDate}')::date
 ) then
  raise exception 'Parent event preflight failed';
 end if;

 perform 1 from sailors where id in (select (x->>'id')::uuid from jsonb_array_elements(m->'profilePreflight') x) order by id for update;
 select md5(jsonb_agg(to_jsonb(a) order by a.id)::text) into before_profiles
 from sailors a where id in (select (x->>'id')::uuid from jsonb_array_elements(m->'profilePreflight') x);

 for p in select value from jsonb_array_elements(m->'profilePreflight') loop
  if not exists(
   select 1 from sailors a
   where a.id = (p->>'id')::uuid
     and jsonb_build_object(
      'id', a.id, 'name', a.name, 'handle', a.handle,
      'sailNumber', a.sail_number, 'nationality', a.nationality,
      'gender', a.gender, 'club', a.club,
      'birthYear', extract(year from a.dob)::int
     ) = p
  ) then
   raise exception 'Profile identity changed since preflight: %', p->>'name';
  end if;
 end loop;

 if not replay then
  if exists(
   select 1 from regattas
   where slug = m#>>'{sheet,slug}'
      or id = (m#>>'{sheet,id}')::uuid
      or (event_id = (m#>>'{event,id}')::uuid and boat_class = 'Optimist' and division = m#>>'{sheet,division}')
  ) then
   raise exception 'Sheet already exists; audit instead of overwriting';
  end if;

  for p in select value from jsonb_array_elements(m->'newProfiles') loop
   if exists(select 1 from sailors where (lower(name) = lower(p->>'name') or handle = p->>'handle') and id <> (p->>'id')::uuid) then
    raise exception 'New profile candidate now exists: %', p->>'name';
   end if;
   insert into sailors(id, name, handle, sail_number, club, nationality, gender)
   values((p->>'id')::uuid, p->>'name', p->>'handle', p->>'sail_number', p->>'club', p->>'nationality', p->>'gender')
   on conflict(id) do nothing;
  end loop;

  insert into regattas(
   id, name, slug, event_id, date, end_date, total_fleet_size, division, race_count,
   geography, boat_class, entry_type, min_participants, max_participants,
   counts_for_ranking, venue, organizer, status,
   official_results_url, official_results_source_name, reviewed_at, schedule_notes
  ) values (
   (m#>>'{sheet,id}')::uuid, m#>>'{sheet,name}', m#>>'{sheet,slug}', (m#>>'{event,id}')::uuid,
   (m#>>'{sheet,date}')::date, (m#>>'{sheet,endDate}')::date, expected_count, m#>>'{sheet,division}', expected_races,
   m#>>'{sheet,geography}', m#>>'{sheet,boatClass}', 'individual', 1, 1,
   (m#>>'{sheet,countsForRanking}')::boolean, m#>>'{sheet,venue}', m#>>'{sheet,organizer}', 'published',
   m#>>'{officialSource,url}', m#>>'{officialSource,title}', now(), m->>'publicSummary'
  );

  for r in select value from jsonb_array_elements(m->'results') loop
   sid := (r->>'sailorId')::uuid;
   insert into regatta_results(
    id, sailor_id, regatta_id, entry_label, entry_sail_number, entry_type,
    rank, total_score, nett_score, gender, nationality, birth_year,
    is_dns, is_overseas_commitment, official_url, evidence_url, evidence_name,
    evidence_type, evidence_notes, verification_status, verified_at
   ) values (
    (r->>'resultId')::uuid, sid, (m#>>'{sheet,id}')::uuid, r->>'name', r->>'sailOrBoardNumber', 'individual',
    (r->>'rank')::int, (r->>'grossScore')::real, (r->>'nettScore')::real, r->>'gender', r->>'nationality',
    (select extract(year from dob)::int from sailors where id = sid),
    false, false, m#>>'{officialSource,url}', m#>>'{officialSource,url}', m#>>'{officialSource,title}',
    'pdf', r->>'evidenceNotes', 'verified', now()
   ) on conflict(sailor_id, regatta_id) do nothing returning id into rid;
   if rid is null or rid <> (r->>'resultId')::uuid then
    raise exception 'Conflicting result identity: %', r->>'name';
   end if;

   insert into regatta_result_participants(id, regatta_result_id, sailor_id, source_name, display_order, role, match_status, ranking_credit)
   values((r->>'participantId')::uuid, rid, sid, r->>'name', 1, 'solo', 'matched', false);

   insert into regatta_race_results(regatta_result_id, race_number, score, scoring_code, discarded, raw_value)
   select rid, (x->>'raceNumber')::int, (x->>'score')::real, x->>'code', (x->>'discarded')::boolean, x->>'raw'
   from jsonb_array_elements(r->'races') x;
  end loop;

  insert into admin_change_log(action, entity_type, entity_id, entity_label, summary, details, source)
  values(
   'results.import_asian_overall', 'regatta', (m#>>'{sheet,id}')::uuid, m#>>'{sheet,name}',
   'Imported visually reviewed final 2026 Optimist Asian & Oceanian Championship overall results (131 entries, 10 races, 1,310 race scores).',
   jsonb_build_object(
    'officialSource', m->'officialSource',
    'expectedEntries', expected_count,
    'expectedRaceScores', expected_count * expected_races,
    'reusedProfileCount', jsonb_array_length(m->'profilePreflight'),
    'newProfileCount', jsonb_array_length(m->'newProfiles'),
    'newProfileIds', (select jsonb_agg(x->>'id') from jsonb_array_elements(m->'newProfiles') x),
    'singaporeRankingCredit', false
   ),
   m->>'batch'
  );
 end if;

 select * into s from regattas where id = (m#>>'{sheet,id}')::uuid;
 if s.id is null or s.slug <> m#>>'{sheet,slug}' or s.event_id <> (m#>>'{event,id}')::uuid
    or s.race_count <> expected_races or s.total_fleet_size <> expected_count
    or s.boat_class <> 'Optimist' or s.division <> m#>>'{sheet,division}'
    or s.status <> 'published' or s.counts_for_ranking
    or s.official_results_url <> m#>>'{officialSource,url}' then
  raise exception 'Final sheet metadata verification failed';
 end if;

 if (select count(*) from regatta_results where regatta_id = s.id) <> expected_count
    or (select count(*) from regatta_race_results a join regatta_results b on b.id = a.regatta_result_id where b.regatta_id = s.id) <> expected_count * expected_races then
  raise exception 'Final result/race inventory differs';
 end if;

 for r in select value from jsonb_array_elements(m->'results') loop
  rid := (r->>'resultId')::uuid;
  if not exists(
   select 1 from regatta_results
   where id = rid and regatta_id = s.id and sailor_id = (r->>'sailorId')::uuid
     and entry_label = r->>'name' and entry_sail_number = r->>'sailOrBoardNumber'
     and rank = (r->>'rank')::int
     and abs(total_score - (r->>'grossScore')::real) < 0.001
     and abs(nett_score - (r->>'nettScore')::real) < 0.001
     and nationality = r->>'nationality' and gender = r->>'gender'
     and evidence_url = m#>>'{officialSource,url}' and official_url = m#>>'{officialSource,url}'
     and evidence_type = 'pdf' and verification_status = 'verified'
     and not is_dns and not is_overseas_commitment
  ) then
   raise exception 'Result/evidence verification failed: %', r->>'name';
  end if;

  if (select count(*) from regatta_result_participants where regatta_result_id = rid) <> 1
     or not exists(
      select 1 from regatta_result_participants
      where id = (r->>'participantId')::uuid and regatta_result_id = rid
        and sailor_id = (r->>'sailorId')::uuid and source_name = r->>'name'
        and display_order = 1 and role = 'solo' and match_status = 'matched' and not ranking_credit
     ) then
   raise exception 'Participant verification failed: %', r->>'name';
  end if;

  if not exists(
   select 1 from regatta_race_results
   where regatta_result_id = rid
   group by regatta_result_id
   having count(*) = expected_races
      and abs(sum(score) - (r->>'grossScore')::real) < 0.001
      and abs(sum(score) filter (where not discarded) - (r->>'nettScore')::real) < 0.001
      and count(*) filter (where discarded) = (m#>>'{sheet,discardCount}')::int
  ) then
   raise exception 'Row score reconciliation failed: %', r->>'name';
  end if;

  for race in select value from jsonb_array_elements(r->'races') loop
   if not exists(
    select 1 from regatta_race_results
    where regatta_result_id = rid
      and race_number = (race->>'raceNumber')::int
      and abs(score - (race->>'score')::real) < 0.001
      and scoring_code is not distinct from race->>'code'
      and discarded = (race->>'discarded')::boolean
      and raw_value = race->>'raw'
   ) then
    raise exception 'Race value/code/discard mismatch: % R%', r->>'name', race->>'raceNumber';
   end if;
  end loop;
 end loop;

 select md5(jsonb_agg(to_jsonb(a) order by a.id)::text) into after_profiles
 from sailors a where id in (select (x->>'id')::uuid from jsonb_array_elements(m->'profilePreflight') x);
 if before_profiles is distinct from after_profiles then
  raise exception 'Existing profiles changed unexpectedly';
 end if;
end
$import$;
commit;
"""

sql_text = SQL_BODY.replace("__MANIFEST__", json.dumps(manifest, ensure_ascii=False, separators=(",", ":")))
(OUT / "01-import-asian-overall.sql").write_text(sql_text)
# Also write a dry-run version ending with ROLLBACK
dry_run_text = sql_text[:-len("commit;\n")] + "rollback;\n"
(SCRATCH / "01-dry-run.sql").write_text(dry_run_text)
print("Wrote SQL:", OUT / "01-import-asian-overall.sql", "bytes:", len(sql_text.encode()))

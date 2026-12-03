/**
 * Private logbook acceptance checks. Creates/removes ONLY uniquely marked QA sessions.
 * Requires the existing .env.qa.local or equivalent QA_* environment variables.
 * Does not print credentials, response bodies, diary contents or exports.
 * Usage: SMOKE_BASE_URL=https://<tested-deployment> node scripts/smoke-private-logbook.mjs
 */
import fs from "node:fs";
import { randomUUID } from "node:crypto";
import { parse } from "dotenv";
import { createBrowserClient } from "@supabase/ssr";

const env = { ...(fs.existsSync(".env.qa.local") ? parse(fs.readFileSync(".env.qa.local")) : {}), ...process.env };
const base = env.SMOKE_BASE_URL?.replace(/\/$/, "");
if (!base) throw new Error("SMOKE_BASE_URL is required; this script performs bounded QA-only writes.");
const host = new URL(base).hostname;
if (!(host === "sailorpath.com" || host === "localhost" || host === "127.0.0.1" || /^sailorpath-[a-z0-9-]+-marcuswongjws-projects\.vercel\.app$/.test(host))) throw new Error("Unexpected smoke target");
const marker = `logbook-qa-${randomUUID()}`;
const results = [];
const cleanup = [];
const clients = [];
function check(name, condition) {
  results.push({ name, passed: !!condition });
  if (!condition) throw new Error(`Acceptance check failed: ${name}`);
  console.log(`PASS ${name}`);
}
async function signIn(kind) {
  const jar = new Map();
  const productionCookies = host.endsWith("sailorpath.com") || env.SMOKE_PRODUCTION_COOKIES === "1";
  const client = createBrowserClient(env.QA_SUPABASE_URL, env.QA_SUPABASE_PUBLISHABLE_KEY, {
    isSingleton: false,
    ...(productionCookies ? { cookieOptions: { name: "sailorpath-public-auth" } } : {}),
    cookies: { getAll: () => [...jar].map(([name,value]) => ({name,value})), setAll: (items) => { for (const c of items) c.value ? jar.set(c.name,c.value) : jar.delete(c.name); } },
  });
  const {data,error} = await client.auth.signInWithPassword({email:env[`QA_${kind}_EMAIL`],password:env[`QA_${kind}_PASSWORD`]});
  if (error || !data.session) throw new Error(`QA ${kind} sign-in failed`);
  clients.push(client);
  return { cookie: [...jar].map(([k,v]) => `${k}=${v}`).join("; "), token: data.session.access_token };
}
async function request(actor,path,method="GET",body,key,origin=base) {
  const headers = { ...(actor ? {cookie:actor.cookie} : {}), ...(method !== "GET" ? {origin,"Content-Type":"application/json"} : {}), ...(key ? {"Idempotency-Key":key} : {}), ...(env.SMOKE_VERCEL_BYPASS ? {"x-vercel-protection-bypass":env.SMOKE_VERCEL_BYPASS} : {}) };
  const response = await fetch(`${base}${path}`,{method,headers, ...(body !== undefined ? {body:JSON.stringify(body)} : {}), redirect:"manual",signal:AbortSignal.timeout(25000)});
  const text = await response.text();
  let json = null; try {json=JSON.parse(text);} catch { /* HTML/error body is never logged */ }
  return {status:response.status,headers:response.headers,json,text};
}
const api = "/api/account/logbooks";
let owner;
try {
  const anonymous = await request(null,api);
  check("anonymous diary API denied",anonymous.status===401);
  check("anonymous error is no-store",anonymous.headers.get("cache-control")?.includes("no-store"));
  owner = await signIn("SAILOR");
  const other = await signIn("UNRELATED");
  const guardian = await signIn("GUARDIAN");
  const journal = await request(owner,api,"POST",{});
  check("unclaimed or claimed account can open own journal",[200,201].includes(journal.status) && !!journal.json?.logbook?.id);
  const logbook = journal.json.logbook.id;
  const root = `${api}/${logbook}`;
  const key = randomUUID();
  const dateParts = new Intl.DateTimeFormat("en-US",{timeZone:"Asia/Singapore",year:"numeric",month:"2-digit",day:"2-digit"}).formatToParts(new Date());
  const today = ["year","month","day"].map(name=>dateParts.find(part=>part.type===name).value).join("-");
  const draft = {status:"draft",session_date:today,session_timezone:"Asia/Singapore",session_type:null,what_happened:null,focus_tags:[]};
  const createOutcomes = await Promise.allSettled([
    request(owner,`${root}/sessions`,"POST",draft,key),
    request(owner,`${root}/sessions`,"POST",draft,key),
  ]);
  const concurrentCreates = createOutcomes.filter(result=>result.status==="fulfilled").map(result=>result.value);
  // Register every returned QA-only ID before assertions, including an unexpected duplicate.
  for (const id of new Set(concurrentCreates.map(result=>result.json?.session?.id).filter(Boolean))) {
    cleanup.push({actor:owner,path:`${root}/sessions/${id}`});
  }
  check("both concurrent create requests complete",concurrentCreates.length===2);
  const made = concurrentCreates[0];
  check("incomplete cloud draft accepted",[200,201].includes(made.status) && made.json?.session?.status==="draft");
  check("concurrent identical creates return one resource",concurrentCreates.every(result=>[200,201].includes(result.status) && result.json?.session?.id===made.json.session.id));
  let session = made.json.session;
  const path = `${root}/sessions/${session.id}`;
  const saved = await request(owner,path,"PATCH",{expected_revision:session.revision,status:"saved",session_type:"training",what_happened:marker,next_action:"QA acceptance check; safe to delete.",duration_minutes:25,focus_tags:["starts","tactics"],personal_result:{label:"QA recollection",finish_position:3,fleet_size:12}});
  check("draft finalizes to saved entry",saved.status===200 && saved.json?.session?.status==="saved");
  session = saved.json.session;
  check("private finish is explicitly self-reported",session.personal_result?.provenance==="self_reported");
  check("create hashes never exposed",!saved.text.includes("create_payload_hash"));
  for (const [label,actor] of [["unrelated",other],["guardian",guardian]]) {
    check(`${label} cannot read another journal`,(await request(actor,path)).status===404);
    check(`${label} cannot edit another journal`,(await request(actor,path,"PATCH",{expected_revision:session.revision,next_action:"DENIED"})).status===404);
    check(`${label} cannot delete another journal`,(await request(actor,path,"DELETE",{expected_revision:session.revision})).status===404);
    check(`${label} cannot export another journal`,(await request(actor,`${root}/export`)).status===404);
  }
  const replay = await request(owner,`${root}/sessions`,"POST",draft,key);
  check("lost create acknowledgement replays current same resource",[200,201].includes(replay.status) && replay.json?.session?.id===session.id && replay.json.session.status==="saved");
  const caseReplay = await request(owner,`${api}/${logbook.toUpperCase()}/sessions`,"POST",draft,key.toUpperCase());
  check("equivalent UUID casing replays immutable create",[200,201].includes(caseReplay.status) && caseReplay.json?.session?.id===session.id);
  const revisionBeforeRace = session.revision;
  const racingEdits = await Promise.all([
    request(owner,path,"PATCH",{expected_revision:revisionBeforeRace,next_action:"QA concurrent edit A; safe to delete."}),
    request(owner,path,"PATCH",{expected_revision:revisionBeforeRace,next_action:"QA concurrent edit B; safe to delete."}),
  ]);
  check("concurrent stale-CAS edits have exactly one winner",racingEdits.filter(result=>result.status===200).length===1 && racingEdits.filter(result=>result.status===409).length===1);
  const afterRace = await request(owner,path);
  check("concurrent edits advance revision only once",afterRace.status===200 && afterRace.json?.session?.revision===revisionBeforeRace+1);
  session = afterRace.json.session;
  check("changed create payload under same key conflicts",(await request(owner,`${root}/sessions`,"POST",{...draft,what_happened:marker},key)).status===409);
  check("stale revision conflicts",(await request(owner,path,"PATCH",{expected_revision:1,next_action:"STALE"})).status===409);
  check("saved entries cannot demote to draft",(await request(owner,path,"PATCH",{expected_revision:session.revision,status:"draft"})).status===422);
  check("owner cannot be client-overridden",(await request(owner,path,"PATCH",{expected_revision:session.revision,owner_profile_id:randomUUID()})).status===422);
  check("blank saved reflection rejected",(await request(owner,path,"PATCH",{expected_revision:session.revision,what_happened:"  \n "})).status===422);
  check("future local date rejected",(await request(owner,path,"PATCH",{expected_revision:session.revision,session_date:"2999-01-01"})).status===422);
  check("more than three focus tags rejected",(await request(owner,path,"PATCH",{expected_revision:session.revision,focus_tags:["starts","upwind","downwind","handling"]})).status===422);
  check("cross-origin mutation denied",(await request(owner,path,"PATCH",{expected_revision:session.revision,next_action:"DENIED"},undefined,"https://attacker.invalid")).status===403);
  const second = await request(owner,`${root}/sessions`,"POST",{...draft,status:"saved",session_type:"recreational",what_happened:`${marker}-second`},randomUUID());
  check("two deliberate sessions on the same day remain distinct",[200,201].includes(second.status) && second.json?.session?.id!==session.id);
  cleanup.push({actor:owner,path:`${root}/sessions/${second.json.session.id}`});
  const list = await request(owner,`${root}/sessions?status=saved&limit=30&offset=0`);
  check("owner list includes own entries",list.status===200 && list.json.sessions.some(s=>s.id===session.id));
  check("owner list has no-store response",list.headers.get("cache-control")?.includes("no-store"));
  const exported = await request(owner,`${root}/export`);
  check("owner export preserves entry and excludes request hashes",exported.status===200 && exported.text.includes(marker) && !exported.text.includes("create_payload_hash"));
  const options = await request(owner,`${root}/result-options?q=QA`);
  check("optional result context is owner-scoped",options.status===200 && Array.isArray(options.json?.identities) && Array.isArray(options.json?.sheets));
  check("unverified official linking stays unavailable",options.json.sheets.length===0 && options.json.results.length===0);
  const page = await request(owner,"/logbook/new");
  check("authenticated quick-entry shell renders",page.status===200 && /Opening your private logbook|Log a sail/i.test(page.text));
  check("private page is no-store and noindex",page.headers.get("cache-control")?.includes("no-store") && page.headers.get("x-robots-tag")?.includes("noindex"));
  for(const table of ["private_logbooks","sailing_sessions","sailing_session_focus_tags","sailing_session_result_links","sailing_session_personal_results"]) {
    for(const [label,token] of [["anon",null],["authenticated",owner.token]]) {
      const response=await fetch(`${env.QA_SUPABASE_URL}/rest/v1/${table}?select=*&limit=1`,{headers:{apikey:env.QA_SUPABASE_PUBLISHABLE_KEY,...(token?{Authorization:`Bearer ${token}`}:{})},signal:AbortSignal.timeout(15000)});
      await response.arrayBuffer();
      check(`${label} direct REST access denied: ${table}`,[401,403,404].includes(response.status));
    }
  }
} catch(error) {
  console.error(error.message?.startsWith("Acceptance check failed:") ? error.message : "Smoke check failed; response and credential contents suppressed.");
  process.exitCode=1;
} finally {
  for(const item of cleanup.reverse()) {
    try {
      const current=await request(item.actor,item.path);
      if(current.status===404) continue;
      if(current.status!==200 || !current.json?.session?.revision) throw new Error("cleanup lookup");
      const gone=await request(item.actor,item.path,"DELETE",{expected_revision:current.json.session.revision});
      check("QA-only session cleaned up",gone.status===200 || gone.status===204);
    } catch { console.error("QA cleanup failed; inspect the uniquely marked test session IDs locally."); process.exitCode=1; }
  }
  for(const client of clients) await client.auth.signOut({scope:"local"}).catch(()=>{});
  const report={base,marker,checks:results,passed:results.filter(r=>r.passed).length,failed:results.filter(r=>!r.passed).length,completed:process.exitCode!==1};
  if(env.SMOKE_REPORT) fs.writeFileSync(env.SMOKE_REPORT,JSON.stringify(report,null,2)+"\n");
  console.log(`Finished ${report.passed} passing checks, ${report.failed} failed checks; QA cleanup attempted.`);
}

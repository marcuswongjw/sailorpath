"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import type { ResultLinkInput, ResultOptions, SailingSession } from "@/lib/logbook/types";
import type { LogbookContext } from "./LogbookBoundary";
import { bookPath, LogbookError, privateRequest, SessionWriter } from "./client";
import styles from "./logbook.module.css";

export function ResultLinkPicker({ context, session, onSaved }: { context: LogbookContext; session: SailingSession; onSaved: (session: SailingSession) => void }) {
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [options, setOptions] = useState<ResultOptions | null>(null);
  const [loading, setLoading] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [status, setStatus] = useState("");
  const [identity, setIdentity] = useState("");
  const [reload, setReload] = useState(0);
  const [removeUnavailable, setRemoveUnavailable] = useState(false);
  const [writer] = useState(() => new SessionWriter(context.ensureBook, session, undefined, context.book ?? undefined));
  const hasUnavailable = session.result_links.some((link) => !link.available || !link.regatta_id || (link.link_kind === "personal_result" && !link.regatta_result_id));
  useEffect(() => {
    if (!open) return;
    let active = true;
    const timer = setTimeout(() => {
      setLoading(true);
      void privateRequest<ResultOptions>(`${bookPath(session.logbook_id)}/result-options?q=${encodeURIComponent(query.trim())}`).then((data) => { if (active) { setOptions(data); setError(""); } }).catch(() => { if (active) { setOptions(null); setError("Result options are unavailable. Your entry is already saved; you can link a result later."); } }).finally(() => { if (active) setLoading(false); });
    }, 300);
    return () => { active = false; clearTimeout(timer); };
  }, [open, query, reload, session.logbook_id]);
  async function connect() {
    if (!identity || busy) return;
    setBusy(true); setError("");
    try {
      await privateRequest(`${bookPath(session.logbook_id)}`, { method: "PATCH", body: JSON.stringify({ connected_sailor_id: identity }) });
      setStatus("Verified profile connected to this logbook. This does not publish your notes.");
      setReload((value) => value + 1);
    } catch { setError("This profile could not be connected. Only a current verified self-identity is eligible. Your saved entry is unchanged."); }
    finally { setBusy(false); }
  }
  async function updateLink(add: ResultLinkInput | null, removeId?: string) {
    if (busy) return;
    if (hasUnavailable && !removeUnavailable) { setError("To change links, first explicitly choose whether to remove unavailable references. Your reflection remains saved either way."); return; }
    const links: ResultLinkInput[] = session.result_links.filter((link) => link.id !== removeId && link.regatta_id && (link.link_kind !== "personal_result" || link.regatta_result_id) && (link.available || !removeUnavailable)).map((link) => ({ link_kind: link.link_kind, regatta_id: link.regatta_id!, ...(link.link_kind === "personal_result" ? { regatta_result_id: link.regatta_result_id } : {}) }));
    if (add) {
      if (links.some((link) => link.link_kind === add.link_kind && link.regatta_id === add.regatta_id && (link.regatta_result_id ?? null) === (add.regatta_result_id ?? null))) { setError("That reference is already linked."); return; }
      links.push(add);
    }
    if ((removeId || (hasUnavailable && removeUnavailable)) && !window.confirm("Remove the selected private result reference(s)? Your reflection and official results will not be changed.")) return;
    setBusy(true); setError(""); setStatus("Saving result references…");
    try {
      const updated = await writer.write({ result_links: links });
      onSaved(updated);
      setStatus("Result references saved. Official scores are unchanged and read-only.");
    } catch (failure) {
      setError(failure instanceof LogbookError && failure.status === 409 ? "The entry changed elsewhere. Your entry is still saved. Reload it before changing references; no stale overwrite was made." : "We could not confirm this link change. Your entry is still saved. Retry the same action to reconcile its outcome.");
      setStatus("");
    } finally { setBusy(false); }
  }
  return <section className={`${styles.panel} mt-6`} aria-labelledby="result-link-title"><h2 id="result-link-title">A result can add context. It’s never required.</h2><p className={`${styles.muted} mt-2`}>Your note is saved independently. Official facts stay read-only. No eligible verified result? Keep your reflection as it is, or edit it to record a private self-reported finish.</p>
    <button className={`${styles.secondary} mt-4`} aria-expanded={open} onClick={() => setOpen(!open)}>Add race result link {open ? "−" : "+"}</button>
    {open && <div className={styles.details}>
      <div className={styles.field}><label htmlFor="result-query">Find an official event / sheet</label><input id="result-query" className={styles.input} value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search eligible published results" /><p className={styles.muted}>Only known official sources are offered. Missing or ambiguous results do not block logging.</p></div>
      {loading && <p role="status">Loading eligible result options…</p>}
      {hasUnavailable && <label className={styles.check}><input type="checkbox" checked={removeUnavailable} onChange={(event) => setRemoveUnavailable(event.target.checked)} />Remove unavailable references when saving new links (private references only)</label>}
      {options && !loading && <>
        {options.sheets.length === 0 && options.results.length === 0 && <p className={styles.notice}>Official-result linking is not available in this release while source approval is being established. Your private reflection and self-reported finish work without it.</p>}
        <section><h3>Event / sheet context</h3><p className={styles.muted}>No participation claim. A sheet may simply be relevant to your sail.</p>{options.sheets.length ? <ul className={styles.linkList}>{options.sheets.map((sheet) => <li key={sheet.id} className={styles.linkItem}><strong>{sheet.name}</strong>{sheet.start_date && <p className={styles.muted}>{sheet.start_date}</p>}<button className={styles.secondary} disabled={busy} onClick={() => void updateLink({ link_kind: "sheet_context", regatta_id: sheet.id })}>Link sheet context</button></li>)}</ul> : <p className={styles.muted}>No eligible official sheets found. Try another search, or leave this optional step.</p>}</section>
        <section><h3>My official result</h3><p className={styles.muted}>Requires a currently verified self-profile and a matched individual or crew participation. Names alone are not enough.</p>
          {options.identities.length > 0 ? <div className={styles.field}><label htmlFor="logbook-identity">Connect a verified self-profile (optional)</label><select id="logbook-identity" className={styles.input} value={identity} onChange={(event) => setIdentity(event.target.value)}><option value="">Choose a verified profile</option>{options.identities.map((item) => <option value={item.id} key={item.id}>{item.name}</option>)}</select><button className={styles.secondary} disabled={!identity || busy} onClick={() => void connect()}>Connect selected profile</button></div> : <p className={styles.muted}>No verified self-profile is available. You can <Link href="/claim-profile" className="underline">connect a profile through a verified claim</Link> later. This is not needed for your private logbook.</p>}
          {options.results.length > 0 ? <ul className={styles.linkList}>{options.results.map((result) => <li key={result.id} className={styles.linkItem}><strong>{result.label}</strong><p className={styles.muted}>{result.rank != null ? `Published rank ${result.rank}` : "No published rank"}{result.score != null ? ` · score ${result.score}` : ""} · read-only</p><button className={styles.secondary} disabled={busy} onClick={() => void updateLink({ link_kind: "personal_result", regatta_id: result.regatta_id, regatta_result_id: result.id })}>Link my official result</button></li>)}</ul> : <p className={`${styles.muted} mt-3`}>No verified matching participation is available. Your saved note is unaffected.</p>}
        </section>
      </>}
      {session.result_links.length > 0 && <section><h3>Manage this entry’s references</h3><ul className={styles.linkList}>{session.result_links.map((link) => <li key={link.id} className={styles.linkItem}><p>{link.available ? link.label || "Published result reference" : "Linked result unavailable"}</p><button disabled={busy} className={styles.danger} onClick={() => void updateLink(null, link.id)}>Remove private reference</button></li>)}</ul></section>}
    </div>}
    {error && <p role="alert" className={`${styles.error} mt-4`}>{error}</p>}<p role="status" className={styles.status}>{status}</p>
  </section>;
}

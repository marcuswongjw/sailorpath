"use client";

import { useEffect, useRef, useState } from "react";
import type { SailingSession } from "@/lib/logbook/types";
import type { LogbookContext } from "./LogbookBoundary";
import { LogbookError, SessionWriter } from "./client";
import styles from "./logbook.module.css";

export function ResultLinkPicker({ context, session, onSaved }: { context: LogbookContext; session: SailingSession; onSaved: (session: SailingSession) => void }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [status, setStatus] = useState("");
  const ownerRef = useRef<{ active: boolean; writer: SessionWriter } | null>(null);
  useEffect(() => {
    const owner = { active: true, writer: new SessionWriter(context.ensureBook, session, undefined, context.book ?? undefined) };
    ownerRef.current = owner;
    const retire = () => { owner.active = false; owner.writer.retire(); };
    window.addEventListener("sailorpath:logbook-logout", retire);
    return () => { retire(); window.removeEventListener("sailorpath:logbook-logout", retire); };
  }, [context.ensureBook, context.book, session]);

  async function removeReferences() {
    const owner = ownerRef.current;
    if (!owner?.active || busy || !session.result_links.length) return;
    if (!window.confirm("Remove all private result references from this entry? Your reflection, self-reported finish and official results will not be changed.")) return;
    const live = () => owner.active && ownerRef.current === owner;
    setBusy(true); setError(""); setStatus("Removing private result references…");
    try {
      // New official links deliberately fail closed in this release. Clearing
      // all references is supported; never resubmit unavailable historical IDs
      // or unrelated reflection/self-reported fields just to remove a link.
      const updated = await owner.writer.write({ result_links: [] });
      if (!live()) return;
      onSaved(updated);
      setStatus("Private result references removed. Your reflection and official results are unchanged.");
    } catch (failure) {
      if (!live()) return;
      setError(failure instanceof LogbookError && failure.status === 409 ? "The entry changed elsewhere. Your entry is still saved. Reload it before changing references; no stale overwrite was made." : "We could not confirm this reference change. Your entry is still saved. Retry the same action to reconcile its outcome.");
      setStatus("");
    } finally { if (live()) setBusy(false); }
  }

  return <section className={`${styles.panel} mt-6`} aria-labelledby="result-link-title">
    <h2 id="result-link-title">Official-result links unavailable</h2>
    <p className={`${styles.muted} mt-2`}>Official-result linking is not available in this release while source approval is being established. Your private reflection and self-reported finish work without it.</p>
    <p className={`${styles.muted} mt-2`}>To record race context, edit your entry and add a private self-reported finish. It is your recollection, not an official result, and never changes public rankings.</p>
    {session.result_links.length > 0 && <section className="mt-4" aria-label="Existing private result references">
      <h3>Existing private references</h3>
      <p className={styles.muted}>Unavailable references do not affect your saved reflection. You can keep them as they are or explicitly remove them all.</p>
      <ul className={styles.linkList}>{session.result_links.map((link) => <li key={link.id} className={styles.linkItem}>{link.available ? link.label || "Existing private result reference" : "Linked result unavailable"}</li>)}</ul>
      <button disabled={busy} className={styles.danger} onClick={() => void removeReferences()}>{busy ? "Removing references…" : "Remove all private result references"}</button>
    </section>}
    {error && <p role="alert" className={`${styles.error} mt-4`}>{error}</p>}
    <p role="status" className={styles.status}>{status}</p>
  </section>;
}

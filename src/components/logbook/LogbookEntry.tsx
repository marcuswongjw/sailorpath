"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import { ArrowLeft, LockKeyhole } from "lucide-react";
import type { SailingSession } from "@/lib/logbook/types";
import { LogbookBoundary, useLogbookContext } from "./LogbookBoundary";
import { LogbookError, privateRequest, sessionPath } from "./client";
import { SessionEditor } from "./SessionEditor";
import { SessionCard } from "./SessionCard";
import { ResultLinkPicker } from "./ResultLinkPicker";
import { clearDeviceDraft, deviceKey } from "./form-state";
import styles from "./logbook.module.css";

export function NewLogbookEntry() {
  return <LogbookBoundary returnPath="/logbook/new"><NewEntry /></LogbookBoundary>;
}
function NewEntry() { return <SessionEditor context={useLogbookContext()} />; }
export function LogbookEntry({ sessionId }: { sessionId: string }) {
  return <LogbookBoundary returnPath={`/logbook/${sessionId}`}><Entry sessionId={sessionId} /></LogbookBoundary>;
}
function Entry({ sessionId }: { sessionId: string }) {
  const context = useLogbookContext();
  const router = useRouter();
  const [session, setSession] = useState<SailingSession | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [editing, setEditing] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const [retry, setRetry] = useState(0);
  useEffect(() => {
    let active = true;
    async function load() {
      setLoading(true); setError("");
      try {
        if (!context.book) throw new LogbookError("Entry not available in this account.", 404);
        const result = await privateRequest<{ session: SailingSession }>(sessionPath(context.book.id, sessionId));
        if (active) { setSession(result.session); setEditing(result.session.status === "draft"); }
      } catch (failure) {
        if (active) setError(failure instanceof LogbookError && failure.status === 404 ? "This entry is unavailable or does not belong to your signed-in account." : failure instanceof LogbookError && failure.status === 401 ? "Your sign-in expired. Sign in again to open this private entry." : "We could not open this entry. Please retry; your online entry has not been changed.");
      } finally { if (active) setLoading(false); }
    }
    void load();
    return () => { active = false; };
  }, [context.book, sessionId, retry]);
  async function deleteEntry() {
    if (!session || deleting || !window.confirm("Permanently delete this private entry and its private references? Official results are never changed. This cannot be undone.")) return;
    setDeleting(true); setError("");
    try {
      await privateRequest<{ deleted: true }>(sessionPath(session.logbook_id, session.id), { method: "DELETE", body: JSON.stringify({ expected_revision: session.revision }) });
      clearDeviceDraft(deviceKey(context.accountId, session.id));
      router.push("/logbook");
    } catch (failure) {
      setError(failure instanceof LogbookError && failure.status === 409 ? "This entry changed elsewhere and was not deleted. Reload it to review the newer version before deleting." : "We could not confirm deletion. Reload to check whether the entry is still available before trying again.");
    } finally { setDeleting(false); }
  }
  if (loading) return <main className={styles.root}><p role="status">Opening your entry…</p></main>;
  if (editing && session) return <SessionEditor key={session.id} context={context} initial={session} onCancel={() => { if (session.status === "draft") router.push("/logbook"); else setEditing(false); }} />;
  return <main className={styles.root}><Link className={styles.back} href="/logbook"><ArrowLeft size={17} aria-hidden="true" />My logbook</Link>
    {error && <div className={styles.alert} role="alert"><p>{error}</p><div className={styles.actions}><button className={styles.secondary} onClick={() => setRetry((value) => value + 1)}>Reload entry</button><Link className={styles.secondary} href={`/login?next=${encodeURIComponent(`/logbook/${sessionId}`)}`}>Sign in again</Link></div></div>}
    {session && <><header className={styles.header}><div><span className={styles.eyebrow}>A sail worth remembering</span><h1>Your sailing entry</h1><p className={`${styles.privacy} mt-3`}><LockKeyhole size={15} aria-hidden="true" />Only you can see this entry</p></div><button className={styles.primary} disabled={deleting} onClick={() => setEditing(true)}>Edit entry</button></header><SessionCard session={session} full actions={false} /><ResultLinkPicker key={`${session.id}-${retry}`} context={context} session={session} onSaved={setSession} /><div className={`${styles.actions} mt-6`}><Link href="/logbook/new" className={styles.secondary}>Log another sail</Link><button className={styles.danger} disabled={deleting} onClick={() => void deleteEntry()}>{deleting ? "Deleting…" : "Delete entry"}</button></div></>}
  </main>;
}

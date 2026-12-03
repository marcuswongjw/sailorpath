"use client";

import Link from "next/link";
import { useCallback, useEffect, useRef, useState } from "react";
import { BookOpen, Download, LockKeyhole, Plus } from "lucide-react";
import type { SailingSession, SessionStatus } from "@/lib/logbook/types";
import { LogbookBoundary, useLogbookContext } from "./LogbookBoundary";
import { bookPath, LogbookError, privateRequest, sessionPath } from "./client";
import { durationLabel, SessionCard } from "./SessionCard";
import styles from "./logbook.module.css";

type Page = { sessions: SailingSession[]; has_more: boolean };
const empty: Page = { sessions: [], has_more: false };

export function LogbookList({ savedId }: { savedId?: string }) {
  return <LogbookBoundary returnPath="/logbook"><List savedId={savedId} /></LogbookBoundary>;
}
function List({ savedId }: { savedId?: string }) {
  const context = useLogbookContext();
  const [saved, setSaved] = useState<Page>(empty);
  const [drafts, setDrafts] = useState<Page>(empty);
  const [loading, setLoading] = useState(Boolean(context.book));
  const [loadingMore, setLoadingMore] = useState<SessionStatus | null>(null);
  const [error, setError] = useState("");
  const [listFailed, setListFailed] = useState(false);
  const [retry, setRetry] = useState(0);
  const [exporting, setExporting] = useState(false);
  const [exportError, setExportError] = useState("");
  const ownerEpoch = useRef({ active: false, accountId: context.accountId, bookId: context.book?.id });
  const exportController = useRef<AbortController | null>(null);
  const [justSaved, setJustSaved] = useState<SailingSession | null>(null);
  useEffect(() => {
    const owner = { active: true, accountId: context.accountId, bookId: context.book?.id };
    ownerEpoch.current = owner;
    const retire = () => {
      owner.active = false;
      exportController.current?.abort();
      exportController.current = null;
    };
    // Retire synchronously on account change/logout, not only once React has
    // committed the boundary's unmount. Also cover ordinary navigation away.
    window.addEventListener("sailorpath:logbook-logout", retire);
    return () => { retire(); window.removeEventListener("sailorpath:logbook-logout", retire); };
  }, [context.accountId, context.book?.id]);
  const loadPage = useCallback((status: SessionStatus, offset: number) => privateRequest<Page>(`${bookPath(context.book!.id)}/sessions?status=${status}&limit=30&offset=${offset}`), [context.book]);
  useEffect(() => {
    let active = true;
    queueMicrotask(() => {
      if (!active) return;
      setJustSaved(null);
      if (!context.book) return;
      setLoading(true); setError(""); setListFailed(false);
      void Promise.all([loadPage("saved", 0), loadPage("draft", 0)]).then(([sessions, unfinished]) => {
        if (!active) return;
        setSaved(sessions); setDrafts(unfinished);
        if (savedId) {
          const loaded = sessions.sessions.find((entry) => entry.id === savedId);
          if (loaded?.status === "saved") setJustSaved(loaded);
          else if (!loaded) {
            // Historical save feedback is optional. A stale bookmark or failed
            // lookup must neither block nor invalidate the successful lists.
            void privateRequest<{ session: SailingSession }>(sessionPath(context.book!.id, savedId))
              .then(({ session }) => { if (active && session.status === "saved") setJustSaved(session); })
              .catch(() => { /* Omit unavailable feedback; the lists are valid. */ });
          }
        }
      }).catch((failure: unknown) => {
        if (active) {
          setListFailed(true);
          setError(failure instanceof LogbookError && failure.status === 401 ? "Your sign-in expired. Sign in again to view your entries." : "We could not load your entries. This is not an empty logbook. Retry to see your saved sessions and drafts.");
        }
      }).finally(() => { if (active) setLoading(false); });
    });
    return () => { active = false; };
  }, [context.book, loadPage, retry, savedId]);
  async function more(status: SessionStatus) {
    if (loadingMore) return;
    setLoadingMore(status); setError("");
    try {
      const prior = status === "saved" ? saved : drafts;
      const page = await loadPage(status, prior.sessions.length);
      const update = { ...page, sessions: [...prior.sessions, ...page.sessions.filter((session) => !prior.sessions.some((item) => item.id === session.id))] };
      if (status === "saved") setSaved(update); else setDrafts(update);
    } catch { setError("The next page could not be loaded. Entries already loaded are still shown. Please retry Load more."); }
    finally { setLoadingMore(null); }
  }
  async function exportBook() {
    const owner = ownerEpoch.current;
    if (!context.book || exporting || exportController.current || !owner.active) return;
    const controller = new AbortController();
    exportController.current = controller;
    const live = () => owner.active && ownerEpoch.current === owner && !controller.signal.aborted
      && owner.accountId === context.accountId && owner.bookId === context.book?.id;
    setExporting(true); setExportError("");
    try {
      const body = await privateRequest<unknown>(`${bookPath(context.book.id)}/export`, {
        signal: controller.signal, headers: { "X-Logbook-Account": owner.accountId },
      });
      // Cancellation alone is insufficient if a completed response wins the
      // race. Check the original owner epoch immediately before file effects.
      if (!live()) return;
      const url = URL.createObjectURL(new Blob([JSON.stringify(body, null, 2)], { type: "application/json" }));
      const anchor = document.createElement("a"); anchor.href = url; anchor.download = "sailorpath-private-logbook.json"; anchor.click();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    } catch { if (live()) setExportError("Your private export could not be downloaded. Please retry. No entries were changed."); }
    finally {
      if (live()) setExporting(false);
      if (exportController.current === controller) exportController.current = null;
    }
  }
  const minutes = saved.sessions.reduce((total, session) => total + (session.duration_minutes ?? 0), 0);
  const knownCount = saved.sessions.filter((session) => session.duration_minutes != null).length;
  const initialFailed = Boolean(listFailed && !saved.sessions.length && !drafts.sessions.length && context.book);
  return <div className={styles.root}>
    <header className={styles.header}><div><span className={styles.eyebrow}><BookOpen size={15} aria-hidden="true" />Your sailing, remembered</span><h1>My logbook</h1><p className={styles.subtitle}>Every sail has something to teach you. Keep the moments, find your next step.</p><p className={styles.privacy}><LockKeyhole size={14} aria-hidden="true" />Private to your account · No profile claim needed</p></div><Link href="/logbook/new" className={styles.primary}><Plus size={18} aria-hidden="true" />Log a sail</Link></header>
    {justSaved && savedId === justSaved.id && <div className={styles.notice} role="status"><strong>Entry saved — Saved to your private logbook</strong><p>Your reflection is private.</p><Link className={styles.secondary} href={`/logbook/${encodeURIComponent(justSaved.id)}`}>View entry</Link></div>}
    {justSaved && !saved.sessions.some((entry) => entry.id === justSaved.id) && <section className={styles.section} aria-label="Just saved entry"><SessionCard session={justSaved} highlighted /></section>}
    {error && <div role="alert" className={styles.alert}><p>{error}</p><div className={styles.actions}><button className={styles.secondary} onClick={() => { setLoading(true); setError(""); setRetry((value) => value + 1); }}>Retry loading</button><Link className={styles.secondary} href="/login?next=%2Flogbook">Sign in again</Link></div></div>}
    {loading ? <p role="status">Loading your sessions and drafts…</p> : !initialFailed && <>
      <section className={styles.stats} aria-label="Logbook summary"><div className={styles.stat}><strong>{saved.sessions.length}{saved.has_more ? "+" : ""}</strong><span className={styles.muted}>{saved.has_more ? "Saved sessions loaded" : "Saved sessions"}</span></div><div className={styles.stat}><strong>{minutes ? durationLabel(minutes) : "—"}</strong><span className={styles.muted}>{saved.has_more ? "Known duration, loaded entries" : "Known sailing time"} · {knownCount}/{saved.sessions.length} recorded</span></div><div className={styles.stat}><strong>{drafts.sessions.length}{drafts.has_more ? "+" : ""}</strong><span className={styles.muted}>Drafts{drafts.has_more ? " loaded" : ""} · not in totals</span></div></section>
      <section className={styles.section} aria-labelledby="saved-title"><h2 id="saved-title">Saved sails</h2>{saved.sessions.length ? <div className={styles.cards}>{saved.sessions.map((session) => <SessionCard key={session.id} session={session} highlighted={session.id === savedId} />)}</div> : <div className={styles.empty}><BookOpen size={36} aria-hidden="true" /><h2>Your next sail starts with the last one.</h2><p>Training, racing or a quiet afternoon afloat. A sentence is all it takes to keep what you learned.</p><Link className={styles.primary} href="/logbook/new">Log your first sail</Link></div>}{saved.has_more && <button className={`${styles.secondary} mt-4`} disabled={Boolean(loadingMore)} onClick={() => void more("saved")}>{loadingMore === "saved" ? "Loading…" : "Load more saved sails"}</button>}</section>
      {(drafts.sessions.length > 0 || drafts.has_more) && <section className={styles.section} aria-labelledby="draft-title"><h2 id="draft-title">Drafts · pick up where you left off</h2><p className={`${styles.muted} mb-4`}>Unfinished entries stay separate from your sailing totals.</p><div className={styles.cards}>{drafts.sessions.map((session) => <SessionCard key={session.id} session={session} />)}</div>{drafts.has_more && <button className={`${styles.secondary} mt-4`} disabled={Boolean(loadingMore)} onClick={() => void more("draft")}>{loadingMore === "draft" ? "Loading…" : "Load more drafts"}</button>}</section>}
      {exportError && <p role="alert" className={styles.alert}>{exportError}</p>}
      <footer className={styles.footer}><div className={styles.actions}>{context.book && <button className={styles.secondary} disabled={exporting} onClick={() => void exportBook()}><Download size={16} aria-hidden="true" />{exporting ? "Preparing export…" : "Export private logbook (JSON)"}</button>}</div><p className={styles.muted}>Exports contain private notes and drafts. Keep downloaded files somewhere you trust. Unknown duration is never counted as zero sailing time.</p></footer>
    </>}
  </div>;
}

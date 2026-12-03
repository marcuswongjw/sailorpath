"use client";

import Link from "next/link";
import { createContext, useCallback, useContext, useEffect, useRef, useState, type ReactNode } from "react";
import { LockKeyhole } from "lucide-react";
import type { Logbook } from "@/lib/logbook/types";
import { LogbookError, privateRequest } from "./client";
import styles from "./logbook.module.css";

export type LogbookContext = { accountId: string; book: Logbook | null; ensureBook: () => Promise<Logbook> };
type State = { kind: "loading" } | { kind: "signedout" } | { kind: "error"; message: string } | { kind: "ready"; accountId: string; book: Logbook | null };
const Context = createContext<LogbookContext | null>(null);
export function useLogbookContext() {
  const value = useContext(Context);
  if (!value) throw new Error("Logbook context is required.");
  return value;
}

export function SignInNotice({ returnPath }: { returnPath: string }) {
  // Only known internal logbook paths are allowed; never put form contents here.
  const safe = /^\/logbook(?:\/(?:new|[a-zA-Z0-9-]+))?$/.test(returnPath) ? returnPath : "/logbook";
  return <div className={styles.empty}>
    <LockKeyhole size={36} aria-hidden="true" />
    <h1>Your own space to reflect</h1>
    <p>Log training, racing or a sail just for fun. Your private logbook needs no claimed profile, equipment or official result.</p>
    <Link className={styles.primary} href={`/login?next=${encodeURIComponent(safe)}`}>Sign in to your logbook</Link>
  </div>;
}

export function LogbookBoundary({ returnPath, children }: { returnPath: string; children: ReactNode }) {
  const [state, setState] = useState<State>({ kind: "loading" });
  const [reload, setReload] = useState(0);
  const bookRef = useRef<Logbook | null>(null);
  const createRef = useRef<Promise<Logbook> | null>(null);
  const accountRef = useRef<string | null>(null);
  const epochRef = useRef(0);
  useEffect(() => {
    let active = true;
    const epoch = ++epochRef.current;
    async function load() {
      setState({ kind: "loading" });
      bookRef.current = null;
      createRef.current = null;
      accountRef.current = null;
      try {
        const account = await privateRequest<{ user?: { id?: string }; profile?: { id?: string } }>("/api/account");
        const accountId = account.user?.id ?? account.profile?.id;
        if (!accountId) throw new LogbookError("Your account could not be verified. Please retry.", 503);
        if (!active || epoch !== epochRef.current) return;
        const { logbooks } = await privateRequest<{ logbooks: Logbook[] }>("/api/account/logbooks", { headers: { "X-Logbook-Account": accountId } });
        if (!active || epoch !== epochRef.current) return;
        bookRef.current = logbooks[0] ?? null;
        accountRef.current = accountId;
        setState({ kind: "ready", accountId, book: bookRef.current });
      } catch (error) {
        if (!active || epoch !== epochRef.current) return;
        setState(error instanceof LogbookError && error.status === 401 ? { kind: "signedout" } : { kind: "error", message: "We could not load your private logbook. This is not an empty logbook. Please try again." });
      }
    }
    void load();
    return () => { active = false; accountRef.current = null; };
  }, [reload]);
  useEffect(() => {
    const logout = () => { ++epochRef.current; accountRef.current = null; bookRef.current = null; createRef.current = null; setState({ kind: "signedout" }); };
    let checking = false;
    const verifyAccount = async () => {
      if (checking || !accountRef.current) return;
      checking = true;
      try {
        const account = await privateRequest<{ user?: { id?: string } }>("/api/account");
        if (account.user?.id && accountRef.current && account.user.id !== accountRef.current) {
          // Notify the editor before removing it so pending operations are
          // retired. Never restore/upload the former account's draft here.
          window.dispatchEvent(new Event("sailorpath:logbook-logout"));
        }
      } catch { /* Expired auth keeps in-memory text; a save offers sign-in. */ }
      finally { checking = false; }
    };
    const visibility = () => { if (document.visibilityState === "visible") void verifyAccount(); };
    window.addEventListener("sailorpath:logbook-logout", logout);
    window.addEventListener("focus", verifyAccount);
    document.addEventListener("visibilitychange", visibility);
    return () => {
      window.removeEventListener("sailorpath:logbook-logout", logout);
      window.removeEventListener("focus", verifyAccount);
      document.removeEventListener("visibilitychange", visibility);
    };
  }, []);
  const ensureBook = useCallback(async () => {
    const accountId = accountRef.current;
    const epoch = epochRef.current;
    if (!accountId) throw new LogbookError("Sign in again before saving.", 401);
    if (bookRef.current) return bookRef.current;
    const account = await privateRequest<{ user?: { id?: string } }>("/api/account");
    if (account.user?.id !== accountId || epoch !== epochRef.current || accountRef.current !== accountId) throw new LogbookError("Your signed-in account changed. Keep your text here and sign in to the original account to save it.", 401);
    createRef.current ??= privateRequest<{ logbook: Logbook }>("/api/account/logbooks", { method: "POST", headers: { "X-Logbook-Account": accountId }, body: JSON.stringify({ title: "My logbook" }) })
      .then(({ logbook }) => {
        if (epoch !== epochRef.current || accountRef.current !== accountId) throw new LogbookError("Sign in again before saving.", 401);
        bookRef.current = logbook;
        return logbook;
      })
      .catch((error: unknown) => { createRef.current = null; throw error; });
    return createRef.current;
  }, []);
  if (state.kind === "loading") return <div className={styles.root}><p role="status">Opening your private logbook…</p></div>;
  if (state.kind === "signedout") return <div className={styles.root}><SignInNotice returnPath={returnPath} /></div>;
  if (state.kind === "error") return <div className={styles.root}><div className={styles.alert} role="alert"><p>{state.message}</p><button className={styles.secondary} onClick={() => setReload((n) => n + 1)}>Retry loading</button></div></div>;
  return <Context.Provider key={state.accountId} value={{ accountId: state.accountId, book: state.book, ensureBook }}>{children}</Context.Provider>;
}

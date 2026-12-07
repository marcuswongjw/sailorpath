"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { useRouter } from "next/navigation";
import { cookieHeaderHasAuthSession } from "@/lib/supabase/authCookie";

export type OwnedSailor = {
  id: string;
  name: string;
  handle: string;
  /** parent | sailor | other — how this account relates to the athlete */
  ownerRelation?: string | null;
};

type AccountState = {
  email: string | null;
  role: string | null;
  isSuperadmin: boolean;
  owned: OwnedSailor[];
  /** Auth + first account load finished */
  ready: boolean;
  /** Re-fetch /api/account (e.g. after claim) */
  refresh: () => Promise<void>;
  signOut: () => Promise<void>;
};

const AccountContext = createContext<AccountState | null>(null);

function clearPrivateBrowserStorage() {
  try {
    localStorage.removeItem("sailorpath_race_checklist");
    localStorage.removeItem("sailorpath_custom_checklist_items");
    for (let i = localStorage.length - 1; i >= 0; i--) {
      const key = localStorage.key(i);
      if (
        key?.startsWith("sailorpath:private-logbook:v1:") ||
        key?.startsWith("sailorpath:parent-checklist:v1:")
      ) {
        localStorage.removeItem(key);
      }
    }
  } catch {
    // Unavailable browser storage must never prevent session termination.
  }
}

/**
 * Single shared /api/account fetch for header, footer, and any consumer.
 * Avoids double network on every page.
 */
export function AccountProvider({ children }: { children: ReactNode }) {
  const router = useRouter();
  const [email, setEmail] = useState<string | null>(null);
  const [role, setRole] = useState<string | null>(null);
  const [isSuperadmin, setIsSuperadmin] = useState(false);
  const [owned, setOwned] = useState<OwnedSailor[]>([]);
  const [ready, setReady] = useState(false);
  const active = useRef(false);
  const currentUserId = useRef<string | null>(null);
  const identityEpoch = useRef(0);
  const requestSequence = useRef(0);
  const signingOut = useRef(false);
  const pendingRequest = useRef<{
    controller: AbortController;
    timeoutId: ReturnType<typeof setTimeout>;
  } | null>(null);

  const clearIdentityState = useCallback(() => {
    setOwned([]);
    setRole(null);
    setIsSuperadmin(false);
  }, []);

  const abortAccountLoad = useCallback(() => {
    const pending = pendingRequest.current;
    pendingRequest.current = null;
    if (pending) {
      clearTimeout(pending.timeoutId);
      pending.controller.abort();
    }
  }, []);

  const invalidateIdentity = useCallback(() => {
    // Aborting alone cannot retire a response whose body is already settling.
    identityEpoch.current += 1;
    abortAccountLoad();
  }, [abortAccountLoad]);

  const loadAccount = useCallback(async () => {
    if (!active.current || signingOut.current) return;
    abortAccountLoad();
    const epoch = identityEpoch.current;
    const userId = currentUserId.current;
    const sequence = ++requestSequence.current;
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 10_000);
    const pending = { controller, timeoutId };
    pendingRequest.current = pending;
    const isCurrent = () => active.current && !signingOut.current
      && identityEpoch.current === epoch && currentUserId.current === userId
      && requestSequence.current === sequence && !controller.signal.aborted;
    try {
      const res = await fetch("/api/account", {
        credentials: "include",
        signal: controller.signal,
      });
      if (!isCurrent()) return;
      if (!res.ok) {
        if (res.status === 401) clearIdentityState();
        return;
      }
      const data = await res.json();
      if (!isCurrent()) return;
      setOwned(data.owned || []);
      if (data.email || data.user?.id || data.role) {
        setEmail((prev) => data.email || prev || data.user?.fullName || "Account");
      }
      const r = data.role || null;
      setRole(r);
      setIsSuperadmin(r === "superadmin" || Boolean(data.isSuperadmin));
    } catch {
      // Transient errors preserve only this identity's existing state. A real
      // identity change clears it synchronously before starting another load.
    } finally {
      clearTimeout(timeoutId);
      if (pendingRequest.current === pending) pendingRequest.current = null;
    }
  }, [abortAccountLoad, clearIdentityState]);

  useEffect(() => {
    let unsub: (() => void) | undefined;
    let cancelled = false;
    active.current = true;
    const initialEpoch = identityEpoch.current;
    const cleanup = () => {
      cancelled = true;
      active.current = false;
      invalidateIdentity();
      unsub?.();
    };

    if (!cookieHeaderHasAuthSession(document.cookie)) {
      const id = window.setTimeout(() => {
        if (cancelled) return;
        // React can retain state while retiring effects. Cookie loss during
        // that interval must not revive the former account on resumption.
        const hadIdentity = currentUserId.current !== null;
        invalidateIdentity();
        currentUserId.current = null;
        setEmail(null);
        clearIdentityState();
        if (hadIdentity) {
          window.dispatchEvent(new Event("sailorpath:logbook-logout"));
          try {
            for (let i = localStorage.length - 1; i >= 0; i--) {
              const key = localStorage.key(i);
              if (key?.startsWith("sailorpath:private-logbook:v1:")) localStorage.removeItem(key);
            }
          } catch { /* Unavailable storage must not preserve stale identity. */ }
        }
        setReady(true);
      }, 0);
      return () => {
        window.clearTimeout(id);
        cleanup();
      };
    }

    (async () => {
      try {
        const { createBrowserSupabase } = await import("@/lib/supabase/browser");
        if (cancelled) return;
        const supabase = createBrowserSupabase();
        const {
          data: { session },
        } = await supabase.auth.getSession();
        if (cancelled) return;
        // An explicit logout can finish while getSession is still pending.
        const useInitialSession = identityEpoch.current === initialEpoch && !signingOut.current;
        if (useInitialSession) {
          const nextUserId = session?.user?.id ?? null;
          if (nextUserId !== currentUserId.current) {
            invalidateIdentity();
            clearIdentityState();
          }
          currentUserId.current = nextUserId;
          setEmail(session?.user?.email || session?.user?.phone || (session?.user ? "Account" : null));
          if (!session?.user) clearIdentityState();
        }
        setReady(true);
        const initialLoadEpoch = identityEpoch.current;

        // Subscribe before awaiting the first account load, so switches during
        // that load are observed and cleanup already owns the subscription.
        const { data } = supabase.auth.onAuthStateChange((_e, s) => {
          if (cancelled || signingOut.current) return;
          const nextUserId = s?.user?.id ?? null;
          if (nextUserId !== currentUserId.current) {
            invalidateIdentity();
            currentUserId.current = nextUserId;
            clearIdentityState();
            window.dispatchEvent(new Event("sailorpath:logbook-logout"));
            clearPrivateBrowserStorage();
          }
          setEmail(s?.user?.email || s?.user?.phone || (s?.user ? "Account" : null));
          if (s?.user) void loadAccount();
          else clearIdentityState();
        });
        unsub = () => data.subscription.unsubscribe();
        if (useInitialSession && identityEpoch.current === initialLoadEpoch) await loadAccount();
      } catch {
        if (!cancelled) setReady(true);
      }
    })();

    return cleanup;
  }, [clearIdentityState, invalidateIdentity, loadAccount]);

  const signOut = useCallback(async () => {
    if (!active.current || signingOut.current) return;
    // The private logbook can warn about unsaved text without delaying logout
    // for a network save. No private draft should remain after explicit logout.
    const beforeLogout = new Event("sailorpath:logbook-before-logout", { cancelable: true });
    if (!window.dispatchEvent(beforeLogout)) return;
    signingOut.current = true;
    currentUserId.current = null;
    invalidateIdentity();
    setEmail(null);
    clearIdentityState();
    window.dispatchEvent(new Event("sailorpath:logbook-logout"));
    clearPrivateBrowserStorage();
    try {
      const { createBrowserSupabase } = await import("@/lib/supabase/browser");
      await createBrowserSupabase().auth.signOut();
    } catch {
      /* ignore */
    }
    signingOut.current = false;
    if (!active.current) return;
    router.replace("/");
    router.refresh();
  }, [clearIdentityState, invalidateIdentity, router]);

  const value = useMemo<AccountState>(
    () => ({
      email,
      role,
      isSuperadmin,
      owned,
      ready,
      refresh: loadAccount,
      signOut,
    }),
    [email, role, isSuperadmin, owned, ready, loadAccount, signOut]
  );

  return (
    <AccountContext.Provider value={value}>{children}</AccountContext.Provider>
  );
}

export function useOptionalAccount(): AccountState | null {
  return useContext(AccountContext);
}

export function useAccount(): AccountState {
  const ctx = useContext(AccountContext);
  if (!ctx) {
    throw new Error("useAccount must be used within AccountProvider");
  }
  return ctx;
}

/** Safe for optional consumers outside provider (returns guest defaults). */
export function useAccountOptional(): AccountState | null {
  return useContext(AccountContext);
}

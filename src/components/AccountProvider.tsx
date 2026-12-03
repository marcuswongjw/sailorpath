"use client";

import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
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

  const loadAccount = useCallback(async () => {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 10_000);
    try {
      const res = await fetch("/api/account", {
        credentials: "include",
        signal: controller.signal,
      });
      if (!res.ok) {
        if (res.status === 401) {
          setOwned([]);
          setRole(null);
          setIsSuperadmin(false);
        }
        return;
      }
      const data = await res.json();
      setOwned(data.owned || []);
      if (data.email || data.user?.id || data.role) {
        setEmail((prev) => data.email || prev || data.user?.fullName || "Account");
      }
      const r = data.role || null;
      setRole(r);
      setIsSuperadmin(r === "superadmin" || Boolean(data.isSuperadmin));
    } catch {
      // Network or transient error or timeout: preserve existing session state
    } finally {
      clearTimeout(timeoutId);
    }
  }, []);

  useEffect(() => {
    let unsub: (() => void) | undefined;
    let cancelled = false;

    if (!cookieHeaderHasAuthSession(document.cookie)) {
      const id = window.setTimeout(() => {
        if (!cancelled) setReady(true);
      }, 0);
      return () => {
        cancelled = true;
        window.clearTimeout(id);
      };
    }

    (async () => {
      try {
        const { createBrowserSupabase } = await import("@/lib/supabase/browser");
        const supabase = createBrowserSupabase();
        const {
          data: { session },
        } = await supabase.auth.getSession();
        if (cancelled) return;
        setEmail(session?.user?.email || session?.user?.phone || (session?.user ? "Account" : null));
        setReady(true);
        if (session?.user) {
          await loadAccount();
        } else {
          setIsSuperadmin(false);
          setOwned([]);
          setRole(null);
          await loadAccount();
        }

        let currentUserId = session?.user?.id ?? null;
        const { data } = supabase.auth.onAuthStateChange((_e, s) => {
          const nextUserId = s?.user?.id ?? null;
          if (nextUserId !== currentUserId) {
            window.dispatchEvent(new Event("sailorpath:logbook-logout"));
            try {
              for (let i = localStorage.length - 1; i >= 0; i--) {
                const key = localStorage.key(i);
                if (key?.startsWith("sailorpath:private-logbook:v1:")) localStorage.removeItem(key);
              }
            } catch { /* Auth changes must not be blocked by unavailable storage. */ }
            currentUserId = nextUserId;
          }
          setEmail(s?.user?.email || s?.user?.phone || (s?.user ? "Account" : null));
          if (s?.user) void loadAccount();
          else {
            setIsSuperadmin(false);
            setOwned([]);
            setRole(null);
          }
        });
        unsub = () => data.subscription.unsubscribe();
      } catch {
        if (!cancelled) setReady(true);
      }
    })();

    return () => {
      cancelled = true;
      unsub?.();
    };
  }, [loadAccount]);

  const signOut = useCallback(async () => {
    // The private logbook can warn about unsaved text without delaying logout
    // for a network save. No private draft should remain after explicit logout.
    const beforeLogout = new Event("sailorpath:logbook-before-logout", { cancelable: true });
    if (!window.dispatchEvent(beforeLogout)) return;
    window.dispatchEvent(new Event("sailorpath:logbook-logout"));
    try {
      for (let i = localStorage.length - 1; i >= 0; i--) {
        const key = localStorage.key(i);
        if (key?.startsWith("sailorpath:private-logbook:v1:")) localStorage.removeItem(key);
      }
    } catch {
      // Unavailable browser storage must never prevent session termination.
    }
    try {
      const { createBrowserSupabase } = await import("@/lib/supabase/browser");
      await createBrowserSupabase().auth.signOut();
    } catch {
      /* ignore */
    }
    setEmail(null);
    setRole(null);
    setIsSuperadmin(false);
    setOwned([]);
    router.replace("/");
    router.refresh();
  }, [router]);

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

"use client";

import { useEffect } from "react";
import { AUTH_RETURN_PARAM, readAuthReturn } from "@/lib/auth/authReturn";
import { trackClientUsage } from "@/lib/clientUsage";

/**
 * Records a provider (Google or Telegram) sign-in return as `register` (new
 * account) or `login` (existing account), using the server-set `sp_auth`
 * marker, then strips the marker so it never lingers in URLs. Fires at most
 * once per load.
 */
export function AuthReturnBeacon() {
  useEffect(() => {
    if (typeof window === "undefined") return;
    const marker = readAuthReturn(window.location.search);
    if (!marker) return;
    const url = new URL(window.location.href);
    url.searchParams.delete(AUTH_RETURN_PARAM);
    window.history.replaceState(null, "", url.pathname + url.search + url.hash);
    trackClientUsage(marker.kind === "new" ? "register" : "login", "/login", {
      mode: marker.provider,
    });
  }, []);
  return null;
}

/**
 * One-time marker appended by the OAuth callback so the browser can record
 * whether a provider sign-in created a new account or returned an existing one.
 * The marker is stripped from the URL by `AuthReturnBeacon` on first render.
 *
 * Pure helpers only — no IO, no request context.
 */

export const AUTH_RETURN_PARAM = "sp_auth";

export type AuthReturnKind = "new" | "returning";

/** A provider sign-in that created the account moments ago. */
export const FRESH_ACCOUNT_WINDOW_MS = 5 * 60_000;

export function isFreshAccount(
  createdAt: string | null | undefined,
  now = Date.now()
): boolean {
  if (!createdAt) return false;
  const created = Date.parse(createdAt);
  if (!Number.isFinite(created)) return false;
  const age = now - created;
  return age >= 0 && age < FRESH_ACCOUNT_WINDOW_MS;
}

export function authReturnKindFor(
  createdAt: string | null | undefined,
  now = Date.now()
): AuthReturnKind {
  return isFreshAccount(createdAt, now) ? "new" : "returning";
}

/**
 * Append the marker to a same-origin destination, preserving its query and hash.
 * External destinations are returned unchanged.
 */
export function withAuthReturn(
  origin: string,
  next: string,
  kind: AuthReturnKind
): string {
  let url: URL;
  try {
    url = new URL(next || "/", origin);
  } catch {
    return next;
  }
  if (url.origin !== new URL(origin).origin) return next;
  url.searchParams.set(AUTH_RETURN_PARAM, kind);
  return url.toString();
}

/** Read the marker from a query string; unknown values are ignored. */
export function readAuthReturn(search: string): AuthReturnKind | null {
  const value = new URLSearchParams(search).get(AUTH_RETURN_PARAM);
  return value === "new" || value === "returning" ? value : null;
}

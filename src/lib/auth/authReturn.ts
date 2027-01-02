/**
 * One-time marker appended by the OAuth callback so the browser can record
 * whether a provider sign-in created a new account or returned an existing one.
 * The marker is stripped from the URL by `AuthReturnBeacon` on first render.
 *
 * Pure helpers only — no IO, no request context.
 */

export const AUTH_RETURN_PARAM = "sp_auth";

export type AuthReturnKind = "new" | "returning";
export type AuthProvider = "google" | "telegram";
export type AuthReturnMarker = { kind: AuthReturnKind; provider: AuthProvider };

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
  kind: AuthReturnKind,
  provider: AuthProvider = "google"
): string {
  let url: URL;
  try {
    url = new URL(next || "/", origin);
  } catch {
    return next;
  }
  if (url.origin !== new URL(origin).origin) return next;
  url.searchParams.set(
    AUTH_RETURN_PARAM,
    provider === "google" ? kind : `${kind}.${provider}`
  );
  return url.toString();
}

/**
 * Read the marker from a query string; unknown values are ignored.
 * `new` / `returning` is the Google form; Telegram appends `.telegram`.
 */
export function readAuthReturn(search: string): AuthReturnMarker | null {
  const value = new URLSearchParams(search).get(AUTH_RETURN_PARAM);
  if (!value) return null;
  const [kind, provider, extra] = value.split(".");
  if (extra !== undefined) return null;
  if (kind !== "new" && kind !== "returning") return null;
  if (provider === undefined) return { kind, provider: "google" };
  if (provider !== "telegram") return null;
  return { kind, provider };
}

/** Opaque same-tab claim journeys, not identities or an authorization mechanism. */
const KEY = "sp_claim_journey_v1";
export const CLAIM_JOURNEY_TTL_MS = 30 * 60 * 1000;
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

type Journey = { id: string; startedAt: number; signInStarted: boolean; authReturned: boolean };

export function normalizeClaimJourneyId(value: unknown): string | null {
  return typeof value === "string" && UUID.test(value.trim()) ? value.trim().toLowerCase() : null;
}

function load(): Journey | null {
  if (typeof window === "undefined") return null;
  try {
    const raw = sessionStorage.getItem(KEY);
    if (!raw) return null;
    const value = JSON.parse(raw) as Partial<Journey>;
    const id = normalizeClaimJourneyId(value.id);
    if (!id || typeof value.startedAt !== "number" || !Number.isFinite(value.startedAt) ||
      value.startedAt > Date.now() || Date.now() - value.startedAt >= CLAIM_JOURNEY_TTL_MS) return null;
    return { id, startedAt: value.startedAt, signInStarted: value.signInStarted === true, authReturned: value.authReturned === true };
  } catch { return null; }
}

function save(value: Journey): boolean {
  try { sessionStorage.setItem(KEY, JSON.stringify(value)); return true; } catch { return false; }
}

export function getClaimJourneyId(create = false): string | null {
  const current = load();
  if (current) return current.id;
  if (!create || typeof window === "undefined") return null;
  try {
    const id = normalizeClaimJourneyId(crypto.randomUUID());
    if (!id) return null;
    return save({ id, startedAt: Date.now(), signInStarted: false, authReturned: false }) ? id : null;
  } catch { return null; }
}

/** Inspect intent only; never store handles, queries or an auth redirect URL. */
export function isClaimIntentUrl(raw: string, origin = "https://sailorpath.com"): boolean {
  try {
    const url = new URL(raw, origin);
    if (url.origin !== new URL(origin).origin) return false;
    const intent = (u: URL) => u.pathname === "/claim-profile" ||
      (u.pathname.startsWith("/sailors/") && u.searchParams.get("claim") === "1");
    if (intent(url)) return true;
    if (!["/login", "/register"].includes(url.pathname)) return false;
    const next = url.searchParams.get("next");
    if (!next) return false;
    const target = new URL(next, origin);
    return target.origin === url.origin && intent(target);
  } catch { return false; }
}

export function markClaimSignInStart(): string | null {
  const id = getClaimJourneyId(true);
  const value = load();
  if (value) save({ ...value, signInStarted: true });
  return id;
}

/** Call only after actual authenticated state, never merely reaching a callback. */
export function takeClaimAuthReturn(): string | null {
  const value = load();
  if (!value?.signInStarted || value.authReturned) return null;
  if (!save({ ...value, authReturned: true })) return null;
  return value.id;
}

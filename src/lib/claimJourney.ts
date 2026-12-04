/** A campaign label only; never pass sailor names, notes, or contact data. */
export function normalizeClaimRef(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const ref = value.trim().slice(0, 80);
  return ref || null;
}

export function profileClaimPath(handle: string, ref?: string | null): string {
  const claimRef = normalizeClaimRef(ref);
  return `/sailors/${encodeURIComponent(handle)}?claim=1${claimRef ? `&ref=${encodeURIComponent(claimRef)}` : ""}`;
}

export function claimLoginPath(handle: string, ref?: string | null): string {
  return `/login?next=${encodeURIComponent(profileClaimPath(handle, ref))}`;
}

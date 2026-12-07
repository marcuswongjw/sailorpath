/**
 * Admin portal host / URL helpers (server + client safe).
 */

function normalizeHostname(host: string): string {
  return host.trim().split(":")[0]?.toLowerCase() ?? "";
}

export function isAdminHost(host: string): boolean {
  const hostname = normalizeHostname(host);
  if (!hostname) return false;
  if (hostname === "admin.sailorpath.com") return true;
  if (hostname === "localhost" || hostname === "127.0.0.1") return true;
  if (
    process.env.ALLOW_PREVIEW_ADMIN !== "false" &&
    hostname.endsWith(".vercel.app")
  ) {
    return true;
  }
  return false;
}

/** The public demo is not part of the authenticated admin workspace and is hidden for logged-in accounts. */
export function shouldShowDemoNavigation(
  host: string,
  ownedSailorCount: number,
  isLoggedIn = false
): boolean {
  const isDedicatedAdminSubdomain =
    host.includes("admin.sailorpath.com") || host.startsWith("admin.");
  return !isDedicatedAdminSubdomain && !isLoggedIn && ownedSailorCount === 0;
}

/** Public marketing/app origin (login lives here). */
export function publicSiteOrigin(): string {
  const raw = process.env.NEXT_PUBLIC_SITE_URL?.trim();
  if (raw) return raw.replace(/\/$/, "");
  if (process.env.VERCEL_URL) return `https://${process.env.VERCEL_URL}`;
  return "https://sailorpath.com";
}

/**
 * The browser must authenticate on the same host that will receive the
 * host-only admin session cookie. Never route an admin guest through the
 * public app origin or a Vercel deployment alias.
 */
export function adminLoginOrigin(host: string): string {
  if (host.includes("admin.sailorpath.com")) {
    return "https://admin.sailorpath.com";
  }
  if (host.includes("localhost") || host.includes("127.0.0.1")) {
    return `http://${host}`;
  }
  if (host.includes("vercel.app")) {
    return `https://${host}`;
  }
  return publicSiteOrigin();
}

/** Where to send the browser after login (admin portal). */
export function adminReturnUrl(host: string, path = "/"): string {
  const cleanPath = path.startsWith("/") ? path : `/${path}`;
  if (host.includes("admin.sailorpath.com")) {
    return `https://admin.sailorpath.com${cleanPath === "/admin" ? "/" : cleanPath}`;
  }
  if (host.includes("localhost") || host.includes("127.0.0.1")) {
    const proto = "http";
    return `${proto}://${host}${cleanPath.startsWith("/admin") ? cleanPath : "/admin"}`;
  }
  if (host.includes("vercel.app")) {
    return `https://${host}${cleanPath.startsWith("/admin") ? cleanPath : "/admin"}`;
  }
  return `${publicSiteOrigin()}/admin`;
}

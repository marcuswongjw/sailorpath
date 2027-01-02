import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { NextRequest } from "next/server";
import { getAuthCookieOptions, safeAuthNext } from "@/lib/supabase/cookie-options";

// Only provider/account dependencies are mocked; callback redirect handling is real.
const callback = vi.hoisted(() => ({ transaction: vi.fn(), complete: vi.fn(), setCookie: vi.fn() }));
vi.mock("next/headers", () => ({ cookies: async () => ({ get: () => ({ value: "test-transaction" }), set: callback.setCookie }) }));
vi.mock("@/lib/supabase/server", () => ({ createServerSupabase: vi.fn() }));
vi.mock("@/lib/telegram/accounts", () => ({ completeTelegramSignIn: callback.complete }));
vi.mock("@/lib/telegram/bot/store", () => ({ optInFromLogin: vi.fn() }));
vi.mock("@/lib/telegram/config", () => ({
  isTelegramLoginConfigured: () => true,
  readTelegramConfig: () => ({ clientId: "test-client", clientSecret: "test-only" }),
}));
vi.mock("@/lib/telegram/jwks", () => ({ verifyTelegramIdTokenFromIssuer: async () => ({ telegramUserId: "123", name: "Test" }) }));
vi.mock("@/lib/telegram/oidc", () => ({
  TELEGRAM_OIDC_COOKIE: "test-oidc",
  TelegramOidcError: class extends Error {},
  assertTelegramState: vi.fn(),
  exchangeTelegramAuthorizationCode: async () => "test-id-token",
  openTelegramTransaction: callback.transaction,
}));
vi.mock("@/lib/telegram/session", () => ({ TelegramFlowError: class extends Error {} }));
import { GET as telegramCallback } from "@/app/auth/telegram/callback/route";

const cookieHosts = [
  ["sailorpath.com", "sailorpath-public-auth"],
  ["www.sailorpath.com", "sailorpath-public-auth"],
  ["admin.sailorpath.com", "sailorpath-admin-auth"],
  [" ADMIN.SAILORPATH.COM:443 ", "sailorpath-admin-auth"],
  ["sailorpath.vercel.app", undefined],
  ["sailorpath-git-feature.vercel.app", undefined],
  ["localhost:3000", undefined],
  ["127.0.0.1:3000", undefined],
  ["admin.sailorpath.com.evil.example", undefined],
  ["other.sailorpath.com", undefined],
  [null, undefined],
  [undefined, undefined],
] as const;

afterEach(() => { vi.unstubAllEnvs(); });

describe("getAuthCookieOptions", () => {
  it("keeps canonical production authentication cookies host-only", () => {
    vi.stubEnv("VERCEL_ENV", "production");
    vi.stubEnv("NEXT_PUBLIC_COOKIE_DOMAIN", ".sailorpath.com");
    const options = getAuthCookieOptions("sailorpath.com");
    expect(options).toEqual({ name: "sailorpath-public-auth", path: "/", sameSite: "lax", secure: true });
    expect(options).not.toHaveProperty("domain");
  });

  it.each(cookieHosts)("uses the same browser/server namespace for host %j", (host, name) => {
    // VERCEL_ENV is not available in browser builds. Server environments must
    // not change the auth or PKCE storage namespace selected for the same host.
    vi.stubEnv("VERCEL_ENV", "");
    const browser = getAuthCookieOptions(host);
    expect(browser?.name).toBe(name);
    for (const environment of ["production", "preview", "development"]) {
      vi.stubEnv("VERCEL_ENV", environment);
      expect(getAuthCookieOptions(host)).toEqual(browser);
    }
    if (name) {
      expect(browser).toMatchObject({ path: "/", sameSite: "lax", secure: true });
      expect(browser).not.toHaveProperty("domain");
    } else {
      expect(browser).toBeUndefined(); // Supabase's default host-only namespace.
    }
  });
});

describe("safeAuthNext", () => {
  it("keeps and normalizes same-site relative paths", () => {
    expect(safeAuthNext("/account?welcome=1")).toBe("/account?welcome=1");
    expect(safeAuthNext(" /one/../account?q=hello world#settings ")).toBe("/account?q=hello%20world#settings");
    expect(safeAuthNext("//evil.example")).toBe("/");
    expect(safeAuthNext("//sailorpath.com/account", "/account")).toBe("/account");
    expect(safeAuthNext("/\\evil.example")).toBe("/");
  });

  it.each(["\t", "\n", "\r", "\0", "\u001f", "\u007f"])("rejects URL control %j before consumer resolution", (control) => {
    const query = new URLSearchParams({ next: `/${control}/evil.example/phish` });
    const safe = safeAuthNext(query.get("next"), "/account", "sailorpath.com");
    expect(safe).toBe("/account");
    expect(new URL(safe, "https://sailorpath.com/auth/telegram/callback").href).toBe("https://sailorpath.com/account");
    expect(safeAuthNext(`/account${control}?secret=1`, "/account")).toBe("/account");
    expect(safeAuthNext(`https://sailor${control}path.com/account`, "/account")).toBe("/account");
  });

  it.each(["/one/..//evil.example/phish", "/%2e%2e//evil.example/phish", "/one/..//sailorpath.com/account"])("rejects ambiguous normalized path %s", (value) => {
    expect(safeAuthNext(value, "/account", "preview.vercel.app")).toBe("/account");
  });

  it("allows SailorPath hosts and local http only", () => {
    expect(safeAuthNext("https://admin.sailorpath.com/admin")).toBe("https://admin.sailorpath.com/admin");
    expect(safeAuthNext("https://sailorpath.com/account")).toBe("https://sailorpath.com/account");
    expect(safeAuthNext("http://localhost:3000/admin")).toBe("http://localhost:3000/admin");
    expect(safeAuthNext("http://127.0.0.1:3000/admin")).toBe("http://127.0.0.1:3000/admin");
    expect(safeAuthNext("http://admin.sailorpath.com/admin")).toBe("/");
    expect(safeAuthNext("https://user:secret@sailorpath.com/account")).toBe("/");
  });

  it("rejects unrelated vercel.app hosts", () => {
    expect(safeAuthNext("https://evil.vercel.app/phish")).toBe("/");
    expect(safeAuthNext("https://vercel.app")).toBe("/");
    expect(safeAuthNext("https://sailorpath.com.evil.vercel.app")).toBe("/");
    expect(safeAuthNext("https://attacker.vercel.app/admin", "/", "sailorpath-git-main.vercel.app")).toBe("/");
  });

  it("allows an absolute redirect only back to the host serving this login", () => {
    expect(safeAuthNext("https://sailorpath-git-main.vercel.app/admin", "/", "sailorpath-git-main.vercel.app")).toBe("https://sailorpath-git-main.vercel.app/admin");
    expect(safeAuthNext("https://evil.example/admin", "/account", "sailorpath.com")).toBe("/account");
  });
});

describe("Telegram callback consumer normalization", () => {
  beforeEach(() => {
    callback.complete.mockReset().mockResolvedValue({ status: "signed-in", userId: "test-user", created: true });
    callback.transaction.mockReset();
    callback.setCookie.mockReset();
  });

  it.each([
    ["/\t/evil.example/phish", "/account"],
    ["/\n/evil.example/phish", "/account"],
    ["/\r/evil.example/phish", "/account"],
    ["/one/..//evil.example/phish", "/account"],
    ["/one/..//sailorpath.com/account", "/account"],
    ["/one/../account?welcome=1#settings", "/account?welcome=1#settings"],
  ])("real successful callback resolves %j only on its serving origin", async (next, expected) => {
    callback.transaction.mockReturnValue({ mode: "login", next, state: "test", verifier: "test", nonce: "test", botAccess: false });
    const request = new NextRequest("https://sailorpath-git-feature.vercel.app/auth/telegram/callback?code=test&state=test");
    const response = await telegramCallback(request);
    expect(response.status).toBe(307);
    const marked = new URL(`https://sailorpath-git-feature.vercel.app${expected}`);
    marked.searchParams.set("sp_auth", "new.telegram");
    expect(response.headers.get("location")).toBe(marked.toString());
    expect(response.headers.get("cache-control")).toBe("private, no-store");
    expect(callback.complete).toHaveBeenCalledTimes(1);
  });

  it("real callback preserves a separately allowed absolute admin URL", async () => {
    callback.transaction.mockReturnValue({ mode: "login", next: "https://admin.sailorpath.com/admin#settings", state: "test", verifier: "test", nonce: "test", botAccess: false });
    const response = await telegramCallback(new NextRequest("https://sailorpath.com/auth/telegram/callback?code=test&state=test"));
    expect(response.headers.get("location")).toBe("https://admin.sailorpath.com/admin#settings");
    expect(response.headers.get("location")).not.toContain("sp_auth");
  });
});

import { describe, expect, it } from "vitest";
import {
  FRESH_ACCOUNT_WINDOW_MS,
  authReturnKindFor,
  isFreshAccount,
  readAuthReturn,
  withAuthReturn,
} from "./authReturn";

const NOW = Date.parse("2027-01-02T03:00:00.000Z");
const ago = (ms: number) => new Date(NOW - ms).toISOString();

describe("isFreshAccount", () => {
  it("treats an account created seconds ago as new", () => {
    expect(isFreshAccount(ago(2_000), NOW)).toBe(true);
  });
  it("treats an older account as returning", () => {
    expect(isFreshAccount(ago(FRESH_ACCOUNT_WINDOW_MS + 1), NOW)).toBe(false);
    expect(isFreshAccount(ago(30 * 24 * 3600_000), NOW)).toBe(false);
  });
  it("rejects missing, invalid or future timestamps", () => {
    expect(isFreshAccount(undefined, NOW)).toBe(false);
    expect(isFreshAccount(null, NOW)).toBe(false);
    expect(isFreshAccount("not a date", NOW)).toBe(false);
    expect(isFreshAccount(new Date(NOW + 60_000).toISOString(), NOW)).toBe(false);
  });
});

describe("authReturnKindFor", () => {
  it("maps freshness to the marker kinds", () => {
    expect(authReturnKindFor(ago(1_000), NOW)).toBe("new");
    expect(authReturnKindFor(ago(3600_000), NOW)).toBe("returning");
    expect(authReturnKindFor(undefined, NOW)).toBe("returning");
  });
});

describe("withAuthReturn", () => {
  const origin = "https://sailorpath.com";
  it("appends the marker to a path destination", () => {
    expect(withAuthReturn(origin, "/account?welcome=1", "new")).toBe(
      "https://sailorpath.com/account?welcome=1&sp_auth=new"
    );
  });
  it("keeps claim intent and ref on a profile destination", () => {
    const out = new URL(
      withAuthReturn(origin, "/sailors/tan-qi?claim=1&ref=home_claim", "returning")
    );
    expect(out.pathname).toBe("/sailors/tan-qi");
    expect(out.searchParams.get("claim")).toBe("1");
    expect(out.searchParams.get("ref")).toBe("home_claim");
    expect(out.searchParams.get("sp_auth")).toBe("returning");
  });
  it("preserves a hash", () => {
    expect(withAuthReturn(origin, "/account#settings", "new")).toBe(
      "https://sailorpath.com/account?sp_auth=new#settings"
    );
  });
  it("leaves external destinations unchanged", () => {
    expect(withAuthReturn(origin, "https://evil.example/account", "new")).toBe(
      "https://evil.example/account"
    );
  });
  it("defaults an empty destination to the home page", () => {
    expect(withAuthReturn(origin, "", "new")).toBe("https://sailorpath.com/?sp_auth=new");
  });
  it("tags Telegram sign-ins with the provider", () => {
    expect(withAuthReturn(origin, "/account#settings", "new", "telegram")).toBe(
      "https://sailorpath.com/account?sp_auth=new.telegram#settings"
    );
  });
});

describe("readAuthReturn", () => {
  it("reads only known marker values", () => {
    expect(readAuthReturn("?sp_auth=new")).toEqual({ kind: "new", provider: "google" });
    expect(readAuthReturn("?sp_auth=returning")).toEqual({
      kind: "returning",
      provider: "google",
    });
    expect(readAuthReturn("?sp_auth=new.telegram")).toEqual({
      kind: "new",
      provider: "telegram",
    });
    expect(readAuthReturn("?sp_auth=returning.telegram")).toEqual({
      kind: "returning",
      provider: "telegram",
    });
    expect(readAuthReturn("?sp_auth=new.google")).toBeNull();
    expect(readAuthReturn("?sp_auth=new.telegram.x")).toBeNull();
    expect(readAuthReturn("?sp_auth=maybe.telegram")).toBeNull();
    expect(readAuthReturn("?sp_auth=other")).toBeNull();
    expect(readAuthReturn("?claim=1")).toBeNull();
    expect(readAuthReturn("")).toBeNull();
  });
});

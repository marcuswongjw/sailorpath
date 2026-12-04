import { describe, expect, it, vi } from "vitest";
import { claimLoginPath, normalizeClaimRef, profileClaimPath } from "./claimJourney";

describe("normalizeClaimRef", () => {
  it.each([undefined, null, "", " \t\n ", 0, 42, false, true, [], ["campaign"], ["first", "second"], {}, new String("campaign")])(
    "rejects empty, non-string, and repeated values: %j",
    (value) => expect(normalizeClaimRef(value)).toBeNull(),
  );

  it("trims a single string and caps it at 80 characters", () => {
    expect(normalizeClaimRef("  club-invite  ")).toBe("club-invite");
    expect(normalizeClaimRef(`  ${"r".repeat(100)}  `)).toBe("r".repeat(80));
    expect(normalizeClaimRef("r".repeat(80))).toHaveLength(80);
  });

  it("does not coerce objects or read names, notes, or contact fields", () => {
    const toString = vi.fn(() => "campaign");
    expect(normalizeClaimRef({ name: "Sailor", notes: "private", email: "private@example.test", toString })).toBeNull();
    expect(toString).not.toHaveBeenCalled();
  });
});

describe("profileClaimPath", () => {
  it.each([undefined, null, "", "  "])("always sets claim=1 without an empty ref: %j", (ref) => {
    expect(profileClaimPath("kimberly", ref)).toBe("/sailors/kimberly?claim=1");
  });

  it.each(["ilca sailor", "lee/kim?claim=0#profile", "李 Sailor", "https://elsewhere.test/sailor", "handle%2Fencoded"])(
    "encodes the handle as one internal sailor path segment: %s",
    (handle) => {
      const path = profileClaimPath(handle);
      expect(path).toBe(`/sailors/${encodeURIComponent(handle)}?claim=1`);
      const url = new URL(path, "https://sailorpath.test");
      expect(url.origin).toBe("https://sailorpath.test");
      expect(url.searchParams.get("claim")).toBe("1");
      expect([...url.searchParams.keys()]).toEqual(["claim"]);
      expect(url.hash).toBe("");
    },
  );

  it("encodes a normalized ref as data, never as additional parameters", () => {
    const ref = "campaign &claim=0&next=https://elsewhere.test/#x";
    const path = profileClaimPath("kimberly", ` ${ref} `);
    expect(path).toBe(`/sailors/kimberly?claim=1&ref=${encodeURIComponent(ref)}`);
    const params = new URL(path, "https://sailorpath.test").searchParams;
    expect(params.get("claim")).toBe("1");
    expect(params.get("ref")).toBe(ref);
    expect([...params.keys()]).toEqual(["claim", "ref"]);
  });

  it("bounds long refs in the generated link", () => {
    const params = new URL(profileClaimPath("kimberly", "c".repeat(120)), "https://sailorpath.test").searchParams;
    expect(params.get("ref")).toBe("c".repeat(80));
  });
});

describe("claimLoginPath", () => {
  it("returns sign-in to the canonical profile with claim intent", () => {
    expect(claimLoginPath("kimberly")).toBe("/login?next=%2Fsailors%2Fkimberly%3Fclaim%3D1");
  });

  it("preserves encoded handles and the bounded campaign through a single next parameter", () => {
    const handle = "lee/kim?profile#1";
    const ref = ` ${"c".repeat(90)} `;
    const path = claimLoginPath(handle, ref);
    expect(path).toBe(`/login?next=${encodeURIComponent(profileClaimPath(handle, ref))}`);
    const login = new URL(path, "https://sailorpath.test");
    expect(login.pathname).toBe("/login");
    expect([...login.searchParams.keys()]).toEqual(["next"]);
    const profile = new URL(login.searchParams.get("next")!, login.origin);
    expect(profile.pathname).toBe(`/sailors/${encodeURIComponent(handle)}`);
    expect(profile.searchParams.get("claim")).toBe("1");
    expect(profile.searchParams.get("ref")).toBe("c".repeat(80));
  });

  it("does not append an empty campaign", () => {
    expect(claimLoginPath("kimberly", "   ")).toBe(claimLoginPath("kimberly"));
  });
});

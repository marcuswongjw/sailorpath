import { describe, expect, it } from "vitest";
import { claimCardMeta, loginContextCopy, resolveLoginContext } from "./loginContext";

const ORIGIN = "https://sailorpath.com";

describe("resolveLoginContext", () => {
  it("detects a claim on a profile", () => {
    expect(resolveLoginContext("/sailors/tan-qi?claim=1", ORIGIN)).toEqual({
      kind: "claim",
      handle: "tan-qi",
    });
    expect(
      resolveLoginContext("https://sailorpath.com/sailors/open-sailor?claim=1&ref=pattaya-2026", ORIGIN)
    ).toEqual({ kind: "claim", handle: "open-sailor" });
  });
  it("ignores profiles without claim=1", () => {
    expect(resolveLoginContext("/sailors/tan-qi", ORIGIN)).toEqual({ kind: "generic" });
    expect(resolveLoginContext("/sailors/tan-qi?claim=0", ORIGIN)).toEqual({ kind: "generic" });
  });
  it("labels selection pages by class", () => {
    expect(resolveLoginContext("/sg/optimist/selection", ORIGIN)).toEqual({
      kind: "selection",
      classLabel: "Optimist",
    });
    expect(resolveLoginContext("/sg/ilca4/selection", ORIGIN)).toEqual({
      kind: "selection",
      classLabel: "ILCA 4",
    });
    expect(resolveLoginContext("/sg/techno293/selection", ORIGIN)).toEqual({
      kind: "selection",
      classLabel: "Techno 293",
    });
  });
  it("detects squad pages from the rankings banner", () => {
    expect(resolveLoginContext("/sg/optimist/gold", ORIGIN)).toEqual({ kind: "squad" });
    expect(resolveLoginContext("/sg/ilca6", ORIGIN)).toEqual({ kind: "squad" });
    expect(resolveLoginContext("/sg/ilca4", ORIGIN)).toEqual({ kind: "squad" });
  });
  it("detects logbook and following", () => {
    expect(resolveLoginContext("/logbook", ORIGIN)).toEqual({ kind: "logbook" });
    expect(resolveLoginContext("/logbook/new", ORIGIN)).toEqual({ kind: "logbook" });
    expect(resolveLoginContext("/following", ORIGIN)).toEqual({ kind: "following" });
  });
  it("falls back to generic", () => {
    expect(resolveLoginContext("/account", ORIGIN)).toEqual({ kind: "generic" });
    expect(resolveLoginContext("/", ORIGIN)).toEqual({ kind: "generic" });
    expect(resolveLoginContext("https://admin.sailorpath.com/", ORIGIN)).toEqual({ kind: "generic" });
    expect(resolveLoginContext("https://evil.example/sailors/tan-qi?claim=1", ORIGIN)).toEqual({
      kind: "generic",
    });
    expect(resolveLoginContext("not a url\n", ORIGIN)).toEqual({ kind: "generic" });
  });
});

describe("loginContextCopy", () => {
  it("names the sailor when found", () => {
    const copy = loginContextCopy({ kind: "claim", handle: "tan-qi" }, { claimName: "Tan Qi" });
    expect(copy.eyebrow).toBe("Profile claim");
    expect(copy.heading).toBe("Claim Tan Qi's profile");
    expect(copy.subline).toContain("We review requests before granting access");
  });
  it("uses the generic claim heading when the sailor is missing", () => {
    const copy = loginContextCopy({ kind: "claim", handle: "nobody" }, { claimName: null });
    expect(copy.heading).toBe("Claim your sailor profile");
    expect(copy.subline).toBe("Sign in or create an account to submit a claim.");
  });
  it("covers every context", () => {
    expect(loginContextCopy({ kind: "selection", classLabel: "Optimist" }).subline).toBe(
      "This Optimist leaderboard is available to signed-in accounts."
    );
    expect(loginContextCopy({ kind: "squad" }).heading).toBe("Sign in to see squad status");
    expect(loginContextCopy({ kind: "logbook" }).eyebrow).toBe("Private logbook");
    expect(loginContextCopy({ kind: "following" }).heading).toBe(
      "Keep up with the sailors you follow"
    );
    const generic = loginContextCopy({ kind: "generic" });
    expect(generic).toEqual({
      eyebrow: null,
      heading: "Log in or sign up",
      subline: "Continue with Google to get started.",
    });
    expect(loginContextCopy({ kind: "generic" }, { googleEnabled: false }).subline).toBeNull();
  });
});

describe("claimCardMeta", () => {
  it("joins sail number and club", () => {
    expect(claimCardMeta({ nationality: "SGP", sailNumber: "3026", club: "Constant Wind SeaSports" })).toBe(
      "SGP 3026 · Constant Wind SeaSports"
    );
    expect(claimCardMeta({ nationality: "sg", sailNumber: "3026" })).toBe("SGP 3026");
    expect(claimCardMeta({ sailNumber: "SGP 1234", club: null })).toBe("SGP 1234");
    expect(claimCardMeta({ nationality: null, sailNumber: null, club: "Club" })).toBe("Club");
    expect(claimCardMeta({})).toBe("");
  });
});

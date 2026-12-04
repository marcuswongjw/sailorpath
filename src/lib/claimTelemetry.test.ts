// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { CLAIM_JOURNEY_TTL_MS, getClaimJourneyId, isClaimIntentUrl, markClaimSignInStart, normalizeClaimJourneyId, takeClaimAuthReturn } from "./claimTelemetry";

const id = "00000000-0000-4000-8000-000000000001";
beforeEach(() => { sessionStorage.clear(); vi.useFakeTimers(); vi.setSystemTime(new Date("2026-12-04T08:00:00Z")); vi.spyOn(crypto, "randomUUID").mockReturnValue(id); });
afterEach(() => { vi.restoreAllMocks(); vi.useRealTimers(); });

describe("opaque claim journey context", () => {
  it("creates only on an explicit claim action and reuses within the tab", () => {
    expect(getClaimJourneyId()).toBeNull();
    expect(getClaimJourneyId(true)).toBe(id);
    expect(getClaimJourneyId()).toBe(id);
    expect(crypto.randomUUID).toHaveBeenCalledOnce();
  });
  it("expires after thirty minutes instead of tracking a durable identity", () => {
    getClaimJourneyId(true); vi.advanceTimersByTime(CLAIM_JOURNEY_TTL_MS);
    expect(getClaimJourneyId()).toBeNull();
  });
  it("does not credit auth success merely for visiting a return page", () => {
    getClaimJourneyId(true); expect(takeClaimAuthReturn()).toBeNull();
    markClaimSignInStart(); expect(takeClaimAuthReturn()).toBe(id);
    expect(takeClaimAuthReturn()).toBeNull();
  });
  it("fails quietly when tab storage is blocked", () => {
    vi.spyOn(Storage.prototype, "setItem").mockImplementation(() => { throw new Error("blocked"); });
    expect(getClaimJourneyId(true)).toBeNull(); expect(markClaimSignInStart()).toBeNull();
  });
  it("rejects corrupted, future and non-opaque stored identifiers", () => {
    sessionStorage.setItem("sp_claim_journey_v1", JSON.stringify({id:"email@example.com",startedAt:Date.now()}));
    expect(getClaimJourneyId()).toBeNull();
    sessionStorage.setItem("sp_claim_journey_v1", JSON.stringify({id,startedAt:Date.now()+1}));
    expect(getClaimJourneyId()).toBeNull();
    expect(normalizeClaimJourneyId("not-a-uuid")).toBeNull();
    expect(normalizeClaimJourneyId("  " + id.toUpperCase() + "  ")).toBe(id);
  });
});

describe("claim-intent URLs", () => {
  it.each(["/claim-profile", "/sailors/fixture?claim=1", "/login?next=%2Fclaim-profile", "/register?next=%2Fsailors%2Ffixture%3Fclaim%3D1"])("recognizes internal intent %s", (path) => { expect(isClaimIntentUrl(path)).toBe(true); });
  it.each(["/login", "/logbook", "/sailors/fixture", "/login?next=https%3A%2F%2Fevil.example%2Fclaim-profile", "https://evil.example/claim-profile", "//evil.example/claim-profile"])("does not invent intent or accept external data %s", (path) => { expect(isClaimIntentUrl(path)).toBe(false); });
});

// @vitest-environment jsdom
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { trackClientUsage } from "./clientUsage";

const id = "00000000-0000-4000-8000-000000000001";
const fetchMock = vi.fn().mockResolvedValue({ ok: true });
beforeEach(() => {
  sessionStorage.clear(); localStorage.clear(); fetchMock.mockClear();
  vi.useFakeTimers(); vi.spyOn(crypto, "randomUUID").mockReturnValue(id);
  vi.stubGlobal("fetch", fetchMock); vi.stubGlobal("requestIdleCallback", undefined);
  vi.stubGlobal("navigator", { sendBeacon: vi.fn().mockReturnValue(false) });
  window.history.replaceState({}, "", "/");
});
afterEach(() => { vi.restoreAllMocks(); vi.unstubAllGlobals(); vi.useRealTimers(); });
const payloads = () => fetchMock.mock.calls.map(call => JSON.parse(call[1].body as string));

describe("claim stages through existing usage dispatch", () => {
  it("records an opaque landing journey without adding query text to the new stage", () => {
    window.history.replaceState({}, "", "/claim-profile?ref=fixture");
    trackClientUsage("page_view", "/claim-profile"); vi.runAllTimers();
    expect(payloads().map(p => p.eventType)).toEqual(["claim_landing_view", "page_view"]);
    expect(payloads()[0]).toMatchObject({ path: "/claim-flow", meta: { journeyId: id } });
  });
  it("correlates claim sign-in and actual session success, once", () => {
    window.history.replaceState({}, "", "/login?next=%2Fclaim-profile");
    trackClientUsage("login_start", "/login", { mode: "email" });
    trackClientUsage("login", "/login"); trackClientUsage("login", "/login"); vi.runAllTimers();
    const stages = payloads().filter(p => p.eventType.startsWith("claim_"));
    expect(stages.map(p => p.eventType)).toEqual(["claim_signin_start", "claim_auth_return"]);
    expect(stages.every(p => p.meta.journeyId === id)).toBe(true);
  });
  it("does not count confirmation-email initiation as authenticated return", () => {
    window.history.replaceState({}, "", "/register?next=%2Fclaim-profile");
    trackClientUsage("login_start", "/register", { mode: "email" });
    trackClientUsage("register", "/register", { mode: "confirm" }); vi.runAllTimers();
    expect(payloads().some(p => p.eventType === "claim_auth_return")).toBe(false);
  });
  it("does not create claim events for unrelated login", () => {
    window.history.replaceState({}, "", "/login?next=%2Flogbook");
    trackClientUsage("login_start", "/login"); trackClientUsage("login", "/login"); vi.runAllTimers();
    expect(payloads().some(p => p.eventType.startsWith("claim_"))).toBe(false);
  });
});

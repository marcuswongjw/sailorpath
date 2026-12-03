import { describe, expect, it } from "vitest";
import { createLogbookSchema, localToday, normalizeSession, pagination, parse, patchSessionSchema } from "./validation";
const now = new Date("2026-12-02T23:30:00Z");
const saved = { status: "saved", session_date: "2026-12-03", session_timezone: "Asia/Singapore", session_type: "training", what_happened: "  One sentence.\nNext line.  " };
describe("private session validation", () => {
  it("trims plain text, preserves line breaks, and normalizes absent optional fields", () => {
    const input = normalizeSession(saved, now);
    expect(input.what_happened).toBe("One sentence.\nNext line.");
    expect(input.next_action).toBeNull();
    expect(input.focus_tags).toEqual([]);
  });
  it("permits an incomplete draft without a sailor or result", () => {
    expect(normalizeSession({ status: "draft", session_date: null, session_type: null, session_timezone: "UTC", what_happened: " \u2003 " }, now).what_happened).toBeNull();
  });
  it.each([
    { session_date: null }, { session_type: null }, { what_happened: " \u2003\n " },
    { session_date: "2026-12-04" }, { session_date: "2026-02-30" }, { session_date: "0000-01-01" },
    { session_timezone: "Mars/Olympus" }, { session_timezone: "+08:00" },
    { what_happened: "a".repeat(4001) }, { next_action: "a".repeat(501) },
    { location_label: "a".repeat(161) }, { what_went_well: "a".repeat(4001) },
    { duration_minutes: 0 }, { duration_minutes: 1441 }, { duration_minutes: 1.5 }, { duration_minutes: "30" },
    { class_key: "ILCA 6" }, { wind_band: "heavy" }, { sea_state: "stormy" },
    { focus_tags: ["starts", "starts"] }, { focus_tags: ["starts", "upwind", "downwind", "tactics"] },
    { personal_result: { finish_position: 0 } }, { personal_result: { finish_position: 11, fleet_size: 10 } },
    { personal_result: { finish_position: 1, provenance: "verified" } },
    { owner_profile_id: "someone" }, { visibility: "public" }, { revision: 8 },
    { result_links: [{ link_kind: "personal_result", regatta_id: "00000000-0000-4000-8000-000000000001" }] },
  ])("rejects invalid input %j", (patch) => {
    expect(() => normalizeSession({ ...saved, ...patch }, now)).toThrow();
  });
  it("uses the submitted timezone's local date, not UTC midnight", () => {
    expect(localToday("Asia/Singapore", now)).toBe("2026-12-03");
    expect(localToday("America/Los_Angeles", now)).toBe("2026-12-02");
    expect(() => normalizeSession({ ...saved, session_timezone: "America/Los_Angeles" }, now)).toThrow();
    expect(() => normalizeSession({ ...saved, session_date: "1900-01-01" }, now)).not.toThrow();
  });
  it("requires CAS and rejects relocation or derived fields", () => {
    expect(() => parse(patchSessionSchema, { what_happened: "Update" })).toThrow();
    expect(() => parse(patchSessionSchema, { expected_revision: 1, logbook_id: "x" })).toThrow();
    expect(parse(patchSessionSchema, { expected_revision: 1, focus_tags: [] })).toEqual({ expected_revision: 1, focus_tags: [] });
    expect(() => parse(createLogbookSchema, { owner_profile_id: "x" })).toThrow();
  });
  it("bounds pagination", () => {
    expect(pagination(new URLSearchParams())).toEqual({ status: "saved", limit: 30, offset: 0 });
    for (const query of ["limit=31", "limit=0", "offset=-1", "offset=1.2", "status=public"]) expect(() => pagination(new URLSearchParams(query))).toThrow();
  });
});

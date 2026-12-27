import { describe, expect, it } from "vitest";
import type { RegattaRecord } from "./ranking";
import {
  recentLandingResults,
  distinctRecentLandingResults,
  landingAdditionalFleetCount,
  landingRegattaName,
  upcomingLandingEvents,
  landingResultStatus,
  landingCountry,
  formatLandingDate,
  formatLandingDateRange,
  landingVenueLabel,
  landingEventTiming,
} from "./landingContent";

const row = (extra: Partial<RegattaRecord>): RegattaRecord => ({ id: "one", slug: "one", name: "Regatta", date: "2026-10-22", totalFleetSize: 10, raceCount: 3, ...extra });

describe("landing event selection", () => {
  it("includes scored events ending today while excluding tomorrow, empty and unscored tables", () => {
    const rows = [row({ id: "today" }), row({id: "tomorrow", date: "2026-10-23"}), row({id:"empty"}), row({id:"unscored",raceCount:0})];
    expect(recentLandingResults(rows,"2026-10-22",{today:10,tomorrow:10,empty:0,unscored:10}).map(r=>r.id)).toEqual(["today"]);
  });
  it("deduplicates sibling fleet sheets from the same parent regatta event across the 3 featured slots", () => {
    const rows = [
      row({ id: "es-gold", slug: "es-gold", name: "Eastern Seaboard — Optimist Gold", date: "2026-11-01", endDate: "2026-11-01", eventSlug: "eastern-seaboard-2026" }),
      row({ id: "es-silver", slug: "es-silver", name: "Eastern Seaboard — Optimist Silver", date: "2026-11-01", endDate: "2026-11-01", eventSlug: "eastern-seaboard-2026" }),
      row({ id: "es-ilca4", slug: "es-ilca4", name: "Eastern Seaboard — ILCA 4", date: "2026-11-01", endDate: "2026-11-01", eventSlug: "eastern-seaboard-2026" }),
      row({ id: "aus-ilca", slug: "aus-ilca", name: "Australian ILCA Championships", date: "2026-10-28", endDate: "2026-10-28", eventSlug: "aus-ilca-2026" }),
      row({ id: "ag-2026", slug: "ag-2026", name: "20th Asian Games Sailing", date: "2026-10-03", endDate: "2026-10-03", eventSlug: "asian-games-2026" }),
    ];
    const featured = distinctRecentLandingResults(rows, "2026-11-02", undefined, 3);
    expect(featured.map((r) => r.id)).toEqual(["es-ilca4", "aus-ilca", "ag-2026"]);
    const scored = recentLandingResults(rows, "2026-11-02");
    expect(landingAdditionalFleetCount(featured[0], scored, rows)).toBe(2);
    expect(landingAdditionalFleetCount(featured[1], scored, rows)).toBe(0);
  });
  it("includes ongoing calendar events and excludes ended events without requiring results", () => {
    const rows = [row({id:"future",date:"2026-10-24",raceCount:0}),row({id:"ongoing",date:"2026-10-21",endDate:"2026-10-23",raceCount:0}),row({id:"ended",date:"2026-10-20"})];
    expect(upcomingLandingEvents(rows,"2026-10-22").map(r=>r.id)).toEqual(["ongoing","future"]);
  });
  it("selects at most three safely dated calendar events without mutating the inventory", () => {
    const rows = [
      row({ id: "later", date: "2027-01-02" }),
      row({ id: "future-b", name: "B", date: "2026-10-24", endDate: "bad-date" }),
      row({ id: "missing-start", date: "", endDate: "2027-01-01" }),
      row({ id: "impossible-start", date: "2026-02-30", endDate: "2027-01-01" }),
      row({ id: "past-missing-end", date: "2026-10-21" }),
      row({ id: "past-invalid-end", date: "2026-10-21", endDate: "bad-date" }),
      row({ id: "past-reversed-end", date: "2026-10-21", endDate: "2026-10-20" }),
      row({ id: "ongoing", date: "2026-10-21", endDate: "2026-10-23", raceCount: 0 }),
      row({ id: "future-a", name: "A", date: "2026-10-24", endDate: "2026-10-23" }),
    ];
    const originalIds = rows.map((r) => r.id);
    expect(upcomingLandingEvents(rows, "2026-10-22").map((r) => r.id)).toEqual(["ongoing", "future-a", "future-b"]);
    expect(rows.map((r) => r.id)).toEqual(originalIds);
    expect(upcomingLandingEvents(rows, "invalid-today")).toEqual([]);
  });
  it("does not equate review with final source status", () => {
    expect(landingResultStatus(row({}))).toBe("Final status not confirmed");
    expect(landingResultStatus(row({scheduleNotes:"Official source status: provisional."}))).toBe("Provisional");
    expect(landingResultStatus(row({scheduleNotes:"Official source status: final."}))).toBe("Final");
  });
  it("normalises legacy Singapore country codes", () => {
    expect(landingCountry(row({geography:"SG"}))).toBe("Singapore");
    expect(landingCountry(row({geography:"SGP"}))).toBe("Singapore");
  });
  it("strips class and fleet suffixes from recent regatta result titles", () => {
    expect(landingRegattaName({ name: "18th Eastern Seaboard Regatta 2026 — ILCA 4" })).toBe(
      "18th Eastern Seaboard Regatta 2026",
    );
    expect(landingRegattaName({ name: "2026 ACT Optimist Championship — Intermediate Fleet" })).toBe(
      "2026 ACT Optimist Championship",
    );
    expect(landingRegattaName({ name: "HKODA Open and National Championships 2026 — Optimist Main" })).toBe(
      "HKODA Open and National Championships 2026",
    );
    expect(landingRegattaName({ name: "20th Asian Games 2026 (ILCA 6)" })).toBe(
      "20th Asian Games 2026",
    );
    expect(landingRegattaName({
      name: "X-15 Asian Cup 2026 (Junior — U15 & U13)",
      eventName: "X-15 Asian Cup 2026",
    })).toBe("X-15 Asian Cup 2026");
  });
});

describe("landing schedule dates", () => {
  it.each([
    ["2026-10-21", "2026-10-23", "21–23 Oct 2026"],
    ["2026-10-31", "2026-11-02", "31 Oct 2026 – 2 Nov 2026"],
    ["2026-12-31", "2027-01-02", "31 Dec 2026 – 2 Jan 2027"],
    ["2026-10-22", "2026-10-22", "22 Oct 2026"],
    ["2026-10-22", undefined, "22 Oct 2026"],
    ["2026-10-22", null, "22 Oct 2026"],
    ["2026-10-22", "", "22 Oct 2026"],
    ["2026-10-22T00:00:00.000Z", "2026-10-23T00:00:00.000Z", "22–23 Oct 2026"],
    ["2026-10-22", "bad-date", "22 Oct 2026 · End date to be confirmed"],
    ["2026-10-22", "2026-10-21", "22 Oct 2026 · End date to be confirmed"],
    ["2026-02-28", "2026-02-30", "28 Feb 2026 · End date to be confirmed"],
    ["bad-date", "2026-10-23", "Date to be confirmed"],
    ["", "2026-10-23", "Date to be confirmed"],
    ["2026-02-30", "2026-10-23", "Date to be confirmed"],
  ])("formats stored dates %s to %s conservatively", (date, endDate, expected) => {
    expect(formatLandingDateRange({ date: date!, endDate })).toBe(expected);
  });

  it("shows the club or city instead of a full street address", () => {
    expect(landingVenueLabel({ venue: "Changi Sailing Club, 32 Netheravon Road, Singapore", organizer: "CSC" })).toBe("Changi Sailing Club");
    expect(landingVenueLabel({ venue: "Singapore", organizer: "SAF" })).toBe("Singapore");
    expect(landingVenueLabel({ venue: "", organizer: "National Sailing Centre" })).toBe("National Sailing Centre");
    expect(landingVenueLabel({ venue: null, organizer: null })).toBe("Singapore");
  });

  it("rejects impossible calendar dates instead of rolling them into another month", () => {
    expect(formatLandingDate("2026-02-30")).toBe("Date to be confirmed");
    expect(formatLandingDate("2026-13-01")).toBe("Date to be confirmed");
    expect(formatLandingDate("2028-02-29")).toBe("29 Feb 2028");
  });

  it.each([
    ["2026-10-21", "2026-10-23", "Ongoing"],
    ["2026-10-22", "2026-10-23", "Ongoing"],
    ["2026-10-21", "2026-10-22", "Ongoing"],
    ["2026-10-22", "2026-10-22", "Ongoing"],
    ["2026-10-22", undefined, "Ongoing"],
    ["2026-10-22", null, "Ongoing"],
    ["2026-10-23", "2026-10-24", "Upcoming"],
    ["2026-10-23", undefined, "Upcoming"],
    ["2026-10-23", "bad-date", "Upcoming"],
    ["2026-10-23", "2026-10-21", "Upcoming"],
    ["2026-10-21", "2026-10-21", null],
    ["2026-10-21", undefined, null],
    ["2026-10-21", "bad-date", null],
    ["2026-10-22", "bad-date", null],
    ["2026-10-22", "2026-10-21", null],
    ["2026-10-21", "2026-10-20", null],
    ["2026-02-28", "2026-02-30", null],
    ["", "2026-10-23", null],
    ["bad-date", "2026-10-23", null],
    ["2026-02-30", "2026-10-23", null],
  ])("labels only supported schedule timing for %s to %s", (date, endDate, expected) => {
    expect(landingEventTiming({ date: date!, endDate }, "2026-10-22")).toBe(expected);
  });
});

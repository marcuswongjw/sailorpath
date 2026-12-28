/** @vitest-environment jsdom */
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/landingStats", () => ({
  getLandingTotals: vi.fn(),
  getLandingResultCounts: vi.fn(),
}));

vi.mock("@/lib/queries", () => ({
  getCachedPublicRegattas: vi.fn(),
}));

vi.mock("@/lib/calendar/publicCalendar", () => ({ getPublicCalendarData: vi.fn() }));
vi.mock("@/lib/datesSg", () => ({ todayYmdSg: () => "2026-10-22" }));
vi.mock("@/lib/news", () => ({
  formatNewsDate: () => "2 November 2026",
  listPublishedNews: vi.fn().mockResolvedValue([
    {
      slug: "18th-eastern-seaboard-regatta-2026-results-published",
      title: "18th Eastern Seaboard Regatta 2026: Optimist Gold, Silver, ILCA 4 & ILCA 6 Scorecards Published",
      summary: "Complete race-by-race scorecards for all 209 competitors.",
      body: "Complete race-by-race scorecards.",
      kind: "result_report",
      authorDisplayName: "SailorPath",
      publishedAt: "2026-11-02T09:00:00.000+08:00",
      updatedAt: "2026-11-02T09:00:00.000+08:00",
      relatedClass: "Optimist",
      relatedRegion: "Asia",
      sourceUrl: "https://sailorpath.com/regattas/eastern-seaboard-regatta-2026",
      sourceLabel: "Open 18th Eastern Seaboard Regatta 2026 scorecards",
      tags: ["thailand", "eastern-seaboard"],
      imageUrl: "/news/eastern-seaboard-pattaya.jpg",
      imageAlt: "Optimist dinghies racing off Pattaya at the 2026 18th Eastern Seaboard Regatta.",
      imageCredit: "Photo © Chainarong Phrammanee / Royal Varuna Yacht Club (via Sail-World)",
    },
  ]),
}));

import { getPublicCalendarData } from "@/lib/calendar/publicCalendar";
import { getLandingTotals, getLandingResultCounts } from "@/lib/landingStats";
import { getCachedPublicRegattas } from "@/lib/queries";
import HomePage from "./page";

const getTotals = vi.mocked(getLandingTotals);
const getPublicRegattas = vi.mocked(getCachedPublicRegattas);

type PublicRegatta = Awaited<ReturnType<typeof getCachedPublicRegattas>>[number];

function regatta(overrides: Partial<PublicRegatta> = {}): PublicRegatta {
  return {
    id: "recent-id",
    name: "Recent Optimist Regatta",
    slug: "recent-optimist-regatta",
    date: "2026-09-10",
    endDate: "2026-09-11",
    venue: "Singapore",
    boatClass: "Optimist",
    division: "Gold",
    totalFleetSize: 24,
    raceCount: 6,
    geography: "SG",
    countsForRanking: true,
    ...overrides,
  };
}

describe("public landing page", () => {
  beforeEach(() => {
    getTotals.mockReset();
    getPublicRegattas.mockReset();
    getTotals.mockResolvedValue({ athletes: "2500+", regattas: "288" });
    vi.mocked(getLandingResultCounts).mockReset();
    vi.mocked(getLandingResultCounts).mockImplementation(async (ids) => Object.fromEntries(ids.map((id) => [id, 24])));
    vi.mocked(getPublicCalendarData).mockReset();
    vi.mocked(getPublicCalendarData).mockResolvedValue({ allRegattas: [], resultSheetsByEvent: {} });
  });

  it("keeps sailor discovery prominent and makes its search promise specific", async () => {
    getPublicRegattas.mockResolvedValue([]);

    const html = renderToStaticMarkup(await HomePage());

    expect(html).toContain("Sailing results and rankings,");
    expect(html).toContain("race by race.");
    expect(html).toContain("Find a sailor profile");
    expect(html).toContain('action="/sailors"');
    expect(html).toContain('aria-label="Search sailors"');
    expect(html).toContain("Sailor name, sail number, or club");
    expect(html).not.toContain("Search sailors and regattas");
    expect(html).not.toContain("Find a sailor or regatta");
  });

  it("separates reviewed profile claims from account-owned private logbooks", async () => {
    getPublicRegattas.mockResolvedValue([]);
    const container = document.createElement("div");
    container.innerHTML = renderToStaticMarkup(await HomePage());

    expect(container.textContent).toContain("Find the matching public sailor profile and submit a claim as a parent or guardian. Approved claims enable verified profile management and privacy controls. Private logbooks belong to individual accounts.");
    expect(container.textContent).toContain("Includes race-by-race finishes, discards and scoring codes. Private notes belong in your account’s separate logbook.");
    expect(container.textContent).toContain("Found your sailing record?");
    expect(container.textContent).toContain("Find the right public sailor profile and submit a claim for review. After approval, manage that profile and its privacy controls.");
    expect(container.textContent).toContain("Your private logbook is separate and does not require a profile claim.");
    expect(container.textContent).not.toContain("before approving private logbook tools");
    expect(container.textContent).not.toContain("Claim your sailor profile to track rankings, selection trials, and private logbooks.");
    expect(container.textContent).not.toContain("Includes race-by-race finishes, discards, scoring codes, and private notes.");
    expect(container.textContent).not.toContain("Ready for the upcoming season?");
  });

  it("uses the dedicated claim route for all claim CTAs and retains public browsing and demos", async () => {
    getPublicRegattas.mockResolvedValue([]);
    const container = document.createElement("div");
    container.innerHTML = renderToStaticMarkup(await HomePage());
    const links = [...container.querySelectorAll("a")];
    const claimLinks = links.filter((link) => link.getAttribute("href") === "/claim-profile?ref=home_claim");

    expect(claimLinks.map((link) => link.textContent?.trim())).toEqual([
      "Claim profile",
      "Claim profile",
      "Claim profile",
    ]);
    const heroClaim = claimLinks[0];
    const rankings = links.find((link) => link.textContent?.trim() === "View SG rankings");
    expect(heroClaim.classList.contains("sp-secondary")).toBe(true);
    expect(heroClaim.parentElement).toBe(rankings?.parentElement);
    expect(rankings?.getAttribute("href")).toBe("/rankings");
    expect(container.querySelector("form")?.getAttribute("action")).toBe("/sailors");
    for (const href of ["/results", "/sample", "/parent", "/demo/parent", "/coach-tools", "/demo/coach", "/optimist/asian-index", "/optimist/asian-index/methodology", "/news"]) {
      expect(links.some((link) => link.getAttribute("href") === href)).toBe(true);
    }
  });

  it("shows stored ongoing and future ranges with a three-card cap and independent ranking and source badges", async () => {
    getPublicRegattas.mockResolvedValue([regatta({ scheduleNotes: "Official source status: final." })]);
    vi.mocked(getPublicCalendarData).mockResolvedValue({
      allRegattas: [
        regatta({ id: "ended", slug: "ended", name: "Ended Calendar Event", date: "2026-10-20", endDate: "2026-10-21" }),
        regatta({ id: "cross-year", slug: "cross-year", name: "Cross Year Event", date: "2026-12-31", endDate: "2027-01-02", raceCount: 0 }),
        regatta({ id: "ongoing", slug: "ongoing", name: "Ongoing Calendar Event", date: "2026-10-21", endDate: "2026-10-22", raceCount: 0 }),
        regatta({ id: "cross-month", slug: "cross-month", name: "Cross Month Event", date: "2026-10-31", endDate: "2026-11-02", countsForRanking: false, raceCount: 0 }),
        regatta({ id: "fourth", slug: "fourth", name: "Fourth Future Event", date: "2027-01-03", endDate: "2027-01-04" }),
      ],
      resultSheetsByEvent: {},
    });
    const container = document.createElement("div");
    container.innerHTML = renderToStaticMarkup(await HomePage());
    const section = container.querySelector('section[aria-labelledby="upcoming-regattas-heading"]');
    const eventLinks = [...section!.querySelectorAll('a[href^="/regattas/"]')];

    expect(section?.textContent).toContain("Upcoming & ongoing regattas");
    expect(section?.textContent).toContain("Dates reflect the stored schedule, not live racing or result status.");
    expect(section?.querySelector('a[href="/calendar"]')?.textContent).toContain("Full calendar");
    expect(eventLinks.map((link) => link.getAttribute("href"))).toEqual(["/regattas/ongoing", "/regattas/cross-month", "/regattas/cross-year"]);
    expect(eventLinks[0].textContent).toContain("21–22 Oct 2026");
    expect(eventLinks[0].textContent).toContain("Ongoing");
    expect(eventLinks[0].textContent).toContain("Ranking");
    expect(eventLinks[1].textContent).toContain("31 Oct 2026 – 2 Nov 2026");
    expect(eventLinks[1].textContent).toContain("Upcoming");
    expect(eventLinks[1].textContent).not.toContain("Ranking");
    expect(eventLinks[2].textContent).toContain("31 Dec 2026 – 2 Jan 2027");
    expect(eventLinks[2].textContent).toContain("Upcoming");
    expect(section?.textContent).not.toContain("Ended Calendar Event");
    expect(section?.textContent).not.toContain("Fourth Future Event");
    expect(section?.textContent).not.toContain("Final");
    const latestResultsText = container.querySelector('section[aria-labelledby="latest-results-heading"]')?.textContent;
    expect(latestResultsText).toContain("Recent Optimist Regatta");
    expect(latestResultsText).not.toContain("Final");
  });

  it("does not extend uncertain date ranges or label malformed ranges ongoing", async () => {
    getPublicRegattas.mockResolvedValue([]);
    vi.mocked(getPublicCalendarData).mockResolvedValue({
      allRegattas: [
        regatta({ id: "single-day", slug: "single-day", name: "Single Day Event", date: "2026-10-22", endDate: null, countsForRanking: false }),
        regatta({ id: "unknown-end", slug: "unknown-end", name: "Future Unknown End", date: "2026-10-23", endDate: "bad-date" }),
        regatta({ id: "reversed-end", slug: "reversed-end", name: "Future Reversed End", date: "2026-10-24", endDate: "2026-10-23" }),
        regatta({ id: "invalid-start", name: "Invalid Start Event", date: "2026-02-30", endDate: "2026-10-25" }),
        regatta({ id: "missing-start", name: "Missing Start Event", date: "", endDate: "2026-10-25" }),
        regatta({ id: "old-unknown", name: "Past Unknown End", date: "2026-10-21", endDate: "bad-date" }),
        regatta({ id: "today-invalid", name: "Today Invalid End", date: "2026-10-22", endDate: "bad-date" }),
        regatta({ id: "today-reversed", name: "Today Reversed End", date: "2026-10-22", endDate: "2026-10-21" }),
      ],
      resultSheetsByEvent: {},
    });
    const container = document.createElement("div");
    container.innerHTML = renderToStaticMarkup(await HomePage());
    const section = container.querySelector('section[aria-labelledby="upcoming-regattas-heading"]');
    const eventLinks = [...section!.querySelectorAll('a[href^="/regattas/"]')];

    expect(eventLinks).toHaveLength(3);
    expect(eventLinks[0].textContent).toContain("22 Oct 2026");
    expect(eventLinks[0].textContent).toContain("Ongoing");
    expect(eventLinks[0].textContent).not.toContain(" – ");
    expect(eventLinks[0].textContent).not.toContain("Ranking");
    expect(eventLinks[1].textContent).toContain("23 Oct 2026 · End date to be confirmed");
    expect(eventLinks[2].textContent).toContain("24 Oct 2026 · End date to be confirmed");
    for (const link of eventLinks.slice(1)) {
      expect(link.textContent).toContain("Upcoming");
      expect(link.textContent).not.toContain("Ongoing");
    }
    for (const name of ["Invalid Start Event", "Missing Start Event", "Past Unknown End", "Today Invalid End", "Today Reversed End"]) {
      expect(section?.textContent).not.toContain(name);
    }
  });

  it("shows the latest completed scorecards using only the regatta name and omits future or incomplete events", async () => {
    getPublicRegattas.mockResolvedValue([
      regatta({ id: "older", name: "Older Scorecard", slug: "older-scorecard", endDate: "2026-08-01" }),
      regatta({ id: "newest", name: "18th Eastern Seaboard Regatta 2026 — ILCA 4", slug: "newest-scorecard", endDate: "2026-10-01", boatClass: "ILCA 4" }),
      regatta({ id: "middle", name: "Middle Scorecard", slug: "middle-scorecard", endDate: "2026-09-01" }),
      regatta({ id: "upcoming", name: "Upcoming Event", slug: "upcoming-event", endDate: "2099-01-01" }),
      regatta({ id: "incomplete", name: "Incomplete Event", slug: "incomplete-event", raceCount: 0 }),
    ]);

    const html = renderToStaticMarkup(await HomePage());

    expect(html).toContain("Recent regatta results");
    expect(html).toContain("18th Eastern Seaboard Regatta 2026");
    expect(html).not.toContain("18th Eastern Seaboard Regatta 2026 — ILCA 4");
    expect(html).toContain("Middle Scorecard");
    expect(html).toContain("Older Scorecard");
    expect(html).not.toContain("Upcoming Event");
    expect(html).not.toContain("Incomplete Event");
    expect(html).toContain('href="/regattas/newest-scorecard"');
    expect(html).toContain("All results");
  });

  it("counts result classes from scorecards rather than the seven featured hubs", async () => {
    getPublicRegattas.mockResolvedValue(["Optimist", "29er", "420", "WindFoil", "Windfoil"].map((boatClass) => regatta({id: boatClass, boatClass})));
    const html = renderToStaticMarkup(await HomePage());
    const container = document.createElement("div");
    container.innerHTML = html;
    const label = [...container.querySelectorAll("dd")].find((node) => node.textContent === "classes");
    expect(label?.parentElement?.textContent).toContain("4");
  });

  it("marks parent and coach destinations as private, highlights the public Asian Index, and omits the sailing classes grid", async () => {
    getPublicRegattas.mockResolvedValue([]);

    const html = renderToStaticMarkup(await HomePage());

    expect(html).toContain("Private workspace · sign-in required");
    expect(html).toContain("Explore parent tools");
    expect(html).toContain("Explore coach tools");
    expect(html).toContain('href="/demo/parent"');
    expect(html).toContain('href="/demo/coach"');
    expect(html).toContain("Asian &amp; Oceania Optimist Index");
    expect(html).toContain("50–70");
    expect(html).not.toContain("Grade 40");
    expect(html).toContain('href="/optimist/asian-index"');
    expect(html).toContain('href="/optimist/asian-index/methodology"');
    expect(html).not.toContain("Explore sailing classes");
    expect(html).not.toContain("Browse all class hubs");
    expect(html).toContain(">classes</dd>");
    expect(html).toContain(">result tables</dd>");
    expect(html).toContain(">countries</dd>");
    expect(html).toContain("Latest coverage &amp; release notes");
    expect(html).toContain("/news/18th-eastern-seaboard-regatta-2026-results-published");
    expect(html).toContain("/news/eastern-seaboard-pattaya.jpg");
    expect(html).toContain("Sample profile · demonstration data");
    expect(html).toContain('href="/sample"');
  });

  it("keeps the page usable if recent public results cannot be loaded", async () => {
    getPublicRegattas.mockRejectedValue(new Error("database unavailable"));

    const html = renderToStaticMarkup(await HomePage());

    expect(html).toContain("No recent published scorecards to feature right now");
    expect(html).toContain("Find a sailor profile");
    expect(html).toContain("All results");
  });
  it("includes today's scored results, marks source status and preserves partial entry counts", async () => {
    getPublicRegattas.mockResolvedValue([
      regatta({ id: "today", name: "Today Final", date: "2026-10-22", endDate: "2026-10-22", scheduleNotes: "Official source status: final." }),
      regatta({ id: "partial", name: "Partial Provisional", endDate: "2026-10-21", scheduleNotes: "Official source status: provisional." }),
    ]);
    vi.mocked(getLandingResultCounts).mockResolvedValue({ today: 24, partial: 20 });
    const html = renderToStaticMarkup(await HomePage());
    expect(html).toContain("Today Final");
    expect(html).toContain("22 Oct 2026");
    expect(html).toContain("Provisional");
    expect(html).toContain("Partial import");
    expect(html).toContain("20 of 24 entries imported");
    expect(html).toContain("result tables");
  });
});

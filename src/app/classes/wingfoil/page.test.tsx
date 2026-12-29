import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
vi.mock("@/lib/boardClassPublicData", () => ({ loadPublicBoardClassData: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import { loadPublicBoardClassData } from "@/lib/boardClassPublicData";
import WingfoilClassHub, { metadata } from "./page";

describe("WingFoil class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
    vi.mocked(loadPublicBoardClassData).mockReset().mockResolvedValue({
      key: "wingfoil",
      publishedRows: [],
      calendarRows: [],
      sourceCounts: { canonical: 0, specialist: 0 },
      specialistRegattas: [],
    });
  });

  it("renders WingFoil class rules, Singapore series links, and published sheets", async () => {
    expect(metadata.title).toBe("WingFoil class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/wingfoil" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "wf-1",
        slug: "snsc-2026-wingfoil",
        name: "SNSC 2026 — WingFoil",
        boatClass: "WingFoil",
        division: "Open",
        date: "2026-09-06",
        totalFleetSize: 7,
        raceCount: 9,
      },
    ]);

    const html = renderToStaticMarkup(await WingfoilClassHub());
    expect(html).toContain("WingFoil");
    expect(html).toContain("Formula Wing");
    expect(html).toContain("WingFoil Open");
    expect(html).toContain("1 May 2025");
    expect(html).toContain("no national ranking");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Sep 2026");
    expect(html).toContain("SNSC 2026 — WingFoil");
    expect(html).toContain('href="/sg/wingfoil"');
    expect(html).toContain('href="/classes/x15"');
    expect(html).not.toContain("<table");
    expect(html).not.toContain("GPS Speed Challenge 2026");
  });

  it("lists Singapore WingFoil series scorecards from the specialist results page", async () => {
    vi.mocked(loadPublicBoardClassData).mockResolvedValue({
      key: "wingfoil",
      calendarRows: [],
      sourceCounts: { canonical: 0, specialist: 1 },
      specialistRegattas: [],
      publishedRows: [
        {
          id: "special-wingfoil-sw-monsoon-2026-gp3-wingfoil",
          eventSlug: "sw-monsoon-2026-gp3-wingfoil",
          fleetKey: "wingfoil",
          name: "SW Monsoon Series 2026 GP3 — WingFoil",
          datesText: "29 November 2026",
          startDate: "2026-11-29",
          venue: "Singapore",
          timingStatus: "completed",
          resultStatus: "final",
          resultsSummary: "Specialist scorecard · 8 competitors",
          competitorCount: 8,
          canonicalHref: "/sg/wingfoil?tab=results&regatta=sw-monsoon-2026-gp3-wingfoil",
          source: { kind: "special_scorecard", label: "Specialist scorecard" },
        },
      ],
    });

    const html = renderToStaticMarkup(await WingfoilClassHub());
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 29 Nov 2026");
    expect(html).toContain("SW Monsoon Series 2026 GP3 — WingFoil");
    expect(html).toContain('href="/sg/wingfoil?tab=results&amp;regatta=sw-monsoon-2026-gp3-wingfoil"');
  });

  it("still lists specialist series scorecards when canonical results are unavailable", async () => {
    vi.mocked(getCachedPublicRegattas).mockRejectedValue(new Error("offline"));
    vi.mocked(loadPublicBoardClassData).mockResolvedValue({
      key: "wingfoil",
      calendarRows: [],
      sourceCounts: { canonical: 0, specialist: 1 },
      specialistRegattas: [],
      publishedRows: [
        {
          id: "special-wingfoil-sw-monsoon-2026-gp3-wingfoil",
          eventSlug: "sw-monsoon-2026-gp3-wingfoil",
          fleetKey: "wingfoil",
          name: "SW Monsoon Series 2026 GP3 — WingFoil",
          datesText: "29 November 2026",
          startDate: "2026-11-29",
          venue: "Singapore",
          timingStatus: "completed",
          resultStatus: "final",
          resultsSummary: "Specialist scorecard · 8 competitors",
          competitorCount: 8,
          canonicalHref: "/sg/wingfoil?tab=results&regatta=sw-monsoon-2026-gp3-wingfoil",
          source: { kind: "special_scorecard", label: "Specialist scorecard" },
        },
      ],
    });

    const html = renderToStaticMarkup(await WingfoilClassHub());
    expect(html).toContain("SW Monsoon Series 2026 GP3 — WingFoil");
  });
});

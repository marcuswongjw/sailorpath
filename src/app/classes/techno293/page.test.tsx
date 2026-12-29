import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
vi.mock("@/lib/boardClassPublicData", () => ({ loadPublicBoardClassData: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import { loadPublicBoardClassData } from "@/lib/boardClassPublicData";
import Techno293ClassHub, { metadata } from "./page";

describe("Techno 293 class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
    vi.mocked(loadPublicBoardClassData).mockReset().mockResolvedValue({
      key: "techno293",
      publishedRows: [],
      calendarRows: [],
      sourceCounts: { canonical: 0, specialist: 0 },
      specialistRegattas: [],
    });
  });

  it("renders Techno 293 specs, Dakar photo, divisions, links, and published sheets", async () => {
    expect(metadata.title).toBe("Techno 293 class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/techno293" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "t293-1",
        slug: "snsc-2026-t293",
        name: "SNSC 2026 — Techno 293",
        boatClass: "Techno 293",
        division: "U17",
        date: "2026-09-06",
        totalFleetSize: 16,
        raceCount: 9,
      },
    ]);

    const html = renderToStaticMarkup(await Techno293ClassHub());
    expect(html).toContain("Techno 293");
    expect(html).toContain("293 cm");
    expect(html).toContain("5.8 · 6.8 · 7.8 m²");
    expect(html).toContain("/news/dakar-2026-kate-teo.jpg");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Sep 2026");
    expect(html).toContain("SNSC 2026 — Techno 293");
    expect(html).toContain('href="/sg/techno293"');
    expect(html).toContain('href="/classes/iqfoil"');
    expect(html).not.toContain("<table");
  });

  it("lists Singapore Techno 293 series scorecards from the specialist results page", async () => {
    vi.mocked(loadPublicBoardClassData).mockResolvedValue({
      key: "techno293",
      calendarRows: [],
      sourceCounts: { canonical: 0, specialist: 1 },
      specialistRegattas: [],
      publishedRows: [
        {
          id: "special-techno293-ne-monsoon-2025-gp1-techno293",
          eventSlug: "ne-monsoon-2025-gp1-techno293",
          fleetKey: "techno293",
          name: "NE Monsoon Series 2025 GP1 — Techno 293",
          datesText: "16 November 2025",
          startDate: "2025-11-16",
          venue: "Singapore",
          timingStatus: "completed",
          resultStatus: "final",
          resultsSummary: "Specialist scorecard · 12 competitors",
          competitorCount: 12,
          canonicalHref: "/sg/techno293?tab=results&regatta=ne-monsoon-2025-gp1-techno293",
          source: { kind: "special_scorecard", label: "Specialist scorecard" },
        },
      ],
    });

    const html = renderToStaticMarkup(await Techno293ClassHub());
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 16 Nov 2025");
    expect(html).toContain("NE Monsoon Series 2025 GP1 — Techno 293");
    expect(html).toContain('href="/sg/techno293?tab=results&amp;regatta=ne-monsoon-2025-gp1-techno293"');
  });

  it("still lists specialist series scorecards when canonical results are unavailable", async () => {
    vi.mocked(getCachedPublicRegattas).mockRejectedValue(new Error("offline"));
    vi.mocked(loadPublicBoardClassData).mockResolvedValue({
      key: "techno293",
      calendarRows: [],
      sourceCounts: { canonical: 0, specialist: 1 },
      specialistRegattas: [],
      publishedRows: [
        {
          id: "special-techno293-ne-monsoon-2025-gp1-techno293",
          eventSlug: "ne-monsoon-2025-gp1-techno293",
          fleetKey: "techno293",
          name: "NE Monsoon Series 2025 GP1 — Techno 293",
          datesText: "16 November 2025",
          startDate: "2025-11-16",
          venue: "Singapore",
          timingStatus: "completed",
          resultStatus: "final",
          resultsSummary: "Specialist scorecard · 12 competitors",
          competitorCount: 12,
          canonicalHref: "/sg/techno293?tab=results&regatta=ne-monsoon-2025-gp1-techno293",
          source: { kind: "special_scorecard", label: "Specialist scorecard" },
        },
      ],
    });

    const html = renderToStaticMarkup(await Techno293ClassHub());
    expect(html).toContain("NE Monsoon Series 2025 GP1 — Techno 293");
  });
});

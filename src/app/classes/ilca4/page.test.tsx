import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import Ilca4ClassHub, { metadata } from "./page";

describe("ILCA 4 class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("links to ranking, member selection, Singapore results, worldwide results, and the ILCA 4 directory", async () => {
    expect(metadata.title).toBe("ILCA 4 class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/ilca4" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "ilca4-1",
        slug: "ilca4-1",
        name: "Singapore ILCA Open",
        boatClass: "ILCA 4",
        division: "Open",
        date: "2026-12-05",
        totalFleetSize: 40,
        raceCount: 8,
      },
    ]);

    const html = renderToStaticMarkup(await Ilca4ClassHub());
    expect(html).toContain('href="/sg/ilca4"');
    expect(html).toContain('href="/sg/ilca4/selection"');
    expect(html).toContain("member access");
    expect(html).toContain('href="/results?class=ILCA%204&amp;country=SGP"');
    expect(html).toContain('href="/results?class=ILCA%204"');
    expect(html).toContain('href="/sailors?fleet=ilca4"');
    expect(html).toContain('href="/sg/ilca6"');
    expect(html).toContain("Singapore ILCA 4 results");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 5 Dec 2026");
    expect(html).toContain("Youth U16 and U18");
    expect(html).toContain("at least 12 and not yet 18");
    expect(html).toContain("4.70 m²");
    expect(html).toContain("Laser 4.7 becomes ILCA 4");
    expect(html).not.toContain("50–65 kg");
    expect(html).not.toContain('href="/sg/ilca4/regattas"');
    expect(html).not.toContain("Youth Worlds scorecards");
    expect(html).not.toContain("<table");
    expect(html).toContain("/news/snsc-2026-ilca-fleet.webp");
    expect(html).toContain("/news/australia-youth-championships.jpg");
    expect(html).toContain("4.23 m");
    expect(html).toContain("5.76 m²");
    expect(html).toContain("7.06 m²");
    expect(html).toContain("The ILCA rig pathway");
    expect(html).toContain("Published ILCA 4 results");
    expect(html).toContain("Singapore ILCA Open");
  });
});

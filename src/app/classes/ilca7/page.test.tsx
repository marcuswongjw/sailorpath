import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import Ilca7ClassHub, { metadata } from "./page";

describe("ILCA 7 class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("renders class specs, photography, pathway links, and published ILCA 7 results", async () => {
    expect(metadata.title).toBe("ILCA 7 class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/ilca7" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "ilca7-1",
        slug: "ilca7-1",
        name: "2026 All Japan ILCA 7 Championship",
        boatClass: "ILCA 7",
        division: "Open",
        date: "2026-11-20",
        endDate: "2026-11-23",
        totalFleetSize: 48,
        raceCount: 9,
      },
    ]);

    const html = renderToStaticMarkup(await Ilca7ClassHub());
    expect(html).toContain("ILCA 7");
    expect(html).toContain("4.23 m");
    expect(html).toContain("7.06 m²");
    expect(html).toContain("Men’s Olympic");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 23 Nov 2026");
    expect(html).toContain("2026 All Japan ILCA 7 Championship");
    expect(html).not.toContain('href="/sg/ilca7"');
    expect(html).not.toContain("Singapore ranking");
    expect(html).toContain('href="/results?class=ILCA%207&amp;country=SGP"');
    expect(html).toContain('href="/results?class=ILCA%207"');
    expect(html).toContain('href="/sailors?fleet=ilca7"');
    expect(html).toContain('href="/classes/ilca6"');
    expect(html).toContain('href="/classes/ilca4"');
    expect(html).toContain("/news/snsc-2026-ilca-fleet.webp");
    expect(html).toContain("/news/australia-youth-championships.jpg");
    expect(html).not.toContain("<table");
  });
});

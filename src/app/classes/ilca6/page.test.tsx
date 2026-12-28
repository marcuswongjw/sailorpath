import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import Ilca6ClassHub, { metadata } from "./page";

describe("ILCA 6 class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("renders class specs, photography, pathway links, and published ILCA 6 results", async () => {
    expect(metadata.title).toBe("ILCA 6 class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/ilca6" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "ilca6-1",
        slug: "ilca6-1",
        name: "49th Singapore ILCA Open 2026 — ILCA 6",
        boatClass: "ILCA 6",
        division: "Open",
        date: "2026-12-05",
        endDate: "2026-12-06",
        totalFleetSize: 13,
        raceCount: 7,
      },
    ]);

    const html = renderToStaticMarkup(await Ilca6ClassHub());
    expect(html).toContain("ILCA 6");
    expect(html).toContain("4.23 m");
    expect(html).toContain("5.76 m²");
    expect(html).toContain("Women’s Olympic");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Dec 2026");
    expect(html).toContain("49th Singapore ILCA Open 2026 — ILCA 6");
    expect(html).toContain('href="/sg/ilca6"');
    expect(html).toContain('href="/sg/ilca6/selection"');
    expect(html).toContain('href="/results?class=ILCA%206&amp;country=SGP"');
    expect(html).toContain('href="/results?class=ILCA%206"');
    expect(html).toContain('href="/sailors?fleet=ilca6"');
    expect(html).toContain('href="/classes/ilca4"');
    expect(html).toContain('href="/classes/ilca7"');
    expect(html).toContain("/news/australia-youth-championships.jpg");
    expect(html).toContain("/news/snsc-2026-ilca-fleet.webp");
    expect(html).not.toContain("<table");
  });
});

import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import IqfoilClassHub, { metadata } from "./page";

describe("iQFOiL class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("renders iQFOiL specs, sail divisions, links, and published sheets", async () => {
    expect(metadata.title).toBe("iQFOiL class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/iqfoil" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "iq-1",
        slug: "snsc-2026-iqfoil",
        name: "SNSC 2026 — iQFOiL",
        boatClass: "iQFOiL",
        division: "Open",
        date: "2026-09-06",
        totalFleetSize: 12,
        raceCount: 10,
      },
    ]);

    const html = renderToStaticMarkup(await IqfoilClassHub());
    expect(html).toContain("iQFOiL");
    expect(html).toContain("8.0 m² · 7.3 m²");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Sep 2026");
    expect(html).toContain("SNSC 2026 — iQFOiL");
    expect(html).toContain('href="/sg/iqfoil"');
    expect(html).toContain('href="/classes/techno293"');
    expect(html).toContain('href="/results?class=iQFOiL"');
    expect(html).toContain("/classes/iqfoil/iqfoil-brest-2023.jpg");
    expect(html).not.toContain("<table");
  });
});

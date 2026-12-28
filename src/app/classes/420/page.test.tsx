import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import Class420Hub, { metadata } from "./page";

describe("420 class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("renders 420 specs, history, links, and published sheets", async () => {
    expect(metadata.title).toBe("420 class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/420" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "420-1",
        slug: "snsc-2026-420",
        name: "SNSC 2026 — 420",
        boatClass: "420",
        division: "Open",
        date: "2026-09-06",
        totalFleetSize: 18,
        raceCount: 10,
      },
    ]);

    const html = renderToStaticMarkup(await Class420Hub());
    expect(html).toContain("420");
    expect(html).toContain("4.20 m");
    expect(html).toContain("10.25 m²");
    expect(html).toContain("2.8 · 9.0 m²");
    expect(html).toContain("Christian Maury");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Sep 2026");
    expect(html).toContain("SNSC 2026 — 420");
    expect(html).toContain('href="/results?class=420"');
    expect(html).toContain('href="/classes/29er"');
    expect(html).toContain("/classes/420/420-spain-racing.jpg");
    expect(html).not.toContain("<table");
  });
});

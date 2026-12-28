import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import Class29erHub, { metadata } from "./page";

describe("29er class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("renders 29er specs, history, links, and published sheets", async () => {
    expect(metadata.title).toBe("29er class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/29er" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "29er-1",
        slug: "snsc-2026-29er",
        name: "SNSC 2026 — 29er",
        boatClass: "29er",
        division: "Open",
        date: "2026-09-06",
        totalFleetSize: 14,
        raceCount: 12,
      },
    ]);

    const html = renderToStaticMarkup(await Class29erHub());
    expect(html).toContain("29er");
    expect(html).toContain("4.45 m");
    expect(html).toContain("12.5 m²");
    expect(html).toContain("15.00 m²");
    expect(html).toContain("1997");
    expect(html).toContain("Julian Bethwaite");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Sep 2026");
    expect(html).toContain("SNSC 2026 — 29er");
    expect(html).toContain('href="/results?class=29er"');
    expect(html).toContain('href="/classes/420"');
    expect(html).toContain("/classes/29er/29er-gennaker-2021.jpg");
    expect(html).not.toContain("<table");
  });
});

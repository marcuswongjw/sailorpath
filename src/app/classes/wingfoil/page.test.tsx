import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import WingfoilClassHub, { metadata } from "./page";

describe("WingFoil class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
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
});

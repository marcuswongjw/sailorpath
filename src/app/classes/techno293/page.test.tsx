import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import Techno293ClassHub, { metadata } from "./page";

describe("Techno 293 class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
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
});

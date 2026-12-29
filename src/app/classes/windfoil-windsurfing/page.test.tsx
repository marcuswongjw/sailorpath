import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import WindfoilClassHub, { metadata } from "./page";

describe("Windfoil class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("renders Windfoil as hydrofoil windsurfing, distinct from WingFoil and iQFOiL", async () => {
    expect(metadata.title).toBe("Windfoil class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/windfoil-windsurfing" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "wf-1",
        slug: "rfbyc-international-classes-regatta-2026-windfoil",
        name: "2026 International Classes Regatta (RFBYC) — Windfoil",
        boatClass: "Windfoil",
        division: "Open",
        date: "2026-12-04",
        endDate: "2026-12-06",
        totalFleetSize: 5,
        raceCount: 10,
      },
    ]);

    const html = renderToStaticMarkup(await WindfoilClassHub());
    expect(html).toContain("Windfoil");
    expect(html).toContain("Formula Foil Division");
    expect(html).toContain("8.0–12.5 m²");
    expect(html).toContain("no national ranking");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 6 Dec 2026");
    expect(html).toContain("2026 International Classes Regatta (RFBYC) — Windfoil");
    expect(html).toContain('href="/classes/iqfoil"');
    expect(html).toContain('href="/classes/wingfoil"');
    expect(html).not.toContain("<table");
    expect(html).not.toContain("handheld wing, board, and hydrofoil");
  });
});

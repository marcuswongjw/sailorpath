import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn() }));
import { getCachedPublicRegattas } from "@/lib/queries";
import OptimistClassHub, { metadata } from "./page";

describe("Optimist class hub", () => {
  beforeEach(() => {
    vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]);
  });

  it("describes the class and links to the existing standings", async () => {
    expect(metadata.title).toBe("Optimist class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/optimist" });

    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      {
        id: "opti-1",
        slug: "opti-1",
        name: "Asians",
        boatClass: "Optimist",
        division: "Open",
        date: "2026-12-12",
        endDate: "2026-12-20",
        totalFleetSize: 131,
        raceCount: 10,
      },
    ]);

    const html = renderToStaticMarkup(await OptimistClassHub());
    expect(html).toContain("Clark Mills");
    expect(html).toContain("Clearwater, Florida");
    expect(html).toContain("1947");
    expect(html).toContain("Axel Damgaard");
    expect(html).toContain("1958");
    expect(html).toContain("Denmark");
    expect(html).toContain("1962");
    expect(html).toContain("First World Championship");
    expect(html).toContain("1973");
    expect(html).toContain("International class");
    expect(html).toContain(
      "https://www.optiworld.org/default/news/new/text/2023-worlds-nor-is-posted",
    );
    expect(html).toContain("31 December of the year");
    expect(html).toContain("IODA championship rule");
    expect(html).toContain("https://www.optiworld.org/");
    expect(html).toContain(
      "https://www.optiworld.org/default/news/new/text/clark-mills-the-designer-of-the-optimist-inducted-into-us-hall-of-fame",
    );
    expect(html).toContain('href="/results?class=Optimist"');
    expect(html).toContain("All published Optimist results");
    expect(html).toContain('href="/regattas/2026-optimist-world-championship"');
    expect(html).toContain('href="/regattas/2026-optimist-asian-oceania-championship"');
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 20 Dec 2026");
    expect(html).toContain('href="/sg/optimist/gold"');
    expect(html).toContain("Singapore Optimist Gold Ranking");
    expect(html).toContain('href="/sg/optimist/silver"');
    expect(html).toContain("Singapore Optimist Silver Ranking");
    expect(html).toContain('href="/sg/optimist/selection"');
    expect(html).toContain('href="/optimist/asian-index"');
    expect(html).toContain("Asian and Oceania Optimist Index, V2 (Beta)");
    expect(html).not.toContain("V1.1");
    expect(html).toContain('href="/optimist/asian-index/methodology"');
    expect(html).toContain("Singapore Optimist selection trials (member access)");
    expect(html).toContain("Gold is the ranking fleet for sailors who have entered Gold");
    expect(html).toContain("Silver is the development ranking fleet");
    expect(html).toContain(
      "an independent SailorPath initiative, not an official index. It is currently in beta version.",
    );
    expect(html).not.toContain("Both milestones come from the account published by IODA.");
    expect(html).not.toContain('href="/sg/optimist/asian-index"');
    expect(html).not.toContain('href="/classes/optimist/sg/gold"');
    expect(html).not.toContain("<table");
    expect(html).not.toContain("Three Optimist products");
    expect(html).toContain("/news/cincapura-2026-optimist-fleet.webp");
    expect(html).toContain("/news/pesta-sukan-2026-optimist.webp");
    expect(html).toContain("/news/rsyc-optimist-gold-knockout-2026.jpg");
    expect(html).toContain("/news/optimist-worlds-archive.jpg");
    expect(html).toContain("2.31 m");
    expect(html).toContain("3.3 m²");
    expect(html).toContain("35 kg");
    expect(html).toContain("Published Optimist results");
    expect(html).toContain("Asians");
  });
});

import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/search", () => ({ unifiedSearch: vi.fn() }));

import { unifiedSearch } from "@/lib/search";
import SearchPage, { generateMetadata } from "./page";

const search = vi.mocked(unifiedSearch);

describe("search page", () => {
  beforeEach(() => search.mockReset());

  it("renders sailor and regatta results on the server", async () => {
    search.mockResolvedValue({
      sailors: [{
        id: "sailor-1",
        name: "Kimberly Tan",
        handle: "kimberly-t",
        sailNumber: "SGP 115",
        sailNumberIlca4: null,
        boardNumber: null,
        club: "Changi Sailing Club",
        nationality: "SGP",
        activeFleet: "Gold",
        score: 1,
      }],
      regattas: [{
        id: "regatta-1",
        name: "NSC Cup",
        slug: "nsc-cup",
        date: "2026-08-01",
        venue: "NSC",
        boatClass: "Optimist",
        href: "/regattas/nsc-cup",
        score: 1,
      }],
      total: 2,
    });

    const page = await SearchPage({ searchParams: Promise.resolve({ query: "Kimberly", fleet: "gold" }) });
    const html = renderToStaticMarkup(page);
    expect(html).toContain("Results for “Kimberly”");
    expect(html).toContain("Kimberly Tan");
    expect(html).toContain('href="/sailors/kimberly-t"');
    expect(html).toContain("NSC Cup");
    expect(html).toContain('action="/search"');
    expect(html).not.toContain("Loading page");
  });

  it("formats Krishna's sail number with his recorded nationality on server-rendered results", async () => {
    search.mockResolvedValue({ sailors: [{
      id: "krishna", name: "Krishna Venkitachalam Ramakrishnan", handle: "krishna",
      sailNumber: "1639", sailNumberIlca4: null, boardNumber: null, club: "YAI",
      nationality: "IND", activeFleet: null, score: 1,
    }], regattas: [], total: 1 });
    const html = renderToStaticMarkup(await SearchPage({ searchParams: Promise.resolve({ q: "krish" }) }));
    expect(html).toContain("IND 1639");
    expect(html).not.toContain("SGP 1639");
  });

  it("hides placeholder club labels on full search results", async () => {
    search.mockResolvedValue({ sailors: [{
      id: "murray", name: "Murray Duthie", handle: "murray-duthie",
      sailNumber: "224252", sailNumberIlca4: null, boardNumber: null, club: "N/A",
      nationality: "AUS", activeFleet: null, score: 1,
    }], regattas: [], total: 1 });
    const html = renderToStaticMarkup(await SearchPage({ searchParams: Promise.resolve({ q: "Murray Duthie" }) }));
    expect(html).toContain("AUS 224252");
    expect(html).toContain("AUS");
    expect(html).not.toContain("N/A");
  });

  it("renders regatta-only matches without narrowing the search to sailors", async () => {
    search.mockResolvedValue({ sailors: [], regattas: [{
      id: "cup", name: "NSC Cup", slug: "nsc-cup", date: "2026-08-01",
      boatClass: "Optimist", href: "/regattas/nsc-cup", score: 1,
    }], total: 1 });
    const html = renderToStaticMarkup(await SearchPage({ searchParams: Promise.resolve({ q: "NSC Cup" }) }));
    expect(search).toHaveBeenCalledWith("NSC Cup", { fleet: "all", club: "", nationality: "", limit: 60 });
    expect(html).toContain('href="/regattas/nsc-cup"');
    expect(html).toContain("Regattas (1)");
    expect(html).not.toContain("No regattas match");
  });

  it("distinguishes failed search from no matches and preserves every filter in a native retry", async () => {
    search.mockRejectedValueOnce(new Error("Database unavailable"));
    const params = { query: " NSC Cup ", fleet: "gold", club: "CSC", nationality: "SGP" };
    const html = renderToStaticMarkup(await SearchPage({ searchParams: Promise.resolve(params) }));
    expect(search).toHaveBeenCalledWith("NSC Cup", { fleet: "gold", club: "CSC", nationality: "SGP", limit: 60 });
    expect(html).toContain('role="alert"');
    expect(html).toContain("Search is temporarily unavailable");
    expect(html).not.toContain("No sailors match");
    expect(html).not.toContain("No regattas match");
    expect(html).not.toContain("Sailors (0)");
    expect(html).not.toContain("Regattas (0)");
    expect(html).toContain('<form action="/search" method="get">');
    expect(html).toContain('type="hidden" name="q" value="NSC Cup"');
    expect(html).toContain('type="hidden" name="fleet" value="gold"');
    expect(html).toContain('type="hidden" name="club" value="CSC"');
    expect(html).toContain('type="hidden" name="nationality" value="SGP"');
    expect(html).toContain("Try again");

    search.mockResolvedValueOnce({ sailors: [], regattas: [], total: 0 });
    const recovered = renderToStaticMarkup(await SearchPage({ searchParams: Promise.resolve(params) }));
    expect(recovered).not.toContain("Search is temporarily unavailable");
    expect(recovered).toContain("No sailors match this search.");
    expect(recovered).toContain("No regattas match this search.");
    expect(search).toHaveBeenCalledTimes(2);
  });

  it("shows successful empty results without outage messaging", async () => {
    search.mockResolvedValue({ sailors: [], regattas: [], total: 0 });
    const html = renderToStaticMarkup(await SearchPage({ searchParams: Promise.resolve({ q: "missing" }) }));
    expect(html).toContain("No sailors match this search.");
    expect(html).toContain("No regattas match this search.");
    expect(html).not.toContain('role="alert"');
    expect(html).not.toContain("temporarily unavailable");
  });

  it("sets a query-specific title", async () => {
    const metadata = await generateMetadata({ searchParams: Promise.resolve({ q: "SGP 115" }) });
    expect(metadata.title).toBe("Search “SGP 115” | SailorPath");
  });
});

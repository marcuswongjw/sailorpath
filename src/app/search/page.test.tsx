import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/search", () => ({ unifiedSearch: vi.fn() }));

import { unifiedSearch } from "@/lib/search";
import { SearchResultsView } from "@/components/search/SearchResultsView";
import SearchPage, { metadata } from "./page";

const search = vi.mocked(unifiedSearch);

describe("search page", () => {
  beforeEach(() => search.mockReset());

  it("renders sailor and regatta results on the server", async () => {
    const html = renderToStaticMarkup(
      <SearchResultsView
        query={{ q: "Kimberly", fleet: "gold", club: "", nationality: "" }}
        sailors={[{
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
        }]}
        regattas={[{
          id: "regatta-1",
          name: "NSC Cup",
          slug: "nsc-cup",
          date: "2026-08-01",
          venue: "NSC",
          boatClass: "Optimist",
          href: "/regattas/nsc-cup",
          score: 1,
        }]}
      />
    );
    expect(html).toContain("Results for “Kimberly”");
    expect(html).toContain("Kimberly Tan");
    expect(html).toContain('href="/sailors/kimberly-t"');
    expect(html).toContain("NSC Cup");
    expect(html).toContain('action="/search"');
    expect(html).not.toContain("Loading page");
  });

  it("formats Krishna's sail number with his recorded nationality on server-rendered results", async () => {
    const html = renderToStaticMarkup(
      <SearchResultsView
        query={{ q: "krish", fleet: "all", club: "", nationality: "" }}
        sailors={[{
          id: "krishna", name: "Krishna Venkitachalam Ramakrishnan", handle: "krishna",
          sailNumber: "1639", sailNumberIlca4: null, boardNumber: null, club: "YAI",
          nationality: "IND", activeFleet: null, score: 1,
        }]}
        regattas={[]}
      />
    );
    expect(html).toContain("IND 1639");
    expect(html).not.toContain("SGP 1639");
  });

  it("renders regatta-only matches without narrowing the search to sailors", async () => {
    const html = renderToStaticMarkup(
      <SearchResultsView
        query={{ q: "NSC Cup", fleet: "all", club: "", nationality: "" }}
        sailors={[]}
        regattas={[{
          id: "cup", name: "NSC Cup", slug: "nsc-cup", date: "2026-08-01",
          boatClass: "Optimist", href: "/regattas/nsc-cup", score: 1,
        }]}
      />
    );
    expect(html).toContain('href="/regattas/nsc-cup"');
    expect(html).toContain("Regattas (1)");
    expect(html).not.toContain("No regattas match");
  });

  it("distinguishes failed search from no matches and preserves every filter in a native retry", async () => {
    const query = { q: "NSC Cup", fleet: "gold", club: "CSC", nationality: "SGP" };
    const html = renderToStaticMarkup(
      <SearchResultsView query={query} sailors={[]} regattas={[]} unavailable />
    );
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
  });

  it("shows successful empty results without outage messaging", async () => {
    const html = renderToStaticMarkup(
      <SearchResultsView
        query={{ q: "missing", fleet: "all", club: "", nationality: "" }}
        sailors={[]}
        regattas={[]}
      />
    );
    expect(html).toContain("No sailors match this search.");
    expect(html).toContain("No regattas match this search.");
    expect(html).not.toContain('role="alert"');
    expect(html).not.toContain("temporarily unavailable");
  });

  it("keeps a static search title so the page can be cached", async () => {
    expect(metadata.title).toBe("Search sailors and regattas | SailorPath");
    search.mockResolvedValue({ sailors: [], regattas: [], total: 0 });
    const html = renderToStaticMarkup(await SearchPage());
    expect(html).toContain("Search sailors and regattas");
    expect(search).toHaveBeenCalledWith("", { fleet: "all", club: "", nationality: "", limit: 60 });
  });
});

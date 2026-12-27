import type { Metadata } from "next";
import { SearchResultsView } from "@/components/search/SearchResultsView";
import { UrlHtmlRefresh } from "@/components/UrlHtmlRefresh";
import { unifiedSearch, type RegattaSearchResult, type SailorSearchResult } from "@/lib/search";

export const revalidate = 3600;

export const metadata: Metadata = {
  title: "Search sailors and regattas | SailorPath",
  description: "Search public sailor records and published regattas by name, sail number, club or nationality.",
};

const emptyQuery = { q: "", fleet: "all", club: "", nationality: "" };
const searchKeys = ["q", "query", "fleet", "club", "nationality"] as const;

export default async function SearchPage() {
  let sailors: SailorSearchResult[] = [];
  let regattas: RegattaSearchResult[] = [];
  let unavailable = false;
  try {
    const result = await unifiedSearch("", {
      fleet: "all",
      club: "",
      nationality: "",
      limit: 60,
    });
    sailors = result.sailors;
    regattas = result.regattas;
  } catch {
    unavailable = true;
  }

  return (
    <>
      <div id="search-page">
        <SearchResultsView query={emptyQuery} sailors={sailors} regattas={regattas} unavailable={unavailable} />
      </div>
      <UrlHtmlRefresh targetId="search-page" endpoint="/search/fragment?view=search" keys={searchKeys} />
    </>
  );
}

import type { Metadata } from "next";
import { DbOffline } from "@/components/DbOffline";
import { PublishedResultsView } from "@/components/PublishedResultsView";
import { UrlHtmlRefresh } from "@/components/UrlHtmlRefresh";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultsView } from "@/lib/publishedResults";

export const metadata: Metadata = { title: "Published results | SailorPath", description: "Browse completed, published sailing scorecards by event, country, class and year." };
export const revalidate = 3600;

const resultsKeys = ["class", "country", "region", "year", "q", "page"] as const;

export default async function ResultsPage() {
  let rows: Awaited<ReturnType<typeof getCachedPublicRegattas>> = [];
  try {
    rows = await getCachedPublicRegattas();
  } catch {
    return <DbOffline />;
  }
  const initial = publishedResultsView(rows, {});
  return (
    <>
      <div id="results-page">
        <PublishedResultsView state={initial} />
      </div>
      <UrlHtmlRefresh targetId="results-page" endpoint="/search/fragment?view=results" keys={resultsKeys} />
    </>
  );
}

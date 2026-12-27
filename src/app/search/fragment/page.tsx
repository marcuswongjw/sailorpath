import type { Metadata } from "next";
import { PublishedResultsView } from "@/components/PublishedResultsView";
import { SailorDirectoryView } from "@/components/SailorDirectoryView";
import { SearchResultsView } from "@/components/search/SearchResultsView";
import { loadSailorDirectoryPage } from "@/lib/loadSailorDirectoryPage";
import { publishedResultsView } from "@/lib/publishedResults";
import { getCachedPublicRegattas } from "@/lib/queries";
import { directoryFilters, type SailorDirectoryParams } from "@/lib/sailorDirectory";
import { unifiedSearch, type RegattaSearchResult, type SailorSearchResult } from "@/lib/search";

export const dynamic = "force-dynamic";
export const metadata: Metadata = { robots: { index: false, follow: false } };

type FragmentParams = SailorDirectoryParams & {
  view?: string | string[];
  class?: string | string[];
  country?: string | string[];
  region?: string | string[];
  year?: string | string[];
};

function first(value?: string | string[]) {
  return (Array.isArray(value) ? value[0] || "" : value || "").trim();
}

export default async function PublicFragmentPage({
  searchParams,
}: {
  searchParams: Promise<FragmentParams>;
}) {
  const params = await searchParams;
  const view = first(params.view);
  if (view === "results") {
    let rows: Awaited<ReturnType<typeof getCachedPublicRegattas>> | null = null;
    try {
      rows = await getCachedPublicRegattas();
    } catch {
      rows = null;
    }
    return (
      <div id="results-page">
        {rows
          ? (
            <PublishedResultsView
              state={publishedResultsView(rows, {
                class: first(params.class),
                country: first(params.country),
                region: first(params.region),
                year: first(params.year),
                q: first(params.q),
                page: first(params.page),
              })}
            />
          )
          : (
            <section role="alert" className="rounded-2xl border border-cool-veil bg-warm-white p-6">
              <h2 className="text-lg font-bold text-harbour-shadow">Results are temporarily unavailable</h2>
              <p className="mt-2 text-sm text-slate-soft">We couldn’t load published scorecards. Your filters are preserved; please try again.</p>
            </section>
          )}
      </div>
    );
  }

  if (view === "sailors") {
    let payload: Awaited<ReturnType<typeof loadSailorDirectoryPage>> | null = null;
    try {
      payload = await loadSailorDirectoryPage(params);
    } catch {
      payload = null;
    }
    return (
      <div id="sailors-page">
        {payload
          ? <SailorDirectoryView {...payload} />
          : <SailorDirectoryView unavailable params={params} filters={directoryFilters(params)} />}
      </div>
    );
  }

  const query = {
    q: first(params.q) || first(params.query),
    fleet: first(params.fleet) || "all",
    club: first(params.club),
    nationality: first(params.nationality),
  };
  let sailors: SailorSearchResult[] = [];
  let regattas: RegattaSearchResult[] = [];
  let unavailable = false;
  try {
    const result = await unifiedSearch(query.q, {
      fleet: query.fleet,
      club: query.club,
      nationality: query.nationality,
      limit: 60,
    });
    sailors = result.sailors;
    regattas = result.regattas;
  } catch {
    unavailable = true;
  }
  return (
    <div id="search-page">
      <SearchResultsView query={query} sailors={sailors} regattas={regattas} unavailable={unavailable} />
    </div>
  );
}

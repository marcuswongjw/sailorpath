"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { SearchResultsView, type SearchQueryState } from "@/components/search/SearchResultsView";
import type { RegattaSearchResult, SailorSearchResult } from "@/lib/search";

function queryFrom(searchParams: URLSearchParams): SearchQueryState {
  return {
    q: (searchParams.get("q") || searchParams.get("query") || "").trim(),
    fleet: (searchParams.get("fleet") || "all").trim() || "all",
    club: (searchParams.get("club") || "").trim(),
    nationality: (searchParams.get("nationality") || "").trim(),
  };
}

function hasSearchQuery(query: SearchQueryState) {
  return Boolean(query.q || query.fleet !== "all" || query.club || query.nationality);
}

export function SearchPageClient({
  initialQuery,
  initialSailors,
  initialRegattas,
  initialUnavailable = false,
}: {
  initialQuery: SearchQueryState;
  initialSailors: SailorSearchResult[];
  initialRegattas: RegattaSearchResult[];
  initialUnavailable?: boolean;
}) {
  const searchParams = useSearchParams();
  const query = queryFrom(searchParams);
  const queryKey = searchParams.toString();
  const [sailors, setSailors] = useState(initialSailors);
  const [regattas, setRegattas] = useState(initialRegattas);
  const [unavailable, setUnavailable] = useState(initialUnavailable);
  const [loadedKey, setLoadedKey] = useState("");

  useEffect(() => {
    const next = queryFrom(searchParams);
    if (!hasSearchQuery(next)) return;
    const params = new URLSearchParams();
    if (next.q) params.set("q", next.q);
    if (next.fleet !== "all") params.set("fleet", next.fleet);
    if (next.club) params.set("club", next.club);
    if (next.nationality) params.set("nationality", next.nationality);
    params.set("limit", "60");
    let cancelled = false;
    fetch(`/api/search?${params.toString()}`)
      .then(async (response) => {
        const data = await response.json();
        if (!response.ok) throw new Error(data.error || "Search failed");
        if (!cancelled) {
          setSailors(data.sailors || []);
          setRegattas(data.regattas || []);
          setUnavailable(false);
          setLoadedKey(queryKey);
        }
      })
      .catch(() => {
        if (!cancelled) {
          setUnavailable(true);
          setLoadedKey(queryKey);
        }
      });
    return () => {
      cancelled = true;
    };
  }, [queryKey, searchParams]);

  const showingQuery = hasSearchQuery(query);
  if (showingQuery && loadedKey !== queryKey) {
    return (
      <SearchResultsView
        query={query}
        sailors={[]}
        regattas={[]}
        loading
      />
    );
  }
  return (
    <SearchResultsView
      query={showingQuery ? query : initialQuery}
      sailors={showingQuery ? sailors : initialSailors}
      regattas={showingQuery ? regattas : initialRegattas}
      unavailable={showingQuery ? unavailable : initialUnavailable}
    />
  );
}

"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { PublishedResultsView } from "@/components/PublishedResultsView";
import type { publishedResultsView } from "@/lib/publishedResults";

type ResultsState = ReturnType<typeof publishedResultsView>;

function hasResultsQuery(searchParams: URLSearchParams) {
  return ["class", "country", "region", "year", "q", "page"].some((key) => Boolean(searchParams.get(key)));
}

export function PublishedResultsClient({ initial }: { initial: ResultsState }) {
  const searchParams = useSearchParams();
  const queryKey = searchParams.toString();
  const [fetched, setFetched] = useState<ResultsState | null>(null);

  useEffect(() => {
    if (!hasResultsQuery(searchParams)) return;
    const query = new URLSearchParams();
    for (const key of ["class", "country", "region", "year", "q", "page"]) {
      const value = searchParams.get(key);
      if (value) query.set(key, value);
    }
    let cancelled = false;
    fetch(`/api/results?${query.toString()}`)
      .then(async (response) => {
        if (!response.ok) throw new Error("unavailable");
        return response.json() as Promise<ResultsState>;
      })
      .then((payload) => {
        if (!cancelled) setFetched(payload);
      })
      .catch(() => {
        if (!cancelled) setFetched(initial);
      });
    return () => {
      cancelled = true;
    };
  }, [initial, queryKey, searchParams]);

  return <PublishedResultsView state={hasResultsQuery(searchParams) && fetched ? fetched : initial} />;
}

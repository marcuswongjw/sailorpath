"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { SailorDirectoryView } from "@/components/SailorDirectoryView";
import { directoryFilters } from "@/lib/sailorDirectory";
import type { loadSailorDirectoryPage } from "@/lib/loadSailorDirectoryPage";

type DirectoryState = Awaited<ReturnType<typeof loadSailorDirectoryPage>>;
type DirectoryClientState =
  | DirectoryState
  | { unavailable: true; params?: ReturnType<typeof paramsFromSearch>; filters?: ReturnType<typeof directoryFilters> };

function paramsFromSearch(searchParams: URLSearchParams) {
  return {
    q: searchParams.get("q") || undefined,
    query: searchParams.get("query") || undefined,
    fleet: searchParams.get("fleet") || undefined,
    club: searchParams.get("club") || undefined,
    nationality: searchParams.get("nationality") || undefined,
    page: searchParams.get("page") || undefined,
  };
}

function hasDirectoryQuery(searchParams: URLSearchParams) {
  return ["q", "query", "fleet", "club", "nationality", "page"].some((key) => Boolean(searchParams.get(key)));
}

export function SailorDirectoryClient({ initial }: { initial: DirectoryClientState }) {
  const searchParams = useSearchParams();
  const queryKey = searchParams.toString();
  const [fetched, setFetched] = useState<DirectoryClientState | null>(null);

  useEffect(() => {
    if (!hasDirectoryQuery(searchParams)) return;
    const params = paramsFromSearch(searchParams);
    const query = new URLSearchParams();
    for (const [key, value] of Object.entries(params)) if (value) query.set(key, value);
    let cancelled = false;
    fetch(`/api/sailors/directory?${query.toString()}`)
      .then(async (response) => {
        if (!response.ok) throw new Error("unavailable");
        return response.json() as Promise<DirectoryState>;
      })
      .then((payload) => {
        if (!cancelled) setFetched(payload);
      })
      .catch(() => {
        if (!cancelled) setFetched({ unavailable: true, params, filters: directoryFilters(params) });
      });
    return () => {
      cancelled = true;
    };
  }, [queryKey, searchParams]);

  const state = hasDirectoryQuery(searchParams) ? fetched || initial : initial;
  if ("unavailable" in state && state.unavailable) {
    return <SailorDirectoryView unavailable params={state.params} filters={state.filters} />;
  }
  return <SailorDirectoryView {...(state as DirectoryState)} />;
}

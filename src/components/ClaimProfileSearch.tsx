"use client";

import { useEffect, useRef, useState } from "react";
import Link from "next/link";
import { ArrowRight, Search } from "lucide-react";
import { profileClaimPath } from "@/lib/claimJourney";
import { trackClientUsage } from "@/lib/clientUsage";

type SailorHit = {
  id: string;
  name: string;
  handle: string;
  sailNumber?: string | null;
  sailNumberIlca4?: string | null;
  club?: string | null;
};

export function ClaimProfileSearch({ claimRef = null }: { claimRef?: string | null } = {}) {
  const [query, setQuery] = useState("");
  const [attempt, setAttempt] = useState(0);
  const [search, setSearch] = useState<{
    query: string;
    attempt: number;
    status: "idle" | "loading" | "success" | "error";
    hits: SailorHit[];
  }>({ query: "", attempt: 0, status: "idle", hits: [] });
  const abortControllerRef = useRef<AbortController | null>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const trimmed = query.trim();
  const trackedSearch = useRef(false);
  const trackedOutcomes = useRef(new Set<string>());

  useEffect(() => {
    if (trimmed.length < 2) return;

    const controller = new AbortController();
    abortControllerRef.current = controller;
    const timer = setTimeout(async () => {
      if (controller.signal.aborted) return;
      if (!trackedSearch.current) {
        trackedSearch.current = true;
        trackClientUsage("claim_search", "/claim-flow", { ref: claimRef });
      }
      try {
        const res = await fetch(
          `/api/search?type=sailors&limit=6&q=${encodeURIComponent(trimmed)}`,
          { signal: controller.signal }
        );
        if (!res.ok) throw new Error("Search failed");
        const data = (await res.json()) as { sailors?: SailorHit[]; error?: unknown };
        if (data.error || !Array.isArray(data.sailors)) throw new Error("Invalid search response");
        if (controller.signal.aborted) return;
        const outcome = data.sailors.length ? "success" : "empty";
        if (!trackedOutcomes.current.has(outcome)) {
          trackedOutcomes.current.add(outcome);
          trackClientUsage("claim_search_result", "/claim-flow", { status: outcome, matched: data.sailors.length > 0, ref: claimRef });
        }
        setSearch({ query: trimmed, attempt, status: "success", hits: data.sailors });
      } catch {
        if (!controller.signal.aborted) {
          if (!trackedOutcomes.current.has("error")) {
            trackedOutcomes.current.add("error");
            trackClientUsage("claim_search_result", "/claim-flow", { status: "error", ref: claimRef });
          }
          setSearch({ query: trimmed, attempt, status: "error", hits: [] });
        }
      }
    }, 220);

    return () => {
      clearTimeout(timer);
      controller.abort();
    };
  }, [trimmed, attempt, claimRef]);

  const handleQueryChange = (value: string) => {
    setQuery(value);
    if (value.trim() === trimmed) return;
    abortControllerRef.current?.abort();
    setSearch({ query: value.trim(), attempt, status: value.trim().length >= 2 ? "loading" : "idle", hits: [] });
  };

  const status = trimmed.length < 2 ? "idle" : search.query === trimmed && search.attempt === attempt ? search.status : "loading";
  const hits = status === "success" ? search.hits : [];

  return (
    <div className="mt-3 space-y-2.5">
      <div className="relative">
        <Search
          className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-soft"
          aria-hidden="true"
        />
        <input
          ref={inputRef}
          type="search"
          value={query}
          onChange={(e) => handleQueryChange(e.target.value)}
          placeholder="Type sailor name or sail number (e.g. SGP 4652)"
          aria-label="Search sailor profile to claim"
          className="sp-input w-full pl-9 text-sm"
        />
      </div>

      <p role="status" aria-live="polite" aria-atomic="true" className="text-xs text-slate-soft">
        {status === "idle" && "Enter at least two characters to search for a public sailor profile."}
        {status === "loading" && "Searching profiles…"}
        {status === "success" && hits.length > 0 && `${hits.length} matching ${hits.length === 1 ? "profile" : "profiles"} found.`}
        {status === "success" && hits.length === 0 && "No matching profile found for this search."}
      </p>

      {status === "error" && (
        <div role="alert" className="space-y-2 text-xs text-slate-soft">
          <p>Profile search is temporarily unavailable. We couldn’t check whether a matching profile exists.</p>
          <button type="button" onClick={() => { abortControllerRef.current?.abort(); setAttempt((value) => value + 1); inputRef.current?.focus(); }} className="font-semibold text-harbour underline underline-offset-4">Try again</button>
        </div>
      )}

      {hits.length > 0 && (
        <ul className="divide-y divide-cool-veil rounded-xl border border-cool-veil bg-sailcloth/40 overflow-hidden">
          {hits.map((sailor) => {
            const sail = sailor.sailNumber || sailor.sailNumberIlca4 || "";
            const meta = [sail, sailor.club].filter(Boolean).join(" · ");
            return (
              <li key={sailor.id}>
                <Link
                  href={profileClaimPath(sailor.handle, claimRef)}
                  onClick={() => trackClientUsage("claim_match_select", "/claim-flow", { ref: claimRef })}
                  className="flex items-center justify-between gap-3 px-3.5 py-2.5 hover:bg-aqua-mist/50 transition-colors"
                >
                  <div className="min-w-0">
                    <p className="text-sm font-bold text-harbour-shadow truncate">
                      {sailor.name}
                    </p>
                    {meta && (
                      <p className="text-[11px] text-slate-soft truncate">
                        {meta}
                      </p>
                    )}
                  </div>
                  <span className="inline-flex shrink-0 items-center gap-1 text-xs font-bold text-harbour">
                    Open &amp; claim
                    <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
                  </span>
                </Link>
              </li>
            );
          })}
        </ul>
      )}

      {status === "success" && hits.length === 0 && (
        <p className="text-xs text-slate-soft">
          Try another name or sail number,{" "}
          <Link href={`/sailors?q=${encodeURIComponent(trimmed)}`} className="font-semibold text-harbour hover:underline">
            Browse the full directory
          </Link>{" "}
          or contact{" "}
          <Link href="/support" className="font-semibold text-harbour hover:underline">support about a missing profile</Link>.
          {" "}Creating an account does not create a sailor profile; an existing profile must be found before it can be claimed.
        </p>
      )}
    </div>
  );
}

"use client";

import { useEffect, useState, useSyncExternalStore } from "react";
import Link from "next/link";
import type { Period, RankedSailor } from "@/lib/ranking";
import { overallRankOnBoard } from "@/lib/ranking";
import {
  currentPeriodFromSgToday,
  rankingPeriodOptions,
} from "@/lib/datesSg";
import { GitCompareArrows } from "lucide-react";

const PERIODS = rankingPeriodOptions(4);
const DEFAULT_PERIOD = currentPeriodFromSgToday();

function scoreCell(s?: { score: number; isDNS?: boolean; isOverseasCommitment?: boolean }) {
  if (!s || !Number.isFinite(s.score)) return "—";
  if (s.isOverseasCommitment) return `${s.score}†`;
  if (s.isDNS) return `${s.score}*`;
  return String(s.score);
}

function subscribeToLocationSearch(onStoreChange: () => void) {
  window.addEventListener("popstate", onStoreChange);
  return () => window.removeEventListener("popstate", onStoreChange);
}

function useLocationSearch() {
  return useSyncExternalStore(
    subscribeToLocationSearch,
    () => window.location.search,
    () => ""
  );
}

export function CompareSailorsView(props: {
  initialFleet?: "Gold" | "Silver";
  initialYear?: number;
  initialHalf?: Period["half"];
  initialA?: string;
  initialB?: string;
}) {
  const search = useLocationSearch();
  return <CompareSailorsBody key={search} search={search} {...props} />;
}

function CompareSailorsBody({
  search,
  initialFleet = "Gold",
  initialYear,
  initialHalf,
  initialA,
  initialB,
}: {
  search: string;
  initialFleet?: "Gold" | "Silver";
  initialYear?: number;
  initialHalf?: Period["half"];
  initialA?: string;
  initialB?: string;
}) {
  const searchParams = new URLSearchParams(search);
  const urlFleet = searchParams.get("fleet") === "Silver" ? "Silver" : initialFleet;
  const urlYear = Number(searchParams.get("year")) || initialYear;
  const urlHalf = (searchParams.get("half") === "Jan-Jun" ? "Jan-Jun" : searchParams.get("half") === "Jul-Dec" ? "Jul-Dec" : initialHalf) as Period["half"] | undefined;
  const urlA = searchParams.get("a") || searchParams.get("sailor") || initialA;
  const urlB = searchParams.get("b") || initialB;
  const [fleet, setFleet] = useState<"Gold" | "Silver">(urlFleet);
  const [period, setPeriod] = useState<Period>(() => {
    if (urlYear != null && urlHalf) {
      return { year: urlYear, half: urlHalf };
    }
    return DEFAULT_PERIOD;
  });
  const [ranked, setRanked] = useState<RankedSailor[]>([]);
  const [aId, setAId] = useState(urlA || "");
  const [bId, setBId] = useState(urlB || "");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      setLoading(true);
      setError(null);
      try {
        const res = await fetch(
          `/api/rankings?fleet=${fleet}&year=${period.year}&half=${encodeURIComponent(period.half)}`
        );
        const data = await res.json();
        if (!res.ok) throw new Error(data.error || "Failed");
        if (!cancelled) {
          const list: RankedSailor[] = data.ranked || [];
          setRanked(list);
          const matchedA = aId
            ? list.find((s) => s.id === aId || s.handle === aId)
            : undefined;
          if (matchedA && matchedA.id !== aId) setAId(matchedA.id);
          else if (!aId && list[0]) setAId(list[0].id);
          if (!bId && list[1]) setBId(list[1].id);
        }
      } catch (e) {
        if (!cancelled) setError(e instanceof Error ? e.message : "Error");
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [fleet, period.year, period.half]);

  const a = ranked.find((s) => s.id === aId);
  const b = ranked.find((s) => s.id === bId);

  return (
    <div className="mx-auto w-full min-w-0 max-w-5xl px-4 py-10 space-y-6">
      <div className="flex min-w-0 items-start gap-3">
        <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-[var(--sp-racing-orange)]/10 text-[var(--sp-racing-orange)] border border-[var(--sp-racing-orange)]/20">
          <GitCompareArrows className="h-5 w-5" />
        </span>
        <div className="min-w-0">
          <h1 className="text-2xl sm:text-3xl font-black text-[var(--sp-harbour-shadow)] tracking-tight">
            Compare sailors
          </h1>
          <p className="text-xs text-[var(--sp-charcoal-slate)] mt-1">
            Side-by-side R1–R5 and Best 3 of 5 for a ranking period.
          </p>
        </div>
      </div>

      <div className="rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-4 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 shadow-xs">
        <label className="text-[11px] font-bold text-[var(--sp-slate-soft)] uppercase">
          Fleet
          <select
            value={fleet}
            onChange={(e) => setFleet(e.target.value as "Gold" | "Silver")}
            className="mt-1 min-h-11 w-full rounded-lg bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-3 py-2 text-base sm:text-sm text-[var(--sp-harbour-shadow)] font-medium outline-none focus:border-[var(--sp-harbour-teal)]"
          >
            <option value="Gold">Gold</option>
            <option value="Silver">Silver</option>
          </select>
        </label>
        <label className="text-[11px] font-bold text-[var(--sp-slate-soft)] uppercase">
          Period
          <select
            value={`${period.year}|${period.half}`}
            onChange={(e) => {
              const [year, half] = e.target.value.split("|");
              setPeriod({ year: Number(year), half: half as Period["half"] });
            }}
            className="mt-1 min-h-11 w-full rounded-lg bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-3 py-2 text-base sm:text-sm text-[var(--sp-harbour-shadow)] font-medium outline-none focus:border-[var(--sp-harbour-teal)]"
          >
            {PERIODS.map(({ period: p, label }) => (
              <option key={`${p.year}-${p.half}`} value={`${p.year}|${p.half}`}>
                {label}
              </option>
            ))}
          </select>
        </label>
        <label className="text-[11px] font-bold text-[var(--sp-slate-soft)] uppercase">
          Sailor A
          <select
            value={aId}
            onChange={(e) => setAId(e.target.value)}
            className="mt-1 min-h-11 w-full rounded-lg bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-3 py-2 text-base sm:text-sm text-[var(--sp-harbour-shadow)] font-medium outline-none focus:border-[var(--sp-harbour-teal)]"
          >
            <option value="">—</option>
            {ranked.map((s) => (
              <option key={s.id} value={s.id}>
                {s.name}
              </option>
            ))}
          </select>
        </label>
        <label className="text-[11px] font-bold text-[var(--sp-slate-soft)] uppercase">
          Sailor B
          <select
            value={bId}
            onChange={(e) => setBId(e.target.value)}
            className="mt-1 min-h-11 w-full rounded-lg bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-3 py-2 text-base sm:text-sm text-[var(--sp-harbour-shadow)] font-medium outline-none focus:border-[var(--sp-harbour-teal)]"
          >
            <option value="">—</option>
            {ranked.map((s) => (
              <option key={s.id} value={s.id}>
                {s.name}
              </option>
            ))}
          </select>
        </label>
      </div>

      {loading && <p className="text-sm text-[var(--sp-slate-soft)]">Loading…</p>}
      {error && <p className="text-sm text-rose-600 font-medium">{error}</p>}

      {!loading && a && b && (
        <>
          {/* Mobile comparison cards */}
          <div className="md:hidden space-y-3">
            <div className="grid grid-cols-2 gap-3">
              {[a, b].map((sailor, idx) => (
                <div
                  key={sailor.id}
                  className="rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-3.5 shadow-xs space-y-2 min-w-0"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-[11px] font-bold uppercase text-[var(--sp-slate-soft)]">
                      {idx === 0 ? "Sailor A" : "Sailor B"}
                    </span>
                    <span className="text-xs font-black text-[var(--sp-racing-orange)]">
                      #{overallRankOnBoard(ranked, sailor.id) ?? "—"}
                    </span>
                  </div>
                  <Link
                    href={`/sailors/${sailor.handle}`}
                    className="block text-sm font-bold text-[var(--sp-harbour-shadow)] hover:text-[var(--sp-racing-orange)] leading-snug break-words"
                  >
                    {sailor.name}
                  </Link>
                  <div className="pt-1 border-t border-[var(--sp-cool-veil)] flex items-baseline justify-between gap-1">
                    <span className="text-[11px] font-semibold uppercase text-[var(--sp-slate-soft)]">
                      Best 3/5
                    </span>
                    <span className="text-lg font-black text-[var(--sp-harbour-shadow)] tabular-nums">
                      {sailor.overallScore}
                    </span>
                  </div>
                  <p className="text-[11px] text-[var(--sp-charcoal-slate)] truncate">
                    {sailor.fleet}
                    {sailor.nationalSquadStatus ? ` · ${sailor.nationalSquadStatus}` : ""}
                  </p>
                </div>
              ))}
            </div>

            <div className="rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] divide-y divide-[var(--sp-cool-veil)] shadow-xs overflow-hidden">
              {[0, 1, 2, 3, 4].map((i) => (
                <div key={i} className="p-3.5 space-y-2">
                  <div className="flex items-baseline justify-between gap-2">
                    <span className="text-xs font-bold uppercase text-[var(--sp-slate-soft)]">
                      R{i + 1}
                    </span>
                    <span className="text-[11px] font-semibold text-[var(--sp-slate-soft)] truncate max-w-[75%] text-right">
                      {a.regattaScores?.[i]?.regattaName ||
                        b.regattaScores?.[i]?.regattaName ||
                        "—"}
                    </span>
                  </div>
                  <div className="grid grid-cols-2 gap-2">
                    <div className="rounded-xl bg-[var(--sp-sailcloth)] px-3 py-2 flex items-center justify-between">
                      <span className="text-[11px] font-semibold text-[var(--sp-slate-soft)] truncate max-w-[60%]">
                        {a.name.split(" ")[0]}
                      </span>
                      <span className="font-mono text-sm font-bold text-[var(--sp-harbour-shadow)]">
                        {scoreCell(a.regattaScores?.[i])}
                      </span>
                    </div>
                    <div className="rounded-xl bg-[var(--sp-sailcloth)] px-3 py-2 flex items-center justify-between">
                      <span className="text-[11px] font-semibold text-[var(--sp-slate-soft)] truncate max-w-[60%]">
                        {b.name.split(" ")[0]}
                      </span>
                      <span className="font-mono text-sm font-bold text-[var(--sp-harbour-shadow)]">
                        {scoreCell(b.regattaScores?.[i])}
                      </span>
                    </div>
                  </div>
                </div>
              ))}
              <p className="px-3.5 py-2.5 text-[11px] text-[var(--sp-slate-soft)] bg-[var(--sp-sailcloth)]/30">
                * DNS · † Overseas commitment
              </p>
            </div>
          </div>

          <div className="hidden md:block min-w-0 max-w-full overflow-x-auto rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-xs">
          <table className="w-full text-sm text-left min-w-[560px]">
            <thead className="bg-[var(--sp-sailcloth)] text-[10px] uppercase text-[var(--sp-slate-soft)] font-semibold border-b border-[var(--sp-cool-veil)]">
              <tr>
                <th className="px-4 py-3">Metric</th>
                <th className="px-4 py-3">
                  <Link href={`/sailors/${a.handle}`} className="text-[var(--sp-harbour-shadow)] font-bold hover:text-[var(--sp-racing-orange)] normal-case text-sm">
                    {a.name}
                  </Link>
                </th>
                <th className="px-4 py-3">
                  <Link href={`/sailors/${b.handle}`} className="text-[var(--sp-harbour-shadow)] font-bold hover:text-[var(--sp-racing-orange)] normal-case text-sm">
                    {b.name}
                  </Link>
                </th>
              </tr>
            </thead>
            <tbody className="text-[var(--sp-charcoal-slate)]">
              <tr className="border-t border-[var(--sp-cool-veil)]">
                <td className="px-4 py-3 text-[var(--sp-slate-soft)] text-xs font-bold uppercase">Overall rank</td>
                <td className="px-4 py-3 font-black text-[var(--sp-racing-orange)]">
                  #{overallRankOnBoard(ranked, a.id) ?? "—"}
                </td>
                <td className="px-4 py-3 font-black text-[var(--sp-racing-orange)]">
                  #{overallRankOnBoard(ranked, b.id) ?? "—"}
                </td>
              </tr>
              <tr className="border-t border-[var(--sp-cool-veil)]">
                <td className="px-4 py-3 text-[var(--sp-slate-soft)] text-xs font-bold uppercase">Best 3 of 5</td>
                <td className="px-4 py-3 font-black text-[var(--sp-harbour-shadow)] text-lg">{a.overallScore}</td>
                <td className="px-4 py-3 font-black text-[var(--sp-harbour-shadow)] text-lg">{b.overallScore}</td>
              </tr>
              <tr className="border-t border-[var(--sp-cool-veil)]">
                <td className="px-4 py-3 text-[var(--sp-slate-soft)] text-xs font-bold uppercase">Fleet / squad</td>
                <td className="px-4 py-3">
                  {a.fleet}
                  {a.nationalSquadStatus ? ` · ${a.nationalSquadStatus}` : ""}
                </td>
                <td className="px-4 py-3">
                  {b.fleet}
                  {b.nationalSquadStatus ? ` · ${b.nationalSquadStatus}` : ""}
                </td>
              </tr>
              {[0, 1, 2, 3, 4].map((i) => (
                <tr key={i} className="border-t border-[var(--sp-cool-veil)]">
                  <td className="px-4 py-3 text-[var(--sp-slate-soft)] text-xs font-bold uppercase">
                    R{i + 1}
                    <span className="block normal-case font-semibold text-[10px] text-[var(--sp-slate-soft)] max-w-[10rem] truncate">
                      {a.regattaScores?.[i]?.regattaName ||
                        b.regattaScores?.[i]?.regattaName ||
                        "—"}
                    </span>
                  </td>
                  <td className="px-4 py-3 font-mono font-medium">
                    {scoreCell(a.regattaScores?.[i])}
                  </td>
                  <td className="px-4 py-3 font-mono font-medium">
                    {scoreCell(b.regattaScores?.[i])}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          <p className="px-4 py-2 text-[11px] text-[var(--sp-slate-soft)] border-t border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)]/30">
            * DNS · † Overseas commitment
          </p>
          </div>
        </>
      )}

      {!loading && (!a || !b) && ranked.length > 0 && (
        <p className="text-sm text-slate-500">Select two sailors to compare.</p>
      )}
    </div>
  );
}

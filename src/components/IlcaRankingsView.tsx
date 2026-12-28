"use client";

import { RankingScenarioNotice } from "@/components/RankingScenarioNotice";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import Link from "next/link";
import {
  type IlcaBoatClass,
  type IlcaIntakeKind,
  type IlcaRankedSailor,
  reRankIlcaWithExcluded,
  selectIlca4NationalSquad,
  squadReasonLabel,
} from "@/lib/ilcaRanking";
import { Trophy, Calendar, RefreshCw, Filter, RotateCcw, Lock } from "lucide-react";
import { trackClientUsage } from "@/lib/clientUsage";
import { bestThreeSelectedIndexes } from "@/lib/bestThreeSelection";
import { formatRankingMonthYear, formatYmdInSg } from "@/lib/datesSg";
import { knownBirthYearLabel } from "@/lib/age";
import { mobileRegattaBadge } from "@/components/FleetRankingsView";
import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import { useAccountOptional } from "@/components/AccountProvider";

const ILCA_INTAKE_MIN_YEAR = 2024;

/**
 * Competition halves to offer in the standings picker, newest first.
 * The current half is always included. Earlier halves go back to 2024.
 * Future halves are omitted: a January intake year is the year after its
 * Jul–Dec competition window, and must not be treated as a competition year.
 */
export function getIlcaIntakeOptions(now = new Date()): Array<{
  kind: IlcaIntakeKind;
  year: number;
  label: string;
}> {
  const sgYmd = formatYmdInSg(now);
  let year = Number(sgYmd.slice(0, 4));
  const month = Number(sgYmd.slice(5, 7));
  let half: "Jul-Dec" | "Jan-Jun" = month >= 7 ? "Jul-Dec" : "Jan-Jun";
  const list: Array<{ kind: IlcaIntakeKind; year: number; label: string }> = [];

  while (year >= ILCA_INTAKE_MIN_YEAR) {
    if (half === "Jul-Dec") {
      list.push({
        kind: "january",
        year: year + 1,
        label: `Jul – Dec ${year}`,
      });
      half = "Jan-Jun";
    } else {
      list.push({
        kind: "july",
        year,
        label: `Jan – Jun ${year}`,
      });
      half = "Jul-Dec";
      year -= 1;
    }
  }
  return list;
}

export const ILCA_INTAKE_OPTIONS = getIlcaIntakeOptions();

type Props = {
  boatClass?: IlcaBoatClass;
  initialRanked: IlcaRankedSailor[];
  initialIntakeKind: IlcaIntakeKind;
  initialIntakeYear: number;
  initialLabel: string;
  initialAsOf: string;
};

function regattaDisplayName(name: string | undefined | null, idx: number): string {
  if (!name || !String(name).trim()) return `R${idx + 1}`;
  return String(name).trim();
}

function scoreCell(points: number | undefined, isDns?: boolean) {
  if (points == null || !Number.isFinite(points)) return "—";
  if (isDns) return "0*";
  return String(points);
}

function intakePeriodLabel(kind: IlcaIntakeKind, year: number) {
  return kind === "january" ? `Jul – Dec ${year - 1}` : `Jan – Jun ${year}`;
}

/**
 * Public ILCA 4 standings — same layout language as Optimist Gold/Silver.
 * Board is computed on the server (cached); intake switches hit /api/rankings.
 */
export function IlcaRankingsView({
  boatClass = "ILCA 4",
  initialRanked,
  initialIntakeKind,
  initialIntakeYear,
  initialAsOf,
}: Props) {
  const now = new Date();
  const y = now.getFullYear();
  const acct = useAccountOptional();
  const isLoggedIn = Boolean(acct?.email);
  const accountReady = acct ? acct.ready : true;

  const [selectedPeriod, setSelectedPeriod] = useState({
    kind: initialIntakeKind,
    year: initialIntakeYear,
  });
  // Keep the period/cutoff attached to the rows, even while another period loads.
  const [board, setBoard] = useState({
    intakeKind: initialIntakeKind,
    intakeYear: initialIntakeYear,
    ranked: initialRanked,
    asOf: initialAsOf,
  });
  const { intakeKind, intakeYear, ranked, asOf } = board;
  const displayedLabel = intakePeriodLabel(intakeKind, intakeYear);
  const selectedLabel = intakePeriodLabel(selectedPeriod.kind, selectedPeriod.year);
  const [genderFilter, setGenderFilter] = useState<"all" | "M" | "F">("all");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const intakeOptions = useMemo(() => getIlcaIntakeOptions(new Date()), []);
  const [excluded, setExcluded] = useState<Set<string>>(new Set());
  const activeRequest = useRef<AbortController | null>(null);

  useEffect(() => () => {
    const request = activeRequest.current;
    activeRequest.current = null;
    request?.abort();
  }, []);

  const toggleExclude = (regattaId: string) => {
    setExcluded((prev) => {
      const next = new Set(prev);
      if (next.has(regattaId)) next.delete(regattaId);
      else next.add(regattaId);
      return next;
    });
  };

  const loadBoard = useCallback(async (kind: IlcaIntakeKind, year: number) => {
    const previousRequest = activeRequest.current;
    const request = new AbortController();
    activeRequest.current = request;
    previousRequest?.abort();
    // Cancellation alone is insufficient if a response/body already completed.
    const isCurrentRequest = () => activeRequest.current === request && !request.signal.aborted;
    setLoading(true);
    setError(null);
    try {
      const fleetParam = boatClass.replace(/\s+/g, "");
      const res = await fetch(
        `/api/rankings?fleet=${encodeURIComponent(fleetParam)}&intake=${encodeURIComponent(kind)}&year=${year}`,
        { credentials: "same-origin", signal: request.signal }
      );
      if (!isCurrentRequest()) return;
      const data = (await res.json()) as {
        error?: string;
        unavailable?: boolean;
        ranked?: IlcaRankedSailor[];
        label?: string;
        asOf?: string;
      };
      if (!isCurrentRequest()) return;
      if (!res.ok || data.unavailable) {
        throw new Error(data.error || "Rankings are temporarily unavailable");
      }
      if (!Array.isArray(data.ranked) || typeof data.asOf !== "string" || !data.asOf.trim()) {
        throw new Error("Rankings response is incomplete. Please try again.");
      }
      setBoard({ intakeKind: kind, intakeYear: year, ranked: data.ranked, asOf: data.asOf });
      setExcluded(new Set());
    } catch (e) {
      if (isCurrentRequest()) {
        setError(e instanceof Error ? e.message : "Could not load rankings");
      }
    } finally {
      if (isCurrentRequest()) {
        setLoading(false);
        activeRequest.current = null;
      }
    }
  }, [boatClass]);

  const rankingBase = useMemo(() => {
    if (excluded.size === 0) return ranked;
    return reRankIlcaWithExcluded(ranked, excluded);
  }, [ranked, excluded]);

  const projectedSquad = useMemo(() => {
    if (boatClass !== "ILCA 4") return [];
    return selectIlca4NationalSquad(rankingBase);
  }, [boatClass, rankingBase]);

  const projectedSquadMap = useMemo(() => {
    const map = new Map<string, (typeof projectedSquad)[number]>();
    for (const p of projectedSquad) {
      map.set(p.sailorId, p);
    }
    return map;
  }, [projectedSquad]);

  const displayRanked = useMemo(() => {
    if (genderFilter === "all") return rankingBase.map((s, i) => ({ ...s, displayRank: i + 1 }));
    return rankingBase
      .filter((s) => s.gender === genderFilter)
      .map((s, i) => ({ ...s, displayRank: i + 1 }));
  }, [rankingBase, genderFilter]);

  const eventSlots = useMemo(() => {
    const r0 = ranked[0];
    return r0 ? r0.eventScores : [];
  }, [ranked]);

  const excludedIndexes = useMemo(() => {
    const set = new Set<number>();
    eventSlots.forEach((slot, idx) => {
      if (excluded.has(slot.regattaId)) {
        set.add(idx);
      }
    });
    return set;
  }, [eventSlots, excluded]);

  const latestResultDate = useMemo(
    () =>
      eventSlots
        .map((event) => event.date)
        .filter(Boolean)
        .sort()
        .at(-1),
    [eventSlots]
  );

  const pointsFor = (r: IlcaRankedSailor, regattaId: string) => {
    const e = r.eventScores.find((x) => x.regattaId === regattaId);
    if (!e) return { points: undefined as number | undefined, isDns: true };
    return { points: e.points, isDns: e.isDns };
  };

  return (
    <div className="print-rankings mx-auto w-full max-w-7xl min-w-0 px-3 sm:px-6 lg:px-8 pt-4 pb-8 sm:pt-6 sm:pb-10 space-y-4 sm:space-y-6 overflow-x-clip">
      {accountReady && !isLoggedIn && (
        <div className="rounded-xl border border-cool-veil bg-warm-white p-3.5 sm:p-4 flex flex-col md:flex-row md:items-center justify-between gap-3 no-print shadow-xs">
          <div className="flex items-start gap-2.5 min-w-0 flex-1">
            <span className="mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-harbour/10 text-harbour border border-harbour/20">
              <Lock className="h-3.5 w-3.5" />
            </span>
            <div className="min-w-0">
              <div className="flex flex-wrap items-center gap-2">
                <p className="text-sm font-bold text-charcoal leading-snug">
                  {boatClass === "ILCA 6"
                    ? "2027 ILCA 6 Selection Policies & National Squad"
                    : "Projected National Squad & 2026 Selection Trials"}
                </p>
                <span className="inline-flex items-center gap-1 text-[10px] font-bold text-harbour bg-harbour/10 px-2 py-0.5 rounded-full border border-harbour/20">
                  Sign in required
                </span>
              </div>
              <p className="text-[12px] text-slate-soft mt-0.5 leading-snug">
                {boatClass === "ILCA 6"
                  ? "View official 2027 SSF ILCA 6 selection criteria for Langkawi, China Camp, Kieler Woche, Youth Worlds, and Eastern Seaboard, or sign in for full squad tools."
                  : "Signed-in accounts can access projected Nat squad status and the 2026 Eastern Seaboard & Asian Open Selection Trials leaderboards, plus 2027 selection policies."}
              </p>
            </div>
          </div>
          <div className="flex flex-wrap items-center gap-2 sm:shrink-0 pl-10 md:pl-0">
            <Link
              href={boatClass === "ILCA 6" ? "/sg/ilca6/selection" : "/sg/ilca4/selection"}
              prefetch
              className="inline-flex items-center gap-1 rounded-full bg-sailcloth border border-cool-veil px-3 py-1.5 text-xs font-bold text-charcoal hover:bg-aqua-mist transition-colors"
            >
              <Trophy className="h-3 w-3 text-harbour" />
              <span>{boatClass === "ILCA 6" ? "2027 Selection Policies" : "Selection Trials"}</span>
              <span>→</span>
            </Link>
            <Link
              href={boatClass === "ILCA 6" ? "/login?next=%2Fsg%2Filca6" : "/login?next=%2Fsg%2Filca4"}
              className="inline-flex rounded-full bg-harbour px-3.5 py-1.5 text-xs font-bold text-white hover:bg-harbour-deep shadow-xs"
            >
              Log in or sign up
            </Link>
          </div>
        </div>
      )}

      {/* ILCA Class Switcher Tabs */}
      <div className="flex flex-wrap items-center gap-1 p-1 rounded-xl bg-warm-white border border-cool-veil shadow-xs w-fit no-print">
        <Link
          href="/sg/ilca4"
          className={`px-3.5 py-1.5 rounded-lg text-xs font-black transition-colors ${
            boatClass === "ILCA 4"
              ? "bg-harbour text-white shadow-xs"
              : "text-slate-800 hover:text-charcoal hover:bg-sailcloth font-bold"
          }`}
        >
          ILCA 4
        </Link>
        <Link
          href="/sg/ilca6"
          className={`px-3.5 py-1.5 rounded-lg text-xs font-black transition-colors ${
            boatClass === "ILCA 6"
              ? "bg-harbour text-white shadow-xs"
              : "text-slate-800 hover:text-charcoal hover:bg-sailcloth font-bold"
          }`}
        >
          ILCA 6
        </Link>
        <Link
          href="/sg/ilca7"
          className={`px-3.5 py-1.5 rounded-lg text-xs font-black transition-colors ${
            boatClass === "ILCA 7"
              ? "bg-harbour text-white shadow-xs"
              : "text-slate-800 hover:text-charcoal hover:bg-sailcloth font-bold"
          }`}
        >
          ILCA 7
        </Link>
        <span className="w-px h-4 bg-cool-veil mx-0.5" />
        <Link
          href="/sg/ilca/regattas"
          className="px-3.5 py-1.5 rounded-lg text-xs font-bold text-harbour hover:text-harbour-deep hover:bg-sailcloth transition-colors"
        >
          ILCA Regattas →
        </Link>
      </div>

      <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-3 sm:gap-4 no-print min-w-0">
        <div className="flex items-start gap-2.5 sm:gap-3 min-w-0">
          <span className="flex h-9 w-9 sm:h-10 sm:w-10 shrink-0 items-center justify-center rounded-xl bg-harbour/10 text-harbour border border-harbour/20">
            <Trophy className="h-4 w-4 sm:h-5 sm:w-5" />
          </span>
          <div className="min-w-0 flex-1">
            <p className="text-[10px] sm:text-xs font-bold text-harbour uppercase tracking-wider">
              SG {boatClass}
            </p>
            <h1 className="text-xl sm:text-3xl lg:text-4xl font-black text-charcoal tracking-tight break-words">
              National standings
            </h1>
            <p className="text-[11px] sm:text-sm text-slate-700 mt-1 leading-snug font-medium">
              Best 3 of last 5 · higher points are better · highlighted scores count · 1st = fleet
              size pts · * = DNS (0 pts)
            </p>
            {isLoggedIn && boatClass === "ILCA 4" && (
              <div className="mt-2.5 flex flex-wrap items-center gap-2">
                <Link
                  href="/sg/ilca4/selection"
                  prefetch
                  className="inline-flex items-center gap-1.5 rounded-full border border-harbour/30 bg-harbour/10 px-3 py-1 text-[11px] font-bold text-harbour hover:bg-harbour/20 transition-colors shadow-xs"
                >
                  <Trophy className="h-3 w-3 text-harbour" />
                  <span>Selection trials &amp; 2027 policies</span>
                  <span>→</span>
                </Link>
                {projectedSquad.length > 0 && (
                  <span className="inline-flex items-center gap-1.5 rounded-full border border-amber-300 bg-amber-100/90 px-3 py-1 text-[11px] font-bold text-amber-900 shadow-xs">
                    <span>{projectedSquad.length} Projected Nat Squad</span>
                  </span>
                )}
              </div>
            )}
            {boatClass === "ILCA 6" && (
              <div className="mt-2.5 flex flex-wrap items-center gap-2">
                <Link
                  href="/sg/ilca6/selection"
                  prefetch
                  className="inline-flex items-center gap-1.5 rounded-full border border-harbour/30 bg-harbour/10 px-3 py-1 text-[11px] font-bold text-harbour hover:bg-harbour/20 transition-colors shadow-xs"
                >
                  <Trophy className="h-3 w-3 text-harbour" />
                  <span>2027 Selection Policies</span>
                  <span>→</span>
                </Link>
              </div>
            )}
          </div>
        </div>
        <div className="flex flex-col sm:flex-row flex-wrap items-stretch sm:items-center gap-2.5 w-full lg:w-auto min-w-0">
          <div className="relative flex items-center min-w-0 w-full sm:w-auto">
            <Calendar className="absolute left-3.5 h-4 w-4 text-harbour pointer-events-none" />
            <select
              value={`${selectedPeriod.kind}|${selectedPeriod.year}`}
              onChange={(e) => {
                const [kind, year] = e.target.value.split("|");
                const nextKind = kind as IlcaIntakeKind;
                const nextYear = Number(year) || y;
                setSelectedPeriod({ kind: nextKind, year: nextYear });
                trackClientUsage("ranking_period_change", "/sg/ilca4", {
                  fleet: "ILCA4",
                  intake: nextKind,
                  year: nextYear,
                });
                void loadBoard(nextKind, nextYear);
              }}
              className="flex-1 sm:flex-none min-w-0 w-full sm:w-auto max-w-full rounded-xl bg-warm-white border border-cool-veil pl-10 pr-8 py-2 text-xs sm:text-sm text-charcoal font-semibold cursor-pointer hover:border-harbour/40 focus:border-harbour focus:outline-none focus:ring-1 focus:ring-harbour/30 transition-all shadow-sm"
              aria-label={`Select ${boatClass} intake period`}
            >
              {intakeOptions.map((opt) => (
                <option
                  key={`${opt.kind}-${opt.year}`}
                  value={`${opt.kind}|${opt.year}`}
                  className="bg-warm-white text-charcoal"
                >
                  {opt.label}
                </option>
              ))}
            </select>
          </div>
          <div className="relative flex items-center min-w-0 w-full sm:w-auto">
            <Filter className="absolute left-3 h-3.5 w-3.5 text-slate-soft pointer-events-none" />
            <select
              value={genderFilter}
              onChange={(e) =>
                setGenderFilter(e.target.value as "all" | "M" | "F")
              }
              className="min-w-0 w-full sm:w-auto rounded-xl bg-warm-white border border-cool-veil pl-8 pr-8 py-2 text-xs sm:text-sm text-charcoal font-semibold cursor-pointer hover:border-harbour/40 focus:border-harbour focus:outline-none focus:ring-1 focus:ring-harbour/30 transition-all shadow-sm"
              aria-label="Filter by gender"
            >
              <option value="all" className="bg-warm-white text-charcoal">
                All genders
              </option>
              <option value="M" className="bg-warm-white text-charcoal">
                Male
              </option>
              <option value="F" className="bg-warm-white text-charcoal">
                Female
              </option>
            </select>
          </div>
        </div>
      </div>

      <p role="status" aria-label="Rankings update" aria-live="polite" aria-atomic="true" className="text-[11px] text-harbour font-medium flex items-center gap-2">
        {loading ? (
          <>
            <RefreshCw className="h-3 w-3 shrink-0 animate-spin" aria-hidden="true" />
            <span>
              Updating standings for {selectedLabel}… Showing {displayedLabel} standings (cutoff {asOf}) until the update succeeds.
            </span>
          </>
        ) : (
          <span>Showing {displayedLabel} standings · Cutoff {asOf}.</span>
        )}
      </p>
      {ranked.length > 0 && (
        <p className="text-[11px] font-semibold text-slate-700">
          {latestResultDate ? `Results through ${latestResultDate} · ` : ""}
          Source: published regatta results reviewed before import
        </p>
      )}
      {error && (
        <div className="space-y-2 no-print">
          <p role="alert" className="text-[11px] text-rose-600 font-semibold">
            Could not load {selectedLabel} standings: {error} Still showing {displayedLabel} standings (cutoff {asOf}).
          </p>
          <button
            type="button"
            onClick={() => void loadBoard(selectedPeriod.kind, selectedPeriod.year)}
            disabled={loading}
            aria-label={`Retry loading ${selectedLabel} standings`}
            className="inline-flex items-center gap-1 rounded-full border border-harbour/30 bg-harbour/10 px-3 py-1.5 text-xs font-bold text-harbour hover:bg-harbour/20 transition-colors"
          >
            <RefreshCw className="h-3 w-3" aria-hidden="true" />
            Retry standings
          </button>
        </div>
      )}

      {genderFilter !== "all" && (
        <p className="text-[11px] text-amber-900 bg-amber-50 border border-amber-200 p-2 rounded-lg font-bold no-print">
          Showing {displayRanked.length} of {rankingBase.length} sailors ·{" "}
          {genderFilter === "M" ? "Male" : "Female"}. Rank # restarts within
          this filter.
        </p>
      )}

      <RankingScenarioNotice excludedCount={excluded.size} onReset={() => setExcluded(new Set())} />

      {/* Scoring events & what-if regatta exclusion toggles */}
      {eventSlots.length > 0 && (
        <div className="w-full max-w-full min-w-0 no-print">
          <div className="rounded-xl border border-cool-veil bg-warm-white px-2.5 sm:px-4 py-2 sm:py-3 space-y-2 min-w-0 shadow-sm">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-1.5 sm:gap-2 min-w-0">
              <p className="text-[11px] font-black text-charcoal uppercase tracking-wider">
                Scoring events — R1 oldest · R{eventSlots.length} newest (last{" "}
                {eventSlots.length} ranking regattas)
              </p>
              <div className="flex items-center gap-2 min-w-0 flex-wrap">
                <p className="text-[11px] text-slate-700 font-semibold hidden md:block">
                  Uncheck a regatta to exclude it from Best 3 of 5
                </p>
                {excluded.size > 0 && (
                  <button
                    type="button"
                    onClick={() => setExcluded(new Set())}
                    className="inline-flex items-center gap-1 rounded-full border border-amber-300 bg-amber-100 px-2.5 py-1 text-[10px] font-bold text-amber-900 shrink-0 cursor-pointer hover:bg-amber-200 transition-colors shadow-xs"
                  >
                    <RotateCcw className="h-3 w-3" />
                    Reset ({excluded.size})
                  </button>
                )}
              </div>
            </div>

            {/* Mobile: Tap button strip */}
            <div className="md:hidden w-full min-w-0 space-y-1.5">
              <div className="flex items-center justify-between text-[11px] text-slate-700 font-medium">
                <span className="text-[10px] uppercase font-bold text-slate-700 tracking-wider">
                  Tap event to include/exclude
                </span>
                {excluded.size > 0 && (
                  <button
                    type="button"
                    onClick={() => setExcluded(new Set())}
                    className="inline-flex items-center gap-1 text-[10px] font-bold text-amber-900 hover:text-amber-800"
                  >
                    <RotateCcw className="h-2.5 w-2.5" />
                    Reset ({excluded.size})
                  </button>
                )}
              </div>
              <div className="grid grid-cols-5 gap-1 w-full min-w-0">
                {eventSlots.map((ev, idx) => {
                  const off = excluded.has(ev.regattaId);
                  const badge = mobileRegattaBadge(ev.regattaName, idx);
                  const monthYear = formatRankingMonthYear(ev.date);
                  return (
                    <button
                      key={ev.regattaId}
                      type="button"
                      onClick={() => toggleExclude(ev.regattaId)}
                      className={`min-w-0 w-full rounded-lg border px-1 py-1.5 text-center transition-all cursor-pointer active:scale-95 ${
                        off
                          ? "bg-rose-950/30 border-rose-500/40 text-rose-300 opacity-60 line-through"
                          : "bg-sailcloth border-cool-veil text-charcoal"
                      }`}
                      title={`${off ? "Include" : "Exclude"} ${ev.regattaName}`}
                    >
                      <div className="flex items-center justify-center gap-1">
                        <span className="text-[9px] font-black text-harbour">
                          R{idx + 1}
                        </span>
                      </div>
                      <p className="text-[10px] font-bold truncate leading-tight mt-0.5 text-charcoal">
                        {badge}
                      </p>
                      {monthYear && (
                        <p className="text-[9px] font-semibold leading-none text-slate-700 mt-0.5">
                          {monthYear}
                        </p>
                      )}
                      {off && (
                        <p className="text-[8px] font-extrabold text-rose-600 uppercase tracking-tighter mt-0.5 no-underline">
                          EXCL
                        </p>
                      )}
                    </button>
                  );
                })}
              </div>
            </div>

            {/* Desktop: Checkbox grid */}
            <div className="hidden md:grid grid-cols-5 gap-2">
              {eventSlots.map((ev, idx) => {
                const off = excluded.has(ev.regattaId);
                const monthYear = formatRankingMonthYear(ev.date);
                return (
                  <label
                    key={ev.regattaId}
                    className={`rounded-lg border px-2.5 py-2 min-h-[3.25rem] flex flex-col gap-1 transition-all cursor-pointer hover:border-harbour/40 ${
                      off
                        ? "bg-rose-50/70 border-rose-300 opacity-60"
                        : "bg-sailcloth border-cool-veil"
                    }`}
                  >
                    <div className="flex items-start justify-between gap-1">
                      <p className="text-[11px] font-black text-harbour">R{idx + 1}</p>
                      <input
                        type="checkbox"
                        checked={!off}
                        onChange={() => toggleExclude(ev.regattaId)}
                        className="mt-0.5 h-3.5 w-3.5 rounded border-cool-veil text-harbour focus:ring-harbour cursor-pointer"
                        title={off ? "Include in Best 3 of 5" : "Exclude from Best 3 of 5"}
                      />
                    </div>
                    <p
                      className="text-[11px] font-bold text-charcoal leading-snug line-clamp-2"
                      title={`${ev.regattaName} · ${ev.date} · fleet ${ev.fleetSize}`}
                    >
                      {regattaDisplayName(ev.regattaName, idx)}
                    </p>
                    <p className="text-[10px] sm:text-[11px] font-bold text-slate-700 tabular-nums">
                      {monthYear ? `${monthYear} · ` : ""}n={ev.fleetSize}
                    </p>
                  </label>
                );
              })}
              {Array.from({ length: Math.max(0, 5 - eventSlots.length) }).map(
                (_, i) => (
                  <div
                    key={`empty-${i}`}
                    className="min-w-0 rounded-lg border border-cool-veil bg-sailcloth px-1 py-1.5 text-center opacity-40"
                  >
                    <p className="text-[9px] font-black text-slate-600">
                      R{eventSlots.length + i + 1}
                    </p>
                    <p className="text-[8px] text-slate-600">—</p>
                  </div>
                )
              )}
            </div>


          </div>
        </div>
      )}

      {displayRanked.length === 0 && !loading && (
        <p className="text-sm text-slate-soft">
          No {boatClass} ranking results for listed sailors on or before {asOf}.
          Import {boatClass} regattas to view standings.
        </p>
      )}

      {/* Mobile Card List */}
      <div role="region" aria-label={`${boatClass} standings for ${displayedLabel}, cutoff ${asOf}`} aria-busy={loading} className="md:hidden space-y-2.5 no-print w-full max-w-full min-w-0">
        {displayRanked.map((s) => {
          const handle = s.handle;
          const born = knownBirthYearLabel(s.birthYear);
          const selectedIndexes = bestThreeSelectedIndexes(
            eventSlots.map((event) => pointsFor(s, event.regattaId).points),
            { higherIsBetter: true, excludedIndexes }
          );
          const squadPick = projectedSquadMap.get(s.sailorId);
          return (
            <div
              key={s.sailorId}
              className="w-full max-w-full min-w-0 rounded-2xl p-3 border border-cool-veil bg-warm-white space-y-2.5 shadow-xs"
            >
              <div className="flex items-start justify-between gap-2 min-w-0">
                <div className="min-w-0 flex-1">
                  <div className="flex items-center gap-2 min-w-0">
                    <RankMedalBadge
                      rank={s.displayRank}
                      className="w-6 shrink-0"
                      nonPodiumClassName="font-mono font-bold text-slate-700 text-sm shrink-0 tabular-nums w-6 text-center"
                    />
                    {handle ? (
                      <Link
                        href={`/sailors/${handle}`}
                        className="font-black text-charcoal hover:text-harbour text-[15px] leading-snug break-words min-w-0"
                      >
                        {s.name}
                      </Link>
                    ) : (
                      <span className="font-black text-charcoal text-[15px] leading-snug break-words min-w-0">
                        {s.name}
                      </span>
                    )}
                  </div>
                  <p className="text-[11px] text-slate-700 font-medium mt-1">
                    {[s.gender || "—", born ? `Born ${born}` : null]
                      .filter(Boolean)
                      .join(" · ")}
                  </p>
                </div>
                <div className="text-right shrink-0 pl-1">
                  <p className="text-[9px] text-slate-700 uppercase font-black tracking-wide">
                    Best 3
                  </p>
                  <p className="font-black text-charcoal text-lg tabular-nums leading-none mt-0.5">
                    {s.totalPoints}
                  </p>
                </div>
              </div>

              {/* Regatta Scores Strip */}
              <div className="grid grid-cols-5 gap-1.5 w-full min-w-0">
                {Array.from({ length: 5 }).map((_, idx) => {
                  const ev = eventSlots[idx];
                  if (!ev) {
                    return (
                      <div
                        key={`pad-${idx}`}
                        className="min-w-0 rounded-lg border border-cool-veil bg-sailcloth/30 px-1 py-1.5 flex flex-col justify-between text-center opacity-40"
                      >
                        <p className="text-[8px] text-slate-600 font-black">
                          R{idx + 1}
                        </p>
                        <p className="text-[13px] font-mono text-slate-600 my-0.5">—</p>
                        <span className="text-[7.5px] text-slate-700 leading-none py-0.5">—</span>
                      </div>
                    );
                  }
                  const isRegattaExcluded = excluded.has(ev.regattaId);
                  const { points, isDns } = pointsFor(s, ev.regattaId);
                  const selected = selectedIndexes.has(idx);
                  const badge = mobileRegattaBadge(ev.regattaName, idx);
                  const hasScore = points != null && Number.isFinite(points);
                  const isCounted = selected && hasScore && !isRegattaExcluded;
                  const isDropped = (!selected || isRegattaExcluded) && hasScore;
                  return (
                    <div
                      key={ev.regattaId}
                      data-best-three-selected={selected || undefined}
                      className={`min-w-0 rounded-lg border px-1 py-1.5 flex flex-col justify-between text-center transition-all ${
                        isRegattaExcluded
                          ? "border-rose-300 bg-rose-50/60 opacity-60"
                          : isCounted
                            ? "border-harbour/40 bg-aqua-mist/50 ring-1 ring-harbour/30 shadow-xs"
                            : isDropped
                              ? "border-cool-veil bg-sailcloth/40 opacity-70"
                              : "border-cool-veil bg-sailcloth"
                      }`}
                      title={`${ev.regattaName}${selected ? " · counts toward Best 3 of 5" : ""}${isRegattaExcluded ? " (regatta excluded)" : ""}`}
                    >
                      <div className="flex items-center justify-center gap-0.5 text-[8px] leading-tight font-bold truncate">
                        <span className="text-harbour font-black">R{idx + 1}</span>
                        <span className="text-slate-400">·</span>
                        <span className="text-slate-soft truncate">{badge}</span>
                      </div>

                      <div className={`my-0.5 text-[13px] font-mono tabular-nums leading-tight ${
                        isCounted
                          ? "text-charcoal font-black text-[14px]"
                          : isDropped
                            ? "text-slate-400 font-semibold line-through decoration-slate-400"
                            : "text-slate-soft font-medium"
                      }`}>
                        {selected && <span className="sr-only">Selected score: </span>}
                        {scoreCell(points, isDns)}
                      </div>

                      <div>
                        {isRegattaExcluded ? (
                          <span className="inline-block text-[7.5px] font-bold uppercase tracking-wider text-rose-600 leading-none py-0.5">
                            Excl
                          </span>
                        ) : isCounted ? (
                          <span className="inline-flex items-center justify-center text-[7.5px] font-black uppercase tracking-wider text-harbour bg-harbour/15 border border-harbour/25 rounded px-1 py-0.5 leading-none w-full">
                            ★ Count
                          </span>
                        ) : isDropped ? (
                          <span className="inline-block text-[7.5px] font-medium uppercase tracking-wider text-slate-soft leading-none py-0.5">
                            Drop
                          </span>
                        ) : (
                          <span className="inline-block text-[7.5px] text-slate-400 leading-none py-0.5">
                            —
                          </span>
                        )}
                      </div>
                    </div>
                  );
                })}
              </div>

              {/* Projected Squad Footer in mobile card */}
              <div className="pt-2 border-t border-cool-veil flex items-center justify-between text-[11px]">
                <span className="text-slate-soft text-[10px] font-bold uppercase tracking-wider">
                  Proj. Nat:
                </span>
                {isLoggedIn ? (
                  squadPick ? (
                    <span className="inline-flex items-center rounded-full bg-amber-100 border border-amber-300 px-2 py-0.5 text-[10px] font-bold text-amber-900">
                      {squadReasonLabel(squadPick.reason)}
                    </span>
                  ) : (
                    <span className="text-slate-soft/60 text-[11px]">—</span>
                  )
                ) : (
                  <Link
                    href="/login"
                    className="inline-flex items-center gap-1 text-[10px] text-harbour font-semibold hover:underline"
                  >
                    <Lock className="h-2.5 w-2.5" />
                    Sign in to view
                  </Link>
                )}
              </div>
            </div>
          );
        })}
      </div>

      {/* Desktop Table View */}
      <div role="region" aria-label={`${boatClass} standings for ${displayedLabel}, cutoff ${asOf}`} aria-busy={loading} className="hidden md:block rounded-2xl border border-cool-veil bg-warm-white overflow-hidden w-full max-w-full min-w-0 shadow-xs">
        <div className="overflow-x-auto max-w-full">
          <table className="w-full text-left text-sm min-w-[760px] border-collapse">
            <thead className="text-[11px] text-charcoal uppercase tracking-wider font-black">
              <tr>
                <th className="sticky top-0 z-20 px-4 lg:px-5 py-3.5 w-12 bg-aqua-mist border-b border-cool-veil text-charcoal font-black">
                  #
                </th>
                <th className="sticky top-0 z-20 px-4 lg:px-5 py-3.5 bg-aqua-mist border-b border-cool-veil text-charcoal font-black">
                  Sailor
                </th>
                <th className="sticky top-0 z-20 px-3 py-3.5 text-center bg-aqua-mist border-b border-cool-veil text-charcoal font-black">
                  Gender
                </th>
                <th className="sticky top-0 z-20 px-3 py-3.5 text-center bg-aqua-mist border-b border-cool-veil text-charcoal font-black">
                  Birth year
                </th>
                {Array.from({ length: 5 }).map((_, idx) => {
                  const ev = eventSlots[idx];
                  const off = ev ? excluded.has(ev.regattaId) : false;
                  const monthYear = ev ? formatRankingMonthYear(ev.date) : null;
                  return (
                    <th
                      key={ev?.regattaId || `r${idx}`}
                      className={`sticky top-0 z-20 px-2.5 py-2.5 text-center bg-aqua-mist border-b border-cool-veil min-w-[7.5rem] max-w-[12rem] ${off ? "opacity-50" : ""}`}
                      title={
                        ev
                          ? `${ev.regattaName} · ${ev.date} · fleet ${ev.fleetSize}${off ? " (Excluded)" : ""}`
                          : `R${idx + 1}`
                      }
                    >
                      <span className="block text-harbour font-black normal-case tracking-normal">
                        R{idx + 1} {off && <span className="text-[9px] text-rose-600 uppercase tracking-tight font-extrabold">(Excl)</span>}
                      </span>
                      <span className="block text-[10px] font-bold text-charcoal normal-case tracking-normal leading-snug mt-0.5 whitespace-normal break-words">
                        {ev ? regattaDisplayName(ev.regattaName, idx) : "—"}
                      </span>
                      {monthYear && (
                        <span className="block text-[9px] font-bold text-slate-700 normal-case tracking-normal mt-0.5">
                          {monthYear}
                        </span>
                      )}
                    </th>
                  );
                })}
                <th className="sticky top-0 z-20 px-4 lg:px-5 py-3.5 text-center bg-aqua-mist border-b border-cool-veil text-charcoal font-black">
                  Best 3 of 5
                </th>
                <th className="sticky top-0 z-20 px-3 py-3.5 text-center bg-aqua-mist border-b border-cool-veil text-charcoal font-black">
                  {isLoggedIn ? (
                    <span title="Projected National Junior Training Squad selection based on current ranking and eligibility criteria">
                      Proj. Squad
                    </span>
                  ) : (
                    <span className="inline-flex items-center justify-center gap-1 text-slate-700 font-bold" title="Sign in to view projected squad status">
                      <Lock className="h-3 w-3 text-harbour" />
                      <span>Proj. Squad</span>
                    </span>
                  )}
                </th>
              </tr>
            </thead>
            <tbody>
              {displayRanked.map((s) => {
                const handle = s.handle;
                const selectedIndexes = bestThreeSelectedIndexes(
                  eventSlots.map((event) =>
                    pointsFor(s, event.regattaId).points
                  ),
                  { higherIsBetter: true, excludedIndexes }
                );
                const squadPick = projectedSquadMap.get(s.sailorId);
                return (
                  <tr
                    key={s.sailorId}
                    className="border-t border-cool-veil hover:bg-sailcloth/30"
                  >
                    <td className="px-4 lg:px-5 py-3.5">
                      <RankMedalBadge
                        rank={s.displayRank}
                        nonPodiumClassName="font-mono font-bold text-slate-700"
                      />
                    </td>
                    <td className="px-4 lg:px-5 py-3.5">
                      {handle ? (
                        <Link
                          href={`/sailors/${handle}`}
                          className="font-bold text-charcoal hover:text-harbour"
                        >
                          {s.name}
                        </Link>
                      ) : (
                        <span className="font-bold text-charcoal">{s.name}</span>
                      )}
                    </td>
                    <td className="px-3 py-3.5 text-center text-slate-700 font-semibold">
                      {s.gender || "—"}
                    </td>
                    <td className="px-3 py-3.5 text-center font-mono text-slate-700 font-semibold">
                      {knownBirthYearLabel(s.birthYear)}
                    </td>
                    {Array.from({ length: 5 }).map((_, idx) => {
                      const ev = eventSlots[idx];
                      if (!ev) {
                        return (
                          <td
                            key={`empty-${idx}`}
                            className="px-3 py-3.5 text-center text-slate-400"
                          >
                            —
                          </td>
                        );
                      }
                      const isRegattaExcluded = excluded.has(ev.regattaId);
                      const { points, isDns } = pointsFor(s, ev.regattaId);
                      const selected = selectedIndexes.has(idx);
                      return (
                        <td
                          key={ev.regattaId}
                          data-best-three-selected={selected || undefined}
                          className={`px-3 py-3.5 text-center font-mono text-xs ${
                            isRegattaExcluded
                              ? "opacity-40 line-through text-slate-400 bg-rose-50/40"
                              : selected
                                ? "bg-aqua-mist font-black text-harbour shadow-[inset_0_0_0_1px_rgba(10,85,87,0.2)]"
                                : "font-semibold text-slate-700"
                          }`}
                          title={
                            isRegattaExcluded
                              ? `${ev.regattaName} · (Excluded from ranking)`
                              : isDns
                                ? `${ev.regattaName} · DNS${selected ? " · counts toward Best 3 of 5" : ""}`
                                : `${ev.regattaName} · ${points} pts${selected ? " · counts toward Best 3 of 5" : ""}`
                          }
                        >
                          {selected && !isRegattaExcluded && <span className="sr-only">Selected score: </span>}
                          {scoreCell(points, isDns)}
                        </td>
                      );
                    })}
                    <td className="px-4 lg:px-5 py-3.5 text-center font-black text-charcoal text-base">
                      {s.totalPoints}
                    </td>
                    <td className="px-3 py-3.5 text-center">
                      {isLoggedIn ? (
                        squadPick ? (
                          <span
                            className="inline-flex items-center rounded-full bg-amber-100 border border-amber-300 px-2 py-0.5 text-[10px] font-bold text-amber-900 whitespace-nowrap"
                            title={`Rank #${squadPick.rankingPosition} · ${squadReasonLabel(squadPick.reason)}`}
                          >
                            {squadReasonLabel(squadPick.reason)}
                          </span>
                        ) : (
                          <span className="text-slate-soft/50 text-xs">—</span>
                        )
                      ) : (
                        <Link
                          href="/login"
                          className="inline-flex items-center gap-1 text-[10px] text-slate-soft hover:text-harbour transition-colors"
                          title="Sign in to view projected squad status"
                        >
                          <Lock className="h-2.5 w-2.5" />
                          <span>Sign in</span>
                        </Link>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
        <p className="px-4 py-3 text-[11px] text-slate-soft border-t border-cool-veil bg-sailcloth leading-relaxed">
          <strong className="text-charcoal">Scoring &amp; Standings:</strong> High Ranking Points apply: in a fleet of N, 1st earns N points, 2nd earns N−1, and * = DNS (0 pts). R1–R5 show up to the last 5 ranking regattas on or before the cutoff (R1 oldest). Best 3 of 5 is the sum of the three highest scores (highlighted in aqua; higher total is better).{boatClass === "ILCA 4" ? " Projected National Junior Training Squad (NJTS) status is computed according to the Singapore ILCA 4 Ranking System criteria (top 25 overall, age ≤ 17, gender/age quotas)." : ""}
        </p>
      </div>
    </div>
  );
}

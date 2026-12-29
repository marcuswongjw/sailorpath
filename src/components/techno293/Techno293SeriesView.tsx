"use client";

import { useState, useMemo } from "react";
import {
  Trophy,
  Calendar,
  Search,
  Sparkles,
} from "lucide-react";
import { normalizeTechno293Category, type Techno293Regatta } from "@/lib/techno293";
import {
  calculateTechno293SeriesResults,
  OFFICIAL_TECHNO293_DIVISIONS,
  isTechno293SailorInDivision,
  TECHNO293_SERIES_OPTIONS,
  latestTechno293SeriesKey,
  type Techno293SeriesResult,
  type Techno293DivisionId,
  type Techno293SeriesKey,
} from "@/lib/techno293Series";
import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import { BoardSeriesStandings } from "@/components/board/BoardSeriesStandings";

export function Techno293SeriesView({
  regattas,
  onSelectRound,
}: {
  regattas: Techno293Regatta[];
  onSelectRound?: (roundId: string) => void;
}) {
  const [selectedSeriesKey, setSelectedSeriesKey] = useState<Techno293SeriesKey>(
    latestTechno293SeriesKey(regattas)
  );

  const series: Techno293SeriesResult = useMemo(
    () => calculateTechno293SeriesResults(regattas, selectedSeriesKey),
    [regattas, selectedSeriesKey]
  );

  const [divisionFilter, setDivisionFilter] = useState<string>("all");
  const [searchQuery, setSearchQuery] = useState<string>("");

  const roundsWithRaces = useMemo(
    () => series.rounds.filter((rnd) => rnd.raceCount > 0),
    [series.rounds]
  );

  const filteredCompetitors = useMemo(() => {
    let list = series.competitors;

    if (divisionFilter !== "all") {
      list = list.filter((c) =>
        isTechno293SailorInDivision(c, divisionFilter as Techno293DivisionId)
      );
    }

    if (searchQuery.trim()) {
      const q = searchQuery.toLowerCase().trim();
      list = list.filter(
        (c) =>
          c.name.toLowerCase().includes(q) ||
          c.sailNumber.toLowerCase().includes(q) ||
          (c.club && c.club.toLowerCase().includes(q))
      );
    }

    return list;
  }, [series.competitors, divisionFilter, searchQuery]);

  const top3 = series.competitors.slice(0, 3);

  return (
    <div className="space-y-6">
      {/* Series Selection Switcher */}
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-2 p-1.5 rounded-2xl bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] shadow-xs">
          {TECHNO293_SERIES_OPTIONS.map((opt) => {
            const isSelected = selectedSeriesKey === opt.key;
            return (
              <button
                key={opt.key}
                type="button"
                onClick={() => {
                  setSelectedSeriesKey(opt.key);
                  setDivisionFilter("all");
                  setSearchQuery("");
                }}
                className={`px-3.5 py-2 rounded-xl text-xs font-bold transition-all flex items-center gap-2 ${
                  isSelected
                    ? "bg-[var(--sp-harbour-teal)] text-white font-black shadow-xs"
                    : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)] hover:bg-[var(--sp-sailcloth)]"
                }`}
              >
                <Trophy
                  className={`h-3.5 w-3.5 ${
                    isSelected ? "text-white" : "text-amber-500"
                  }`}
                />
                <span>{opt.shortName}</span>
              </button>
            );
          })}
        </div>
      </div>

      {/* Series Header Card */}
      <div className="relative overflow-hidden rounded-3xl bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] p-5 sm:p-7 shadow-xs">
        <div className="flex flex-col md:flex-row md:items-center justify-between gap-5">
          <div className="space-y-2">
            <div className="flex flex-wrap items-center gap-2">
              <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold bg-amber-100 text-amber-800 border border-amber-200 tracking-wide uppercase">
                <Sparkles className="h-3.5 w-3.5 text-amber-600" />
                Singapore Sailing Grand Prix Series
              </span>
              <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-[11px] font-bold bg-[var(--sp-aqua-mist)] text-[var(--sp-harbour-teal)] border border-[var(--sp-harbour-teal)]/30">
                Calculated standings
              </span>
            </div>
            <h2 className="text-2xl sm:text-3xl font-black text-[var(--sp-harbour-shadow)] tracking-tight flex items-center gap-3">
              <span>{series.seriesName}</span>
            </h2>
            {series.rounds.some((r) => r.status === "Upcoming" || r.raceCount === 0) && (
              <p className="text-xs text-[var(--sp-charcoal-slate)]">
                Includes completed rounds to date; upcoming rounds will update standings as results conclude.
              </p>
            )}
          </div>

          <div className="grid grid-cols-3 gap-2.5 sm:gap-3 shrink-0">
            <div className="bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] rounded-2xl p-3 text-center">
              <div className="text-xs text-[var(--sp-slate-soft)] font-medium">Completed</div>
              <div className="text-xl sm:text-2xl font-black text-[var(--sp-harbour-shadow)]">
                {series.totalRacesCompleted}
              </div>
              <div className="text-[13px] text-[var(--sp-slate-soft)]">Races Sailed</div>
            </div>

            <div className="bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] rounded-2xl p-3 text-center">
              <div className="text-xs text-[var(--sp-slate-soft)] font-medium">Discards</div>
              <div className="text-xl sm:text-2xl font-black text-[var(--sp-harbour-teal)]">
                {series.discardsApplied}
              </div>
              <div className="text-[13px] text-[var(--sp-slate-soft)]">Worst Dropped</div>
            </div>

            <div className="bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] rounded-2xl p-3 text-center">
              <div className="text-xs text-[var(--sp-slate-soft)] font-medium">Fleet</div>
              <div className="text-xl sm:text-2xl font-black text-emerald-700">
                {series.competitors.length}
              </div>
              <div className="text-[13px] text-[var(--sp-slate-soft)]">Competitors</div>
            </div>
          </div>
        </div>

        {/* Grand Prix Rounds Navigation */}
        <div className="mt-6 pt-5 border-t border-[var(--sp-cool-veil)]">
          <div className="text-xs font-bold uppercase tracking-wider text-[var(--sp-slate-soft)] mb-3 flex items-center gap-2">
            <Calendar className="h-3.5 w-3.5 text-amber-600" />
            <span>Grand Prix Series Rounds</span>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            {series.rounds.map((round, idx) => {
              const hasRaces = round.raceCount > 0;
              return (
                <div
                  key={round.id}
                  onClick={() => onSelectRound && onSelectRound(round.id)}
                  className={`group relative p-3.5 rounded-2xl border transition-all text-left ${
                    onSelectRound ? "cursor-pointer" : ""
                  } ${
                    hasRaces
                      ? "bg-[var(--sp-warm-white)] border-[var(--sp-cool-veil)] hover:border-[var(--sp-harbour-teal)] hover:shadow-xs"
                      : "bg-[var(--sp-sailcloth)]/50 border-[var(--sp-cool-veil)] opacity-75"
                  }`}
                >
                  <div className="flex items-center justify-between gap-2 mb-1">
                    <span className="text-xs font-black text-amber-700">
                      Round {idx + 1}
                    </span>
                    <span
                      className={`text-[12px] px-2 py-0.5 rounded-full font-bold uppercase ${
                        round.status === "Completed"
                          ? "bg-emerald-50 text-emerald-800 border border-emerald-200"
                          : "bg-blue-50 text-blue-800 border border-blue-200"
                      }`}
                    >
                      {round.status}
                    </span>
                  </div>
                  <div className="text-sm font-bold text-[var(--sp-harbour-shadow)] group-hover:text-[var(--sp-racing-orange)] transition-colors line-clamp-1">
                    {round.shortName}
                  </div>
                  <div className="text-xs text-[var(--sp-charcoal-slate)] mt-1 flex items-center justify-between">
                    <span>{round.dates}</span>
                    <span className="font-semibold text-[var(--sp-harbour-teal)] font-mono">
                      {hasRaces ? `${round.raceCount} races` : "Upcoming"}
                    </span>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      {/* Series Podium */}
      {top3.length > 0 && (
        <div className="space-y-3">
          <div className="flex items-center justify-between">
            <h3 className="text-base sm:text-lg font-black text-[var(--sp-harbour-shadow)] flex items-center gap-2">
              <Trophy className="h-4 w-4 text-amber-500" />
              <span>Series Championship Leaders</span>
            </h3>
            <span className="text-xs text-[var(--sp-slate-soft)]">
              Low point cumulative series
            </span>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-3.5 sm:gap-4">
            {top3.map((sailor, idx) => {
              const isFirst = idx === 0;
              const borderStyles = isFirst
                ? "border-amber-300 bg-amber-50/70 shadow-xs"
                : "border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-xs";

              return (
                <div
                  key={sailor.name}
                  className={`relative p-5 rounded-2xl border ${borderStyles} flex flex-col justify-between`}
                >
                  {isFirst && (
                    <div className="absolute top-3 right-3 flex items-center gap-1 text-[12px] font-black uppercase tracking-wider text-amber-900 bg-amber-100 border border-amber-300 px-2 py-0.5 rounded-full">
                      <Sparkles className="h-3 w-3 text-amber-600" />
                      Series Leader
                    </div>
                  )}
                  <div className="flex items-start justify-between gap-3 mb-3">
                    <div className="flex items-center gap-2.5">
                      <RankMedalBadge rank={sailor.rank} />
                      <div>
                        <div className="text-xs font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
                          {isFirst ? "Podium #1" : `Podium #${sailor.rank}`}
                        </div>
                        <h4 className="text-lg sm:text-xl font-black text-[var(--sp-harbour-shadow)]">
                          {sailor.name}
                        </h4>
                      </div>
                    </div>
                  </div>

                  <div className="flex items-center justify-between text-xs text-[var(--sp-charcoal-slate)] pt-3 border-t border-[var(--sp-cool-veil)] mt-2">
                    <div>
                      <span className="font-mono font-semibold text-[var(--sp-charcoal-slate)]">
                        {sailor.sailNumber ? `Sail #${sailor.sailNumber}` : "—"}
                      </span>
                      <span className="mx-1.5 text-[var(--sp-slate-soft)]">•</span>
                      <span className="rounded bg-[var(--sp-sailcloth)] px-1.5 py-0.5 text-[11px] font-semibold text-[var(--sp-charcoal-slate)] border border-[var(--sp-cool-veil)]">
                        {normalizeTechno293Category(sailor.ageCategory)}
                      </span>
                    </div>
                    <div className="text-right font-mono tabular-nums">
                      <span className="text-lg font-black text-[var(--sp-harbour-shadow)]">
                        {sailor.nettScore}
                      </span>
                      <span className="text-[13px] text-[var(--sp-slate-soft)] ml-1">
                        pts nett ({sailor.grossScore} total)
                      </span>
                    </div>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      )}

      {/* Filter and Search Bar */}
      <div className="flex flex-col sm:flex-row items-stretch sm:items-center justify-between gap-3 pt-2">
        <div className="flex flex-wrap items-center gap-1.5 p-1 rounded-2xl bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] shadow-xs">
          <button
            type="button"
            onClick={() => setDivisionFilter("all")}
            className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-all ${
              divisionFilter === "all"
                ? "bg-[var(--sp-harbour-teal)] text-white font-black shadow-xs"
                : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)] hover:bg-[var(--sp-sailcloth)]"
            }`}
          >
            All Competitors ({series.competitors.length})
          </button>
          {OFFICIAL_TECHNO293_DIVISIONS.map((div) => {
            const count = series.competitors.filter((c) =>
              isTechno293SailorInDivision(c, div.id)
            ).length;
            if (count === 0 && div.id === "u15") return null;
            const isSelected = divisionFilter === div.id;
            return (
              <button
                key={div.id}
                type="button"
                onClick={() => setDivisionFilter(div.id)}
                className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-all ${
                  isSelected
                    ? "bg-[var(--sp-harbour-teal)] text-white font-black shadow-xs"
                    : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)] hover:bg-[var(--sp-sailcloth)]"
                }`}
              >
                {div.shortLabel} ({count})
                {series.divisions.find((entry) => entry.division.id === div.id)?.champion
                  ? ` · ${series.divisions.find((entry) => entry.division.id === div.id)?.champion?.name}`
                  : ""}
              </button>
            );
          })}
        </div>

        <div className="relative min-w-[220px]">
          <Search className="h-4 w-4 absolute left-3 top-1/2 -translate-y-1/2 text-[var(--sp-slate-soft)]" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search sailor or sail number..."
            className="w-full pl-9 pr-3 py-1.5 rounded-xl bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] text-xs text-[var(--sp-harbour-shadow)] placeholder:text-[var(--sp-slate-soft)] focus:outline-none focus:border-[var(--sp-harbour-teal)] shadow-xs"
          />
        </div>
      </div>

      <BoardSeriesStandings
        sailors={filteredCompetitors.map((sailor) => ({
          rank: sailor.rank,
          name: sailor.name,
          sailNumber: sailor.sailNumber,
          gender: sailor.gender,
          category: normalizeTechno293Category(sailor.ageCategory),
          club: sailor.club,
          races: sailor.races,
          grossScore: sailor.grossScore,
          nettScore: sailor.nettScore,
        }))}
        rounds={roundsWithRaces.map((round) => ({
          id: round.id,
          shortName: round.shortName,
          raceCount: round.raceCount,
        }))}
        emptyMessage="No competitors found matching your criteria."
        scoringNote="Scoring: World Sailing RRS Appendix A. Low points win. Parentheses mark discarded scores."
        discardNote={`Discards: ${series.discardsApplied} of ${series.totalRacesCompleted} races discarded`}
      />
    </div>
  );
}

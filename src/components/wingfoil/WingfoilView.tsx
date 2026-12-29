"use client";

import { useState, useMemo, useEffect } from "react";
import { List, Medal, Table2 } from "lucide-react";
import { EventFacts } from "@/components/EventFacts";
import {
  SINGAPORE_WINGFOIL_REGATTAS,
  loadWingfoilRegattas,
  fetchServerWingfoilRegattas,
  parseWingfoilRegattaDate,
  sortWingfoilRegattas,
  normalizeWingfoilCategory,
  type WingfoilRegatta,
} from "@/lib/wingfoil";
import {
  OFFICIAL_WINGFOIL_DIVISIONS,
  isSailorInDivision,
  type SeriesDivisionId,
} from "@/lib/wingfoilSeries";
import {
  getPublishedScorecardRegattas,
  type PublicClassRegattaRow,
} from "@/lib/publicDataLoader";
import { mergeBoardClassResultRows } from "@/lib/boardClassHub";
import { ClassRegattaListTable } from "@/components/common/ClassRegattaListTable";
import { BoardClassHeader } from "@/components/board/BoardClassHeader";
import { BoardRaceScorecard } from "@/components/board/BoardRaceScorecard";
import {
  type BoardClassSourceCounts,
} from "@/lib/boardClassHub";
import { WingfoilSeriesView } from "./WingfoilSeriesView";

export function WingfoilView({
  initialRegattas,
  initialTab = "scorecards",
  initialRegattaId,
  initialPublishedRows,
}: {
  initialRegattas?: WingfoilRegatta[];
  initialTab?: "regattas" | "scorecards" | "series" | "results";
  initialRegattaId?: string;
  initialPublishedRows?: PublicClassRegattaRow[];
  initialCalendarRows?: PublicClassRegattaRow[];
  sourceCounts?: BoardClassSourceCounts;
} = {}) {
  const [regattas, setRegattas] = useState<WingfoilRegatta[]>(
    initialRegattas && initialRegattas.length > 0
      ? sortWingfoilRegattas(initialRegattas)
      : sortWingfoilRegattas(SINGAPORE_WINGFOIL_REGATTAS)
  );
  const [selectedRegattaId, setSelectedRegattaId] = useState<string>(() => {
    const list = sortWingfoilRegattas(
      initialRegattas && initialRegattas.length > 0
        ? initialRegattas
        : SINGAPORE_WINGFOIL_REGATTAS
    );
    const withResults = list.find((r) => r.results && r.results.length > 0);
    return initialRegattaId && list.some((regatta) => regatta.id === initialRegattaId)
      ? initialRegattaId
      : withResults
        ? withResults.id
        : list[0]?.id || SINGAPORE_WINGFOIL_REGATTAS[0].id;
  });
  const [divisionFilter, setDivisionFilter] = useState<"all" | SeriesDivisionId>("all");
  const [activeTab, setActiveTab] = useState<"scorecards" | "series" | "results">(
    initialTab === "series" || initialTab === "results" ? initialTab : "scorecards"
  );

  // Re-hydrate from persistent storage and sync with server on mount
  useEffect(() => {
    let cancelled = false;
    const hydrate = async () => {
      const loaded = loadWingfoilRegattas();
      await Promise.resolve();
      if (cancelled) return;
      if (!initialRegattas && loaded.length > 0) {
        setRegattas(loaded);
      }

      const serverData = await fetchServerWingfoilRegattas();
      if (cancelled) return;
      if (serverData && serverData.length > 0) {
        setRegattas(serverData);
      }
    };

    void hydrate();
    return () => {
      cancelled = true;
    };
  }, [initialRegattas]);

  // Public showcase only queries and displays verified, published regattas (latest first)
  const publishedRegattas = useMemo(() => {
    return sortWingfoilRegattas(
      regattas.filter(
        (r) => !r.lifecycleStatus || r.lifecycleStatus === "published"
      )
    );
  }, [regattas]);

  const activeRegatta = useMemo(
    () =>
      publishedRegattas.find((r) => r.id === selectedRegattaId) ||
      publishedRegattas[0] ||
      SINGAPORE_WINGFOIL_REGATTAS[0],
    [publishedRegattas, selectedRegattaId]
  );

  const displayResults = useMemo(() => {
    if (!activeRegatta.results) return [];
    if (divisionFilter === "all") return activeRegatta.results;
    return activeRegatta.results.filter((racer) =>
      isSailorInDivision(
        { gender: racer.gender, ageCategory: racer.ageCategory },
        divisionFilter
      )
    );
  }, [activeRegatta, divisionFilter]);

  const publishedScorecardRows = useMemo(
    () =>
      getPublishedScorecardRegattas("wingfoil", publishedRegattas, {
        parseDate: parseWingfoilRegattaDate,
      }),
    [publishedRegattas]
  );
  const publishedResultRows = useMemo(() => {
    const canonicalRows = (initialPublishedRows || []).filter(
      (row) => row.source?.kind !== "special_scorecard"
    );
    return mergeBoardClassResultRows(canonicalRows, publishedScorecardRows);
  }, [initialPublishedRows, publishedScorecardRows]);
  return (
    <div className="mx-auto w-full max-w-7xl min-w-0 px-3 sm:px-6 lg:px-8 pt-4 pb-8 sm:pt-6 sm:pb-10 space-y-5 sm:space-y-6">
      <BoardClassHeader classKey="wingfoil" />

      <nav aria-label="WingFoil sections" className="flex items-center gap-1.5 rounded-xl bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] p-1 overflow-x-auto max-w-full shadow-xs">
          <button
            type="button"
            onClick={() => setActiveTab("scorecards")}
            aria-pressed={activeTab === "scorecards"}
            className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-colors flex items-center gap-1.5 shrink-0 ${
              activeTab === "scorecards"
                ? "bg-[var(--sp-harbour-teal)] text-white shadow-xs font-black"
                : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
            }`}
          >
            <List className="h-3.5 w-3.5" />
            Results
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("series")}
            aria-pressed={activeTab === "series"}
            className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-colors flex items-center gap-1.5 shrink-0 ${
              activeTab === "series"
                ? "bg-[var(--sp-harbour-teal)] text-white shadow-xs font-black"
                : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
            }`}
          >
            <Medal className="h-3.5 w-3.5" />
            Series standings
          </button>
          <button
            type="button"
            onClick={() => setActiveTab("results")}
            aria-pressed={activeTab === "results"}
            className={`px-3 py-1.5 rounded-lg text-xs font-bold transition-colors flex items-center gap-1.5 shrink-0 ${
              activeTab === "results"
                ? "bg-[var(--sp-harbour-teal)] text-white shadow-xs font-black"
                : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
            }`}
          >
            <Table2 className="h-3.5 w-3.5" />
            Race scorecards
          </button>
      </nav>

      {activeTab === "scorecards" && (
        <div className="space-y-3">
          <p className="rounded-xl border border-cool-veil bg-aqua-mist px-3 py-2 text-sm text-harbour-shadow">
            Find event results and race scorecards. Some events have more than one result sheet.
          </p>
          <ClassRegattaListTable
            classNameTitle="WingFoil"
            regattas={publishedResultRows}
          />
        </div>
      )}

      {/* TAB 1: Overall Series Championship */}
      {activeTab === "series" && (
        <WingfoilSeriesView
          regattas={publishedRegattas}
          onSelectRound={(roundId) => {
            setSelectedRegattaId(roundId);
            setActiveTab("results");
          }}
        />
      )}

      {/* TAB 1: Regatta Results & Scorecard */}
      {activeTab === "results" && (
        <div className="space-y-4">
          {/* Series Link Banner */}
          {activeRegatta.seriesName && (
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 bg-amber-50/80 border border-amber-200 rounded-2xl px-4 py-2.5 text-xs text-amber-900">
              <span>
                Part of the <strong className="text-amber-950 font-bold">{activeRegatta.seriesName}</strong> ({activeRegatta.seriesPart || "Round of 3"}).
              </span>
              <button
                type="button"
                onClick={() => setActiveTab("series")}
                className="inline-flex items-center gap-1 font-bold text-amber-800 hover:text-amber-950 shrink-0"
              >
                <Medal className="h-3.5 w-3.5" /> View overall series standings →
              </button>
            </div>
          )}

          {/* Controls row */}
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3 bg-[var(--sp-warm-white)] rounded-xl border border-[var(--sp-cool-veil)] p-3 shadow-xs">
            <div className="flex flex-wrap items-center gap-2">
              <label className="text-xs font-semibold text-[var(--sp-slate-soft)] shrink-0">
                Regatta:
              </label>
              <select
                value={selectedRegattaId}
                onChange={(e) => setSelectedRegattaId(e.target.value)}
                className="rounded-lg bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-3 py-1.5 text-xs font-bold text-[var(--sp-harbour-shadow)] focus:outline-none focus:border-[var(--sp-harbour-teal)]"
              >
                {publishedRegattas.map((r) => (
                  <option key={r.id} value={r.id}>
                    {r.shortName} · {r.dates} {r.results && r.results.length > 0 ? "✓" : "(Upcoming)"}
                  </option>
                ))}
              </select>
            </div>

            <div className="flex flex-wrap items-center gap-1 bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] rounded-xl p-1 self-start sm:self-auto">
              <button
                type="button"
                onClick={() => setDivisionFilter("all")}
                className={`px-2.5 py-1 rounded-lg text-xs font-bold transition-all ${
                  divisionFilter === "all"
                    ? "bg-[var(--sp-harbour-teal)] text-white font-black shadow-xs"
                    : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
                }`}
              >
                All
              </button>
              {OFFICIAL_WINGFOIL_DIVISIONS.map((division) => (
                <button
                  key={division.id}
                  type="button"
                  onClick={() => setDivisionFilter(division.id)}
                  className={`px-2.5 py-1 rounded-lg text-xs font-bold transition-all ${
                    divisionFilter === division.id
                      ? "bg-[var(--sp-harbour-teal)] text-white font-black shadow-xs"
                      : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
                  }`}
                >
                  {division.shortLabel}
                </button>
              ))}
            </div>
          </div>

          {/* Regatta Summary Card */}
          <div className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-4 flex flex-col md:flex-row md:items-center justify-between gap-4 shadow-xs">
            <div className="space-y-1">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="text-[12px] font-black uppercase tracking-wider text-[var(--sp-harbour-teal)] bg-[var(--sp-harbour-teal)]/10 px-2 py-0.5 rounded border border-[var(--sp-harbour-teal)]/20">
                  {activeRegatta.format}
                </span>
                {activeRegatta.seriesPart && (
                  <span className="text-[11px] font-bold text-amber-800 bg-amber-100 px-2 py-0.5 rounded border border-amber-200">
                    {activeRegatta.seriesPart}
                  </span>
                )}
                <span className="text-xs font-bold text-[var(--sp-harbour-shadow)]">
                  {activeRegatta.name}
                </span>
              </div>
              <EventFacts
                dates={activeRegatta.dates}
                venue={activeRegatta.venue}
                organiser={activeRegatta.organizer}
                className="space-y-1 pt-1 text-xs"
                labelClassName="font-bold text-[var(--sp-charcoal)]"
                valueClassName="text-[var(--sp-charcoal-slate)]"
              />
            </div>
            <div className="text-xs text-[var(--sp-charcoal-slate)] md:text-right border-t md:border-t-0 pt-2 md:pt-0 border-[var(--sp-cool-veil)] shrink-0">
              <p className="text-[13px] text-[var(--sp-harbour-teal)] font-mono mt-0.5">{activeRegatta.scoringSystem}</p>
            </div>
          </div>

          <BoardRaceScorecard
            sailors={displayResults.map((racer) => ({
              rank: racer.rank,
              name: racer.name,
              sailNumber: racer.sailNumber,
              gender: racer.gender,
              category: normalizeWingfoilCategory(racer.ageCategory),
              club: racer.club,
              schoolName: racer.schoolName,
              races: racer.races,
              grossScore: racer.grossScore,
              nettScore: racer.nettScore,
            }))}
            podiumSailors={displayResults.slice(0, 3).map((racer, index) => ({
              rank: index + 1,
              name: racer.name,
              sailNumber: racer.sailNumber,
              gender: racer.gender,
              category: normalizeWingfoilCategory(racer.ageCategory),
              club: racer.club,
              schoolName: racer.schoolName,
              races: racer.races,
              grossScore: racer.grossScore,
              nettScore: racer.nettScore,
            }))}
            scoringSystem={activeRegatta.scoringSystem}
            emptyMessage={
              activeRegatta.status === "Upcoming"
                ? `Upcoming round. Scheduled dates: ${activeRegatta.dates}`
                : "No competitors match the selected filter."
            }
          />
        </div>
      )}
    </div>
  );
}

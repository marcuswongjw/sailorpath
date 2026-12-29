"use client";

import { useState, useMemo, useEffect } from "react";
import { List, Medal, Table2 } from "lucide-react";
import {
  SINGAPORE_TECHNO293_REGATTAS,
  loadTechno293Regattas,
  fetchServerTechno293Regattas,
  parseTechno293RegattaDate,
  sortTechno293Regattas,
  normalizeTechno293Category,
  type Techno293Regatta,
} from "@/lib/techno293";
import {
  OFFICIAL_TECHNO293_DIVISIONS,
  isTechno293SailorInDivision,
  type Techno293DivisionId,
} from "@/lib/techno293Series";
import { EventFacts } from "@/components/EventFacts";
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
import { Techno293SeriesView } from "./Techno293SeriesView";

export function Techno293View({
  initialRegattas,
  initialTab = "scorecards",
  initialRegattaId,
  initialPublishedRows,
}: {
  initialRegattas?: Techno293Regatta[];
  initialTab?: "regattas" | "scorecards" | "series" | "results" | "specs";
  initialRegattaId?: string;
  initialPublishedRows?: PublicClassRegattaRow[];
  initialCalendarRows?: PublicClassRegattaRow[];
  sourceCounts?: BoardClassSourceCounts;
} = {}) {
  const [regattas, setRegattas] = useState<Techno293Regatta[]>(
    initialRegattas && initialRegattas.length > 0
      ? sortTechno293Regattas(initialRegattas)
      : sortTechno293Regattas(SINGAPORE_TECHNO293_REGATTAS)
  );

  const [selectedRegattaId, setSelectedRegattaId] = useState<string>(() => {
    const list = sortTechno293Regattas(
      initialRegattas && initialRegattas.length > 0
        ? initialRegattas
        : SINGAPORE_TECHNO293_REGATTAS
    );
    const withResults = list.find((r) => r.results && r.results.length > 0);
    return initialRegattaId && list.some((regatta) => regatta.id === initialRegattaId)
      ? initialRegattaId
      : withResults
        ? withResults.id
        : list[0]?.id || SINGAPORE_TECHNO293_REGATTAS[0].id;
  });

  const [divisionFilter, setDivisionFilter] = useState<"all" | Techno293DivisionId>("all");
  const [activeTab, setActiveTab] = useState<"scorecards" | "series" | "results">(
    initialTab === "series" || initialTab === "results" ? initialTab : "scorecards"
  );

  useEffect(() => {
    let cancelled = false;
    const hydrate = async () => {
      const loaded = loadTechno293Regattas();
      await Promise.resolve();
      if (cancelled) return;
      if (!initialRegattas && loaded.length > 0) {
        setRegattas(loaded);
      }

      const serverData = await fetchServerTechno293Regattas();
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

  const publishedRegattas = useMemo(() => {
    return sortTechno293Regattas(
      regattas.filter(
        (r) => !r.lifecycleStatus || r.lifecycleStatus === "published"
      )
    );
  }, [regattas]);

  const activeRegatta = useMemo(
    () =>
      publishedRegattas.find((r) => r.id === selectedRegattaId) ||
      publishedRegattas[0] ||
      SINGAPORE_TECHNO293_REGATTAS[0],
    [publishedRegattas, selectedRegattaId]
  );

  const displayResults = useMemo(() => {
    if (!activeRegatta.results) return [];
    if (divisionFilter === "all") return activeRegatta.results;
    return activeRegatta.results.filter((racer) =>
      isTechno293SailorInDivision(
        {
          gender: racer.gender,
          ageCategory: racer.ageCategory,
          division: racer.division,
        },
        divisionFilter
      )
    );
  }, [activeRegatta, divisionFilter]);

  const publishedScorecardRows = useMemo(
    () =>
      getPublishedScorecardRegattas("techno293", publishedRegattas, {
        parseDate: parseTechno293RegattaDate,
      }),
    [publishedRegattas]
  );
  const publishedResultRows = useMemo(() => {
    const canonicalRows = (initialPublishedRows || []).filter(
      (row) => row.source?.kind !== "special_scorecard"
    );
    return mergeBoardClassResultRows(canonicalRows, publishedScorecardRows);
  }, [initialPublishedRows, publishedScorecardRows]);

  const toScorecardSailor = (sailor: NonNullable<Techno293Regatta["results"]>[number]) => ({
    rank: sailor.rank,
    name: sailor.name,
    sailNumber: sailor.sailNumber,
    gender: sailor.gender,
    category: normalizeTechno293Category(sailor.ageCategory || sailor.division),
    club: sailor.club,
    schoolName: sailor.schoolName,
    races: sailor.races,
    grossScore: sailor.grossScore,
    nettScore: sailor.nettScore,
  });

  return (
    <div className="mx-auto w-full max-w-7xl min-w-0 px-3 sm:px-6 lg:px-8 pt-4 pb-8 sm:pt-6 sm:pb-10 space-y-5 sm:space-y-6">
      <BoardClassHeader classKey="techno293" />

      <nav aria-label="Techno 293 sections" className="flex items-center gap-1.5 rounded-xl bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] p-1 overflow-x-auto max-w-full shadow-xs">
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
            classNameTitle="Techno 293"
            regattas={publishedResultRows}
          />
        </div>
      )}

      {activeTab === "series" && (
        <Techno293SeriesView
          regattas={publishedRegattas}
          onSelectRound={(roundId) => {
            setSelectedRegattaId(roundId);
            setActiveTab("results");
          }}
        />
      )}

      {activeTab === "results" && (
        <div className="space-y-4">
          {activeRegatta.seriesName && (
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-2 bg-amber-50/80 border border-amber-200 rounded-2xl px-4 py-2.5 text-xs text-amber-900">
              <span>
                Part of the <strong className="text-amber-950 font-bold">{activeRegatta.seriesName}</strong> ({activeRegatta.seriesPart || "Series round"}).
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
              {OFFICIAL_TECHNO293_DIVISIONS.filter((division) => division.id !== "u15").map((division) => (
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
            sailors={displayResults.map(toScorecardSailor)}
            podiumSailors={displayResults.slice(0, 3).map((sailor, index) => ({
              ...toScorecardSailor(sailor),
              rank: index + 1,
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

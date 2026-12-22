"use client";

import { useMemo, useState } from "react";
import Link from "next/link";
import { ChevronDown, Info, Trophy } from "lucide-react";
import { X15_RANKING_LADDERS, type X15LadderKey } from "@/lib/x15Ranking";
import type { X15PerformanceIndexSnapshot } from "@/lib/x15IndexData";

const LADDER_FILTERS: Record<X15LadderKey, readonly string[]> = {
  "senior-men": [],
  women: ["U19"],
  youth: ["U17", "Female"],
  junior: ["U13"],
};

function formatPercent(weight: number): string {
  return `${Math.round(weight * 100)}%`;
}

export function X15PerformanceIndexSection({
  snapshot,
}: {
  snapshot: X15PerformanceIndexSnapshot;
}) {
  const [activeLadder, setActiveLadder] = useState<X15LadderKey>("senior-men");
  const [activeFilter, setActiveFilter] = useState<string>("all");
  const [showAll, setShowAll] = useState(false);

  const activeDef = useMemo(
    () => X15_RANKING_LADDERS.find((l) => l.key === activeLadder) ?? X15_RANKING_LADDERS[0],
    [activeLadder],
  );

  const ladderRows = useMemo(
    () => snapshot.ladders[activeLadder] ?? [],
    [snapshot.ladders, activeLadder],
  );
  const availableFilters = LADDER_FILTERS[activeLadder] ?? [];

  const filteredRows = useMemo(() => {
    if (activeFilter === "all") return ladderRows;
    return ladderRows.filter((row) => row.tags.includes(activeFilter));
  }, [ladderRows, activeFilter]);

  const visibleRows = showAll ? filteredRows : filteredRows.slice(0, 10);
  const ladderEvents = useMemo(
    () => snapshot.events.filter((e) => e.ladder === activeLadder),
    [snapshot.events, activeLadder],
  );

  const handleSelectLadder = (key: X15LadderKey) => {
    setActiveLadder(key);
    setActiveFilter("all");
    setShowAll(false);
  };

  if (snapshot.totalEvents === 0) {
    return null;
  }

  return (
    <section
      id="index"
      aria-labelledby="x15-index-heading"
      className="scroll-mt-20 space-y-5 sm:scroll-mt-24"
    >
      <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
        <div>
          <div className="flex flex-wrap items-center gap-2">
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">
              Live standings · Beta v1.0
            </p>
            <span className="rounded-full bg-aqua-mist px-2.5 py-0.5 text-[11px] font-bold text-harbour">
              {snapshot.totalEvents} scored {snapshot.totalEvents === 1 ? "event" : "events"} ·{" "}
              {snapshot.totalSheets} sheets
            </span>
          </div>
          <h2
            id="x15-index-heading"
            className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl"
          >
            X-15 Performance Index
          </h2>
          <p className="mt-1 max-w-2xl text-sm text-slate-soft">
            Peak-anchored Best-3 rolling index (0–1000) weighted by championship tier, fleet depth,
            and field quality across four equipment-aligned ladders.
          </p>
        </div>
      </div>

      {/* LADDER TABS */}
      <div
        role="tablist"
        aria-label="X-15 Performance Index ladders"
        className="-mx-4 flex gap-2 overflow-x-auto overscroll-x-contain px-4 pb-1 sm:mx-0 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0"
      >
        {X15_RANKING_LADDERS.map((ladder) => {
          const isActive = ladder.key === activeLadder;
          const count = snapshot.ladders[ladder.key]?.length ?? 0;
          return (
            <button
              key={ladder.key}
              type="button"
              role="tab"
              aria-selected={isActive}
              onClick={() => handleSelectLadder(ladder.key)}
              className={`inline-flex min-h-11 shrink-0 items-center gap-2 rounded-xl border px-3.5 py-2 text-xs font-bold transition sm:text-sm ${
                isActive
                  ? "border-harbour bg-harbour text-sailcloth shadow-2xs"
                  : "border-cool-veil bg-warm-white text-harbour-shadow hover:border-harbour/60 hover:bg-aqua-mist/40"
              }`}
            >
              <span>{ladder.shortLabel}</span>
              <span
                className={`rounded-full px-2 py-0.5 text-[11px] font-bold ${
                  isActive ? "bg-white/20 text-sailcloth" : "bg-aqua-mist text-harbour"
                }`}
              >
                {count}
              </span>
            </button>
          );
        })}
      </div>

      {/* ACTIVE LADDER PANEL */}
      <div className="overflow-hidden rounded-2xl border border-cool-veil bg-warm-white shadow-2xs">
        <div className="flex flex-col gap-3 border-b border-cool-veil bg-aqua-mist/35 px-4 py-3.5 sm:flex-row sm:items-center sm:justify-between sm:px-6">
          <div>
            <h3 className="text-base font-black text-harbour-shadow sm:text-lg">
              {activeDef.label}
            </h3>
            <p className="text-xs text-slate-soft">{activeDef.equipmentSpec}</p>
          </div>

          {availableFilters.length > 0 ? (
            <div className="flex flex-wrap items-center gap-1.5" aria-label="Division sub-filters">
              <button
                type="button"
                onClick={() => {
                  setActiveFilter("all");
                  setShowAll(false);
                }}
                className={`inline-flex min-h-9 items-center rounded-lg px-3 py-1 text-xs font-bold transition ${
                  activeFilter === "all"
                    ? "bg-harbour text-sailcloth"
                    : "border border-cool-veil bg-warm-white text-charcoal hover:border-harbour/50"
                }`}
              >
                All ({ladderRows.length})
              </button>
              {availableFilters.map((tag) => {
                const count = ladderRows.filter((r) => r.tags.includes(tag)).length;
                if (count === 0) return null;
                const selected = activeFilter === tag;
                return (
                  <button
                    key={tag}
                    type="button"
                    onClick={() => {
                      setActiveFilter(tag);
                      setShowAll(false);
                    }}
                    className={`inline-flex min-h-9 items-center rounded-lg px-3 py-1 text-xs font-bold transition ${
                      selected
                        ? "bg-harbour text-sailcloth"
                        : "border border-cool-veil bg-warm-white text-charcoal hover:border-harbour/50"
                    }`}
                  >
                    {tag} ({count})
                  </button>
                );
              })}
            </div>
          ) : null}
        </div>

        {/* RESPONSIVE LEADERBOARD LIST (card/grid rows, no horizontal table overflow) */}
        {visibleRows.length === 0 ? (
          <p className="px-4 py-8 text-center text-sm text-slate-soft sm:px-6">
            No scored X-15 riders match this filter yet.
          </p>
        ) : (
          <ol role="list" className="divide-y divide-cool-veil/75">
            {visibleRows.map((row, idx) => {
              const displayRank = activeFilter === "all" ? row.rank : idx + 1;
              return (
                <li key={row.sailorId} className="transition hover:bg-aqua-mist/20">
                  <details className="group">
                    <summary className="flex cursor-pointer list-none items-center justify-between gap-3 px-4 py-3.5 sm:px-6">
                      <div className="flex min-w-0 items-center gap-3 sm:gap-4">
                        <span
                          className={`inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-lg text-xs font-black sm:h-9 sm:w-9 sm:text-sm ${
                            displayRank === 1
                              ? "bg-harbour text-sailcloth"
                              : displayRank <= 3
                                ? "bg-soft-aqua/50 text-harbour-shadow"
                                : "bg-aqua-mist text-harbour"
                          }`}
                        >
                          {displayRank}
                        </span>
                        <div className="min-w-0">
                          <div className="flex flex-wrap items-center gap-1.5 sm:gap-2">
                            <Link
                              href={`/sailors/${row.handle}`}
                              className="truncate text-sm font-bold text-harbour-shadow hover:underline sm:text-base"
                            >
                              {row.name}
                            </Link>
                            {row.nationality ? (
                              <span className="rounded-md bg-aqua-mist px-1.5 py-0.5 text-[11px] font-bold text-harbour">
                                {row.nationality}
                              </span>
                            ) : null}
                            {row.tags.map((tag) => (
                              <span
                                key={tag}
                                className="rounded-md border border-cool-veil bg-warm-white px-1.5 py-0.5 text-[10px] font-bold uppercase tracking-wide text-slate-soft"
                              >
                                {tag}
                              </span>
                            ))}
                          </div>
                          <p className="mt-0.5 text-xs text-slate-soft">
                            {row.eventsCounted} {row.eventsCounted === 1 ? "event" : "events"}{" "}
                            counted
                            {row.isSingleEventDiscounted ? " · 85% single-event anchor" : ""}
                          </p>
                        </div>
                      </div>

                      <div className="flex shrink-0 items-center gap-2.5 sm:gap-3">
                        <div className="text-right">
                          <p className="text-base font-black tabular-nums text-harbour-shadow sm:text-lg">
                            {row.indexScore.toFixed(1)}
                          </p>
                          <p className="text-[10px] font-semibold uppercase tracking-wider text-slate-soft">
                            Index
                          </p>
                        </div>
                        <ChevronDown
                          aria-hidden="true"
                          className="h-4 w-4 shrink-0 text-slate-soft transition-transform group-open:rotate-180"
                        />
                      </div>
                    </summary>

                    <div className="border-t border-cool-veil/60 bg-aqua-mist/25 px-4 py-3 sm:px-6">
                      <ul role="list" className="space-y-2">
                        {row.countedEvents.map((ev) => (
                          <li
                            key={`${row.sailorId}-${ev.eventSlug}-${ev.reindexedPlace}`}
                            className="flex flex-col gap-1 rounded-xl border border-cool-veil/80 bg-warm-white px-3 py-2 text-xs sm:flex-row sm:items-center sm:justify-between"
                          >
                            <div className="min-w-0">
                              <Link
                                href={`/regattas/${ev.eventSlug}`}
                                className="font-bold text-harbour hover:underline"
                              >
                                {ev.eventName}
                              </Link>
                              <span className="ml-2 text-slate-soft">
                                #{ev.reindexedPlace} of {ev.validStarters}
                                {ev.fleet ? ` (${ev.fleet})` : ""}
                              </span>
                            </div>
                            <div className="flex flex-wrap items-center gap-x-3 gap-y-1 text-[11px] tabular-nums text-slate-soft sm:text-xs">
                              <span>Strength {ev.eventStrength.toFixed(1)}</span>
                              <span>Score {ev.rawScore.toFixed(1)}</span>
                              <span className="font-bold text-harbour-shadow">
                                × {formatPercent(ev.slotWeight)} = +{ev.contribution.toFixed(1)}
                              </span>
                            </div>
                          </li>
                        ))}
                      </ul>
                    </div>
                  </details>
                </li>
              );
            })}
          </ol>
        )}

        {/* SHOW MORE / LESS FOOTER */}
        {filteredRows.length > 10 ? (
          <div className="border-t border-cool-veil bg-aqua-mist/20 px-4 py-3 text-center sm:px-6">
            <button
              type="button"
              onClick={() => setShowAll((prev) => !prev)}
              className="inline-flex min-h-10 items-center justify-center rounded-xl border border-cool-veil bg-warm-white px-4 py-2 text-xs font-bold text-harbour transition hover:border-harbour/60 hover:bg-aqua-mist/40"
            >
              {showAll
                ? "Show top 10"
                : `Show all ${filteredRows.length} ranked riders`}
            </button>
          </div>
        ) : null}
      </div>

      {/* SCORED EVENTS & METHODOLOGY DISCLOSURE */}
      <details className="group rounded-2xl border border-cool-veil bg-warm-white p-4 sm:p-5">
        <summary className="flex cursor-pointer list-none items-center justify-between gap-3">
          <div className="flex items-center gap-2">
            <Trophy aria-hidden="true" className="h-4 w-4 shrink-0 text-harbour" />
            <span className="text-sm font-bold text-harbour-shadow">
              Scored events for {activeDef.shortLabel} ({ladderEvents.length}) &amp; how the Index
              works
            </span>
          </div>
          <ChevronDown
            aria-hidden="true"
            className="h-4 w-4 shrink-0 text-harbour transition-transform group-open:rotate-180"
          />
        </summary>

        <div className="mt-4 space-y-4 border-t border-cool-veil pt-4 text-xs leading-5 text-charcoal">
          <div className="grid gap-2.5 sm:grid-cols-2 lg:grid-cols-3">
            {ladderEvents.map((ev) => (
              <div
                key={`${ev.eventSlug}-${ev.divisionLabel}`}
                className="rounded-xl border border-cool-veil/80 bg-aqua-mist/25 p-3"
              >
                <div className="flex items-center justify-between gap-2">
                  <Link
                    href={`/regattas/${ev.eventSlug}`}
                    className="font-bold text-harbour hover:underline"
                  >
                    {ev.eventName}
                  </Link>
                  <span className="rounded-md bg-harbour px-2 py-0.5 font-black tabular-nums text-sailcloth">
                    {ev.eventStrength.toFixed(1)}
                  </span>
                </div>
                <p className="mt-1 text-slate-soft">
                  {ev.divisionLabel} · {ev.validStarters} starters · {ev.nationsCount} nations
                </p>
                <p className="mt-1 text-[11px] tabular-nums text-slate-soft">
                  Tier {ev.tierFloor} + Depth {ev.fleetDepthBonus} + Nations {ev.nationsBonus}
                  {ev.fieldQualityBonus > 0 ? ` + Field Quality ${ev.fieldQualityBonus}` : ""}
                </p>
              </div>
            ))}
          </div>

          <p className="flex items-start gap-2 rounded-xl bg-aqua-mist/40 p-3 text-slate-soft">
            <Info aria-hidden="true" className="mt-0.5 h-4 w-4 shrink-0 text-harbour" />
            <span>{snapshot.betaNotice}</span>
          </p>
        </div>
      </details>
    </section>
  );
}

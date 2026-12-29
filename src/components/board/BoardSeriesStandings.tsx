"use client";

import { useMemo, useState } from "react";
import { ChevronDown } from "lucide-react";
import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import {
  formatBoardRaceScore,
  type BoardPresentedRaceScore,
} from "@/lib/boardScorePresentation";

export type BoardSeriesStandingRace = BoardPresentedRaceScore & {
  roundId: string;
  roundShortName: string;
  raceInRound: number;
};

export type BoardSeriesStandingSailor = {
  rank: number;
  name: string;
  sailNumber?: string;
  gender?: string;
  category?: string;
  club?: string;
  races: BoardSeriesStandingRace[];
  grossScore: number;
  nettScore: number;
};

export type BoardSeriesStandingRound = {
  id: string;
  shortName: string;
  raceCount: number;
};

function raceScoreClass(race: BoardPresentedRaceScore): string {
  if (race.isDiscarded) {
    return "bg-[var(--sp-sailcloth)]/30 text-[var(--sp-slate-soft)]";
  }
  if (race.score === 1) return "bg-amber-100 font-black text-amber-900";
  if (race.score <= 3) return "bg-[var(--sp-harbour-teal)]/10 font-bold text-[var(--sp-harbour-teal)]";
  if (race.code === "DNC") return "bg-rose-50 text-rose-700";
  return "text-[var(--sp-charcoal-slate)]";
}

function roundTotal(sailor: BoardSeriesStandingSailor, roundId: string): number | null {
  const races = sailor.races.filter((race) => race.roundId === roundId);
  if (races.length === 0) return null;
  return races.reduce((sum, race) => sum + (Number(race.score) || 0), 0);
}

export function BoardSeriesStandings({
  sailors,
  rounds,
  emptyMessage,
  scoringNote,
  discardNote,
}: {
  sailors: readonly BoardSeriesStandingSailor[];
  rounds: readonly BoardSeriesStandingRound[];
  emptyMessage: string;
  scoringNote: string;
  discardNote: string;
}) {
  const [showRaceScores, setShowRaceScores] = useState(false);
  const [expandedSailor, setExpandedSailor] = useState<string | null>(null);
  const showClub = sailors.some((sailor) => Boolean(sailor.club?.trim()));
  const raceCount = rounds.reduce((sum, round) => sum + round.raceCount, 0);
  const compactColSpan = 6 + (showClub ? 1 : 0) + rounds.length;
  const expandedColSpan = compactColSpan + raceCount;

  const groupedRounds = useMemo(
    () =>
      rounds.map((round) => ({
        ...round,
        races: Array.from({ length: round.raceCount }, (_, index) => index + 1),
      })),
    [rounds]
  );

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <p className="text-xs text-[var(--sp-slate-soft)]">
          Standings show rank, sailor, round totals, Total, and Nett. Race-by-race scores stay available when needed.
        </p>
        <button
          type="button"
          onClick={() => setShowRaceScores((value) => !value)}
          className="rounded-lg border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] px-3 py-1.5 text-xs font-bold text-[var(--sp-harbour-teal)] hover:border-[var(--sp-harbour-teal)]"
        >
          {showRaceScores ? "Hide race scores" : "Show race scores"}
        </button>
      </div>

      <div className="hidden overflow-hidden rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-xs md:block">
        <div className="overflow-x-auto">
          <table className="w-full min-w-max text-left text-xs" aria-label="Series standings">
            <thead className="border-b border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] text-[12px] font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
              {showRaceScores ? (
                <tr>
                  <th
                    colSpan={showClub ? 5 : 4}
                    className="sticky left-0 z-20 bg-[var(--sp-sailcloth)] px-4 py-2.5"
                  >
                    Competitor
                  </th>
                  {groupedRounds.map((round) => (
                    <th
                      key={round.id}
                      colSpan={round.raceCount}
                      className="border-l border-[var(--sp-cool-veil)] px-2 py-2.5 text-center text-amber-800"
                    >
                      {round.shortName}
                    </th>
                  ))}
                  {rounds.map((round) => (
                    <th key={`${round.id}-total`} className="px-2 py-2.5 text-center">
                      {round.shortName}
                    </th>
                  ))}
                  <th className="px-3 py-2.5 text-center">Total</th>
                  <th className="px-3 py-2.5 text-center font-black text-[var(--sp-harbour-teal)]">Nett</th>
                </tr>
              ) : null}
              <tr>
                <th className="sticky left-0 z-20 w-[4.5rem] min-w-[4.5rem] bg-[var(--sp-sailcloth)] px-3 py-3 text-center">
                  Rank
                </th>
                <th className="sticky left-[4.5rem] z-20 min-w-44 bg-[var(--sp-sailcloth)] px-3 py-3 shadow-[2px_0_0_var(--sp-cool-veil)]">
                  Name
                </th>
                <th className="min-w-16 px-2 py-3 text-center">Sail #</th>
                <th className="min-w-20 px-2 py-3 text-center">Division</th>
                {showClub ? <th className="min-w-36 px-3 py-3">Club</th> : null}
                {showRaceScores
                  ? groupedRounds.flatMap((round) =>
                      round.races.map((raceNumber) => (
                        <th
                          key={`${round.id}-r${raceNumber}`}
                          className="min-w-12 px-1.5 py-3 text-center font-mono"
                        >
                          R{raceNumber}
                        </th>
                      ))
                    )
                  : null}
                {rounds.map((round) => (
                  <th key={`${round.id}-sum`} className="min-w-16 px-2 py-3 text-center">
                    {round.shortName.replace(/^.*?(GP\d).*$/i, "$1")}
                  </th>
                ))}
                <th className="min-w-16 px-2 py-3 text-center">Total</th>
                <th className="min-w-16 px-3 py-3 text-center font-black text-[var(--sp-harbour-teal)]">
                  Nett
                </th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[var(--sp-cool-veil)]">
              {sailors.map((sailor) => (
                <tr key={sailor.name} className="hover:bg-[var(--sp-sailcloth)]/50">
                  <td className="sticky left-0 z-10 bg-[var(--sp-warm-white)] px-3 py-3 text-center">
                    <span className="inline-flex justify-center">
                      <RankMedalBadge
                        rank={sailor.rank}
                        nonPodiumClassName="font-mono font-bold text-[var(--sp-harbour-teal)]"
                      />
                    </span>
                  </td>
                  <td className="sticky left-[4.5rem] z-10 min-w-44 bg-[var(--sp-warm-white)] px-3 py-3 shadow-[2px_0_0_var(--sp-cool-veil)]">
                    <p className="font-bold text-[var(--sp-harbour-shadow)]">{sailor.name}</p>
                  </td>
                  <td className="px-2 py-3 text-center font-mono text-[var(--sp-charcoal-slate)]">
                    {sailor.sailNumber || "—"}
                  </td>
                  <td className="px-2 py-3 text-center text-[var(--sp-charcoal-slate)]">
                    {sailor.category || "—"}
                  </td>
                  {showClub ? (
                    <td className="px-3 py-3 text-[var(--sp-charcoal-slate)]">{sailor.club || "—"}</td>
                  ) : null}
                  {showRaceScores
                    ? groupedRounds.flatMap((round) =>
                        round.races.map((raceNumber) => {
                          const race = sailor.races.find(
                            (entry) =>
                              entry.roundId === round.id && entry.raceInRound === raceNumber
                          );
                          if (!race) {
                            return (
                              <td
                                key={`${sailor.name}-${round.id}-${raceNumber}`}
                                className="px-1.5 py-3 text-center font-mono text-[var(--sp-slate-soft)]"
                              >
                                —
                              </td>
                            );
                          }
                          return (
                            <td
                              key={`${sailor.name}-${round.id}-${raceNumber}`}
                              className={`px-1.5 py-3 text-center font-mono whitespace-nowrap ${raceScoreClass(race)}`}
                              title={`${round.shortName} R${raceNumber}: ${race.score} pts${race.code ? ` ${race.code}` : ""}${race.isDiscarded ? ", discarded" : ""}`}
                            >
                              {formatBoardRaceScore(race)}
                            </td>
                          );
                        })
                      )
                    : null}
                  {rounds.map((round) => (
                    <td
                      key={`${sailor.name}-${round.id}-sum`}
                      className="px-2 py-3 text-center font-mono text-[var(--sp-charcoal-slate)]"
                    >
                      {roundTotal(sailor, round.id) ?? "—"}
                    </td>
                  ))}
                  <td className="px-2 py-3 text-center font-mono text-[var(--sp-slate-soft)]">
                    {sailor.grossScore}
                  </td>
                  <td className="px-3 py-3 text-center font-mono text-sm font-black text-[var(--sp-harbour-shadow)]">
                    {sailor.nettScore}
                  </td>
                </tr>
              ))}
              {sailors.length === 0 ? (
                <tr>
                  <td
                    colSpan={showRaceScores ? expandedColSpan : compactColSpan}
                    className="px-4 py-12 text-center text-[var(--sp-slate-soft)]"
                  >
                    {emptyMessage}
                  </td>
                </tr>
              ) : null}
            </tbody>
          </table>
        </div>
        <div className="flex flex-col gap-1 border-t border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)]/40 px-4 py-2 text-[13px] text-[var(--sp-slate-soft)] sm:flex-row sm:items-center sm:justify-between">
          <span>{scoringNote}</span>
          <span>{discardNote}</span>
        </div>
      </div>

      <div className="space-y-3 md:hidden">
        {sailors.map((sailor) => {
          const isExpanded = expandedSailor === sailor.name;
          return (
            <div
              key={sailor.name}
              className="space-y-3 rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-4 shadow-2xs"
            >
              <div className="flex items-start justify-between gap-3">
                <div className="flex items-center gap-3">
                  <RankMedalBadge rank={sailor.rank} className="h-8 w-8 text-sm" />
                  <div>
                    <h4 className="text-sm font-bold text-[var(--sp-harbour-shadow)]">{sailor.name}</h4>
                    <p className="text-[13px] text-[var(--sp-slate-soft)]">
                      {[
                        sailor.sailNumber ? `Sail #${sailor.sailNumber}` : null,
                        sailor.category,
                        sailor.club,
                      ]
                        .filter(Boolean)
                        .join(" · ")}
                    </p>
                  </div>
                </div>
                <div className="text-right font-mono">
                  <p className="text-base font-black text-[var(--sp-harbour-shadow)]">
                    {sailor.nettScore}{" "}
                    <span className="text-[13px] font-normal text-[var(--sp-slate-soft)]">nett</span>
                  </p>
                  <p className="text-[13px] text-[var(--sp-slate-soft)]">Total: {sailor.grossScore}</p>
                </div>
              </div>

              <div className="flex flex-wrap gap-1.5">
                {rounds.map((round) => (
                  <span
                    key={`${sailor.name}-${round.id}-chip`}
                    className="rounded-lg border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] px-2 py-1 text-[11px] font-semibold text-[var(--sp-charcoal-slate)]"
                  >
                    {round.shortName.replace(/^.*?(GP\d).*$/i, "$1")}: {roundTotal(sailor, round.id) ?? "—"}
                  </span>
                ))}
              </div>

              <button
                type="button"
                onClick={() => setExpandedSailor(isExpanded ? null : sailor.name)}
                className="inline-flex items-center gap-1 text-[11px] font-bold text-[var(--sp-harbour-teal)] hover:underline"
              >
                {isExpanded ? "Hide race scores" : "Show race scores"}
                <ChevronDown className={`h-3 w-3 transition-transform ${isExpanded ? "rotate-180" : ""}`} />
              </button>

              {isExpanded ? (
                <div className="space-y-3 border-t border-[var(--sp-cool-veil)] pt-3">
                  {groupedRounds.map((round) => (
                    <div key={`${sailor.name}-${round.id}-detail`}>
                      <p className="mb-1 text-[12px] font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
                        {round.shortName}
                      </p>
                      <div className="flex flex-wrap gap-1">
                        {round.races.map((raceNumber) => {
                          const race = sailor.races.find(
                            (entry) =>
                              entry.roundId === round.id && entry.raceInRound === raceNumber
                          );
                          return (
                            <div
                              key={`${sailor.name}-${round.id}-${raceNumber}`}
                              className={`min-w-[2.35rem] rounded border px-1 py-1 text-center font-mono text-[11px] ${
                                race ? raceScoreClass(race) : "border-[var(--sp-cool-veil)] text-[var(--sp-slate-soft)]"
                              }`}
                            >
                              <p className="mb-0.5 font-sans text-[10px] leading-none text-[var(--sp-slate-soft)]">
                                R{raceNumber}
                              </p>
                              <p className="font-black leading-tight">
                                {race ? formatBoardRaceScore(race) : "—"}
                              </p>
                            </div>
                          );
                        })}
                      </div>
                    </div>
                  ))}
                </div>
              ) : null}
            </div>
          );
        })}
        {sailors.length === 0 ? (
          <div className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-6 text-center text-[var(--sp-slate-soft)]">
            {emptyMessage}
          </div>
        ) : null}
      </div>
    </div>
  );
}

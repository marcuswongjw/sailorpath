import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import { BoardScorecardPodium } from "@/components/board/BoardScorecardPodium";
import {
  boardSailorDetail,
  formatBoardRaceScore,
  type BoardPresentedRaceScore,
} from "@/lib/boardScorePresentation";

export type BoardRaceScore = BoardPresentedRaceScore;

export type BoardRaceScorecardSailor = {
  rank: number;
  name: string;
  sailNumber?: string;
  gender?: string;
  category?: string;
  club?: string;
  schoolName?: string;
  races: BoardRaceScore[];
  grossScore: number;
  nettScore: number;
};

function raceScoreClass(race: BoardRaceScore): string {
  if (race.isDiscarded) {
    return "bg-[var(--sp-sailcloth)]/30 text-[var(--sp-slate-soft)]";
  }
  if (race.score === 1) return "bg-amber-100 font-black text-amber-900";
  if (race.score <= 3) return "bg-[var(--sp-harbour-teal)]/10 font-bold text-[var(--sp-harbour-teal)]";
  return "text-[var(--sp-charcoal-slate)]";
}

export function BoardRaceScorecard({
  sailors,
  podiumSailors,
  scoringSystem,
  emptyMessage,
}: {
  sailors: readonly BoardRaceScorecardSailor[];
  podiumSailors: readonly BoardRaceScorecardSailor[];
  scoringSystem?: string;
  emptyMessage: string;
}) {
  const maxRaces = Math.max(
    0,
    ...sailors.map((sailor) => sailor.races.length),
    ...podiumSailors.map((sailor) => sailor.races.length)
  );
  const showClub = [...sailors, ...podiumSailors].some(
    (sailor) => Boolean(sailor.club?.trim()) || Boolean(sailor.schoolName?.trim())
  );
  const identityColSpan = showClub ? 5 : 4;

  return (
    <div className="space-y-4">
      <BoardScorecardPodium
        entries={podiumSailors.map((sailor) => ({
          rank: sailor.rank,
          name: sailor.name,
          detail: boardSailorDetail({
            sailNumber: sailor.sailNumber,
            category: sailor.category,
          }),
          nettScore: sailor.nettScore,
        }))}
      />

      <div className="hidden md:block overflow-hidden rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-xs">
        <div className="overflow-x-auto">
          <table
            className="w-full min-w-max text-left text-xs"
            aria-label="Race scorecard"
          >
            <thead className="border-b border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] text-[12px] font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
              <tr>
                <th className="sticky left-0 z-20 w-[4.5rem] min-w-[4.5rem] bg-[var(--sp-sailcloth)] px-3 py-3 text-center">
                  Rank
                </th>
                <th className="sticky left-[4.5rem] z-20 min-w-44 bg-[var(--sp-sailcloth)] px-3 py-3 shadow-[2px_0_0_var(--sp-cool-veil)]">
                  Name
                </th>
                <th className="min-w-16 px-2 py-3 text-center">Sail #</th>
                <th className="min-w-16 px-2 py-3 text-center">Gender</th>
                {showClub ? <th className="min-w-36 px-3 py-3">Club</th> : null}
                {Array.from({ length: maxRaces }).map((_, index) => (
                  <th key={index} className="min-w-14 px-1.5 py-3 text-center whitespace-nowrap">
                    R{index + 1}
                  </th>
                ))}
                <th className="min-w-16 px-2 py-3 text-center">Total</th>
                <th className="min-w-16 px-3 py-3 text-center font-black text-[var(--sp-harbour-teal)]">
                  Nett
                </th>
              </tr>
            </thead>
            <tbody className="divide-y divide-[var(--sp-cool-veil)] font-sans">
              {sailors.map((sailor) => (
                <tr
                  key={`${sailor.rank}-${sailor.name}`}
                  className="transition-colors hover:bg-[var(--sp-sailcloth)]/50"
                >
                  <td className="sticky left-0 z-10 bg-[var(--sp-warm-white)] px-3 py-3 text-center align-middle">
                    <span className="inline-flex justify-center">
                      <RankMedalBadge
                        rank={sailor.rank}
                        nonPodiumClassName="font-mono font-bold text-[var(--sp-harbour-teal)]"
                      />
                    </span>
                  </td>
                  <td className="sticky left-[4.5rem] z-10 min-w-44 bg-[var(--sp-warm-white)] px-3 py-3 align-middle shadow-[2px_0_0_var(--sp-cool-veil)]">
                    <p className="font-bold text-[var(--sp-harbour-shadow)]">{sailor.name}</p>
                    {sailor.category ? (
                      <p className="text-[13px] text-[var(--sp-slate-soft)]">{sailor.category}</p>
                    ) : null}
                  </td>
                  <td className="px-2 py-3 text-center align-middle font-mono text-[var(--sp-charcoal-slate)]">
                    {sailor.sailNumber || "—"}
                  </td>
                  <td className="px-2 py-3 text-center align-middle font-semibold text-[var(--sp-slate-soft)]">
                    {sailor.gender || "—"}
                  </td>
                  {showClub ? (
                    <td className="px-3 py-3 align-middle">
                      <p className="font-medium text-[var(--sp-charcoal-slate)]">
                        {sailor.club || "—"}
                      </p>
                      {sailor.schoolName ? (
                        <p className="text-[13px] text-[var(--sp-slate-soft)]">{sailor.schoolName}</p>
                      ) : null}
                    </td>
                  ) : null}
                  {Array.from({ length: maxRaces }).map((_, index) => {
                    const race = sailor.races[index];
                    if (!race) {
                      return (
                        <td key={index} className="px-2 py-3 text-center text-[var(--sp-slate-soft)]/40">
                          —
                        </td>
                      );
                    }
                    return (
                      <td
                        key={index}
                        className={`px-1.5 py-3 text-center align-middle font-mono text-xs whitespace-nowrap ${raceScoreClass(race)}`}
                        title={
                          race.code
                            ? `Race ${index + 1}: ${race.code} (${race.score} pts)${race.isDiscarded ? ", discarded" : ""}`
                            : race.isDiscarded
                              ? `Race ${index + 1}: ${race.score} pts, discarded`
                              : undefined
                        }
                      >
                        {formatBoardRaceScore(race)}
                      </td>
                    );
                  })}
                  <td className="px-2 py-3 text-center align-middle font-mono text-[var(--sp-slate-soft)]">
                    {sailor.grossScore}
                  </td>
                  <td className="px-3 py-3 text-center align-middle font-mono text-sm font-black text-[var(--sp-harbour-shadow)]">
                    {sailor.nettScore}
                  </td>
                </tr>
              ))}
              {sailors.length === 0 ? (
                <tr>
                  <td
                    colSpan={maxRaces + identityColSpan + 2}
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
          <span>Scoring: Low points win. {scoringSystem || "Discards applied after 4+ races."}</span>
          <span>
            Parentheses = discarded · RDG = Redress · DNF = Did Not Finish · DNS = Did Not Start · DSQ = Disqualified · DNC = Did Not Compete · RET = Retired
          </span>
        </div>
      </div>

      <div className="space-y-2.5 md:hidden">
        {sailors.map((sailor) => (
          <div
            key={`${sailor.rank}-${sailor.name}`}
            className="space-y-2.5 rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-3 shadow-2xs"
          >
            <div className="flex items-start justify-between gap-2">
              <div className="flex items-center gap-2">
                <RankMedalBadge
                  rank={sailor.rank}
                  className="h-7 w-7 text-xs"
                  nonPodiumClassName="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg border border-[var(--sp-harbour-teal)]/30 bg-[var(--sp-harbour-teal)]/15 font-mono text-xs font-bold text-[var(--sp-harbour-teal)]"
                />
                <div>
                  <p className="text-sm font-bold leading-tight text-[var(--sp-harbour-shadow)]">{sailor.name}</p>
                  <p className="mt-0.5 text-[13px] text-[var(--sp-slate-soft)]">
                    {[
                      sailor.sailNumber ? `Sail #${sailor.sailNumber}` : null,
                      sailor.gender === "M" ? "Male" : sailor.gender === "F" ? "Female" : sailor.gender,
                      sailor.category,
                    ]
                      .filter(Boolean)
                      .join(" · ")}
                  </p>
                </div>
              </div>
              <div className="text-right">
                <span className="text-[12px] font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">Nett</span>
                <p className="text-base font-black leading-none text-[var(--sp-harbour-shadow)]">
                  {sailor.nettScore}{" "}
                  <span className="text-[13px] font-normal text-[var(--sp-slate-soft)]">pts</span>
                </p>
              </div>
            </div>

            {(sailor.club || sailor.schoolName) && (
              <div className="rounded-lg border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] px-2.5 py-1.5 text-[13px] text-[var(--sp-charcoal-slate)]">
                {sailor.club ? <p className="font-medium">{sailor.club}</p> : null}
                {sailor.schoolName ? (
                  <p className="text-[13px] text-[var(--sp-slate-soft)]">{sailor.schoolName}</p>
                ) : null}
              </div>
            )}

            <div>
              <div className="mb-1 flex items-center justify-between text-[12px] font-bold uppercase text-[var(--sp-slate-soft)]">
                <span>Races R1–R{sailor.races.length}</span>
                <span>Total: {sailor.grossScore}</span>
              </div>
              <div className="flex flex-wrap gap-1 text-center font-mono">
                {sailor.races.map((race, index) => (
                  <div
                    key={index}
                    className={`min-w-[2.35rem] rounded border px-1 py-1 text-[11px] ${
                      race.isDiscarded
                        ? "border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] text-[var(--sp-slate-soft)]"
                        : race.score === 1
                          ? "border-amber-300 bg-amber-100 font-bold text-amber-900"
                          : race.score <= 3
                            ? "border-[var(--sp-harbour-teal)]/30 bg-[var(--sp-harbour-teal)]/15 font-semibold text-[var(--sp-harbour-teal)]"
                            : "border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] text-[var(--sp-charcoal-slate)]"
                    }`}
                  >
                    <p className="mb-0.5 font-sans text-[10px] leading-none text-[var(--sp-slate-soft)]">
                      R{index + 1}
                    </p>
                    <p className="font-black leading-tight">{formatBoardRaceScore(race)}</p>
                  </div>
                ))}
              </div>
            </div>
          </div>
        ))}

        {sailors.length === 0 ? (
          <div className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-6 text-center text-[var(--sp-slate-soft)] shadow-xs">
            {emptyMessage}
          </div>
        ) : null}
      </div>
    </div>
  );
}

import Link from "next/link";
import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import type { PublicRegattaResult } from "@/lib/queries";

/** Winner tints shared with RegattaPrizeWinners so recorded and official podiums read alike. */
const PODIUM_TINT: Record<number, string> = {
  1: "bg-[#FFF9DB] border-[#FFD700]/30",
  2: "bg-[#F5F5F5] border-[#C0C0C0]/40",
  3: "bg-[#FBF2E7] border-[#CD7F32]/30",
};

function PodiumNames({ row }: { row: PublicRegattaResult }) {
  if (row.participants?.length) {
    return (
      <>
        {row.participants.map((person, index) => (
          <span key={person.id}>
            {index > 0 && " / "}
            {person.handle && person.matchStatus === "matched" ? (
              <Link
                prefetch={false}
                href={`/sailors/${encodeURIComponent(person.handle)}`}
                className="hover:underline"
              >
                {person.sailorName || person.sourceName}
              </Link>
            ) : (
              person.sailorName || person.sourceName
            )}
          </span>
        ))}
      </>
    );
  }
  return row.handle ? (
    <Link
      prefetch={false}
      href={`/sailors/${encodeURIComponent(row.handle)}`}
      className="hover:underline"
    >
      {row.sailorName}
    </Link>
  ) : (
    <>{row.sailorName}</>
  );
}

/** Finishing positions are useful even when the organiser's prize rules are unavailable. */
export function RegattaFleetPodium({ results }: { results: readonly PublicRegattaResult[] }) {
  const leaders = results
    .filter((row) => row.rank >= 1 && row.rank <= 3 && !row.isDns && !row.isOverseasCommitment)
    .slice()
    .sort((a, b) => a.rank - b.rank);
  if (!leaders.length) return null;
  return (
    <section aria-label="Recorded podium" className="space-y-3">
      <div>
        <h2 className="text-lg font-bold text-[var(--sp-harbour-shadow)]">Recorded podium</h2>
        <p className="mt-1 text-xs text-[var(--sp-charcoal-slate)]">
          Top finishers in the published results. Official prize categories have not been verified
          for this fleet.
        </p>
      </div>
      <ol className="grid gap-3 sm:grid-cols-3">
        {leaders.map((row) => {
          const meta = [row.sailNumber, row.nationality].filter(Boolean).join(" · ");
          return (
            <li
              key={row.resultId}
              className={`flex items-center gap-3 rounded-2xl border p-3.5 shadow-2xs ${PODIUM_TINT[row.rank] ?? "bg-[var(--sp-warm-white)] border-[var(--sp-cool-veil)]"}`}
            >
              <RankMedalBadge rank={row.rank} className="h-7 w-7 text-xs" />
              <div className="min-w-0 flex-1">
                <p className="truncate text-sm font-bold text-[var(--sp-harbour-shadow)]">
                  <PodiumNames row={row} />
                </p>
                {meta && (
                  <p className="truncate text-xs text-[var(--sp-charcoal-slate)]">{meta}</p>
                )}
              </div>
              {row.nettScore != null && (
                <div className="text-right">
                  <span className="font-mono text-sm font-black text-[var(--sp-harbour-teal)]">
                    {row.nettScore}
                  </span>
                  <span className="block text-[10px] text-[var(--sp-slate-soft)]">nett</span>
                </div>
              )}
            </li>
          );
        })}
      </ol>
    </section>
  );
}

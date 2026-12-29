import { RankMedalBadge } from "@/components/ui/RankMedalBadge";

const PODIUM_TINT: Record<number, string> = {
  1: "bg-[#FFF9DB] border-[#FFD700]/30",
  2: "bg-[#F5F5F5] border-[#C0C0C0]/40",
  3: "bg-[#FBF2E7] border-[#CD7F32]/30",
};

export type BoardScorecardPodiumEntry = {
  rank: number;
  name: string;
  detail?: string;
  nettScore: number | string;
};

export function BoardScorecardPodium({ entries }: { entries: readonly BoardScorecardPodiumEntry[] }) {
  const podium = entries
    .filter((entry) => entry.rank >= 1 && entry.rank <= 3)
    .slice()
    .sort((a, b) => a.rank - b.rank)
    .slice(0, 3);
  if (podium.length < 3) return null;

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
        {podium.map((entry) => (
          <li
            key={`${entry.rank}-${entry.name}`}
            className={`flex items-center gap-3 rounded-2xl border p-3.5 shadow-2xs ${
              PODIUM_TINT[entry.rank] ?? "bg-[var(--sp-warm-white)] border-[var(--sp-cool-veil)]"
            }`}
          >
            <RankMedalBadge rank={entry.rank} className="h-7 w-7 text-xs" />
            <div className="min-w-0 flex-1">
              <p className="truncate text-sm font-bold text-[var(--sp-harbour-shadow)]">{entry.name}</p>
              {entry.detail ? (
                <p className="truncate text-xs text-[var(--sp-charcoal-slate)]">{entry.detail}</p>
              ) : null}
            </div>
            <div className="text-right">
              <span className="font-mono text-sm font-black text-[var(--sp-harbour-teal)]">
                {entry.nettScore}
              </span>
              <span className="block text-[10px] text-[var(--sp-slate-soft)]">nett</span>
            </div>
          </li>
        ))}
      </ol>
    </section>
  );
}

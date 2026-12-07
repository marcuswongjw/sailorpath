"use client";

import { profileIlcaClassOf, profileIlcaLabel } from "@/lib/profileClasses";

import Link from "next/link";
import { Trophy } from "lucide-react";
import { describeProfileRank } from "./rankBasis";
import type { SeriesStandingProps } from "./types";

export type ProfileStandingCardProps = {
  standing: SeriesStandingProps;
  standingIsIlca: boolean;
  seriesDnsCount: number;
  cardClass: string;
};

/**
 * National ranking strip showing series standing or ILCA 4 ranking.
 * Desktop: 5-column grid of regatta scores. Mobile: condensed list.
 */
export function ProfileStandingCard({
  standing,
  standingIsIlca,
  seriesDnsCount,
  cardClass,
}: ProfileStandingCardProps) {
  const ilcaClass = profileIlcaClassOf(standing.boatClass) || "ilca4";
  const rank = describeProfileRank({
    standing,
    boatClass: standingIsIlca ? ilcaClass : "optimist",
  });

  // Determine which 3 of the 5 regattas count toward Best 3 of 5
  const validIndices: { index: number; score: number }[] = [];
  for (let i = 0; i < 5; i++) {
    const r = standing.rScores[i];
    if (!r || !r.regattaName || r.regattaName === "—") continue;
    if (standingIsIlca) {
      if (r.score > 0 && !r.isDNS) validIndices.push({ index: i, score: r.score });
    } else {
      const optEmpty = Boolean(r.isDNS && r.score === 0 && !r.isOverseasCommitment);
      if (!optEmpty) validIndices.push({ index: i, score: r.score });
    }
  }
  const showCountedBadges = validIndices.length > 3;
  const countedSet = new Set(
    [...validIndices]
      .sort((a, b) => (standingIsIlca ? b.score - a.score : a.score - b.score))
      .slice(0, 3)
      .map((item) => item.index)
  );

  return (
    <section
      id="profile-standing"
      className={`${cardClass} p-4 sm:p-5 scroll-mt-28`}
    >
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div className="flex items-start gap-2.5 min-w-0">
          <div
            className={`mt-0.5 flex h-7 w-7 shrink-0 items-center justify-center rounded-full ${
              standingIsIlca
                ? "bg-aqua-mist text-harbour"
                : "bg-racing-mist/30 text-racing-orange"
            }`}
          >
            <Trophy className="h-3.5 w-3.5" />
          </div>
          <div>
            <p className="text-[13px] font-bold text-harbour-shadow">
              {standingIsIlca ? `${profileIlcaLabel(ilcaClass)} standing` : "Optimist standing"}
            </p>
            <p className="text-[13px] text-slate-soft mt-0.5">
              {standingIsIlca ? `Rank basis: ${rank.basisLabel.toLowerCase()}` : standing.fleet?.toLowerCase() === "gold" ? "Singapore Optimist Gold Fleet Ranking" : `Rank basis: ${rank.basisLabel.toLowerCase()}`}
            </p>
            <p className="text-[12px] text-slate-soft mt-0.5">{rank.cycleLabel}</p>
          </div>
        </div>
        <div className="text-right">
          <p className="text-lg sm:text-xl font-black tabular-nums text-harbour-shadow">
            {rank.hasRank ? rank.rankLabel : "—"}
          </p>
          <p className="text-[13px] text-slate-soft mt-1 tabular-nums">
            Best 3 of 5{" "}
            <span className="font-bold text-charcoal">
              {standing.best3of5}
              {standingIsIlca ? " pts" : ""}
            </span>
          </p>
        </div>
      </div>

      <p className="mt-3 text-[13px] leading-relaxed text-slate-soft">
        {standingIsIlca ? "Best three of five scoring events. Higher points are better." : "Best 3 out of 5 ranking regattas"}
      </p>

      {/* Desktop: 5-column score grid */}
      <div className="mt-4 hidden sm:grid grid-cols-5 gap-2">
        {Array.from({ length: 5 }).map((_, i) => {
          const r = standing.rScores[i];
          const shortName = r?.regattaName
            ? r.regattaName
                .replace(/National Ranking Series/i, "NRS")
                .replace(/National Regatta/i, "NR")
                .replace(/Championships?/i, "Champs")
            : null;
          const slotEmpty =
            !r || r.regattaName === "—" || r.regattaName === "";
          const optimistEmpty =
            !standingIsIlca &&
            Boolean(
              r &&
                r.isDNS &&
                r.score === 0 &&
                !r.isOverseasCommitment
            );
          const empty = slotEmpty || optimistEmpty;
          const showIlcaScore = standingIsIlca && r && !slotEmpty;
          const isCounted = showCountedBadges && countedSet.has(i);
          const isDropped = showCountedBadges && !empty && !countedSet.has(i);
          return (
            <div
              key={i}
              className={`rounded-xl border px-2 py-3 text-center min-h-[5.5rem] flex flex-col transition-opacity ${
                isCounted
                  ? standingIsIlca
                    ? "border-harbour/40 bg-aqua-mist/35"
                    : "border-racing-orange/35 bg-racing-mist/15"
                  : isDropped
                    ? "border-cool-veil bg-sailcloth/40 opacity-65"
                    : "border-cool-veil bg-sailcloth/60"
              }`}
              title={r?.regattaName}
            >
              <div className="flex items-center justify-center gap-1">
                <p
                  className={`text-[13px] font-bold tracking-wide ${
                    standingIsIlca ? "text-harbour" : "text-racing-orange"
                  }`}
                >
                  R{i + 1}
                </p>
                {isCounted && (
                  <span className="rounded bg-harbour/10 px-1 py-0.5 text-[9px] font-bold uppercase tracking-wider text-harbour">
                    In
                  </span>
                )}
                {isDropped && (
                  <span className="rounded bg-cool-veil/70 px-1 py-0.5 text-[9px] font-semibold uppercase tracking-wider text-slate-soft">
                    Drop
                  </span>
                )}
              </div>
              <p className="text-[12px] sm:text-[13px] font-medium text-charcoal leading-snug mt-1.5 line-clamp-2 flex-1 px-0.5">
                {empty && !showIlcaScore ? "—" : shortName || "—"}
              </p>
              {showIlcaScore ? (
                <div className="mt-2 space-y-0.5">
                  <p className="text-lg font-black text-harbour-shadow tabular-nums leading-none">
                    {r!.finishPlace != null && r!.finishPlace > 0
                      ? `#${r!.finishPlace}`
                      : "DNC"}
                  </p>
                  <p className="text-[13px] font-bold text-harbour tabular-nums">
                    {r!.score} pts
                  </p>
                </div>
              ) : (
                <p className="text-xl font-black text-charcoal tabular-nums mt-2">
                  {empty
                    ? "—"
                    : `${r!.score}${r!.isOverseasCommitment ? "†" : r!.isDNS ? "*" : ""}${r!.isCarryForward ? " CF" : ""}`}
                </p>
              )}
            </div>
          );
        })}
      </div>

      {/* Mobile: condensed list */}
      <ul className="mt-4 sm:hidden divide-y divide-cool-veil rounded-xl border border-cool-veil bg-sailcloth/40 overflow-hidden">
        {Array.from({ length: 5 }).map((_, i) => {
          const r = standing.rScores[i];
          const empty =
            !r ||
            r.regattaName === "—" ||
            (r.isDNS &&
              r.score === 0 &&
              !r.isOverseasCommitment &&
              r.finishPlace == null &&
              !standingIsIlca);
          const ilcaMiss =
            standingIsIlca &&
            r &&
            (r.finishPlace == null || r.finishPlace <= 0) &&
            (r.isDNS || r.score === 0);
          const isCounted = showCountedBadges && countedSet.has(i);
          const isDropped = showCountedBadges && !empty && !countedSet.has(i);
          return (
            <li
              key={i}
              className={`flex items-center justify-between gap-3 px-3.5 py-3 ${
                isCounted
                  ? standingIsIlca
                    ? "bg-aqua-mist/25"
                    : "bg-racing-mist/10"
                  : isDropped
                    ? "opacity-65"
                    : ""
              }`}
            >
              <div className="min-w-0 flex items-center gap-2.5">
                <span
                  className={`shrink-0 text-[13px] font-bold w-6 ${
                    standingIsIlca ? "text-harbour" : "text-racing-orange"
                  }`}
                >
                  R{i + 1}
                </span>
                <span className="text-[13px] font-medium text-charcoal truncate">
                  {empty && !standingIsIlca
                    ? "—"
                    : r?.regattaName && r.regattaName !== "—"
                      ? r.regattaName
                      : "—"}
                </span>
                {isDropped && (
                  <span className="shrink-0 rounded bg-cool-veil/70 px-1.5 py-0.5 text-[9px] font-semibold uppercase tracking-wider text-slate-soft">
                    Drop
                  </span>
                )}
              </div>
              {standingIsIlca && r && r.regattaName !== "—" ? (
                <span className="shrink-0 text-right">
                  <span className="block text-base font-black text-harbour-shadow tabular-nums leading-none">
                    {r.finishPlace != null && r.finishPlace > 0
                      ? `#${r.finishPlace}`
                      : ilcaMiss || r.isDNS
                        ? "DNC"
                        : "—"}
                  </span>
                  <span className="block text-[13px] font-bold text-harbour tabular-nums mt-0.5">
                    {r.score} pts
                  </span>
                </span>
              ) : (
                <span className="shrink-0 text-lg font-black text-charcoal tabular-nums">
                  {empty
                    ? "—"
                    : `${r!.score}${r!.isOverseasCommitment ? "†" : r!.isDNS ? "*" : ""}${r!.isCarryForward ? " CF" : ""}`}
                </span>
              )}
            </li>
          );
        })}
      </ul>

      {!standingIsIlca && (
        <p className="mt-3 text-[13px] text-slate-soft leading-relaxed">
          <span className="font-bold text-charcoal">Key: </span>
          <span className="tabular-nums font-medium">CF</span> = carry-forward ·{" "}
          <span className="tabular-nums font-medium">*</span> = DNS (did not start;
          series score = fleet size + 1) ·{" "}
          <span className="tabular-nums font-medium">†</span> = overseas commitment
        </p>
      )}
      {!standingIsIlca && seriesDnsCount > 0 && (
        <p className="mt-1.5 text-[13px] text-slate-soft leading-relaxed">
          {seriesDnsCount} missed ranking{" "}
          {seriesDnsCount === 1 ? "event" : "events"} in this window
          (DNS) — listed under Results below and on the position trend.
        </p>
      )}
      {standing.trendNote && (
        <p className="mt-2 text-[13px] font-bold text-harbour">
          {standing.trendNote}
        </p>
      )}
      <Link
        href={
          standingIsIlca
            ? `/sg/${ilcaClass}`
            : `/sg/optimist/${String(standing.fleet).toLowerCase()}`
        }
        className="inline-flex items-center gap-1 mt-2 text-[12px] font-bold text-harbour hover:text-harbour-shadow"
      >
        {standingIsIlca
          ? `View full ${profileIlcaLabel(ilcaClass)} standings →`
          : `View full ${standing.fleet} standings →`}
      </Link>
    </section>
  );
}

import { isSingaporeNationality } from "@/lib/ilca4NationalList";
import { isProfileIlcaClass, profileIlcaLabel, type ProfileIlcaClass } from "@/lib/profileClasses";
/**
 * Labels for the profile rank so a visitor can tell an official-list
 * place from a rank calculated only from recorded results.
 */

export type ProfileBoatClass = "optimist" | ProfileIlcaClass;

export type RankBasisKind = "official-list" | "recorded-results" | "series";

type StandingLike = {
  overallRank?: number | null;
  fleetSize?: number | null;
  periodLabel?: string | null;
  fleet?: string | null;
  unrestricted?: boolean | null;
  rankBasis?: "official-list" | "recorded-results" | null;
} | null;

export type ProfileRankPresentation = {
  hasRank: boolean;
  /** Spoken form, e.g. "12 of 36". */
  rankLabel: string;
  rank: number | null;
  fleetSize: number | null;
  /** Short basis next to the figure. */
  basisLabel: string;
  /** One-sentence explanation for the info control. */
  basisDetail: string;
  /** Series or cutoff, without repeating the basis. */
  cycleLabel: string;
  emptyMessage: string;
};

function formatRankCycleLabel(label: string): string {
  return label.replace(/\b(\d{4}-\d{2}-\d{2})\b/g, (ymd) => {
    const date = new Date(`${ymd}T00:00:00Z`);
    if (Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== ymd) return ymd;
    return new Intl.DateTimeFormat("en-SG", {
      day: "numeric",
      month: "short",
      year: "numeric",
      timeZone: "UTC",
    }).format(date);
  });
}

export function rankBasisKind(
  standing: StandingLike,
  boatClass: ProfileBoatClass
): RankBasisKind {
  if (!isProfileIlcaClass(boatClass)) return "series";
  if (
    standing?.rankBasis === "recorded-results" ||
    standing?.unrestricted === true
  ) {
    return "recorded-results";
  }
  return "official-list";
}

function usableRank(standing: StandingLike): {
  rank: number;
  fleetSize: number;
} | null {
  const rank = Number(standing?.overallRank);
  const fleetSize = Number(standing?.fleetSize);
  if (!Number.isFinite(rank) || rank <= 0) return null;
  if (!Number.isFinite(fleetSize) || fleetSize <= 0) return null;
  return { rank, fleetSize };
}

export type SingaporeNationalRankingClass = "optimist" | "ilca4" | "ilca6";

/** Classes backed by an official Singapore national ranking board. */
export function isSingaporeNationalRankingClass(
  boatClass: string | null | undefined
): boatClass is SingaporeNationalRankingClass {
  return boatClass === "optimist" || boatClass === "ilca4" || boatClass === "ilca6";
}

/**
 * Only Singapore sailors who hold a position on a Singapore national ranking
 * (Optimist, ILCA 4, or ILCA 6) should display the profile rank section.
 */
export function shouldShowProfileRankSection(input: {
  nationality?: string | null;
  boatClass: string | null | undefined;
  standing: StandingLike;
}): boolean {
  if (!isSingaporeNationality(input.nationality)) return false;
  if (!isSingaporeNationalRankingClass(input.boatClass)) return false;
  if (usableRank(input.standing) == null) return false;
  if (
    isProfileIlcaClass(input.boatClass) &&
    rankBasisKind(input.standing, input.boatClass) === "recorded-results"
  ) {
    return false;
  }
  return true;
}

export function describeProfileRank(input: {
  standing: StandingLike;
  boatClass: ProfileBoatClass;
}): ProfileRankPresentation {
  const { standing, boatClass } = input;
  const kind = rankBasisKind(standing, boatClass);
  const numbers = usableRank(standing);
  const className = isProfileIlcaClass(boatClass) ? profileIlcaLabel(boatClass) : "Optimist";
  const rawCycle = String(standing?.periodLabel || "").trim();
  const cycleLabel = formatRankCycleLabel(
    rawCycle.replace(/^ILCA\s*[467]\s*·\s*/i, "").trim() || "This series",
  );

  const basisLabel =
    kind === "recorded-results"
      ? "Recorded results"
      : kind === "official-list"
        ? "Official national list"
        : standing?.fleet
          ? standing.fleet.toLowerCase() === "gold" ? "Singapore Optimist Gold Fleet" : `${standing.fleet} fleet series`
          : "Series ranking";

  const basisDetail =
    kind === "recorded-results"
      ? `Calculated from recorded ${className} results. This sailor is not on the managed national ranking list.`
      : kind === "official-list"
        ? `Place on the managed ${className} national ranking list for this series.`
        : "";

  return {
    hasRank: numbers != null,
    rankLabel: numbers ? `${numbers.rank} of ${numbers.fleetSize}` : "",
    rank: numbers?.rank ?? null,
    fleetSize: numbers?.fleetSize ?? null,
    basisLabel,
    basisDetail,
    cycleLabel,
    emptyMessage: `No ranked ${className} results for this series yet.`,
  };
}

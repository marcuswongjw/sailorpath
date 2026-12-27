import { getSailorPrizes, mergeSailorPrizes } from "@/lib/sailorPrizes";
import { loadSailorPrizeAwards } from "@/lib/loadSailorPrizeAwards";
import { PROFILE_ILCA_CLASSES, profileIlcaClassOf, profileIlcaLabel } from "@/lib/profileClasses";
import type { SailorProfileViewProps, SeriesStandingProps } from "@/components/sailor-profile/types";
import {
  getSailorSeriesStanding,
  getSailorIlcaStanding,
  getRaceObservationsForSailor,
  getEquipmentLogsForSailor,
  type SailorMapped,
} from "@/lib/queries";
import { loadShareSailorResults } from "@/lib/publicShareData";
import {
  toPublicEquipmentProps,
  toPublicSailorProps,
} from "@/lib/publicSailor";
import { isProfileIlcaClass } from "@/lib/profileClasses";
import { isExplicitGuest, isSgpNationality } from "@/lib/seriesMembership";

type ResultRow = Awaited<ReturnType<typeof loadShareSailorResults>>[number];

export async function buildSailorProfileView(opts: {
  sailor: SailorMapped;
  results?: ResultRow[];
  canSeePrivate: boolean;
  canClaim: boolean;
  isOwner: boolean;
  isLoggedIn: boolean;
  editIntent?: boolean;
  claimIntent?: boolean;
  claimRef?: string | null;
  followControl?: SailorProfileViewProps["followControl"];
}): Promise<SailorProfileViewProps> {
  const sailor = opts.sailor;
  const canSeePrivate = opts.canSeePrivate;
  const results = opts.results ?? await loadShareSailorResults(sailor.id);
  const ilcaStandings: Partial<Record<typeof PROFILE_ILCA_CLASSES[number], SeriesStandingProps | null>> = {};
  let seriesStanding: SeriesStandingProps | null | undefined;
  let observations: SailorProfileViewProps["initialObservations"] = [];
  let equipmentHistory: SailorProfileViewProps["initialEquipmentHistory"] = [];

  const mayHaveIlca = Boolean(sailor.sailNumberIlca4 || sailor.ilca4NationalList);
  if (canSeePrivate) {
    const [obs, equipHist] = await Promise.all([
      getRaceObservationsForSailor(sailor.id, { includePrivate: true }).catch(() => []),
      getEquipmentLogsForSailor(sailor.id).catch(() => []),
    ]);
    observations = obs;
    equipmentHistory = equipHist;
  }

  const hasOptimistResult = (results || []).some((result) => {
    const boatClass = String(result.boatClass ?? "").trim().toLowerCase();
    return boatClass === "" || boatClass === "optimist" || boatClass.includes("optimist");
  });
  const isSgpSailor = isSgpNationality(sailor.nationality);
  const hasSeriesStamp = Boolean(sailor.currentFleet || sailor.goldEntryDate || sailor.silverEntryDate);
  const mayHaveSingaporeSeries =
    isSgpSailor &&
    !isExplicitGuest(sailor) &&
    (hasSeriesStamp || hasOptimistResult);

  if (mayHaveSingaporeSeries) {
    seriesStanding = await getSailorSeriesStanding(
      sailor.id,
      undefined,
      sailor
    ).catch(() => null);
  }

  if (isSgpSailor) {
    const presentIlcaClasses = new Set((results || []).map((result) => profileIlcaClassOf(result.boatClass)).filter(Boolean));
    if (mayHaveIlca && !presentIlcaClasses.size) presentIlcaClasses.add("ilca4");
    for (const key of ["ilca4", "ilca6"] as const) {
      if (!presentIlcaClasses.has(key)) continue;
      const standing = await getSailorIlcaStanding(sailor.id, profileIlcaLabel(key)).catch(() => null);
      if (standing && standing.rankBasis !== "recorded-results") {
        ilcaStandings[key] = standing;
      }
    }
  }

  const resultAwards = await loadSailorPrizeAwards(sailor, results || []).catch(() => []);
  const publicSailor = toPublicSailorProps(sailor, { canSeePrivate });
  const initialPrizeAwards = mergeSailorPrizes(
    getSailorPrizes(publicSailor, (results || []).map((result) => ({ ...result, boatClass: result.boatClass ?? "Optimist" }))),
    resultAwards,
  );

  return {
    initialPrizeAwards,
    initialSailor: publicSailor,
    initialResults: (results || []).map((r) => ({
      id: r.resultId || r.regattaId,
      resultId: r.resultId,
      regattaSlug: r.regattaSlug,
      regattaId: r.regattaId,
      regattaName: r.regattaName,
      regattaDate: r.regattaDate,
      division: r.division,
      fleetSize: r.fleetSize,
      totalFleetSize: r.fleetSize,
      rank: r.rank,
      nettScore: r.nettScore,
      totalScore: r.totalScore,
      isDns: r.isDns,
      isDNS: r.isDns,
      isOverseasCommitment: r.isOverseasCommitment,
      raceCount: r.raceCount,
      geography: r.geography,
      countsForRanking: r.countsForRanking !== false,
      boatClass: r.boatClass ?? "Optimist",
      entryLabel: r.entryLabel,
      entrySailNumber: r.entrySailNumber,
      entryBoardNumber: r.entryBoardNumber,
      entryType: r.entryType,
      participants: r.participants,
      raceResults: r.raceResults,
    })),
    initialEquipment: toPublicEquipmentProps(sailor, canSeePrivate),
    initialSeriesStanding: seriesStanding,
    initialIlcaStanding: ilcaStandings.ilca4,
    initialIlcaStandings: ilcaStandings,
    initialObservations: observations || [],
    initialEquipmentHistory: equipmentHistory || [],
    canSeePrivate,
    canClaim: opts.canClaim,
    isOwner: opts.isOwner,
    isLoggedIn: opts.isLoggedIn,
    profileClaimed: Boolean(sailor.parentId),
    profileVerified: Boolean(sailor.parentId),
    initialEdit: opts.isOwner && Boolean(opts.editIntent),
    initialClaimOpen: opts.canClaim && Boolean(opts.claimIntent),
    claimRef: opts.claimRef ?? null,
    followControl: opts.followControl ?? {
      sailorId: sailor.id,
      following: false,
      disabled: opts.isOwner,
      nextPath: `/sailors/${encodeURIComponent(sailor.handle)}`,
    },
  };
}

export function publicProfileSailLine(
  sailor: { sailNumber?: string | null; sailNumberIlca4?: string | null; boardNumber?: string | null; nationality?: string | null },
  openingClass: string,
  formatSailNumber: (sail: string, nationality?: string | null) => string | null
) {
  if (isProfileIlcaClass(openingClass)) {
    return sailor.sailNumberIlca4 ? `ILCA ${sailor.sailNumberIlca4}` : null;
  }
  return sailor.sailNumber
    ? `Sail ${formatSailNumber(sailor.sailNumber, sailor.nationality) || sailor.sailNumber}`
    : null;
}

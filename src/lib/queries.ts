import { encodeServerSnapshot, decodeServerSnapshot } from "@/lib/serverSnapshotCodec";
import { toPublicRegattaResult } from "@/lib/publicRegattaResult";
import { singleFlight } from "@/lib/singleFlight";
import { publicProfileRegattaCondition } from "@/lib/publicProfileResults";
import { missingFallbackSheets } from "@/lib/resultSheetIdentity";
import { unstable_cache } from "next/cache";
import {
  CACHE_TAG_FLEET_RANKINGS,
  CACHE_TAG_ILCA_RANKINGS,
  CACHE_TAG_PUBLIC_REGATTAS,
  PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
  PUBLIC_DATA_REVALIDATE_SECONDS,
} from "@/lib/cacheTags";
import { PUBLIC_RANKING_REGATTA_STATUS } from "@/lib/regattaStatus";
import {
  db,
  DbUnavailableError,
  extractDatabaseDiagnostic,
  formatDbError,
  isMissingDatabaseSchemaError,
  ensureCoreSchema,
  isRetryableDatabaseConnectionError,
  withDatabaseRetry,
} from "@/db";
import { restoreBestNettHiddenAsDns, restoreBestNettHiddenAsDnsByRegatta } from "@/lib/restoreFinisherRank";
import {
  sailors,
  regattas,
  regattaEvents,
  regattaResults,
  regattaRaceResults,
  regattaResultParticipants,
  profiles,
  raceObservations,
  equipmentLogs,
  sailorAliases,
  coachAccessRequests,
} from "@/db/schema";
import {
  calculateRankings,
  divisionCountsOnFleet,
  regattaCountsForRanking,
  overallRankOnBoard,
  periodBounds,
  periodLabel,
  resolveSailorFleet,
  type Period,
  type RankedSailor,
  type SailorRecord,
  type RegattaRecord,
  type RegattaResultRecord,
  type RegattaScoreSlot,
} from "@/lib/ranking";

import { applyProjectedGoldParticipationDropped } from "@/lib/goldFleetDrop";
import { applyProjectedSilverParticipationDropped } from "@/lib/silverSeriesDrop";
import { currentPeriodFromSgToday, todayYmdSg } from "@/lib/datesSg";
import { contactEmail } from "@/lib/telegram/email";
import { superadminRoleDecision, type AppRole } from "@/lib/superadminEmail";
import { normalizeGender } from "@/lib/gender";
import {
  isExplicitGuest,
  isSgpNationality,
  normalizeSgSeriesMembership,
} from "@/lib/seriesMembership";
import {
  computeIlcaRankings,
  ilcaRankingRegattas,
  ilcaSquadCutoff,
  isIlcaSeriesClass,
  type IlcaBoatClass,
  type IlcaIntakeKind,
  type IlcaRankedSailor,
} from "@/lib/ilcaRanking";
import {
  ILCA6_STATIC_REGATTAS,
  getStaticIlca6Results,
  getStaticIlca6RankingsData,
} from "@/lib/ilca6ResultsData";
import {
  getStaticIlca7Results,
  getStaticIlca7RankingsData,
} from "@/lib/ilca7ResultsData";
import {
  TWENTY_NINER_STATIC_REGATTAS,
  getStatic29erResults,
  matchesCsc29erStaticSlug,
} from "@/lib/results29erData";
import type { OfficialRaceResultInput } from "@/types/raceResult";
import { displayedResultVerificationStatus } from "@/lib/resultVerification";
import {
  asc,
  desc,
  eq,
  exists,
  inArray,
  or,
  and,
  isNotNull,
  sql,
} from "drizzle-orm";

export type SailorMapped = SailorRecord & {
  isPublicWeight?: boolean;
  isPublicDob?: boolean;
  isPublicEquipment?: boolean;
  showSchoolOnPublicProfile?: boolean;
  showEquipmentOnPublicProfile?: boolean;
  showProfilePhotoOnPublicProfile?: boolean;
  showSocialLinksOnPublicProfile?: boolean;
  showSailingMilestonesOnPublicProfile?: boolean;
  sailingJourney?: string | null;
  ilca4NationalList?: boolean | null;
  hullBrand?: string | null;
  sailMake?: string | null;
  foilBrand?: string | null;
  mast?: string | null;
  equipmentNotes?: string | null;
  hullBrandIlca4?: string | null;
  sailMakeIlca4?: string | null;
  foilBrandIlca4?: string | null;
  mastIlca4?: string | null;
  equipmentNotesIlca4?: string | null;
  nationalityFromSail?: boolean | null;
};

export type RegattaResultParticipantView = {
  id: string;
  resultId: string;
  sailorId: string | null;
  sailorName: string | null;
  handle: string | null;
  sourceName: string;
  displayOrder: number;
  role: "solo" | "helm" | "crew" | "member" | "unknown";
  matchStatus: "matched" | "needs_review" | "unresolved";
  rankingCredit: boolean;
  /** False when the sailor record has no owner. Omitted when claim state is unknown. */
  profileClaimed?: boolean;
};

/** Public result row, keeping entry metadata additive for existing consumers. */
export type PublicRegattaResult = {
  resultId: string;
  sailorId: string;
  regattaId: string;
  rank: number;
  nettScore: number | null;
  totalScore: number | null;
  isDns: boolean;
  isOverseasCommitment: boolean;
  sailorName: string;
  sailNumber: string;
  handle: string;
  gender?: string | null;
  sailorGender?: string | null;
  birthYear?: number | null;
  nationality?: string | null;
  sailorNationality?: string | null;
  entryLabel?: string | null;
  entrySailNumber?: string | null;
  entryBoardNumber?: string | null;
  entryType?: "individual" | "crew" | null;
  flight?: string | null;
  /** False when this result's sailor has no owner. Omitted when claim state is unknown. */
  profileClaimed?: boolean;
  participants?: RegattaResultParticipantView[];
  raceResults: Array<OfficialRaceResultInput & { regattaResultId?: string }>;
};

function mapSailor(row: typeof sailors.$inferSelect): SailorMapped {
  return {
    id: row.id,
    name: row.name,
    handle: row.handle,
    sailNumber: row.sailNumber,
    sailNumberIlca4: row.sailNumberIlca4,
    boardNumber: row.boardNumber,
    ilca4NationalList: row.ilca4NationalList,
    ilca6NationalList: row.ilca6NationalList,
    club: row.club,
    school: row.school,
    nationality: row.nationality,
    nationalityFromSail: row.nationalityFromSail,
    avatarUrl: row.avatarUrl,
    parentId: row.parentId,
    ownerRelation: (row as { ownerRelation?: string | null }).ownerRelation,
    goldEntryDate: row.goldEntryDate,
    silverEntryDate: row.silverEntryDate,
    dropDate: row.dropDate,
    // Normalize legacy Gold/Silver tags to Series for ranking + UI
    currentFleet: (() => {
      const n = normalizeSgSeriesMembership(row.currentFleet);
      if (n) return n;
      if (row.currentFleet == null || row.currentFleet === "") return row.currentFleet;
      return row.currentFleet;
    })(),

    dob: row.dob,
    weight: row.weight,
    bio: row.bio,
    gender: row.gender,
    nationalSquadStatus: row.nationalSquadStatus,
    instagram: row.instagram,
    facebook: row.facebook,
    natSquadStatusJan25: row.natSquadStatusJan25,
    natSquadStatusJul25: row.natSquadStatusJul25,
    natSquadStatusJan26: row.natSquadStatusJan26,
    natSquadStatusJul26: row.natSquadStatusJul26,
    natSquadStatusJan27: row.natSquadStatusJan27,
    natSquadStatusJul27: row.natSquadStatusJul27,
    histRankingJun24: row.histRankingJun24,
    histRankingDec24: row.histRankingDec24,
    histRankingJun25: row.histRankingJun25,
    histRankingDec25: row.histRankingDec25,
    histRankingJun26: row.histRankingJun26,
    histRankingDec26: row.histRankingDec26,
    worlds: row.worlds,
    european: row.european,
    asian: row.asian,
    seaGames: row.seaGames,
    isPublicWeight: row.isPublicWeight,
    isPublicDob: row.isPublicDob,
    isPublicEquipment: row.isPublicEquipment,
    showSchoolOnPublicProfile: row.showSchoolOnPublicProfile,
    showEquipmentOnPublicProfile: row.showEquipmentOnPublicProfile,
    showProfilePhotoOnPublicProfile: row.showProfilePhotoOnPublicProfile,
    showSocialLinksOnPublicProfile: row.showSocialLinksOnPublicProfile,
    showSailingMilestonesOnPublicProfile:
      row.showSailingMilestonesOnPublicProfile,
    sailingJourney: (row as { sailingJourney?: string | null }).sailingJourney,
    hullBrand: row.hullBrand,
    sailMake: row.sailMake,
    foilBrand: row.foilBrand,
    mast: row.mast,
    equipmentNotes: row.equipmentNotes,
    hullBrandIlca4: row.hullBrandIlca4,
    sailMakeIlca4: row.sailMakeIlca4,
    foilBrandIlca4: row.foilBrandIlca4,
    mastIlca4: row.mastIlca4,
    equipmentNotesIlca4: row.equipmentNotesIlca4,
  };
}

export type SeriesStanding = {
  period: Period;
  periodLabel: string;
  fleet: "Gold" | "Silver";
  overallRank: number;
  fleetSize: number;
  best3of5: number;
  rScores: RegattaScoreSlot[];
  trendNote: string;
};

/** ILCA 4 (or 6) Best 3 of 5 high-points strip for a profile */
export type IlcaSeriesStanding = {
  periodLabel: string;
  fleet: "Open";
  overallRank: number;
  fleetSize: number;
  best3of5: number;
  rScores: RegattaScoreSlot[];
  trendNote: string;
  boatClass: IlcaBoatClass;
  /** True when ranking used unrestricted board (not national list only) */
  unrestricted?: boolean;
  /** official-list = managed national list; recorded-results = not on that list */
  rankBasis?: "official-list" | "recorded-results";
};

export function isRetryableDbConnectionError(errorMessage: string): boolean {
  return isRetryableDatabaseConnectionError(errorMessage);
}

function isDatabaseUuid(value: string): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i.test(
    value
  );
}

async function withDb<T>(fn: () => Promise<T>, label = "public.read"): Promise<T> {
  try {
    return await withDatabaseRetry(fn, { label });
  } catch (e) {
    if (isMissingDatabaseSchemaError(e)) {
      try {
        if (typeof ensureCoreSchema === "function") {
          await ensureCoreSchema();
        }
        return await withDatabaseRetry(fn, { label });
      } catch (retryErr) {
        throw new DbUnavailableError("Database unavailable", extractDatabaseDiagnostic(retryErr));
      }
    }
    throw new DbUnavailableError("Database unavailable", extractDatabaseDiagnostic(e));
  }
}

export async function listSailors() {
  return withDb(async () => {
    const rows = await db.select().from(sailors).orderBy(asc(sailors.name));
    return rows.map(mapSailor);
  }, "public.sailors.list");
}

export async function getSailorByHandle(handle: string) {
  return withDb(async () => {
    const h = String(handle || "").trim().toLowerCase();
    if (!h) return null;

    const [row] = await db
      .select()
      .from(sailors)
      .where(eq(sailors.handle, h))
      .limit(1);
    if (row) return mapSailor(row);

    // Previous handles kept as aliases after a rename
    const [alias] = await db
      .select({ sailorId: sailorAliases.sailorId })
      .from(sailorAliases)
      .where(eq(sailorAliases.aliasName, h))
      .limit(1);
    if (!alias) return null;

    const [viaAlias] = await db
      .select()
      .from(sailors)
      .where(eq(sailors.id, alias.sailorId))
      .limit(1);
    return viaAlias ? mapSailor(viaAlias) : null;
  }, "public.sailor.lookup");
}

/** Columns a public profile, share card, and series standing actually read. */
const publicSailorColumns = {
  id: sailors.id,
  name: sailors.name,
  handle: sailors.handle,
  sailNumber: sailors.sailNumber,
  sailNumberIlca4: sailors.sailNumberIlca4,
  boardNumber: sailors.boardNumber,
  ilca4NationalList: sailors.ilca4NationalList,
  ilca6NationalList: sailors.ilca6NationalList,
  club: sailors.club,
  school: sailors.school,
  nationality: sailors.nationality,
  nationalityFromSail: sailors.nationalityFromSail,
  avatarUrl: sailors.avatarUrl,
  bio: sailors.bio,
  showSchoolOnPublicProfile: sailors.showSchoolOnPublicProfile,
  showEquipmentOnPublicProfile: sailors.showEquipmentOnPublicProfile,
  showProfilePhotoOnPublicProfile: sailors.showProfilePhotoOnPublicProfile,
  showSocialLinksOnPublicProfile: sailors.showSocialLinksOnPublicProfile,
  showSailingMilestonesOnPublicProfile: sailors.showSailingMilestonesOnPublicProfile,
  gender: sailors.gender,
  currentFleet: sailors.currentFleet,
  instagram: sailors.instagram,
  dob: sailors.dob,
  goldEntryDate: sailors.goldEntryDate,
  silverEntryDate: sailors.silverEntryDate,
  dropDate: sailors.dropDate,
  hullBrand: sailors.hullBrand,
  sailMake: sailors.sailMake,
  foilBrand: sailors.foilBrand,
  mast: sailors.mast,
  sailingJourney: sailors.sailingJourney,
  parentId: sailors.parentId,
};

function mapPublicSailor(
  row: { [K in keyof typeof publicSailorColumns]: (typeof sailors.$inferSelect)[K] }
): SailorMapped {
  return mapSailor({
    ...(row as typeof sailors.$inferSelect),
    facebook: null,
    nationalSquadStatus: null,
    natSquadStatusJan25: null,
    natSquadStatusJul25: null,
    natSquadStatusJan26: null,
    natSquadStatusJul26: null,
    natSquadStatusJan27: null,
    natSquadStatusJul27: null,
    histRankingJun24: null,
    histRankingDec24: null,
    histRankingJun25: null,
    histRankingDec25: null,
    histRankingJun26: null,
    histRankingDec26: null,
    worlds: null,
    european: null,
    asian: null,
    seaGames: null,
    weight: null,
    isPublicWeight: false,
    isPublicDob: false,
    isPublicEquipment: false,
    equipmentNotes: null,
    hullBrandIlca4: null,
    sailMakeIlca4: null,
    foilBrandIlca4: null,
    mastIlca4: null,
    equipmentNotesIlca4: null,
    ilca7NationalList: null,
    ownerRelation: null,
  } as typeof sailors.$inferSelect);
}

async function lookupPublicSailorByHandle(handle: string) {
  const h = String(handle || "").trim().toLowerCase();
  if (!h) return null;

  const [row] = await db
    .select(publicSailorColumns)
    .from(sailors)
    .where(eq(sailors.handle, h))
    .limit(1);
  if (row) return mapPublicSailor(row);

  const [alias] = await db
    .select({ sailorId: sailorAliases.sailorId })
    .from(sailorAliases)
    .where(eq(sailorAliases.aliasName, h))
    .limit(1);
  if (!alias) return null;

  const [viaAlias] = await db
    .select(publicSailorColumns)
    .from(sailors)
    .where(eq(sailors.id, alias.sailorId))
    .limit(1);
  return viaAlias ? mapPublicSailor(viaAlias) : null;
}

export async function getPublicSailorByHandle(handle: string) {
  return withDb(() => lookupPublicSailorByHandle(handle), "public.sailor.lookup");
}

/** Public profile lookup. Owners and admins bypass this and read fresh. */
export const getCachedSailorByHandle = unstable_cache(
  async (handle: string) => getPublicSailorByHandle(handle),
  ["sailor-by-handle-v5-public"],
  {
    revalidate: PUBLIC_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_FLEET_RANKINGS],
  }
);

const publicRegattaColumns = {
  id: regattas.id,
  name: regattas.name,
  slug: regattas.slug,
  date: regattas.date,
  totalFleetSize: regattas.totalFleetSize,
  division: regattas.division,
  raceCount: regattas.raceCount,
  geography: regattas.geography,
  boatClass: regattas.boatClass,
  countsForRanking: regattas.countsForRanking,
  venue: regattas.venue,
  endDate: regattas.endDate,
  norUrl: regattas.norUrl,
  registrationUrl: regattas.registrationUrl,
  officialResultsUrl: regattas.officialResultsUrl,
  officialResultsSourceName: regattas.officialResultsSourceName,
  isSelectionTrial: regattas.isSelectionTrial,
  selectionEventId: regattas.selectionEventId,
  eventId: regattas.eventId,
  organizer: regattas.organizer,
  scheduleNotes: regattas.scheduleNotes,
};

type PublicRegattaRow = {
  [K in keyof typeof publicRegattaColumns]: (typeof regattas.$inferSelect)[K];
};

function mapRegattaRow(
  r: PublicRegattaRow,
  event?: { slug: string | null; name: string | null }
): RegattaRecord {
  return {
    id: r.id,
    name: r.name,
    slug: r.slug,
    date: r.date,
    totalFleetSize: r.totalFleetSize,
    division: r.division,
    raceCount: r.raceCount,
    geography: r.geography ?? "SG",
    boatClass: r.boatClass ?? "Optimist",
    countsForRanking: r.countsForRanking !== false,
    venue: r.venue,
    endDate: r.endDate,
    norUrl: r.norUrl,
    registrationUrl: r.registrationUrl,
    officialResultsUrl: r.officialResultsUrl,
    officialResultsSourceName: r.officialResultsSourceName,
    isSelectionTrial: r.isSelectionTrial ?? false,
    selectionEventId: r.selectionEventId,
    eventId: r.eventId,
    eventSlug: event?.slug ?? null,
    eventName: event?.name ?? null,
    organizer: r.organizer,
    scheduleNotes: r.scheduleNotes,
  };
}

async function attachImportedEntryCounts(
  mapped: RegattaRecord[],
  regattaIds?: string[]
): Promise<RegattaRecord[]> {
  const counts = await db
    .select({
      regattaId: regattaResults.regattaId,
      count: sql<number>`count(*) filter (where not coalesce(${regattaResults.isOverseasCommitment}, false))::int`,
    })
    .from(regattaResults)
    .where(regattaIds?.length ? inArray(regattaResults.regattaId, regattaIds) : undefined)
    .groupBy(regattaResults.regattaId);
  const countBySheet = new Map(counts.map((row) => [row.regattaId, row.count]));
  return mapped.map((row) => ({
    ...row,
    importedEntryCount: countBySheet.get(row.id) ?? 0,
  }));
}

export async function listRegattas(options?: { includeAll?: boolean }) {
  return withDb(async () => {
    const base = db
      .select({
        regatta: regattas,
        eventSlug: regattaEvents.slug,
        eventName: regattaEvents.name,
      })
      .from(regattas)
      .leftJoin(regattaEvents, eq(regattas.eventId, regattaEvents.id));
    const rows = options?.includeAll
      ? await base.orderBy(desc(regattas.date))
      : await base
          .where(
            or(
              eq(regattas.status, "published"),
              sql`${regattas.status} IS NULL`
            )
          )
          .orderBy(desc(regattas.date));
    const mapped: RegattaRecord[] = rows.map((row) =>
      mapRegattaRow(row.regatta, { slug: row.eventSlug, name: row.eventName })
    );
    const withCounts = await attachImportedEntryCounts(
      mapped,
      rows.map((row) => row.regatta.id)
    );
    withCounts.push(...missingFallbackSheets(withCounts, ILCA6_STATIC_REGATTAS));
    withCounts.sort((a, b) => String(b.date || "").localeCompare(String(a.date || "")));
    return withCounts;
  }, "public.regattas.list");
}

/** Cached public list: only the columns public pages render. */
export async function listPublicRegattas() {
  return withDb(async () => {
    const rows = await db
      .select({
        ...publicRegattaColumns,
        eventSlug: regattaEvents.slug,
        eventName: regattaEvents.name,
      })
      .from(regattas)
      .leftJoin(regattaEvents, eq(regattas.eventId, regattaEvents.id))
      .where(
        or(
          eq(regattas.status, "published"),
          sql`${regattas.status} IS NULL`
        )
      )
      .orderBy(desc(regattas.date));
    const mapped: RegattaRecord[] = rows.map((row) =>
      mapRegattaRow(row, { slug: row.eventSlug, name: row.eventName })
    );
    const withCounts = await attachImportedEntryCounts(
      mapped,
      rows.map((row) => row.id)
    );
    withCounts.push(...missingFallbackSheets(withCounts, ILCA6_STATIC_REGATTAS));
    withCounts.sort((a, b) => String(b.date || "").localeCompare(String(a.date || "")));
    return withCounts;
  }, "public.regattas.list");
}

export async function getRegattaBySlug(slug: string, options?: { allowUnpublished?: boolean }) {
  return withDb(async () => {
    const query = options?.allowUnpublished
      ? db.select().from(regattas).where(eq(regattas.slug, slug)).limit(1)
      : db
          .select()
          .from(regattas)
          .where(
            and(
              eq(regattas.slug, slug),
              or(
                eq(regattas.status, "published"),
                sql`${regattas.status} IS NULL`
              )
            )
          )
          .limit(1);
    const [row] = await query;
    if (!row) {
      const s = slug.toLowerCase();
      const staticMatch =
        ILCA6_STATIC_REGATTAS.find(
          (r) =>
            r.slug.toLowerCase() === s ||
            (s.includes("cincapura") && (s.includes("ilca-6") || s.includes("ilca6")) && r.slug.includes("cincapura")) ||
            (s.includes("pesta") && (s.includes("ilca-6") || s.includes("ilca6")) && r.slug.includes("pesta")) ||
            (s.includes("snsc") && (s.includes("ilca-6") || s.includes("ilca6")) && r.slug.includes("snsc")) ||
            (s.includes("csc") && (s.includes("ilca-6") || s.includes("ilca6")) && r.slug.includes("csc"))
        ) ||
        TWENTY_NINER_STATIC_REGATTAS.find(
          (r) =>
            r.slug.toLowerCase() === s ||
            (matchesCsc29erStaticSlug(s) && r.slug.includes("csc"))
        );
      if (staticMatch) return staticMatch;
      return null;
    }
    const [event] = row.eventId
      ? await db
          .select({ slug: regattaEvents.slug, name: regattaEvents.name })
          .from(regattaEvents)
          .where(eq(regattaEvents.id, row.eventId))
          .limit(1)
      : [];
    return mapRegattaRow(row, event);
  });
}

export async function listResults() {
  return withDb(async () => {
    const rows = await db.select().from(regattaResults);
    // Include id for admin delete/edit (extends ranking type)
    return rows.map((r) => ({
      id: r.id,
      sailorId: r.sailorId,
      regattaId: r.regattaId,
      rank: r.rank,
      nettScore: r.nettScore,
      totalScore: r.totalScore,
      isDns: r.isDns,
      isDNS: r.isDns, // alias for admin UI
      isOverseasCommitment: r.isOverseasCommitment,
    }));
  });
}

export async function listRegattasFull() {
  return withDb(async () => {
    return db.select().from(regattas).orderBy(desc(regattas.date));
  });
}

/**
 * Sailors for selection scoring. Only the columns that scorer reads —
 * not bio, journey, or equipment text.
 */
export async function listSailorsFull() {
  return withDb(async () => {
    return db
      .select({
        id: sailors.id,
        name: sailors.name,
        handle: sailors.handle,
        sailNumber: sailors.sailNumber,
        sailNumberIlca4: sailors.sailNumberIlca4,
        club: sailors.club,
        school: sailors.school,
        nationality: sailors.nationality,
        avatarUrl: sailors.avatarUrl,
        goldEntryDate: sailors.goldEntryDate,
        silverEntryDate: sailors.silverEntryDate,
        dropDate: sailors.dropDate,
        currentFleet: sailors.currentFleet,
        dob: sailors.dob,
        gender: sailors.gender,
        nationalSquadStatus: sailors.nationalSquadStatus,
        natSquadStatusJan25: sailors.natSquadStatusJan25,
        natSquadStatusJul25: sailors.natSquadStatusJul25,
        natSquadStatusJan26: sailors.natSquadStatusJan26,
        natSquadStatusJul26: sailors.natSquadStatusJul26,
        natSquadStatusJan27: sailors.natSquadStatusJan27,
        natSquadStatusJul27: sailors.natSquadStatusJul27,
      })
      .from(sailors)
      .orderBy(asc(sailors.name));
  });
}

async function loadResultsForRegatta(
  regattaId: string
): Promise<Array<PublicRegattaResult & { dob?: string | null; school?: string | null }>> {
  try {
    const results = await singleFlight(`regatta-results:${regattaId}`, async () => {
      const readRows = () => db
        .select({
          resultId: regattaResults.id,
          sailorId: regattaResults.sailorId,
          regattaId: regattaResults.regattaId,
          entryLabel: regattaResults.entryLabel,
          entrySailNumber: regattaResults.entrySailNumber,
          entryBoardNumber: regattaResults.entryBoardNumber,
          entryType: regattaResults.entryType,
          rank: regattaResults.rank,
          nettScore: regattaResults.nettScore,
          totalScore: regattaResults.totalScore,
          isDns: regattaResults.isDns,
          isOverseasCommitment: regattaResults.isOverseasCommitment,
          sailorName: sailors.name,
          sailNumber: sailors.sailNumber,
          handle: sailors.handle,
          profileClaimed: sql<boolean>`${sailors.parentId} is not null`,
          gender: regattaResults.gender,
          sailorGender: sailors.gender,
          birthYear: sql<number | null>`coalesce(${regattaResults.birthYear}, extract(year from ${sailors.dob})::int)`,
          nationality: regattaResults.nationality,
          sailorNationality: sailors.nationality,
          evidenceNotes: regattaResults.evidenceNotes,
        })
        .from(regattaResults)
        .innerJoin(sailors, eq(regattaResults.sailorId, sailors.id))
        .where(eq(regattaResults.regattaId, regattaId))
        .orderBy(asc(regattaResults.rank));

      const readParticipants = () => db
        .select({
          resultId: regattaResultParticipants.regattaResultId,
          id: regattaResultParticipants.id,
          sailorId: regattaResultParticipants.sailorId,
          sailorName: sailors.name,
          handle: sailors.handle,
          profileClaimed: sql<boolean>`${sailors.parentId} is not null`,
          sourceName: regattaResultParticipants.sourceName,
          displayOrder: regattaResultParticipants.displayOrder,
          role: regattaResultParticipants.role,
          matchStatus: regattaResultParticipants.matchStatus,
          rankingCredit: regattaResultParticipants.rankingCredit,
        })
        .from(regattaResultParticipants)
        .innerJoin(
          regattaResults,
          eq(regattaResultParticipants.regattaResultId, regattaResults.id)
        )
        .leftJoin(sailors, eq(regattaResultParticipants.sailorId, sailors.id))
        .where(eq(regattaResults.regattaId, regattaId))
        .orderBy(
          asc(regattaResultParticipants.regattaResultId),
          asc(regattaResultParticipants.displayOrder)
        );

      const readRaces = () => db
        .select({
          regattaResultId: regattaRaceResults.regattaResultId,
          raceNumber: regattaRaceResults.raceNumber,
          score: regattaRaceResults.score,
          scoringCode: regattaRaceResults.scoringCode,
          discarded: regattaRaceResults.discarded,
          rawValue: regattaRaceResults.rawValue,
        })
        .from(regattaRaceResults)
        .innerJoin(
          regattaResults,
          eq(regattaRaceResults.regattaResultId, regattaResults.id)
        )
        .where(eq(regattaResults.regattaId, regattaId))
        .orderBy(
          asc(regattaRaceResults.regattaResultId),
          asc(regattaRaceResults.raceNumber)
        )
        .catch((error) => {
          // Keep public regatta pages available during rollout before migration 044.
          if (isMissingDatabaseSchemaError(error) && /regatta_race_results/i.test(formatDbError(error))) {
            return [];
          }
          throw error;
        });

      const rows = await withDb(async () => await readRows(), "public.results.entries");
      const participantRows = await withDb(async () => await readParticipants(), "public.results.participants");
      const raceRows = await withDb(async () => await readRaces(), "public.results.races");
      const racesByResult = new Map<string, typeof raceRows>();
      for (const race of raceRows) {
        const list = racesByResult.get(race.regattaResultId) || [];
        list.push(race);
        racesByResult.set(race.regattaResultId, list);
      }
      const participantsByResult = new Map<string, RegattaResultParticipantView[]>();
      for (const participant of participantRows) {
        const { profileClaimed, ...view } = participant;
        const list = participantsByResult.get(participant.resultId) || [];
        list.push({
          ...view,
          profileClaimed: participant.sailorId ? Boolean(profileClaimed) : undefined,
        });
        participantsByResult.set(participant.resultId, list);
      }
      return restoreBestNettHiddenAsDns(
        rows.map((r) => {
          const { profileClaimed, ...publicRow } = r;
          return {
            ...publicRow,
            profileClaimed: Boolean(profileClaimed),
            sailorName:
              (participantsByResult.get(r.resultId) || []).length > 1
                ? (participantsByResult.get(r.resultId) || [])
                    .map((participant) => participant.sailorName || participant.sourceName)
                    .join(" / ")
                : r.entryType === "crew"
                ? r.entryLabel || r.sailorName || ""
                : r.sailorName ||
                  r.entryLabel ||
                  (participantsByResult.get(r.resultId) || [])
                    .map((participant) => participant.sailorName || participant.sourceName)
                    .join(" / ") ||
                  "",
            sailNumber: r.entrySailNumber || r.sailNumber,
            participants: participantsByResult.get(r.resultId) || [],
            gender: r.gender || r.sailorGender || null,
            nationality: r.nationality || r.sailorNationality || null,
            flight: (() => {
              const m = (r.evidenceNotes || "").match(/\bFlight:\s*(Gold|Silver|Bronze|Emerald|Platinum|Ruby|Diamond|Pearl)\b/i);
              return m ? m[1].charAt(0).toUpperCase() + m[1].slice(1).toLowerCase() : null;
            })(),
            raceResults: racesByResult.get(r.resultId) || [],
          };
        })
      );
    });

    if (results.length === 0) {
      const staticResults =
        getStaticIlca6Results(regattaId) ||
        getStaticIlca7Results(regattaId) ||
        getStatic29erResults(regattaId);
      if (staticResults && staticResults.length > 0) {
        return staticResults as PublicRegattaResult[];
      }
    }
    return results;
  } catch (error) {
    const staticResults =
      getStaticIlca6Results(regattaId) ||
      getStaticIlca7Results(regattaId) ||
      getStatic29erResults(regattaId);
    if (staticResults && staticResults.length > 0) {
        return staticResults as PublicRegattaResult[];
    }
    throw error;
  }
}

const getCachedResultsForRegatta = unstable_cache(
  loadResultsForRegatta,
  ["public-regatta-results-v5-flight-labels"],
  {
    revalidate: PUBLIC_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_PUBLIC_REGATTAS, CACHE_TAG_FLEET_RANKINGS],
  }
);

export async function getResultsForRegatta(
  regattaId: string
): Promise<PublicRegattaResult[]> {
  return (await getCachedResultsForRegatta(regattaId)).map(toPublicRegattaResult);
}

export async function getResultsForSailor(sailorId: string) {
  return withDb(async () => {
    // Profiles follow participant rows so crew members appear. Owner logbook
    // writes and some imports only set regatta_results.sailor_id, so those
    // rows must still show until a participant link exists.
    const linkedAsParticipant = exists(
      db
        .select({ id: regattaResultParticipants.id })
        .from(regattaResultParticipants)
        .where(
          and(
            eq(
              regattaResultParticipants.regattaResultId,
              regattaResults.id
            ),
            eq(regattaResultParticipants.sailorId, sailorId)
          )
        )
    );
    const results = await db
      .select({
        resultId: regattaResults.id,
        entryLabel: regattaResults.entryLabel,
        entrySailNumber: regattaResults.entrySailNumber,
        entryBoardNumber: regattaResults.entryBoardNumber,
        entryType: regattaResults.entryType,
        rank: regattaResults.rank,
        nettScore: regattaResults.nettScore,
        totalScore: regattaResults.totalScore,
        isDns: regattaResults.isDns,
        isOverseasCommitment: regattaResults.isOverseasCommitment,
        regattaId: regattas.id,
        regattaName: regattas.name,
        regattaSlug: regattas.slug,
        regattaDate: regattas.date,
        regattaEndDate: regattas.endDate,
        regattaVenue: regattas.venue,
        division: regattas.division,
        fleetSize: regattas.totalFleetSize,
        raceCount: regattas.raceCount,
        geography: regattas.geography,
        countsForRanking: regattas.countsForRanking,
        boatClass: regattas.boatClass,
        evidenceUrl: regattaResults.evidenceUrl,
        evidenceName: regattaResults.evidenceName,
        evidenceType: regattaResults.evidenceType,
        officialUrl: regattaResults.officialUrl,
        evidenceNotes: regattaResults.evidenceNotes,
        verificationStatus: regattaResults.verificationStatus,
        verifiedAt: regattaResults.verifiedAt,
      })
      .from(regattaResults)
      .innerJoin(regattas, eq(regattaResults.regattaId, regattas.id))
      .where(and(
        or(eq(regattaResults.sailorId, sailorId), linkedAsParticipant),
        publicProfileRegattaCondition()
      ))
      .orderBy(desc(regattas.date));

    if (!results.length) {
      return results.map((result) => ({
        ...result,
        participants: [],
        raceResults: [],
      }));
    }
    try {
      const raceRows = await db
        .select({
          regattaResultId: regattaRaceResults.regattaResultId,
          raceNumber: regattaRaceResults.raceNumber,
          score: regattaRaceResults.score,
          scoringCode: regattaRaceResults.scoringCode,
          discarded: regattaRaceResults.discarded,
          rawValue: regattaRaceResults.rawValue,
        })
        .from(regattaRaceResults)
        .where(
          inArray(
            regattaRaceResults.regattaResultId,
            results.map((result) => result.resultId)
          )
        )
        .orderBy(asc(regattaRaceResults.raceNumber));
      const participantRows = await db
          .select({
            resultId: regattaResultParticipants.regattaResultId,
            id: regattaResultParticipants.id,
            sailorId: regattaResultParticipants.sailorId,
            sailorName: sailors.name,
            handle: sailors.handle,
            sourceName: regattaResultParticipants.sourceName,
            displayOrder: regattaResultParticipants.displayOrder,
            role: regattaResultParticipants.role,
            matchStatus: regattaResultParticipants.matchStatus,
            rankingCredit: regattaResultParticipants.rankingCredit,
          })
          .from(regattaResultParticipants)
          .leftJoin(sailors, eq(regattaResultParticipants.sailorId, sailors.id))
          .where(
            inArray(
              regattaResultParticipants.regattaResultId,
              results.map((result) => result.resultId)
            )
          )
          .orderBy(
            asc(regattaResultParticipants.regattaResultId),
            asc(regattaResultParticipants.displayOrder)
          );
      const racesByResult = new Map<string, typeof raceRows>();
      for (const race of raceRows) {
        const list = racesByResult.get(race.regattaResultId) || [];
        list.push(race);
        racesByResult.set(race.regattaResultId, list);
      }
      const participantsByResult = new Map<string, typeof participantRows>();
      for (const participant of participantRows) {
        const list = participantsByResult.get(participant.resultId) || [];
        list.push(participant);
        participantsByResult.set(participant.resultId, list);
      }
      return results.map((result) => ({
        ...result,
        verificationStatus: displayedResultVerificationStatus({
          slug: result.regattaSlug,
          countsForRanking: result.countsForRanking,
          verificationStatus: result.verificationStatus,
        }),
        raceResults: racesByResult.get(result.resultId) || [],
        participants: participantsByResult.get(result.resultId) || [],
      }));
    } catch (error) {
      // Keep profiles available during rollout before migration 044 is applied.
      if (isMissingDatabaseSchemaError(error) && /regatta_race_results/i.test(formatDbError(error))) {
        return results.map((result) => ({
          ...result,
          verificationStatus: displayedResultVerificationStatus({
            slug: result.regattaSlug,
            countsForRanking: result.countsForRanking,
            verificationStatus: result.verificationStatus,
          }),
          participants: [],
          raceResults: [],
        }));
      }
      throw error;
    }
  }, "public.sailor.results");
}

export const getCachedResultsForSailor = unstable_cache(
  async (sailorId: string) => singleFlight(`sailor-results:${sailorId}`, () => getResultsForSailor(sailorId)),
  ["public-sailor-results-v5-award-dates-location"],
  {
    revalidate: PUBLIC_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_FLEET_RANKINGS, CACHE_TAG_PUBLIC_REGATTAS],
  }
);

function seriesStandingFromBoard(
  ranked: RankedSailor[],
  sailorId: string,
  period: Period
): SeriesStanding | null {
  const me = ranked.find((row) => row.id === sailorId);
  if (!me) return null;
  const overallRank = overallRankOnBoard(ranked, sailorId);
  if (overallRank == null) return null;
  return {
    period,
    periodLabel: periodLabel(period),
    fleet: me.fleet,
    overallRank,
    fleetSize: ranked.length,
    best3of5: me.overallScore,
    rScores: me.regattaScores,
    trendNote: `Best 3 of ${Math.min(5, me.regattaScores.length)} scoring events`,
  };
}

/**
 * Live Best 3 of 5 strip for a single sailor.
 *
 * Reuses the same fleet-ranking cache as /api/rankings and the Gold/Silver pages.
 * Fleet membership resolves from entry dates. Singapore sailors with no Series
 * stamp are then looked up on those same cached boards, one fleet at a time.
 */
export async function getSailorSeriesStanding(
  sailorId: string,
  period: Period = currentPeriodFromSgToday(),
  knownSailor?: Pick<
    SailorRecord,
    | "id"
    | "name"
    | "handle"
    | "sailNumber"
    | "club"
    | "nationality"
    | "goldEntryDate"
    | "silverEntryDate"
    | "dropDate"
    | "currentFleet"
  > | null
): Promise<SeriesStanding | null> {
  const meRow = knownSailor?.id === sailorId
    ? (() => {
        const n = normalizeSgSeriesMembership(knownSailor.currentFleet);
        return {
          ...knownSailor,
          currentFleet: n || knownSailor.currentFleet,
        } as SailorRecord;
      })()
    : await withDb(async () => {
        const [row] = await db
          .select({
            id: sailors.id,
            name: sailors.name,
            handle: sailors.handle,
            sailNumber: sailors.sailNumber,
            club: sailors.club,
            nationality: sailors.nationality,
            goldEntryDate: sailors.goldEntryDate,
            silverEntryDate: sailors.silverEntryDate,
            dropDate: sailors.dropDate,
            currentFleet: sailors.currentFleet,
          })
          .from(sailors)
          .where(eq(sailors.id, sailorId))
          .limit(1);
        if (!row) return null;
        const n = normalizeSgSeriesMembership(row.currentFleet);
        return {
          ...row,
          currentFleet: n || row.currentFleet,
        } as SailorRecord;
      });
  if (!meRow) return null;

  const fleetInfo = resolveSailorFleet(meRow, period);
  if (fleetInfo?.active) {
    const ranked = await getCachedFleetRankings(
      fleetInfo.fleet,
      period.year,
      period.half
    );
    return seriesStandingFromBoard(ranked, sailorId, period);
  }

  // resolveSailorFleet omits Optimist history here. Singapore sailors can still
  // be on the published Silver (or Gold) board without a Series tag or entry
  // date. Read the shared caches one fleet at a time so this matches the board.
  if (!isSgpNationality(meRow.nationality) || isExplicitGuest(meRow)) {
    return null;
  }

  const gold = await getCachedFleetRankings("Gold", period.year, period.half);
  const onGold = seriesStandingFromBoard(gold, sailorId, period);
  if (onGold) return onGold;

  const silver = await getCachedFleetRankings(
    "Silver",
    period.year,
    period.half
  );
  return seriesStandingFromBoard(silver, sailorId, period);
}

/**
 * Live ILCA Best 3 of last 5 high-points standing for one sailor.
 * Prefers national-list board; falls back to all ILCA racers if the sailor
 * has results but is not on the official list.
 */
export type IlcaBoardPayload = {
  ranked: IlcaRankedSailor[];
  asOf: string;
  intakeKind: IlcaIntakeKind;
  intakeYear: number;
  label: string;
};

/**
 * Cached ILCA national board for a squad intake cutoff.
 * Arguments (class / intake / year) are part of the cache key.
 */
export const getCachedIlcaRankings = unstable_cache(
  async (
    boatClass: IlcaBoatClass,
    intakeKind: IlcaIntakeKind,
    intakeYear: number,
    restrictToNationalList = true
  ): Promise<IlcaBoardPayload> => {
    const cutoff = ilcaSquadCutoff(intakeKind, intakeYear);
    const board = await computeIlcaRankingsBoard(
      boatClass,
      cutoff.asOf,
      cutoff.intakeYear,
      restrictToNationalList
    );
    return {
      ...board,
      intakeKind,
      intakeYear: cutoff.intakeYear,
      label: cutoff.label,
    };
  },
  ["ilca-rankings-board-v9"],
  {
    revalidate: PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_ILCA_RANKINGS],
  }
);

import { defaultIlcaIntake } from "@/lib/ilcaRanking";

export { defaultIlcaIntake };

async function computeIlcaRankingsBoard(
  boatClass: IlcaBoatClass = "ILCA 4",
  asOfYmd?: string,
  intakeYear?: number,
  /** When false, rank everyone with results. Default keeps the national-list board. */
  restrictToNationalList = true
) {
  const asOf = asOfYmd || todayYmdSg();
  try {
    return await singleFlight(`ilca-board:${boatClass}:${asOf}:${intakeYear}:${restrictToNationalList}`, async () => {
      const sailorRows = await withDb(async () => await db
          .select({
            id: sailors.id,
            name: sailors.name,
            gender: sailors.gender,
            dob: sailors.dob,
            nationality: sailors.nationality,
            sailNumber: sailors.sailNumber,
            sailNumberIlca4: sailors.sailNumberIlca4,
            ilca4NationalList: sailors.ilca4NationalList,
            ilca6NationalList: sailors.ilca6NationalList,
            club: sailors.club,
            handle: sailors.handle,
          })
          .from(sailors)
          .where(
            or(
              eq(sailors.ilca4NationalList, true),
              eq(sailors.ilca6NationalList, true),
              sql`${sailors.sailNumberIlca4} is not null and ${sailors.sailNumberIlca4} <> ''`,
              sql`exists (
                select 1 from ${regattaResults} rr
                join ${regattas} r on rr.regatta_id = r.id
                where rr.sailor_id = ${sailors.id}
                  and (
                    r.boat_class in ('ILCA 4', 'ILCA4', 'ILCA 6', 'ILCA6', 'ILCA 7', 'ILCA7', 'Radial', 'Laser Radial', 'Laser Standard', 'Standard')
                    or lower(coalesce(r.boat_class, '')) like '%ilca%'
                    or lower(coalesce(r.boat_class, '')) like '%laser%'
                    or lower(coalesce(r.boat_class, '')) like '%radial%'
                  )
              )`
            )
          ), "public.ilca.sailorRows");
      const regattaRows = await withDb(async () => await db
          .select({
            id: regattas.id,
            name: regattas.name,
            slug: regattas.slug,
            date: regattas.date,
            totalFleetSize: regattas.totalFleetSize,
            boatClass: regattas.boatClass,
            countsForRanking: regattas.countsForRanking,
            raceCount: regattas.raceCount,
            division: regattas.division,
          })
          .from(regattas)
          .where(
            and(
              eq(regattas.status, PUBLIC_RANKING_REGATTA_STATUS),
              or(
                eq(regattas.boatClass, "ILCA 4"),
                eq(regattas.boatClass, "ILCA4"),
                eq(regattas.boatClass, "ILCA 6"),
                eq(regattas.boatClass, "ILCA6"),
                eq(regattas.boatClass, "ILCA 7"),
                eq(regattas.boatClass, "ILCA7"),
                sql`lower(coalesce(${regattas.boatClass}, '')) like '%ilca%'`,
                sql`lower(coalesce(${regattas.boatClass}, '')) like '%laser%'`,
                sql`lower(coalesce(${regattas.boatClass}, '')) like '%radial%'`
              )
            )
          ), "public.ilca.regattaRows");

      const ilcaSailors = sailorRows.map((s) => ({
        id: s.id,
        name: s.name,
        gender: s.gender,
        dob: s.dob,
        nationality: s.nationality,
        sailNumber: s.sailNumber,
        sailNumberIlca4: s.sailNumberIlca4,
        ilca4NationalList: s.ilca4NationalList,
        ilca6NationalList: s.ilca6NationalList,
        club: s.club,
        handle: s.handle,
      }));

      const ilcaRegattas = regattaRows
        .filter((r) => isIlcaSeriesClass(r.boatClass, boatClass))
        .map((r) => ({
          id: r.id,
          name: r.name,
          slug: r.slug,
          date: r.date,
          totalFleetSize: r.totalFleetSize ?? 50,
          boatClass: r.boatClass,
          countsForRanking: r.countsForRanking,
          raceCount: r.raceCount,
          division: r.division,
        }));

      if (boatClass === "ILCA 6") {
        const staticData = getStaticIlca6RankingsData();
        for (const r of missingFallbackSheets(ilcaRegattas, staticData.regattas)) {
          ilcaRegattas.push({
            id: r.id,
            name: r.name,
            slug: r.slug,
            date: r.date,
            totalFleetSize: r.totalFleetSize ?? 50,
            boatClass: r.boatClass ?? "ILCA 6",
            countsForRanking: r.countsForRanking !== false,
            raceCount: r.raceCount ?? null,
            division: r.division || "Open",
          });
        }
        for (const s of staticData.sailors) {
          if (!ilcaSailors.some((is) => is.id === s.id || is.name.toLowerCase() === s.name.toLowerCase())) {
            ilcaSailors.push({
              id: s.id,
              name: s.name,
              gender: s.gender ?? null,
              dob: s.dob ?? null,
              nationality: s.nationality ?? "SGP",
              sailNumber: s.sailNumber || "",
              sailNumberIlca4: null,
              ilca4NationalList: false,
              ilca6NationalList: s.ilca6NationalList ?? null,
              club: s.club || "",
              handle: s.handle || "",
            });
          }
        }
      } else if (boatClass === "ILCA 7") {
        const staticData = getStaticIlca7RankingsData();
        for (const r of missingFallbackSheets(ilcaRegattas, staticData.regattas)) {
          ilcaRegattas.push({
            id: r.id,
            name: r.name,
            slug: r.slug,
            date: r.date,
            totalFleetSize: r.totalFleetSize ?? 50,
            boatClass: r.boatClass ?? "ILCA 7",
            countsForRanking: r.countsForRanking !== false,
            raceCount: r.raceCount ?? null,
            division: r.division || "Open",
          });
        }
        for (const s of staticData.sailors) {
          if (!ilcaSailors.some((is) => is.id === s.id || is.name.toLowerCase() === s.name.toLowerCase())) {
            ilcaSailors.push({
              id: s.id,
              name: s.name,
              gender: s.gender ?? null,
              dob: s.dob ?? null,
              nationality: s.nationality ?? "SGP",
              sailNumber: s.sailNumber || "",
              sailNumberIlca4: null,
              ilca4NationalList: false,
              ilca6NationalList: null,
              club: s.club || "",
              handle: s.handle || "",
            });
          }
        }
      }


      const window = ilcaRankingRegattas(ilcaRegattas, boatClass, asOf);
      if (!window.length) return { ranked: [], asOf };

      const scoringIds = window.map((r) => r.id);
      // ILCA 6 and 7 merge verified database events with historical static
      // records. Static record IDs are not database UUIDs, so querying them
      // against regatta_results.regatta_id would fail the whole ranking load.
      const databaseScoringIds = scoringIds.filter(isDatabaseUuid);
      const resultRows =
        databaseScoringIds.length === 0
          ? []
          : await withDb(async () => await db
              .select({
                sailorId: regattaResults.sailorId,
                regattaId: regattaResults.regattaId,
                rank: regattaResults.rank,
                nettScore: regattaResults.nettScore,
                isDns: regattaResults.isDns,
                isOverseasCommitment: regattaResults.isOverseasCommitment,
              })
              .from(regattaResults)
              .where(inArray(regattaResults.regattaId, databaseScoringIds)), "public.ilca.resultRows");

      const ilcaResults = restoreBestNettHiddenAsDnsByRegatta(resultRows).map((row) => ({
        sailorId: row.sailorId,
        regattaId: row.regattaId,
        rank: row.rank,
        isDns: row.isDns,
        isOverseasCommitment: row.isOverseasCommitment,
      }));

      if (boatClass === "ILCA 6") {
        const staticData = getStaticIlca6RankingsData();
        for (const sr of staticData.results) {
          if (scoringIds.includes(sr.regattaId) && !ilcaResults.some((r) => r.regattaId === sr.regattaId && r.sailorId === sr.sailorId)) {
            ilcaResults.push({
              sailorId: sr.sailorId,
              regattaId: sr.regattaId,
              rank: sr.rank,
              isDns: sr.isDns ?? false,
              isOverseasCommitment: false,
            });
          }
        }
      } else if (boatClass === "ILCA 7") {
        const staticData = getStaticIlca7RankingsData();
        for (const sr of staticData.results) {
          if (scoringIds.includes(sr.regattaId) && !ilcaResults.some((r) => r.regattaId === sr.regattaId && r.sailorId === sr.sailorId)) {
            ilcaResults.push({
              sailorId: sr.sailorId,
              regattaId: sr.regattaId,
              rank: sr.rank,
              isDns: sr.isDns ?? false,
              isOverseasCommitment: false,
            });
          }
        }
      }

      const ranked = computeIlcaRankings(
        boatClass,
        asOf,
        ilcaSailors,
        ilcaRegattas,
        ilcaResults,
        {
          intakeYear: intakeYear ?? Number(asOf.slice(0, 4)),
          restrictToNationalList:
            boatClass !== "ILCA 7" && restrictToNationalList,
        }
      );

      return { ranked, asOf };
    });
  } catch (err) {
    if (boatClass === "ILCA 6") {
      const staticData = getStaticIlca6RankingsData();
      const ranked = computeIlcaRankings(
        boatClass,
        asOf,
        staticData.sailors.map((s) => ({
          id: s.id,
          name: s.name,
          gender: s.gender ?? null,
          dob: s.dob ?? null,
          nationality: s.nationality ?? "SGP",
          sailNumber: s.sailNumber ?? null,
          sailNumberIlca4: null,
          ilca4NationalList: null,
          club: s.club ?? null,
          handle: s.handle ?? null,
        })),
        staticData.regattas,
        staticData.results.map((r) => ({
          sailorId: r.sailorId,
          regattaId: r.regattaId,
          rank: r.rank,
          isDns: r.isDns ?? false,
          isOverseasCommitment: false,
        })),
        {
          intakeYear: intakeYear ?? Number(asOf.slice(0, 4)),
          restrictToNationalList: true,
        }
      );
      return { ranked, asOf };
    }
    if (boatClass === "ILCA 7") {
      const staticData = getStaticIlca7RankingsData();
      const ranked = computeIlcaRankings(
        boatClass,
        asOf,
        staticData.sailors.map((s) => ({
          id: s.id,
          name: s.name,
          gender: s.gender ?? null,
          dob: s.dob ?? null,
          nationality: s.nationality ?? "SGP",
          sailNumber: s.sailNumber ?? null,
          sailNumberIlca4: null,
          ilca4NationalList: null,
          club: s.club ?? null,
          handle: s.handle ?? null,
        })),
        staticData.regattas,
        staticData.results.map((r) => ({
          sailorId: r.sailorId,
          regattaId: r.regattaId,
          rank: r.rank,
          isDns: r.isDns ?? false,
          isOverseasCommitment: false,
        })),
        {
          intakeYear: intakeYear ?? Number(asOf.slice(0, 4)),
          restrictToNationalList: false,
        }
      );
      return { ranked, asOf };
    }
    throw err;
  }
}

function toIlcaSeriesStanding(
  me: IlcaRankedSailor,
  fleetSize: number,
  asOf: string,
  boatClass: IlcaBoatClass,
  rankBasis: "official-list" | "recorded-results"
): IlcaSeriesStanding {
  const rScores: RegattaScoreSlot[] = me.eventScores.map((e) => ({
    regattaId: e.regattaId,
    regattaName: e.regattaName,
    score: e.points,
    isDNS: e.isDns,
    isOverseasCommitment: false,
    finishPlace: e.place > 0 ? e.place : null,
  }));

  while (rScores.length < 5) {
    rScores.push({
      regattaId: `empty-${rScores.length}`,
      regattaName: "—",
      score: 0,
      isDNS: true,
    });
  }

  const recorded = rankBasis === "recorded-results";
  return {
    periodLabel: `${boatClass} · ${asOf > todayYmdSg() ? "selection cutoff" : "ranking as of"} ${asOf}`,
    fleet: "Open",
    overallRank: me.rank,
    fleetSize,
    best3of5: me.totalPoints,
    rScores,
    trendNote: recorded
      ? `Recorded ${boatClass} competitors · #${me.rank} of ${fleetSize}`
      : `Best 3 of 5 high points · #${me.rank} of ${fleetSize} nationally`,
    boatClass,
    unrestricted: recorded,
    rankBasis,
  };
}

export async function getSailorIlcaStanding(
  sailorId: string,
  boatClass: IlcaBoatClass = "ILCA 4"
): Promise<IlcaSeriesStanding | null> {
  const { kind, year } = defaultIlcaIntake();
  const national = await getCachedIlcaRankings(boatClass, kind, year);
  const official = national.ranked.find((x) => x.sailorId === sailorId);
  if (official) {
    return toIlcaSeriesStanding(
      official,
      national.ranked.length,
      national.asOf,
      boatClass,
      boatClass === "ILCA 7" ? "recorded-results" : "official-list"
    );
  }

  // Keep the public board national-list-only. An ILCA 4 profile still shows a
  // rank from recorded results when the sailor is not on that list.
  if (boatClass !== "ILCA 4") return null;
  const recorded = await getCachedIlcaRankings(boatClass, kind, year, false);
  const me = recorded.ranked.find((x) => x.sailorId === sailorId);
  if (!me) return null;
  return toIlcaSeriesStanding(
    me,
    recorded.ranked.length,
    recorded.asOf,
    boatClass,
    "recorded-results"
  );
}

export async function getRaceObservationsForSailor(
  sailorId: string,
  opts?: { includePrivate?: boolean }
) {
  return withDb(async () => {
    const rows = await db
      .select({
        id: raceObservations.id,
        sailorId: raceObservations.sailorId,
        regattaId: raceObservations.regattaId,
        raceNumber: raceObservations.raceNumber,
        position: raceObservations.position,
        wind: raceObservations.wind,
        note: raceObservations.note,
        isPrivate: raceObservations.isPrivate,
        regattaName: regattas.name,
        regattaSlug: regattas.slug,
        regattaDate: regattas.date,
      })
      .from(raceObservations)
      .innerJoin(regattas, eq(raceObservations.regattaId, regattas.id))
      .where(eq(raceObservations.sailorId, sailorId))
      .orderBy(desc(regattas.date), asc(raceObservations.raceNumber));

    if (opts?.includePrivate) return rows;
    return rows.filter((r) => !r.isPrivate);
  });
}

export const getCachedPublicObservations = unstable_cache(
  async (sailorId: string) =>
    getRaceObservationsForSailor(sailorId, { includePrivate: false }),
  ["public-race-observations-v1"],
  {
    revalidate: PUBLIC_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_FLEET_RANKINGS],
  }
);

export async function getEquipmentLogsForSailor(sailorId: string) {
  return withDb(async () => {
    return db
      .select()
      .from(equipmentLogs)
      .where(eq(equipmentLogs.sailorId, sailorId))
      .orderBy(desc(equipmentLogs.effectiveDate));
  });
}

type OptimistRankingSnapshot = {
  sailors: SailorRecord[];
  regattas: RegattaRecord[];
  results: RegattaResultRecord[];
};

/**
 * Blank and "Optimist" match normalizeSeriesBoatClass(). Wingfoil, Techno,
 * 29er, and ILCA do not, so they must not be pulled into this board's results.
 */
function publishedOptimistBoatClassSql() {
  return sql`lower(btrim(coalesce(${regattas.boatClass}, ''))) in ('', 'optimist')`;
}

async function queryPublishedOptimistSnapshot(): Promise<OptimistRankingSnapshot> {
  return singleFlight("optimist-snapshot", async () => {
    const sailorRows = await withDb(async () => await db
        .select({
          id: sailors.id,
          name: sailors.name,
          handle: sailors.handle,
          sailNumber: sailors.sailNumber,
          club: sailors.club,
          school: sailors.school,
          nationality: sailors.nationality,
          gender: sailors.gender,
          dob: sailors.dob,
          goldEntryDate: sailors.goldEntryDate,
          silverEntryDate: sailors.silverEntryDate,
          dropDate: sailors.dropDate,
          currentFleet: sailors.currentFleet,
          natSquadStatusJan25: sailors.natSquadStatusJan25,
          natSquadStatusJul25: sailors.natSquadStatusJul25,
          natSquadStatusJan26: sailors.natSquadStatusJan26,
          natSquadStatusJul26: sailors.natSquadStatusJul26,
          natSquadStatusJan27: sailors.natSquadStatusJan27,
          natSquadStatusJul27: sailors.natSquadStatusJul27,
          nationalSquadStatus: sailors.nationalSquadStatus,
        })
        .from(sailors)
        .where(
          and(
            sql`lower(btrim(coalesce(${sailors.currentFleet}, ''))) not in ('guest', 'n/a', 'none')`,
            or(
              sql`${sailors.goldEntryDate} is not null`,
              sql`${sailors.silverEntryDate} is not null`,
              sql`exists (
                select 1 from ${regattaResults} rr
                join ${regattas} r on rr.regatta_id = r.id
                where rr.sailor_id = ${sailors.id}
                  and r.status = ${PUBLIC_RANKING_REGATTA_STATUS}
                  and lower(btrim(coalesce(r.boat_class, ''))) in ('', 'optimist')
              )`
            )
          )
        ), "public.optimist.sailorRows");
    const regattaRows = await withDb(async () => await db
        .select({
          id: regattas.id,
          name: regattas.name,
          slug: regattas.slug,
          date: regattas.date,
          totalFleetSize: regattas.totalFleetSize,
          division: regattas.division,
          raceCount: regattas.raceCount,
          geography: regattas.geography,
          boatClass: regattas.boatClass,
          countsForRanking: regattas.countsForRanking,
        })
        .from(regattas)
        .where(
          and(
            eq(regattas.status, PUBLIC_RANKING_REGATTA_STATUS),
            publishedOptimistBoatClassSql()
          )
        ), "public.optimist.regattaRows");

    const sailorsOut = sailorRows.map((row) => ({
      ...row,
      gender: normalizeGender(row.gender),
      currentFleet: (() => {
        const n = normalizeSgSeriesMembership(row.currentFleet);
        if (n) return n;
        return row.currentFleet;
      })(),
    })) as SailorRecord[];

    const regattasOut: RegattaRecord[] = regattaRows.map((row) => ({
      id: row.id,
      name: row.name,
      slug: row.slug,
      date: row.date,
      totalFleetSize: row.totalFleetSize,
      division: row.division,
      raceCount: row.raceCount,
      geography: row.geography ?? "SG",
      boatClass: row.boatClass ?? "Optimist",
      countsForRanking: row.countsForRanking !== false,
    }));

    const regattaIds = regattasOut.map((x) => x.id);
    const resRows =
      regattaIds.length === 0
        ? []
        : await withDb(async () => await db
            .select({
              sailorId: regattaResults.sailorId,
              regattaId: regattaResults.regattaId,
              rank: regattaResults.rank,
              nettScore: regattaResults.nettScore,
              totalScore: regattaResults.totalScore,
              isDns: regattaResults.isDns,
              isOverseasCommitment: regattaResults.isOverseasCommitment,
            })
            .from(regattaResults)
            .where(inArray(regattaResults.regattaId, regattaIds)), "public.optimist.resRows");

    const resultsOut: RegattaResultRecord[] = restoreBestNettHiddenAsDnsByRegatta(
      resRows.map((row) => ({
        sailorId: row.sailorId,
        regattaId: row.regattaId,
        rank: row.rank,
        nettScore: row.nettScore,
        totalScore: row.totalScore,
        isDns: Boolean(row.isDns),
        isOverseasCommitment: Boolean(row.isOverseasCommitment),
      }))
    );

    return { sailors: sailorsOut, regattas: regattasOut, results: resultsOut };
  });
}

/**
 * Standalone computeFleetRankings callers retain the six-hour snapshot cache.
 * Public cached boards below use a direct source read, not this nested cache:
 * Next 16 unstable_cache bypasses lookups inside another cache callback.
 */
const getCachedPublishedOptimistSnapshot = unstable_cache(
  async () => encodeServerSnapshot(await queryPublishedOptimistSnapshot()),
  ["published-optimist-snapshot-v4-compressed"],
  {
    revalidate: PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_FLEET_RANKINGS],
  }
);

async function loadPublishedOptimistSnapshot(): Promise<OptimistRankingSnapshot> {
  return decodeServerSnapshot<OptimistRankingSnapshot>(await getCachedPublishedOptimistSnapshot());
}

/**
 * Public fleet rankings (Gold/Silver).
 * Loads lean sailor columns + published Optimist regattas + their results.
 */
export async function computeFleetRankings(
  fleet: "Gold" | "Silver",
  period: Period,
  excludeLatestEvent = false
) {
  return calculateFleetRankingsFromSnapshot(
    await loadPublishedOptimistSnapshot(), fleet, period, excludeLatestEvent
  );
}

function calculateFleetRankingsFromSnapshot(
  { sailors: s, regattas: r, results: res }: OptimistRankingSnapshot,
  fleet: "Gold" | "Silver",
  period: Period,
  excludeLatestEvent = false
): RankedSailor[] {

  // Silver inactivity drops: detect/persist only via admin action
  // `applySilverInactivityDrops` — never write drop_date on this public
  // ranking read path (stack guard remains in findSilverInactivityDrops).

  const excludedRegattaId = excludeLatestEvent
    ? latestRankingRegattaIdForFleet(r, fleet, period)
    : null;
  const rankingRegattas = excludedRegattaId ? r.filter((row) => row.id !== excludedRegattaId) : r;
  const rankingResults = excludedRegattaId ? res.filter((row) => row.regattaId !== excludedRegattaId) : res;
  const ranked = calculateRankings(period, s, rankingRegattas, rankingResults).filter(
    (x) => x.fleet === fleet
  );
  // Gold: next-half column = live Nat A/B projection (not stored stamp alone)
  if (fleet === "Gold") {
    // Nat A/B, then Drop when this half cannot reach 2 ranking starts.
    return applyProjectedGoldParticipationDropped(
      ranked,
      period,
      rankingRegattas,
      rankingResults
    );
  }
  // Silver: <1 real start this half → projected Dropped
  return applyProjectedSilverParticipationDropped(
    ranked,
    period,
    rankingRegattas,
    rankingResults
  );
}

type OptimistRankingBoards = {
  current: Record<"Gold" | "Silver", RankedSailor[]>;
  previous: Record<"Gold" | "Silver", RankedSailor[]>;
};

const getCachedOptimistRankingBoards = unstable_cache(
  async (year: number, half: Period["half"]): Promise<string> =>
    singleFlight(`optimist-ranking-boards-v1:${year}:${half}`, async () => {
      // One direct published read; no unstable_cache is called inside this scope.
      const snapshot = await queryPublishedOptimistSnapshot();
      const period = { year, half };
      let effectiveSnapshot = snapshot;
      if (year === 2027 && half === "Jan-Jun") {
        const hasJanJun2027Gold = snapshot.regattas.some((r) => {
          const d = String(r.date || "").slice(0, 10);
          const div = String(r.division || "Gold");
          return (
            r.countsForRanking !== false &&
            d >= "2027-01-01" &&
            d <= "2027-06-30" &&
            (div === "Gold" || div === "Both")
          );
        });
        if (!hasJanJun2027Gold) {
          const upcomingEvents = await withDb(
            async () =>
              await db
                .select({
                  id: regattaEvents.id,
                  name: regattaEvents.name,
                  slug: regattaEvents.slug,
                  startDate: regattaEvents.startDate,
                  classes: regattaEvents.classes,
                })
                .from(regattaEvents)
                .where(eq(regattaEvents.countsForRanking, true)),
            "public.optimist.upcomingEvents"
          );
          const first2027Gold = upcomingEvents
            .filter((ev) => {
              const d = String(ev.startDate || "").slice(0, 10);
              if (d < "2027-01-01" || d > "2027-06-30") return false;
              const cls = Array.isArray(ev.classes) ? ev.classes : [];
              const hasOpti = cls.some((c) =>
                String(c).toLowerCase().includes("optimist")
              );
              const isSilverOnly =
                ev.slug.includes("silver") ||
                ev.name.toLowerCase().includes("silver fleet");
              return hasOpti && !isSilverOnly;
            })
            .sort((a, b) =>
              String(a.startDate).localeCompare(String(b.startDate))
            )[0];
          if (first2027Gold) {
            effectiveSnapshot = {
              ...snapshot,
              regattas: [
                ...snapshot.regattas,
                {
                  id: first2027Gold.id,
                  name: first2027Gold.name,
                  slug: first2027Gold.slug,
                  date: String(first2027Gold.startDate).slice(0, 10),
                  totalFleetSize: 0,
                  division: "Gold",
                  raceCount: null,
                  geography: "SG",
                  boatClass: "Optimist",
                  countsForRanking: true,
                  isUpcomingPlaceholder: true,
                },
              ],
            };
          }
        }
      }
      const boards: OptimistRankingBoards = {
        current: {
          Gold: calculateFleetRankingsFromSnapshot(effectiveSnapshot, "Gold", period),
          Silver: calculateFleetRankingsFromSnapshot(effectiveSnapshot, "Silver", period),
        },
        previous: {
          Gold: calculateFleetRankingsFromSnapshot(effectiveSnapshot, "Gold", period, true),
          Silver: calculateFleetRankingsFromSnapshot(effectiveSnapshot, "Silver", period, true),
        },
      };
      const encoded = await encodeServerSnapshot(boards);
      // Leave envelope headroom under Next's 2MiB FETCH entry limit. Fail rather
      // than store incomplete boards; stale refresh failures retain old content.
      if (Buffer.byteLength(JSON.stringify(encoded), "utf8") > 2 * 1024 * 1024 - 1024) {
        throw new Error("Optimist ranking boards exceed the cache payload limit");
      }
      return encoded;
    }),
  ["optimist-ranking-boards-v2-compressed"],
  { revalidate: PUBLIC_DATA_REVALIDATE_SECONDS, tags: [CACHE_TAG_FLEET_RANKINGS] }
);

/**
 * One 3600s aggregate per period for Gold/Silver current and previous boards.
 * Fleet selection and decoding stay outside the cache, so sequential warm calls
 * share the same entry without passing source rows into cache keys.
 */
export const getCachedFleetRankings = async (
  fleet: "Gold" | "Silver", year: number, half: Period["half"]
): Promise<RankedSailor[]> => {
  const boards = await decodeServerSnapshot<OptimistRankingBoards>(
    await getCachedOptimistRankingBoards(year, half)
  );
  return boards.current[fleet];
};

/** Previous published series shape: recompute the board before its latest ranking event. */
export const getCachedPreviousFleetRankings = async (
  fleet: "Gold" | "Silver", year: number, half: Period["half"]
): Promise<RankedSailor[]> => {
  const boards = await decodeServerSnapshot<OptimistRankingBoards>(
    await getCachedOptimistRankingBoards(year, half)
  );
  return boards.previous[fleet];
};

export function latestRankingRegattaIdForFleet(
  rows: RegattaRecord[], fleet: "Gold" | "Silver", period: Period
): string | null {
  const { start, end } = periodBounds(period);
  const candidates = rows.filter((row) => {
    const date = String(row.date || "").slice(0, 10);
    return (
      regattaCountsForRanking(row) &&
      date >= start &&
      date <= end &&
      divisionCountsOnFleet(row.division, fleet)
    );
  });
  candidates.sort((a, b) => String(b.date).localeCompare(String(a.date)) || b.id.localeCompare(a.id));
  return candidates[0]?.id || null;
}

/**
 * Shared 120s cache for public regattas list — speeds up directory pages.
 */
export const getCachedPublicRegattas = unstable_cache(
  async (): Promise<RegattaRecord[]> => listPublicRegattas(),
  ["public-regattas-list-v13-public-columns"],
  { revalidate: PUBLIC_DATA_REVALIDATE_SECONDS, tags: [CACHE_TAG_PUBLIC_REGATTAS] }
);

const goldSailorRegisterColumns = {
  id: sailors.id,
  name: sailors.name,
  handle: sailors.handle,
  sailNumber: sailors.sailNumber,
  dob: sailors.dob,
  gender: sailors.gender,
  dropDate: sailors.dropDate,
  goldEntryDate: sailors.goldEntryDate,
  currentFleet: sailors.currentFleet,
  natSquadStatusJan25: sailors.natSquadStatusJan25,
  natSquadStatusJul25: sailors.natSquadStatusJul25,
  natSquadStatusJan26: sailors.natSquadStatusJan26,
  natSquadStatusJul26: sailors.natSquadStatusJul26,
  natSquadStatusJan27: sailors.natSquadStatusJan27,
  natSquadStatusJul27: sailors.natSquadStatusJul27,
  histRankingJun24: sailors.histRankingJun24,
  histRankingDec24: sailors.histRankingDec24,
  histRankingJun25: sailors.histRankingJun25,
  histRankingDec25: sailors.histRankingDec25,
  histRankingJun26: sailors.histRankingJun26,
  histRankingDec26: sailors.histRankingDec26,
  worlds: sailors.worlds,
  european: sailors.european,
  asian: sailors.asian,
  seaGames: sailors.seaGames,
};

export async function listGoldSailorsRegister() {
  return withDb(async () => {
    return db
      .select(goldSailorRegisterColumns)
      .from(sailors)
      .where(isNotNull(sailors.goldEntryDate))
      .orderBy(asc(sailors.name));
  }, "admin.gold-sailors.list");
}

export async function getUpcomingRegattas(
  asOfDate?: string
): Promise<RegattaRecord[]> {
  const all = await getCachedPublicRegattas();
  const today = asOfDate || todayYmdSg();
  return all
    .filter((r) => {
      const start = String(r.date || "").slice(0, 10);
      const end = r.endDate ? String(r.endDate).slice(0, 10) : start;
      return end >= today;
    })
    .sort((a, b) => String(a.date).localeCompare(String(b.date)));
}

export async function ensureProfileForUser(user: {
  id: string;
  email?: string | null;
  user_metadata?: Record<string, unknown>;
}) {
  return withDb(async () => {
    const existing = await db
      .select({ id: profiles.id, role: profiles.role })
      .from(profiles)
      .where(eq(profiles.id, user.id))
      .limit(1);
    if (existing[0]) {
      const decision = superadminRoleDecision(
        existing[0].role as AppRole,
        user.email
      );
      let role = existing[0].role;
      if (decision.persistSuperadmin) {
        const [updated] = await db
          .update(profiles)
          .set({ role: "superadmin", updatedAt: new Date() })
          .where(eq(profiles.id, user.id))
          .returning({ id: profiles.id, role: profiles.role });
        if (updated) role = updated.role;
      }
      if (
        user.user_metadata?.account_intent === "coach" &&
        role !== "coach" &&
        role !== "superadmin"
      ) {
        await db
          .insert(coachAccessRequests)
          .values({ requesterId: user.id })
          .onConflictDoNothing({ target: coachAccessRequests.requesterId });
      }
      return { profile: { ...existing[0], role }, created: false };
    }

    const storedEmail = contactEmail(null, user.email);
    const fullName =
      (user.user_metadata?.full_name as string) ||
      (user.user_metadata?.handle as string) ||
      (storedEmail ? storedEmail.split("@")[0] : "") ||
      "Sailor";

    const decision = superadminRoleDecision(null, user.email);
    const role = decision.role;
    const emailUpdate = storedEmail ? { email: storedEmail } : {};

    const [row] = await db
      .insert(profiles)
      .values({
        id: user.id,
        email: storedEmail,
        fullName,
        role,
      })
      .onConflictDoUpdate({
        target: profiles.id,
        set: decision.persistSuperadmin
          ? { ...emailUpdate, role: "superadmin", updatedAt: new Date() }
          : { ...emailUpdate, updatedAt: new Date() },
      })
      .returning({ id: profiles.id, role: profiles.role });

    if (
      user.user_metadata?.account_intent === "coach" &&
      row.role !== "coach" &&
      row.role !== "superadmin"
    ) {
      await db
        .insert(coachAccessRequests)
        .values({ requesterId: user.id })
        .onConflictDoNothing({ target: coachAccessRequests.requesterId });
    }

    return { profile: row, created: true };
  }, "auth.ensure-profile");
}

export async function dbPing() {
  return withDb(async () => {
    await db.execute(sql`select 1 as ok`);
    return true;
  });
}

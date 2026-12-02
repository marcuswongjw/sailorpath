import type { ProfileIlcaClass } from "@/lib/profileClasses";
/**
 * Shared types for the sailor profile UI.
 */

export interface SailorRecordProps {
  id: string;
  name: string;
  handle: string;
  sailNumber?: string | null;
  /** ILCA 4 sail number (optional dual number under 15) */
  sailNumberIlca4?: string | null;
  /** Techno 293 / iQFOiL / WingFoil board number */
  boardNumber?: string | null;
  club?: string | null;
  school?: string | null;
  nationality?: string | null;
  dob?: string | null;
  /** Year-only public DOB projection. Exact DOB remains private. */
  birthYear?: number | null;
  goldEntryDate?: string | null;
  silverEntryDate?: string | null;
  dropDate?: string | null;
  bio?: string | null;
  instagram?: string | null;
  weight?: string | number | null;
  boatHull?: string | null;
  boatSail?: string | null;
  boatSpars?: string | null;
  boatFoil?: string | null;
  avatarUrl?: string | null;
  showSchoolOnPublicProfile?: boolean;
  showEquipmentOnPublicProfile?: boolean;
  showProfilePhotoOnPublicProfile?: boolean;
  showSocialLinksOnPublicProfile?: boolean;
  showSailingMilestonesOnPublicProfile?: boolean;
  [key: string]: unknown;
}

export interface RegattaResultItem {
  id: string;
  regattaId: string;
  regattaName?: string;
  rank?: number | null;
  nettScore?: number | null;
  /** Supplied by the owner-only results API, never inferred from event facts. */
  canEditPersonalResult?: boolean;
  isDns?: boolean;
  notes?: string | null;
  raceResults?: Array<{
    raceNumber: number;
    score: number;
    scoringCode?: string | null;
    discarded?: boolean;
    rawValue?: string;
  }>;
  [key: string]: unknown;
}

export interface ObservationItem {
  id: string;
  regattaId?: string | null;
  raceNumber?: number | null;
  note?: string | null;
  createdAt?: string | null;
  position?: number | null;
  wind?: string | null;
  isPrivate?: boolean;
  [key: string]: unknown;
}

export interface SeriesStandingProps {
  periodLabel: string;
  fleet: string;
  overallRank: number;
  fleetSize: number;
  best3of5: number;
  rScores: {
    regattaId: string;
    regattaName: string;
    score: number;
    isDNS?: boolean;
    isOverseasCommitment?: boolean;
    isCarryForward?: boolean;
    /** ISO date of the scoring regatta (for position trend) */
    regattaDate?: string | null;
    /** Finishing place for ILCA events (shown next to high points) */
    finishPlace?: number | null;
  }[];
  trendNote: string;
  /** When set, standing card is styled for ILCA vs Optimist */
  boatClass?: string | null;
  /**
   * ILCA only. Official list = managed national ranking list.
   * Recorded results = calculated from event results when the sailor is not on that list.
   */
  rankBasis?: "official-list" | "recorded-results" | null;
  /** True when the ILCA rank used the results board rather than the national list. */
  unrestricted?: boolean;
}

export type EquipmentProps = {
  hullBrand?: string | null;
  sailMake?: string | null;
  foilBrand?: string | null;
  mast?: string | null;
  notes?: string | null;
  hullBrandIlca4?: string | null;
  sailMakeIlca4?: string | null;
  foilBrandIlca4?: string | null;
  mastIlca4?: string | null;
  notesIlca4?: string | null;
};

export interface SailorProfileViewProps {
  initialPrizeAwards?: import("@/lib/sailorPrizes").SailorPrizeAward[];
  initialSailor: SailorRecordProps;
  initialResults: RegattaResultItem[];
  initialEquipment: EquipmentProps;
  initialSeriesStanding?: SeriesStandingProps | null;
  /** ILCA 4 national ranking strip (shown when viewing ILCA tab / ILCA-only) */
  initialIlcaStanding?: SeriesStandingProps | null;
  initialIlcaStandings?: Partial<Record<ProfileIlcaClass, SeriesStandingProps | null>>;
  initialObservations?: ObservationItem[];
  initialEquipmentHistory?: Record<string, unknown>[];
  canSeePrivate?: boolean;
  canClaim?: boolean;
  isOwner?: boolean;
  isLoggedIn?: boolean;
  profileClaimed?: boolean;
  demoMode?: boolean;
  demoRole?: "public" | "sailor" | "parent" | "coach";
  onDemoClaim?: () => void;
  /** Hide bottom privacy card (e.g. moved to Settings modal in demo) */
  hidePrivacySection?: boolean;
  /** Show "Claimed" vs "Unclaimed" badge in header */
  profileVerified?: boolean;
  /** Open the unified Edit profile modal on initial render (owner only) */
  initialEdit?: boolean;
  /** Open the claim form on initial render (e.g. from ?claim=1 deep link) */
  initialClaimOpen?: boolean;
  /** Attribution ref from ?ref=<event> deep link */
  claimRef?: string | null;
  followControl?: {
    sailorId: string;
    following: boolean;
    disabled: boolean;
    nextPath?: string;
  } | null;
}

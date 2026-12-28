/**
 * SailorPath Asian and Oceania Optimist Index — methodology V1 (Beta) constants.
 *
 * This defines the rolling 12-month methodology (V1 Beta) and candidate event
 * register for Asian and Oceanian Optimist sailors. Figures come from
 * SailorPath's imported official result sheets (starters and verified MNAs)
 * unless a note says otherwise.
 */

export const ASIAN_INDEX_BETA_VERSION = "V2 (Beta)";
export const ASIAN_INDEX_BETA_DRAFT_DATE = "21 December 2026";
export const ASIAN_INDEX_BETA_REVISION = "V2.3 (Beta)";
export const ASIAN_INDEX_BETA_REVISION_DATE = "28 December 2026";
export const ASIAN_INDEX_NAME = "SailorPath Asian and Oceania Optimist Index";
export const ASIAN_INDEX_PATH = "/optimist/asian-index";
export const ASIAN_INDEX_METHODOLOGY_PATH = `${ASIAN_INDEX_PATH}/methodology`;

export const ASIAN_INDEX_V2_EXPONENT = 1.65;
export const ASIAN_INDEX_V2_ROC_EFFECTIVE_STARTERS = 150;

/** Birth years for sailors who are under 13 at the end of the ranking year. */
export function asianIndexUnder13BirthYear(rankingYear: number): number {
  return rankingYear - 12;
}

export type AsianIndexGrade = 200 | 150 | 75 | 40;

export const ASIAN_INDEX_GRADES: readonly {
  grade: AsianIndexGrade;
  label: string;
  ceilingRange: string;
  events: string;
  host: string;
  gates: string;
}[] = [
  {
    grade: 200,
    label: "World Championship",
    ceilingRange: "200",
    events: "IODA Optimist World Championship",
    host: "Anywhere",
    gates: "Official final individual classification; at least 5 completed races",
  },
  {
    grade: 150,
    label: "Continental & Invitational Championship",
    ceilingRange: "150",
    events: "Official IODA continental fleet-racing championships and designated invite-only championships (e.g. Regatta of Champions, scored on an effective elite field of 150)",
    host: "Anywhere",
    gates: "Official final individual classification; at least 5 completed races",
  },
  {
    grade: 75,
    label: "Major international open",
    ceilingRange: "75–100",
    events: "Designated major international Optimist opens, scaled smoothly from 75 to 100 by fleet size and verified MNAs",
    host: "Asia & Oceania by default; a few designated non-regional exceptions",
    gates: "At least 40 valid starters from at least 4 MNAs; 4+ completed races at 1.00× (3 races at 0.85×)",
  },
  {
    grade: 40,
    label: "National championship",
    ceilingRange: "50–70",
    events: "Designated national championships recognised by the national class association or sailing authority, scaled from 50 to 70 by fleet size",
    host: "Asia & Oceania, and the host MNA's own championship",
    gates: "At least 25 valid starters; 4+ completed races at 1.00× (3 races at 0.85×)",
  },
] as const;

export const ASIAN_INDEX_SELECTION_LIMITS: readonly string[] = [
  "At most three results overall (Best 3).",
  "At most one Grade 200 (World Championship) result.",
  "At most two Grade 150 (Continental / Invitational Championship) results.",
  "At most one Regional International Open result per host MNA jurisdiction.",
  "At most one National Championship result overall.",
];

export const ASIAN_INDEX_GRADE_75_CRITERIA = {
  registeredSailors: 50,
  verifiedMnas: 4,
  starters: 40,
  completedRaces: 3,
} as const;

export const ASIAN_INDEX_MNA_REGIONS: readonly { region: string; codes: readonly string[] }[] = [
  { region: "East Asia", codes: ["CHN", "HKG", "JPN", "KOR", "PRK", "MAC", "MNG", "TPE"] },
  { region: "South Asia", codes: ["IND", "PAK", "SRI"] },
  {
    region: "Southeast Asia",
    codes: ["BRU", "CAM", "INA", "MAS", "MYA", "PHI", "SGP", "THA", "TLS", "VIE"],
  },
  { region: "Central Asia", codes: ["AZE", "IRI", "KAZ", "KGZ", "UZB"] },
  {
    region: "West Asia",
    codes: ["BRN", "IRQ", "JOR", "KUW", "LIB", "OMA", "PLE", "QAT", "KSA", "UAE"],
  },
  {
    region: "Oceania",
    codes: ["AUS", "NZL", "COK", "FIJ", "GUM", "PNG", "SAM", "VAN", "ASA"],
  },
];

/**
 * Legacy V1 linear points for one result: E × (N − P + 1) / N.
 * Retained for historical fixture regression tests.
 */
export function asianIndexPoints(grade: AsianIndexGrade, starters: number, place: number): number {
  if (!Number.isFinite(starters) || starters < 1) throw new Error("starters must be at least 1");
  if (!Number.isFinite(place) || place < 1 || place > starters) {
    throw new Error("place must be between 1 and the number of starters");
  }
  return (grade * (starters - place + 1)) / starters;
}

/**
 * Depth-adjusted V2 maximum points ceiling for an event.
 */
export function asianIndexEventCeiling(
  grade: AsianIndexGrade,
  starters: number,
  verifiedMnas: number | null = null,
  isSplitSmallFleet = false
): number {
  if (grade === 200) return 200;
  if (grade === 150) return 150;
  if (grade === 75) {
    const mnas = verifiedMnas ?? 4;
    const raw = Math.min(
      100,
      75 + 15 * Math.min(1, starters / 100) + 10 * Math.min(1, mnas / 10)
    );
    return isSplitSmallFleet && starters < 40 ? raw * 0.9 : raw;
  }
  return Math.min(70, 50 + 20 * Math.min(1, starters / 80));
}

/**
 * V2 race-count reliability weight: 4+ races = 1.00×, 3 races = 0.85×, < 3 races = 0.
 */
export function asianIndexRaceWeight(raceCount: number | null | undefined): number {
  const races = raceCount ?? 0;
  if (races >= 4) return 1.0;
  if (races === 3) return 0.85;
  return 0;
}

/**
 * V2 smooth recency taper: 100% for 0–180 days, tapering linearly to 80% at 365+ days.
 */
export function asianIndexRecencyWeight(endDate: string, now: Date): number {
  const endMs = Date.parse(`${endDate}T00:00:00Z`);
  if (!Number.isFinite(endMs)) return 1.0;
  const ageDays = Math.max(0, (now.getTime() - endMs) / 86_400_000);
  if (ageDays <= 180) return 1.0;
  return Math.max(0.8, 1.0 - (0.2 * (ageDays - 180)) / 185);
}

/**
 * V2 Index points for one result:
 *   Ceiling × ((N_eff − P + 1) / N_eff)^1.65 × RaceWeight × RecencyWeight
 */
export function asianIndexPointsV2(params: {
  grade: AsianIndexGrade;
  starters: number;
  place: number;
  verifiedMnas?: number | null;
  raceCount?: number | null;
  endDate?: string;
  now?: Date;
  isInviteOnlyElite?: boolean;
  isSplitSmallFleet?: boolean;
}): number {
  const {
    grade,
    starters,
    place,
    verifiedMnas = null,
    raceCount = 4,
    endDate,
    now,
    isInviteOnlyElite = false,
    isSplitSmallFleet = false,
  } = params;
  if (!Number.isFinite(starters) || starters < 1) throw new Error("starters must be at least 1");
  if (!Number.isFinite(place) || place < 1 || place > starters) {
    throw new Error("place must be between 1 and the number of starters");
  }
  const effectiveStarters = isInviteOnlyElite
    ? Math.max(starters, ASIAN_INDEX_V2_ROC_EFFECTIVE_STARTERS)
    : starters;
  const pct = (effectiveStarters - place + 1) / effectiveStarters;
  const ceiling = asianIndexEventCeiling(grade, starters, verifiedMnas, isSplitSmallFleet);
  const raceWeight = asianIndexRaceWeight(raceCount);
  const recencyWeight = endDate && now ? asianIndexRecencyWeight(endDate, now) : 1.0;
  return ceiling * Math.pow(pct, ASIAN_INDEX_V2_EXPONENT) * raceWeight * recencyWeight;
}

export type RegisterCheck = "meets" | "meets_pending_verification" | "unverified" | "open";

export type AsianIndexRegisterEntry = {
  id: string;
  name: string;
  /** Host MNA code used for country caps. */
  host: string;
  dates: string;
  grade: AsianIndexGrade;
  starters: number | null;
  verifiedMnas: number | null;
  races: number | null;
  check: RegisterCheck;
  note: string;
};

/**
 * Proposed register. Every entry is a candidate only: nothing is designated
 * until SailorPath publishes the designation record with its timestamp.
 */
export const ASIAN_INDEX_PROPOSED_REGISTER: readonly AsianIndexRegisterEntry[] = [
  {
    id: "2025-iod-asian-oceanian",
    name: "2025 IODA Asian & Oceanian Championship",
    host: "OMA",
    dates: "25 Oct – 1 Nov 2025 · Mussanah",
    grade: 150,
    starters: 170,
    verifiedMnas: null,
    races: 7,
    check: "meets_pending_verification",
    note: "Baseline 2025/26 cycle anchor. Reached its 12-month final-race anniversary on 1 Nov 2026; retained in the current beta baseline pending the December 2026 championship in Colombo.",
  },
  {
    id: "2026-iod-worlds",
    name: "2026 IODA World Championship",
    host: "MAR",
    dates: "18–28 Jun 2026 · Tangier",
    grade: 200,
    starters: 284,
    verifiedMnas: null,
    races: 12,
    check: "meets",
    note: "World Championship Grade 200. Counts until 28 Jun 2027. At most one Grade 200 result per sailor.",
  },
  {
    id: "2026-iod-europeans",
    name: "2026 Optimist European Championship",
    host: "POL",
    dates: "24–31 Jul 2026 · Gdynia",
    grade: 150,
    starters: 292,
    verifiedMnas: null,
    races: 8,
    check: "meets",
    note: "Continental championship candidate scored in separate Boys (170 starters) and Girls (122 starters) premier divisions.",
  },
  {
    id: "2026-iod-asian-oceanian",
    name: "2026 IODA Asian & Oceanian Championship",
    host: "SRI",
    dates: "12–19 Dec 2026 · Colombo",
    grade: 150,
    starters: null,
    verifiedMnas: null,
    races: null,
    check: "open",
    note: "Pending verification. Scores only once the official final classification is confirmed.",
  },
  {
    id: "lirp-2026-gold",
    name: "22nd Langkawi International Regatta Perdana — Optimist Gold",
    host: "MAS",
    dates: "8–12 Feb 2026 · Langkawi",
    grade: 75,
    starters: 59,
    verifiedMnas: 4,
    races: 12,
    check: "meets",
    note: "Meets the criteria with no margin on MNAs (MAS, THA, SGP, TPE). One sailor has no recorded nationality.",
  },
  {
    id: "lysc-2026-gold",
    name: "5th Langkawi International Youth Sailing Championship — Optimist (Gold & Silver)",
    host: "MAS",
    dates: "24–28 Jun 2026 · Langkawi",
    grade: 75,
    starters: 99,
    verifiedMnas: 7,
    races: 10,
    check: "meets_pending_verification",
    note: "Qualifying-split Open fleet: Gold 50 + Silver 49 = 99 starters. Combined classification is scored.",
  },
  {
    id: "thailand-international-2026",
    name: "Thailand International Sailing Championships — Optimist",
    host: "THA",
    dates: "15–18 Apr 2026 · Sattahip",
    grade: 75,
    starters: 65,
    verifiedMnas: 4,
    races: 12,
    check: "meets_pending_verification",
    note: "Meets the criteria only if all four MNAs hold (THA, MAS, CHN, HKG). Ten entries have no recorded nationality and must be resolved first.",
  },
  {
    id: "sysc-2026-gold",
    name: "Singapore Youth Sailing Championships — Optimist Gold",
    host: "SGP",
    dates: "14–17 Mar 2026 · Singapore",
    grade: 75,
    starters: 106,
    verifiedMnas: 6,
    races: 11,
    check: "meets",
    note: "Scores the Optimist Gold championship fleet. SYSC Gold and Silver are ranking/pathway fleets, not a qualifying split.",
  },
  {
    id: "hkrw-2026-optimist-main",
    name: "Hong Kong Race Week 2026 — Optimist Main",
    host: "HKG",
    dates: "27 Jan – 1 Feb 2026 · Hong Kong",
    grade: 75,
    starters: 77,
    verifiedMnas: 7,
    races: 9,
    check: "meets",
    note: "Meets criteria with 77 starters across 7 verified MNAs (HKG, CHN, MAC, SGP, THA, GRE, PUR) and 9 completed races.",
  },
  {
    id: "eastern-seaboard-2026",
    name: "18th Eastern Seaboard Regatta — Optimist",
    host: "THA",
    dates: "28 Oct – 1 Nov 2026 · Pattaya",
    grade: 75,
    starters: 135,
    verifiedMnas: 6,
    races: 8,
    check: "meets",
    note: "68 Gold + 67 Silver starters published on SailorPath across THA, SGP, MAS, HKG, CHN, and TPE (8 completed races). Shares the Thailand host cap with the Thailand International.",
  },
  {
    id: "phuket-kings-cup",
    name: "Phuket King's Cup",
    host: "THA",
    dates: "7–10 Dec 2026 · Phuket",
    grade: 75,
    starters: 59,
    verifiedMnas: 6,
    races: 10,
    check: "meets",
    note: "38th Phuket King's Cup 2026 Optimist: 59 starters, 10 races, 6 MNAs. Official notice board links the SailingTech final HTML; no official PDF was published. Shares the Thailand host cap with Thailand International and Eastern Seaboard.",
  },
  {
    id: "mussanah-race-week",
    name: "Mussanah Race Week",
    host: "OMA",
    dates: "Open for nomination",
    grade: 75,
    starters: null,
    verifiedMnas: null,
    races: null,
    check: "open",
    note: "Open for nomination. Needs a Notice of Race and entry evidence.",
  },
  {
    id: "snsc-2026-gold",
    name: "Singapore National Sailing Championships — Optimist Gold",
    host: "SGP",
    dates: "11–13 Sep 2026 · Singapore",
    grade: 40,
    starters: 83,
    verifiedMnas: 7,
    races: 9,
    check: "meets",
    note: "Scores the Optimist Gold championship fleet. SNSC Gold and Silver are ranking/pathway fleets that raced on separate weekends.",
  },
  {
    id: "msa-nsc-milo-national-open",
    name: "MSA–NSC–MILO National Open (Overall / U16)",
    host: "MAS",
    dates: "To be confirmed",
    grade: 40,
    starters: null,
    verifiedMnas: null,
    races: null,
    check: "unverified",
    note: "No result data in SailorPath yet. Needs a final classification showing at least 25 starters and 4 races.",
  },
  {
    id: "youth-thailand-national-2026",
    name: "Youth Thailand National Sailing Championship 2026 (Optimist)",
    host: "THA",
    dates: "18–20 Sep 2026 · Sattahip",
    grade: 40,
    starters: 58,
    verifiedMnas: 1,
    races: 3,
    check: "unverified",
    note: "The recorded scorecard has 58 entries and 3 races. V2 scores 3-race national championships at 0.85×.",
  },
  {
    id: "australian-optimist-championship-2026",
    name: "2026 Musto Australian Optimist Championship (Optimist Gold & Silver)",
    host: "AUS",
    dates: "8–15 Jan 2026 · Hobart",
    grade: 40,
    starters: 90,
    verifiedMnas: 4,
    races: 11,
    check: "meets",
    note: "Qualifying-split Open fleet: Gold 45 + Silver 45 = 90 starters. Intermediate is not scored.",
  },
  {
    id: "new-zealand-optimist-championship-2026",
    name: "2026 Toyota New Zealand Optimist National Championship (Optimist Gold & Silver)",
    host: "NZL",
    dates: "3–7 Apr 2026 · New Plymouth",
    grade: 40,
    starters: 86,
    verifiedMnas: 5,
    races: 11,
    check: "meets",
    note: "Qualifying-split Open fleet: Gold 43 + Silver 43 = 86 starters. Green and White fleets are not scored.",
  },
  {
    id: "taiwan-presidents-cup-2026",
    name: "115th Academic Year National President's Cup (Optimist)",
    host: "TPE",
    dates: "14–16 Aug 2026 · Penghu / Tainan",
    grade: 40,
    starters: 72,
    verifiedMnas: 1,
    races: 6,
    check: "meets",
    note: "National championship recognized by Chinese Taipei Sailing Association (CTSA). 44 Boys + 28 Girls starters.",
  },
  {
    id: "yai-junior-national-championship-2023",
    name: "YAI Junior National Sailing Championship 2023 (Optimist)",
    host: "IND",
    dates: "2023 · India",
    grade: 40,
    starters: 32,
    verifiedMnas: 1,
    races: 10,
    check: "meets",
    note: "National championship recognized by the Yachting Association of India (YAI). 32 starters, 10 completed races.",
  },
  {
    id: "ksaf-presidents-cup-youth-nationals-2026",
    name: "2026 KSAF President's Cup National Youth Sailing Championships (Optimist)",
    host: "KOR",
    dates: "8–11 May 2026 · Seoul",
    grade: 40,
    starters: 38,
    verifiedMnas: 1,
    races: 8,
    check: "meets",
    note: "National youth sailing championships organized by the Korea Sailing Federation (대한요트협회 / KSAF). 38 starters, 8 completed races.",
  },
  {
    id: "other-national-championships",
    name: "Hong Kong, UAE, Oman and other Asian & Oceanian national championships",
    host: "Various",
    dates: "Open for nomination",
    grade: 40,
    starters: null,
    verifiedMnas: null,
    races: null,
    check: "open",
    note: "Each country nominates its single premier national championship per year.",
  },
];

export const ASIAN_INDEX_CHECK_LABELS: Record<RegisterCheck, string> = {
  meets: "Meets criteria",
  meets_pending_verification: "Meets, to verify",
  unverified: "Unverified",
  open: "Open for nomination",
};

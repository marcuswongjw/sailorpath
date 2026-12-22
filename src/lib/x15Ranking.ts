/**
 * X-15 Performance Index — v1.0 (Beta)
 *
 * Replaces the v0.2 additive Best-6 points model with a calendar-aware,
 * strength-of-field Performance Index designed for the 2026–2027 X-15 circuit:
 *
 * 1. Four Equipment-Aligned Ladders:
 *    - Senior Men (6.5m & 5m carbon) — unifies Gold + Silver fleets automatically
 *    - Women (Senior & U19; 6m & 4.5m carbon) — with U19 filter tag
 *    - Youth (U19 & U17; carbon) — keeps mixed U17 (5.5m & 4m) together; U17 Female is NOT merged into Senior Women
 *    - Junior (U15 & U13; aluminium mast) — with U13 filter tag
 * 2. Dynamic Event Strength (0–1000):
 *    Tier Floor + Fleet Depth (log2 valid starters + nations) + Field Quality Bonus (prior index of top seeded attendees).
 * 3. Non-Linear Finish Curve:
 *    Top-heavy curve 0.15 + 0.85 * ((N - P) / (N - 1))^1.35 rewarding podiums and Gold Fleet.
 * 4. Peak-Anchored Best-3 Weighted Average (no volume/travel-budget distortion):
 *    - 1 event:  0.85 * E1 (15% single-event confirmation discount)
 *    - 2 events: 0.60 * E1 + 0.40 * E2
 *    - 3+ events: 0.50 * E1 + 0.30 * E2 + 0.20 * E3
 * 5. Smooth Rolling Time Decay (no 365-day cliff):
 *    - Standard events: 100% weight for 12 months, linear decay to 0% over months 12–18.
 *    - World / Youth World Championships: rider-specific replacement on next valid Worlds;
 *      100% weight for 18 months, linear decay to 0% over months 18–24.
 * 6. Companion Calendar-Year Season Tour Standings:
 *    Best 4 raw event scores within a single calendar year (e.g. 2027).
 */

export type X15LadderKey = "senior-men" | "women" | "youth" | "junior";

export type X15EventCategory =
  | "world-championship"
  | "youth-world-championship"
  | "continental-championship"
  | "class-circuit-open"
  | "national-championship"
  | "non-scoring";

export interface X15LadderDefinition {
  key: X15LadderKey;
  label: string;
  shortLabel: string;
  equipmentSpec: string;
  filterTags: readonly string[];
  acceptedSheetDivisions: readonly string[];
}

export const X15_RANKING_LADDERS: readonly X15LadderDefinition[] = [
  {
    key: "senior-men",
    label: "Senior Men",
    shortLabel: "Senior Men",
    equipmentSpec: "Carbon mast · 6.5m & 5m wings",
    filterTags: ["Master"],
    acceptedSheetDivisions: [
      "Senior Men",
      "Senior Male",
      "Senior Men Gold",
      "Senior Men Silver",
      "Gold Fleet Senior Male",
      "Silver Fleet Senior Male",
    ],
  },
  {
    key: "women",
    label: "Women (Senior & U19)",
    shortLabel: "Women",
    equipmentSpec: "Carbon mast · 6m & 4.5m wings",
    filterTags: ["U19", "Master"],
    acceptedSheetDivisions: [
      "Senior Women",
      "Senior Female",
      "U19 and U17 Women",
      "Youth Female U19",
      "Youth Female (U19)",
      "U19 Women",
      "Women",
      "Female",
    ],
  },
  {
    key: "youth",
    label: "Youth (U19 & U17)",
    shortLabel: "Youth U19/U17",
    equipmentSpec: "Carbon mast · U19 (6m/4.5m) & U17 (5.5m/4m)",
    filterTags: ["U17", "Female"],
    acceptedSheetDivisions: [
      "U19 and U17 Men",
      "Youth Male U19",
      "Youth Male (U19)",
      "U19 Men",
      "U19",
      "U17",
    ],
  },
  {
    key: "junior",
    label: "Junior (U15 & U13)",
    shortLabel: "Junior U15/U13",
    equipmentSpec: "Aluminium mast · U15 (5m/4m) & U13 (4.5m)",
    filterTags: ["U13", "Female"],
    acceptedSheetDivisions: [
      "U15 and U13",
      "Junior U15",
      "Junior (U15)",
      "U15",
      "Junior",
      "Junior — U15 & U13",
    ],
  },
] as const;

export const X15_INDEX_BETA_NOTICE =
  "Beta Notice: The X-15 Performance Index is a peak-anchored, strength-of-field rolling index (best 3 results across an 18-month window) designed to compare riders fairly across uneven regional calendars.";

export function normalizeX15Ladder(rawDivision: string | null | undefined): X15LadderKey | null {
  if (!rawDivision) return null;
  const cleaned = rawDivision.trim().toLowerCase().replace(/\s+/g, " ");
  for (const def of X15_RANKING_LADDERS) {
    if (def.acceptedSheetDivisions.some((candidate) => candidate.toLowerCase() === cleaned)) {
      return def.key;
    }
  }
  return null;
}

/**
 * Valid starter check:
 * A rider is a valid starter if they started at least one race in the series.
 * A rider recorded only as DNS or DNC across all races is excluded from N.
 */
export function isAllDnsOrDnc(
  races: readonly { score?: number; code?: string | null }[] | undefined,
): boolean {
  if (!races || races.length === 0) return false;
  return races.every((r) => {
    const code = (r.code || "").toUpperCase();
    return code === "DNS" || code === "DNC";
  });
}

export interface RawRiderRaceRecord {
  officialRank: number;
  races?: readonly { score?: number; code?: string | null }[];
  seriesDisqualification?: boolean; // DGM, RRS 69 gross misconduct
  isProvisional?: boolean;
}

export interface ReindexedRiderRecord<T extends RawRiderRaceRecord> {
  record: T;
  isValidStarter: boolean;
  reindexedPlace: number | null; // P in [1, N]
  heldForReview: boolean;
  fleet?: "Gold" | "Silver";
}

/**
 * Filters and re-indexes valid starters in relative order of the official final results.
 * Excludes all-DNS/DNC entries from N, sets P in [1, N], and flags series-level DQs for review.
 */
export function reindexDivisionStarters<T extends RawRiderRaceRecord>(
  entries: readonly T[],
): {
  validStartersCount: number; // N
  reindexed: ReindexedRiderRecord<T>[];
} {
  const sorted = [...entries].sort((a, b) => a.officialRank - b.officialRank);
  let currentRank = 1;
  const reindexed: ReindexedRiderRecord<T>[] = [];

  for (const entry of sorted) {
    if (entry.seriesDisqualification) {
      reindexed.push({
        record: entry,
        isValidStarter: false,
        reindexedPlace: null,
        heldForReview: true,
      });
      continue;
    }

    if (isAllDnsOrDnc(entry.races)) {
      reindexed.push({
        record: entry,
        isValidStarter: false,
        reindexedPlace: null,
        heldForReview: false,
      });
      continue;
    }

    reindexed.push({
      record: entry,
      isValidStarter: true,
      reindexedPlace: currentRank++,
      heldForReview: Boolean(entry.isProvisional),
    });
  }

  return { validStartersCount: currentRank - 1, reindexed };
}

/**
 * Unifies Gold and Silver fleet sheets of the same event & division into a single
 * re-indexed fleet: all valid Gold starters occupy places 1..N_gold, followed by
 * all valid Silver starters occupying N_gold+1..N_total.
 */
export function unifyGoldSilverFleets<T extends RawRiderRaceRecord>(
  goldEntries: readonly T[],
  silverEntries: readonly T[],
): {
  validStartersCount: number;
  goldValidCount: number;
  silverValidCount: number;
  reindexed: ReindexedRiderRecord<T>[];
} {
  const goldRes = reindexDivisionStarters(goldEntries);
  const silverRes = reindexDivisionStarters(silverEntries);

  const combined: ReindexedRiderRecord<T>[] = [];
  for (const item of goldRes.reindexed) {
    combined.push({ ...item, fleet: "Gold" });
  }
  for (const item of silverRes.reindexed) {
    combined.push({
      ...item,
      fleet: "Silver",
      reindexedPlace:
        item.isValidStarter && item.reindexedPlace !== null
          ? goldRes.validStartersCount + item.reindexedPlace
          : null,
    });
  }

  return {
    validStartersCount: goldRes.validStartersCount + silverRes.validStartersCount,
    goldValidCount: goldRes.validStartersCount,
    silverValidCount: silverRes.validStartersCount,
    reindexed: combined,
  };
}

/**
 * Minimum completed races required for a division to score on the Performance Index.
 */
export function minCompletedRacesForCategory(category: X15EventCategory): number {
  switch (category) {
    case "world-championship":
    case "youth-world-championship":
    case "continental-championship":
      return 2;
    case "class-circuit-open":
    case "national-championship":
      return 3;
    case "non-scoring":
      return Infinity;
  }
}

/**
 * Base Event Strength floor by championship tier (0–1000 scale).
 */
export function tierFloorForCategory(category: X15EventCategory): number {
  switch (category) {
    case "world-championship":
      return 600;
    case "youth-world-championship":
      return 550;
    case "continental-championship":
      return 400;
    case "class-circuit-open":
    case "national-championship":
      return 250;
    case "non-scoring":
      return 0;
  }
}

export interface X15EventStrengthInput {
  category: X15EventCategory;
  validStarters: number; // N
  nationsCount: number;
  completedRaces: number;
  /** Prior X-15 Index values of riders competing in this division (for Field Quality Bonus). */
  attendeePriorIndexes?: readonly number[];
}

export interface X15EventStrengthBreakdown {
  eventStrength: number; // 0..1000
  tierFloor: number;
  fleetDepthBonus: number;
  nationsBonus: number;
  fieldQualityBonus: number;
  isScoring: boolean;
}

function round1(value: number): number {
  return Math.round(value * 10) / 10;
}

/**
 * Calculates Dynamic Event Strength on a 0–1000 scale:
 *   EventStrength = min(1000, TierFloor + FleetDepthBonus + NationsBonus + FieldQualityBonus)
 * where:
 *   - FleetDepthBonus   = min(250, 50 * log2(max(2, N_valid)))
 *   - NationsBonus      = min(50, 5 * nationsCount)
 *   - FieldQualityBonus = min(100, avg(top 3 attendee prior indexes) * 0.18)
 */
export function calculateX15EventStrength(input: X15EventStrengthInput): X15EventStrengthBreakdown {
  const { category, validStarters, nationsCount, completedRaces, attendeePriorIndexes = [] } = input;
  const tierFloor = tierFloorForCategory(category);

  if (
    category === "non-scoring" ||
    tierFloor <= 0 ||
    !Number.isInteger(validStarters) ||
    validStarters < 3 ||
    completedRaces < minCompletedRacesForCategory(category)
  ) {
    return {
      eventStrength: 0,
      tierFloor: 0,
      fleetDepthBonus: 0,
      nationsBonus: 0,
      fieldQualityBonus: 0,
      isScoring: false,
    };
  }

  const fleetDepthBonus = round1(Math.min(250, 50 * Math.log2(Math.max(2, validStarters))));
  const nationsBonus = round1(Math.min(50, 5 * Math.max(0, nationsCount)));

  const top3 = [...attendeePriorIndexes]
    .filter((v) => Number.isFinite(v) && v > 0)
    .sort((a, b) => b - a)
    .slice(0, 3);
  const fieldQualityBonus =
    top3.length > 0 ? round1(Math.min(100, (top3.reduce((acc, v) => acc + v, 0) / 3) * 0.18)) : 0;

  const eventStrength = round1(Math.min(1000, tierFloor + fleetDepthBonus + nationsBonus + fieldQualityBonus));

  return {
    eventStrength,
    tierFloor,
    fleetDepthBonus,
    nationsBonus,
    fieldQualityBonus,
    isScoring: true,
  };
}

/**
 * Top-heavy finish curve in [0.15, 1.0]:
 *   finishFactor(P, N) = 0.15 + 0.85 * ((N - P) / (N - 1))^1.35
 */
export function calculateX15FinishFactor(place: number, validStarters: number): number {
  if (!Number.isInteger(validStarters) || validStarters < 3) return 0;
  if (!Number.isInteger(place) || place < 1 || place > validStarters) return 0;
  return 0.15 + 0.85 * Math.pow((validStarters - place) / (validStarters - 1), 1.35);
}

/**
 * Calculates a rider's single-event score on the 0–1000 X-15 Performance Index scale.
 */
export function calculateX15EventScore(input: {
  eventStrength: number;
  place: number;
  validStarters: number;
  didStartAtLeastOneRace?: boolean;
}): number {
  const { eventStrength, place, validStarters, didStartAtLeastOneRace = true } = input;
  if (!didStartAtLeastOneRace || eventStrength <= 0) return 0;
  const factor = calculateX15FinishFactor(place, validStarters);
  if (factor <= 0) return 0;
  return round1(eventStrength * factor);
}

function diffDaysUtc(earlierIso: string, laterIso: string): number {
  const [y1, m1, d1] = earlierIso.split("-").map(Number);
  const [y2, m2, d2] = laterIso.split("-").map(Number);
  const t1 = Date.UTC(y1, m1 - 1, d1);
  const t2 = Date.UTC(y2, m2 - 1, d2);
  return Math.floor((t2 - t1) / 86_400_000);
}

export function isWorldsCategory(category: X15EventCategory): boolean {
  return category === "world-championship" || category === "youth-world-championship";
}

/**
 * Smooth time-decay weight in [0, 1]:
 * - Standard events: 1.0 for 0..365 days (12m), linear decay to 0.0 over 365..548 days (12–18m).
 * - World / Youth World Championships: 1.0 for 0..548 days (18m), linear decay to 0.0 over 548..730 days (18–24m).
 */
export function calculateX15RecencyWeight(
  eventEndDate: string,
  asOfDate: string,
  category: X15EventCategory,
): number {
  const days = diffDaysUtc(eventEndDate, asOfDate);
  if (days < 0) return 0;

  const fullDays = isWorldsCategory(category) ? 548 : 365;
  const maxDays = isWorldsCategory(category) ? 730 : 548;

  if (days <= fullDays) return 1.0;
  if (days >= maxDays) return 0.0;
  return Math.round(((maxDays - days) / (maxDays - fullDays)) * 10000) / 10000;
}

export interface X15RiderEventResult {
  eventId: string;
  eventSlug: string;
  eventName: string;
  ladder: X15LadderKey;
  eventEndDate: string; // YYYY-MM-DD
  category: X15EventCategory;
  eventStrength: number; // 0..1000
  rawScore: number; // 0..1000 (before recency decay)
  reindexedPlace: number;
  officialPlace: number;
  validStarters: number;
  fleet?: "Gold" | "Silver";
  isValidChampionship?: boolean; // defaults to true
  isProvisional?: boolean;
}

export interface X15CountedEventBreakdown {
  result: X15RiderEventResult;
  recencyWeight: number;
  effectiveScore: number; // rawScore * recencyWeight
  slotWeight: number; // 0.85 | 0.60 | 0.50 | 0.40 | 0.30 | 0.20
  contribution: number; // effectiveScore * slotWeight
}

export interface X15RiderIndexSummary {
  ladder: X15LadderKey;
  indexScore: number; // 0..1000
  eventsCounted: number; // 0..3
  isSingleEventDiscounted: boolean;
  countedEvents: X15CountedEventBreakdown[];
  excludedEvents: Array<{
    result: X15RiderEventResult;
    reason:
      | "zero-score"
      | "invalid-championship"
      | "expired"
      | "replaced-by-subsequent-worlds"
      | "outside-top-3";
  }>;
  hasProvisionalResults: boolean;
  betaNotice: string;
}

/**
 * Computes a rider's X-15 Performance Index on a given ladder using the
 * Peak-Anchored Best-3 Weighted Average:
 *   - 1 eligible event:  0.85 * E1 (15% single-event confirmation discount)
 *   - 2 eligible events: 0.60 * E1 + 0.40 * E2
 *   - 3+ eligible events: 0.50 * E1 + 0.30 * E2 + 0.20 * E3
 */
export function computeX15RiderIndex(
  candidates: readonly X15RiderEventResult[],
  asOfDate: string,
  ladder: X15LadderKey,
): X15RiderIndexSummary {
  const ladderCandidates = candidates.filter((c) => c.ladder === ladder && c.eventEndDate <= asOfDate);
  const excludedEvents: X15RiderIndexSummary["excludedEvents"] = [];

  const validCandidates: X15RiderEventResult[] = [];
  for (const c of ladderCandidates) {
    if (c.rawScore <= 0 || c.category === "non-scoring") {
      excludedEvents.push({ result: c, reason: "zero-score" });
      continue;
    }
    if (c.isValidChampionship === false) {
      excludedEvents.push({ result: c, reason: "invalid-championship" });
      continue;
    }
    validCandidates.push(c);
  }

  // Rider-specific Worlds replacement: most recent valid Worlds on this ladder replaces earlier Worlds
  const worldsList = validCandidates
    .filter((c) => isWorldsCategory(c.category))
    .sort((a, b) => a.eventEndDate.localeCompare(b.eventEndDate));

  const replacedWorlds = new Set<X15RiderEventResult>();
  if (worldsList.length > 1) {
    for (let i = 0; i < worldsList.length - 1; i++) {
      replacedWorlds.add(worldsList[i]);
      excludedEvents.push({ result: worldsList[i], reason: "replaced-by-subsequent-worlds" });
    }
  }

  // Apply smooth recency decay and filter expired results
  const activePool: Array<{ result: X15RiderEventResult; recencyWeight: number; effectiveScore: number }> = [];
  for (const c of validCandidates) {
    if (replacedWorlds.has(c)) continue;
    const recencyWeight = calculateX15RecencyWeight(c.eventEndDate, asOfDate, c.category);
    if (recencyWeight <= 0) {
      excludedEvents.push({ result: c, reason: "expired" });
      continue;
    }
    const effectiveScore = round1(c.rawScore * recencyWeight);
    activePool.push({ result: c, recencyWeight, effectiveScore });
  }

  activePool.sort(
    (a, b) =>
      b.effectiveScore - a.effectiveScore ||
      b.result.eventEndDate.localeCompare(a.result.eventEndDate),
  );

  const top = activePool.slice(0, 3);
  for (const extra of activePool.slice(3)) {
    excludedEvents.push({ result: extra.result, reason: "outside-top-3" });
  }

  let slotWeights: number[] = [];
  if (top.length === 1) slotWeights = [0.85];
  else if (top.length === 2) slotWeights = [0.6, 0.4];
  else if (top.length >= 3) slotWeights = [0.5, 0.3, 0.2];

  const countedEvents: X15CountedEventBreakdown[] = top.map((item, i) => {
    const slotWeight = slotWeights[i];
    return {
      result: item.result,
      recencyWeight: item.recencyWeight,
      effectiveScore: item.effectiveScore,
      slotWeight,
      contribution: round1(item.effectiveScore * slotWeight),
    };
  });

  const indexScore = round1(
    top.reduce((acc, item, i) => acc + item.effectiveScore * slotWeights[i], 0),
  );

  return {
    ladder,
    indexScore,
    eventsCounted: countedEvents.length,
    isSingleEventDiscounted: countedEvents.length === 1,
    countedEvents,
    excludedEvents,
    hasProvisionalResults: countedEvents.some((c) => Boolean(c.result.isProvisional)),
    betaNotice: X15_INDEX_BETA_NOTICE,
  };
}

export interface X15SeasonTourStanding {
  ladder: X15LadderKey;
  seasonYear: number;
  totalPoints: number;
  eventsCounted: number;
  countedEvents: X15RiderEventResult[];
  uncountedEvents: X15RiderEventResult[];
}

/**
 * Companion Calendar-Year Season Tour Standings (e.g. 2027 Season Race):
 * Sums a rider's best 4 raw event scores within the given calendar year on a ladder.
 * Resets on 1 January each year to reward active circuit participation separately
 * from the rolling X-15 Performance Index.
 */
export function computeX15SeasonTourStanding(
  candidates: readonly X15RiderEventResult[],
  seasonYear: number,
  ladder: X15LadderKey,
  maxEvents = 4,
): X15SeasonTourStanding {
  const prefix = `${seasonYear}-`;
  const seasonEvents = candidates
    .filter(
      (c) =>
        c.ladder === ladder &&
        c.eventEndDate.startsWith(prefix) &&
        c.rawScore > 0 &&
        c.category !== "non-scoring" &&
        c.isValidChampionship !== false,
    )
    .sort((a, b) => b.rawScore - a.rawScore || b.eventEndDate.localeCompare(a.eventEndDate));

  const countedEvents = seasonEvents.slice(0, maxEvents);
  const uncountedEvents = seasonEvents.slice(maxEvents);
  const totalPoints = round1(countedEvents.reduce((acc, c) => acc + c.rawScore, 0));

  return {
    ladder,
    seasonYear,
    totalPoints,
    eventsCounted: countedEvents.length,
    countedEvents,
    uncountedEvents,
  };
}

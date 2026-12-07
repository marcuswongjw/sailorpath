import {
  isExplicitGuest,
  isInSgSeries,
  isSgpNationality,
} from "@/lib/seriesMembership";
import { toYmd } from "@/lib/datesSg";
import type { OfficialRaceResultInput } from "@/types/raceResult";


export interface SailorRecord {
  id: string;
  name: string;
  handle: string;
  sailNumber: string;
  /** Class-specific ILCA 4 sail number (Optimist keeps sailNumber) */
  sailNumberIlca4?: string | null;
  /** Techno 293 / iQFOiL / WingFoil board number (not an Optimist sail) */
  boardNumber?: string | null;
  ilca4NationalList?: boolean | null;
  ilca6NationalList?: boolean | null;
  ilca7NationalList?: boolean | null;
  club: string;
  school?: string | null;
  nationality?: string | null;
  avatarUrl?: string | null;
  parentId?: string | null;
  ownerRelation?: string | null;
  goldEntryDate: string | null;
  silverEntryDate: string | null;
  dropDate: string | null;
  /** SG Series membership: Guest | Series (legacy Gold/Silver = Series) */
  currentFleet?: string | null;
  dob?: string | null;
  weight?: number | null;
  bio?: string | null;
  gender?: string | null;
  nationalSquadStatus?: string | null;
  instagram?: string | null;
  facebook?: string | null;
  natSquadStatusJan25?: string | null;
  natSquadStatusJul25?: string | null;
  natSquadStatusJan26?: string | null;
  natSquadStatusJul26?: string | null;
  natSquadStatusJan27?: string | null;
  natSquadStatusJul27?: string | null;
  histRankingJun24?: number | null;
  histRankingDec24?: number | null;
  histRankingJun25?: number | null;
  histRankingDec25?: number | null;
  histRankingJun26?: number | null;
  histRankingDec26?: number | null;
  /** One or more years, e.g. "2023, 2025" (or legacy single number) */
  worlds?: string | number | null;
  european?: string | number | null;
  asian?: string | number | null;
  seaGames?: string | number | null;
}

export interface RegattaRecord {
  id: string;
  name: string;
  slug: string;
  date: string; // ISO format
  totalFleetSize: number;
  division?: string;
  /** Number of races in the event (for race-by-race logs) */
  raceCount?: number | null;
  /** e.g. SG, MY */
  geography?: string | null;
  /** e.g. Optimist, ILCA 6 */
  boatClass?: string | null;
  /** Every class sailed at this regatta, when it is more than boatClass. */
  classes?: string[] | null;
  /** false = personal / overseas logbook only — not in Best 3 of 5 */
  countsForRanking?: boolean | null;
  /** Scheduled upcoming ranking regatta without uploaded results yet */
  isUpcomingPlaceholder?: boolean;
  /** Host venue / club */
  venue?: string | null;
  /** Conclusion date for multi-day regattas */
  endDate?: string | null;
  /** Notice of Race / SI document URL */
  norUrl?: string | null;
  /** Entry portal registration URL */
  registrationUrl?: string | null;
  /** Organiser-published final results URL. */
  officialResultsUrl?: string | null;
  /** Display title for the organiser-published result source. */
  officialResultsSourceName?: string | null;
  /** Highlights official Asian Games / Perth Camp / Worlds selection trials */
  isSelectionTrial?: boolean | null;
  /** Explicit selection-event catalog id for this class sheet. */
  selectionEventId?: string | null;
  /** Weekend this class sheet belongs to. */
  eventId?: string | null;
  /** Public slug of that weekend, when the sheet is linked. */
  eventSlug?: string | null;
  /** Public name of that weekend. */
  eventName?: string | null;
  /** Organizing authority */
  organizer?: string | null;
  /** Schedule / tide / logistics notes */
  scheduleNotes?: string | null;
  /** Geographic region: Singapore | Asia | Europe | International */
  region?: string | null;
  /** Target fleet / eligibility: e.g. National Squads, Juniores & Cadetti */
  targetFleet?: string | null;
  /** Critical deadlines: e.g. early bird, charter reservation, registration cutoffs */
  keyDeadlines?: string | null;
  /** Pre-event clinic / tuning camp dates */
  clinicDates?: string | null;
  /** Official Notice of Race prize categories and awards summary */
  prizesSummary?: string | null;
  /** Campaign estimate & budget breakdown from Singapore */
  campaignBudget?: {
    totalEstimatedSgd: number;
    regattaCostsLabel: string;
    clinicLabel?: string;
    flightsLabel?: string;
    lodgingLabel?: string;
    notes?: string;
  } | null;
  /** Whether the regatta has published results in SailorPath DB */
  hasResults?: boolean | null;
  importedEntryCount?: number;
}

/** Default series class for SG Gold/Silver boards */
export const DEFAULT_SERIES_BOAT_CLASS = "Optimist";

/**
 * Minimum completed races for a regatta to count toward national ranking series.
 * Under SSF / national ranking policy, an event needs at least 3 completed races
 * to be considered a ranking regatta (fewer races = abandoned/shortened = non-ranking).
 * (Note: NoR Section 12.1 requires 1 race to constitute a series for regatta prizes,
 * but ranking requires >= 3 completed races).
 */
export const MIN_RACES_FOR_RANKING = 3;

/**
 * Whether a regatta counts toward series ranking:
 * - Explicit countsForRanking === false → no
 * - raceCount set below MIN_RACES_FOR_RANKING (3) → no (non-ranking)
 * - raceCount null/unknown or >= 3 → yes (unless countsForRanking is explicitly false)
 */
export function regattaCountsForRanking(r: {
  countsForRanking?: boolean | null;
  raceCount?: number | null;
}): boolean {
  if (r.countsForRanking === false) return false;
  const n = r.raceCount;
  if (n != null && Number.isFinite(Number(n)) && Number(n) < MIN_RACES_FOR_RANKING) {
    return false;
  }
  return true;
}

/**
 * Normalize boat class for comparison.
 * Empty / null → Optimist (legacy rows).
 */
export function normalizeSeriesBoatClass(
  boatClass: string | null | undefined
): string {
  const s = String(boatClass || "")
    .trim()
    .toLowerCase()
    .replace(/\s+/g, " ");
  if (!s || s === "optimist") return "optimist";
  return s;
}

/**
 * Whether a regatta belongs to a series boat class (default Optimist).
 * ILCA 4 / other classes never count on Optimist Gold/Silver boards.
 */
export function regattaMatchesSeriesClass(
  regatta: Pick<RegattaRecord, "boatClass">,
  seriesBoatClass: string = DEFAULT_SERIES_BOAT_CLASS
): boolean {
  const want = normalizeSeriesBoatClass(seriesBoatClass);
  const got = normalizeSeriesBoatClass(regatta.boatClass);
  return want === got;
}

export interface RegattaResultRecord {
  sailorId: string;
  regattaId: string;
  rank: number;
  /** May be fractional (e.g. 14.5); optional when only rank/points apply */
  nettScore?: number | null;
  /** Gross total before discards, if provided */
  totalScore?: number | null;
  /** Stored DNS / non-start — score still uses rank (editable) */
  isDns?: boolean | null;
  /**
   * Missed ranking regatta due to SSF overseas commitment;
   * points usually = standing before the trip (editable).
   */
  isOverseasCommitment?: boolean | null;
  /** Official organiser-published scores, separate from private race notes. */
  raceResults?: OfficialRaceResultInput[];
}

export interface Period {
  year: number;
  half: "Jan-Jun" | "Jul-Dec";
}

export type RegattaScoreSlot = {
  regattaId: string;
  regattaName: string;
  score: number;
  isDNS: boolean;
  isOverseasCommitment?: boolean;
  /** Score borrowed from previous half-year while current period has &lt; 5 events */
  isCarryForward?: boolean;
  periodLabel?: string;
  /** ISO date of the scoring regatta (for profile trend / charts) */
  regattaDate?: string | null;
  /** Finishing place (ILCA profile strip: show rank + points) */
  finishPlace?: number | null;
};

export interface RankedSailor extends SailorRecord {
  fleet: "Gold" | "Silver";
  regattaScores: RegattaScoreSlot[];
  bestThreeScores: number[];
  overallScore: number;
  /** Nat squad for the ranking period being viewed */
  periodSquadStatus?: string | null;
  /** Nat squad for the following half (e.g. Jan 2027 while viewing Jul–Dec 2026) */
  nextPeriodSquadStatus?: string | null;
}

/** Drop next-half / live projection so public ranking payloads cannot leak it. */
export function stripProjectedNextSquadStatus(
  ranked: RankedSailor[]
): RankedSailor[] {
  return ranked.map((s) =>
    s.nextPeriodSquadStatus == null
      ? s
      : { ...s, nextPeriodSquadStatus: null }
  );
}

/**
 * Finish percentile band (quintiles / 20% splits).
 * Rank 1 in a fleet of 40 → 2.5% → Top 20%.
 */
export function getPercentileBadge(rank: number, totalFleetSize: number): {
  label: string;
  className: string;
} {
  if (totalFleetSize <= 0)
    return { label: "N/A", className: "bg-gray-500 text-white" };
  const pct = (rank / totalFleetSize) * 100;
  if (pct <= 20) {
    return {
      label: "Top 20%",
      className: "bg-emerald-100 text-emerald-800 border border-emerald-300",
    };
  }
  if (pct <= 40) {
    return {
      label: "Top 40%",
      className: "bg-amber-100 text-amber-800 border border-amber-300",
    };
  }
  if (pct <= 60) {
    return {
      label: "Top 60%",
      className: "bg-[var(--sp-sailcloth)] text-[var(--sp-charcoal)] border border-[var(--sp-cool-veil)]",
    };
  }
  if (pct <= 80) {
    return {
      label: "Top 80%",
      className: "bg-[var(--sp-sailcloth)] text-[var(--sp-charcoal)] border border-[var(--sp-cool-veil)]",
    };
  }
  return {
    label: "Bottom 20%",
    className: "bg-[var(--sp-racing-mist)] text-[var(--sp-charcoal)] border border-[var(--sp-racing-deep)]/30",
  };
}

export function periodLabel(period: Period): string {
  return period.half === "Jan-Jun"
    ? `Jan – Jun ${period.year}`
    : `Jul – Dec ${period.year}`;
}

export function previousPeriod(period: Period): Period {
  if (period.half === "Jul-Dec") {
    return { year: period.year, half: "Jan-Jun" };
  }
  return { year: period.year - 1, half: "Jul-Dec" };
}

/** Following half-year (e.g. Jul–Dec 2026 → Jan–Jun 2027). */
export function nextPeriod(period: Period): Period {
  if (period.half === "Jan-Jun") {
    return { year: period.year, half: "Jul-Dec" };
  }
  return { year: period.year + 1, half: "Jan-Jun" };
}

/** Nat squad is fixed for a whole half-year (Jan–Jun or Jul–Dec). */
export function natSquadFieldForPeriod(
  period: Period
): keyof SailorRecord | null {
  if (period.year === 2025 && period.half === "Jan-Jun") return "natSquadStatusJan25";
  if (period.year === 2025 && period.half === "Jul-Dec") return "natSquadStatusJul25";
  if (period.year === 2026 && period.half === "Jan-Jun") return "natSquadStatusJan26";
  if (period.year === 2026 && period.half === "Jul-Dec") return "natSquadStatusJul26";
  if (period.year === 2027 && period.half === "Jan-Jun") return "natSquadStatusJan27";
  if (period.year === 2027 && period.half === "Jul-Dec") return "natSquadStatusJul27";
  return null;
}

export function squadStatusForPeriod(
  sailor: SailorRecord,
  period: Period,
  opts?: { fallbackNational?: boolean }
): string | null {
  const field = natSquadFieldForPeriod(period);
  if (field) {
    const v = sailor[field];
    if (v != null && String(v).trim()) return String(v).trim();
    // Known slot but empty — do not invent next-half status from national
    if (opts?.fallbackNational === false) return null;
  }
  // Fallback for current / unmapped periods (legacy nationalSquadStatus)
  if (opts?.fallbackNational !== false && sailor.nationalSquadStatus) {
    return String(sailor.nationalSquadStatus);
  }
  return null;
}

/** Ordered historical nat squad slots for profile / admin display */
export const NAT_SQUAD_HISTORY: {
  key: keyof SailorRecord;
  period: Period;
  label: string;
}[] = [
  { key: "natSquadStatusJan25", period: { year: 2025, half: "Jan-Jun" }, label: "Jan – Jun 2025" },
  { key: "natSquadStatusJul25", period: { year: 2025, half: "Jul-Dec" }, label: "Jul – Dec 2025" },
  { key: "natSquadStatusJan26", period: { year: 2026, half: "Jan-Jun" }, label: "Jan – Jun 2026" },
  { key: "natSquadStatusJul26", period: { year: 2026, half: "Jul-Dec" }, label: "Jul – Dec 2026" },
  { key: "natSquadStatusJan27", period: { year: 2027, half: "Jan-Jun" }, label: "Jan – Jun 2027" },
  { key: "natSquadStatusJul27", period: { year: 2027, half: "Jul-Dec" }, label: "Jul – Dec 2027" },
];

export function periodBounds(period: Period): { start: string; end: string } {
  if (period.half === "Jan-Jun") {
    return { start: `${period.year}-01-01`, end: `${period.year}-06-30` };
  }
  return { start: `${period.year}-07-01`, end: `${period.year}-12-31` };
}

/**
 * Whether a regatta division belongs on a Gold or Silver series board.
 * "Both" is a single sheet sailed by both fleets, so it counts on each board.
 * Open / Fleet are single-class sheets and stay off the Optimist boards.
 * Missing division stays Gold, matching historical imports.
 */
export function divisionCountsOnFleet(
  division: string | null | undefined,
  fleet: "Gold" | "Silver"
): boolean {
  const div = (division || "Gold").trim();
  if (div === "Open" || div === "Fleet") return false;
  if (fleet === "Gold") return div === "Gold" || div === "Both";
  return div === "Silver" || div === "Both";
}

/** Up to 5 ranking events for a fleet in a half-year (oldest → newest = R1…R5). */
export function rankingRegattasInPeriod(
  fleet: "Gold" | "Silver",
  period: Period,
  allRegattas: RegattaRecord[],
  /** Series class — default Optimist so ILCA 4 etc. never pollute Optimist boards */
  seriesBoatClass: string = DEFAULT_SERIES_BOAT_CLASS
): RegattaRecord[] {
  const { start, end } = periodBounds(period);

  return allRegattas
    .filter((r) => {
      // Personal / overseas logbook events or regattas with < 3 races never count for series ranking
      if (!regattaCountsForRanking(r)) return false;
      // Separate series by boat class (Optimist vs ILCA 4, etc.)
      if (!regattaMatchesSeriesClass(r, seriesBoatClass)) return false;
      // YYYY-MM-DD string compare = calendar date in SG (no TZ shift)
      const t = String(r.date || "").slice(0, 10);
      if (!/^\d{4}-\d{2}-\d{2}$/.test(t)) return false;
      if (t < start || t > end) return false;
      return divisionCountsOnFleet(r.division, fleet);
    })
    .sort((a, b) =>
      String(b.date || "").slice(0, 10).localeCompare(String(a.date || "").slice(0, 10))
    )
    .slice(0, 5)
    .reverse();
}

/**
 * Scoring window for a fleet/period:
 * - Prefer up to 5 events in the period
 * - If fewer than 5, pad with the most recent events from the previous period
 *   (e.g. 1 current + last 4 of prior half = Best 3 of 5 window)
 */
export function scoringRegattasForFleet(
  fleet: "Gold" | "Silver",
  period: Period,
  allRegattas: RegattaRecord[],
  seriesBoatClass: string = DEFAULT_SERIES_BOAT_CLASS
): { regatta: RegattaRecord; isCarryForward: boolean; periodLabel: string }[] {
  const current = rankingRegattasInPeriod(
    fleet,
    period,
    allRegattas,
    seriesBoatClass
  );
  const need = Math.max(0, 5 - current.length);
  let carry: RegattaRecord[] = [];
  if (need > 0) {
    const prev = previousPeriod(period);
    const prevEvents = rankingRegattasInPeriod(
      fleet,
      prev,
      allRegattas,
      seriesBoatClass
    );
    // Most recent N from previous period
    carry = prevEvents.slice(-need);
  }

  const curLabel = periodLabel(period);
  const prevLabel = periodLabel(previousPeriod(period));

  return [
    ...carry.map((regatta) => ({
      regatta,
      isCarryForward: true as const,
      periodLabel: prevLabel,
    })),
    ...current.map((regatta) => ({
      regatta,
      isCarryForward: false as const,
      periodLabel: curLabel,
    })),
  ];
}

/**
 * Period ranking membership.
 *
 * 1) Explicit Guest → never ranked
 * 2) Drop date: out of Gold/Silver for any half where drop ≤ period end
 * 3) In SG Fleet (or auto SGP Optimist) + goldEntryDate ≤ period end → Gold
 * 4) Else series-eligible → Silver
 *
 * SGP Optimist auto-include: Singapore nationals with Optimist ranking history
 * are series members even without a Series fleet tag / entry stamp, unless
 * marked Guest. Empty entry dates → Silver once they have optimist history by
 * period end (`hasOptimistHistoryByPeriodEnd`).
 *
 * `currentFleet` stores Guest | Series only (legacy Gold/Silver = Series).
 */
export function resolveSailorFleet(
  sailor: SailorRecord,
  period: Period,
  opts?: {
    /** True if sailor has Optimist ranking results on/before period end */
    hasOptimistHistoryByPeriodEnd?: boolean;
  }
): { active: boolean; fleet: "Gold" | "Silver" } | null {
  if (isExplicitGuest(sailor)) {
    return null;
  }

  const sgpAuto =
    isSgpNationality(sailor.nationality) &&
    Boolean(opts?.hasOptimistHistoryByPeriodEnd);

  // Guest / Series membership — shared with admin, search, DNS
  if (!isInSgSeries(sailor) && !sgpAuto) {
    return null;
  }

  // Need entry dates OR SGP auto optimist history (Silver without stamp)
  if (!sailor.goldEntryDate && !sailor.silverEntryDate && !sgpAuto) {
    return null;
  }

  // Period bounds as YYYY-MM-DD (Singapore calendar; compare as strings)
  const pStartStr =
    period.half === "Jan-Jun"
      ? `${period.year}-01-01`
      : `${period.year}-07-01`;
  const pEndStr =
    period.half === "Jan-Jun"
      ? `${period.year}-06-30`
      : `${period.year}-12-31`;

  const goldYmd = toYmd(sailor.goldEntryDate);
  const silverYmd = toYmd(sailor.silverEntryDate);
  const dropYmd = toYmd(sailor.dropDate);

  // Ensure the sailor entered the fleet by the end of this period
  const entries = [goldYmd, silverYmd].filter((d): d is string => Boolean(d));
  if (entries.length > 0) {
    const earliestEntry = entries.sort()[0];
    if (earliestEntry > pEndStr) {
      return null;
    }
  } else if (sgpAuto) {
    // No stamp: history flag already means they raced by period end
  }

  // Drop: exclusive from the drop date onward (inclusive of drop day)
  if (dropYmd) {
    if (dropYmd < pStartStr) return null;
    if (dropYmd <= pEndStr) return null;
  }

  // Gold from gold entry date until drop; otherwise Silver while In SG Fleet
  const isGold = Boolean(goldYmd) && goldYmd! <= pEndStr;

  return {
    active: true,
    fleet: isGold ? "Gold" : "Silver",
  };
}

/** Sailor ids with Optimist ranking results on/before period end. */
export function optimistHistoryByPeriodEnd(
  period: Period,
  regattas: RegattaRecord[],
  results: RegattaResultRecord[],
  seriesBoatClass: string = DEFAULT_SERIES_BOAT_CLASS
): Set<string> {
  const pEndStr = periodBounds(period).end;
  const ids = new Set<string>();
  const regById = new Map(regattas.map((r) => [r.id, r]));
  for (const res of results) {
    const r = regById.get(res.regattaId);
    if (!r) continue;
    if (r.countsForRanking === false) continue;
    if (!regattaMatchesSeriesClass(r, seriesBoatClass)) continue;
    const d = toYmd(r.date);
    if (!d || d > pEndStr) continue;
    ids.add(res.sailorId);
  }
  return ids;
}

/**
 * Silver national-board activity window for `period`:
 * previous half ∪ current half.
 *
 * Rule: miss every ranking start in half N → dropped from the board in half N+1.
 * Equivalently, to appear in period P a sailor needs ≥1 non-DNS Optimist ranking
 * start in P−1 or in P (so new sailors who start racing in P still appear).
 * DNS / overseas-commitment rows do not count as starts. A sailor with an actual
 * Gold-fleet start by period end is not eligible for the Silver board.
 */
export function optimistSailorsEligibleForSilverPeriod(
  period: Period,
  regattas: RegattaRecord[],
  results: RegattaResultRecord[],
  seriesBoatClass: string = DEFAULT_SERIES_BOAT_CLASS
): Set<string> {
  const prev = previousPeriod(period);
  const start = periodBounds(prev).start;
  const end = periodBounds(period).end;
  const ids = new Set<string>();
  const regById = new Map(regattas.map((r) => [r.id, r]));

  // Gold division starts indicate Gold-fleet participation even when a sailor's
  // goldEntryDate is missing or stale. Do not let those results qualify them for
  // the Silver board (DNS and overseas rows are not actual starts).
  const goldFleetSailorIds = new Set<string>();
  for (const res of results) {
    if (Boolean(res.isDns) || Boolean(res.isOverseasCommitment)) continue;
    const r = regById.get(res.regattaId);
    if (!r || r.countsForRanking === false) continue;
    if (!regattaMatchesSeriesClass(r, seriesBoatClass)) continue;
    if (String(r.division || "Gold").trim().toLowerCase() !== "gold") continue;
    const d = toYmd(r.date);
    if (!d || d > end) continue;
    goldFleetSailorIds.add(res.sailorId);
  }

  for (const res of results) {
    if (Boolean(res.isDns)) continue;
    if (Boolean(res.isOverseasCommitment)) continue;
    if (goldFleetSailorIds.has(res.sailorId)) continue;
    const r = regById.get(res.regattaId);
    if (!r) continue;
    if (!regattaCountsForRanking(r)) continue;
    if (!regattaMatchesSeriesClass(r, seriesBoatClass)) continue;
    const d = toYmd(r.date);
    if (!d || d < start || d > end) continue;
    ids.add(res.sailorId);
  }
  return ids;
}

/**
 * Per-regatta sheet stats after results are uploaded.
 * - registered = every result row on the sheet (including DNS/DNC / overseas)
 * - started = raced rows: not plain DNS. Overseas-commitment rows are NOT
 *   counted as "started" for Group 1 DNS points (they keep stored rank for
 *   scoring); Gold fleet eligibility counts overseas separately.
 * - maxRank = worst/lowest place on the sheet (every place, incl. DNS/DNC)
 */
export type OptimistSheetStats = {
  registered: number;
  started: number;
  maxRank: number;
};

/**
 * Whether a result row counts as a raced start for Group 1 DNS math
 * (started + 1). Plain DNS does not; overseas is not a race start for this
 * count (overseas keeps its stored rank for national points).
 */
export function isOptimistRacedStart(
  res: Pick<RegattaResultRecord, "isDns" | "isOverseasCommitment">
): boolean {
  if (Boolean(res.isOverseasCommitment)) return false;
  if (Boolean(res.isDns)) return false;
  return true;
}

/** @deprecated alias — use isOptimistRacedStart */
export function isOptimistRealStart(
  res: Pick<RegattaResultRecord, "isDns" | "isOverseasCommitment">
): boolean {
  return isOptimistRacedStart(res);
}

/**
 * Sheet stats by regatta id. Empty sheets are omitted (no invented scores).
 */
export function optimistSheetStatsByRegattaId(
  results: RegattaResultRecord[]
): Map<string, OptimistSheetStats> {
  const m = new Map<string, OptimistSheetStats>();
  for (const r of results) {
    let s = m.get(r.regattaId);
    if (!s) {
      s = { registered: 0, started: 0, maxRank: 0 };
      m.set(r.regattaId, s);
    }
    s.registered += 1;
    if (isOptimistRacedStart(r)) s.started += 1;
    if (Number.isFinite(r.rank) && r.rank > s.maxRank) s.maxRank = r.rank;
  }
  return m;
}

/**
 * Group 1 — registered, did not start (on sheet with DNS):
 * national score = starters + 1.
 */
export function optimistRegisteredNoShowScore(
  started: number | null | undefined
): number | null {
  if (started == null || !Number.isFinite(started) || started < 0) return null;
  return started + 1;
}

/**
 * Group 2 — never registered (not on the sheet):
 * national score = lowest (worst/max) sheet place + 1.
 * Returns null when the sheet is empty (no auto-score yet).
 */
export function optimistUnregisteredScore(
  maxSheetRank: number | null | undefined
): number | null {
  if (maxSheetRank == null || !Number.isFinite(maxSheetRank) || maxSheetRank < 1) {
    return null;
  }
  return maxSheetRank + 1;
}

/** Max finishing place on an uploaded sheet (incl. official DNS/DNC). */
export function maxSheetRankByRegattaId(
  results: RegattaResultRecord[]
): Map<string, number> {
  const m = new Map<string, number>();
  for (const r of results) {
    if (!Number.isFinite(r.rank)) continue;
    const prev = m.get(r.regattaId);
    if (prev == null || r.rank > prev) m.set(r.regattaId, r.rank);
  }
  return m;
}

/** Alias: Group 2 points = max sheet place + 1. */
export function optimistTier2Score(
  maxSheetRank: number | null | undefined
): number | null {
  return optimistUnregisteredScore(maxSheetRank);
}

function scoreForResult(
  sailorId: string,
  regatta: RegattaRecord,
  results: RegattaResultRecord[] | Map<string, RegattaResultRecord>,
  sheetStatsByRegattaId: Map<string, OptimistSheetStats>
): Pick<
  RegattaScoreSlot,
  "score" | "isDNS" | "isOverseasCommitment"
> | null {
  const result =
    results instanceof Map
      ? results.get(`${sailorId}:${regatta.id}`)
      : results.find(
          (res) => res.sailorId === sailorId && res.regattaId === regatta.id
        );
  const stats = sheetStatsByRegattaId.get(regatta.id);

  if (result) {
    // Overseas commitment still overrides DNS display/scoring (use stored rank).
    if (Boolean(result.isOverseasCommitment)) {
      return {
        score: result.rank,
        isDNS: false,
        isOverseasCommitment: true,
      };
    }
    // Group 1: on sheet, registered no-show → started + 1 (all tied).
    if (Boolean(result.isDns)) {
      if (!stats || stats.registered < 1) return null;
      const score = optimistRegisteredNoShowScore(stats.started);
      if (score == null) return null;
      return {
        score,
        isDNS: true,
        isOverseasCommitment: false,
      };
    }
    // Finished: use sheet rank.
    return {
      score: result.rank,
      isDNS: false,
      isOverseasCommitment: false,
    };
  }

  // Group 2: never registered (not on sheet) → max(sheet place) + 1.
  // Empty sheet → no auto-score (caller should skip this regatta).
  if (!stats || stats.registered < 1 || stats.maxRank < 1) return null;
  const unreg = optimistUnregisteredScore(stats.maxRank);
  if (unreg == null) return null;
  return {
    score: unreg,
    isDNS: true,
    isOverseasCommitment: false,
  };
}

/** Best 3 (lowest) of available scores; pad with 9999 if fewer than 3. */
export function bestThreeOf(scores: number[]): {
  bestThreeScores: number[];
  overallScore: number;
} {
  const sorted = [...scores]
    .filter((n) => Number.isFinite(n))
    .sort((a, b) => a - b);
  const bestThreeScores = sorted.slice(0, 3);
  while (bestThreeScores.length < 3) {
    bestThreeScores.push(9999);
  }
  const overallScore = bestThreeScores.reduce((sum, s) => sum + s, 0);
  return { bestThreeScores, overallScore };
}

function sortedFiniteRegattaScores(
  s: Pick<RankedSailor, "regattaScores">,
  scoreFilter?: (rs: RegattaScoreSlot) => boolean
): number[] {
  return (s.regattaScores || [])
    .filter((rs) => (scoreFilter ? scoreFilter(rs) : true))
    .map((rs) => rs.score)
    .filter((n) => Number.isFinite(n))
    .sort((x, y) => x - y);
}

/**
 * Score-only compare (no name). 0 means Best 3 and every individual
 * regatta score match, so display ranks should be shared.
 */
function compareRankingScores(
  a: Pick<RankedSailor, "overallScore" | "regattaScores">,
  b: Pick<RankedSailor, "overallScore" | "regattaScores">,
  scoreFilter?: (rs: RegattaScoreSlot) => boolean
): number {
  if (a.overallScore !== b.overallScore) {
    return a.overallScore - b.overallScore;
  }

  const sortedA = sortedFiniteRegattaScores(a, scoreFilter);
  const sortedB = sortedFiniteRegattaScores(b, scoreFilter);
  const n = Math.max(sortedA.length, sortedB.length);
  for (let i = 0; i < n; i++) {
    const scoreA = sortedA[i] ?? 9999;
    const scoreB = sortedB[i] ?? 9999;
    if (scoreA !== scoreB) return scoreA - scoreB;
  }
  return 0;
}

/**
 * Sort order for the ranking board:
 * 1) Lower Best 3 of 5 (overallScore) wins
 * 2) If tied, compare all regatta ranks ascending (best first):
 *    e.g. A: 1,3,5,7,18 vs B: 2,2,5,6,9 — both Best3 = 9, A ranks higher
 *    because 1 beats 2; if still tied continue 3 vs 2, etc.
 * 3) Alphabetical name (display order only — does not split a shared rank)
 */
export function compareRankedSailors(
  a: Pick<RankedSailor, "overallScore" | "regattaScores" | "name">,
  b: Pick<RankedSailor, "overallScore" | "regattaScores" | "name">,
  scoreFilter?: (rs: RegattaScoreSlot) => boolean
): number {
  const byScore = compareRankingScores(a, b, scoreFilter);
  if (byScore !== 0) return byScore;
  return a.name.toLowerCase().localeCompare(b.name.toLowerCase());
}

/**
 * Display rank for a list already sorted by compareRankedSailors.
 *
 * Two sailors share a rank when their scores are indistinguishable:
 * same overallScore AND the same multiset of individual regatta scores.
 * The name tiebreaker is used only for stable display ordering — it does
 * NOT split a rank. So Charles, Lucas Lim, and Lucas Cao (identical scores,
 * different names) are all rank 98, while Fong Luke Tin (same Best 3 but a
 * better discarded event, e.g. 83 vs 84) is rank 97.
 *
 * Competition numbering: after a 3-way tie at 98 the next distinct score is 101.
 */
export function sharedOverallRanks(
  rows: Pick<RankedSailor, "overallScore" | "regattaScores">[],
  scoreFilter?: (rs: RegattaScoreSlot) => boolean
): number[] {
  const ranks: number[] = [];
  for (let i = 0; i < rows.length; i++) {
    if (i > 0 && compareRankingScores(rows[i], rows[i - 1], scoreFilter) === 0) {
      ranks.push(ranks[i - 1]);
    } else {
      ranks.push(i + 1);
    }
  }
  return ranks;
}

/** Shared board rank for one sailor, matching the public Gold/Silver table. */
export function overallRankOnBoard(
  ranked: Pick<RankedSailor, "id" | "overallScore" | "regattaScores">[],
  sailorId: string
): number | null {
  const idx = ranked.findIndex((x) => x.id === sailorId);
  if (idx < 0) return null;
  return sharedOverallRanks(ranked)[idx] ?? null;
}

/**
 * Recompute ranking board after excluding some regatta IDs (client “what-if”).
 * Order is re-sorted by new overall score + regatta-rank tie-breakers.
 */
type RankedWithTiebreak = RankedSailor & {
  _tiebreakScores?: RegattaScoreSlot[];
};

export function reRankWithExcluded(
  ranked: RankedSailor[],
  excludedRegattaIds: Set<string>
): RankedSailor[] {
  const next: RankedWithTiebreak[] = ranked.map((s) => {
    const kept = (s.regattaScores || []).filter(
      (rs) => !excludedRegattaIds.has(rs.regattaId)
    );
    const { bestThreeScores, overallScore } = bestThreeOf(
      kept.map((rs) => rs.score)
    );
    // Keep full regattaScores for display; only overallScore uses exclusions
    return { ...s, bestThreeScores, overallScore, _tiebreakScores: kept };
  });

  next.sort((a, b) =>
    compareRankedSailors(
      {
        overallScore: a.overallScore,
        name: a.name,
        regattaScores: a._tiebreakScores || a.regattaScores,
      },
      {
        overallScore: b.overallScore,
        name: b.name,
        regattaScores: b._tiebreakScores || b.regattaScores,
      }
    )
  );

  return next.map((item) => {
    delete item._tiebreakScores;
    return item as RankedSailor;
  });
}

// Core Ranking Engine
export function calculateRankings(
  period: Period,
  sailors: SailorRecord[],
  regattas: RegattaRecord[],
  results: RegattaResultRecord[],
  /** Default Optimist — ILCA 4 results never enter Optimist series scores */
  seriesBoatClass: string = DEFAULT_SERIES_BOAT_CLASS
): RankedSailor[] {
  // SGP Optimist auto-include: history by period end (no Series stamp required)
  const optimistHist = optimistHistoryByPeriodEnd(
    period,
    regattas,
    results,
    seriesBoatClass
  );

  // Resolve active sailors for the period and partition them
  const activeSailors: (SailorRecord & { fleet: "Gold" | "Silver" })[] = [];
  for (const s of sailors) {
    const res = resolveSailorFleet(s, period, {
      hasOptimistHistoryByPeriodEnd: optimistHist.has(s.id),
    });
    if (res && res.active) {
      activeSailors.push({ ...s, fleet: res.fleet });
    }
  }

  // Precompute scoring windows per fleet (carry-forward shared within fleet)
  const goldSlots = scoringRegattasForFleet(
    "Gold",
    period,
    regattas,
    seriesBoatClass
  );
  const silverSlots = scoringRegattasForFleet(
    "Silver",
    period,
    regattas,
    seriesBoatClass
  );

  // Pre-index results by "sailorId:regattaId" for O(1) score lookup
  const resultsMap = new Map<string, RegattaResultRecord>();
  for (const res of results) {
    resultsMap.set(`${res.sailorId}:${res.regattaId}`, res);
  }

  // Sheet registered/started counts for Optimist Group 1 / Group 2 DNS scoring.
  // Regattas with no uploaded results are excluded from the Best 3 window.
  const sheetStatsByRegattaId = optimistSheetStatsByRegattaId(results);

  const rankedSailors: RankedSailor[] = activeSailors.map((sailor) => {
    const slots = (sailor.fleet === "Gold" ? goldSlots : silverSlots).filter(
      (slot) =>
        sheetStatsByRegattaId.has(slot.regatta.id) ||
        Boolean(slot.regatta.isUpcomingPlaceholder)
    );

    const regattaScores: RegattaScoreSlot[] = slots.flatMap((slot) => {
      if (!sheetStatsByRegattaId.has(slot.regatta.id)) {
        return [
          {
            regattaId: slot.regatta.id,
            regattaName: slot.regatta.name,
            score: null as unknown as number,
            isDNS: false,
            isOverseasCommitment: false,
            isCarryForward: false,
            periodLabel: slot.periodLabel,
            regattaDate: slot.regatta.date
              ? String(slot.regatta.date).slice(0, 10)
              : null,
          },
        ];
      }
      const scored = scoreForResult(
        sailor.id,
        slot.regatta,
        resultsMap,
        sheetStatsByRegattaId
      );
      if (!scored) return [];
      return [
        {
          regattaId: slot.regatta.id,
          regattaName: slot.regatta.name,
          score: scored.score,
          isDNS: scored.isDNS,
          isOverseasCommitment: scored.isOverseasCommitment,
          isCarryForward: slot.isCarryForward,
          periodLabel: slot.periodLabel,
          regattaDate: slot.regatta.date
            ? String(slot.regatta.date).slice(0, 10)
            : null,
        },
      ];
    });

    const { bestThreeScores, overallScore } = bestThreeOf(
      regattaScores.map((rs) => rs.score)
    );

    return {
      ...sailor,
      regattaScores,
      bestThreeScores,
      overallScore,
      periodSquadStatus: squadStatusForPeriod(sailor, period, {
        fallbackNational: period.year < 2027,
      }),
      nextPeriodSquadStatus: squadStatusForPeriod(
        sailor,
        nextPeriod(period),
        { fallbackNational: false }
      ),
    };
  });

  /**
   * Silver only: must have started ≥1 Optimist ranking regatta in the
   * previous half or the current half. Missing an entire half drops you
   * from the *next* period’s national Silver board. Gold is untouched
   * (fixed ~100-sailor list).
   */
  const silverActiveIds = optimistSailorsEligibleForSilverPeriod(
    period,
    regattas,
    results,
    seriesBoatClass
  );
  const rankedFiltered = rankedSailors.filter(
    (s) => s.fleet === "Gold" || silverActiveIds.has(s.id)
  );

  // Best 3 of 5, then best-to-worst regatta ranks, then name
  rankedFiltered.sort((a, b) => compareRankedSailors(a, b));

  return rankedFiltered;
}

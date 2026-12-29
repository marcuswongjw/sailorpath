import {
  type WingfoilRegatta,
  normalizeSailorName,
} from "./wingfoil";

/**
 * Official discard table per Singapore Sailing Federation / WAS NoR Clause 12.5.2:
 * Discards applied based on total series races completed.
 */
export function getNoRDiscardsCount(racesCompleted: number): number {
  if (racesCompleted <= 4) return 0;
  if (racesCompleted <= 8) return 1;
  if (racesCompleted <= 12) return 2;
  if (racesCompleted <= 16) return 3;
  if (racesCompleted <= 20) return 4;
  if (racesCompleted <= 25) return 5;
  if (racesCompleted <= 30) return 6;
  if (racesCompleted <= 38) return 7;
  if (racesCompleted <= 46) return 8;
  if (racesCompleted <= 54) return 9;
  if (racesCompleted <= 62) return 10;
  if (racesCompleted <= 70) return 11;
  return 12; // 71 - 72 races
}

export type SeriesRaceDetail = {
  globalRaceIndex: number;
  roundId: string;
  roundShortName: string;
  raceInRound: number;
  score: number;
  isDiscarded: boolean;
  code?: string;
};

export type SeriesSailorResult = {
  rank: number;
  name: string;
  sailNumber: string;
  gender: "M" | "F";
  ageCategory: string;
  schoolName?: string;
  club?: string;
  races: SeriesRaceDetail[];
  grossScore: number;
  nettScore: number;
  roundsAttended: string[];
};

export type RoundSummary = {
  id: string;
  name: string;
  shortName: string;
  dates: string;
  raceCount: number;
  attendeeCount: number;
  status: "Completed" | "Upcoming";
};

export type SeriesDivisionId =
  | "open"
  | "women"
  | "u16"
  | "u19"
  | "masters"
  | "grand_masters";

export type SeriesDivisionConfig = {
  id: SeriesDivisionId;
  name: string;
  shortLabel: string;
  subTitle?: string;
};

/**
 * Official Wing Foil classes / divisions:
 * Open, Women, U16, U19, Masters, Grand Masters.
 */
export const OFFICIAL_WINGFOIL_DIVISIONS: SeriesDivisionConfig[] = [
  {
    id: "open",
    name: "Wing Foil Open division",
    shortLabel: "Open",
    subTitle: "Open to all competitors",
  },
  {
    id: "women",
    name: "Wing Foil Women division",
    shortLabel: "Women",
    subTitle: "Female competitors",
  },
  {
    id: "u16",
    name: "Wing Foil U16 division",
    shortLabel: "U16",
    subTitle: "Under 16 competitors",
  },
  {
    id: "u19",
    name: "Wing Foil U19 division",
    shortLabel: "U19",
    subTitle: "Under 19 competitors",
  },
  {
    id: "masters",
    name: "Wing Foil Masters division",
    shortLabel: "Masters",
    subTitle: "Masters (40+)",
  },
  {
    id: "grand_masters",
    name: "Wing Foil Grand Masters division",
    shortLabel: "Grand Masters",
    subTitle: "Grand Masters (50+)",
  },
];

export type SeriesDivisionStanding = {
  division: SeriesDivisionConfig;
  isConstituted: boolean;
  competitorCount: number;
  champion?: SeriesSailorResult;
  competitors: SeriesSailorResult[];
};

export type WingfoilSeriesResult = {
  seriesName: string;
  rounds: RoundSummary[];
  totalRacesCompleted: number;
  discardsApplied: number;
  competitors: SeriesSailorResult[];
  divisions: SeriesDivisionStanding[];
  divisionChampions: {
    open?: SeriesSailorResult;
    u16?: SeriesSailorResult;
    u19?: SeriesSailorResult;
    masters?: SeriesSailorResult;
    grandMasters?: SeriesSailorResult;
    women?: SeriesSailorResult;
    youthU19?: SeriesSailorResult;
    youthU16?: SeriesSailorResult;
  };
};

/**
 * Checks if a sailor is eligible for a specific division.
 * Follows NoR 4.1 & 5.2 eligibility rules.
 */
export function isSailorInDivision(
  sailor: { gender?: string; ageCategory?: string; name?: string; division?: string },
  divisionId: SeriesDivisionId
): boolean {
  if (divisionId === "open") return true;

  const rawCat = (sailor.ageCategory || sailor.division || "").toLowerCase().trim();

  const isGrandMaster =
    rawCat.includes("grand master") ||
    rawCat.includes("grandmaster") ||
    rawCat.includes("grand masters") ||
    rawCat.includes("grand masters4");

  const isMaster =
    rawCat.includes("master") || isGrandMaster;

  const isU16 =
    rawCat.includes("u16") ||
    rawCat.includes("16&u") ||
    rawCat.includes("16 & u") ||
    rawCat.includes("under 16") ||
    rawCat.includes("u161");

  const isU19 =
    isU16 || // Anyone under 16 is also eligible for under 19
    rawCat.includes("u19") ||
    rawCat.includes("19&u") ||
    rawCat.includes("19 & u") ||
    rawCat.includes("under 19") ||
    rawCat.includes("u192");

  switch (divisionId) {
    case "women": {
      const g = (sailor.gender || "").toUpperCase().trim();
      return (
        g === "F" ||
        g === "FEMALE" ||
        rawCat.includes("women") ||
        rawCat.includes("female")
      );
    }
    case "u16":
      return isU16;
    case "u19":
      return isU19;
    case "masters":
      return isMaster;
    case "grand_masters":
      return isGrandMaster;
    default:
      return true;
  }
}

/**
 * Explicit series membership definitions.
 * Each series defines its year, name, and explicitly linked round regatta IDs in order.
 */
export type WingfoilSeriesMembership = {
  key: WingfoilSeriesKey;
  year: number;
  name: string;
  shortName: string;
  description: string;
  season: string;
  websiteUrl: string;
  noticeBoardUrl: string;
  rounds: {
    roundId: string;
    roundNumber: number;
    roundLabel: string;
    contributesToScoring: boolean;
  }[];
};

export const WINGFOIL_SERIES_DEFINITIONS: Record<WingfoilSeriesKey, WingfoilSeriesMembership> = {
  "ne-monsoon": {
    key: "ne-monsoon",
    year: 2026,
    name: "2026 Northeast Monsoon Grand Prix Series",
    shortName: "NE Monsoon GP (GP1 - GP3)",
    description: "",
    season: "Jan – Mar 2026",
    websiteUrl: "https://www.sailing.org.sg",
    noticeBoardUrl: "https://www.racingrulesofsailing.org",
    rounds: [
      {
        roundId: "ne-monsoon-series-gp1-2026",
        roundNumber: 1,
        roundLabel: "GP1",
        contributesToScoring: true,
      },
      {
        roundId: "ne-monsoon-series-gp2-2026",
        roundNumber: 2,
        roundLabel: "GP2",
        contributesToScoring: true,
      },
      {
        roundId: "ne-monsoon-series-gp3-2026",
        roundNumber: 3,
        roundLabel: "GP3",
        contributesToScoring: true,
      },
    ],
  },
  "sw-monsoon": {
    key: "sw-monsoon",
    year: 2026,
    name: "2026 SW Monsoon Grand Prix Series",
    shortName: "SW Monsoon GP (GP1 - GP3)",
    description: "",
    season: "Jul – Oct 2026",
    websiteUrl: "https://www.sailing.org.sg/events/357398",
    noticeBoardUrl: "https://www.racingrulesofsailing.org/documents/14698/event",
    rounds: [
      {
        roundId: "sw-monsoon-series-gp1-2026",
        roundNumber: 1,
        roundLabel: "GP1",
        contributesToScoring: true,
      },
      {
        roundId: "sw-monsoon-series-gp2-2026",
        roundNumber: 2,
        roundLabel: "GP2",
        contributesToScoring: true,
      },
      {
        roundId: "sw-monsoon-series-gp3-2026",
        roundNumber: 3,
        roundLabel: "GP3",
        contributesToScoring: true,
      },
    ],
  },
};

/**
 * Filter strictly for 2026 Northeast Monsoon Grand Prix Series events (GP1, GP2, GP3).
 * Explicitly rejects 2025 rounds, Southwest Monsoon, and non-series regattas.
 */
export function isNEMonsoonSeriesRegatta(regatta: WingfoilRegatta): boolean {
  if (!regatta) return false;
  const neDef = WINGFOIL_SERIES_DEFINITIONS["ne-monsoon"];
  if (neDef.rounds.some((r) => r.roundId === regatta.id)) return true;

  // Fallback for dynamically passed test fixtures or legacy IDs
  const id = (regatta.id || "").toLowerCase();
  const name = (regatta.name || "").toLowerCase();
  const shortName = (regatta.shortName || "").toLowerCase();
  const seriesName = (regatta.seriesName || "").toLowerCase();

  // Explicitly reject 2025 events and SW events
  if (
    id.includes("2025") ||
    name.includes("2025") ||
    shortName.includes("2025") ||
    regatta.dates?.includes("2025")
  ) {
    return false;
  }

  if (
    id.includes("sw-") ||
    shortName.includes("sw ") ||
    name.includes("southwest") ||
    seriesName.includes("southwest")
  ) {
    return false;
  }

  const isNE =
    seriesName.includes("northeast") ||
    seriesName.includes("ne monsoon") ||
    name.includes("northeast") ||
    name.includes("ne monsoon") ||
    shortName.includes("ne monsoon") ||
    id.startsWith("ne-monsoon");

  if (!isNE) return false;

  const isGP123 =
    /\b(gp\s*[123]|round\s*[123]|gp[123]|prix\s*[123])\b/i.test(name) ||
    /\b(gp\s*[123]|gp[123])\b/i.test(shortName) ||
    /gp[123]/i.test(id);

  return isGP123;
}

/**
 * Filter strictly for 2026 Southwest Monsoon Grand Prix Series events (GP1, GP2, GP3).
 * Explicitly rejects Northeast Monsoon and non-series regattas.
 */
export function isSWMonsoonSeriesRegatta(regatta: WingfoilRegatta): boolean {
  if (!regatta) return false;
  const swDef = WINGFOIL_SERIES_DEFINITIONS["sw-monsoon"];
  if (swDef.rounds.some((r) => r.roundId === regatta.id)) return true;

  // Fallback for dynamically passed test fixtures or legacy IDs
  const id = (regatta.id || "").toLowerCase();
  const name = (regatta.name || "").toLowerCase();
  const shortName = (regatta.shortName || "").toLowerCase();
  const seriesName = (regatta.seriesName || "").toLowerCase();

  // Explicitly reject 2025 events and NE events
  if (
    id.includes("2025") ||
    name.includes("2025") ||
    shortName.includes("2025") ||
    regatta.dates?.includes("2025")
  ) {
    return false;
  }

  if (
    id.includes("ne-") ||
    shortName.includes("ne ") ||
    name.includes("northeast") ||
    seriesName.includes("northeast")
  ) {
    return false;
  }

  const isSW =
    seriesName.includes("southwest") ||
    seriesName.includes("sw monsoon") ||
    name.includes("southwest") ||
    name.includes("sw monsoon") ||
    shortName.includes("sw monsoon") ||
    id.startsWith("sw-monsoon");

  if (!isSW) return false;

  const isGP123 =
    /\b(gp\s*[123]|round\s*[123]|gp[123]|series\s*[123]|prix\s*[123])\b/i.test(name) ||
    /\b(gp\s*[123]|gp[123])\b/i.test(shortName) ||
    /gp[123]/i.test(id);

  return isGP123;
}

export type WingfoilSeriesKey = "ne-monsoon" | "sw-monsoon";

export const WINGFOIL_SERIES_OPTIONS = Object.values(WINGFOIL_SERIES_DEFINITIONS)
  .map((def) => ({
    key: def.key,
    name: def.name,
    shortName: def.shortName,
    description: def.description,
    season: def.season,
    websiteUrl: def.websiteUrl,
    noticeBoardUrl: def.noticeBoardUrl,
  }))
  .sort((a, b) => (a.key === "sw-monsoon" ? -1 : b.key === "sw-monsoon" ? 1 : 0));

export function latestWingfoilSeriesKey(
  allRegattas: WingfoilRegatta[]
): WingfoilSeriesKey {
  const sw = calculateWingfoilSeries(allRegattas, "sw-monsoon");
  if (sw.totalRacesCompleted > 0) return "sw-monsoon";
  return "ne-monsoon";
}

/**
 * Calculate overall series results across all Grand Prix rounds per official NoR 12.
 */
export function calculateWingfoilSeries(
  allRegattas: WingfoilRegatta[],
  seriesKey: WingfoilSeriesKey = "ne-monsoon"
): WingfoilSeriesResult {
  const seriesDef = WINGFOIL_SERIES_DEFINITIONS[seriesKey];
  const seriesName = seriesDef
    ? seriesDef.name
    : seriesKey === "sw-monsoon"
    ? "2026 SW Monsoon Grand Prix Series"
    : "2026 Northeast Monsoon Grand Prix Series";

  // 1. Identify and order the Grand Prix rounds via explicit membership if defined
  let seriesRounds: WingfoilRegatta[] = [];

  if (seriesDef) {
    const regattasById = new Map<string, WingfoilRegatta>();
    for (const r of allRegattas) {
      if (r && r.id) regattasById.set(r.id, r);
    }

    const explicitRounds: WingfoilRegatta[] = [];
    for (const roundConfig of seriesDef.rounds) {
      if (!roundConfig.contributesToScoring) continue;
      const matched = regattasById.get(roundConfig.roundId);
      if (matched) {
        explicitRounds.push(matched);
      }
    }

    if (explicitRounds.length > 0) {
      seriesRounds = explicitRounds;
    }
  }

  // Fallback for custom or fixture arrays passed in tests
  if (seriesRounds.length === 0) {
    const filterFn = seriesKey === "sw-monsoon" ? isSWMonsoonSeriesRegatta : isNEMonsoonSeriesRegatta;
    seriesRounds = allRegattas
      .filter(filterFn)
      .sort((a, b) => {
        const getNum = (str: string) => {
          const m =
            str.match(/gp\s*(\d)/i) ||
            str.match(/round\s*(\d)/i) ||
            str.match(/series\s*(\d)/i);
          return m ? parseInt(m[1], 10) : 99;
        };
        return getNum(a.id || a.shortName) - getNum(b.id || b.shortName);
      });
  }

  const roundsSummary: RoundSummary[] = [];
  let totalRacesCompleted = 0;

  // Analyze each round
  for (const round of seriesRounds) {
    const results = round.results || [];
    const attendeeCount = results.length;
    let roundRaceCount = 0;
    if (results.length > 0) {
      roundRaceCount = results.reduce(
        (max, r) => Math.max(max, r.races?.length || 0),
        0
      );
    }
    totalRacesCompleted += roundRaceCount;
    roundsSummary.push({
      id: round.id,
      name: round.name,
      shortName: round.shortName,
      dates: round.dates,
      raceCount: roundRaceCount,
      attendeeCount,
      status: round.status,
    });
  }

  const discardsCount = getNoRDiscardsCount(totalRacesCompleted);

  // 2. Aggregate all unique competitors across all rounds
  type CompetitorRecord = {
    normalizedName: string;
    canonicalName: string;
    sailNumber: string;
    gender: "M" | "F";
    ageCategory: string;
    schoolName?: string;
    club?: string;
    roundsAttended: Set<string>;
    // Map of roundId -> map of raceIndex -> score info
    roundScores: Map<
      string,
      Map<number, { score: number; code?: string }>
    >;
  };

  const competitorsMap = new Map<string, CompetitorRecord>();

  for (const round of seriesRounds) {
    const results = round.results || [];
    for (const sailor of results) {
      const key = normalizeSailorName(sailor.name);
      if (!key) continue;

      let rec = competitorsMap.get(key);
      if (!rec) {
        rec = {
          normalizedName: key,
          canonicalName: sailor.name,
          sailNumber: sailor.sailNumber || "",
          gender: sailor.gender || "M",
          ageCategory: sailor.ageCategory || "Open",
          schoolName: sailor.schoolName,
          club: sailor.club,
          roundsAttended: new Set<string>(),
          roundScores: new Map(),
        };
        competitorsMap.set(key, rec);
      }

      rec.roundsAttended.add(round.id);
      if (!rec.sailNumber && sailor.sailNumber) {
        rec.sailNumber = sailor.sailNumber;
      }
      if (!rec.club && sailor.club) {
        rec.club = sailor.club;
      }
      if (!rec.schoolName && sailor.schoolName) {
        rec.schoolName = sailor.schoolName;
      }

      // Record this round's race scores
      const raceMap = new Map<number, { score: number; code?: string }>();
      (sailor.races || []).forEach((r, idx) => {
        raceMap.set(idx, { score: r.score, code: r.code });
      });
      rec.roundScores.set(round.id, raceMap);
    }
  }

  // 3. For each competitor, assemble the series race array per NoR Clause 12.3:
  // - Sailed race: actual score
  // - Did not attend round (NoR 12.3.2): attendeeCount + 2 (code: "DNC")
  const competitorRows: SeriesSailorResult[] = [];

  for (const rec of competitorsMap.values()) {
    const seriesRaces: SeriesRaceDetail[] = [];
    let globalRaceCounter = 0;

    for (const round of seriesRounds) {
      const roundSummary = roundsSummary.find((s) => s.id === round.id);
      const raceCount = roundSummary?.raceCount || 0;
      if (raceCount === 0) continue;

      const attendeeCount = roundSummary?.attendeeCount || 20;
      // NoR 12.3.2: Competitors who do not attend a Series shall score two more than the number of competitors attending that Series
      const dncScore = attendeeCount + 2;

      const attendedThisRound = rec.roundsAttended.has(round.id);
      const raceMap = rec.roundScores.get(round.id);

      for (let rIdx = 0; rIdx < raceCount; rIdx++) {
        const raceInRound = rIdx + 1;
        let score = dncScore;
        let code: string | undefined = "DNC";

        if (attendedThisRound && raceMap?.has(rIdx)) {
          const entry = raceMap.get(rIdx)!;
          score = entry.score;
          code = entry.code;
        }

        seriesRaces.push({
          globalRaceIndex: globalRaceCounter++,
          roundId: round.id,
          roundShortName: round.shortName,
          raceInRound,
          score,
          isDiscarded: false,
          code,
        });
      }
    }

    // Apply discards: sort race indices by score descending, discard top N
    if (discardsCount > 0 && seriesRaces.length > 0) {
      const indexedScores = seriesRaces.map((r, i) => ({ idx: i, score: r.score }));
      indexedScores.sort((a, b) => b.score - a.score);
      const discardIndices = new Set(
        indexedScores.slice(0, discardsCount).map((item) => item.idx)
      );
      seriesRaces.forEach((r, i) => {
        if (discardIndices.has(i)) {
          r.isDiscarded = true;
        }
      });
    }

    const grossScore = seriesRaces.reduce((sum, r) => sum + r.score, 0);
    const nettScore = seriesRaces.reduce(
      (sum, r) => sum + (r.isDiscarded ? 0 : r.score),
      0
    );

    competitorRows.push({
      rank: 0,
      name: rec.canonicalName,
      sailNumber: rec.sailNumber,
      gender: rec.gender,
      ageCategory: rec.ageCategory,
      schoolName: rec.schoolName,
      club: rec.club,
      races: seriesRaces,
      grossScore,
      nettScore,
      roundsAttended: Array.from(rec.roundsAttended),
    });
  }

  // 4. Sort competitors by nett score ascending with RRS A8 tie-breakers
  competitorRows.sort((a, b) => {
    if (a.nettScore !== b.nettScore) {
      return a.nettScore - b.nettScore;
    }

    // RRS A8.1: Most 1st places, then 2nds, etc.
    const getFinishCounts = (races: SeriesRaceDetail[]) => {
      const counts: Record<number, number> = {};
      for (const r of races) {
        counts[r.score] = (counts[r.score] || 0) + 1;
      }
      return counts;
    };

    const countsA = getFinishCounts(a.races);
    const countsB = getFinishCounts(b.races);

    for (let place = 1; place <= 50; place++) {
      const diff = (countsB[place] || 0) - (countsA[place] || 0);
      if (diff !== 0) return diff;
    }

    // RRS A8.2: Finish in the last completed race
    const lastA = a.races[a.races.length - 1]?.score || 999;
    const lastB = b.races[b.races.length - 1]?.score || 999;
    return lastA - lastB;
  });

  // Assign ranks
  competitorRows.forEach((r, idx) => {
    r.rank = idx + 1;
  });

  // 5. Evaluate all 10 official classes / divisions per NoR Clause 4.1 & 4.2
  // NoR 4.2: A minimum of 3 competitors is required to constitute a class and/or division.
  const MIN_COMPETITORS_TO_CONSTITUTE = 3;

  const divisionStandings: SeriesDivisionStanding[] = OFFICIAL_WINGFOIL_DIVISIONS.map(
    (div) => {
      const divisionCompetitors = competitorRows.filter((c) =>
        isSailorInDivision(c, div.id)
      );
      const isConstituted = divisionCompetitors.length >= MIN_COMPETITORS_TO_CONSTITUTE;
      const champion = isConstituted ? divisionCompetitors[0] : undefined;

      return {
        division: div,
        isConstituted,
        competitorCount: divisionCompetitors.length,
        champion,
        competitors: divisionCompetitors,
      };
    }
  );

  const getDivChamp = (id: SeriesDivisionId) =>
    divisionStandings.find((d) => d.division.id === id && d.isConstituted)?.champion;

  return {
    seriesName,
    rounds: roundsSummary,
    totalRacesCompleted,
    discardsApplied: discardsCount,
    competitors: competitorRows,
    divisions: divisionStandings,
    divisionChampions: {
      open: getDivChamp("open"),
      women: getDivChamp("women"),
      u16: getDivChamp("u16"),
      u19: getDivChamp("u19"),
      masters: getDivChamp("masters"),
      grandMasters: getDivChamp("grand_masters"),
      youthU16: getDivChamp("u16"),
      youthU19: getDivChamp("u19"),
    },
  };
}

import { unstable_cache } from "next/cache";
import {
  CACHE_TAG_FLEET_RANKINGS,
  CACHE_TAG_PUBLIC_REGATTAS,
  PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
} from "@/lib/cacheTags";
import {
  computeCombinedSelectionScores,
  getSelectionDataStatus,
  type CombinedSelectionRow,
  type MatchedSelectionEvent,
  type SelectionDataStatus,
  type SelectionEventDef,
} from "@/lib/optimistEventSelection";
import { sailingClassKeyOf } from "@/lib/classRegistry";
import {
  getResultsForRegatta,
  listRegattas,
  listSailorsFull,
} from "@/lib/queries";
import { DbUnavailableError, ensureCoreSchema } from "@/db";
import type { RegattaRecord, RegattaResultRecord, SailorRecord } from "@/lib/ranking";

export type Ilca2027SeriesId = "langkawi" | "spring" | "eastern";

export type Ilca2027SeriesDef = {
  id: Ilca2027SeriesId;
  shortLabel: string;
  title: string;
  events: SelectionEventDef[];
};

const SAFYC_ILCA_2027: SelectionEventDef = {
  id: "ilca-safyc-2027",
  label: "23rd SAFYC Regatta 2027",
  dateFrom: "2027-01-30",
  dateTo: "2027-01-31",
  nameIncludes: ["safyc", "23rd safyc"],
};

const CSC_ILCA_2027: SelectionEventDef = {
  id: "ilca-csc-2027",
  label: "7th CSC ILCA Open 2027",
  dateFrom: "2027-02-13",
  dateTo: "2027-02-14",
  nameIncludes: ["csc ilca", "7th csc"],
};

const PULAU_UJONG_2027: SelectionEventDef = {
  id: "ilca-pulau-ujong-2027",
  label: "Pulau Ujong Regatta 2027",
  dateFrom: "2027-02-20",
  dateTo: "2027-02-21",
  nameIncludes: ["pulau ujong"],
};

const SYSC_2027: SelectionEventDef = {
  id: "ilca-sysc-2027",
  label: "Singapore Youth Sailing Championships 2027",
  dateFrom: "2027-03-13",
  dateTo: "2027-03-15",
  nameIncludes: ["singapore youth sailing", "sysc"],
};

const PESTA_2027: SelectionEventDef = {
  id: "ilca-pesta-2027",
  label: "Pesta Sukan Regatta 2027",
  dateFrom: "2027-08-01",
  dateTo: "2027-08-31",
  nameIncludes: ["pesta sukan"],
};

const SNSC_2027: SelectionEventDef = {
  id: "ilca-snsc-2027",
  label: "Singapore National Sailing Championships 2027",
  dateFrom: "2027-09-01",
  dateTo: "2027-09-30",
  nameIncludes: ["national sailing championship", "singapore national", "snsc"],
};

export const ILCA4_2027_SERIES: readonly Ilca2027SeriesDef[] = [
  {
    id: "langkawi",
    shortLabel: "Langkawi 2027",
    title: "23rd Langkawi International Regatta Series (SAFYC + CSC ILCA Open)",
    events: [SAFYC_ILCA_2027, CSC_ILCA_2027],
  },
  {
    id: "spring",
    shortLabel: "China Camp / Youth Worlds Part A",
    title: "China Training Camp & Youth Worlds Part A Series (CSC + Pulau Ujong + SYSC)",
    events: [CSC_ILCA_2027, PULAU_UJONG_2027, SYSC_2027],
  },
  {
    id: "eastern",
    shortLabel: "Eastern Seaboard 2027",
    title: "Eastern Seaboard Regatta 2027 Series (Pesta Sukan + SNSC)",
    events: [PESTA_2027, SNSC_2027],
  },
];

export const ILCA6_2027_SERIES: readonly Ilca2027SeriesDef[] = [
  {
    id: "langkawi",
    shortLabel: "Langkawi 2027",
    title: "23rd Langkawi International Regatta Series (SAFYC + CSC ILCA Open)",
    events: [SAFYC_ILCA_2027, CSC_ILCA_2027],
  },
  {
    id: "spring",
    shortLabel: "Kieler Woche 2027",
    title: "Kieler Woche 2027 Series (CSC + Pulau Ujong + SYSC)",
    events: [CSC_ILCA_2027, PULAU_UJONG_2027, SYSC_2027],
  },
  {
    id: "eastern",
    shortLabel: "Eastern Seaboard 2027",
    title: "Eastern Seaboard Regatta 2027 Series (Pesta Sukan + SNSC)",
    events: [PESTA_2027, SNSC_2027],
  },
];

export type Ilca2027SeriesPayload = {
  id: Ilca2027SeriesId;
  shortLabel: string;
  title: string;
  matched: MatchedSelectionEvent[];
  selectionStatus: SelectionDataStatus;
  combinedScores: CombinedSelectionRow[];
};

export type Ilca2027SelectionPayload = {
  boatClass: "ILCA 4" | "ILCA 6";
  series: Ilca2027SeriesPayload[];
};

export function matchIlcaSelectionEvents(
  regattas: RegattaRecord[],
  boatClass: "ILCA 4" | "ILCA 6",
  defs: SelectionEventDef[]
): MatchedSelectionEvent[] {
  const targetKey = boatClass === "ILCA 4" ? "ilca4" : "ilca6";
  const classRegattas = regattas.filter(
    (r) =>
      sailingClassKeyOf(r.boatClass) === targetKey &&
      (r.importedEntryCount ?? r.totalFleetSize) > 0
  );

  return defs.map((def) => {
    const targetYear = def.dateFrom.slice(0, 4);
    const match =
      classRegattas.find((r) => {
        const d = String(r.date || "").slice(0, 10);
        if (!d.startsWith(targetYear)) return false;
        const name = String(r.name || "").toLowerCase();
        return def.nameIncludes.some((token) => name.includes(token));
      }) ?? null;
    return { def, regatta: match, matched: Boolean(match) };
  });
}

function emptyPayload(boatClass: "ILCA 4" | "ILCA 6"): Ilca2027SelectionPayload {
  const defs = boatClass === "ILCA 4" ? ILCA4_2027_SERIES : ILCA6_2027_SERIES;
  return {
    boatClass,
    series: defs.map((s) => ({
      id: s.id,
      shortLabel: s.shortLabel,
      title: s.title,
      matched: s.events.map((def) => ({ def, regatta: null, matched: false })),
      selectionStatus: {
        usableRaceCount: 0,
        discardCount: 0,
        complete: false,
        warnings: [],
      },
      combinedScores: [],
    })),
  };
}

export async function computeIlca2027SelectionData(
  boatClass: "ILCA 4" | "ILCA 6"
): Promise<Ilca2027SelectionPayload> {
  const defs = boatClass === "ILCA 4" ? ILCA4_2027_SERIES : ILCA6_2027_SERIES;
  try {
    if (typeof ensureCoreSchema === "function") {
      await ensureCoreSchema();
    }
    const allRegattas = await listRegattas();
    const matchedBySeries = defs.map((s) => ({
      def: s,
      matched: matchIlcaSelectionEvents(allRegattas, boatClass, s.events),
    }));

    const matchedIds = [
      ...new Set(
        matchedBySeries
          .flatMap((s) => s.matched)
          .map((m) => m.regatta?.id)
          .filter((id): id is string => Boolean(id))
      ),
    ];

    let allResults: RegattaResultRecord[] = [];
    let sailors: SailorRecord[] = [];
    if (matchedIds.length > 0) {
      const [resultGroups, rawSailors] = await Promise.all([
        Promise.all(matchedIds.map((id) => getResultsForRegatta(id))),
        listSailorsFull(),
      ]);
      allResults = resultGroups.flat().map((r) => ({
        sailorId: r.sailorId,
        regattaId: r.regattaId,
        rank: r.rank,
        nettScore: r.nettScore,
        totalScore: r.totalScore,
        isDns: Boolean(r.isDns),
        isOverseasCommitment: Boolean(r.isOverseasCommitment),
        raceResults: r.raceResults?.map((race) => ({
          raceNumber: race.raceNumber,
          score: race.score,
          scoringCode: race.scoringCode,
          discarded: race.discarded,
          rawValue: race.rawValue,
        })),
      }));
      sailors = rawSailors.map((s) => ({
        id: s.id,
        name: s.name,
        handle: s.handle,
        sailNumber: s.sailNumber,
        sailNumberIlca4: s.sailNumberIlca4,
        club: s.club,
        school: s.school,
        nationality: s.nationality,
        avatarUrl: s.avatarUrl,
        goldEntryDate: s.goldEntryDate ? String(s.goldEntryDate).slice(0, 10) : null,
        silverEntryDate: s.silverEntryDate ? String(s.silverEntryDate).slice(0, 10) : null,
        dropDate: s.dropDate ? String(s.dropDate).slice(0, 10) : null,
        currentFleet: s.currentFleet,
        dob: s.dob ? String(s.dob).slice(0, 10) : null,
        gender: s.gender,
        nationalSquadStatus: s.nationalSquadStatus,
        natSquadStatusJan25: s.natSquadStatusJan25,
        natSquadStatusJul25: s.natSquadStatusJul25,
        natSquadStatusJan26: s.natSquadStatusJan26,
        natSquadStatusJul26: s.natSquadStatusJul26,
        natSquadStatusJan27: s.natSquadStatusJan27,
        natSquadStatusJul27: s.natSquadStatusJul27,
      }));
    }

    return {
      boatClass,
      series: matchedBySeries.map(({ def, matched }) => ({
        id: def.id,
        shortLabel: def.shortLabel,
        title: def.title,
        matched,
        selectionStatus: getSelectionDataStatus(matched, allResults),
        combinedScores:
          matchedIds.length > 0
            ? computeCombinedSelectionScores(matched, sailors, allResults)
            : [],
      })),
    };
  } catch (error) {
    if (error instanceof DbUnavailableError) {
      return emptyPayload(boatClass);
    }
    return emptyPayload(boatClass);
  }
}

const cachedIlca42027 = unstable_cache(
  () => computeIlca2027SelectionData("ILCA 4"),
  ["ilca4-selection-2027"],
  {
    tags: [CACHE_TAG_FLEET_RANKINGS, CACHE_TAG_PUBLIC_REGATTAS],
    revalidate: PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
  }
);

const cachedIlca62027 = unstable_cache(
  () => computeIlca2027SelectionData("ILCA 6"),
  ["ilca6-selection-2027"],
  {
    tags: [CACHE_TAG_FLEET_RANKINGS, CACHE_TAG_PUBLIC_REGATTAS],
    revalidate: PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
  }
);

export async function getCachedIlca2027SelectionData(
  boatClass: "ILCA 4" | "ILCA 6"
): Promise<Ilca2027SelectionPayload> {
  return boatClass === "ILCA 4" ? cachedIlca42027() : cachedIlca62027();
}

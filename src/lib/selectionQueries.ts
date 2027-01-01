import { unstable_cache } from "next/cache";
import {
  CACHE_TAG_FLEET_RANKINGS,
  CACHE_TAG_PUBLIC_REGATTAS,
  PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
} from "@/lib/cacheTags";
import {
  ASIAN_OCEANIA_2026,
  OPTIMIST_2027_BODRUM_EVENTS,
  OPTIMIST_2027_MAJOR_EVENTS,
  PERTH_CAMP_2026,
  computeCombinedSelectionScores,
  getSelectionDataStatus,
  matchSelectionEvents,
  selectAsianOceaniaTeam,
  selectBodrumCamp2027,
  selectEuropeans2027,
  selectKosmos2027,
  selectPerthCamp,
  selectWorldsPartA2027,
  type CampaignDef,
  type CombinedSelectionRow,
  type MatchedSelectionEvent,
  type PerthPick,
  type QuotaPick2027,
  type SelectionDataStatus,
} from "@/lib/optimistEventSelection";
import {
  listRegattas,
  listSailorsFull,
  getResultsForRegatta,
} from "@/lib/queries";
import { DbUnavailableError, ensureCoreSchema } from "@/db";
import type { RegattaResultRecord, SailorRecord } from "@/lib/ranking";

export type OptimistSelection2027Payload = {
  bodrum: {
    matched: MatchedSelectionEvent[];
    selectionStatus: SelectionDataStatus;
    combinedScores: CombinedSelectionRow[];
    selected: QuotaPick2027[];
  };
  majors: {
    matched: MatchedSelectionEvent[];
    selectionStatus: SelectionDataStatus;
    combinedScores: CombinedSelectionRow[];
    worldsPartA: QuotaPick2027[];
    europeans: QuotaPick2027[];
    kosmos: QuotaPick2027[];
  };
};

export type OptimistSelectionPayload = {
  matched: MatchedSelectionEvent[];
  selectionStatus: SelectionDataStatus;
  combinedScores: CombinedSelectionRow[];
  asianTeam: {
    selected: (CombinedSelectionRow & { teamRank: number })[];
    reserves: CombinedSelectionRow[];
    reason: string;
  };
  perthCamp: {
    picks: PerthPick[];
    notes: string[];
  };
  campaigns: {
    asianOceania: CampaignDef;
    perthCamp: CampaignDef;
  };
  season2027?: OptimistSelection2027Payload;
};

export async function computeOptimistSelectionData(): Promise<OptimistSelectionPayload> {
  try {
    if (typeof ensureCoreSchema === "function") {
      await ensureCoreSchema();
    }
    const allRegattas = await listRegattas();
    const matched = matchSelectionEvents(allRegattas, ASIAN_OCEANIA_2026.events);
    const matchedBodrum2027 = matchSelectionEvents(allRegattas, OPTIMIST_2027_BODRUM_EVENTS);
    const matchedMajors2027 = matchSelectionEvents(allRegattas, OPTIMIST_2027_MAJOR_EVENTS);

    const matchedRegattaIds = [
      ...new Set(
        [...matched, ...matchedBodrum2027, ...matchedMajors2027]
          .map((m) => m.regatta?.id)
          .filter((id): id is string => Boolean(id))
      ),
    ];

    let allResults: RegattaResultRecord[] = [];
    if (matchedRegattaIds.length > 0) {
      const resultGroups = await Promise.all(
        matchedRegattaIds.map((regattaId) => getResultsForRegatta(regattaId))
      );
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
    }

    const rawSailors = await listSailorsFull();
    const sailors: SailorRecord[] = rawSailors.map((s) => ({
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

    const selectionStatus = getSelectionDataStatus(matched, allResults);
    const combinedScores = computeCombinedSelectionScores(
      matched,
      sailors,
      allResults
    );
    const asianTeam = selectAsianOceaniaTeam(combinedScores);
    const perthCamp = selectPerthCamp(combinedScores);

    const bodrumStatus2027 = getSelectionDataStatus(matchedBodrum2027, allResults);
    const bodrumScores2027 = computeCombinedSelectionScores(
      matchedBodrum2027,
      sailors,
      allResults
    );
    const majorsStatus2027 = getSelectionDataStatus(matchedMajors2027, allResults);
    const majorsScores2027 = computeCombinedSelectionScores(
      matchedMajors2027,
      sailors,
      allResults
    );
    const worldsPartA2027 = selectWorldsPartA2027(majorsScores2027);
    const europeans2027 = selectEuropeans2027(
      majorsScores2027,
      new Set(worldsPartA2027.map((p) => p.sailorId))
    );
    const kosmos2027 = selectKosmos2027(majorsScores2027, europeans2027);

    return {
      matched,
      selectionStatus,
      combinedScores,
      asianTeam,
      perthCamp,
      campaigns: {
        asianOceania: ASIAN_OCEANIA_2026,
        perthCamp: PERTH_CAMP_2026,
      },
      season2027: {
        bodrum: {
          matched: matchedBodrum2027,
          selectionStatus: bodrumStatus2027,
          combinedScores: bodrumScores2027,
          selected: selectBodrumCamp2027(bodrumScores2027),
        },
        majors: {
          matched: matchedMajors2027,
          selectionStatus: majorsStatus2027,
          combinedScores: majorsScores2027,
          worldsPartA: worldsPartA2027,
          europeans: europeans2027,
          kosmos: kosmos2027,
        },
      },
    };
  } catch (error) {
    if (error instanceof DbUnavailableError) {
      return {
        matched: ASIAN_OCEANIA_2026.events.map((def) => ({
          def,
          regatta: null,
          matched: false,
        })),
        selectionStatus: {
          usableRaceCount: 0,
          discardCount: 0,
          complete: false,
          warnings: ["Database is currently unavailable."],
        },
        combinedScores: [],
        asianTeam: {
          selected: [],
          reserves: [],
          reason: "Database unavailable.",
        },
        perthCamp: { picks: [], notes: ["Database unavailable."] },
        campaigns: {
          asianOceania: ASIAN_OCEANIA_2026,
          perthCamp: PERTH_CAMP_2026,
        },
      };
    }
    throw error;
  }
}

const cachedOptimistSelectionData = unstable_cache(
  computeOptimistSelectionData,
  ["optimist-selection-2027-kosmos"],
  {
    tags: [CACHE_TAG_FLEET_RANKINGS, CACHE_TAG_PUBLIC_REGATTAS],
    revalidate: PUBLIC_EXPENSIVE_DATA_REVALIDATE_SECONDS,
  }
);

export async function getCachedOptimistSelectionData(): Promise<OptimistSelectionPayload> {
  return cachedOptimistSelectionData();
}

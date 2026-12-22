import { unstable_cache } from "next/cache";
import { and, eq, inArray, sql } from "drizzle-orm";
import { db } from "@/db";
import {
  regattaEvents,
  regattaRaceResults,
  regattaResults,
  regattas,
  sailors,
} from "@/db/schema";
import {
  CACHE_TAG_PUBLIC_REGATTAS,
  PUBLIC_DATA_REVALIDATE_SECONDS,
} from "@/lib/cacheTags";
import {
  X15_INDEX_BETA_NOTICE,
  X15_RANKING_LADDERS,
  calculateX15EventScore,
  calculateX15EventStrength,
  computeX15RiderIndex,
  normalizeX15Ladder,
  reindexDivisionStarters,
  unifyGoldSilverFleets,
  type X15EventCategory,
  type X15LadderKey,
  type X15RiderEventResult,
} from "@/lib/x15Ranking";

export interface X15IndexSourceSheet {
  regattaId: string;
  regattaSlug: string;
  regattaName: string;
  eventId: string;
  eventSlug: string;
  eventName: string;
  eventEndDate: string;
  division: string;
  raceCount: number;
  entries: Array<{
    sailorId: string;
    name: string;
    handle: string;
    nationality: string;
    gender: string | null;
    officialRank: number;
    races: Array<{ score: number; code: string | null }>;
  }>;
}

export interface X15IndexEventSummary {
  eventSlug: string;
  eventName: string;
  eventEndDate: string;
  ladder: X15LadderKey;
  divisionLabel: string;
  category: X15EventCategory;
  validStarters: number;
  nationsCount: number;
  eventStrength: number;
  tierFloor: number;
  fleetDepthBonus: number;
  nationsBonus: number;
  fieldQualityBonus: number;
}

export interface X15IndexLeaderboardRow {
  rank: number;
  sailorId: string;
  name: string;
  handle: string;
  nationality: string;
  gender: string | null;
  indexScore: number;
  eventsCounted: number;
  isSingleEventDiscounted: boolean;
  hasProvisionalResults: boolean;
  tags: string[];
  countedEvents: Array<{
    eventSlug: string;
    eventName: string;
    eventEndDate: string;
    reindexedPlace: number;
    validStarters: number;
    fleet?: "Gold" | "Silver";
    eventStrength: number;
    rawScore: number;
    recencyWeight: number;
    slotWeight: number;
    contribution: number;
  }>;
}

export interface X15PerformanceIndexSnapshot {
  asOfDate: string;
  totalEvents: number;
  totalSheets: number;
  betaNotice: string;
  events: X15IndexEventSummary[];
  ladders: Record<X15LadderKey, X15IndexLeaderboardRow[]>;
}

export function classifyX15EventCategory(
  eventSlug: string,
  eventName: string,
  division: string,
): X15EventCategory {
  const token = `${eventSlug} ${eventName}`.toLowerCase();
  const divToken = division.toLowerCase();
  if (token.includes("clinic") || token.includes("exhibition") || token.includes("demo")) {
    return "non-scoring";
  }
  if (token.includes("youth-world") || token.includes("youth world")) {
    return "youth-world-championship";
  }
  if (token.includes("world-championship") || token.includes("worlds")) {
    if (
      divToken.includes("u19") ||
      divToken.includes("u17") ||
      divToken.includes("u15") ||
      divToken.includes("u13") ||
      divToken.includes("youth") ||
      divToken.includes("junior")
    ) {
      return "youth-world-championship";
    }
    return "world-championship";
  }
  if (
    token.includes("asian-cup") ||
    token.includes("asian-championship") ||
    token.includes("european-championship") ||
    token.includes("continental") ||
    token.includes("north-american") ||
    token.includes("south-american")
  ) {
    return "continental-championship";
  }
  if (token.includes("national")) {
    return "national-championship";
  }
  return "class-circuit-open";
}

function isGoldFleetDivision(division: string): boolean {
  return /\bgold\b/i.test(division);
}

function isSilverFleetDivision(division: string): boolean {
  return /\bsilver\b/i.test(division);
}

function deriveEntryTags(ladder: X15LadderKey, division: string, gender: string | null): string[] {
  const tags: string[] = [];
  const d = division.toLowerCase();
  if (ladder === "women" && (d.includes("u19") || d.includes("youth"))) {
    tags.push("U19");
  }
  if (ladder === "youth") {
    if (d === "u17" || (d.includes("u17") && !d.includes("u19"))) {
      tags.push("U17");
    }
    if (gender === "F") {
      tags.push("Female");
    }
  }
  if (ladder === "junior") {
    if (d.includes("u13") && !d.includes("u15")) {
      tags.push("U13");
    }
    if (gender === "F") {
      tags.push("Female");
    }
  }
  return tags;
}

/**
 * Pure, deterministic builder for the live X-15 Performance Index snapshot.
 * Processes scoring divisions chronologically so earlier events seed Field Quality
 * bonuses for later events on each ladder.
 */
export function buildX15PerformanceIndexSnapshot(
  sheets: readonly X15IndexSourceSheet[],
  asOfDate: string,
): X15PerformanceIndexSnapshot {
  type ScoringGroup = {
    key: string;
    eventId: string;
    eventSlug: string;
    eventName: string;
    eventEndDate: string;
    ladder: X15LadderKey;
    divisionLabel: string;
    category: X15EventCategory;
    raceCount: number;
    goldSheets: X15IndexSourceSheet[];
    silverSheets: X15IndexSourceSheet[];
    standardSheets: X15IndexSourceSheet[];
  };

  const groups = new Map<string, ScoringGroup>();

  for (const sheet of sheets) {
    const ladder = normalizeX15Ladder(sheet.division);
    if (!ladder) continue;
    const category = classifyX15EventCategory(sheet.eventSlug, sheet.eventName, sheet.division);
    if (category === "non-scoring") continue;

    const isSplit = isGoldFleetDivision(sheet.division) || isSilverFleetDivision(sheet.division);
    const groupKey = isSplit
      ? `${sheet.eventId}:${ladder}:gold-silver`
      : `${sheet.eventId}:${ladder}:${sheet.regattaId}`;

    let group = groups.get(groupKey);
    if (!group) {
      group = {
        key: groupKey,
        eventId: sheet.eventId,
        eventSlug: sheet.eventSlug,
        eventName: sheet.eventName,
        eventEndDate: sheet.eventEndDate,
        ladder,
        divisionLabel: isSplit
          ? sheet.division.replace(/\s*(gold|silver)\s*(fleet)?/i, "").trim() || sheet.division
          : sheet.division,
        category,
        raceCount: sheet.raceCount,
        goldSheets: [],
        silverSheets: [],
        standardSheets: [],
      };
      groups.set(groupKey, group);
    }

    if (isGoldFleetDivision(sheet.division)) {
      group.goldSheets.push(sheet);
    } else if (isSilverFleetDivision(sheet.division)) {
      group.silverSheets.push(sheet);
    } else {
      group.standardSheets.push(sheet);
    }
    group.raceCount = Math.max(group.raceCount, sheet.raceCount);
  }

  // Chronological order so earlier events seed Field Quality Bonus for later events
  const orderedGroups = [...groups.values()].sort(
    (a, b) => a.eventEndDate.localeCompare(b.eventEndDate) || a.key.localeCompare(b.key),
  );

  const riderMeta = new Map<
    string,
    { name: string; handle: string; nationality: string; gender: string | null }
  >();
  const riderTagsByLadder = new Map<string, Set<string>>();
  const riderResultsByLadder: Record<X15LadderKey, Map<string, X15RiderEventResult[]>> = {
    "senior-men": new Map(),
    women: new Map(),
    youth: new Map(),
    junior: new Map(),
  };
  const priorIndexByLadder: Record<X15LadderKey, Map<string, number>> = {
    "senior-men": new Map(),
    women: new Map(),
    youth: new Map(),
    junior: new Map(),
  };

  const eventSummaries: X15IndexEventSummary[] = [];
  const scoringEventIds = new Set<string>();
  let scoringSheetCount = 0;

  for (const group of orderedGroups) {
    const isUnifiedSplit = group.goldSheets.length > 0 || group.silverSheets.length > 0;
    const reindexedResult = isUnifiedSplit
      ? unifyGoldSilverFleets(
          group.goldSheets.flatMap((s) => s.entries),
          group.silverSheets.flatMap((s) => s.entries),
        )
      : reindexDivisionStarters(group.standardSheets.flatMap((s) => s.entries));

    const validItems = reindexedResult.reindexed.filter(
      (item) => item.isValidStarter && item.reindexedPlace !== null,
    );
    const validStarters = reindexedResult.validStartersCount;
    const nationsCount = new Set(
      validItems.map((item) => (item.record.nationality || "").trim().toUpperCase()).filter(Boolean),
    ).size;

    const priorMap = priorIndexByLadder[group.ladder];
    const attendeePriorIndexes = validItems
      .map((item) => priorMap.get(item.record.sailorId) ?? 0)
      .filter((v) => v > 0);

    const strength = calculateX15EventStrength({
      category: group.category,
      validStarters,
      nationsCount,
      completedRaces: group.raceCount,
      attendeePriorIndexes,
    });

    if (!strength.isScoring) continue;

    scoringEventIds.add(group.eventId);
    scoringSheetCount +=
      group.goldSheets.length + group.silverSheets.length + group.standardSheets.length;

    eventSummaries.push({
      eventSlug: group.eventSlug,
      eventName: group.eventName,
      eventEndDate: group.eventEndDate,
      ladder: group.ladder,
      divisionLabel: group.divisionLabel,
      category: group.category,
      validStarters,
      nationsCount,
      eventStrength: strength.eventStrength,
      tierFloor: strength.tierFloor,
      fleetDepthBonus: strength.fleetDepthBonus,
      nationsBonus: strength.nationsBonus,
      fieldQualityBonus: strength.fieldQualityBonus,
    });

    const ladderMap = riderResultsByLadder[group.ladder];

    for (const item of validItems) {
      const r = item.record;
      const place = item.reindexedPlace!;
      const rawScore = calculateX15EventScore({
        eventStrength: strength.eventStrength,
        place,
        validStarters,
      });

      riderMeta.set(r.sailorId, {
        name: r.name,
        handle: r.handle,
        nationality: r.nationality,
        gender: r.gender,
      });

      const tagKey = `${group.ladder}:${r.sailorId}`;
      const tagSet = riderTagsByLadder.get(tagKey) ?? new Set<string>();
      for (const tag of deriveEntryTags(group.ladder, group.divisionLabel, r.gender)) {
        tagSet.add(tag);
      }
      riderTagsByLadder.set(tagKey, tagSet);

      const list = ladderMap.get(r.sailorId) ?? [];
      list.push({
        eventId: group.eventId,
        eventSlug: group.eventSlug,
        eventName: group.eventName,
        ladder: group.ladder,
        eventEndDate: group.eventEndDate,
        category: group.category,
        eventStrength: strength.eventStrength,
        rawScore,
        reindexedPlace: place,
        officialPlace: r.officialRank,
        validStarters,
        fleet: item.fleet,
      });
      ladderMap.set(r.sailorId, list);
    }

    // Refresh prior index snapshot as of this event's end date for subsequent events
    for (const [sid, list] of ladderMap.entries()) {
      const summary = computeX15RiderIndex(list, group.eventEndDate, group.ladder);
      priorMap.set(sid, summary.indexScore);
    }
  }

  const ladders: Record<X15LadderKey, X15IndexLeaderboardRow[]> = {
    "senior-men": [],
    women: [],
    youth: [],
    junior: [],
  };

  for (const def of X15_RANKING_LADDERS) {
    const ladderMap = riderResultsByLadder[def.key];
    const rows: X15IndexLeaderboardRow[] = [];

    for (const [sid, list] of ladderMap.entries()) {
      const summary = computeX15RiderIndex(list, asOfDate, def.key);
      if (summary.indexScore <= 0) continue;
      const meta = riderMeta.get(sid);
      if (!meta) continue;
      const tags = [...(riderTagsByLadder.get(`${def.key}:${sid}`) ?? [])];

      rows.push({
        rank: 0,
        sailorId: sid,
        name: meta.name,
        handle: meta.handle,
        nationality: meta.nationality,
        gender: meta.gender,
        indexScore: summary.indexScore,
        eventsCounted: summary.eventsCounted,
        isSingleEventDiscounted: summary.isSingleEventDiscounted,
        hasProvisionalResults: summary.hasProvisionalResults,
        tags,
        countedEvents: summary.countedEvents.map((c) => ({
          eventSlug: c.result.eventSlug,
          eventName: c.result.eventName,
          eventEndDate: c.result.eventEndDate,
          reindexedPlace: c.result.reindexedPlace,
          validStarters: c.result.validStarters,
          fleet: c.result.fleet,
          eventStrength: c.result.eventStrength,
          rawScore: c.result.rawScore,
          recencyWeight: c.recencyWeight,
          slotWeight: c.slotWeight,
          contribution: c.contribution,
        })),
      });
    }

    rows.sort(
      (a, b) =>
        b.indexScore - a.indexScore ||
        b.eventsCounted - a.eventsCounted ||
        a.name.localeCompare(b.name),
    );
    rows.forEach((row, idx) => {
      row.rank = idx + 1;
    });
    ladders[def.key] = rows;
  }

  return {
    asOfDate,
    totalEvents: scoringEventIds.size,
    totalSheets: scoringSheetCount,
    betaNotice: X15_INDEX_BETA_NOTICE,
    events: eventSummaries.sort(
      (a, b) => b.eventEndDate.localeCompare(a.eventEndDate) || b.eventStrength - a.eventStrength,
    ),
    ladders,
  };
}

export async function loadX15PerformanceIndex(): Promise<X15PerformanceIndexSnapshot> {
  const asOfDate = new Intl.DateTimeFormat("en-CA", {
    timeZone: "UTC",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());

  const x15Regattas = await db
    .select({
      regattaId: regattas.id,
      regattaSlug: regattas.slug,
      regattaName: regattas.name,
      eventId: regattas.eventId,
      eventSlug: regattaEvents.slug,
      eventName: regattaEvents.name,
      eventEndDate: sql<string>`coalesce(${regattaEvents.endDate}::text, ${regattas.endDate}::text, ${regattas.date}::text)`,
      division: regattas.division,
      raceCount: regattas.raceCount,
    })
    .from(regattas)
    .leftJoin(regattaEvents, eq(regattas.eventId, regattaEvents.id))
    .where(and(eq(regattas.boatClass, "X-15"), eq(regattas.status, "published")));

  if (x15Regattas.length === 0) {
    return buildX15PerformanceIndexSnapshot([], asOfDate);
  }

  const regattaIds = x15Regattas.map((r) => r.regattaId);

  const resultRows = await db
    .select({
      resultId: regattaResults.id,
      regattaId: regattaResults.regattaId,
      sailorId: regattaResults.sailorId,
      rank: regattaResults.rank,
      nationality: sql<string>`coalesce(nullif(${regattaResults.nationality}, ''), nullif(${sailors.nationality}, ''), '')`,
      gender: sql<string | null>`coalesce(nullif(${regattaResults.gender}, ''), nullif(${sailors.gender}, ''))`,
      sailorName: sailors.name,
      sailorHandle: sailors.handle,
    })
    .from(regattaResults)
    .innerJoin(sailors, eq(regattaResults.sailorId, sailors.id))
    .where(inArray(regattaResults.regattaId, regattaIds));

  const resultIds = resultRows.map((r) => r.resultId);
  const raceRows =
    resultIds.length > 0
      ? await db
          .select({
            resultId: regattaRaceResults.regattaResultId,
            score: regattaRaceResults.score,
            code: regattaRaceResults.scoringCode,
          })
          .from(regattaRaceResults)
          .where(inArray(regattaRaceResults.regattaResultId, resultIds))
      : [];

  const racesByResultId = new Map<string, Array<{ score: number; code: string | null }>>();
  for (const race of raceRows) {
    const list = racesByResultId.get(race.resultId) ?? [];
    list.push({ score: Number(race.score ?? 0), code: race.code ?? null });
    racesByResultId.set(race.resultId, list);
  }

  const entriesByRegattaId = new Map<string, X15IndexSourceSheet["entries"]>();
  for (const row of resultRows) {
    const list = entriesByRegattaId.get(row.regattaId) ?? [];
    list.push({
      sailorId: row.sailorId,
      name: row.sailorName,
      handle: row.sailorHandle,
      nationality: row.nationality,
      gender: row.gender,
      officialRank: row.rank,
      races: racesByResultId.get(row.resultId) ?? [],
    });
    entriesByRegattaId.set(row.regattaId, list);
  }

  const sourceSheets: X15IndexSourceSheet[] = x15Regattas.map((r) => ({
    regattaId: r.regattaId,
    regattaSlug: r.regattaSlug,
    regattaName: r.regattaName,
    eventId: r.eventId ?? r.regattaId,
    eventSlug: r.eventSlug ?? r.regattaSlug,
    eventName: r.eventName ?? r.regattaName,
    eventEndDate: String(r.eventEndDate).slice(0, 10),
    division: r.division ?? "",
    raceCount: Number(r.raceCount ?? 0),
    entries: entriesByRegattaId.get(r.regattaId) ?? [],
  }));

  return buildX15PerformanceIndexSnapshot(sourceSheets, asOfDate);
}

export const getCachedX15PerformanceIndex = unstable_cache(
  loadX15PerformanceIndex,
  ["x15-performance-index-v1"],
  {
    revalidate: PUBLIC_DATA_REVALIDATE_SECONDS,
    tags: [CACHE_TAG_PUBLIC_REGATTAS],
  },
);

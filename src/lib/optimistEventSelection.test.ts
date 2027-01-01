import { describe, expect, it } from "vitest";
import {
  computeCombinedSelectionScores,
  combinedRaceDiscardCount,
  matchSelectionEvents,
  selectAsianOceaniaTeam,
  selectEuropeans2027,
  selectKosmos2027,
  selectPerthCamp,
  selectWorldsPartA2027,
  OPTIMIST_2026_SELECTION_EVENTS,
  type CombinedSelectionRow,
} from "./optimistEventSelection";
import type { RegattaRecord, RegattaResultRecord, SailorRecord } from "./ranking";

const regattas: RegattaRecord[] = [
  {
    id: "r1",
    name: "SSF Selection Trials 2026",
    slug: "ssf-trials",
    date: "2026-08-23",
    totalFleetSize: 40,
    division: "Gold",
    boatClass: "Optimist",
    countsForRanking: true,
  },
  {
    id: "r2",
    name: "Singapore National Sailing Championships",
    slug: "snsc",
    date: "2026-09-12",
    totalFleetSize: 50,
    division: "Gold",
    boatClass: "Optimist",
    countsForRanking: true,
  },
];

function sailors(): SailorRecord[] {
  const out: SailorRecord[] = [];
  for (let i = 1; i <= 12; i++) {
    out.push({
      id: `m${i}`,
      name: `Male ${i}`,
      handle: `m${i}`,
      sailNumber: "SGP 1",
      club: "X",
      goldEntryDate: "2024-01-01",
      silverEntryDate: null,
      dropDate: null,
      gender: "M",
      dob: i <= 2 ? "2013-05-01" : i <= 5 ? "2014-05-01" : "2015-05-01",
    });
  }
  for (let i = 1; i <= 8; i++) {
    out.push({
      id: `f${i}`,
      name: `Female ${i}`,
      handle: `f${i}`,
      sailNumber: "SGP 2",
      club: "X",
      goldEntryDate: "2024-01-01",
      silverEntryDate: null,
      dropDate: null,
      gender: "F",
      dob: i === 1 ? "2013-05-01" : i <= 4 ? "2014-05-01" : "2015-05-01",
    });
  }
  return out;
}

function results(): RegattaResultRecord[] {
  const out: RegattaResultRecord[] = [];
  let place = 1;
  for (const s of sailors()) {
    const raceResults = [1, 2].map((raceNumber) => ({
      raceNumber,
      score: place,
      scoringCode: null,
      discarded: false,
      rawValue: String(place),
    }));
    out.push({ sailorId: s.id, regattaId: "r1", rank: place, raceResults });
    out.push({ sailorId: s.id, regattaId: "r2", rank: place, raceResults });
    place++;
  }
  return out;
}

describe("matchSelectionEvents", () => {
  it("matches SSF trials and SNSC by name and date", () => {
    const m = matchSelectionEvents(regattas, OPTIMIST_2026_SELECTION_EVENTS);
    expect(m.every((x) => x.matched)).toBe(true);
    expect(m[0]?.regatta?.id).toBe("r1");
    expect(m[1]?.regatta?.id).toBe("r2");
  });

  it("prefers a class sheet explicitly linked to the selection event", () => {
    const linked: RegattaRecord = {
      id: "linked-gold",
      name: "NSC Optimist Gold",
      slug: "nsc-optimist-gold",
      date: "2026-09-05",
      endDate: "2026-09-13",
      totalFleetSize: 80,
      division: "Gold",
      boatClass: "Optimist",
      countsForRanking: true,
      selectionEventId: "snsc-2026",
    };
    const nameMatch: RegattaRecord = {
      ...regattas[1],
      id: "name-match",
      totalFleetSize: 20,
    };
    const matched = matchSelectionEvents(
      [nameMatch, linked],
      OPTIMIST_2026_SELECTION_EVENTS
    );
    expect(matched[1]?.regatta?.id).toBe("linked-gold");
  });

  it("matches SNSC Optimist Gold when the sheet starts on the championship weekend", () => {
    const gold: RegattaRecord = {
      id: "snsc-gold",
      name: "Singapore National Sailing Championships 2026 (Gold)",
      slug: "singapore-national-sailing-championships-2026-gold",
      date: "2026-09-05",
      endDate: "2026-09-13",
      totalFleetSize: 83,
      division: "Gold",
      boatClass: "Optimist",
      countsForRanking: true,
    };
    const silver: RegattaRecord = {
      ...gold,
      id: "snsc-silver",
      name: "Singapore National Sailing Championships 2026 (Silver)",
      slug: "singapore-national-sailing-championships-2026-silver",
      division: "Silver",
      totalFleetSize: 50,
    };
    const previousGold: RegattaRecord = {
      ...gold,
      id: "snsc-gold-2025",
      name: "Singapore National Sailing Championships 2025 (Optimist Gold)",
      slug: "snsc-gold-sep-25-2025-09-06",
      date: "2025-09-06",
      endDate: "2025-09-09",
    };
    const matched = matchSelectionEvents(
      [silver, previousGold, gold],
      OPTIMIST_2026_SELECTION_EVENTS
    );
    expect(matched.find((event) => event.def.id === "snsc-2026")?.regatta?.id).toBe(
      "snsc-gold"
    );
  });
});

describe("combined race-score policy", () => {
  it.each([
    [0, 0],
    [6, 0],
    [7, 1],
    [14, 1],
    [15, 2],
    [21, 2],
    [22, 3],
    [28, 3],
    [29, 4],
  ])("uses %i races to award %i discards", (raceCount, expected) => {
    expect(combinedRaceDiscardCount(raceCount)).toBe(expected);
  });

  it("matches the worked example, including per-race absence penalties and A8", () => {
    const exampleRegattas: RegattaRecord[] = [
      { ...regattas[0], totalFleetSize: 12, raceCount: 6 },
      { ...regattas[1], totalFleetSize: 8, raceCount: 3 },
    ];
    const exampleSailors = ["A", "B", "C"].map((name) => ({
      id: name,
      name,
      handle: name.toLowerCase(),
      sailNumber: name,
      club: "Club",
      goldEntryDate: "2024-01-01",
      silverEntryDate: null,
      dropDate: null,
    }));
    const raceRow = (sailorId: string, regattaId: string, scores: number[]): RegattaResultRecord => ({
      sailorId,
      regattaId,
      rank: 1,
      raceResults: scores.map((score, index) => ({
        raceNumber: index + 1,
        score,
        scoringCode: null,
        discarded: false,
        rawValue: String(score),
      })),
    });
    const exampleResults = [
      raceRow("A", "r1", [4, 5, 3, 6, 7, 2]),
      raceRow("A", "r2", [2, 4, 3]),
      raceRow("B", "r1", [1, 2, 1, 4, 5, 13]),
      raceRow("B", "r2", [1, 1, 2]),
      raceRow("C", "r1", [2, 1, 2, 1, 4, 1]),
      // C did not participate in event 2: 8 + 1 for each of its 3 races.
    ];
    const matched = matchSelectionEvents(exampleRegattas, OPTIMIST_2026_SELECTION_EVENTS);
    const ranked = computeCombinedSelectionScores(matched, exampleSailors, exampleResults);
    expect(ranked.map((row) => [row.name, row.combinedScore])).toEqual([
      ["B", 17],
      ["C", 29],
      ["A", 29],
    ]);
  });

  it("does not substitute aggregate event ranks when race detail is absent", () => {
    const matched = matchSelectionEvents(regattas, OPTIMIST_2026_SELECTION_EVENTS);
    expect(
      computeCombinedSelectionScores(matched, sailors(), [
        { sailorId: "m1", regattaId: "r1", rank: 1 },
      ])
    ).toEqual([]);
  });

  it("keeps DNE in the net score and discards the next-highest race", () => {
    const selectionRegatta: RegattaRecord = {
      ...regattas[0],
      raceCount: 8,
      totalFleetSize: 51,
    };
    const tanQi: SailorRecord = {
      id: "tan-qi",
      name: "Tan Qi",
      handle: "tan-qi",
      sailNumber: "SGP 1",
      club: "Club",
      goldEntryDate: "2024-01-01",
      silverEntryDate: null,
      dropDate: null,
    };
    const scores = [37, 21, 26, 27, 10, 52, 47, 36];
    const result: RegattaResultRecord = {
      sailorId: tanQi.id,
      regattaId: selectionRegatta.id,
      rank: 33,
      nettScore: 209,
      totalScore: 256,
      raceResults: scores.map((score, index) => ({
        raceNumber: index + 1,
        score,
        scoringCode: index === 5 ? "DNE" : null,
        discarded: index === 6,
        rawValue: index === 5 ? "52.0 DNE" : String(score),
      })),
    };
    const matched = matchSelectionEvents(
      [selectionRegatta],
      [OPTIMIST_2026_SELECTION_EVENTS[0]]
    );
    const [row] = computeCombinedSelectionScores(matched, [tanQi], [result]);

    expect(row.grossScore).toBe(256);
    expect(row.combinedScore).toBe(209);
    expect(row.raceScores[5]).toMatchObject({
      score: 52,
      nonDiscardable: true,
      discarded: false,
    });
    expect(row.raceScores[6]).toMatchObject({ score: 47, discarded: true });
  });
});

describe("selectAsianOceaniaTeam", () => {
  it("selects 10 with at least 3 per gender when available", () => {
    const matched = matchSelectionEvents(
      regattas,
      OPTIMIST_2026_SELECTION_EVENTS
    );
    const ranked = computeCombinedSelectionScores(
      matched,
      sailors(),
      results()
    );
    const { selected } = selectAsianOceaniaTeam(ranked);
    expect(selected.length).toBe(10);
    const m = selected.filter((s) => s.gender === "M").length;
    const f = selected.filter((s) => s.gender === "F").length;
    expect(m).toBeGreaterThanOrEqual(3);
    expect(f).toBeGreaterThanOrEqual(3);
  });
});

describe("selectPerthCamp", () => {
  it("fills birth-year gender buckets", () => {
    const matched = matchSelectionEvents(
      regattas,
      OPTIMIST_2026_SELECTION_EVENTS
    );
    const ranked = computeCombinedSelectionScores(
      matched,
      sailors(),
      results()
    );
    const { picks } = selectPerthCamp(ranked);
    expect(picks.filter((p) => p.bucket === "by2013")).toHaveLength(2);
    expect(picks.filter((p) => p.bucket === "by2014").length).toBeLessThanOrEqual(
      6
    );
    expect(picks.filter((p) => p.bucket === "by2015").length).toBeLessThanOrEqual(
      4
    );
  });
});

function rankedRow(
  sailorId: string,
  gender: "M" | "F",
  birthYear: number,
  combinedScore: number
): CombinedSelectionRow {
  return {
    sailorId,
    name: sailorId,
    gender,
    birthYear,
    eventScores: [],
    raceScores: [],
    grossScore: combinedScore,
    combinedScore,
    discardCount: 0,
    eventsSailed: 1,
  };
}

describe("2027 Optimist Europeans and ROC Kosmos allocation", () => {
  const ranked: CombinedSelectionRow[] = [
    rankedRow("m2013", "M", 2013, 10),
    rankedRow("f2013", "F", 2013, 11),
    rankedRow("m2014a", "M", 2014, 12),
    rankedRow("f2014a", "F", 2014, 13),
    rankedRow("m2015", "M", 2015, 14),
    rankedRow("f2015", "F", 2015, 15),
    rankedRow("m2014b", "M", 2014, 16),
    rankedRow("f2014b", "F", 2014, 17),
    rankedRow("m2016", "M", 2016, 18),
    rankedRow("f2016", "F", 2016, 19),
  ];

  it("gives Europeans extra places to sailors born in 2015 or later", () => {
    const picks = selectEuropeans2027(ranked);
    expect(picks.map((p) => [p.sailorId, p.slot])).toEqual([
      ["m2013", "Top male (Open)"],
      ["f2013", "Top female (Open)"],
      ["m2015", "Top male (Born 2015+)"],
      ["f2015", "Top female (Born 2015+)"],
    ]);
    expect(picks.some((p) => p.sailorId === "m2014a" || p.sailorId === "f2014a")).toBe(
      false
    );
  });

  it("fills Kosmos left to right from the projected Europeans team and skips sailors already selected", () => {
    const worlds = selectWorldsPartA2027(ranked);
    const europeans = selectEuropeans2027(
      ranked,
      new Set(worlds.map((p) => p.sailorId))
    );
    const kosmos = selectKosmos2027(ranked, europeans);

    expect(europeans.map((p) => p.sailorId)).toEqual([
      "m2014a",
      "f2014a",
      "m2015",
      "f2015",
    ]);
    expect(kosmos.map((p) => [p.sailorId, p.slot])).toEqual([
      ["m2013", "Top male"],
      ["f2013", "Top female"],
      ["m2014a", "European team"],
      ["f2014a", "European team"],
      ["m2015", "European team"],
      ["f2015", "European team"],
      ["m2014b", "Top male"],
      ["f2014b", "Top female"],
      ["m2016", "Top male (Born 2014+)"],
      ["f2016", "Top female (Born 2014+)"],
    ]);
  });

  it("does not invent European-team replacements when fewer than four sailors are projected", () => {
    const europeans = selectEuropeans2027(ranked).slice(0, 2);
    const kosmos = selectKosmos2027(ranked, europeans);
    expect(kosmos.filter((p) => p.slot === "European team")).toHaveLength(2);
    expect(kosmos.map((p) => p.sailorId)).toEqual([
      "m2013",
      "f2013",
      "m2014a",
      "f2014a",
      "m2015",
      "f2015",
      "m2014b",
      "f2014b",
    ]);
  });
});

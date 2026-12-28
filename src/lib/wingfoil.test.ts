import { describe, expect, it } from "vitest";
import {
  SINGAPORE_WINGFOIL_REGATTAS,
  parseWingfoilScreenshotFilename,
  computeWingfoilNett,
  recalculateScoreboard,
  normalizeSailorName,
  areSailNumbersMatching,
  buildHistoricalSailNumberMap,
  applyHistoricalSailNumbers,
  mergeWingfoilRegattaLists,
  parseWingfoilRegattaDate,
  sortWingfoilRegattas,
  type WingfoilRaceScore,
  type WingfoilSailorResult,
  type WingfoilRegatta,
} from "./wingfoil";

describe("SW Monsoon GP3 2026 official results", () => {
  it("publishes the visually reviewed GP3 Wingfoil Fleet sheet", () => {
    const gp3 = SINGAPORE_WINGFOIL_REGATTAS.find(
      (row) => row.id === "sw-monsoon-series-gp3-2026"
    );
    expect(gp3).toMatchObject({
      status: "Completed",
      scoringSystem: "3 races, 0 discards (Appendix A)",
    });
    expect(gp3?.results).toHaveLength(12);
    expect(gp3?.results?.[0]).toMatchObject({
      rank: 1,
      name: "Victoria Natasha Chew",
      sailNumber: "1",
      grossScore: 5,
      nettScore: 5,
    });
    expect(gp3?.results?.find((row) => row.name === "Malo Pichoir")).toMatchObject({
      rank: 4,
      nettScore: 16,
    });
    expect(gp3?.results?.find((row) => row.name === "Tan Herng Yee")).toMatchObject({
      rank: 9,
      sailNumber: "33",
      nettScore: 39,
    });
    for (const row of gp3?.results ?? []) {
      expect(row.races).toHaveLength(3);
      const gross = row.races.reduce((sum, race) => sum + race.score, 0);
      const nett = row.races
        .filter((race) => !race.isDiscarded)
        .reduce((sum, race) => sum + race.score, 0);
      expect(gross).toBe(row.grossScore);
      expect(nett).toBe(row.nettScore);
    }
  });
});

describe("reviewed historical identities", () => {
  it("keeps young male wingfoiler Ange Chew distinct from Angel Chew", () => {
    const rows = SINGAPORE_WINGFOIL_REGATTAS.flatMap(regatta => regatta.results ?? [])
      .filter(row => row.name === "Ange Chew");
    expect(rows.length).toBeGreaterThan(0);
    expect(rows.every(row => row.gender === "M")).toBe(true);
    const nationals = SINGAPORE_WINGFOIL_REGATTAS.find(row => row.id === "snsc-2025-wingfoil")
      ?.results?.find(row => row.name === "Ange Chew");
    expect(nationals).toMatchObject({ rank: 4, sailNumber: "123", grossScore: 45, nettScore: 37 });
  });
});

describe("parseWingfoilScreenshotFilename", () => {
  it("extracts regatta name and ISO date correctly", () => {
    const result = parseWingfoilScreenshotFilename(
      "SNSC_2026_WingFoil_2026-09-05.png"
    );
    expect(result.regattaName).toBe("SNSC 2026 WingFoil");
    expect(result.startDate).toBe("2026-09-05");
  });

  it("extracts from names with underscores and date at beginning", () => {
    const result = parseWingfoilScreenshotFilename(
      "2026-09-05_Singapore_National_Sailing_Championships.jpg"
    );
    expect(result.regattaName).toBe(
      "Singapore National Sailing Championships"
    );
    expect(result.startDate).toBe("2026-09-05");
  });

  it("extracts from Southwest Monsoon GP filename", () => {
    const result = parseWingfoilScreenshotFilename(
      "SW_Monsoon_GP_2026-07-15.png"
    );
    expect(result.regattaName).toBe("SW Monsoon GP");
    expect(result.startDate).toBe("2026-07-15");
  });

  it("handles DMY format", () => {
    const result = parseWingfoilScreenshotFilename(
      "Wingfoil_National_Regatta_05-09-2026.png"
    );
    expect(result.regattaName).toBe("Wingfoil National Regatta");
    expect(result.startDate).toBe("2026-09-05");
  });

  it("falls back gracefully for generic screenshot names", () => {
    const result = parseWingfoilScreenshotFilename(
      "Screenshot 2026-09-07 at 4.31.22 PM.png"
    );
    expect(result.regattaName).toBe("Singapore WingFoil Sprint Slalom");
    expect(result.startDate).toBe("2026-09-07");
  });
});

describe("computeWingfoilNett", () => {
  it("does not discard if fewer than 4 races completed", () => {
    const races: WingfoilRaceScore[] = [
      { score: 1 },
      { score: 2 },
      { score: 3 },
    ];
    const { grossScore, nettScore, scoredRaces } = computeWingfoilNett(races);
    expect(grossScore).toBe(6);
    expect(nettScore).toBe(6);
    expect(scoredRaces.some((r) => r.isDiscarded)).toBe(false);
  });

  it("discards the single worst score when 4 or more races completed", () => {
    const races: WingfoilRaceScore[] = [
      { score: 2 },
      { score: 1 },
      { score: 8, code: "DNF" },
      { score: 1 },
    ];
    const { grossScore, nettScore, scoredRaces } = computeWingfoilNett(races);
    expect(grossScore).toBe(12);
    expect(nettScore).toBe(4);
    expect(scoredRaces[2].isDiscarded).toBe(true);
  });
});

describe("recalculateScoreboard", () => {
  it("sorts competitors by nett score and assigns ranks", () => {
    const competitors: WingfoilSailorResult[] = [
      {
        rank: 99,
        name: "Sailor B",
        sailNumber: "18",
        gender: "F",
        ageCategory: "16&U",
        schoolName: "School B",
        club: "Club B",
        races: [
          { score: 5 },
          { score: 5 },
          { score: 5 },
          { score: 5 },
        ],
        grossScore: 0,
        nettScore: 0,
      },
      {
        rank: 99,
        name: "Sailor A",
        sailNumber: "21",
        gender: "F",
        ageCategory: "16&U",
        schoolName: "School A",
        club: "Club A",
        races: [
          { score: 1 },
          { score: 1 },
          { score: 1 },
          { score: 10 },
        ],
        grossScore: 0,
        nettScore: 0,
      },
    ];

    const updated = recalculateScoreboard(competitors);
    expect(updated[0].name).toBe("Sailor A");
    expect(updated[0].rank).toBe(1);
    expect(updated[0].nettScore).toBe(3);

    expect(updated[1].name).toBe("Sailor B");
    expect(updated[1].rank).toBe(2);
    expect(updated[1].nettScore).toBe(15);
  });
});

describe("sail number matching and resolution", () => {
  it("normalizes sailor names ignoring case, spaces, and punctuation", () => {
    expect(normalizeSailorName("Jun Hao Lo")).toBe("junhaolo");
    expect(normalizeSailorName("LO, Jun-Hao")).toBe("lojunhao");
    expect(normalizeSailorName("  Gaston  Fischer  ")).toBe("gastonfischer");
  });

  it("checks sail number matching with SGP prefixes and formatting", () => {
    expect(areSailNumbersMatching("43", "43")).toBe(true);
    expect(areSailNumbersMatching("SGP 43", "43")).toBe(true);
    expect(areSailNumbersMatching("SGP-43", "43")).toBe(true);
    expect(areSailNumbersMatching("43", "99")).toBe(false);
  });

  it("builds historical sail number map and applies to competitors with missing sail numbers", () => {
    const sampleRegattas: WingfoilRegatta[] = [
      {
        id: "regatta-1",
        name: "GP 1",
        shortName: "GP1",
        dates: "Jan 2026",
        venue: "ECP",
        organizer: "SSF",
        format: "Sprint Slalom",
        status: "Completed",
        scoringSystem: "Low point",
        rulesNotes: "",
        results: [
          {
            rank: 1,
            name: "Jun Hao Lo",
            sailNumber: "43",
            gender: "M",
            ageCategory: "Open",
            schoolName: "",
            club: "",
            races: [],
            grossScore: 0,
            nettScore: 0,
          },
        ],
      },
    ];

    const map = buildHistoricalSailNumberMap(sampleRegattas);
    expect(map.get("junhaolo")?.sailNumber).toBe("43");

    // Competitor in new regatta has missing sailNumber
    const newResults: WingfoilSailorResult[] = [
      {
        rank: 1,
        name: "Jun Hao Lo",
        sailNumber: "",
        gender: "M",
        ageCategory: "Open",
        schoolName: "",
        club: "",
        races: [],
        grossScore: 0,
        nettScore: 0,
      },
    ];

    const { results, autoAssignedCount } = applyHistoricalSailNumbers(newResults, map);
    expect(autoAssignedCount).toBe(1);
    expect(results[0].sailNumber).toBe("43");
  });
});

describe("mergeWingfoilRegattaLists", () => {
  it("preserves regattas with results over empty placeholders", () => {
    const serverEmpty: WingfoilRegatta[] = [
      {
        id: "ne-monsoon-series-gp2-2026",
        name: "GP2",
        shortName: "GP2",
        dates: "2026",
        venue: "ECP",
        organizer: "SSF",
        format: "Sprint Slalom",
        status: "Upcoming",
        scoringSystem: "Low Point",
        rulesNotes: "Notes",
        results: [],
      },
    ];

    const localWithResults: WingfoilRegatta[] = [
      {
        id: "ne-monsoon-series-gp2-2026",
        name: "GP2",
        shortName: "GP2",
        dates: "2026",
        venue: "ECP",
        organizer: "SSF",
        format: "Sprint Slalom",
        status: "Completed",
        lifecycleStatus: "published",
        scoringSystem: "9 races, 1 discard",
        rulesNotes: "Notes",
        results: [
          {
            rank: 1,
            name: "Sailor One",
            sailNumber: "10",
            gender: "M",
            ageCategory: "Open",
            schoolName: "",
            club: "Constant Wind",
            races: [{ score: 1 }],
            grossScore: 1,
            nettScore: 1,
          },
        ],
      },
    ];

    const merged = mergeWingfoilRegattaLists(serverEmpty, localWithResults);
    expect(merged).toHaveLength(1);
    expect(merged[0].results).toHaveLength(1);
    expect(merged[0].results![0].name).toBe("Sailor One");
  });
});

describe("parseWingfoilRegattaDate and sortWingfoilRegattas", () => {
  it("parses different date string formats into accurate timestamps", () => {
    const oct = parseWingfoilRegattaDate("10 - 11 October 2026");
    const sep = parseWingfoilRegattaDate("5–7 September 2026");
    const aug = parseWingfoilRegattaDate("29 - 30 August 2026");
    const jul = parseWingfoilRegattaDate("11 - 12 July 2026");
    const jan = parseWingfoilRegattaDate("10–11 January 2026");

    expect(oct).toBeGreaterThan(sep);
    expect(sep).toBeGreaterThan(aug);
    expect(aug).toBeGreaterThan(jul);
    expect(jul).toBeGreaterThan(jan);
  });

  it("sorts wingfoil regattas in chronological order with latest at the top", () => {
    const regattas: WingfoilRegatta[] = [
      { id: "gp1", name: "GP1", shortName: "GP1", dates: "10–11 January 2026", venue: "Singapore", organizer: "Test", format: "Course Race", status: "Completed", scoringSystem: "Low Point", rulesNotes: "" },
      { id: "gp3", name: "GP3", shortName: "GP3", dates: "10 - 11 October 2026", venue: "Singapore", organizer: "Test", format: "Course Race", status: "Completed", scoringSystem: "Low Point", rulesNotes: "" },
      { id: "snsc", name: "SNSC", shortName: "SNSC", dates: "5–7 September 2026", venue: "Singapore", organizer: "Test", format: "Course Race", status: "Completed", scoringSystem: "Low Point", rulesNotes: "" },
      { id: "gp2", name: "GP2", shortName: "GP2", dates: "11 - 12 July 2026", venue: "Singapore", organizer: "Test", format: "Course Race", status: "Completed", scoringSystem: "Low Point", rulesNotes: "" },
    ];

    const sorted = sortWingfoilRegattas(regattas);
    expect(sorted.map((r) => r.id)).toEqual(["gp3", "snsc", "gp2", "gp1"]);
  });
});

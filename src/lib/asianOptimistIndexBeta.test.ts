import { describe, expect, it } from "vitest";
import {
  ASIAN_INDEX_GRADE_75_CRITERIA,
  ASIAN_INDEX_MNA_REGIONS,
  ASIAN_INDEX_PROPOSED_REGISTER,
  asianIndexUnder13BirthYear,
  asianIndexPoints,
} from "./asianOptimistIndexBeta";

describe("Asian Optimist Index (Beta) scoring", () => {
  it("advances the under-13 birth-year cutoff with the ranking year", () => {
    expect(asianIndexUnder13BirthYear(2026)).toBe(2014);
    expect(asianIndexUnder13BirthYear(2027)).toBe(2015);
  });
  it("gives the winner the full grade and last place E/N", () => {
    expect(asianIndexPoints(150, 100, 1)).toBe(150);
    expect(asianIndexPoints(75, 100, 100)).toBeCloseTo(0.75, 10);
    expect(asianIndexPoints(40, 50, 50)).toBeCloseTo(0.8, 10);
  });

  it("averages tied places", () => {
    expect(asianIndexPoints(75, 40, 10.5)).toBeCloseTo((75 * 30.5) / 40, 10);
  });

  it("rejects impossible places", () => {
    expect(() => asianIndexPoints(75, 40, 0)).toThrow();
    expect(() => asianIndexPoints(75, 40, 41)).toThrow();
    expect(() => asianIndexPoints(75, 0, 1)).toThrow();
  });

  it("reproduces the published worked examples", () => {
    const example1 = [
      asianIndexPoints(150, 284, 40),
      asianIndexPoints(150, 170, 25),
      asianIndexPoints(75, 50, 5),
      asianIndexPoints(75, 65, 12),
      asianIndexPoints(40, 106, 3),
    ];
    expect(example1.reduce((a, b) => a + b, 0).toFixed(2)).toBe("428.78");
    expect(asianIndexPoints(75, 59, 8).toFixed(2)).toBe("66.10");
    expect(asianIndexPoints(40, 83, 6).toFixed(2)).toBe("37.59");
    expect(asianIndexPoints(40, 70, 20).toFixed(2)).toBe("29.14");

    const example2 = [
      asianIndexPoints(75, 59, 4),
      asianIndexPoints(75, 65, 9),
      asianIndexPoints(75, 106, 15),
      asianIndexPoints(75, 77, 30),
      asianIndexPoints(40, 83, 2),
    ];
    expect(example2.reduce((a, b) => a + b, 0).toFixed(2)).toBe("288.32");
    expect(asianIndexPoints(75, 45, 20).toFixed(2)).toBe("43.33");
    expect(asianIndexPoints(40, 70, 10).toFixed(2)).toBe("34.86");
  });

  it("reproduces the grade comparison table for a 100-starter fleet", () => {
    const rows: [number, string, string, string][] = [
      [1, "150.00", "75.00", "40.00"],
      [10, "136.50", "68.25", "36.40"],
      [25, "114.00", "57.00", "30.40"],
      [50, "76.50", "38.25", "20.40"],
      [75, "39.00", "19.50", "10.40"],
      [100, "1.50", "0.75", "0.40"],
    ];
    for (const [place, g150, g75, g40] of rows) {
      expect(asianIndexPoints(150, 100, place).toFixed(2)).toBe(g150);
      expect(asianIndexPoints(75, 100, place).toFixed(2)).toBe(g75);
      expect(asianIndexPoints(40, 100, place).toFixed(2)).toBe(g40);
    }
  });
});

describe("Asian Optimist Index (Beta) reference data", () => {
  it("lists eligible MNA codes across Asian and Oceanian regions", () => {
    const codes = ASIAN_INDEX_MNA_REGIONS.flatMap((region) => region.codes);
    expect(codes).toHaveLength(45);
    expect(new Set(codes).size).toBe(45);
    expect(codes).toContain("AUS");
    expect(codes).toContain("NZL");
  });

  it("never marks a Grade 75 entry as meeting criteria below the published thresholds", () => {
    for (const entry of ASIAN_INDEX_PROPOSED_REGISTER.filter(
      (item) => item.grade === 75 && item.check === "meets"
    )) {
      expect(entry.starters ?? 0).toBeGreaterThanOrEqual(ASIAN_INDEX_GRADE_75_CRITERIA.registeredSailors);
      expect(entry.verifiedMnas ?? 0).toBeGreaterThanOrEqual(ASIAN_INDEX_GRADE_75_CRITERIA.verifiedMnas);
    }
  });

  it("has unique register ids", () => {
    const ids = ASIAN_INDEX_PROPOSED_REGISTER.map((entry) => entry.id);
    expect(new Set(ids).size).toBe(ids.length);
  });
});

import {
  asianIndexEventCeiling,
  asianIndexPointsV2,
  asianIndexRaceWeight,
  asianIndexRecencyWeight,
} from "./asianOptimistIndexBeta";
import { selectOptimalResultsV2, type CandidateScoredResult } from "./asianOptimistIndexScoring";

describe("Asian Optimist Index V2 (Beta) scoring & Best-3 selection", () => {
  it("computes depth-adjusted event ceilings", () => {
    expect(asianIndexEventCeiling(200, 284, 69)).toBe(200);
    expect(asianIndexEventCeiling(150, 131, 21)).toBe(150);
    expect(asianIndexEventCeiling(75, 100, 10)).toBe(100);
    expect(asianIndexEventCeiling(75, 50, 5)).toBeCloseTo(87.5, 5);
    expect(asianIndexEventCeiling(40, 90, 3)).toBe(70);
    expect(asianIndexEventCeiling(40, 40, 1)).toBe(60);
  });

  it("applies 0.85x weight for 3-race events and smooth recency taper from 180 to 365 days", () => {
    expect(asianIndexRaceWeight(4)).toBe(1);
    expect(asianIndexRaceWeight(3)).toBe(0.85);
    expect(asianIndexRaceWeight(2)).toBe(0);

    const now = new Date("2026-12-21T00:00:00Z");
    expect(asianIndexRecencyWeight("2026-12-19", now)).toBe(1);
    expect(asianIndexRecencyWeight("2026-06-28", now)).toBe(1);
    expect(asianIndexRecencyWeight("2025-12-21", now)).toBeCloseTo(0.8, 5);
  });

  it("uses convex curve and N_eff = 150 for invite-only R.O.C.", () => {
    // 1st at Asians = 150
    expect(asianIndexPointsV2({ grade: 150, starters: 131, place: 1 })).toBeCloseTo(150, 5);
    // 149th/284 at Worlds drops well below winning a Regional Open (75-100)
    const worlds149 = asianIndexPointsV2({ grade: 200, starters: 284, place: 149 });
    expect(worlds149).toBeLessThan(70);
    // 8th/45 at R.O.C. uses effective field of 150
    const roc8 = asianIndexPointsV2({ grade: 150, starters: 45, place: 8, isInviteOnlyElite: true });
    expect(roc8).toBeGreaterThan(135);
  });

  it("enforces Best-3, max 1 Worlds, max 2 Grade 150, max 1 Open per host, and max 1 National overall", () => {
    const mk = (id: string, grade: 200 | 150 | 75 | 40, hostMna: string, points: number, isWorlds = false): CandidateScoredResult => ({
      id, name: "Test", shortName: id, grade, starters: 100, rank: 1, points, hostMna, hostCountry: hostMna, year: 2026, isWorlds,
    });
    const picked = selectOptimalResultsV2([
      mk("worlds", 200, "MAR", 164, true),
      mk("asians", 150, "SRI", 150),
      mk("open-sgp-1", 75, "SGP", 90),
      mk("open-sgp-2", 75, "SGP", 85),
      mk("nat-sgp", 40, "SGP", 68),
      mk("nat-tha", 40, "THA", 65),
    ]);
    expect(picked).toHaveLength(3);
    expect(picked.map((x) => x.id).sort()).toEqual(["asians", "open-sgp-1", "worlds"]);

    // Max 1 National overall even when two different countries' nationals are available
    const natOnly = selectOptimalResultsV2([
      mk("nat-sgp", 40, "SGP", 68),
      mk("nat-tha", 40, "THA", 65),
      mk("open-hkg", 75, "HKG", 80),
      mk("open-mas", 75, "MAS", 78),
    ]);
    expect(natOnly.map((x) => x.id).sort()).toEqual(["nat-sgp", "open-hkg", "open-mas"]);
  });
});

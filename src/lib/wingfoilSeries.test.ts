import { describe, expect, it } from "vitest";
import {
  getNoRDiscardsCount,
  calculateWingfoilSeries,
  isNEMonsoonSeriesRegatta,
  isSWMonsoonSeriesRegatta,
} from "./wingfoilSeries";
import {
  type WingfoilRegatta,
  SINGAPORE_WINGFOIL_REGATTAS,
} from "./wingfoil";

function testRegatta(
  input: Pick<WingfoilRegatta, "id" | "name" | "shortName"> &
    Partial<WingfoilRegatta>
): WingfoilRegatta {
  return {
    dates: "2026",
    venue: "Singapore",
    organizer: "SSF",
    format: "Sprint Slalom",
    status: "Completed",
    scoringSystem: "RRS B8",
    rulesNotes: "",
    ...input,
  };
}

describe("getNoRDiscardsCount", () => {
  it("matches the official Singapore Sailing NoR Clause 12.5.2 discard table", () => {
    expect(getNoRDiscardsCount(1)).toBe(0);
    expect(getNoRDiscardsCount(4)).toBe(0);
    expect(getNoRDiscardsCount(5)).toBe(1);
    expect(getNoRDiscardsCount(8)).toBe(1);
    expect(getNoRDiscardsCount(9)).toBe(2);
    expect(getNoRDiscardsCount(12)).toBe(2);
    expect(getNoRDiscardsCount(16)).toBe(3);
    expect(getNoRDiscardsCount(20)).toBe(4); // 20 races in GP1 = 4 discards in series!
    expect(getNoRDiscardsCount(25)).toBe(5);
    expect(getNoRDiscardsCount(30)).toBe(6);
    expect(getNoRDiscardsCount(38)).toBe(7);
    expect(getNoRDiscardsCount(46)).toBe(8);
    expect(getNoRDiscardsCount(54)).toBe(9);
    expect(getNoRDiscardsCount(62)).toBe(10);
    expect(getNoRDiscardsCount(70)).toBe(11);
    expect(getNoRDiscardsCount(72)).toBe(12);
  });
});

describe("calculateWingfoilSeries", () => {
  const dummyGP1: WingfoilRegatta = {
    id: "ne-monsoon-series-gp1-2026",
    name: "2026 Northeast Monsoon Grand Prix 1 (Round 1 of 3)",
    shortName: "NE Monsoon GP1",
    dates: "10-11 Jan 2026",
    venue: "ECP",
    organizer: "SSF & WAS",
    format: "Sprint Slalom",
    status: "Completed",
    scoringSystem: "Appendix A",
    rulesNotes: "Round 1",
    seriesName: "2026 Northeast Monsoon Grand Prix Series",
    results: [
      {
        rank: 1,
        name: "Jun Hao Lo",
        sailNumber: "43",
        gender: "M",
        ageCategory: "Open",
        schoolName: "",
        club: "",
        races: [{ score: 1 }, { score: 1 }, { score: 1 }, { score: 1 }, { score: 1 }],
        grossScore: 5,
        nettScore: 4,
      },
      {
        rank: 2,
        name: "Wearn Haw Tan",
        sailNumber: "29",
        gender: "M",
        ageCategory: "Master",
        schoolName: "",
        club: "",
        races: [{ score: 2 }, { score: 2 }, { score: 1 }, { score: 2 }, { score: 2 }],
        grossScore: 9,
        nettScore: 7,
      },
      {
        rank: 3,
        name: "Alice Lim",
        sailNumber: "99",
        gender: "F",
        ageCategory: "16&U",
        schoolName: "",
        club: "",
        races: [{ score: 3 }, { score: 3 }, { score: 3 }, { score: 3 }, { score: 3 }],
        grossScore: 15,
        nettScore: 12,
      },
    ],
  };

  const dummyGP2: WingfoilRegatta = {
    id: "ne-monsoon-series-gp2-2026",
    name: "2026 Northeast Monsoon Grand Prix 2 (Round 2 of 3)",
    shortName: "NE Monsoon GP2",
    dates: "31 Jan - 1 Feb 2026",
    venue: "Changi",
    organizer: "SSF & WAS",
    format: "Sprint Slalom",
    status: "Completed",
    scoringSystem: "Appendix A",
    rulesNotes: "Round 2",
    seriesName: "2026 Northeast Monsoon Grand Prix Series",
    results: [
      {
        rank: 1,
        name: "Wearn Haw Tan",
        sailNumber: "29",
        gender: "M",
        ageCategory: "Master",
        schoolName: "",
        club: "",
        races: [{ score: 1 }, { score: 1 }, { score: 1 }],
        grossScore: 3,
        nettScore: 3,
      },
      {
        rank: 2,
        name: "Jun Hao Lo",
        sailNumber: "43",
        gender: "M",
        ageCategory: "Open",
        schoolName: "",
        club: "",
        races: [{ score: 2 }, { score: 2 }, { score: 2 }],
        grossScore: 6,
        nettScore: 6,
      },
      // Alice Lim did not attend GP2
    ],
  };

  it("aggregates races across rounds and correctly assigns DNC penalty to non-attendees", () => {
    const series = calculateWingfoilSeries([dummyGP1, dummyGP2]);

    expect(series.totalRacesCompleted).toBe(8); // 5 in GP1 + 3 in GP2
    expect(series.discardsApplied).toBe(1); // 8 races = 1 discard
    expect(series.competitors).toHaveLength(3);

    // Jun Hao Lo: GP1: [1, 1, 1, 1, 1], GP2: [2, 2, 2] -> 8 races
    const junHao = series.competitors.find((c) => c.name === "Jun Hao Lo");
    expect(junHao).toBeDefined();
    expect(junHao?.races).toHaveLength(8);
    // Worst score is 2, 1 discard -> nett = gross (11) - 2 = 9
    expect(junHao?.nettScore).toBe(9);

    // Wearn Haw Tan: GP1: [2, 2, 1, 2, 2], GP2: [1, 1, 1] -> 8 races
    // Gross: 9 + 3 = 12. Worst is 2, 1 discard -> nett = 12 - 2 = 10
    const wearnHaw = series.competitors.find((c) => c.name === "Wearn Haw Tan");
    expect(wearnHaw).toBeDefined();
    expect(wearnHaw?.nettScore).toBe(10);

    // Jun Hao wins with lower nett score (9 vs 10)
    expect(series.competitors[0].name).toBe("Jun Hao Lo");
    expect(series.competitors[1].name).toBe("Wearn Haw Tan");

    // Alice Lim did not attend GP2 (which had 2 attendees).
    // NoR 12.3.2: Non-attendee scores attendeeCount + 2 = 2 + 2 = 4 for each race in GP2!
    const alice = series.competitors.find((c) => c.name === "Alice Lim");
    expect(alice).toBeDefined();
    expect(alice?.roundsAttended).toEqual(["ne-monsoon-series-gp1-2026"]);
    // GP1 (5 races): [3, 3, 3, 3, 3]
    // GP2 (3 races): [4 (DNC), 4 (DNC), 4 (DNC)]
    const dncRaces = alice?.races.filter((r) => r.code === "DNC");
    expect(dncRaces).toHaveLength(3);
    expect(dncRaces?.[0].score).toBe(4);
  });

  it("extracts division champions only for constituted divisions with min 3 competitors per NoR 4.2", () => {
    // In dummyGP1 + dummyGP2:
    // Open: 3 competitors (Jun Hao, Wearn Haw, Alice) -> Constituted!
    // Masters: 1 competitor (Wearn Haw) -> Not constituted (<3)
    const series = calculateWingfoilSeries([dummyGP1, dummyGP2]);

    expect(series.divisionChampions.open?.name).toBe("Jun Hao Lo");
    // Under NoR 4.2, < 3 competitors does not constitute, so no champion trophy awarded
    expect(series.divisionChampions.masters).toBeUndefined();

    const openDiv = series.divisions.find((d) => d.division.id === "open");
    expect(openDiv?.isConstituted).toBe(true);
    expect(openDiv?.champion?.name).toBe("Jun Hao Lo");

    const mastersDiv = series.divisions.find((d) => d.division.id === "masters");
    expect(mastersDiv?.isConstituted).toBe(false);
    expect(mastersDiv?.competitorCount).toBe(1);
  });

  it("constitutes divisions when 3 or more competitors qualify per NoR 4.2", () => {
    const multiSailorGP: WingfoilRegatta = {
      ...dummyGP1,
      results: [
        {
          rank: 1,
          name: "Master Sailor A",
          sailNumber: "10",
          gender: "M",
          ageCategory: "Wing Foil Masters division",
          schoolName: "",
          club: "",
          races: [{ score: 1 }],
          grossScore: 1,
          nettScore: 1,
        },
        {
          rank: 2,
          name: "Master Sailor B",
          sailNumber: "11",
          gender: "M",
          ageCategory: "Masters",
          schoolName: "",
          club: "",
          races: [{ score: 2 }],
          grossScore: 2,
          nettScore: 2,
        },
        {
          rank: 3,
          name: "Grand Master C",
          sailNumber: "12",
          gender: "M",
          ageCategory: "Grand Master",
          schoolName: "",
          club: "",
          races: [{ score: 3 }],
          grossScore: 3,
          nettScore: 3,
        },
      ],
    };

    const series = calculateWingfoilSeries([multiSailorGP]);
    const mastersDiv = series.divisions.find((d) => d.division.id === "masters");
    expect(mastersDiv?.competitorCount).toBe(3);
    expect(mastersDiv?.isConstituted).toBe(true);
    expect(series.divisionChampions.masters?.name).toBe("Master Sailor A");
  });
});

describe("isNEMonsoonSeriesRegatta", () => {
  it("strictly includes GP1, GP2, and GP3 of Northeast Monsoon", () => {
    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-series-gp1-2026",
        name: "2026 Northeast Monsoon Grand Prix 1 (Round 1 of 3)",
        shortName: "NE Monsoon GP1",
      }))
    ).toBe(true);

    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-series-gp2-2026",
        name: "2026 Northeast Monsoon Grand Prix 2 (Round 2 of 3)",
        shortName: "NE Monsoon GP2",
      }))
    ).toBe(true);

    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-series-gp3-2026",
        name: "2026 Northeast Monsoon Grand Prix 3 (Round 3 of 3)",
        shortName: "NE Monsoon GP3",
      }))
    ).toBe(true);
  });

  it("strictly excludes Southwest Monsoon and non-NE regattas", () => {
    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "sw-monsoon-gp-2026",
        name: "2026 Southwest Monsoon Grand Prix Series 1–3",
        shortName: "SW Monsoon GP",
      }))
    ).toBe(false);

    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "snsc-2026-wingfoil",
        name: "Singapore National Sailing Championships 2026",
        shortName: "SNSC 2026",
      }))
    ).toBe(false);

    // Strictly excludes 2025 NE events
    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-grand-prix-2025-series-2-wingfoil",
        name: "2025 Northeast Monsoon Grand Prix Series 2",
        shortName: "NE GP2 2025",
        dates: "8–9 February 2025",
      }))
    ).toBe(false);

    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-grand-prix-2025-combined-wingfoil",
        name: "2025 Northeast Monsoon Grand Prix Combined Series",
        shortName: "NE Combined 2025",
        dates: "25 January – 9 February 2025",
      }))
    ).toBe(false);

    expect(
      isNEMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-grand-prix-2025-gps-speed-challenge-wingfoil",
        name: "2025 Northeast Monsoon Grand Prix Series 3 GPS Speed Challenge",
        shortName: "NE GPS 2025",
        dates: "25 January – 8 February 2025",
      }))
    ).toBe(false);
  });
});

describe("isSWMonsoonSeriesRegatta", () => {
  it("strictly includes GP1, GP2, and GP3 of Southwest Monsoon", () => {
    expect(
      isSWMonsoonSeriesRegatta(testRegatta({
        id: "sw-monsoon-series-gp1-2026",
        name: "2026 SW Monsoon Grand Prix 1 (Round 1 of 3)",
        shortName: "SW Monsoon GP1",
        seriesName: "2026 SW Monsoon Grand Prix Series",
      }))
    ).toBe(true);

    expect(
      isSWMonsoonSeriesRegatta(testRegatta({
        id: "sw-monsoon-series-gp2-2026",
        name: "2026 SW Monsoon Grand Prix 2 (Round 2 of 3)",
        shortName: "SW Monsoon GP2",
        seriesName: "2026 SW Monsoon Grand Prix Series",
      }))
    ).toBe(true);

    expect(
      isSWMonsoonSeriesRegatta(testRegatta({
        id: "sw-monsoon-series-gp3-2026",
        name: "2026 SW Monsoon Grand Prix 3 (Round 3 of 3)",
        shortName: "SW Monsoon GP3",
        seriesName: "2026 SW Monsoon Grand Prix Series",
      }))
    ).toBe(true);
  });

  it("strictly excludes Northeast Monsoon and non-SW regattas", () => {
    expect(
      isSWMonsoonSeriesRegatta(testRegatta({
        id: "ne-monsoon-series-gp1-2026",
        name: "2026 Northeast Monsoon Grand Prix 1 (Round 1 of 3)",
        shortName: "NE Monsoon GP1",
        seriesName: "2026 Northeast Monsoon Grand Prix Series",
      }))
    ).toBe(false);

    expect(
      isSWMonsoonSeriesRegatta(testRegatta({
        id: "snsc-2026-wingfoil",
        name: "Singapore National Sailing Championships 2026",
        shortName: "SNSC 2026",
      }))
    ).toBe(false);
  });
});

describe("calculateWingfoilSeries with sw-monsoon", () => {
  it("calculates series results for SW Monsoon rounds and returns correct series title", () => {
    const swGP1: WingfoilRegatta = {
      id: "sw-monsoon-series-gp1-2026",
      name: "2026 SW Monsoon Grand Prix 1 (Round 1 of 3)",
      shortName: "SW Monsoon GP1",
      dates: "11-12 Jul 2026",
      venue: "Constant Wind",
      organizer: "SSF & WAS",
      format: "Slalom / Course / Marathon",
      status: "Completed",
      scoringSystem: "RRS B8",
      rulesNotes: "Round 1",
      seriesName: "2026 SW Monsoon Grand Prix Series",
      results: [
        {
          rank: 1,
          name: "Racer Alpha",
          sailNumber: "101",
          gender: "M",
          ageCategory: "Open",
          schoolName: "",
          club: "Constant Wind",
          races: [{ score: 1 }, { score: 1 }],
          grossScore: 2,
          nettScore: 2,
        },
        {
          rank: 2,
          name: "Racer Beta",
          sailNumber: "102",
          gender: "M",
          ageCategory: "Master",
          schoolName: "",
          club: "Aloha",
          races: [{ score: 2 }, { score: 2 }],
          grossScore: 4,
          nettScore: 4,
        },
      ],
    };

    const series = calculateWingfoilSeries([swGP1], "sw-monsoon");
    expect(series.seriesName).toBe("2026 SW Monsoon Grand Prix Series");
    expect(series.rounds).toHaveLength(1);
    expect(series.rounds[0].shortName).toBe("SW Monsoon GP1");
    expect(series.competitors).toHaveLength(2);
    expect(series.competitors[0].name).toBe("Racer Alpha");
    expect(series.competitors[0].nettScore).toBe(2);
  });

  it("includes completed SW Monsoon GP3 and scores 19 series races", () => {
    const series = calculateWingfoilSeries(SINGAPORE_WINGFOIL_REGATTAS, "sw-monsoon");
    expect(series.rounds.map((round) => round.id)).toEqual([
      "sw-monsoon-series-gp1-2026",
      "sw-monsoon-series-gp2-2026",
      "sw-monsoon-series-gp3-2026",
    ]);
    expect(series.rounds.map((round) => round.status)).toEqual([
      "Completed",
      "Completed",
      "Completed",
    ]);
    expect(series.rounds.find((round) => round.id === "sw-monsoon-series-gp3-2026")).toMatchObject({
      raceCount: 3,
      attendeeCount: 12,
    });
    expect(series.totalRacesCompleted).toBe(19);
    expect(series.discardsApplied).toBe(4);
    expect(series.competitors[0]?.name).toBe("Victoria Natasha Chew");
  });

  it("evaluates women division and awards women champion when constituted (>= 3 sailors)", () => {
    const regattaWithWomen: WingfoilRegatta = {
      id: "ne-monsoon-series-gp1-2026",
      name: "2026 Northeast Monsoon Grand Prix 1 (Round 1 of 3)",
      shortName: "NE Monsoon GP1",
      dates: "10-11 Jan 2026",
      venue: "ECP",
      organizer: "SSF & WAS",
      format: "Sprint Slalom",
      status: "Completed",
      scoringSystem: "Appendix A",
      rulesNotes: "Round 1",
      seriesName: "2026 Northeast Monsoon Grand Prix Series",
      results: [
        {
          rank: 1,
          name: "Male Champ",
          sailNumber: "1",
          gender: "M",
          ageCategory: "Open",
          schoolName: "",
          club: "",
          races: [{ score: 1 }, { score: 1 }],
          grossScore: 2,
          nettScore: 2,
        },
        {
          rank: 2,
          name: "Victoria Natasha Chew",
          sailNumber: "2",
          gender: "F",
          ageCategory: "Open",
          schoolName: "",
          club: "",
          races: [{ score: 2 }, { score: 2 }],
          grossScore: 4,
          nettScore: 4,
        },
        {
          rank: 3,
          name: "Kate En Rui Bateman",
          sailNumber: "3",
          gender: "F",
          ageCategory: "U19",
          schoolName: "",
          club: "",
          races: [{ score: 3 }, { score: 3 }],
          grossScore: 6,
          nettScore: 6,
        },
        {
          rank: 4,
          name: "Pandora Chew",
          sailNumber: "4",
          gender: "F",
          ageCategory: "Master",
          schoolName: "",
          club: "",
          races: [{ score: 4 }, { score: 4 }],
          grossScore: 8,
          nettScore: 8,
        },
      ],
    };

    const res = calculateWingfoilSeries([regattaWithWomen], "ne-monsoon");
    const womenDiv = res.divisions.find((d) => d.division.id === "women");
    expect(womenDiv).toBeDefined();
    expect(womenDiv?.isConstituted).toBe(true);
    expect(womenDiv?.competitorCount).toBe(3);
    expect(womenDiv?.champion?.name).toBe("Victoria Natasha Chew");
    expect(res.divisionChampions.women?.name).toBe("Victoria Natasha Chew");
  });

  it("includes Singapore National Sailing Championships 2025 (SNSC 2025) Wingfoil results", () => {
    const snsc = SINGAPORE_WINGFOIL_REGATTAS.find((r) => r.id === "snsc-2025-wingfoil");
    expect(snsc).toBeDefined();
    expect(snsc?.name).toContain("Singapore National Sailing Championships 2025");
    expect(snsc?.status).toBe("Completed");
    expect(snsc?.results).toHaveLength(5);

    const winner = snsc?.results?.[0];
    expect(winner?.name).toBe("Malo Pichoir");
    expect(winner?.sailNumber).toBe("123");
    expect(winner?.grossScore).toBe(30);
    expect(winner?.nettScore).toBe(21);
    expect(winner?.races).toHaveLength(14);

    const second = snsc?.results?.[1];
    expect(second?.name).toBe("Ker Wan Chew");
    expect(second?.nettScore).toBe(26);

    const third = snsc?.results?.[2];
    expect(third?.name).toBe("Mason Qifeng Lau");
    expect(third?.nettScore).toBe(26);
  });

  it("strictly excludes imported 2025 rounds when calculating 2026 NE Monsoon championship", () => {
    const res = calculateWingfoilSeries(SINGAPORE_WINGFOIL_REGATTAS, "ne-monsoon");
    // Explicit rounds should be GP1, GP2, GP3 of 2026 only
    expect(res.rounds.map((r) => r.id)).toEqual([
      "ne-monsoon-series-gp1-2026",
      "ne-monsoon-series-gp2-2026",
      "ne-monsoon-series-gp3-2026",
    ]);
    // GP1 has 20 races; 2025 GP2 (20 races) must not leak in
    expect(res.totalRacesCompleted).toBe(20);
    expect(res.rounds.find((r) => r.id.includes("2025"))).toBeUndefined();
  });
});

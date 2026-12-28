import { describe, expect, it } from "vitest";
import {
  X15_INDEX_BETA_NOTICE,
  X15_RANKING_LADDERS,
  calculateX15EventScore,
  calculateX15EventStrength,
  calculateX15FinishFactor,
  calculateX15RecencyWeight,
  computeX15RiderIndex,
  computeX15SeasonTourStanding,
  isAllDnsOrDnc,
  normalizeX15Ladder,
  reindexDivisionStarters,
  unifyGoldSilverFleets,
  type X15RiderEventResult,
} from "./x15Ranking";

describe("x15Ranking v1.0 (X-15 Performance Index)", () => {
  describe("1. Equipment-Aligned 4 Ladders & Division Mapping", () => {
    it("defines exactly 4 equipment-aligned ladders", () => {
      expect(X15_RANKING_LADDERS.map((d) => d.key)).toEqual([
        "senior-men",
        "women",
        "youth",
        "junior",
      ]);
    });

    it("maps Ibiza Worlds and Asian Cup divisions cleanly without merging U17 into Senior Women", () => {
      expect(normalizeX15Ladder("Senior Men")).toBe("senior-men");
      expect(normalizeX15Ladder("Senior Men Gold")).toBe("senior-men");
      expect(normalizeX15Ladder("Senior Men Silver")).toBe("senior-men");

      expect(normalizeX15Ladder("Senior Women")).toBe("women");
      expect(normalizeX15Ladder("U19 and U17 Women")).toBe("women");

      expect(normalizeX15Ladder("U19 and U17 Men")).toBe("youth");
      expect(normalizeX15Ladder("U19")).toBe("youth");
      expect(normalizeX15Ladder("U17")).toBe("youth");

      expect(normalizeX15Ladder("U15 and U13")).toBe("junior");
      expect(normalizeX15Ladder("Junior")).toBe("junior");

      expect(normalizeX15Ladder("Open Mixed Foil")).toBeNull();
      expect(normalizeX15Ladder(null)).toBeNull();
    });
  });

  describe("2. Valid Starters & Gold/Silver Fleet Unification", () => {
    it("excludes all-DNS/DNC riders from N while retaining race-level penalties (UFD/DSQ/DNF)", () => {
      expect(isAllDnsOrDnc([{ code: "DNC" }, { code: "DNS" }])).toBe(true);
      expect(isAllDnsOrDnc([{ code: "UFD" }, { code: "DNC" }])).toBe(false);

      const entries = [
        { officialRank: 1, name: "A", races: [{ score: 1 }] },
        { officialRank: 2, name: "B", races: [{ score: 8, code: "UFD" }, { score: 2 }] },
        { officialRank: 3, name: "Ghost", races: [{ score: 8, code: "DNC" }, { score: 8, code: "DNC" }] },
        { officialRank: 4, name: "DGM", races: [{ score: 8, code: "DGM" }], seriesDisqualification: true },
      ];
      const { validStartersCount, reindexed } = reindexDivisionStarters(entries);
      expect(validStartersCount).toBe(2);
      expect(reindexed[0].reindexedPlace).toBe(1);
      expect(reindexed[1].reindexedPlace).toBe(2);
      expect(reindexed[2].isValidStarter).toBe(false);
      expect(reindexed[3].heldForReview).toBe(true);
    });

    it("unifies Gold and Silver fleets with Gold ranked 1..N_gold followed by Silver", () => {
      const gold = [
        { officialRank: 1, name: "Rafferty", races: [{ score: 1 }] },
        { officialRank: 2, name: "Henry", races: [{ score: 2 }] },
      ];
      const silver = [
        { officialRank: 1, name: "Ryusai", races: [{ score: 1 }] },
        { officialRank: 2, name: "Ghost", races: [{ score: 16, code: "DNC" }] },
        { officialRank: 3, name: "Koji", races: [{ score: 2 }] },
      ];
      const unified = unifyGoldSilverFleets(gold, silver);
      expect(unified.goldValidCount).toBe(2);
      expect(unified.silverValidCount).toBe(2);
      expect(unified.validStartersCount).toBe(4);
      expect(unified.reindexed.find((r) => r.record.name === "Ryusai")?.reindexedPlace).toBe(3);
      expect(unified.reindexed.find((r) => r.record.name === "Koji")?.reindexedPlace).toBe(4);
      expect(unified.reindexed.find((r) => r.record.name === "Ghost")?.reindexedPlace).toBeNull();
    });
  });

  describe("3. Dynamic Event Strength & Top-Heavy Finish Curve", () => {
    it("computes Event Strength from Tier Floor + Fleet Depth + Nations + Field Quality", () => {
      const ibizaMen = calculateX15EventStrength({
        category: "world-championship",
        validStarters: 37,
        nationsCount: 14,
        completedRaces: 2,
      });
      expect(ibizaMen.isScoring).toBe(true);
      expect(ibizaMen.tierFloor).toBe(600);
      expect(ibizaMen.fleetDepthBonus).toBe(250);
      expect(ibizaMen.nationsBonus).toBe(50);
      expect(ibizaMen.eventStrength).toBe(900);

      // Bridge riders from Ibiza lift Asian Cup Senior Men via Field Quality Bonus
      const asianCupMen = calculateX15EventStrength({
        category: "continental-championship",
        validStarters: 22,
        nationsCount: 7,
        completedRaces: 4,
        attendeePriorIndexes: [450, 409, 296],
      });
      expect(asianCupMen.tierFloor).toBe(400);
      expect(asianCupMen.fieldQualityBonus).toBeGreaterThan(60);
      expect(asianCupMen.eventStrength).toBeGreaterThan(700);
    });

    it("returns 0 Event Strength for non-scoring, <3 starters, or insufficient races", () => {
      expect(
        calculateX15EventStrength({
          category: "class-circuit-open",
          validStarters: 2,
          nationsCount: 2,
          completedRaces: 4,
        }).isScoring,
      ).toBe(false);

      expect(
        calculateX15EventStrength({
          category: "class-circuit-open",
          validStarters: 12,
          nationsCount: 3,
          completedRaces: 2, // Open requires >= 3 races
        }).isScoring,
      ).toBe(false);
    });

    it("applies a top-heavy finish curve where podium gaps exceed back-of-fleet gaps", () => {
      const f1 = calculateX15FinishFactor(1, 22);
      const f2 = calculateX15FinishFactor(2, 22);
      const f21 = calculateX15FinishFactor(21, 22);
      const f22 = calculateX15FinishFactor(22, 22);

      expect(f1).toBeCloseTo(1.0, 5);
      expect(f22).toBeCloseTo(0.15, 5);
      expect(f1 - f2).toBeGreaterThan(f21 - f22);

      expect(
        calculateX15EventScore({ eventStrength: 900, place: 1, validStarters: 37 }),
      ).toBe(900);
      expect(
        calculateX15EventScore({
          eventStrength: 900,
          place: 1,
          validStarters: 37,
          didStartAtLeastOneRace: false,
        }),
      ).toBe(0);
    });
  });

  describe("4. Smooth Rolling Time Decay", () => {
    it("holds 100% weight for 12m then decays smoothly to 0% over months 12–18 for standard events", () => {
      expect(calculateX15RecencyWeight("2026-12-20", "2027-12-20", "continental-championship")).toBe(1);
      const midDecay = calculateX15RecencyWeight("2026-12-20", "2028-03-21", "continental-championship");
      expect(midDecay).toBeGreaterThan(0.45);
      expect(midDecay).toBeLessThan(0.55);
      expect(calculateX15RecencyWeight("2026-12-20", "2028-06-25", "continental-championship")).toBe(0);
    });

    it("holds 100% weight for 18m then decays smoothly to 0% over months 18–24 for Worlds", () => {
      expect(calculateX15RecencyWeight("2026-11-08", "2028-05-01", "world-championship")).toBe(1);
      const lateDecay = calculateX15RecencyWeight("2026-11-08", "2028-08-08", "world-championship");
      expect(lateDecay).toBeGreaterThan(0.4);
      expect(lateDecay).toBeLessThan(0.6);
      expect(calculateX15RecencyWeight("2026-11-08", "2028-11-10", "world-championship")).toBe(0);
    });
  });

  describe("5. Peak-Anchored Best-3 Weighted Average (Real Worlds + Asian Cup Scenarios)", () => {
    const mk = (overrides: Partial<X15RiderEventResult>): X15RiderEventResult => ({
      eventId: "ev-1",
      eventSlug: "ev-1",
      eventName: "Event",
      ladder: "senior-men",
      eventEndDate: "2026-11-08",
      category: "world-championship",
      eventStrength: 900,
      rawScore: 900,
      reindexedPlace: 1,
      officialPlace: 1,
      validStarters: 37,
      ...overrides,
    });

    it("keeps a 1-event World Champion above a 2-event mid-pack Worlds + regional top-4 rider", () => {
      const kamil = computeX15RiderIndex(
        [mk({ eventSlug: "ibiza-2026", rawScore: 900, reindexedPlace: 1 })],
        "2026-12-21",
        "senior-men",
      );
      const eraLin = computeX15RiderIndex(
        [
          mk({ eventSlug: "ibiza-2026", rawScore: 348.8, reindexedPlace: 23 }),
          mk({
            eventSlug: "asian-cup-2026",
            eventEndDate: "2026-12-20",
            category: "continental-championship",
            eventStrength: 698.7,
            rawScore: 587.1,
            reindexedPlace: 4,
            validStarters: 22,
          }),
        ],
        "2026-12-21",
        "senior-men",
      );

      expect(kamil.isSingleEventDiscounted).toBe(true);
      expect(kamil.indexScore).toBe(765);
      expect(eraLin.isSingleEventDiscounted).toBe(false);
      expect(eraLin.indexScore).toBe(491.8);
      expect(kamil.indexScore).toBeGreaterThan(eraLin.indexScore);
      expect(kamil.betaNotice).toBe(X15_INDEX_BETA_NOTICE);
      expect(kamil.betaNotice).not.toMatch(/beta/i);
    });

    it("weights Best 3 as 50% / 30% / 20% and excludes a 4th weaker event", () => {
      const rider = computeX15RiderIndex(
        [
          mk({ eventId: "1", eventSlug: "e1", category: "continental-championship", eventEndDate: "2027-01-31", rawScore: 700 }),
          mk({ eventId: "2", eventSlug: "e2", category: "class-circuit-open", eventEndDate: "2027-02-20", rawScore: 600 }),
          mk({ eventId: "3", eventSlug: "e3", category: "class-circuit-open", eventEndDate: "2027-05-15", rawScore: 500 }),
          mk({ eventId: "4", eventSlug: "e4", category: "class-circuit-open", eventEndDate: "2027-06-20", rawScore: 400 }),
        ],
        "2027-07-01",
        "senior-men",
      );

      // 0.50*700 + 0.30*600 + 0.20*500 = 350 + 180 + 100 = 630
      expect(rider.eventsCounted).toBe(3);
      expect(rider.indexScore).toBe(630);
      expect(rider.excludedEvents).toHaveLength(1);
      expect(rider.excludedEvents[0].reason).toBe("outside-top-3");
    });

    it("replaces a rider's prior Worlds result when they compete in a subsequent valid Worlds", () => {
      const rider = computeX15RiderIndex(
        [
          mk({ eventId: "w26", eventSlug: "worlds-2026", eventEndDate: "2026-11-08", rawScore: 900 }),
          mk({ eventId: "w27", eventSlug: "worlds-2027", eventEndDate: "2027-10-20", rawScore: 700 }),
        ],
        "2027-11-01",
        "senior-men",
      );

      expect(rider.eventsCounted).toBe(1);
      expect(rider.countedEvents[0].result.eventSlug).toBe("worlds-2027");
      expect(rider.indexScore).toBe(595); // 0.85 * 700
      expect(rider.excludedEvents[0].reason).toBe("replaced-by-subsequent-worlds");
    });
  });

  describe("6. Companion Calendar-Year Season Tour Standings", () => {
    it("sums only best 4 events from the target calendar year", () => {
      const events: X15RiderEventResult[] = [
        {
          eventId: "26",
          eventSlug: "asian-cup-2026",
          eventName: "Asian Cup 2026",
          ladder: "senior-men",
          eventEndDate: "2026-12-20",
          category: "continental-championship",
          eventStrength: 700,
          rawScore: 700,
          reindexedPlace: 1,
          officialPlace: 1,
          validStarters: 22,
        },
        ...[500, 480, 460, 440, 300].map((score, i) => ({
          eventId: `27-${i}`,
          eventSlug: `stop-2027-${i}`,
          eventName: `Stop ${i + 1}`,
          ladder: "senior-men" as const,
          eventEndDate: `2027-0${i + 1}-15`,
          category: "class-circuit-open" as const,
          eventStrength: 500,
          rawScore: score,
          reindexedPlace: 1,
          officialPlace: 1,
          validStarters: 15,
        })),
      ];

      const tour2027 = computeX15SeasonTourStanding(events, 2027, "senior-men");
      expect(tour2027.eventsCounted).toBe(4);
      expect(tour2027.totalPoints).toBe(1880); // 500 + 480 + 460 + 440
      expect(tour2027.uncountedEvents).toHaveLength(1);
    });
  });
});

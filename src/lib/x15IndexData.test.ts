import { describe, expect, it } from "vitest";
import {
  buildX15PerformanceIndexSnapshot,
  classifyX15EventCategory,
  type X15IndexSourceSheet,
} from "./x15IndexData";

describe("x15IndexData", () => {
  it("classifies World, Youth World, Continental, Open, and Non-Scoring events", () => {
    expect(classifyX15EventCategory("x15-world-championships-2026", "X-15 World Championships 2026", "Senior Men")).toBe("world-championship");
    expect(classifyX15EventCategory("x15-world-championships-2026", "X-15 World Championships 2026", "U19 and U17 Men")).toBe("youth-world-championship");
    expect(classifyX15EventCategory("x15-asian-cup-2026", "X-15 Asian Cup 2026", "Senior Men Gold")).toBe("continental-championship");
    expect(classifyX15EventCategory("x15-emerging-nations-clinic-2026", "X-15 Clinic", "Senior Men")).toBe("non-scoring");
    expect(classifyX15EventCategory("singapore-open-2027", "46th Singapore Open", "Senior Men")).toBe("class-circuit-open");
  });

  it("unifies Gold + Silver fleets and propagates chronological Field Quality Bonus", () => {
    const sheets: X15IndexSourceSheet[] = [
      {
        regattaId: "r-w-sm",
        regattaSlug: "x15-worlds-2026-senior-men",
        regattaName: "Worlds Senior Men",
        eventId: "ev-worlds",
        eventSlug: "x15-world-championships-2026",
        eventName: "X-15 World Championships 2026",
        eventEndDate: "2026-11-08",
        division: "Senior Men",
        raceCount: 2,
        entries: [
          { sailorId: "s-kamil", name: "Kamil Manowiecki", handle: "kamil-x15", nationality: "POL", gender: "M", officialRank: 1, races: [{ score: 0.5, code: null }, { score: 0.5, code: null }] },
          { sailorId: "s-rafferty", name: "Rafferty Read", handle: "rafferty-x15", nationality: "GBR", gender: "M", officialRank: 2, races: [{ score: 1, code: null }, { score: 1, code: null }] },
          { sailorId: "s-henry", name: "Henry Myers", handle: "henry-x15", nationality: "AUS", gender: "M", officialRank: 3, races: [{ score: 1.5, code: null }, { score: 1.5, code: null }] },
        ],
      },
      {
        regattaId: "r-ac-gold",
        regattaSlug: "x15-asian-cup-2026-senior-men-gold",
        regattaName: "Asian Cup Gold",
        eventId: "ev-asian",
        eventSlug: "x15-asian-cup-2026",
        eventName: "X-15 Asian Cup 2026",
        eventEndDate: "2026-12-20",
        division: "Senior Men Gold",
        raceCount: 4,
        entries: [
          { sailorId: "s-rafferty", name: "Rafferty Read", handle: "rafferty-x15", nationality: "GBR", gender: "M", officialRank: 1, races: [{ score: 1, code: null }] },
          { sailorId: "s-henry", name: "Henry Myers", handle: "henry-x15", nationality: "AUS", gender: "M", officialRank: 2, races: [{ score: 2, code: null }] },
        ],
      },
      {
        regattaId: "r-ac-silver",
        regattaSlug: "x15-asian-cup-2026-senior-men-silver",
        regattaName: "Asian Cup Silver",
        eventId: "ev-asian",
        eventSlug: "x15-asian-cup-2026",
        eventName: "X-15 Asian Cup 2026",
        eventEndDate: "2026-12-20",
        division: "Senior Men Silver",
        raceCount: 4,
        entries: [
          { sailorId: "s-ryusai", name: "Ryusai Hatano", handle: "ryusai-x15", nationality: "JPN", gender: "M", officialRank: 1, races: [{ score: 1, code: null }] },
          { sailorId: "s-ghost", name: "Ghost", handle: "ghost-x15", nationality: "THA", gender: "M", officialRank: 2, races: [{ score: 16, code: "DNC" }] },
        ],
      },
    ];

    const snapshot = buildX15PerformanceIndexSnapshot(sheets, "2026-12-22");
    expect(snapshot.totalEvents).toBe(2);
    expect(snapshot.totalSheets).toBe(3);

    const asianEv = snapshot.events.find((e) => e.eventSlug === "x15-asian-cup-2026");
    expect(asianEv).toBeDefined();
    expect(asianEv!.validStarters).toBe(3); // 2 Gold + 1 valid Silver (Ghost excluded)
    expect(asianEv!.fieldQualityBonus).toBeGreaterThan(0); // Seeded by Rafferty + Henry from Worlds!

    const seniorMen = snapshot.ladders["senior-men"];
    expect(seniorMen.map((r) => r.name)).not.toContain("Ghost");
    const ryusai = seniorMen.find((r) => r.sailorId === "s-ryusai");
    expect(ryusai?.countedEvents[0].reindexedPlace).toBe(3);
    expect(ryusai?.countedEvents[0].fleet).toBe("Silver");
  });
});

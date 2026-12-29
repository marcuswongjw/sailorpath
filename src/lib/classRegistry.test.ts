import { describe, expect, it } from "vitest";
import {
  canonicalBoatClass,
  publishedResultClasses,
  publishedResultClassSummaries,
  matchesSailingClass,
  requiresExplicitImportMetadata,
  resolveSailingClass,
  supportsNationalRanking,
} from "./classRegistry";

describe("classRegistry", () => {
  it("counts published result classes independently of featured hubs", () => {
    const rows = ["Windfoil", "WindFoil", "Windsurfing", "Windsurfing LT", "Wingfoil", "WingFoil", "iQFOiL", "29er", "420"]
      .map((boatClass) => ({boatClass, raceCount: 3, totalFleetSize: 10}));
    expect(publishedResultClasses([...rows, {boatClass: "Future class", raceCount: 0, totalFleetSize: 0}]))
      .toEqual(["29er", "420", "iQFOiL", "Windfoil", "Windsurfing", "Windsurfing LT", "WingFoil"].sort((a,b) => a.localeCompare(b)));
  });
  it("summarises published sheet counts and the latest scored date per class", () => {
    expect(publishedResultClassSummaries([
      { boatClass: "Optimist", raceCount: 6, totalFleetSize: 78, date: "2026-10-03", endDate: "2026-10-04" },
      { boatClass: "Optimist", raceCount: 8, totalFleetSize: 53, date: "2026-09-26" },
      { boatClass: "iQFoil", raceCount: 12, totalFleetSize: 8, date: "2026-09-06" },
      { boatClass: "iQFOiL", raceCount: 5, totalFleetSize: 2, date: "2026-03-14" },
      { boatClass: "Optimist", raceCount: 0, totalFleetSize: 10, date: "2026-12-01" },
    ])).toEqual([
      { name: "iQFOiL", sheetCount: 2, latestDate: "2026-09-06" },
      { name: "Optimist", sheetCount: 2, latestDate: "2026-10-04" },
    ]);
  });
  it("normalizes approved aliases without merging board disciplines", () => {
    expect(canonicalBoatClass("Laser 4.7")).toBe("ILCA 4");
    expect(canonicalBoatClass("Laser Radial")).toBe("ILCA 6");
    expect(canonicalBoatClass("Laser Standard")).toBe("ILCA 7");
    expect(canonicalBoatClass("iQFoil")).toBe("iQFOiL");
    expect(canonicalBoatClass("Wing Foil")).toBe("WingFoil");
    expect(canonicalBoatClass("T293")).toBe("Techno 293");

    expect(resolveSailingClass("Windfoil")?.key).toBe("windfoil");
    expect(resolveSailingClass("Windsurfing LT")?.key).toBe("windsurfing-lt");
    expect(resolveSailingClass("Windfoil")?.key).not.toBe("wingfoil");
    expect(resolveSailingClass("iQFOiL")?.key).not.toBe("wingfoil");
    expect(resolveSailingClass("Techno 293")?.key).not.toBe("iqfoil");
    expect(resolveSailingClass("49erFX")?.key).toBe("49erfx");
    expect(resolveSailingClass("49er")?.key).toBe("49er");
    expect(canonicalBoatClass("49erfx")).toBe("49erFX");
    expect(canonicalBoatClass("49er")).toBe("49er");
  });

  it("keeps ranking policy limited to the implemented classes", () => {
    expect(supportsNationalRanking("Optimist")).toBe(true);
    expect(supportsNationalRanking("ILCA 4")).toBe(true);
    expect(supportsNationalRanking("ILCA 6")).toBe(true);
    for (const boatClass of ["ILCA 7", "iQFOiL", "WingFoil", "Techno 293", "49er", "49erFX"]) {
      expect(supportsNationalRanking(boatClass)).toBe(false);
      expect(requiresExplicitImportMetadata(boatClass)).toBe(true);
    }
  });

  it("matches public filters only to the intended class", () => {
    expect(matchesSailingClass("iQ Foil", "iqfoil")).toBe(true);
    expect(matchesSailingClass("WingFoil", "iqfoil")).toBe(false);
    expect(matchesSailingClass("Windsurfing", "wingfoil")).toBe(false);
    expect(matchesSailingClass("Laser 4.7", "ilca")).toBe(true);
  });
});

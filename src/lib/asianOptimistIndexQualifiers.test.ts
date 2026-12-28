import { describe, expect, it } from "vitest";
import {
  ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS,
  formatAsianIndexDateRange,
} from "@/lib/asianOptimistIndexQualifiers";

describe("Asian Optimist Index 2026 qualifier ledger", () => {
  it("keeps verified regional and national championship inputs", () => {
    expect(ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS).toHaveLength(16);
    expect(
      ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.filter(
        (qualifier) => !qualifier.usesSailorPathResults
      )
    ).toHaveLength(2);
    expect(
      ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.filter(
        (qualifier) => qualifier.usesSailorPathResults
      )
    ).toHaveLength(14);
    expect(
      ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.map(
        (qualifier) => qualifier.resultCount
      )
    ).toEqual([284, 292, 99, 59, 106, 65, 83, 77, 58, 90, 86, 135, 59, 72, 32, 38]);
    expect(ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.some((q) => q.id.startsWith("asaf-cup"))).toBe(false);
    expect(
      ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.find(
        (qualifier) => qualifier.id === "eastern-seaboard-regatta-2026"
      )
    ).toMatchObject({
      hostCountry: "Thailand",
      resultStatus: "verified",
      sailorPathRegattaSlug: "eastern-seaboard-regatta-2026",
      startDate: "2026-10-28",
      endDate: "2026-11-01",
      resultCount: 135,
    });
    expect(
      ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.find(
        (qualifier) => qualifier.id === "phuket-kings-cup-2026-optimist"
      )
    ).toMatchObject({
      hostCountry: "Thailand",
      resultStatus: "verified",
      sailorPathRegattaSlug: "phuket-kings-cup-2026-optimist",
      startDate: "2026-12-07",
      endDate: "2026-12-10",
      resultCount: 59,
      grade: 75,
    });
  });

  it("renders inclusive source dates in a stable, timezone-safe form", () => {
    expect(formatAsianIndexDateRange("2026-02-08", "2026-02-12")).toBe(
      "8 Feb 2026–12 Feb 2026"
    );
    expect(formatAsianIndexDateRange("2026-03-14", "2026-03-14")).toBe(
      "14 Mar 2026"
    );
  });
});

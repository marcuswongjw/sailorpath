import { describe, expect, it } from "vitest";
import type { RegattaRecord } from "@/lib/ranking";
import { asianIndexCanonicalResultsHref, asianIndexResultsHref } from "./asianOptimistIndexResultsHref";

function row(
  partial: Pick<RegattaRecord, "slug" | "name" | "date"> & Partial<RegattaRecord>
): RegattaRecord {
  return {
    id: partial.slug,
    boatClass: "Optimist",
    totalFleetSize: 40,
    ...partial,
  };
}

describe("Asian Optimist Index result URLs", () => {
  it("converts hub fleet queries to canonical sheet paths", () => {
    expect(asianIndexCanonicalResultsHref("/regattas/snsc-2026?fleet=optimist-gold")).toBe(
      "/regattas/snsc-2026/results/optimist-gold"
    );
    expect(asianIndexCanonicalResultsHref("/regattas/2026-optimist-world-championship")).toBe(
      "/regattas/2026-optimist-world-championship"
    );
  });

  it("links registered Index sheets to the canonical event hub", () => {
    expect(asianIndexResultsHref("singapore-national-sailing-championships-2026-gold")).toBe(
      "/regattas/snsc-2026/results/optimist-gold"
    );
    expect(asianIndexResultsHref("sysc-2026-gold")).toBe("/regattas/sysc-2026/results/optimist-gold");
  });

  it("uses published event slugs for grouped championship sheets", () => {
    const published = [
      row({
        slug: "2026-optimist-world-championship-overall",
        name: "2026 Optimist World Championship",
        date: "2026-06-18",
        eventSlug: "2026-optimist-world-championship",
      }),
    ];

    expect(asianIndexResultsHref("2026-optimist-world-championship-overall", published)).toBe(
      "/regattas/2026-optimist-world-championship/results/optimist"
    );
  });

  it("keeps the class scorecard URL when no hub can be resolved", () => {
    expect(asianIndexResultsHref("test-silver-scorecard")).toBe(
      "/sg/optimist/regattas/test-silver-scorecard"
    );
  });
});

import { describe, expect, it } from "vitest";
import {
  ILCA4_2027_SERIES,
  ILCA6_2027_SERIES,
  matchIlcaSelectionEvents,
} from "./ilca2027Selection";

describe("2027 ILCA 4 and ILCA 6 selection event matching", () => {
  it("matches 2027 ILCA 4 and ILCA 6 regattas strictly by boat class and year", () => {
    const regattas = [
      {
        id: "safyc-ilca4-2027",
        slug: "23rd-safyc-2027-ilca4",
        name: "23rd SAFYC Regatta 2027 — ILCA 4",
        boatClass: "ILCA 4",
        division: "Open",
        date: "2027-01-30",
        totalFleetSize: 38,
        raceCount: 6,
      },
      {
        id: "safyc-ilca6-2027",
        slug: "23rd-safyc-2027-ilca6",
        name: "23rd SAFYC Regatta 2027 — ILCA 6",
        boatClass: "ILCA 6",
        division: "Open",
        date: "2027-01-30",
        totalFleetSize: 18,
        raceCount: 6,
      },
      {
        id: "safyc-ilca4-2026",
        slug: "22nd-safyc-2026-ilca4",
        name: "22nd SAFYC Regatta 2026 — ILCA 4",
        boatClass: "ILCA 4",
        division: "Open",
        date: "2026-01-31",
        totalFleetSize: 40,
        raceCount: 6,
      },
    ];

    const ilca4Langkawi = matchIlcaSelectionEvents(
      regattas,
      "ILCA 4",
      ILCA4_2027_SERIES[0].events
    );
    expect(ilca4Langkawi[0]?.matched).toBe(true);
    expect(ilca4Langkawi[0]?.regatta?.id).toBe("safyc-ilca4-2027");
    expect(ilca4Langkawi[1]?.matched).toBe(false);

    const ilca6Langkawi = matchIlcaSelectionEvents(
      regattas,
      "ILCA 6",
      ILCA6_2027_SERIES[0].events
    );
    expect(ilca6Langkawi[0]?.matched).toBe(true);
    expect(ilca6Langkawi[0]?.regatta?.id).toBe("safyc-ilca6-2027");
    expect(ilca6Langkawi[1]?.matched).toBe(false);
  });
});

import { describe, expect, it } from "vitest";
import type { RegattaRecord } from "@/lib/ranking";
import { defaultEventFleetKey, getRegattaEvent, getSliceResultAvailability, resolveEventSlices } from "@/lib/regattaEvents";
import {
  eventHubCategoryLabel,
  eventHubSplitLabel,
  groupEventHubCategoryTabs,
  groupedHubForSlug,
  hubHrefForClassSlug,
  isWingfoilBoatClass,
  regattaGroupKey,
  savedEventHubForSlug,
  withPublishedEventSlices,
  x15DivisionLabel,
} from "./regattaEventGroups";

function row(
  partial: Pick<RegattaRecord, "slug" | "name" | "date"> &
    Partial<RegattaRecord>
): RegattaRecord {
  return {
    id: partial.slug,
    boatClass: "Optimist",
    totalFleetSize: 40,
    ...partial,
  };
}

describe("distinct official fleets and disciplines", () => {
  it("adds saved classes missing from an older registered event", () => {
    const event = getRegattaEvent("pulau-ujong-regatta-2026")!;
    const sheets = ["29er", "Techno 293", "iQFOiL"].map((boatClass) => row({
      slug: `pulau-ujong-2026-${boatClass.toLowerCase().replace(/ /g, "")}`,
      name: `Pulau Ujong 2026 (${boatClass})`, date: "2026-02-21", boatClass,
      division: "Open", raceCount: 8, eventSlug: event.slug,
    }));
    const enriched = withPublishedEventSlices(event, sheets);
    expect(enriched.noticeOfRaceUrl).toBe(event.noticeOfRaceUrl);
    for (const sheet of sheets) {
      const hub = savedEventHubForSlug(sheet.slug, sheets)!;
      expect(resolveEventSlices(hub.event, sheets).find((slice) => slice.def.key === hub.fleetKey)?.regatta?.id).toBe(sheet.id);
    }
  });

  it("keeps each Youth Worlds class and gender sheet separately reachable", () => {
    const sheets = ["ILCA 6", "29er", "420", "iQFOiL"].flatMap((boatClass) =>
      ["Boys", "Girls"].map((division) => row({
        slug: `selection-${boatClass.toLowerCase().replace(/ /g, "")}-${division.toLowerCase()}`,
        name: `Selection 2026 — ${boatClass} ${division}`, date: "2026-10-31",
        eventSlug: "selection-2026", eventName: "Selection 2026", boatClass, division,
        raceCount: 10, totalFleetSize: division === "Boys" ? 17 : 5,
      })));
    for (const sheet of sheets) {
      const hub = savedEventHubForSlug(sheet.slug, sheets)!;
      expect(hub.event.slices).toHaveLength(8);
      const active = resolveEventSlices(hub.event, sheets).find((slice) => slice.def.key === hub.fleetKey);
      expect(active?.regatta?.id).toBe(sheet.id);
      expect(active?.def.label).toBe(`${sheet.boatClass} ${sheet.division}`);
    }
  });

  it("keeps all three Botchan Optimist classes beside ILCA 4", () => {
    const sheets = ["Class A", "Class B", "Class C"].map((division) => row({
      slug: `botchan-2026-${division.toLowerCase().replace(/ /g, "-")}`,
      name: `Botchan 2026 — Optimist ${division}`, date: "2026-10-31",
      division, eventSlug: "botchan-2026", eventName: "Botchan 2026", raceCount: 6,
    }));
    sheets.push(row({ slug: "botchan-2026-ilca4", name: "Botchan 2026 — ILCA 4",
      date: "2026-10-31", boatClass: "ILCA 4", division: "Open", eventSlug: "botchan-2026" }));
    for (const sheet of sheets) {
      const hub = savedEventHubForSlug(sheet.slug, sheets)!;
      expect(hub.event.slices).toHaveLength(4);
      expect(resolveEventSlices(hub.event, sheets).find((slice) => slice.def.key === hub.fleetKey)?.regatta?.id).toBe(sheet.id);
    }
  });

  it("does not let the 29er slice claim a Techno 293 sheet", () => {
    const event = getRegattaEvent("nsc-cup-2-2025")!;
    const sheet = row({ slug: "nsc-cup-2-2025-techno-293", name: "NSC Cup 2 2025 (Techno 293)",
      date: "2025-05-31", boatClass: "Techno 293", division: "Open", raceCount: 8, eventSlug: event.slug });
    const slices = resolveEventSlices(event, [sheet]);
    expect(slices.find((slice) => slice.def.key === "29er")?.regatta).toBeNull();
    expect(slices.find((slice) => slice.def.key === "techno-293")?.regatta?.id).toBe(sheet.id);
  });
  it.each([true, false])("preserves both Class A and Class B (saved event: %s)", (saved) => {
    const sheets = [
      row({ slug: "east-japan-2026-class-a", name: "East Japan 2026 (Class A)", date: "2026-08-21", division: "Class A", raceCount: 7, totalFleetSize: 87 }),
      row({ slug: "east-japan-2026-class-b", name: "East Japan 2026 (Class B)", date: "2026-08-21", division: "Class B", raceCount: 13, totalFleetSize: 22 }),
    ].map((sheet) => ({ ...sheet, ...(saved ? { eventSlug: "east-japan-2026", eventName: "East Japan 2026" } : {}) }));
    for (const [index, sheet] of sheets.entries()) {
      const hub = saved ? savedEventHubForSlug(sheet.slug, sheets)! : groupedHubForSlug(sheet.slug, sheets)!;
      expect(hub.event.slices.map((slice) => slice.key)).toEqual(["optimist-class-a", "optimist-class-b"]);
      expect(hub.fleetKey).toBe(index === 0 ? "optimist-class-a" : "optimist-class-b");
      const selected = resolveEventSlices(hub.event, sheets).find((slice) => slice.def.key === hub.fleetKey);
      expect(selected?.regatta?.id).toBe(sheet.id);
      expect(selected?.regatta?.totalFleetSize).toBe(sheet.totalFleetSize);
      expect(selected?.regatta?.raceCount).toBe(sheet.raceCount);
    }
  });

  it("keeps 29er, Windfoil and Windsurfing LT accessible beside dinghies", () => {
    const sheets = [
      ["optimist-gold", "Optimist", "Gold"], ["29er", "29er", "Open"],
      ["windfoil", "WindFoil", "Open"], ["windsurfing-lt", "Windsurfing LT", "Open"],
    ].map(([key, boatClass, division]) => row({ slug: `snsc-2024-${key}`, name: `SNSC 2024 (${boatClass})`,
      date: "2024-08-31", boatClass, division, eventSlug: "snsc-2024", eventName: "SNSC 2024", raceCount: 5 }));
    for (const sheet of sheets) {
      const hub = savedEventHubForSlug(sheet.slug, sheets)!;
      expect(resolveEventSlices(hub.event, sheets).find((slice) => slice.def.key === hub.fleetKey)?.regatta?.id).toBe(sheet.id);
      expect(hubHrefForClassSlug(sheet.slug, sheets)).toBe(`/regattas/snsc-2024?fleet=${sheet.slug.slice("snsc-2024-".length)}`);
    }
  });

  it("an exact sheet wins over a fuller same-class fallback", () => {
    const sheets = [
      row({ slug: "event-selected", name: "Selected", date: "2026-08-21", eventSlug: "event", raceCount: 7 }),
      row({ slug: "event-other", name: "Other", date: "2026-08-21", eventSlug: "event", raceCount: 13 }),
    ];
    const event = { slug: "event", name: "Event", shortName: "Event", datesText: "", venue: "", organizer: "",
      slices: [{ key: "optimist", label: "Optimist", series: "optimist" as const, slugIncludes: ["event-selected"] }] };
    expect(resolveEventSlices(event, sheets)[0].regatta?.slug).toBe("event-selected");
  });
});

describe("official Optimist development fleets", () => {
  it("keeps Newborn results discoverable beside the main Optimist fleet and ILCA classes", () => {
    const sheets = [
      row({ slug: "boat-club-88-2026-optimist", name: "Boat Club 88 2026 — Optimist", date: "2026-08-08", division: "Open", raceCount: 6, totalFleetSize: 24 }),
      row({ slug: "boat-club-88-2026-newborn", name: "Boat Club 88 2026 — Optimist Newborn", date: "2026-08-08", division: "Newborn", raceCount: 4, totalFleetSize: 10 }),
      row({ slug: "boat-club-88-2026-ilca4", name: "Boat Club 88 2026 — ILCA 4", date: "2026-08-08", boatClass: "ILCA 4", division: "Open", raceCount: 6, totalFleetSize: 4 }),
    ].map((sheet) => ({ ...sheet, eventSlug: "boat-club-88-2026", eventName: "Boat Club 88 2026" }));
    const hub = savedEventHubForSlug("boat-club-88-2026", sheets)!;
    expect(hub.event.slices.map((slice) => slice.key)).toEqual(["optimist", "optimist-newborn", "ilca-4"]);
    expect(defaultEventFleetKey(hub.event, resolveEventSlices(hub.event, sheets))).toBe("optimist");
    const selected = resolveEventSlices(hub.event, sheets).find((slice) => slice.def.key === "optimist-newborn");
    expect(selected?.regatta?.slug).toBe("boat-club-88-2026-newborn");
    expect(savedEventHubForSlug("boat-club-88-2026-newborn", sheets)?.fleetKey).toBe("optimist-newborn");
  });

  const published = ["Main", "Intermediate", "Green"].map((division) => row({
    slug: `hong-kong-race-week-2026-optimist-${division.toLowerCase()}`,
    name: `Hong Kong Race Week 2026 (Optimist ${division})`,
    date: "2026-01-27",
    endDate: "2026-02-01",
    division,
    eventSlug: "hong-kong-race-week-2026",
    eventName: "Hong Kong Race Week 2026",
    countsForRanking: false,
    scheduleNotes: "Results are provisional as of 16:35 on February 1, 2026. Official source status retained.",
    raceCount: division === "Main" ? 9 : 8,
    totalFleetSize: division === "Main" ? 77 : division === "Intermediate" ? 37 : 34,
  }));

  it("keeps all three official standings in the saved event hub", () => {
    const hub = savedEventHubForSlug("hong-kong-race-week-2026", published);
    expect(hub?.event.slices.map((slice) => [slice.key, slice.label])).toEqual([
      ["optimist-main", "Optimist Main"],
      ["optimist-intermediate", "Optimist Intermediate"],
      ["optimist-green", "Optimist Green"],
    ]);
    for (const sheet of published) {
      const direct = savedEventHubForSlug(sheet.slug, published);
      const expectedKey = `optimist-${sheet.division?.toLowerCase()}`;
      expect(direct?.fleetKey).toBe(expectedKey);
      const slices = resolveEventSlices(direct!.event, published);
      const matching = slices.find((slice) => slice.def.key === expectedKey);
      expect(matching?.regatta?.slug).toBe(sheet.slug);
      expect(getSliceResultAvailability(matching!).status).toBe("provisional");
    }
  });

  it("keeps the same fleets separate when no parent event was saved", () => {
    const unlinked = published.map((sheet) => ({ ...sheet, eventSlug: undefined, eventName: undefined }));
    const hub = groupedHubForSlug(unlinked[0].slug, unlinked);
    expect(hub?.event.slices.map((slice) => slice.key)).toEqual([
      "optimist-main", "optimist-intermediate", "optimist-green",
    ]);
  });
});

describe("Optimist Boys and Girls standings", () => {
  const published = ["Boys", "Girls"].map((division) => row({
    slug: `2026-optimist-european-championship-${division.toLowerCase()}`,
    name: `2026 Optimist European Championship (Optimist ${division})`,
    date: "2026-07-24",
    endDate: "2026-07-31",
    division,
    raceCount: 8,
    totalFleetSize: division === "Boys" ? 170 : 122,
    eventSlug: "2026-optimist-european-championship",
    eventName: "2026 Optimist European Championship",
  }));

  it("keeps the two overall standings and their direct routes separate", () => {
    const hub = savedEventHubForSlug("2026-optimist-european-championship", published);
    expect(hub?.event.slices.map((slice) => [slice.key, slice.label])).toEqual([
      ["optimist-boys", "Optimist Boys"],
      ["optimist-girls", "Optimist Girls"],
    ]);
    for (const sheet of published) {
      const direct = savedEventHubForSlug(sheet.slug, published);
      const key = `optimist-${sheet.division?.toLowerCase()}`;
      expect(direct?.fleetKey).toBe(key);
      const selected = resolveEventSlices(direct!.event, published).find((slice) => slice.def.key === key);
      expect(selected?.regatta?.slug).toBe(sheet.slug);
      expect(selected?.regatta?.totalFleetSize).toBe(sheet.totalFleetSize);
      expect(hubHrefForClassSlug(sheet.slug, published)).toBe(`/regattas/2026-optimist-european-championship?fleet=${key}`);
    }
  });

  it("also preserves Boys and Girls when no parent event is saved", () => {
    const unlinked = published.map((sheet) => ({ ...sheet, eventSlug: undefined, eventName: undefined }));
    expect(groupedHubForSlug(unlinked[0].slug, unlinked)?.event.slices.map((slice) => slice.key)).toEqual([
      "optimist-boys", "optimist-girls",
    ]);
  });
});

describe("regattaGroupKey", () => {
  it("keeps March and July SAFYC apart and joins a gold/silver pair", () => {
    const march = regattaGroupKey({
      name: "SAFYC Gold (Mar 26)",
      date: "2026-03-28",
    });
    const july = regattaGroupKey({
      name: "SAFYC Gold (Jul 26)",
      date: "2026-07-04",
    });
    const julySilver = regattaGroupKey({
      name: "SAFYC Silver (Jul 26)",
      date: "2026-07-04",
    });
    expect(march).not.toBe(july);
    expect(july).toBe(julySilver);
  });
});

describe("groupedHubForSlug", () => {
  const published = [
    row({
      slug: "east-coast-gold-aug-25-2025-08-02",
      name: "East Coast Gold (Aug 25)",
      date: "2025-08-02",
      division: "Gold",
    }),
    row({
      slug: "east-coast-silver-aug-25-2025-08-02",
      name: "East Coast Silver (Aug 25)",
      date: "2025-08-02",
      division: "Silver",
    }),
    row({
      slug: "east-coast-ilca4-aug-25-2025-08-02",
      name: "East Coast ILCA4 (Aug 25)",
      date: "2025-08-02",
      boatClass: "ILCA 4",
    }),
    row({
      slug: "nsc-cup-1-gold-mar-25-2025-03-22",
      name: "NSC Cup 1 Gold (Mar 25)",
      date: "2025-03-22",
      division: "Gold",
    }),
    row({
      slug: "nsc-cup-1-silver-mar-25-2025-03-22",
      name: "NSC Cup 1 Silver (Mar 25)",
      date: "2025-03-22",
      division: "Silver",
    }),
    row({
      slug: "nsc-cup-2-gold-may-25-2025-05-31",
      name: "NSC Cup 2 Gold (May 25)",
      date: "2025-05-31",
      division: "Gold",
    }),
    row({
      slug: "cincapura-regatta-2026-gold",
      name: "Cincapura Regatta 2026 (Gold)",
      date: "2026-07-20",
      division: "Gold",
      raceCount: 3,
      totalFleetSize: 86,
    }),
  ];

  it("opens every class at a past regatta from one tabbed page", () => {
    const hub = groupedHubForSlug("east-coast-gold-aug-25-2025-08-02", published);
    expect(hub?.event.slug).toBe("east-coast-2025-08");
    expect(hub?.event.slices.map((slice) => slice.key)).toEqual([
      "optimist-gold",
      "optimist-silver",
      "ilca-4",
    ]);
    expect(hub?.fleetKey).toBe("optimist-gold");
    expect(groupedHubForSlug("east-coast-2025-08", published)?.fleetKey).toBeNull();
  });

  it("does not merge a later cup into an earlier one", () => {
    const hub = groupedHubForSlug("nsc-cup-1-gold-mar-25-2025-03-22", published);
    expect(hub?.event.slices.map((slice) => slice.label)).toEqual([
      "Optimist Gold",
      "Optimist Silver",
    ]);
    expect(groupedHubForSlug("nsc-cup-2-gold-may-25-2025-05-31", published)).toBeNull();
  });

  it("opens the main regatta slug onto the linked class sheets", () => {
    const published = [
      row({
        slug: "csc-silver-jan-25-2025-01-18",
        name: "CSC Optimist Championships 2025 (Optimist Silver)",
        date: "2025-01-18",
        endDate: "2025-01-19",
        division: "Silver",
        eventSlug: "csc-optimist-championships-2025",
        eventName: "CSC Optimist Championships 2025",
        venue: "Changi Sailing Club",
      }),
      row({
        slug: "csc-gold-jan-25-2025-01-25",
        name: "CSC Optimist Championships 2025 (Optimist Gold)",
        date: "2025-01-25",
        endDate: "2025-01-26",
        division: "Gold",
        eventSlug: "csc-optimist-championships-2025",
        eventName: "CSC Optimist Championships 2025",
        venue: "Changi Sailing Club",
      }),
    ];

    const hub = savedEventHubForSlug("csc-optimist-championships-2025", published);
    expect(hub?.event.name).toBe("CSC Optimist Championships 2025");
    expect(hub?.event.datesText).toBe("18 Jan 2025 – 26 Jan 2025");
    expect(hub?.event.slices.map((slice) => slice.key)).toEqual([
      "optimist-gold",
      "optimist-silver",
    ]);
    expect(savedEventHubForSlug("csc-silver-jan-25-2025-01-18", published)?.fleetKey).toBe(
      "optimist-silver"
    );
    expect(hubHrefForClassSlug("csc-gold-jan-25-2025-01-25", published)).toBe(
      "/regattas/csc-optimist-championships-2025?fleet=optimist-gold"
    );
  });

  it("opens the 21st SAFYC weekend on the sheets that have the race scores", () => {
    const published = [
      row({
        slug: "safyc-gold-feb-25-2025-02-15",
        name: "21st SAFYC Regatta 2025 (Optimist Gold Fleet)",
        date: "2025-02-15",
        endDate: "2025-02-16",
        division: "Gold",
        raceCount: 6,
        totalFleetSize: 86,
        eventSlug: "21st-safyc-regatta-2025",
        eventName: "21st SAFYC Regatta 2025",
      }),
      row({
        slug: "21st-safyc-regatta-2025-gold",
        name: "21st SAFYC Regatta 2025 (Optimist Gold)",
        date: "2025-02-15",
        endDate: "2025-02-16",
        division: "Gold",
        raceCount: 6,
        totalFleetSize: 86,
        eventSlug: "21st-safyc-regatta-2025",
        eventName: "21st SAFYC Regatta 2025",
      }),
      row({
        slug: "safyc-silver-feb-25-2025-02-15",
        name: "21st SAFYC Regatta 2025 (Optimist Silver Fleet)",
        date: "2025-02-15",
        endDate: "2025-02-16",
        division: "Silver",
        raceCount: 5,
        totalFleetSize: 75,
        eventSlug: "21st-safyc-regatta-2025",
        eventName: "21st SAFYC Regatta 2025",
      }),
      row({
        slug: "21st-safyc-regatta-2025-silver",
        name: "21st SAFYC Regatta 2025 (Optimist Silver)",
        date: "2025-02-15",
        endDate: "2025-02-16",
        division: "Silver",
        raceCount: 5,
        totalFleetSize: 75,
        eventSlug: "21st-safyc-regatta-2025",
        eventName: "21st SAFYC Regatta 2025",
      }),
    ];

    const hub = savedEventHubForSlug("21st-safyc-regatta-2025", published);
    expect(hub?.event.name).toBe("21st SAFYC Regatta 2025");
    expect(hub?.event.datesText).toBe("15 Feb 2025 – 16 Feb 2025");
    expect(hub?.event.slices.map((slice) => slice.slugIncludes?.[0])).toEqual([
      "21st-safyc-regatta-2025-gold",
      "21st-safyc-regatta-2025-silver",
    ]);
    expect(hubHrefForClassSlug("21st-safyc-regatta-2025-gold", published)).toBe(
      "/regattas/21st-safyc-regatta-2025?fleet=optimist-gold"
    );
    expect(hubHrefForClassSlug("safyc-silver-feb-25-2025-02-15", published)).toBe(
      "/regattas/21st-safyc-regatta-2025?fleet=optimist-silver"
    );
  });

  it("leaves a registered event on its own hub", () => {
    expect(groupedHubForSlug("cincapura-regatta-2026-gold", published)).toBeNull();
    expect(groupedHubForSlug("pesta-sukan-gold-aug-25-2025-08-02", published)).toBeNull();
  });

  it("does not treat Windsurfing as WingFoil", () => {
    expect(isWingfoilBoatClass("Windsurfing LT")).toBe(false);
    expect(isWingfoilBoatClass("Windsurfing")).toBe(false);
    expect(isWingfoilBoatClass("WingFoil")).toBe(true);
    expect(isWingfoilBoatClass("Wing Foil")).toBe(true);
    expect(isWingfoilBoatClass("Wing")).toBe(true);
  });

  it("lists Techno 293 and Windsurfing LT on the NSC Cup 2024 hub", () => {
    const published = [
      row({
        slug: "nsc-1-gold-dec-24-2024-11-30",
        name: "NSC Cup 2024 (Optimist Gold)",
        date: "2024-11-30",
        endDate: "2024-12-01",
        division: "Gold",
        boatClass: "Optimist",
        eventSlug: "nsc-cup-2024",
        eventName: "NSC Cup 2024",
      }),
      row({
        slug: "nsc-1-silver-dec-24-2024-11-30",
        name: "NSC Cup 2024 (Optimist Silver)",
        date: "2024-11-30",
        division: "Silver",
        boatClass: "Optimist",
        eventSlug: "nsc-cup-2024",
        eventName: "NSC Cup 2024",
      }),
      row({
        slug: "nsc-1-techno-293-dec-24-2024-11-30",
        name: "NSC Cup 2024 (Techno 293)",
        date: "2024-11-30",
        boatClass: "Techno 293",
        raceCount: 8,
        totalFleetSize: 12,
        eventSlug: "nsc-cup-2024",
        eventName: "NSC Cup 2024",
      }),
      row({
        slug: "nsc-1-windsurfing-lt-dec-24-2024-11-30",
        name: "NSC Cup 2024 (Windsurfing LT)",
        date: "2024-11-30",
        boatClass: "Windsurfing LT",
        raceCount: 8,
        totalFleetSize: 6,
        eventSlug: "nsc-cup-2024",
        eventName: "NSC Cup 2024",
      }),
      row({
        slug: "nsc-1-wingfoil-dec-24-2024-11-30",
        name: "NSC Cup 2024 (WingFoil)",
        date: "2024-11-30",
        boatClass: "WingFoil",
        eventSlug: "nsc-cup-2024",
        eventName: "NSC Cup 2024",
      }),
    ];

    const hub = savedEventHubForSlug("nsc-cup-2024", published);
    expect(hub?.event.slices.map((slice) => slice.key)).toEqual([
      "optimist-gold",
      "optimist-silver",
      "wingfoil",
      "techno-293",
      "windsurfing-lt",
    ]);
    expect(hub?.event.slices.map((slice) => slice.series)).toEqual([
      "optimist",
      "optimist",
      "wingfoil",
      "techno293",
      "windsurfing",
    ]);
    expect(hub?.event.slices.find((slice) => slice.key === "windsurfing-lt")?.label).toBe(
      "Windsurfing LT"
    );
    expect(hub?.event.slices.find((slice) => slice.key === "wingfoil")?.label).toBe(
      "WingFoil"
    );

    const resolved = resolveEventSlices(hub!.event, published);
    expect(resolved.find((slice) => slice.def.key === "techno-293")?.regatta?.slug).toBe(
      "nsc-1-techno-293-dec-24-2024-11-30"
    );
    expect(resolved.find((slice) => slice.def.key === "windsurfing-lt")?.regatta?.slug).toBe(
      "nsc-1-windsurfing-lt-dec-24-2024-11-30"
    );

    expect(hubHrefForClassSlug("nsc-1-techno-293-dec-24-2024-11-30", published)).toBe(
      "/regattas/nsc-cup-2024?fleet=techno-293"
    );
    expect(hubHrefForClassSlug("nsc-1-windsurfing-lt-dec-24-2024-11-30", published)).toBe(
      "/regattas/nsc-cup-2024?fleet=windsurfing-lt"
    );
  });

  it("puts NSC Cup 2 2024 Techno on that hub and keeps ILCA 6 on its tab", () => {
    const published = [
      row({
        slug: "nsc-2-gold-nov-24-2024-11-18",
        name: "NSC Cup 2 2024 (Optimist Gold)",
        date: "2024-11-16",
        endDate: "2024-11-18",
        division: "Gold",
        boatClass: "Optimist",
        eventSlug: "nsc-cup-2-2024",
        eventName: "NSC Cup 2 2024",
      }),
      row({
        slug: "nsc-2-silver-nov-24-2024-11-18",
        name: "NSC Cup 2 2024 (Optimist Silver)",
        date: "2024-11-16",
        division: "Silver",
        boatClass: "Optimist",
        eventSlug: "nsc-cup-2-2024",
        eventName: "NSC Cup 2 2024",
      }),
      row({
        slug: "nsc-2-ilca4-nov-24-2024-11-16",
        name: "NSC Cup 2 2024 (ILCA 4)",
        date: "2024-11-16",
        boatClass: "ILCA 4",
        eventSlug: "nsc-cup-2-2024",
        eventName: "NSC Cup 2 2024",
      }),
      row({
        slug: "nsc-2-ilca6-nov-24-2024-11-16",
        name: "NSC Cup 2 2024 (ILCA 6)",
        date: "2024-11-16",
        boatClass: "ILCA 6",
        eventSlug: "nsc-cup-2-2024",
        eventName: "NSC Cup 2 2024",
      }),
      row({
        slug: "nsc-2-techno-293-nov-24-2024-11-16",
        name: "NSC Cup 2 2024 (Techno 293)",
        date: "2024-11-16",
        boatClass: "Techno 293",
        eventSlug: "nsc-cup-2-2024",
        eventName: "NSC Cup 2 2024",
      }),
    ];

    const hub = savedEventHubForSlug("nsc-cup-2-2024", published);
    expect(hub?.event.slices.map((slice) => slice.label)).toEqual([
      "Optimist Gold",
      "Optimist Silver",
      "ILCA 4",
      "ILCA 6",
      "Techno 293",
    ]);
    expect(hubHrefForClassSlug("nsc-2-techno-293-nov-24-2024-11-16", published)).toBe(
      "/regattas/nsc-cup-2-2024?fleet=techno-293"
    );
    expect(hubHrefForClassSlug("nsc-2-ilca6-nov-24-2024-11-16", published)).toBe(
      "/regattas/nsc-cup-2-2024?fleet=ilca-6"
    );
  });

  it("leaves SNSC static WingFoil and Techno boards on the registered hub", () => {
    const published = [
      row({
        slug: "snsc-2026-wingfoil",
        name: "SNSC 2026 (WingFoil)",
        date: "2026-09-05",
        boatClass: "WingFoil",
        eventSlug: "snsc-2026",
        eventName: "Singapore National Sailing Championships 2026",
      }),
      row({
        slug: "snsc-2026-techno-293",
        name: "SNSC 2026 (Techno 293)",
        date: "2026-09-05",
        boatClass: "Techno 293",
        eventSlug: "snsc-2026",
        eventName: "Singapore National Sailing Championships 2026",
      }),
    ];
    expect(savedEventHubForSlug("snsc-2026", published)?.event.slug).toBe("snsc-2026");
    expect(savedEventHubForSlug("snsc-2026-wingfoil", published)?.fleetKey).toBe("wingfoil");
    expect(hubHrefForClassSlug("snsc-2026", published)).toBe("/regattas/snsc-2026");
  });
});

describe("hubHrefForClassSlug aliases", () => {
  it("keeps the fleet on a class alias and the bare hub on the event slug", () => {
    expect(hubHrefForClassSlug("singapore-national-sailing-championships-2026-ilca4", [])).toBe(
      "/regattas/snsc-2026?fleet=ilca-4"
    );
    expect(hubHrefForClassSlug("singapore-national-sailing-championships-2026-gold", [])).toBe(
      "/regattas/snsc-2026?fleet=optimist-gold"
    );
    expect(hubHrefForClassSlug("singapore-national-sailing-championships-2026-silver", [])).toBe(
      "/regattas/snsc-2026?fleet=optimist-silver"
    );
    expect(hubHrefForClassSlug("singapore-national-sailing-championships-2025-ilca4", [])).toBe(
      "/regattas/snsc-2025?fleet=ilca-4"
    );
    expect(hubHrefForClassSlug("singapore-youth-sailing-championships-2026-ilca4", [])).toBe(
      "/regattas/sysc-2026?fleet=ilca-4"
    );
    expect(hubHrefForClassSlug("singapore-youth-sailing-championships-2026-gold", [])).toBe(
      "/regattas/sysc-2026?fleet=optimist-gold"
    );
    expect(hubHrefForClassSlug("singapore-youth-sailing-championships-2026-silver", [])).toBe(
      "/regattas/sysc-2026?fleet=optimist-silver"
    );
    expect(hubHrefForClassSlug("snsc-2026", [])).toBe("/regattas/snsc-2026");
    expect(hubHrefForClassSlug("singapore-national-sailing-championships-2026", [])).toBe(
      "/regattas/snsc-2026"
    );
    expect(hubHrefForClassSlug("pesta-sukan-regatta-2026-optimist", [])).toBe(
      "/regattas/pesta-sukan-2026"
    );
    expect(hubHrefForClassSlug("pesta-sukan-regatta-2026-ilca-wingfoil", [])).toBe(
      "/regattas/pesta-sukan-2026"
    );
    expect(hubHrefForClassSlug("csc-ilca-29er-championships-2026", [])).toBe(
      "/regattas/6th-csc-ilca-29er-open-2026"
    );
    expect(hubHrefForClassSlug("csc-ilca-29er-2026", [])).toBe(
      "/regattas/6th-csc-ilca-29er-open-2026"
    );
  });
});


describe("Eastern Seaboard 420 crew results", () => {
  const sheets = [
    { boatClass: "Optimist", suffix: "optimist", size: 78 },
    { boatClass: "ILCA 4", suffix: "ilca4", size: 48 },
    { boatClass: "ILCA 6", suffix: "ilca6", size: 12 },
    { boatClass: "420", suffix: "420", size: 5 },
  ].map(({ boatClass, suffix, size }) => row({
    slug: `eastern-seaboard-regatta-2025-${suffix}`,
    name: `17th Eastern Seaboard Regatta 2025 — ${boatClass}`,
    date: "2025-10-22", boatClass, totalFleetSize: size,
    division: "Open", eventSlug: "eastern-seaboard-regatta-2025",
  }));
  it("shows the 420 sheet beside all three single-handed classes", () => {
    const hub = savedEventHubForSlug("eastern-seaboard-regatta-2025", sheets)!;
    expect(hub.event.slices.map((slice) => slice.key)).toEqual(["optimist", "ilca-4", "ilca-6", "420"]);
    expect(resolveEventSlices(hub.event, sheets).map((slice) => slice.regatta?.boatClass)).toEqual(["Optimist", "ILCA 4", "ILCA 6", "420"]);
    expect(hubHrefForClassSlug("eastern-seaboard-regatta-2025-420", sheets)).toBe("/regattas/eastern-seaboard-regatta-2025?fleet=420");
  });
  it("does not classify a 420-only sheet as Optimist", () => {
    const hub = savedEventHubForSlug(sheets[3].slug, [sheets[3]])!;
    expect(hub.event.slices).toMatchObject([{ key: "420", series: "420", label: "420" }]);
    expect(resolveEventSlices(hub.event, [sheets[3]])[0].regatta?.slug).toBe(sheets[3].slug);
  });
});

describe("420 Men & Mixed, Women, and U17 divisions", () => {
  it("keeps all three 2025 420 Worlds divisions as separate tabs with direct links", () => {
    const published = [
      { slug: "2025-420-worlds-men-mixed", division: "Men & Mixed", raceCount: 11, totalFleetSize: 101, key: "420-men-mixed", label: "420 Men & Mixed" },
      { slug: "2025-420-worlds-women", division: "Women", raceCount: 12, totalFleetSize: 42, key: "420-women", label: "420 Women" },
      { slug: "2025-420-worlds-u17", division: "U17", raceCount: 12, totalFleetSize: 74, key: "420-u17", label: "420 U17" },
    ].map(({ slug, division, raceCount, totalFleetSize }) => row({
      slug,
      name: `2025 420 World Championships (${division})`,
      boatClass: "420",
      division,
      date: "2025-07-01",
      raceCount,
      totalFleetSize,
      eventSlug: "2025-420-world-championships",
      eventName: "2025 420 World Championships",
    }));
    const hub = savedEventHubForSlug("2025-420-world-championships", published)!;
    expect(hub.event.slices.map((slice) => slice.key)).toEqual(["420-men-mixed", "420-women", "420-u17"]);
    expect(hub.event.slices.map((slice) => slice.label)).toEqual(["420 Men & Mixed", "420 Women", "420 U17"]);
    const resolved = resolveEventSlices(hub.event, published);
    for (const [slug, key] of [
      ["2025-420-worlds-men-mixed", "420-men-mixed"],
      ["2025-420-worlds-women", "420-women"],
      ["2025-420-worlds-u17", "420-u17"],
    ] as const) {
      expect(hubHrefForClassSlug(slug, published)).toBe(`/regattas/2025-420-world-championships?fleet=${key}`);
      expect(resolved.find((slice) => slice.def.key === key)?.regatta?.slug).toBe(slug);
    }
  });
});


describe("ILCA 4 separately scored boys and girls fleets", () => {
  it("keeps both scorecards and direct links when they share one boat class", () => {
    const published = ["Boys", "Girls"].map((division) => row({
      slug: `2026-ilca-4-youth-worlds-${division.toLowerCase()}`,
      name: `2026 ILCA 4 Youth World Championships (${division})`, boatClass: "ILCA 4", division,
      date: "2026-08-03", raceCount: division === "Boys" ? 11 : 12,
      totalFleetSize: division === "Boys" ? 298 : 150,
      eventSlug: "2026-ilca-4-youth-world-championships", eventName: "2026 ILCA 4 Youth World Championships",
    }));
    const hub = savedEventHubForSlug("2026-ilca-4-youth-world-championships", published)!;
    expect(hub.event.slices.map((slice) => slice.key)).toEqual(["ilca-4-boys", "ilca-4-girls"]);
    for (const sheet of published) {
      const key = `ilca-4-${sheet.division!.toLowerCase()}`;
      expect(hubHrefForClassSlug(sheet.slug, published)).toBe(`/regattas/2026-ilca-4-youth-world-championships?fleet=${key}`);
      expect(resolveEventSlices(hub.event, published).find((slice) => slice.def.key === key)?.regatta?.slug).toBe(sheet.slug);
    }
  });
});

describe("ILCA 6 separately scored men and women fleets", () => {
  it("keeps both Men and Women scorecards with distinct labels and direct links", () => {
    const published = ["Men", "Women"].map((division) => row({
      slug: `6th-ilca-asian-2026-ilca6-${division.toLowerCase()}`,
      name: `6th ILCA Asian & Open Championships 2026 — ILCA 6 ${division}`,
      boatClass: "ILCA 6",
      division,
      date: "2026-12-11",
      raceCount: division === "Men" ? 5 : 7,
      totalFleetSize: division === "Men" ? 27 : 19,
      eventSlug: "6th-ilca-asian-championships-2026-pattaya",
      eventName: "6th ILCA Asian & Open Championships 2026",
    }));
    const hub = savedEventHubForSlug("6th-ilca-asian-championships-2026-pattaya", published)!;
    expect(hub.event.slices.map((slice) => slice.key)).toEqual(["ilca-6-men", "ilca-6-women"]);
    expect(hub.event.slices.map((slice) => slice.label)).toEqual(["ILCA 6 Men", "ILCA 6 Women"]);
    for (const sheet of published) {
      const key = `ilca-6-${sheet.division!.toLowerCase()}`;
      expect(hubHrefForClassSlug(sheet.slug, published)).toBe(`/regattas/6th-ilca-asian-championships-2026-pattaya?fleet=${key}`);
      expect(resolveEventSlices(hub.event, published).find((slice) => slice.def.key === key)?.regatta?.slug).toBe(sheet.slug);
    }
  });
});

 describe("X-15 source-defined divisions", () => {
  it.each([1, 3])("preserves every scored sheet with %s divisions", (count) => {
    const sheets = ["Senior male", "Senior female", "Youth male U19"].slice(0, count).map((division, i) => row({ slug: `fixture-x15-${i}`, name: `Fixture (${division})`, date: "2026-11-08", boatClass: "X-15", division, eventId: "fixture-id", eventSlug: "fixture", eventName: "Fixture event" }));
    for (const sheet of sheets) {
      const hub = savedEventHubForSlug(sheet.slug, sheets)!;
      expect(hub.event.slices).toHaveLength(count);
      expect(resolveEventSlices(hub.event, sheets).find(slice => slice.def.key === hub.fleetKey)?.regatta?.id).toBe(sheet.id);
      expect(hubHrefForClassSlug(sheet.slug, sheets)).toBe(`/regattas/fixture?fleet=${hub.fleetKey}`);
      const other = { ...sheet, id: "other", boatClass: "WingFoil" };
      expect(resolveEventSlices(hub.event, [other]).every(slice => !slice.regatta)).toBe(true);
    }
  });

  it("keeps X-15 division labels free of a repeated class prefix", () => {
    expect(x15DivisionLabel("Senior Men Gold")).toBe("Senior Men Gold");
    expect(x15DivisionLabel("X-15 Senior Women")).toBe("Senior Women");
    const sheets = ["Senior Men Gold", "Senior Men Silver", "Senior Women", "U17"].map((division) => row({
      slug: `x15-asian-cup-2026-${division.toLowerCase().replaceAll(" ", "-")}`,
      name: `X-15 Asian Cup 2026 (${division})`,
      date: "2026-12-18",
      boatClass: "X-15",
      division,
      eventSlug: "x15-asian-cup-2026",
      eventName: "X-15 Asian Cup 2026",
      totalFleetSize: division === "Senior Men Gold" ? 10 : division === "Senior Men Silver" ? 15 : 5,
    }));
    const hub = savedEventHubForSlug("x15-asian-cup-2026", sheets)!;
    expect(hub.event.slices.map((slice) => slice.label)).toEqual([
      "Senior Men Gold",
      "Senior Men Silver",
      "Senior Women",
      "U17",
    ]);
    expect(hub.event.slices.every((slice) => !slice.label.includes("X-15"))).toBe(true);
  });

  it("treats Senior Men Gold and Silver as one category with a post-qualification split", () => {
    const slices = [
      { def: { key: "x15-senior-men-gold", label: "Senior Men Gold", series: "x15" as const }, regatta: { totalFleetSize: 10 } },
      { def: { key: "x15-senior-men-silver", label: "Senior Men Silver", series: "x15" as const }, regatta: { totalFleetSize: 15 } },
      { def: { key: "x15-senior-women", label: "Senior Women", series: "x15" as const }, regatta: { totalFleetSize: 5 } },
    ];
    expect(eventHubCategoryLabel(slices[0].def)).toBe("Senior Men");
    expect(eventHubSplitLabel(slices[0].def)).toBe("Gold");
    expect(eventHubSplitLabel(slices[1].def)).toBe("Silver");
    expect(eventHubCategoryLabel(slices[2].def)).toBe("Senior Women");
    expect(groupEventHubCategoryTabs(slices).map((tab) => [tab.label, tab.hrefKey, tab.fleetCount, tab.slices.map((slice) => slice.def.key)])).toEqual([
      ["Senior Men", "x15-senior-men-gold", 25, ["x15-senior-men-gold", "x15-senior-men-silver"]],
      ["Senior Women", "x15-senior-women", 5, ["x15-senior-women"]],
    ]);
  });
});

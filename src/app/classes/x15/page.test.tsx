import { renderToStaticMarkup } from "react-dom/server";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
const { load, loadIndex } = vi.hoisted(() => ({ load: vi.fn(), loadIndex: vi.fn() }));
vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: load }));
vi.mock("@/lib/x15IndexData", () => ({ getCachedX15PerformanceIndex: loadIndex }));
import X15ClassHub, { metadata } from "./page";

describe("X-15 class hub", () => {
  beforeEach(() => {
    vi.useFakeTimers();
    vi.setSystemTime(new Date("2026-12-28T00:00:00Z"));
    load.mockReset();
    load.mockResolvedValue([]);
    loadIndex.mockReset();
    loadIndex.mockResolvedValue({
      asOfDate: "2026-12-22",
      totalEvents: 0,
      totalSheets: 0,
      betaNotice: "The X-15 Performance Index is a peak-anchored rolling index.",
      events: [],
      ladders: { "senior-men": [], women: [], youth: [], junior: [] },
    });
  });

  afterEach(() => {
    vi.useRealTimers();
  });

  it("shows sourced championship showcases without removed results or governance copy", async () => {
    const html = renderToStaticMarkup(await X15ClassHub());
    expect(metadata.alternates).toEqual({ canonical: "/classes/x15" });

    // Header and core sections
    expect(html).toContain("The X-15");
    expect(html).toContain("2026 championships");
    expect(html).not.toContain("2026 championship &amp; clinic guide");
    expect(html).toContain("X-15 event calendar (2027)");
    expect(html).toContain("Published X-15 results");
    expect(html).toContain('href="/results?class=X-15"');
    expect(html).toContain('id="results"');
    expect(html).toContain("Official X-15 equipment &amp; division setup");
    expect(html).toContain("What is X-15?");

    // Worlds card
    expect(html).toContain("Port Nàutic Ibiza, Spain");
    expect(html).toContain("The inaugural World Championships brought 107 riders from 24 nations to Port Nàutic Ibiza. Five world titles were awarded across senior, youth and junior divisions.");
    expect(html).not.toContain("Registration opened on 4 November, with racing scheduled through 8 November for");
    expect(html).not.toContain("Masters and additional youth/junior divisions have separate championship awards.");
    expect(html).not.toContain("107-sailor fleet announcement (24 nations)");
    expect(html).not.toContain("Class entry guidance");

    // Asian Cup card
    expect(html).toContain("The first X-15 Asian Cup closed the 2026 season at Amara Watersports Club, after training and the Emerging Nations Clinic. The class preview listed 63 entered riders from 15 nations.");
    expect(html).not.toContain("Japan WingFoil Association event notice");

    // Removed sections and copy
    expect(html).not.toContain("Official events, one-design equipment rules");
    expect(html).not.toContain("Race results");
    expect(html).not.toContain("Sources checked");
    expect(html).not.toContain("Class governance");

    // Hardware & calendar
    expect(html).toContain("82L Lite Tech");
    expect(html).toContain('/classes/x15/jomtien-pattaya-lineup.jpg');
    expect(html).toContain('fetchPriority="high"');
    expect(html).toContain('/classes/x15/equipment-board-82l.jpg');
    expect(html).toContain('/classes/x15/equipment-wing.jpg');
    expect(html).toContain('/classes/x15/equipment-foil-system.jpg');
    expect(html).toContain("snap-x snap-mandatory");
    expect(html).toContain('aria-label="SailorPath event page for X-15 Asian Cup 2026 (Asian Championships)"');
    expect(html).toContain("46th Singapore Open Windsurfing and Foiling Championships 2027");
    expect(html).not.toContain("X-15 World Championships 2026</a>");
    expect(html).toContain("Class preview and entry report");
    expect(html).toContain("checked on 28 December 2026");
    expect(html).not.toContain("instagram.com");
    expect(html).not.toContain("<table");
  });

  it("lists published X-15 sheets and links each one to its event hub", async () => {
    load.mockResolvedValue([
      {
        id: "asian-gold",
        slug: "x15-asian-cup-2026-senior-men-gold",
        name: "X-15 Asian Cup 2026 (Senior Men — Gold Fleet)",
        boatClass: "X-15",
        division: "Senior Men Gold",
        date: "2026-12-18",
        endDate: "2026-12-20",
        totalFleetSize: 10,
        raceCount: 4,
        eventSlug: "x15-asian-cup-2026",
      },
    ]);
    const html = renderToStaticMarkup(await X15ClassHub());
    expect(html).toContain("1 published X-15 sheet on SailorPath.");
    expect(html).toContain("X-15 Asian Cup 2026 (Senior Men — Gold Fleet)");
    expect(html).toContain('href="/regattas/x15-asian-cup-2026"');
    expect(html).toContain("Results available");
  });

  it("does not treat a failed results fetch as an empty unpublished season", async () => {
    load.mockRejectedValue(new Error("db down"));
    const html = renderToStaticMarkup(await X15ClassHub());
    expect(html).toContain("Results temporarily unavailable");
    expect(html).toContain("Published X-15 scorecards are temporarily unavailable.");
    expect(html).not.toContain("Awaiting reviewed results");
  });

  it("renders the live X-15 Performance Index leaderboard when scored events exist", async () => {
    loadIndex.mockResolvedValue({
      asOfDate: "2026-12-22",
      totalEvents: 2,
      totalSheets: 11,
      betaNotice: "Peak-anchored Best-3.",
      events: [
        {
          eventSlug: "x15-world-championships-2026",
          eventName: "X-15 World Championships 2026",
          eventEndDate: "2026-11-08",
          ladder: "senior-men",
          divisionLabel: "Senior Men",
          category: "world-championship",
          validStarters: 37,
          nationsCount: 14,
          eventStrength: 900,
          tierFloor: 600,
          fleetDepthBonus: 250,
          nationsBonus: 50,
          fieldQualityBonus: 0,
        },
      ],
      ladders: {
        "senior-men": [
          {
            rank: 1,
            sailorId: "s1",
            name: "Kamil Manowiecki",
            handle: "kamilmanowiecki-x15",
            nationality: "POL",
            gender: "M",
            indexScore: 765,
            eventsCounted: 1,
            isSingleEventDiscounted: true,
            hasProvisionalResults: false,
            tags: [],
            countedEvents: [
              {
                eventSlug: "x15-world-championships-2026",
                eventName: "X-15 World Championships 2026",
                eventEndDate: "2026-11-08",
                reindexedPlace: 1,
                validStarters: 37,
                eventStrength: 900,
                rawScore: 900,
                recencyWeight: 1,
                slotWeight: 0.85,
                contribution: 765,
              },
            ],
          },
        ],
        women: [],
        youth: [],
        junior: [],
      },
    });

    const html = renderToStaticMarkup(await X15ClassHub());
    expect(html).toContain("X-15 Performance Index");
    expect(html).toContain("Kamil Manowiecki");
    expect(html).toContain("765.0");
    expect(html).toContain("/sailors/kamilmanowiecki-x15");
    expect(html).not.toContain("<table");
  });
});

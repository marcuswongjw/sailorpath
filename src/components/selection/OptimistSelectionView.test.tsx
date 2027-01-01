/** @vitest-environment jsdom */
import { render, screen, fireEvent } from "@testing-library/react";
import { describe, it, expect, vi } from "vitest";
import { OptimistSelectionView } from "./OptimistSelectionView";
import type { OptimistSelectionPayload } from "@/lib/selectionQueries";

const mockUseAccount = vi.fn();
vi.mock("@/components/AccountProvider", () => ({
  useAccount: () => mockUseAccount(),
}));

const mockPayload: OptimistSelectionPayload = {
  matched: [
    {
      def: {
        id: "ssf-trials-2026",
        label: "SSF Selection Trials",
        dateFrom: "2026-08-22",
        dateTo: "2026-08-30",
        nameIncludes: ["ssf selection"],
      },
      regatta: {
        id: "reg-1",
        name: "SSF Selection Trials 2026",
        slug: "ssf-trials-2026",
        date: "2026-08-25",
        totalFleetSize: 45,
        division: "Gold",
        raceCount: 6,
        geography: "SG",
        boatClass: "Optimist",
        countsForRanking: true,
      },
      matched: true,
    },
    {
      def: {
        id: "snsc-2026",
        label: "Singapore National Sailing Championships",
        dateFrom: "2026-09-11",
        dateTo: "2026-09-13",
        nameIncludes: ["snsc"],
      },
      regatta: null,
      matched: false,
    },
  ],
  selectionStatus: {
    usableRaceCount: 6,
    discardCount: 1,
    complete: false,
    warnings: ["Singapore National Sailing Championships has not been matched yet."],
  },
  combinedScores: [
    {
      sailorId: "s1",
      name: "Lucas Wong",
      handle: "lucas-wong",
      gender: "M",
      birthYear: 2013,
      nationality: "SGP",
      eventScores: [],
      raceScores: [
        {
          regattaId: "reg-1",
          raceNumber: 1,
          score: 1,
          missing: false,
          discarded: false,
          nonDiscardable: false,
        },
        {
          regattaId: "reg-1",
          raceNumber: 2,
          score: 12,
          missing: false,
          discarded: true,
          nonDiscardable: false,
        },
      ],
      grossScore: 13,
      combinedScore: 1,
      discardCount: 1,
      eventsSailed: 1,
    },
    {
      sailorId: "s2",
      name: "Sarah Chen",
      handle: "sarah-chen",
      gender: "F",
      birthYear: 2014,
      nationality: "SGP",
      eventScores: [],
      raceScores: [],
      grossScore: 15,
      combinedScore: 5,
      discardCount: 1,
      eventsSailed: 1,
    },
  ],
  asianTeam: {
    selected: [
      {
        sailorId: "s1",
        name: "Lucas Wong",
        handle: "lucas-wong",
        gender: "M",
        birthYear: 2013,
        nationality: "SGP",
        eventScores: [],
        raceScores: [],
        grossScore: 13,
        combinedScore: 1,
        discardCount: 1,
        eventsSailed: 1,
        teamRank: 1,
      },
    ],
    reserves: [],
    reason: "Provisional top 10 by combined race score · 1M / 0F.",
  },
  perthCamp: {
    picks: [
      {
        sailorId: "s1",
        name: "Lucas Wong",
        handle: "lucas-wong",
        gender: "M",
        birthYear: 2013,
        nationality: "SGP",
        eventScores: [],
        raceScores: [],
        grossScore: 13,
        combinedScore: 1,
        discardCount: 1,
        eventsSailed: 1,
        bucket: "by2013",
        bucketLabel: "Born 2013 · top boy & top girl",
        slot: "Boy · born 2013",
      },
    ],
    notes: [],
  },
  campaigns: {
    asianOceania: {
      id: "asian-oceania-2026",
      title: "2026 Optimist Asian & Oceania Championship",
      subtitle: "Colombo, Sri Lanka · 12–19 December 2026",
      events: [],
      notes: "Top 10 sailors by lowest combined race score, min 3 per gender.",
      funding: "Key Event funding category.",
    },
    perthCamp: {
      id: "perth-camp-2026",
      title: "Optimist Perth Training Camp 2026",
      subtitle: "Perth, Australia · November 2026",
      events: [],
      notes: "Age buckets: 2013, 2014, 2015.",
      funding: "100% self-funded.",
    },
  },
};

describe("OptimistSelectionView", () => {
  it("renders member access gate when user is not logged in", () => {
    mockUseAccount.mockReturnValue({
      email: null,
      owned: [],
      ready: true,
    });

    render(<OptimistSelectionView initialData={mockPayload} />);

    expect(screen.getByRole("link", { name: "Log in or sign up to view selection" })).toHaveAttribute(
      "href",
      "/login?next=%2Fsg%2Foptimist%2Fselection"
    );
    expect(screen.queryByText("Create Free Account")).not.toBeInTheDocument();
    expect(
      screen.getByText(/Asian & Oceania 2026 Roster/)
    ).toBeInTheDocument();
    expect(screen.queryByText("Lucas Wong")).not.toBeInTheDocument();
  });

  it("renders selection trials header, progress status, and table when logged in", () => {
    mockUseAccount.mockReturnValue({
      email: "member@example.com",
      owned: [],
      ready: true,
    });

    render(<OptimistSelectionView initialData={mockPayload} />);

    expect(screen.getByText("Optimist Selection Trials")).toBeInTheDocument();
    expect(screen.getByText("SSF Selection Trials")).toBeInTheDocument();
    expect(screen.getByText("Lucas Wong")).toBeInTheDocument();
  });

  it("switches tabs between Asian, Perth, and Combined", () => {
    mockUseAccount.mockReturnValue({
      email: "test@example.com",
      owned: [],
      ready: true,
    });

    render(<OptimistSelectionView initialData={mockPayload} />);

    // Click Perth Camp tab
    fireEvent.click(screen.getByText(/Perth Camp/));
    expect(screen.getByText("Boy · born 2013")).toBeInTheDocument();

    // Click Full Scoreboard tab
    fireEvent.click(screen.getByText(/Full Scoreboard/));
    expect(screen.getByText("Sarah Chen")).toBeInTheDocument();
  });

  it("displays claimed athlete spotlight when user owns a sailor", () => {
    mockUseAccount.mockReturnValue({
      email: "parent@example.com",
      owned: [{ id: "s1", name: "Lucas Wong", handle: "lucas-wong" }],
      ready: true,
    });

    render(<OptimistSelectionView initialData={mockPayload} />);

    expect(screen.getByText(/Your Claimed Sailor: Lucas Wong/)).toBeInTheDocument();
    expect(screen.getByText("Rank #1 of 2")).toBeInTheDocument();
  });

  it("renders all 6 Optimist 2027 selection campaigns when switching to the 2027 year tab", () => {
    mockUseAccount.mockReturnValue({
      email: "member@example.com",
      owned: [],
      ready: true,
    });

    render(<OptimistSelectionView initialData={mockPayload} />);

    fireEvent.click(screen.getByRole("tab", { name: /2027 Selection/i }));

    expect(screen.queryByText("SSF Selection Trials")).not.toBeInTheDocument();
    expect(screen.getByText("2027 Selection Policy for Optimist")).toBeInTheDocument();
    expect(screen.getByText(/Amended 30 December 2026/)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Official SSF policy PDF" })).toHaveAttribute(
      "href",
      "https://www.sailing.org.sg/file/jxixdwqla2via2ez"
    );
    expect(screen.getByText("Born in 2015 or later")).toBeInTheDocument();
    expect(screen.getByText("European team (up to 4 sailors)")).toBeInTheDocument();
    expect(
      screen.getByText(/places filled from left to right; a sailor already selected is skipped/)
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { level: 3, name: "23rd Langkawi International Regatta 2027" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", {
        level: 3,
        name: "15th Bodrum International Optimist Regatta (Europe Training Camp)",
      })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { level: 3, name: "IODA Optimist World Championship 2027" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { level: 3, name: "IODA Optimist European Championship 2027" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { level: 3, name: "ROC Kosmos 2027" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { level: 3, name: "Perth Training Camp 2027" })
    ).toBeInTheDocument();
  });

  it("shows projected Europeans and Kosmos teams derived from the live 2027 series", () => {
    mockUseAccount.mockReturnValue({
      email: "member@example.com",
      owned: [],
      ready: true,
    });

    const scoreRow = {
      sailorId: "m1",
      name: "Kenji Tan",
      gender: "M" as const,
      birthYear: 2014,
      eventScores: [],
      raceScores: [],
      grossScore: 12,
      combinedScore: 12,
      discardCount: 0,
      eventsSailed: 1,
    };

    render(
      <OptimistSelectionView
        initialData={{
          ...mockPayload,
          season2027: {
            bodrum: {
              matched: [],
              selectionStatus: {
                usableRaceCount: 0,
                discardCount: 0,
                complete: false,
                warnings: [],
              },
              combinedScores: [],
              selected: [],
            },
            majors: {
              matched: [
                {
                  def: {
                    id: "opti-csc-2027",
                    label: "CSC Optimist Championships 2027",
                    dateFrom: "2027-01-23",
                    dateTo: "2027-01-24",
                    nameIncludes: ["csc optimist"],
                  },
                  regatta: null,
                  matched: false,
                },
              ],
              selectionStatus: {
                usableRaceCount: 4,
                discardCount: 0,
                complete: false,
                warnings: [],
              },
              combinedScores: [scoreRow],
              worldsPartA: [{ ...scoreRow, slot: "Top male (Part A)" }],
              europeans: [
                {
                  ...scoreRow,
                  sailorId: "m2",
                  name: "Aiden Lim",
                  birthYear: 2015,
                  slot: "Top male (Born 2015+)",
                },
              ],
              kosmos: [
                {
                  ...scoreRow,
                  sailorId: "m2",
                  name: "Aiden Lim",
                  birthYear: 2015,
                  slot: "European team",
                },
                { ...scoreRow, slot: "Top male" },
              ],
            },
          },
        }}
      />
    );

    fireEvent.click(screen.getByRole("tab", { name: /2027 Selection/i }));

    expect(screen.getByText("Projected Europeans")).toBeInTheDocument();
    expect(screen.getByText("Projected ROC Kosmos")).toBeInTheDocument();
    expect(screen.getAllByText("Aiden Lim").length).toBeGreaterThan(0);
    expect(screen.getByText("European team")).toBeInTheDocument();
    expect(
      screen.getByText(/Projected ROC Kosmos places use the projected Europeans team/)
    ).toBeInTheDocument();
  });
});

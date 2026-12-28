/** @vitest-environment jsdom */
import { render, screen } from "@testing-library/react";
import { describe, expect, it } from "vitest";
import { AsianOptimistIndexView } from "@/components/AsianOptimistIndexView";
import { createAsianOptimistIndexProvisionalEntries } from "@/lib/asianOptimistIndexScoring";
import { ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS } from "@/lib/asianOptimistIndexQualifiers";

describe("AsianOptimistIndexView", () => {
  it("renders the streamlined header copy, removes V1 Beta clutter, and renders responsive standings", () => {
    const entries = createAsianOptimistIndexProvisionalEntries().slice(0, 5);
    const { container } = render(
      <AsianOptimistIndexView
        entries={entries}
        qualifiers={[
          ...ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS,
          {
            id: "2026-iod-asian-oceanian",
            name: "2026 Optimist Asian & Oceanian Championship",
            hostCountry: "Sri Lanka",
            startDate: "2026-12-12",
            endDate: "2026-12-19",
            officialResultsUrl: "https://example.test/aoc",
            officialResultsSourceName: "Official AOC classification",
            sailorPathRegattaSlug: "2026-optimist-asian-oceanian-championship-overall",
            usesSailorPathResults: true,
            resultCount: 131,
            resultStatus: "verified",
            grade: 150,
            hostNoc: "SRI",
            verifiedMnas: 21,
            raceCount: 10,
          },
        ]}
      />
    );

    expect(
      screen.getByText(
        "An independent beta index of Optimist results for sailors representing Asian and Oceanian national authorities. Event and sailor details remain under review."
      )
    ).toBeInTheDocument();
    expect(screen.queryByText(/Optimist · V1 \(Beta\) methodology/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Fixed cohort/i)).not.toBeInTheDocument();
    expect(screen.queryByText(/Standings · V1 \(Beta\)/i)).not.toBeInTheDocument();
    expect(screen.getByText(/V2 \(Beta\) · 5 sailors · Calculated 18 October 2026 · Latest result 18 October 2026/)).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "Standings" })).toBeInTheDocument();
    expect(container.querySelector("table")).not.toBeNull();
    expect(container.querySelector("summary h1, summary h2, summary h3")).toBeNull();
    expect(screen.getByText("Highlighted pills indicate counted Best 3 results.")).toBeInTheDocument();
    expect(screen.getByText(/50–70 · Nationals/)).toBeInTheDocument();
    expect(screen.queryByText(/top-5 results/)).not.toBeInTheDocument();
    expect(screen.queryByText(/max 1\/country\/yr/)).not.toBeInTheDocument();
    expect(screen.queryByText(/Grade 40/)).not.toBeInTheDocument();
    expect(screen.getByText("Live Grade 200 world championship")).toBeInTheDocument();
    expect(screen.getAllByText("5th Langkawi International Youth Sailing Championship — Optimist (Gold & Silver)").length).toBeGreaterThan(0);
    expect(screen.queryByText(/not currently published in SailorPath/)).not.toBeInTheDocument();
    expect(screen.queryByText("2026 IODA Asian & Oceanian Championship")).not.toBeInTheDocument();
    expect(screen.getByText("Hong Kong, UAE, Oman and other Asian & Oceanian national championships")).toBeInTheDocument();
    expect(screen.queryByText("Hong Kong, Japan, UAE, Oman and other Asian & Oceanian national championships")).not.toBeInTheDocument();
    expect(screen.getByText(/One-off events leave after 12 months/)).toBeInTheDocument();
    expect(screen.getByText(/then stays at 80%/)).toBeInTheDocument();
    expect(screen.getByText(/N_eff − P \+ 1/)).toBeInTheDocument();
    expect(screen.queryByText("2025 baseline PDF")).not.toBeInTheDocument();
  });

  it("links registered Index sheets to the canonical event-hub results path", () => {
    render(
      <AsianOptimistIndexView
        entries={createAsianOptimistIndexProvisionalEntries().slice(0, 1)}
        qualifiers={[
          {
            id: "snsc-gold-sep-26-2026-09-11",
            name: "Singapore National Sailing Championships 2026 — Optimist Gold",
            hostCountry: "Singapore",
            startDate: "2026-09-11",
            endDate: "2026-09-13",
            officialResultsUrl: "https://example.test/snsc",
            officialResultsSourceName: "Official SNSC classification",
            sailorPathRegattaSlug: "singapore-national-sailing-championships-2026-gold",
            usesSailorPathResults: true,
            resultCount: 83,
            resultStatus: "verified",
            grade: 40,
            hostNoc: "SGP",
            verifiedMnas: 7,
            raceCount: 6,
          },
        ]}
      />
    );

    expect(screen.getByRole("link", { name: "Results" })).toHaveAttribute(
      "href",
      "/regattas/snsc-2026/results/optimist-gold"
    );
  });

  it("shows the score calculation, selection status and the sailor's actual split-fleet scorecard", () => {
    const entry = createAsianOptimistIndexProvisionalEntries()[0];
    const result = entry.qualifierResults[0];
    const source = ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS.find((item) => item.id === result.qualifier.id);
    const sailor = { ...entry, qualifierResults: [{ ...result, regattaSlug: "test-silver-scorecard" }] };
    render(<AsianOptimistIndexView entries={[sailor]} qualifiers={source ? [source] : []} />);
    expect(screen.getAllByText(/Score breakdown/).length).toBeGreaterThan(0);
    expect(screen.getAllByText(/Points = Ceiling/).length).toBeGreaterThan(0);
    expect(screen.queryByText(/Points = grade/)).not.toBeInTheDocument();
    expect(screen.getAllByText(/Season Points:/).length).toBeGreaterThan(0);
    expect(screen.getAllByRole("link", { name: "SailorPath results", hidden: true }).some(
      (link) => link.getAttribute("href") === "/sg/optimist/regattas/test-silver-scorecard"
    )).toBe(true);
  });

  it("shows stored V2 Asian championship points in the score breakdown", () => {
    const entry = createAsianOptimistIndexProvisionalEntries()[0];
    const sailor = {
      ...entry,
      overallPlace: 9,
      anchorPoints: 135.19,
      anchorRecencyWeight: 0.99,
      countedResultsCount: 3,
      scoredQualifiers: [],
      qualifierResults: [],
    };
    render(
      <AsianOptimistIndexView
        entries={[sailor]}
        qualifiers={[]}
        totalFleetSize={131}
      />
    );
    expect(screen.getAllByText(/Index place 9 of 131 · 135.19 points · 0.990× recency/).length).toBeGreaterThan(0);
    expect(screen.queryByText(/140\.84 points/)).not.toBeInTheDocument();
  });

  it("labels unconfirmed ages and unknown sex on the standings", () => {
    const entry = createAsianOptimistIndexProvisionalEntries()[0];
    const sailor = { ...entry, birthYear: null, gender: null };
    render(<AsianOptimistIndexView entries={[sailor]} qualifiers={[]} />);

    expect(screen.getAllByText("Unconfirmed").length).toBeGreaterThan(0);
    expect(screen.getAllByText("—").length).toBeGreaterThan(0);
    expect(screen.getByText(/YOB Unconfirmed means birth year is not recorded/)).toBeInTheDocument();
    expect(screen.getByRole("option", { name: "Unknown" })).toBeInTheDocument();
  });
});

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
        qualifiers={[...ASIAN_OPTIMIST_INDEX_2026_QUALIFIERS]}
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
    expect(screen.getByRole("heading", { name: "Standings" })).toBeInTheDocument();
    expect(container.querySelector("table")).not.toBeNull();
    expect(container.querySelector("summary h1, summary h2, summary h3")).toBeNull();
    expect(screen.getByText("Highlighted pills indicate counted Best 3 results.")).toBeInTheDocument();
    expect(screen.getByText(/50–70 · Nationals/)).toBeInTheDocument();
    expect(screen.queryByText(/top-5 results/)).not.toBeInTheDocument();
    expect(screen.queryByText(/max 1\/country\/yr/)).not.toBeInTheDocument();
    expect(screen.queryByText(/Grade 40/)).not.toBeInTheDocument();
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
    expect(screen.getAllByText(/Index place 9 of 131 · 135.19 points/).length).toBeGreaterThan(0);
    expect(screen.queryByText(/140\.84 points/)).not.toBeInTheDocument();
  });
});

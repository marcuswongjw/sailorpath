/** @vitest-environment jsdom */
import { afterEach, describe, expect, it, vi } from "vitest";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { FleetRankingsView } from "./FleetRankingsView";
import type { RankedSailor } from "@/lib/ranking";
import * as datesSg from "@/lib/datesSg";

vi.mock("next/link", () => ({
  default: ({
    children,
    href,
  }: {
    children: React.ReactNode;
    href: string;
  }) => <a href={href}>{children}</a>,
}));

vi.mock("@/components/AccountProvider", () => ({
  useAccount: () => ({ email: "sailor@example.com", ready: true }),
}));

const period = { year: 2026, half: "Jul-Dec" as const };

const alyssa: RankedSailor = {
  id: "alyssa",
  name: "Alyssa Wong Li Lin",
  handle: "alyssa",
  sailNumber: "SGP 1",
  club: "CSC",
  goldEntryDate: "2024-01-01",
  silverEntryDate: null,
  dropDate: null,
  gender: "F",
  dob: "2013-03-01",
  fleet: "Gold",
  periodSquadStatus: "Nat A",
  nextPeriodSquadStatus: null,
  overallScore: 3,
  bestThreeScores: [1, 1, 1],
  regattaScores: [
    {
      regattaId: "temasek",
      regattaName: "Temasek Regatta 2026",
      regattaDate: "2026-06-20",
      score: 9,
      isDNS: false,
      isCarryForward: true,
    },
    {
      regattaId: "safyc",
      regattaName: "SAFYC Optimist 2026",
      regattaDate: "2026-07-04",
      score: 1,
      isDNS: false,
    },
    {
      regattaId: "cincap",
      regattaName: "Cincapura Regatta 2026",
      regattaDate: "2026-07-11",
      score: 2,
      isDNS: false,
    },
    {
      regattaId: "pesta",
      regattaName: "Pesta Sukan 2026",
      regattaDate: "2026-08-01",
      score: 1,
      isDNS: false,
    },
    {
      regattaId: "snsc",
      regattaName: "Singapore National Sailing Championships 2026",
      regattaDate: "2026-09-11",
      score: 1,
      isDNS: false,
    },
  ],
};

afterEach(() => { vi.restoreAllMocks(); vi.unstubAllGlobals(); });

describe("FleetRankingsView mobile board", () => {
  it("keeps event names on the rail and shows squad chips", async () => {
    const user = userEvent.setup();
    render(
      <FleetRankingsView
        fleet="Gold"
        initialPeriod={period}
        initialRanked={[alyssa]}
      />
    );

    expect(screen.getAllByText("Temasek")).toHaveLength(1);
    expect(screen.getAllByText("SNSC")).toHaveLength(1);
    expect(screen.getAllByText("Jun 26").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Sep 26").length).toBeGreaterThan(0);
    expect(screen.getAllByText("prev").length).toBeGreaterThan(0);
    expect(screen.getByText("Nat A", { selector: ".leading-none" })).toHaveClass(
      "bg-amber-100"
    );
    expect(screen.getByText("→ Nat A", { selector: ".leading-none" })).toHaveClass(
      "border-amber-500"
    );
    expect(screen.getAllByText("Counts toward Best 3:", { exact: false })).toHaveLength(3);
    expect(screen.queryByText("★ Count")).not.toBeInTheDocument();
    expect(screen.queryByText(/^Drop$/)).not.toBeInTheDocument();
    expect(screen.queryByText("Tap event to include/exclude")).not.toBeInTheDocument();

    const snsc = screen.getByRole("button", { name: /SNSC/ });
    expect(snsc).toHaveAttribute("aria-pressed", "true");
    await user.click(snsc);
    expect(snsc).toHaveAttribute("aria-pressed", "false");
    expect(screen.getByText(/1 event off/)).toBeInTheDocument();
    expect(screen.getAllByText("Excluded:", { exact: false })).toHaveLength(1);
    await user.click(screen.getByRole("button", { name: /^Reset$/ }));
    expect(snsc).toHaveAttribute("aria-pressed", "true");
    expect(screen.queryByRole("button", { name: /^Reset$/ })).not.toBeInTheDocument();
  });

  it("hides a birth year when date of birth is missing", () => {
    render(
      <FleetRankingsView
        fleet="Gold"
        initialPeriod={period}
        initialRanked={[{ ...alyssa, id: "unknown-year", name: "No Year", handle: "no-year", dob: null }]}
      />
    );

    expect(screen.getAllByText("No Year").length).toBeGreaterThan(0);
    expect(screen.queryByText("Born —")).not.toBeInTheDocument();
    expect(screen.queryByText("2013")).not.toBeInTheDocument();
  });

  it("recomputes squad options across the 2027 boundary even when the ranked array is unchanged", async () => {
    vi.spyOn(datesSg, "rankingPeriodOptions").mockReturnValue([{ period, label: "Jul – Dec 2026", isCurrent: true }]);
    const legacyRows = [{ ...alyssa, periodSquadStatus: null, nationalSquadStatus: "Nat A" }];
    const fetchMock = vi.fn().mockResolvedValue({ ok: true, json: async () => ({ ranked: legacyRows }) });
    vi.stubGlobal("fetch", fetchMock);
    const user = userEvent.setup();
    render(<FleetRankingsView fleet="Gold" initialPeriod={period} initialRanked={legacyRows} />);
    const squad = screen.getByRole("combobox", { name: "Filter by squad" });
    expect(squad).toHaveTextContent("Nat A");
    const nextPeriod = screen.getByRole("option", { name: "Jan – Jun 2027 (Upcoming)" });
    await user.selectOptions(nextPeriod.closest("select")!, "2027|Jan-Jun");
    await waitFor(() => expect(fetchMock).toHaveBeenCalledWith("/api/rankings?fleet=Gold&year=2027&half=Jan-Jun"));
    await waitFor(() => expect(squad).not.toHaveTextContent("Nat A"));
    expect(squad).toHaveTextContent("All squads");
    expect(squad).toHaveTextContent("No squad");
  });
});

/** @vitest-environment jsdom */
import type { ComponentProps } from "react";
import { fireEvent, render, screen, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it } from "vitest";
import { PublicRegattaResults } from "./PublicRegattaResults";
import { ResultScoringGuide } from "./ResultScoringGuide";

type Result = ComponentProps<typeof PublicRegattaResults>["results"][number];

function result(id: string, name: string, rank: number): Result {
  return {
    resultId: id, sailorId: id, regattaId: "event", sailorName: name, handle: id,
    sailNumber: id, rank, totalScore: rank === 1 ? 2 : 14, nettScore: 2,
    nationality: "SGP", gender: "female", birthYear: 2012,
    isDns: false, isOverseasCommitment: false, profileClaimed: true,
    raceResults: [
      {regattaResultId:id,raceNumber:1,score:rank,rawValue:String(rank),scoringCode:null,discarded:false},
      {regattaResultId:id,raceNumber:3,score:rank === 1 ? 1 : 12,rawValue:rank === 1 ? "1" : "(12 DSQ)",scoringCode:rank === 1 ? null : "DSQ",discarded:rank !== 1},
    ],
  };
}

describe("public result comparison", () => {
  it("shows one score table immediately and sorts it from the mobile controls", async () => {
    const user = userEvent.setup();
    render(<PublicRegattaResults accent="orange" totalFleetSize={12} results={[result("b","Beta Sailor",2),result("a","Alpha Sailor",1)]} />);
    const region = screen.getByRole("region", { name: "Scrollable regatta results" });
    expect(region).not.toHaveClass("hidden");
    expect(screen.getAllByRole("table")).toHaveLength(1);
    expect(screen.queryByRole("article")).toBeNull();
    const tableNames = () => within(screen.getByRole("table", { name: "Regatta results" }))
      .getAllByRole("row").slice(1).map((row) => within(row).getByRole("link").textContent);
    expect(tableNames()).toEqual(["Alpha Sailor", "Beta Sailor"]);
    for (const name of ["Nationality", "Gender", "Birth year", "R1", "R2", "R3", "Total", "Nett"]) {
      expect(screen.getByRole("columnheader", { name })).not.toHaveClass("hidden");
    }
    await user.selectOptions(screen.getByRole("combobox", { name: "Sort results" }), "name");
    await user.click(screen.getByRole("button", { name: "Change to descending order" }));
    expect(tableNames()).toEqual(["Beta Sailor", "Alpha Sailor"]);

    const search = screen.getByRole("searchbox", { name: "Filter sailors" });
    await user.type(search, "Alpha");
    expect(tableNames()).toEqual(["Alpha Sailor"]);
    expect(screen.getByText("1 of 2")).toBeInTheDocument();
  });

  it("keeps penalty notation and exposes both its meaning and discard status", () => {
    render(<PublicRegattaResults accent="sky" totalFleetSize={12} results={[result("b","Beta Sailor",2)]} />);
    const score = screen.getAllByTitle("Race 3: (12 DSQ). Discarded score. DSQ: Entry disqualified from the race.");
    expect(score).toHaveLength(1);
    for (const cell of score) expect(within(cell).getByText("(12 DSQ)")).toHaveAttribute("aria-hidden","true");
    expect(score[0]).toHaveClass("line-through");
    expect(screen.getByTitle("Race 2: score unavailable.")).toBeInTheDocument();
  });

  it("sorts with the keyboard without treating Space as page scroll", () => {
    render(<PublicRegattaResults accent="sky" totalFleetSize={12} results={[result("b","Beta Sailor",2),result("a","Alpha Sailor",1)]} />);
    const name = screen.getByRole("columnheader",{name:"Name"});
    expect(fireEvent.keyDown(name,{key:" "})).toBe(false);
    expect(name).toHaveAttribute("aria-sort","ascending");
    fireEvent.keyDown(name,{key:"Enter"});
    expect(name).toHaveAttribute("aria-sort","descending");
  });


  it("explains rank markers when those entry statuses are present", () => {
    const dns = {...result("dns","Absent Sailor",12),isDns:true};
    const overseas = {...result("overseas","Overseas Sailor",11),isOverseasCommitment:true};
    render(<PublicRegattaResults accent="orange" totalFleetSize={12} results={[dns,overseas]} />);
    expect(screen.getByText("* beside a rank")).toBeInTheDocument();
    expect(screen.getByText("Entry recorded as did not start (DNS).")).toBeInTheDocument();
    expect(screen.getByText("† beside a rank")).toBeInTheDocument();
    expect(screen.getByText("Overseas commitment recorded for this entry.")).toBeInTheDocument();
  });

  it("only explains observed codes and preserves event-specific code uncertainty", () => {
    render(<ResultScoringGuide codes={[" DSQ ","DSQ","CUSTOM",""]} />);
    expect(screen.getAllByText("DSQ",{exact:true})).toHaveLength(1);
    expect(screen.getByText("CUSTOM",{exact:true})).toBeInTheDocument();
    expect(screen.queryByText("DNS",{exact:true})).toBeNull();
    expect(screen.getByText("See the organiser’s scoring notes for this code.")).toBeInTheDocument();
    expect(screen.getByRole("link",{name:/World Sailing scoring abbreviations/})).toHaveAttribute("href","https://www.sailing.org/document/2025-2028-rrs-with-changes-and-corrections/");
  });

  it("auto-hides empty Birth year and Gender columns and uses a country select for >10 countries", () => {
    const codes = ["AUS", "BRA", "CHN", "FRA", "GBR", "HKG", "ITA", "JPN", "MAS", "SGP", "USA"];
    const rows = codes.map((code, i) => ({
      ...result(`s-${i}`, `Sailor ${i}`, i + 1),
      nationality: code,
      gender: null,
      birthYear: null,
    }));
    render(<PublicRegattaResults accent="orange" totalFleetSize={rows.length} results={rows} />);
    expect(screen.queryByRole("columnheader", { name: "Birth year" })).toBeNull();
    expect(screen.queryByRole("columnheader", { name: "Gender" })).toBeNull();
    expect(screen.getByRole("columnheader", { name: "Nationality" })).toBeInTheDocument();
    expect(screen.getByRole("combobox", { name: "Filter by country" })).toBeInTheDocument();
  });
});

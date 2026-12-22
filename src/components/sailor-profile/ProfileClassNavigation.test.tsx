/** @vitest-environment jsdom */
import { describe, expect, it, vi } from "vitest";
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { ProfileClassNavigation } from "./ProfileClassNavigation";

describe("ProfileClassNavigation", () => {
  it("renders WAI-ARIA section tabs without duplicate sr-only links or class selectors", () => {
    render(
      <ProfileClassNavigation
        dualClass
        preferIlcaFirst={false}
        activeTab="optimist"
        optimistCount={12}
        ilcaCount={4}
        journeyCount={3}
        awardsCount={6}
        showStanding
        showEquipment
        onTabChange={() => {}}
      />
    );

    expect(screen.getByRole("tablist", { name: "Profile sections" })).toBeInTheDocument();
    expect(screen.queryByRole("tab", { name: /Optimist/ })).toBeNull();
    expect(screen.queryByRole("tab", { name: /ILCA 4/ })).toBeNull();
    expect(screen.getByRole("tab", { name: /Regattas\s*12/ })).toBeInTheDocument();
    expect(screen.getByRole("tab", { name: /Awards\s*6/ })).toBeInTheDocument();
    expect(screen.queryAllByRole("link")).toHaveLength(0);
  });

  it("hides unavailable optional tabs", () => {
    render(
      <ProfileClassNavigation
        dualClass={false}
        preferIlcaFirst={false}
        activeTab="journey"
        optimistCount={0}
        ilcaCount={0}
        journeyCount={1}
        showStanding={false}
        showEquipment={false}
        onTabChange={() => {}}
      />
    );

    expect(screen.getByRole("tab", { name: /Milestones\s*1/ })).toBeInTheDocument();
    expect(screen.queryByRole("tab", { name: /Awards/ })).toBeNull();
    expect(screen.queryByRole("tab", { name: /Equipment/ })).toBeNull();
  });

  it("handles segmented tab navigation switching", async () => {
    const onSectionTabChange = vi.fn();
    render(
      <ProfileClassNavigation
        dualClass={false}
        preferIlcaFirst={false}
        activeTab="optimist"
        sectionTab="overview"
        optimistCount={15}
        ilcaCount={0}
        journeyCount={5}
        showStanding={true}
        showEquipment={true}
        onTabChange={() => {}}
        onSectionTabChange={onSectionTabChange}
      />
    );

    const regattasTab = screen.getByRole("tab", { name: /Regattas.*15/ });
    expect(regattasTab).toHaveAttribute("aria-selected", "false");
    expect(screen.getByRole("tab", { name: "Overview" })).toHaveAttribute("aria-selected", "true");
    await userEvent.click(regattasTab);
    expect(onSectionTabChange).toHaveBeenCalledWith("results");

    const milestonesTab = screen.getByRole("tab", { name: /Milestones.*5/ });
    await userEvent.click(milestonesTab);
    expect(onSectionTabChange).toHaveBeenCalledWith("journey");

    const equipmentTab = screen.getByRole("tab", { name: /Equipment/ });
    await userEvent.click(equipmentTab);
    expect(onSectionTabChange).toHaveBeenCalledWith("equipment");
  });

  it("supports APG tab attributes, arrow-key navigation, and keeps classLabel outside tablist", async () => {
    const onSectionTabChange = vi.fn();
    render(
      <ProfileClassNavigation
        dualClass={false}
        preferIlcaFirst={false}
        activeTab="optimist"
        sectionTab="overview"
        optimistCount={10}
        ilcaCount={0}
        journeyCount={0}
        awardsCount={2}
        showStanding={true}
        showEquipment={false}
        classLabel="Optimist"
        onTabChange={() => {}}
        onSectionTabChange={onSectionTabChange}
      />
    );

    const tablist = screen.getByRole("tablist", { name: "Profile sections" });
    const overviewTab = screen.getByRole("tab", { name: "Overview" });
    const regattasTab = screen.getByRole("tab", { name: /Regattas.*10/ });
    expect(overviewTab).toHaveAttribute("aria-controls", "profile-panel-overview");
    expect(overviewTab).toHaveAttribute("tabindex", "0");
    expect(regattasTab).toHaveAttribute("tabindex", "-1");
    expect(tablist).not.toHaveTextContent("Optimist");
    expect(screen.getByText("Optimist")).toBeInTheDocument();

    overviewTab.focus();
    await userEvent.keyboard("{ArrowRight}");
    expect(onSectionTabChange).toHaveBeenCalledWith("results");
  });
});

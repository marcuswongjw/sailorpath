/** @vitest-environment jsdom */
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";
import { ProfileRegattaRow, type ProfileRegattaRowProps } from "./ProfileRegattaRow";

function props(overrides: Partial<ProfileRegattaRowProps> = {}): ProfileRegattaRowProps {
  return {
    res: {
      id: "public-row", resultId: "private-result", regattaId: "regatta-1",
      regattaName: "Imported Nonranking Cup", regattaSlug: "log-not-proof-of-provenance",
      regattaDate: "2026-01-01", rank: 2, boatClass: "Optimist", countsForRanking: false,
      evidenceUrl: "https://example.com/results.pdf",
    },
    currentSailorId: "s1", idx: 0, expandedRegattaId: "regatta-1", primaryIsIlca: false,
    ownerView: true, awards: [], showEquipment: false, gearByRegatta: {}, goldEntryDate: null,
    demoMode: false, personalBusy: false, personalMsg: null, hasPrivateAccess: false,
    observations: [], obsForm: { raceNumber: "", position: "", wind: "", note: "", isPrivate: true },
    editingObsId: null, obsBusy: false, obsMsg: null,
    onToggle: vi.fn(), onDeleteResult: vi.fn(), setExpandedRegattaId: vi.fn(),
    onObsFormChange: vi.fn(), onObsSave: vi.fn(), onObsCancel: vi.fn(),
    onObsDelete: vi.fn(), onObsEdit: vi.fn(), onObsDemoDelete: vi.fn(),
    ...overrides,
  };
}

describe("ProfileRegattaRow result removal capability", () => {
  it.each([false, undefined])("hides Remove without explicit true capability (%s), despite a nonranking log slug", (flag) => {
    const initial = props();
    render(<ProfileRegattaRow {...initial} res={{ ...initial.res, canEditPersonalResult: flag }} />);
    expect(screen.queryByRole("button", { name: "Remove" })).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "View Uploaded Evidence" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Attach evidence" })).toHaveAttribute(
      "href",
      "/athlete?id=s1&tab=results&result=private-result"
    );
  });

  it("allows a true-capability personal result to be removed", async () => {
    const user = userEvent.setup();
    const initial = props();
    const res = { ...initial.res, regattaSlug: "not-a-log-slug", verificationStatus: "verified" as const, canEditPersonalResult: true };
    render(<ProfileRegattaRow {...initial} res={res} />);
    await user.click(screen.getByRole("button", { name: "Remove" }));
    expect(initial.onDeleteResult).toHaveBeenCalledExactlyOnceWith(res);
  });

  it.each([
    { ownerView: false, demoMode: false },
    { ownerView: false, demoMode: true },
    { ownerView: true, demoMode: true },
  ])("exposes no removal control in public preview/nonowner/demo view: %j", (access) => {
    const initial = props(access);
    render(<ProfileRegattaRow {...initial} res={{ ...initial.res, canEditPersonalResult: true }} />);
    expect(screen.queryByRole("button", { name: "Remove" })).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: "Attach evidence" })).not.toBeInTheDocument();
    if (!access.ownerView) {
      expect(screen.queryByRole("link", { name: /Logbook/ })).not.toBeInTheDocument();
    }
  });

  it("disables removal while a personal mutation is busy", () => {
    const initial = props({ personalBusy: true });
    render(<ProfileRegattaRow {...initial} res={{ ...initial.res, canEditPersonalResult: true }} />);
    expect(screen.getByRole("button", { name: "Remove" })).toBeDisabled();
  });
});

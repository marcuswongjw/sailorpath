/** @vitest-environment jsdom */
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { RegattaEvidenceModal, type RegattaResultItem } from "./RegattaEvidenceModal";

const toast = vi.hoisted(() => ({ success: vi.fn(), error: vi.fn() }));
vi.mock("@/components/ui/FeedbackProvider", () => ({
  useFeedback: () => ({ toast, confirm: vi.fn().mockResolvedValue(true) }),
}));
vi.mock("@/components/CountrySelect", () => ({
  GeographySelect: ({ value, onChange }: { value: string; onChange: (value: string) => void }) => (
    <select aria-label="Country / Region" value={value} onChange={(event) => onChange(event.target.value)}>
      <option value="SGP">Singapore</option>
      <option value="THA">Thailand</option>
    </select>
  ),
}));

const imported: RegattaResultItem = {
  id: "imported-result",
  regattaId: "managed-event",
  regattaName: "Managed Cup",
  // A log-like slug does not grant permission, even for a non-ranking result.
  regattaSlug: "log-imported-legacy-result",
  regattaDate: "2026-01-01",
  regattaEndDate: "2026-01-02",
  venue: "Host Club",
  geography: "THA",
  boatClass: "Optimist",
  division: "Gold",
  rank: 4,
  totalFleetSize: 15,
  nettScore: 17,
  totalScore: 22,
  countsForRanking: false,
  evidenceUrl: "https://example.com/final.pdf",
  evidenceName: "final.pdf",
  evidenceType: "pdf",
};

function renderModal(initialResult?: RegattaResultItem) {
  const onSuccess = vi.fn();
  const onClose = vi.fn();
  return {
    ...render(<RegattaEvidenceModal isOpen sailorId="sailor-1" sailorName="Test Sailor"
      initialResult={initialResult} onSuccess={onSuccess} onClose={onClose} />),
    onSuccess,
    onClose,
  };
}

function factFields(container: HTMLElement) {
  return Array.from(container.querySelectorAll<HTMLInputElement | HTMLSelectElement>(
    'input:not([type="file"]):not([type="url"]), select'
  ));
}

describe("RegattaEvidenceModal provenance capability", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => ({ ok: true }) }));
  });
  afterEach(() => vi.unstubAllGlobals());

  it.each([false, undefined])("locks all event and score facts when capability is %s and sends evidence only", async (flag) => {
    const user = userEvent.setup();
    const { container, onSuccess, onClose } = renderModal({
      ...imported,
      canEditPersonalResult: flag,
      // Legacy imported facts must not block saving evidence or be normalized
      // back to the server (future/missing dates, unknown class, zero rank).
      regattaName: "",
      regattaDate: "2099-12-31",
      regattaEndDate: "1900-01-01",
      rank: 0,
      totalFleetSize: 0,
      boatClass: "Imported legacy class",
      geography: null,
    });
    expect(screen.getByRole("dialog", { name: "Edit Regatta Evidence" })).toBeInTheDocument();
    expect(screen.getByText("Managed result — evidence only")).toBeInTheDocument();
    expect(screen.queryByText(/You can edit your personal finish rank/)).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Request a results correction" })).toHaveAttribute(
      "href", `/support?from=${encodeURIComponent("/athlete?id=sailor-1")}`
    );
    expect(factFields(container)).toHaveLength(10);
    for (const field of factFields(container)) expect(field).toBeDisabled();
    const notes = screen.getByPlaceholderText("e.g. Competed in U15 division; tied on countback for 2nd girl; discard race 4.");
    expect(notes).toBeEnabled();
    const officialLink = container.querySelector<HTMLInputElement>('input[type="url"]')!;
    expect(officialLink).toBeEnabled();
    await user.type(officialLink, "https://example.com/official");
    await user.type(notes, "Final results attached");
    // Even synthetic edits to locked inputs must never enter the PATCH payload.
    fireEvent.change(screen.getByPlaceholderText("e.g. 3"), { target: { value: "9" } });
    await user.click(screen.getByRole("button", { name: "Save Evidence" }));
    await waitFor(() => expect(fetch).toHaveBeenCalledTimes(1));
    const [url, request] = vi.mocked(fetch).mock.calls[0];
    expect(url).toBe("/api/account/results");
    expect(request?.method).toBe("PATCH");
    expect(JSON.parse(String(request?.body))).toEqual({
      resultId: "imported-result",
      officialUrl: "https://example.com/official",
      evidenceUrl: "https://example.com/final.pdf",
      evidenceName: "final.pdf",
      evidenceType: "pdf",
      evidenceNotes: "Final results attached",
    });
    expect(toast.success).toHaveBeenCalledWith("Evidence updated. Event details and scores were not changed.");
    expect(toast.error).not.toHaveBeenCalled();
    expect(onSuccess).toHaveBeenCalledOnce();
    expect(onClose).toHaveBeenCalledOnce();
  });

  it("keeps every fact editable for a true personal capability, independent of slug and verification", async () => {
    const user = userEvent.setup();
    const { container } = renderModal({ ...imported, regattaSlug: "not-a-log-slug", verificationStatus: "verified", canEditPersonalResult: true });
    expect(screen.getByRole("dialog", { name: "Edit Regatta Score & Evidence" })).toBeInTheDocument();
    expect(screen.queryByText("Managed result — evidence only")).not.toBeInTheDocument();
    expect(factFields(container)).toHaveLength(10);
    for (const field of factFields(container)) expect(field).toBeEnabled();
    const name = screen.getByPlaceholderText("e.g. Pattaya International Regatta 2026");
    await user.clear(name);
    await user.type(name, "My Club Cup");
    const rank = screen.getByPlaceholderText("e.g. 3");
    await user.clear(rank);
    await user.type(rank, "2");
    await user.selectOptions(screen.getByRole("combobox", { name: "Country / Region" }), "SGP");
    await user.click(screen.getByRole("button", { name: "Save Changes" }));
    await waitFor(() => expect(fetch).toHaveBeenCalledTimes(1));
    const request = vi.mocked(fetch).mock.calls[0][1];
    expect(request?.method).toBe("PATCH");
    expect(JSON.parse(String(request?.body))).toMatchObject({
      resultId: imported.id, sailorId: "sailor-1", name: "My Club Cup",
      rank: 2, totalFleetSize: 15, nettScore: 17, totalScore: 22,
      date: "2026-01-01", endDate: "2026-01-02", venue: "Host Club",
      geography: "SGP", boatClass: "Optimist", division: "Gold",
    });
  });

  it("leaves creation fully editable and posts the new event and scores", async () => {
    const user = userEvent.setup();
    const { container } = renderModal();
    expect(screen.getByRole("dialog", { name: "Upload a result" })).toBeInTheDocument();
    expect(screen.getByText(/does not write or replace an official fleet sheet/)).toBeInTheDocument();
    for (const field of factFields(container)) expect(field).toBeEnabled();
    await user.type(screen.getByPlaceholderText("e.g. Pattaya International Regatta 2026"), "New Personal Cup");
    fireEvent.change(container.querySelector("#regatta-field-date")!, { target: { value: "2026-01-01" } });
    await user.type(screen.getByPlaceholderText("e.g. 3"), "1");
    await user.type(screen.getByPlaceholderText("e.g. 65"), "10");
    await user.type(screen.getByPlaceholderText("e.g. 18.0"), "9");
    await user.click(screen.getByRole("button", { name: "Upload a result" }));
    await waitFor(() => expect(fetch).toHaveBeenCalledTimes(1));
    const request = vi.mocked(fetch).mock.calls[0][1];
    expect(request?.method).toBe("POST");
    expect(JSON.parse(String(request?.body))).toMatchObject({
      sailorId: "sailor-1", name: "New Personal Cup", date: "2026-01-01",
      rank: 1, totalFleetSize: 10, nettScore: 9,
    });
  });

  it("does not report success when the authoritative server rejects the edit", async () => {
    vi.mocked(fetch).mockResolvedValue({ ok: false, json: async () => ({ error: "Reload before editing" }) } as Response);
    const user = userEvent.setup();
    const { onSuccess, onClose } = renderModal({ ...imported, canEditPersonalResult: false });
    await user.click(screen.getByRole("button", { name: "Save Evidence" }));
    await waitFor(() => expect(toast.error).toHaveBeenCalledWith("Reload before editing"));
    expect(toast.success).not.toHaveBeenCalled();
    expect(onSuccess).not.toHaveBeenCalled();
    expect(onClose).not.toHaveBeenCalled();
  });
});

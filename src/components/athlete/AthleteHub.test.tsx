/** @vitest-environment jsdom */
import { act, render, screen, waitFor, within } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { AthleteHub } from "./AthleteHub";

const toast = vi.hoisted(() => ({ success: vi.fn(), error: vi.fn() }));
const confirmMock = vi.hoisted(() => vi.fn().mockResolvedValue(true));
vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), replace: vi.fn(), refresh: vi.fn() }),
}));
vi.mock("@/components/ui/FeedbackProvider", () => ({
  useFeedback: () => ({ toast, confirm: confirmMock }),
}));
vi.mock("@/components/equipment/EquipmentInventory", () => ({
  EquipmentInventory: () => <div data-testid="equipment-inventory" />,
}));

describe("AthleteHub logbook & reflections", () => {
  afterEach(() => vi.unstubAllGlobals());
  beforeEach(() => {
    vi.clearAllMocks();
    vi.stubGlobal(
      "fetch",
      vi.fn().mockImplementation(async (url: string, init?: RequestInit) => {
        if (url.startsWith("/api/account/results")) {
          return {
            ok: true,
            json: async () => ({
              results: [
                {
                  id: "res-1",
                  regattaId: "reg-esr",
                  regattaName: "18th Eastern Seaboard Regatta 2026 — Optimist Gold",
                  regattaSlug: "eastern-seaboard-regatta-2026-optimist-gold",
                  regattaDate: "2026-10-28",
                  regattaEndDate: "2026-11-01",
                  venue: "Royal Varuna Yacht Club, Pattaya, Thailand",
                  boatClass: "Optimist",
                  division: "Gold",
                  rank: 44,
                  totalFleetSize: 68,
                  nettScore: 152,
                  countsForRanking: false,
                  verificationStatus: "verified",
                  evidenceNotes:
                    "Official source name: MIKAELA WONG HUI TING; Source SHA256: f5859b58faa",
                },
              ],
            }),
          };
        }
        if (url.startsWith("/api/account/observations") && (!init?.method || init.method === "GET")) {
          return {
            ok: true,
            json: async () => ({ observations: [] }),
          };
        }
        if (url === "/api/account/observations" && init?.method === "POST") {
          const payload = JSON.parse(String(init.body || "{}"));
          return {
            ok: true,
            json: async () => ({
              ok: true,
              observation: {
                id: "obs-1",
                sailorId: payload.sailorId,
                regattaId: payload.regattaId,
                raceNumber: payload.raceNumber,
                position: payload.position,
                wind: payload.wind,
                note: payload.note,
                isPrivate: payload.isPrivate,
              },
            }),
          };
        }
        return { ok: true, json: async () => ({}) };
      })
    );
  });

  it("shows qualifying total (135), hides audit text, links to unified Edit profile, and saves reflections", async () => {
    const user = userEvent.setup();
    render(
      <AthleteHub
        athletes={[
          {
            id: "sailor-1",
            name: "Mikaela Hui Ting Wong",
            handle: "mikaela-wong",
            sailNumber: "3029",
            club: "SAF Yacht Club",
          },
        ]}
      />
    );

    expect(
      await screen.findByText("18th Eastern Seaboard Regatta 2026 — Optimist Gold")
    ).toBeInTheDocument();
    expect(screen.getByText(/\/ 135/)).toBeInTheDocument();
    expect(screen.queryByText(/Source SHA256/)).not.toBeInTheDocument();

    const tabs = screen.getByRole("tablist", { name: "Logbook sections" });
    expect(within(tabs).getByRole("tab", { name: /Logbook/ })).toBeInTheDocument();
    expect(within(tabs).getByRole("tab", { name: "Equipment" })).toBeInTheDocument();
    expect(within(tabs).getByRole("tab", { name: /Documents/ })).toBeInTheDocument();
    expect(within(tabs).queryByRole("tab", { name: "Profile" })).not.toBeInTheDocument();

    expect(screen.getByRole("link", { name: "Edit profile" })).toHaveAttribute(
      "href",
      "/sailors/mikaela-wong?edit=1"
    );

    await user.click(screen.getByRole("button", { name: "+ Add reflection" }));
    expect(screen.getByText("Regatta reflections", { selector: "h2" })).toBeInTheDocument();

    await user.type(
      screen.getByLabelText("Takeaways & notes"),
      "Strong starts on pin end in 12kt chop."
    );
    await user.click(screen.getByRole("button", { name: "Save reflection" }));

    expect(
      (await screen.findAllByText(/Strong starts on pin end in 12kt chop\./)).length
    ).toBeGreaterThan(0);
    expect(screen.getByRole("button", { name: "Reflections (1)" })).toBeInTheDocument();
  });

  it("consumes a new-regatta link after dismissal, including when switching sailors", async () => {
    window.history.replaceState(null, "", "/athlete?id=sailor-1&tab=results&action=new#logbook");
    const user = userEvent.setup();
    const athletes = [
      { id: "sailor-1", name: "First Sailor", handle: "first", sailNumber: "1", club: "Club" },
      { id: "sailor-2", name: "Second Sailor", handle: "second", sailNumber: "2", club: "Club" },
    ];
    const view = render(<AthleteHub athletes={athletes} initialAction="new" />);
    expect(screen.getByRole("button", { name: "Close regatta form" })).toBeInTheDocument();
    await user.click(screen.getByRole("button", { name: "Close regatta form" }));
    expect(new URL(window.location.href).searchParams.has("action")).toBe(false);
    expect(window.location.hash).toBe("#logbook");
    expect(new URL(window.location.href).searchParams.get("tab")).toBe("results");
    await user.click(screen.getByRole("button", { name: "Second Sailor" }));
    expect(screen.queryByRole("button", { name: "Close regatta form" })).not.toBeInTheDocument();
    const openButton = screen.getByRole("button", { name: "Upload a result" });
    await user.click(openButton);
    expect(screen.getByRole("dialog", { name: "Upload a result" })).toBeInTheDocument();
    await user.keyboard("{Escape}");
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(openButton).toHaveFocus();
    view.unmount();
    render(<AthleteHub athletes={athletes} currentSailorId="sailor-2" />);
    expect(screen.queryByRole("button", { name: "Close regatta form" })).not.toBeInTheDocument();
    window.history.replaceState(null, "", "/");
  });

  it.each([
    { flag: true, verificationStatus: "verified", slug: "centrally-named-event" },
    { flag: false, verificationStatus: "self_reported", slug: "log-spoofed-import" },
    { flag: undefined, verificationStatus: "self_reported", slug: "log-legacy-import" },
    { flag: false, verificationStatus: "verified", slug: "verified-nonranking-import" },
  ])("gates personal controls by capability $flag, not status $verificationStatus or slug $slug", async ({ flag, verificationStatus, slug }) => {
    const user = userEvent.setup();
    vi.mocked(fetch).mockImplementation(async (url, init) => {
      if (init?.method === "DELETE") return { ok: true, json: async () => ({}) } as Response;
      if (String(url).startsWith("/api/account/results")) {
        return { ok: true, json: async () => ({ results: [{
          id: "cap-result", regattaId: "cap-event", regattaName: "Capability Cup",
          regattaDate: "2026-01-01", regattaSlug: slug, rank: 2,
          countsForRanking: false, canEditPersonalResult: flag, verificationStatus,
        }] }) } as Response;
      }
      return { ok: true, json: async () => ({ observations: [] }) } as Response;
    });
    render(<AthleteHub athletes={[{ id: "cap-sailor", name: "Capability Sailor", handle: "cap" }]} />);
    expect(await screen.findByText("Capability Cup")).toBeInTheDocument();
    if (flag === true) {
      expect(screen.getByText("Personal log")).toBeInTheDocument();
      await user.click(screen.getByRole("button", { name: "Edit / Evidence" }));
      expect(screen.getByRole("dialog", { name: "Edit Regatta Score & Evidence" })).toBeInTheDocument();
      expect(screen.getByPlaceholderText("e.g. 3")).toBeEnabled();
      await user.click(screen.getByRole("button", { name: "Close regatta form" }));
      await user.click(screen.getByRole("button", { name: "Delete" }));
      await waitFor(() => expect(fetch).toHaveBeenCalledWith("/api/account/results", expect.objectContaining({
        method: "DELETE", body: JSON.stringify({ resultId: "cap-result" }),
      })));
      expect(confirmMock).toHaveBeenCalledOnce();
    } else {
      expect(screen.queryByText("Personal log")).not.toBeInTheDocument();
      expect(screen.queryByRole("button", { name: "Delete" })).not.toBeInTheDocument();
      expect(screen.queryByRole("button", { name: "Edit / Evidence" })).not.toBeInTheDocument();
      await user.click(screen.getByRole("button", { name: "Edit evidence" }));
      expect(screen.getByRole("dialog", { name: "Edit Regatta Evidence" })).toBeInTheDocument();
      expect(screen.getByPlaceholderText("e.g. 3")).toBeDisabled();
      expect(confirmMock).not.toHaveBeenCalled();
      expect(vi.mocked(fetch).mock.calls.some(([, init]) => init?.method === "DELETE")).toBe(false);
    }
  });

  it("does not delete a result when its workspace is switched while confirmation is pending", async () => {
    const user = userEvent.setup();
    let resolveConfirmation!: (confirmed: boolean) => void;
    confirmMock.mockReturnValueOnce(new Promise<boolean>((resolve) => { resolveConfirmation = resolve; }));
    vi.mocked(fetch).mockImplementation(async (url) => String(url).startsWith("/api/account/results")
      ? { ok: true, json: async () => ({ results: [{
        id: "personal-result", regattaId: "personal-event", regattaName: "Personal Cup",
        regattaDate: "2026-01-01", rank: 2, countsForRanking: false, canEditPersonalResult: true,
      }] }) } as Response
      : { ok: true, json: async () => ({ observations: [] }) } as Response);
    render(<AthleteHub athletes={[
      { id: "first", name: "First Sailor", handle: "first" },
      { id: "second", name: "Second Sailor", handle: "second" },
    ]} />);
    await user.click(await screen.findByRole("button", { name: "Delete" }));
    expect(confirmMock).toHaveBeenCalledOnce();
    await user.click(screen.getByRole("button", { name: "Second Sailor" }));
    await act(async () => { resolveConfirmation(true); });
    expect(vi.mocked(fetch).mock.calls.some(([, init]) => init?.method === "DELETE")).toBe(false);
  });

  it("lets a claimed owner attach evidence to an official ranking row", async () => {
    const user = userEvent.setup();
    vi.mocked(fetch).mockImplementation(async (url) => String(url).startsWith("/api/account/results")
      ? { ok: true, json: async () => ({ results: [{
        id: "rank-result", regattaId: "rank-event", regattaName: "National Ranking Cup",
        regattaDate: "2026-03-01", rank: 4, countsForRanking: true, canEditPersonalResult: false,
        verificationStatus: "verified",
      }] }) } as Response
      : { ok: true, json: async () => ({ observations: [] }) } as Response);
    render(<AthleteHub athletes={[{ id: "rank-sailor", name: "Ranking Sailor", handle: "rank" }]} />);
    expect(await screen.findByText("National Ranking Cup")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Delete" })).not.toBeInTheDocument();
    await user.click(screen.getByRole("button", { name: "Attach evidence" }));
    expect(screen.getByRole("dialog", { name: "Edit Regatta Evidence" })).toBeInTheDocument();
    expect(screen.getByPlaceholderText("e.g. 3")).toBeDisabled();
  });
});

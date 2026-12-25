/** @vitest-environment jsdom */
import { describe, expect, it, vi, beforeEach } from "vitest";
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { ClaimPanel } from "./ClaimPanel";
import { trackClientUsage } from "@/lib/clientUsage";

vi.mock("@/lib/clientUsage", () => ({
  getAcquisition: () => ({ source: "direct", device: "desktop", refHost: null }),
  getUsageSessionId: () => "sess-test",
  getVisitorId: () => "vid-test",
  trackClientUsage: vi.fn(),
}));
vi.mock("@/lib/claimTelemetry", async (importOriginal) => ({
  ...await importOriginal<typeof import("@/lib/claimTelemetry")>(),
  getClaimJourneyId: () => "00000000-0000-4000-8000-000000000001",
}));

async function fillClaimForm(
  user: ReturnType<typeof userEvent.setup>,
  noteText: string
) {
  await user.selectOptions(
    screen.getByRole("combobox", { name: /relation/i }),
    "parent"
  );
  const note = screen.getByPlaceholderText(/parent of test sailor/i);
  await user.clear(note);
  await user.type(note, noteText);
}

describe("ClaimPanel UI", () => {
  beforeEach(() => {
    vi.restoreAllMocks();
    vi.clearAllMocks();
  });

  it("keeps submit disabled until relation and note are ready", async () => {
    const user = userEvent.setup();
    render(
      <ClaimPanel
        sailorId="s1"
        sailorName="Test Sailor"
        sailNumber="SGP 115"
        onClose={() => {}}
        onResult={() => {}}
      />
    );

    const button = screen.getByRole("button", { name: /request review/i });
    const note = screen.getByPlaceholderText(/parent of test sailor/i);
    expect(button).toBeDisabled();

    await user.type(note, "Parent of Test Sailor at CSC");
    expect(button).toBeDisabled();

    await user.selectOptions(
      screen.getByRole("combobox", { name: /relation/i }),
      "parent"
    );
    expect(
      screen.getByText("Verification note (required)")
    ).toBeInTheDocument();
    expect(
      screen.getByLabelText("Verification note")
    ).toBeInTheDocument();
    expect(button).toBeEnabled();
  });

  it("submits a claim and reports pending on success", async () => {
    const user = userEvent.setup();
    const onClose = vi.fn();
    const onResult = vi.fn();

    vi.stubGlobal(
      "fetch",
      vi.fn(async (input: RequestInfo | URL) => {
        const url = String(input);
        if (url.includes("ensure-profile")) {
          return new Response("{}", { status: 200 });
        }
        return new Response(
          JSON.stringify({
            ok: true,
            message: "Claim submitted for Test Sailor.",
          }),
          { status: 200 }
        );
      })
    );

    render(
      <ClaimPanel
        sailorId="s1"
        sailorName="Test Sailor"
        sailNumber="SGP 115"
        onClose={onClose}
        onResult={onResult}
      />
    );

    await fillClaimForm(user, "Parent of Test Sailor at CSC");
    await user.click(screen.getByRole("button", { name: /request review/i }));

    await waitFor(() => {
      expect(onResult).toHaveBeenCalledWith(
        "pending",
        "Claim submitted for Test Sailor."
      );
      expect(onClose).toHaveBeenCalled();
    });
    expect(trackClientUsage).toHaveBeenCalledOnce();
    expect(trackClientUsage).toHaveBeenCalledWith("claim_submit_attempt", "/claim-flow", { journeyId: "00000000-0000-4000-8000-000000000001", ref: null });
  });

  it("surfaces API errors without closing", async () => {
    const user = userEvent.setup();
    const onClose = vi.fn();
    const onResult = vi.fn();

    vi.stubGlobal(
      "fetch",
      vi.fn(async (input: RequestInfo | URL) => {
        const url = String(input);
        if (url.includes("ensure-profile")) {
          return new Response("{}", { status: 200 });
        }
        return new Response(JSON.stringify({ error: "Already claimed" }), {
          status: 400,
        });
      })
    );

    render(
      <ClaimPanel
        sailorId="s1"
        sailorName="Test Sailor"
        onClose={onClose}
        onResult={onResult}
      />
    );

    await fillClaimForm(user, "Parent of Test Sailor at CSC");
    await user.click(screen.getByRole("button", { name: /request review/i }));

    await waitFor(() => {
      expect(onResult).toHaveBeenCalledWith("error", "Already claimed");
    });
    expect(onClose).not.toHaveBeenCalled();
    expect(trackClientUsage).toHaveBeenCalledWith("claim_submit_error", "/claim-flow", { journeyId: "00000000-0000-4000-8000-000000000001", ref: null, errorKind: "request_rejected" });
    expect(JSON.stringify(vi.mocked(trackClientUsage).mock.calls)).not.toMatch(/Already claimed|Test Sailor|CSC/);
  });

  it("submits claim with referral source selection and others write-in", async () => {
    const user = userEvent.setup();
    const onClose = vi.fn();
    const onResult = vi.fn();
    let submittedBody: Record<string, unknown> | null = null;

    vi.stubGlobal(
      "fetch",
      vi.fn(async (_input: RequestInfo | URL, init?: RequestInit) => {
        if (init?.body) {
          submittedBody = JSON.parse(String(init.body));
        }
        return new Response(
          JSON.stringify({
            ok: true,
            message: "Claim submitted for Test Sailor.",
          }),
          { status: 200 }
        );
      })
    );

    render(
      <ClaimPanel
        sailorId="s1"
        sailorName="Test Sailor"
        onClose={onClose}
        onResult={onResult}
      />
    );

    await fillClaimForm(user, "Parent of Test Sailor at CSC");
    await user.selectOptions(
      screen.getByRole("combobox", { name: /how did you hear about sailorpath/i }),
      "Others"
    );
    const otherInput = screen.getByPlaceholderText(/please specify/i);
    await user.type(otherInput, "WhatsApp group");

    await user.click(screen.getByRole("button", { name: /request review/i }));

    await waitFor(() => {
      expect(submittedBody).toMatchObject({
        sailorId: "s1",
        relation: "parent",
        heardAbout: "Others: WhatsApp group",
        journeyId: "00000000-0000-4000-8000-000000000001",
      });
      expect(onClose).toHaveBeenCalled();
    });
    expect(JSON.stringify(vi.mocked(trackClientUsage).mock.calls)).not.toMatch(/WhatsApp|Test Sailor|CSC/);
  });
});

/** @vitest-environment jsdom */
import { render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
const {push, track} = vi.hoisted(() => ({push:vi.fn(), track:vi.fn()}));
vi.mock("next/navigation",()=>({useRouter:()=>({push,replace:vi.fn(),refresh:vi.fn()})}));
vi.mock("next/dynamic",()=>({default:()=>()=>null}));
vi.mock("@/components/ui/FeedbackProvider",()=>({useFeedback:()=>({toast:{error:vi.fn()},confirm:vi.fn()})}));
vi.mock("@/lib/supabase/browser",()=>({createBrowserSupabase:vi.fn()}));
vi.mock("@/lib/clientUsage",()=>({trackClientUsage:track}));
import { SailorProfileView } from "@/components/SailorProfileView";
import { ProfileOwnerEditor, type ProfileOwnerForm } from "./ProfileOwnerEditor";
import { markClaimSignInStart, takeClaimAuthReturn } from "@/lib/claimTelemetry";

describe("public profile access",()=>{
  beforeEach(() => { push.mockClear(); track.mockClear(); sessionStorage.clear(); });
  afterEach(() => { vi.unstubAllGlobals(); });
  it("leads with the sailor and distinguishes following from reviewed profile access",async()=>{
    render(<SailorProfileView initialSailor={{id:"s1",name:"Public Sailor",handle:"public-sailor",nationality:"SGP"}} initialResults={[]} initialEquipment={{}} followControl={{sailorId:"s1",following:false,disabled:false}} />);
    const identity=screen.getByRole("heading",{name:"Public Sailor"});
    const request=screen.getByRole("button",{name:"Request profile access"});
    expect(identity.compareDocumentPosition(request) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(request).toHaveAttribute("title", expect.stringContaining("We review requests before granting access"));
    expect(screen.getByRole("button", { name: "Follow" })).toHaveAttribute("title", expect.stringContaining("Following feed"));
    expect(screen.queryByText(/Follow to keep this sailor’s results in your Following feed/)).toBeNull();
    expect(screen.getByRole("button",{name:"Follow"})).toBeEnabled();
    await userEvent.click(request);
    expect(push).toHaveBeenCalledWith("/login?next=%2Fsailors%2Fpublic-sailor%3Fclaim%3D1");
    expect(track).toHaveBeenCalledWith("claim_cta_click", null, { ref: null });
  });

  it("preserves the selected profile and ref without making them an external redirect", async () => {
    render(<SailorProfileView initialSailor={{ id: "fixture", name: "Fixture Sailor", handle: "fixture sailor/one" }} initialResults={[]} initialEquipment={{}} claimRef="fixture-campaign" />);
    await userEvent.click(screen.getByRole("button", { name: "Request profile access" }));
    const destination = new URL(push.mock.calls[0][0], "https://sailorpath.com").searchParams.get("next");
    expect(destination).toBe("/sailors/fixture%20sailor%2Fone?claim=1&ref=fixture-campaign");
    expect(track).toHaveBeenCalledWith("claim_cta_click", null, { ref: "fixture-campaign" });
  });

  it("reopens the existing form for an eligible signed-in claim-intent return", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(Response.json({ claims: [] })));
    render(<SailorProfileView initialSailor={{ id: "fixture", name: "Fixture Sailor", handle: "fixture-sailor" }} initialResults={[]} initialEquipment={{}} isLoggedIn canClaim initialClaimOpen claimRef="fixture-campaign" />);
    expect(screen.getByRole("region", { name: "Claim sailor profile" })).toBeVisible();
    expect(screen.getByLabelText("Verification note")).toBeVisible();
    expect(screen.getByRole("button", { name: "Submit claim" })).toBeDisabled();
    expect(track).toHaveBeenCalledWith("claim_form_open", null, { ref: "fixture-campaign" });
    expect(track).toHaveBeenCalledWith("claim_form_view", "/claim-flow", { ref: "fixture-campaign" });
  });

  it("credits actual authenticated claim returns once without participant metadata", () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(Response.json({ claims: [] })));
    const journeyId = markClaimSignInStart();
    expect(journeyId).toBeTruthy();
    const props = { initialSailor: { id: "fixture", name: "Fixture Sailor", handle: "fixture-sailor" }, initialResults: [], initialEquipment: {}, isLoggedIn: true, canClaim: true, initialClaimOpen: true };
    const view = render(<SailorProfileView {...props} />);
    view.rerender(<SailorProfileView {...props} />);
    expect(track.mock.calls.filter(([event]) => event === "claim_auth_return")).toEqual([["claim_auth_return", "/claim-flow", { journeyId }]]);
    expect(takeClaimAuthReturn()).toBeNull();
  });

  it("does not consume a claim-auth marker during unrelated authenticated profile browsing", () => {
    const journeyId = markClaimSignInStart();
    render(<SailorProfileView initialSailor={{ id: "fixture", name: "Fixture Sailor", handle: "fixture-sailor" }} initialResults={[]} initialEquipment={{}} isLoggedIn canClaim={false} />);
    expect(track.mock.calls.some(([event]) => event === "claim_auth_return")).toBe(false);
    expect(takeClaimAuthReturn()).toBe(journeyId);
  });

  it("does not open a claim form when server eligibility is absent", () => {
    render(<SailorProfileView initialSailor={{ id: "fixture", name: "Fixture Sailor", handle: "fixture-sailor" }} initialResults={[]} initialEquipment={{}} isLoggedIn profileClaimed initialClaimOpen canClaim={false} />);
    expect(screen.queryByRole("region", { name: "Claim sailor profile" })).not.toBeInTheDocument();
    expect(track).not.toHaveBeenCalled();
  });

  it("keeps a pending request out of the form and offers only the current account's logbook", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(Response.json({ claims: [{ sailorId: "fixture", status: "pending" }] })));
    render(<SailorProfileView initialSailor={{ id: "fixture", name: "Fixture Sailor", handle: "fixture-sailor" }} initialResults={[]} initialEquipment={{}} isLoggedIn canClaim />);
    await waitFor(() => expect(screen.getByText("Claim pending review")).toBeVisible());
    expect(screen.queryByRole("region", { name: "Claim sailor profile" })).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "your private logbook" })).toHaveAttribute("href", "/logbook");
    expect(screen.getByRole("link", { name: "My account" })).toHaveAttribute("href", "/account");
    expect(screen.getByText(/It belongs to your account and does not require a profile claim/)).toBeVisible();
  });

  it("omits Add note on public regatta rows and renders unified Edit profile modal dialog", async () => {
    const onSave = vi.fn();
    const onClose = vi.fn();
    const user = userEvent.setup();
    const emptyForm: ProfileOwnerForm = {
      bio: "Optimist Gold sailor",
      instagram: "",
      handle: "owner-sailor",
      school: "Test School",
      club: "CSC",
      sailNumber: "3029",
      sailNumberIlca4: "",
      boardNumber: "",
      dob: "",
      weight: "",
      hullBrand: "",
      sailMake: "",
      foilBrand: "",
      mast: "",
      equipmentNotes: "",
      hullBrandIlca4: "",
      sailMakeIlca4: "",
      foilBrandIlca4: "",
      mastIlca4: "",
      equipmentNotesIlca4: "",
    };

    render(
      <>
        <SailorProfileView
          initialSailor={{ id: "s1", name: "Owner Sailor", handle: "owner-sailor", nationality: "SGP" }}
          initialResults={[
            {
              id: "res-1",
              regattaId: "r1",
              regattaName: "Singapore Nationals",
              regattaDate: "2026-09-01",
              division: "Gold",
              rank: 4,
              totalFleetSize: 80,
              geography: "SGP",
              countsForRanking: true,
            },
            {
              id: "res-2",
              regattaId: "r2",
              regattaName: "Cincapura Silver",
              regattaDate: "2026-05-01",
              division: "Silver",
              rank: 12,
              totalFleetSize: 60,
              geography: "SGP",
              countsForRanking: true,
            },
            {
              id: "res-3",
              regattaId: "r3",
              regattaName: "Eastern Seaboard",
              regattaDate: "2026-10-28",
              division: "Gold",
              rank: 44,
              totalFleetSize: 68,
              geography: "THA",
              countsForRanking: false,
            },
          ]}
          initialEquipment={{}}
          isOwner
          isLoggedIn
          profileClaimed
        />
        <ProfileOwnerEditor
          isOpen
          onClose={onClose}
          form={emptyForm}
          setForm={vi.fn()}
          publicVisibility={{
            showSchoolOnPublicProfile: true,
            showEquipmentOnPublicProfile: false,
            showSocialLinksOnPublicProfile: false,
            showSailingMilestonesOnPublicProfile: true,
          }}
          setPublicVisibility={vi.fn()}
          saveBusy={false}
          saveMsg={null}
          onSave={onSave}
        />
      </>
    );

    expect(screen.queryByRole("button", { name: /Add note/i })).not.toBeInTheDocument();
    await user.click(screen.getByRole("tab", { name: /Regattas/i }));
    expect(screen.getByText("SG Gold")).toBeInTheDocument();
    expect(screen.getByText("SG Silver")).toBeInTheDocument();
    expect(screen.queryByText("Silver fleet")).not.toBeInTheDocument();
    expect(screen.queryByText("Overseas")).not.toBeInTheDocument();
    expect(screen.queryByText("Gold")).not.toBeInTheDocument();
    expect(screen.queryByText("Silver")).not.toBeInTheDocument();
    expect(screen.queryByText("Fleet")).not.toBeInTheDocument();
    const dialogTitle = screen.getByText("Edit profile", { selector: "h2" });
    expect(dialogTitle.closest("dialog")).toHaveAttribute("open");
    await user.click(screen.getByRole("button", { name: "Save changes" }));
    expect(onSave).toHaveBeenCalledTimes(1);
  });
});

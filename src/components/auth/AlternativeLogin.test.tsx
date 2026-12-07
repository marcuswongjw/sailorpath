/** @vitest-environment jsdom */
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { AlternativeLogin } from "./AlternativeLogin";
import { PhoneLoginSettings } from "./PhoneLoginSettings";

const auth = vi.hoisted(() => ({
  signInWithOAuth: vi.fn(), signInWithOtp: vi.fn(), updateUser: vi.fn(), verifyOtp: vi.fn(),
}));
vi.mock("@/lib/supabase/browser", () => ({ createBrowserSupabase: () => ({ auth }) }));

describe("alternative authentication", () => {
  beforeEach(() => {
    vi.clearAllMocks();
    auth.signInWithOAuth.mockResolvedValue({ error: null });
    auth.signInWithOtp.mockResolvedValue({ error: null });
    auth.updateUser.mockResolvedValue({ error: null });
    auth.verifyOtp.mockResolvedValue({ error: null });
  });

  it("does not expose unconfigured methods", () => {
    const { container } = render(<AlternativeLogin next="/account" googleEnabled={false} phoneEnabled={false} />);
    expect(container).toBeEmptyDOMElement();
  });

  it("starts Google sign-in with a safe callback and destination", async () => {
    const user = userEvent.setup();
    render(<AlternativeLogin next="/account" googleEnabled phoneEnabled={false} />);
    await user.click(screen.getByRole("button", { name: "Continue with Google" }));
    expect(auth.signInWithOAuth).toHaveBeenCalledWith({ provider: "google", options: { redirectTo: `${window.location.origin}/auth/callback?next=%2Faccount` } });
  });

  it("sends an SMS only to a linked account and requires an international number", async () => {
    const user = userEvent.setup();
    render(<AlternativeLogin next="/account" googleEnabled={false} phoneEnabled />);
    await user.click(screen.getByRole("button", { name: /log in with mobile/i }));
    await user.type(screen.getByLabelText("Mobile number"), "91234567");
    await user.click(screen.getByRole("button", { name: "Send code" }));
    expect(auth.signInWithOtp).not.toHaveBeenCalled();
    await user.clear(screen.getByLabelText("Mobile number"));
    await user.type(screen.getByLabelText("Mobile number"), "+65 9123 4567");
    await user.click(screen.getByRole("button", { name: "Send code" }));
    expect(auth.signInWithOtp).toHaveBeenCalledWith({ phone: "+6591234567", options: { shouldCreateUser: false } });
    expect(screen.getByLabelText("SMS code")).toBeInTheDocument();
  });

  it("leaves the user signed out when an SMS code is rejected", async () => {
    const user = userEvent.setup();
    auth.verifyOtp.mockResolvedValue({ data: { session: null }, error: new Error("invalid code") });
    render(<AlternativeLogin next="/account" googleEnabled={false} phoneEnabled />);
    await user.click(screen.getByRole("button", { name: /log in with mobile/i }));
    await user.type(screen.getByLabelText("Mobile number"), "+65 9123 4567");
    await user.click(screen.getByRole("button", { name: "Send code" }));
    await user.type(screen.getByLabelText("SMS code"), "123456");
    await user.click(screen.getByRole("button", { name: "Verify and log in" }));
    expect(auth.verifyOtp).toHaveBeenCalledWith({ phone: "+6591234567", token: "123456", type: "sms" });
    expect(screen.getByRole("alert")).toHaveTextContent("The code could not be verified");
  });

  it("links a phone only after verifying its phone-change code", async () => {
    const user = userEvent.setup();
    render(<PhoneLoginSettings />);
    await user.type(screen.getByLabelText("Mobile number"), "+65 9123 4567");
    await user.click(screen.getByRole("button", { name: "Send verification code" }));
    expect(auth.updateUser).toHaveBeenCalledWith({ phone: "+6591234567" });
    expect(screen.queryByText(/your mobile number is verified/i)).not.toBeInTheDocument();
    await user.type(screen.getByLabelText("SMS code"), "123456");
    await user.click(screen.getByRole("button", { name: "Verify number" }));
    expect(auth.verifyOtp).toHaveBeenCalledWith({ phone: "+6591234567", token: "123456", type: "phone_change" });
    expect(screen.getByText(/your mobile number is verified/i)).toBeInTheDocument();
  });
});

/** @vitest-environment jsdom */
import { render, screen } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { describe, expect, it, vi } from "vitest";
import { LoginForm } from "./LoginForm";

vi.mock("next/navigation", () => ({
  useSearchParams: () => new URLSearchParams("next=/account"),
}));

describe("login sign-in buttons", () => {
  it("shows only email login when no provider is configured", () => {
    render(<LoginForm telegramEnabled={false} googleEnabled={false} />);
    expect(screen.getByRole("heading", { name: "Log in or sign up" })).toBeInTheDocument();
    expect(screen.queryByText(/create your account automatically/i)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: "Continue with Telegram" })).not.toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Continue with Google" })).not.toBeInTheDocument();
    expect(screen.queryByRole("checkbox")).not.toBeInTheDocument();
    expect(screen.queryByText(/or use email/i)).not.toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Log in" })).toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Create an account with email" })).toHaveAttribute(
      "href",
      "/register?next=%2Faccount"
    );
  });

  it("puts Google first as the primary action when configured", () => {
    render(<LoginForm telegramEnabled={false} googleEnabled />);
    const google = screen.getByRole("button", { name: "Continue with Google" });
    expect(google.className).toContain("sp-btn-primary");
    const email = screen.getByLabelText("Email");
    // Google button must come before the email field in the document.
    expect(google.compareDocumentPosition(email) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    const submit = screen.getByRole("button", { name: "Log in with email" });
    expect(submit.className).not.toContain("sp-btn-primary");
    expect(screen.getByText(/or use email/i)).toBeInTheDocument();
    expect(screen.getByText("Continue with Google to get started.")).toBeInTheDocument();
    expect(
      screen.getByText("New here? Google creates your account automatically.")
    ).toBeInTheDocument();
    expect(screen.getByText(/We never ask for a phone number/)).toBeInTheDocument();
    expect(screen.queryByText(/Telegram/)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: "Create an account with email" })).not.toBeInTheDocument();
  });

  it("offers Telegram as a secondary option beside email login", () => {
    render(<LoginForm telegramEnabled googleEnabled={false} />);
    const link = screen.getByRole("link", { name: "Continue with Telegram" });
    expect(link).toHaveAttribute("href", "/auth/telegram?next=%2Faccount");
    expect(link.className).not.toContain("sp-btn-primary");
    expect(link.getAttribute("href")).not.toContain("phone");
    expect(link.getAttribute("href")).not.toContain("updates=1");
    expect(screen.queryByRole("button", { name: "Continue with Google" })).not.toBeInTheDocument();
    expect(screen.getByText(/We never ask for a phone number/)).toBeInTheDocument();
  });

  it("offers Google and Telegram together when both are configured", () => {
    render(<LoginForm telegramEnabled googleEnabled />);
    const google = screen.getByRole("button", { name: "Continue with Google" });
    const telegram = screen.getByRole("link", { name: "Continue with Telegram" });
    expect(google.className).toContain("sp-btn-primary");
    expect(telegram.className).not.toContain("sp-btn-primary");
    expect(google.compareDocumentPosition(telegram) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy();
    expect(
      screen.getByText("New here? Google or Telegram creates your account automatically.")
    ).toBeInTheDocument();
    expect(screen.getByText(/We never ask for a phone number/)).toBeInTheDocument();
  });

  it("keeps Telegram message opt-in unticked until the person chooses it", async () => {
    const user = userEvent.setup();
    render(<LoginForm telegramEnabled googleEnabled telegramBotEnabled />);
    const link = screen.getByRole("link", { name: "Continue with Telegram" });
    const choice = screen.getByRole("checkbox", { name: /Let SailorPath message me on Telegram/ });
    expect(choice).not.toBeChecked();
    expect(link.getAttribute("href")).not.toContain("updates=1");
    await user.click(choice);
    expect(link.getAttribute("href")).toContain("updates=1");
    expect(link.getAttribute("href")).not.toContain("phone");
    expect(screen.getByRole("button", { name: "Continue with Google" })).toBeInTheDocument();
  });
});

describe("login context", () => {
  const tanQi = {
    name: "Tan Qi",
    nationality: "SGP",
    sailNumber: "3026",
    club: "Constant Wind SeaSports",
    claimed: false,
  };

  it("shows the sailor card and claim heading for a profile claim", () => {
    render(
      <LoginForm
        telegramEnabled
        googleEnabled
        context={{ kind: "claim", handle: "tan-qi" }}
        sailor={tanQi}
      />
    );
    expect(screen.getByText("Profile claim")).toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "Claim Tan Qi's profile" })).toBeInTheDocument();
    const card = screen.getByTestId("login-claim-card");
    expect(card).toHaveTextContent("Tan Qi");
    expect(card).toHaveTextContent("TQ");
    expect(card).toHaveTextContent("SGP 3026 · Constant Wind SeaSports");
    expect(card).toHaveTextContent("Unclaimed");
    // Card sits above the heading.
    expect(
      card.compareDocumentPosition(screen.getByRole("heading")) & Node.DOCUMENT_POSITION_FOLLOWING
    ).toBeTruthy();
    expect(screen.getByRole("link", { name: "Browse profiles →" })).toHaveAttribute("href", "/sailors");
    expect(screen.queryByText("Continue with Google to get started.")).not.toBeInTheDocument();
  });

  it("falls back to the generic claim heading without the card", () => {
    render(
      <LoginForm telegramEnabled googleEnabled context={{ kind: "claim", handle: "nobody" }} />
    );
    expect(screen.getByRole("heading", { name: "Claim your sailor profile" })).toBeInTheDocument();
    expect(screen.queryByTestId("login-claim-card")).not.toBeInTheDocument();
  });

  it("hides the Unclaimed pill for an already claimed profile", () => {
    render(
      <LoginForm
        telegramEnabled
        googleEnabled
        context={{ kind: "claim", handle: "tan-qi" }}
        sailor={{ ...tanQi, claimed: true }}
      />
    );
    expect(screen.getByTestId("login-claim-card")).not.toHaveTextContent("Unclaimed");
  });

  it("uses the selection heading with the class name", () => {
    render(
      <LoginForm
        telegramEnabled
        googleEnabled
        context={{ kind: "selection", classLabel: "Optimist" }}
      />
    );
    expect(screen.getByText("Selection trials")).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "See the projected National Squad & Selection Trials" })
    ).toBeInTheDocument();
    expect(
      screen.getByText("This Optimist leaderboard is available to signed-in accounts.")
    ).toBeInTheDocument();
    expect(screen.queryByRole("link", { name: "Browse profiles →" })).not.toBeInTheDocument();
  });

  it("uses the squad and logbook headings", () => {
    const { rerender } = render(
      <LoginForm telegramEnabled googleEnabled context={{ kind: "squad" }} />
    );
    expect(screen.getByRole("heading", { name: "Sign in to see squad status" })).toBeInTheDocument();
    rerender(<LoginForm telegramEnabled googleEnabled context={{ kind: "logbook" }} />);
    expect(screen.getByRole("heading", { name: "Open your private logbook" })).toBeInTheDocument();
    expect(screen.getByText("Private logbook")).toBeInTheDocument();
  });
});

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

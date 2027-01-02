/** @vitest-environment jsdom */
import { render, waitFor } from "@testing-library/react";
import { beforeEach, describe, expect, it, vi } from "vitest";
import { AuthReturnBeacon } from "./AuthReturnBeacon";

const trackClientUsage = vi.fn();
vi.mock("@/lib/clientUsage", () => ({
  trackClientUsage: (...args: unknown[]) => trackClientUsage(...args),
}));

function goTo(path: string) {
  window.history.replaceState(null, "", path);
}

describe("AuthReturnBeacon", () => {
  beforeEach(() => {
    trackClientUsage.mockReset();
  });

  it("records a new Google account as register and strips the marker", async () => {
    goTo("/account?welcome=1&sp_auth=new");
    render(<AuthReturnBeacon />);
    await waitFor(() =>
      expect(trackClientUsage).toHaveBeenCalledWith("register", "/login", { mode: "google" })
    );
    expect(window.location.pathname + window.location.search).toBe("/account?welcome=1");
  });

  it("records a returning Google account as login", async () => {
    goTo("/sailors/tan-qi?claim=1&sp_auth=returning");
    render(<AuthReturnBeacon />);
    await waitFor(() =>
      expect(trackClientUsage).toHaveBeenCalledWith("login", "/login", { mode: "google" })
    );
    const url = new URL(window.location.href);
    expect(url.searchParams.has("sp_auth")).toBe(false);
    expect(url.searchParams.get("claim")).toBe("1");
  });

  it("records a new Telegram account as register with mode telegram", async () => {
    goTo("/account?sp_auth=new.telegram#settings");
    render(<AuthReturnBeacon />);
    await waitFor(() =>
      expect(trackClientUsage).toHaveBeenCalledWith("register", "/login", { mode: "telegram" })
    );
    expect(window.location.pathname + window.location.search + window.location.hash).toBe(
      "/account#settings"
    );
  });

  it("records a returning Telegram account as login with mode telegram", async () => {
    goTo("/sailors/tan-qi?claim=1&sp_auth=returning.telegram");
    render(<AuthReturnBeacon />);
    await waitFor(() =>
      expect(trackClientUsage).toHaveBeenCalledWith("login", "/login", { mode: "telegram" })
    );
  });

  it("does nothing without the marker", async () => {
    goTo("/account?welcome=1");
    render(<AuthReturnBeacon />);
    await waitFor(() => expect(window.location.search).toBe("?welcome=1"));
    expect(trackClientUsage).not.toHaveBeenCalled();
  });

  it("ignores unknown marker values", async () => {
    goTo("/account?sp_auth=other");
    render(<AuthReturnBeacon />);
    await waitFor(() => expect(window.location.search).toBe("?sp_auth=other"));
    expect(trackClientUsage).not.toHaveBeenCalled();
  });
});

/** @vitest-environment jsdom */
import { fireEvent, render, screen, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import ClaimProfilePage, { metadata } from "./page";

afterEach(() => vi.unstubAllGlobals());

type SearchParams = { [key: string]: string | string[] | undefined };
const renderPage = async (params: SearchParams = {}) => render(await ClaimProfilePage({ searchParams: Promise.resolve(params) }));
const loginReturn = () => {
  const href = screen.getByRole("link", { name: "Log in or sign up" }).getAttribute("href")!;
  const login = new URL(href, "https://sailorpath.test");
  expect(login.pathname).toBe("/login");
  expect([...login.searchParams.keys()]).toEqual(["next"]);
  return login.searchParams.get("next");
};

describe("claim landing page", () => {
  it("promises reviewed management of only the matched public profile, not private logbook access", async () => {
    const { container } = await renderPage();
    expect(screen.getByRole("heading", { level: 1 })).toHaveTextContent("Claim your sailor profile");
    expect(screen.getByText(/An approved claim enables verified management/)).toHaveTextContent(
      "An approved claim enables verified management of the matched public sailor profile and its privacy controls.",
    );
    expect(screen.getByText(/Creating an account does/)).toHaveTextContent("not create or claim a public sailor profile");
    expect(screen.getByText(/On the sailor profile page/)).toHaveTextContent(
      "Once reviewed and approved, you can manage the matched public profile and its privacy controls",
    );
    expect(screen.getByRole("link", { name: "Sailing workspace" })).toHaveAttribute("href", "/account/parent");
    expect(container).not.toHaveTextContent(/unlock|equipment locker|equipment records/i);
    expect(metadata.description).toContain("An approved claim");
    expect(metadata.description).not.toMatch(/logbook|unlock/i);
  });

  it("clearly separates account-owned sign-in-only logbooks from profile claims", async () => {
    await renderPage();
    const logbook = screen.getByRole("complementary");
    expect(within(logbook).getByRole("heading")).toHaveTextContent("Looking for your private logbook?");
    expect(logbook).toHaveTextContent("Your private logbook is owned by your account. Sign in to use it; no profile claim is needed.");
    expect(logbook).toHaveTextContent("Claiming a public profile does not grant access to another account’s private logbook.");
    expect(logbook).not.toHaveTextContent(/guardian|coach|equipment/i);
    expect(within(logbook).getByRole("link", { name: "Open my private logbook →" })).toHaveAttribute("href", "/logbook");
  });

  it("returns generic sign-in to the claim landing instead of the sailor directory", async () => {
    await renderPage();
    expect(screen.getByRole("link", { name: "Log in or sign up" })).toHaveAttribute("href", "/login?next=%2Fclaim-profile");
    expect(loginReturn()).toBe("/claim-profile");
    expect(screen.getByRole("link", { name: "Browse full sailor directory →" })).toHaveAttribute("href", "/sailors");
  });

  it("answers claim questions and links the complete approved guide without replacing sign-in or search", async () => {
    await renderPage({ ref: "home_claim" });
    const faq = screen.getByRole("region", { name: "Profile claim questions" });
    expect(faq).toHaveTextContent("Verified management of the matched public sailor profile and its privacy controls.");
    expect(faq).toHaveTextContent("Public profiles and results can be browsed without an account.");
    expect(faq).toHaveTextContent("A claim does not open another account’s journal.");
    expect(faq).toHaveTextContent("Management access follows approval.");
    expect(within(faq).getByRole("link", { name: "Read the step-by-step claim guide →" })).toHaveAttribute("href", "/news/how-to-claim-your-sailorpath-profile");
    expect(loginReturn()).toBe("/claim-profile?ref=home_claim");
    expect(screen.getByRole("searchbox")).toBeInTheDocument();
  });

  it("awaits searchParams and preserves only the bounded campaign in generic sign-in", async () => {
    const ref = "club &next=https://elsewhere.test/#invite";
    await renderPage({ ref: ` ${ref} `, q: "Sailor Name", name: "Sailor Name", notes: "private note", email: "private@example.test", next: "https://elsewhere.test", claim: "0" });
    expect(loginReturn()).toBe(`/claim-profile?ref=${encodeURIComponent(ref)}`);
    const returned = new URL(loginReturn()!, "https://sailorpath.test");
    expect(returned.origin).toBe("https://sailorpath.test");
    expect([...returned.searchParams.keys()]).toEqual(["ref"]);
    expect(returned.searchParams.get("ref")).toBe(ref);
    expect(returned.hash).toBe("");
  });

  it("caps long campaign refs at 80 characters on the login return", async () => {
    await renderPage({ ref: ` ${"c".repeat(100)} ` });
    const returned = new URL(loginReturn()!, "https://sailorpath.test");
    expect(returned.searchParams.get("ref")).toBe("c".repeat(80));
  });

  it.each([undefined, "", " \t ", [], ["first", "second"], ["same", "same"], ["only"], null, 42, { ref: "campaign" }])(
    "drops empty, malformed or multi-value campaign refs: %j",
    async (ref) => {
      // Exercise runtime inputs beyond Next's declared searchParams shape too.
      await renderPage({ ref: ref as SearchParams["ref"] });
      expect(loginReturn()).toBe("/claim-profile");
    },
  );

  it("passes the normalized campaign to search results with encoded handles and claim intent", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => ({ sailors: [
      { id: "kim", name: "Kimberly Tan", handle: "kim/lee?profile#1" },
    ] }) }));
    await renderPage({ ref: " club-invite " });
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toHaveAttribute(
      "href", "/sailors/kim%2Flee%3Fprofile%231?claim=1&ref=club-invite",
    );
  });

  it("does not forward ambiguous repeated refs to search results", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue({ ok: true, json: async () => ({ sailors: [
      { id: "kim", name: "Kimberly Tan", handle: "kimberly" },
    ] }) }));
    await renderPage({ ref: ["first", "second"] });
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toHaveAttribute("href", "/sailors/kimberly?claim=1");
  });
});

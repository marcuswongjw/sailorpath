// @vitest-environment jsdom
import { cleanup, render, screen } from "@testing-library/react";
import { afterEach, expect, it, vi } from "vitest";
afterEach(cleanup);
vi.mock("next/server", () => ({ connection: vi.fn(async () => {}) }));
vi.mock("@/lib/queries", () => ({ getCachedPublicRegattas: vi.fn(async () => []), getResultsForRegatta: async () => [] }));
vi.mock("@/lib/search", () => ({ lookupPublicSailorIdentities: async () => [] }));
vi.mock("@/db", () => ({ DbUnavailableError: class extends Error {} }));
vi.mock("@/components/RegattasBackLink", () => ({ RegattasBackLink: ({ children, href }: { children: React.ReactNode; href: string }) => <a href={href}>{children}</a> }));
import { RegattaEventHub } from "./RegattaEventHub";
import { connection } from "next/server";
import { getCachedPublicRegattas } from "@/lib/queries";
import { SNSC_2026_EVENT, type RegattaEventDef } from "@/lib/regattaEvents";

it("alphabetises imported fleet tabs while retaining the requested active fleet and links", async () => {
  const event: RegattaEventDef = { ...SNSC_2026_EVENT, slug: "alphabetical-fixture", slices: [
    { key: "optimist-silver", label: "Optimist Silver", series: "optimist" },
    { key: "ilca-6", label: "ILCA 6 Open", series: "ilca6" },
    { key: "optimist-gold", label: "Optimist Gold", series: "optimist" },
    { key: "ilca-4", label: "ILCA 4 Open", series: "ilca4" },
  ] };
  render(await RegattaEventHub({ event, activeFleet: "ilca-6" }));
  const tabs = screen.getAllByRole("tab");
  expect(tabs.map((tab) => tab.getAttribute("href"))).toEqual(["ilca-4", "ilca-6", "optimist-gold", "optimist-silver"].map((key) => `/regattas/alphabetical-fixture/results/${key}`));
  expect(tabs[1].getAttribute("aria-selected")).toBe("true");
  expect(event.slices[0].key).toBe("optimist-silver");
});

it("shows X-15 divisions without repeating the class and keeps Senior Men as one category", async () => {
  const event: RegattaEventDef = {
    slug: "x15-asian-cup-2026",
    name: "X-15 Asian Cup 2026",
    shortName: "X-15 Asian Cup 2026",
    datesText: "18–20 Dec 2026",
    venue: "Pattaya, Thailand",
    organizer: "",
    slices: [
      { key: "x15-senior-men-gold", label: "Senior Men Gold", series: "x15" },
      { key: "x15-senior-men-silver", label: "Senior Men Silver", series: "x15" },
      { key: "x15-senior-women", label: "Senior Women", series: "x15" },
      { key: "x15-u15-and-u13", label: "U15 and U13", series: "x15" },
      { key: "x15-u17", label: "U17", series: "x15" },
      { key: "x15-u19", label: "U19", series: "x15" },
    ],
  };
  render(await RegattaEventHub({ event, activeFleet: "x15-senior-men-silver" }));
  const tabs = screen.getAllByRole("tab");
  expect(tabs.map((tab) => tab.textContent)).toEqual(["Senior Men", "Senior Women", "U15 and U13", "U17", "U19"]);
  expect(tabs[0].getAttribute("aria-selected")).toBe("true");
  expect(tabs[0].getAttribute("href")).toBe("/regattas/x15-asian-cup-2026/results/x15-senior-men-gold");
  const fleets = screen.getByRole("navigation", { name: "Senior Men fleets" });
  expect(fleets.textContent).toContain("Gold");
  expect(fleets.textContent).toContain("Silver");
  expect(screen.queryByRole("tab", { name: /X-15/ })).toBeNull();
});

it("does not cache a temporary database-offline response as the public scorecard", async () => {
  vi.mocked(getCachedPublicRegattas).mockRejectedValueOnce(new Error("database offline"));
  render(await RegattaEventHub({ event: SNSC_2026_EVENT }));
  expect(connection).toHaveBeenCalled();
  expect(screen.getByRole("heading", { name: "Results are temporarily unavailable" })).toBeTruthy();
});

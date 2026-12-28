/** @vitest-environment jsdom */
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

vi.mock("@/lib/queries", () => ({
  getCachedPublicRegattas: vi.fn(),
}));

import { getCachedPublicRegattas } from "@/lib/queries";
import ResultsPage from "./page";

const getPublicRegattas = vi.mocked(getCachedPublicRegattas);

describe("results directory", () => {
  beforeEach(() => {
    getPublicRegattas.mockReset();
  });

  it("renders completed published scorecards", async () => {
    getPublicRegattas.mockResolvedValue([
      {
        id: "test-regatta",
        name: "Test Regatta",
        slug: "test-regatta",
        date: "2026-09-10",
        endDate: "2026-09-11",
        venue: "Singapore",
        boatClass: "Optimist",
        division: "Gold",
        totalFleetSize: 12,
        raceCount: 4,
        geography: "SG",
        countsForRanking: true,
      },
    ] as Awaited<ReturnType<typeof getCachedPublicRegattas>>);

    const page = await ResultsPage({ searchParams: Promise.resolve({}) });
    const html = renderToStaticMarkup(page);

    expect(html).toContain("Test Regatta");
    expect(html).toContain("Optimist");
    expect(html).not.toContain("sailors in source fleet");
  });

  it("groups fleets from the same parent event onto one card", async () => {
    getPublicRegattas.mockResolvedValue([
      { id: "euromed-opti", slug: "euromed-opti", name: "Euromed 2026 — Optimist", eventSlug: "euromed-2026", eventName: "Euromed 2026", date: "2026-04-10", boatClass: "Optimist", totalFleetSize: 40, raceCount: 8 },
      { id: "euromed-ilca", slug: "euromed-ilca", name: "Euromed 2026 — ILCA 4", eventSlug: "euromed-2026", eventName: "Euromed 2026", date: "2026-04-10", boatClass: "ILCA 4", totalFleetSize: 18, raceCount: 8 },
    ]);
    const html = renderToStaticMarkup(await ResultsPage({ searchParams: Promise.resolve({}) }));
    const container = document.createElement("div");
    container.innerHTML = html;
    expect(container.querySelectorAll("h2")).toHaveLength(1);
    expect(container.querySelector("h2")?.textContent).toBe("Euromed 2026");
    expect(html).toContain("Optimist");
    expect(html).toContain("ILCA 4");
  });

  it("shows each sailing class once and uses the parent event title", async () => {
    getPublicRegattas.mockResolvedValue([
      { id: "opti-gold", slug: "sail-brisbane-optimist-gold", name: "Sail Brisbane 2026 (Optimist Gold)", eventSlug: "sail-brisbane-2026", eventName: "Sail Brisbane 2026", date: "2026-12-15", boatClass: "Optimist", division: "Gold", totalFleetSize: 40, raceCount: 8 },
      { id: "opti-silver", slug: "sail-brisbane-optimist-silver", name: "Sail Brisbane 2026 (Optimist Silver)", eventSlug: "sail-brisbane-2026", eventName: "Sail Brisbane 2026", date: "2026-12-15", boatClass: "Optimist", division: "Silver", totalFleetSize: 32, raceCount: 8 },
      { id: "opti-int", slug: "sail-brisbane-optimist-intermediate", name: "Sail Brisbane 2026 (Optimist Intermediate)", eventSlug: "sail-brisbane-2026", eventName: "Sail Brisbane 2026", date: "2026-12-15", boatClass: "Optimist", division: "Intermediate", totalFleetSize: 28, raceCount: 8 },
      { id: "ilca4-a", slug: "sail-brisbane-ilca-4-a", name: "Sail Brisbane 2026 (ILCA 4)", eventSlug: "sail-brisbane-2026", eventName: "Sail Brisbane 2026", date: "2026-12-15", boatClass: "ILCA 4", totalFleetSize: 18, raceCount: 8 },
      { id: "ilca4-b", slug: "sail-brisbane-ilca-4-b", name: "Sail Brisbane 2026 (ILCA 4 Girls)", eventSlug: "sail-brisbane-2026", eventName: "Sail Brisbane 2026", date: "2026-12-15", boatClass: "ILCA 4", division: "Girls", totalFleetSize: 12, raceCount: 8 },
      { id: "x15-junior", slug: "x15-asian-cup-2026-junior", name: "X-15 Asian Cup 2026 (Junior — U15 & U13)", eventSlug: "x15-asian-cup-2026", eventName: "X-15 Asian Cup 2026", date: "2026-12-18", boatClass: "X-15", division: "U15 and U13", totalFleetSize: 7, raceCount: 4 },
      { id: "x15-gold", slug: "x15-asian-cup-2026-senior-men-gold", name: "X-15 Asian Cup 2026 (Senior Men — Gold Fleet)", eventSlug: "x15-asian-cup-2026", eventName: "X-15 Asian Cup 2026", date: "2026-12-18", boatClass: "X-15", division: "Senior Men Gold", totalFleetSize: 10, raceCount: 4 },
    ]);
    const html = renderToStaticMarkup(await ResultsPage({ searchParams: Promise.resolve({}) }));
    const container = document.createElement("div");
    container.innerHTML = html;
    const titles = [...container.querySelectorAll("h2")].map((heading) => heading.textContent);
    expect(titles).toEqual(["X-15 Asian Cup 2026", "Sail Brisbane 2026"]);
    const brisbane = [...container.querySelectorAll("article")].find((article) => article.textContent?.includes("Sail Brisbane 2026"));
    const brisbaneChips = [...(brisbane?.querySelectorAll("a.rounded-full") || [])].map((chip) => chip.textContent);
    expect(brisbaneChips).toEqual(["ILCA 4", "Optimist"]);
    const asianCup = [...container.querySelectorAll("article")].find((article) => article.textContent?.includes("X-15 Asian Cup 2026"));
    expect([...(asianCup?.querySelectorAll("a.rounded-full") || [])].map((chip) => chip.textContent)).toEqual(["X-15"]);
    expect(html).not.toContain("X-15 Asian Cup 2026 (Junior");
  });

  it("normalizes result badges while keeping unspecified ILCA and fleet suffixes visible", async () => {
    getPublicRegattas.mockResolvedValue(["Wingfoil (U19)", "WingFoil", "WindFoil", "ILCA", "ILCA 4", "ILCA 6", "ILCA 7"].map((boatClass, index) => ({
      id: `display-${index}`, slug: `display-${index}`, name: `Class Event ${index}`, boatClass, date: "2020-01-01", totalFleetSize: 20,
    })));
    const html = renderToStaticMarkup(await ResultsPage({ searchParams: Promise.resolve({}) }));
    expect(html).toContain("WingFoil (U19)");
    expect(html).not.toContain("Wingfoil (U19)");
    const container = document.createElement("div");
    container.innerHTML = html;
    expect(container.querySelectorAll('option[value="WingFoil"]')).toHaveLength(1);
    expect(container.querySelector('option[value="ILCA"]')?.textContent).toBe("ILCA (all)");
    const filtered = renderToStaticMarkup(await ResultsPage({ searchParams: Promise.resolve({ class: "ilca" }) }));
    const filteredContainer = document.createElement("div");
    filteredContainer.innerHTML = filtered;
    expect(filteredContainer.querySelectorAll("h2")).toHaveLength(4);
    expect(filteredContainer.querySelector<HTMLSelectElement>('select[name="class"]')?.value).toBe("ILCA");
  });

  it("shows partial coverage without provisional or final source labels", async () => {
    getPublicRegattas.mockResolvedValue([{ id: "partial", slug: "partial", name: "Partial Cup", date: "2026-01-01", totalFleetSize: 48, importedEntryCount: 46, scheduleNotes: "46 of 48 entries imported; 2 awaiting identity review. Provisional results." }]);
    const html = renderToStaticMarkup(await ResultsPage({ searchParams: Promise.resolve({}) }));
    expect(html).toContain("Partial import: 46 of 48 entries shown · 2 await identity review");
    expect(html).not.toContain("Organiser: Provisional");
    expect(html).not.toContain("Organiser: Final");
  });

  it("does not represent a database outage as an empty result set", async () => {
    getPublicRegattas.mockRejectedValueOnce(new Error("database unavailable"));

    const page = await ResultsPage({ searchParams: Promise.resolve({}) });
    const html = renderToStaticMarkup(page);

    expect(html).toContain("Results are temporarily unavailable");
    expect(html).not.toContain("No published scorecards match these filters.");
  });

  it("offers country, class and year dropdowns from completed scorecards", async () => {
    getPublicRegattas.mockResolvedValue([
      { id: "sg", slug: "sg", name: "Singapore event", date: "2025-09-10", geography: "SG", boatClass: "ILCA 4", totalFleetSize: 12 },
      { id: "sgp", slug: "sgp", name: "Another Singapore event", date: "2024-09-10", geography: "SGP", boatClass: "ilca4", totalFleetSize: 12 },
      { id: "th", slug: "th", name: "Thailand event", date: "2025-09-10", geography: "THA", boatClass: "Optimist", totalFleetSize: 12 },
      { id: "future", slug: "future", name: "Future event", date: "2099-09-10", geography: "MAS", boatClass: "420", totalFleetSize: 12 },
    ]);
    const page = await ResultsPage({ searchParams: Promise.resolve({}) });
    const container = document.createElement("div");
    container.innerHTML = renderToStaticMarkup(page);

    const optionLabels = (name: string) => Array.from(
      container.querySelectorAll(`select[name="${name}"] option`),
      (option) => option.textContent
    );
    expect(optionLabels("country")).toEqual(["All countries", "Singapore", "Thailand"]);
    expect(optionLabels("class")).toEqual(["All classes", "ILCA 4", "Optimist"]);
    expect(optionLabels("year")).toEqual(["All years", "2025", "2024"]);
    expect(container.querySelector('input[name="class"]')).toBeNull();
    expect(container.querySelector('input[name="year"]')).toBeNull();
  });

  it("keeps Windfoil, Windsurfing and Windsurfing LT filters separate", async () => {
    const names = ["WindFoil", "Windsurfing", "Windsurfing LT", "WingFoil", "iQFOiL"];
    getPublicRegattas.mockResolvedValue(names.map((boatClass) => ({id: boatClass, slug: boatClass.toLowerCase().replaceAll(" ", "-"), name: `Fleet ${boatClass}`, boatClass, date: "2026-01-01", totalFleetSize: 12})));
    for (const selected of names) {
      const html = renderToStaticMarkup(await ResultsPage({searchParams: Promise.resolve({class: selected})}));
      const container = document.createElement("div");
      container.innerHTML = html;
      expect([...container.querySelectorAll("h2")].map((heading) => heading.textContent)).toEqual([`Fleet ${selected}`]);
    }
  });

  it("combines country aliases, compact class links, year and search filters", async () => {
    getPublicRegattas.mockResolvedValue([
      { id: "match", slug: "match", name: "Harbour Open", date: "2025-09-10", geography: "SG", boatClass: "ILCA 4", totalFleetSize: 12 },
      { id: "country", slug: "country", name: "Harbour Thailand", date: "2025-09-10", geography: "THA", boatClass: "ILCA 4", totalFleetSize: 12 },
      { id: "class", slug: "class", name: "Harbour Optimist", date: "2025-09-10", geography: "SGP", boatClass: "Optimist", totalFleetSize: 12 },
      { id: "year", slug: "year", name: "Harbour Previous", date: "2024-09-10", geography: "SGP", boatClass: "ILCA 4", totalFleetSize: 12 },
      { id: "search", slug: "search", name: "Other Event", date: "2025-09-10", geography: "SGP", boatClass: "ILCA 4", totalFleetSize: 12 },
    ]);
    const page = await ResultsPage({
      searchParams: Promise.resolve({ country: "Singapore", class: "ilca4", year: "2025", q: "Harbour" }),
    });
    const container = document.createElement("div");
    container.innerHTML = renderToStaticMarkup(page);

    expect(Array.from(container.querySelectorAll("h2"), (heading) => heading.textContent)).toEqual(["Harbour Open"]);
    expect(container.querySelector<HTMLSelectElement>('select[name="country"]')?.value).toBe("SGP");
    expect(container.querySelector<HTMLSelectElement>('select[name="class"]')?.value).toBe("ILCA 4");
    expect(container.querySelector<HTMLSelectElement>('select[name="year"]')?.value).toBe("2025");
    expect(container.querySelector<HTMLInputElement>('input[name="q"]')?.value).toBe("Harbour");
  });
});

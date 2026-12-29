import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";
vi.mock("@/lib/queries", () => ({getCachedPublicRegattas: vi.fn()}));
import { getCachedPublicRegattas } from "@/lib/queries";
import ClassesIndexPage from "./page";

beforeEach(() => { vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]); });
describe("class directory", () => {
  it("shows classes with guides once in Class guides and lists remaining scored classes below", async () => {
    vi.mocked(getCachedPublicRegattas).mockResolvedValue(["ILCA 4", "29er", "420", "WingFoil", "Windfoil"].map((boatClass) => ({
      id: boatClass, slug: boatClass, name: boatClass, boatClass, division: "Open", date: "2026-01-01", totalFleetSize: 10, raceCount: 3,
    })));
    const html = renderToStaticMarkup(await ClassesIndexPage());
    expect(html).not.toContain("Browse Windfoil results");
    expect(html).not.toContain("Browse WingFoil results");
    expect(html).toContain('href="/classes/windfoil-windsurfing"');
    for (const name of ["ILCA 4", "29er", "420"]) expect(html).not.toContain(`Browse ${name} results`);
    expect(html).toContain('href="/classes/wingfoil"');
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 1 Jan 2026");
    for (const href of [
      "/classes/x15",
      "/classes/optimist",
      "/classes/ilca4",
      "/classes/ilca6",
      "/classes/ilca7",
      "/classes/iqfoil",
      "/classes/techno293",
      "/classes/wingfoil",
      "/classes/windfoil-windsurfing",
      "/classes/29er",
      "/classes/420",
    ]) {
      expect(html).toContain(`href="${href}"`);
    }
    expect(html.indexOf("Class guides")).toBeLessThan(html.indexOf("Classes with published results"));
    expect(html).not.toContain('href="/classes/ilca"');
    expect(html).not.toContain("Singapore standings and results");
    expect(html).not.toContain(">Beta<");
    expect(html).toContain("published ILCA 4 results");
    expect(html).not.toContain("Youth Worlds scorecards");
  });
  it("shows sheet counts on guide cards without duplicating them below, while keeping non-guide class links", async () => {
    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      { id: "opti-1", slug: "opti-1", name: "Gold", boatClass: "Optimist", division: "Gold", date: "2026-10-03", endDate: "2026-10-04", totalFleetSize: 78, raceCount: 6 },
      { id: "opti-2", slug: "opti-2", name: "Silver", boatClass: "Optimist", division: "Silver", date: "2026-09-26", totalFleetSize: 53, raceCount: 8 },
      { id: "x15", slug: "x15", name: "Asian Cup", boatClass: "X-15", division: "Open", date: "2026-12-18", totalFleetSize: 22, raceCount: 7 },
      { id: "wf", slug: "wf", name: "SNSC", boatClass: "WingFoil", division: "Open", date: "2026-09-06", totalFleetSize: 8, raceCount: 12 },
    ]);
    const html = renderToStaticMarkup(await ClassesIndexPage());
    expect(html).toContain("2 published sheets");
    expect(html).toContain("Latest 4 Oct 2026");
    expect(html).not.toContain("Browse Optimist results");
    expect(html).not.toContain("Browse X-15 results");
    expect(html).not.toContain("Browse WingFoil results");
    expect(html).toContain('href="/classes/wingfoil"');
    expect(html).toContain("Formula Wing and Open class rules");
    expect(html).toContain("the X-15 Performance Index");
    expect(html).toContain("1 published sheet");
    expect(html).not.toContain("no SailorPath ranking");
  });
  it("retains guides and explains unavailable results", async () => {
    vi.mocked(getCachedPublicRegattas).mockRejectedValue(new Error("offline"));
    const html = renderToStaticMarkup(await ClassesIndexPage());
    expect(html).toContain("Class results are temporarily unavailable");
    expect(html).toContain("X-15");
  });

  it("renders discipline filter buttons with counts and silhouette icons in Class guides", async () => {
    const html = renderToStaticMarkup(await ClassesIndexPage());
    const guidesSection = html.slice(
      html.indexOf('aria-label="Class guides"'),
      html.indexOf('aria-label="Classes with published results"'),
    );
    expect(guidesSection).toContain("Filter class guides by discipline");
    expect(guidesSection).toContain("All");
    expect(guidesSection).toContain("Single-Handed Dinghy");
    expect(guidesSection).toContain("Double-Handed");
    expect(guidesSection).toContain("Windsurfing");
    expect(guidesSection).toContain("Foiling &amp; Wing");
    expect(guidesSection).toContain("<svg");
  });
});

import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";
vi.mock("@/lib/queries", () => ({getCachedPublicRegattas: vi.fn()}));
import { getCachedPublicRegattas } from "@/lib/queries";
import ClassesIndexPage from "./page";

beforeEach(() => { vi.mocked(getCachedPublicRegattas).mockReset().mockResolvedValue([]); });
describe("class directory", () => {
  it("includes scored classes and their existing standings alongside class guides", async () => {
    vi.mocked(getCachedPublicRegattas).mockResolvedValue(["ILCA 4", "29er", "420", "WingFoil"].map((boatClass) => ({
      id: boatClass, slug: boatClass, name: boatClass, boatClass, division: "Open", date: "2026-01-01", totalFleetSize: 10, raceCount: 3,
    })));
    const html = renderToStaticMarkup(await ClassesIndexPage());
    for (const name of ["ILCA 4", "29er", "420", "WingFoil"]) expect(html).toContain(`Browse ${name} results`);
    expect(html).toContain('href="/results?class=ILCA%204"');
    expect(html).toContain('href="/sg/wingfoil"');
    expect(html).toContain("Singapore ILCA 4 ranking");
    expect(html).toContain("Singapore WingFoil series");
    expect(html).toContain("1 published sheet");
    expect(html).toContain("Latest 1 Jan 2026");
    expect(html).toContain('href="/classes/x15"');
    expect(html).toContain('href="/classes/optimist"');
    expect(html).toContain('href="/classes/ilca4"');
    expect(html).toContain('href="/classes/ilca6"');
    expect(html).toContain('href="/classes/ilca7"');
    expect(html.indexOf("Class guides")).toBeLessThan(html.indexOf("Classes with published results"));
    expect(html).not.toContain('href="/classes/ilca"');
    expect(html).not.toContain("Singapore standings and results");
    expect(html).not.toContain(">Beta<");
    expect(html).toContain("published ILCA 4 results");
    expect(html).not.toContain("Youth Worlds scorecards");
  });
  it("links Optimist, X-15 and iQFOiL cards to the destinations those classes actually have", async () => {
    vi.mocked(getCachedPublicRegattas).mockResolvedValue([
      { id: "opti-1", slug: "opti-1", name: "Gold", boatClass: "Optimist", division: "Gold", date: "2026-10-03", endDate: "2026-10-04", totalFleetSize: 78, raceCount: 6 },
      { id: "opti-2", slug: "opti-2", name: "Silver", boatClass: "Optimist", division: "Silver", date: "2026-09-26", totalFleetSize: 53, raceCount: 8 },
      { id: "x15", slug: "x15", name: "Asian Cup", boatClass: "X-15", division: "Open", date: "2026-12-18", totalFleetSize: 22, raceCount: 7 },
      { id: "iq", slug: "iq", name: "SNSC", boatClass: "iQFoil", division: "Open", date: "2026-09-06", totalFleetSize: 8, raceCount: 12 },
    ]);
    const html = renderToStaticMarkup(await ClassesIndexPage());
    expect(html).toContain("2 published sheets");
    expect(html).toContain("Latest 4 Oct 2026");
    expect(html).toContain('href="/sg/optimist/gold"');
    expect(html).toContain('href="/sg/optimist/silver"');
    expect(html).toContain('href="/optimist/asian-index"');
    expect(html).toContain('href="/classes/x15#index"');
    expect(html).toContain("X-15 Performance Index");
    expect(html).toContain('href="/sg/iqfoil"');
    expect(html).toContain("Singapore iQFOiL results");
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
});

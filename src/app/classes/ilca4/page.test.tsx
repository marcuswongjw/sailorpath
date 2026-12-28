import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import Ilca4ClassHub, { metadata } from "./page";

describe("ILCA 4 class hub", () => {
  it("links to ranking, member selection, Singapore results, worldwide results, and the ILCA 4 directory", () => {
    expect(metadata.title).toBe("ILCA 4 class hub | SailorPath");
    expect(metadata.alternates).toEqual({ canonical: "/classes/ilca4" });

    const html = renderToStaticMarkup(<Ilca4ClassHub />);
    expect(html).toContain('href="/sg/ilca4"');
    expect(html).toContain('href="/sg/ilca4/selection"');
    expect(html).toContain("member access");
    expect(html).toContain('href="/results?class=ILCA%204&amp;country=SGP"');
    expect(html).toContain('href="/results?class=ILCA%204"');
    expect(html).toContain('href="/sailors?fleet=ilca4"');
    expect(html).toContain("Singapore ILCA 4 results");
    expect(html).not.toContain('href="/sg/ilca4/regattas"');
    expect(html).not.toContain("Youth Worlds scorecards");
  });
});

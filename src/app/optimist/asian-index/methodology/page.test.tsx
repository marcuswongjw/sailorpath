import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import AsianOptimistIndexMethodologyPage from "./page";

describe("Asian Optimist Index methodology page", () => {
  it("publishes the HKODA role and the three recency clocks", () => {
    const html = renderToStaticMarkup(<AsianOptimistIndexMethodologyPage />);

    expect(html).toContain("HKODA Open and National Championships");
    expect(html).toContain("Hong Kong&#x27;s Grade 75 open");
    expect(html).toContain("80%</code> floor afterwards");
    expect(html).toContain("leaves the Index 12 months after its end date");
    expect(html).toContain("that newer edition replaces it");
  });

  it("date-stamps the worked examples and labels national points as 50–70", () => {
    const html = renderToStaticMarkup(<AsianOptimistIndexMethodologyPage />);

    expect(html).toContain("published with V2 on 21 December 2026");
    expect(html).toContain("Live recency");
    expect(html).toContain("National Championship (50–70)");
    expect(html).toContain("68.61");
    expect(html).toContain("is not a 40-point national score");
    expect(html).toContain("V2.2 (Beta)");
    expect(html).toContain("V2.3 (Beta)");
    expect(html).toContain("V3");
    expect(html).toContain("dated 29 December 2026");
    expect(html).toContain("V2 launched on 21 December 2026");
    expect(html).toContain("sailors born in 2011 age out");
    expect(html).toContain("Phuket King");
    expect(html).not.toContain("added symmetric Power Rating");
    expect(html).toContain("0.9× ceiling factor");
  });
});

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
});

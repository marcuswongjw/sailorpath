import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const css = readFileSync(new URL("./brand-fonts.css", import.meta.url), "utf8");
const layout = readFileSync(new URL("./layout.tsx", import.meta.url), "utf8");

describe("pinned brand fonts", () => {
  it("keeps all twelve unchanged WOFF2 subsets local and valid", () => {
    const paths = new Set([...css.matchAll(/src:url\((\/fonts\/[^)]+\.woff2)\)/g)].map((match) => match[1]));
    expect(paths.size).toBe(12);
    for (const path of paths) {
      const bytes = readFileSync(new URL(`../../public${path}`, import.meta.url));
      expect(bytes.subarray(0, 4).toString()).toBe("wOF2");
    }
    expect(css).not.toMatch(/src:url\(https?:/);
    expect(layout).not.toContain("next/font/google");
  });
  it("preserves typography variables, Unicode ranges, weights and fallback metrics", () => {
    expect(css).toContain('--font-inter: "Inter", "Inter Fallback"');
    expect(css).toContain('--font-montserrat: "Montserrat", "Montserrat Fallback"');
    expect(css.match(/unicode-range:/g)).toHaveLength(22);
    expect(css).toContain("font-weight:100 900");
    for (const weight of [600, 700, 800]) expect(css).toContain(`font-family:Montserrat;font-style:normal;font-weight:${weight};`);
    expect(css.match(/size-adjust:/g)).toHaveLength(2);
  });
  it("preloads only the same two Latin subsets without adding third-party requests", () => {
    const preloads = [...layout.matchAll(/href="(\/fonts\/[^\"]+\.woff2)"/g)].map((match) => match[1]);
    expect(preloads).toHaveLength(2);
    for (const path of preloads) expect(css).toContain(`src:url(${path})`);
  });
  it("ships the original font copyright notices and open font licenses", () => {
    for (const family of ["Inter", "Montserrat"]) {
      const license = readFileSync(new URL(`../../public/fonts/${family}-OFL.txt`, import.meta.url), "utf8");
      expect(license).toContain("Copyright");
      expect(license).toContain("SIL OPEN FONT LICENSE Version 1.1");
    }
  });
});

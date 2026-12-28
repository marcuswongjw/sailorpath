import { readFileSync } from "node:fs";
import { describe, it, expect } from "vitest";
import { isIlca4DirectorySailor, isIlca6DirectorySailor, isIlca7DirectorySailor, limitSearchResults, parseSearchQuery } from "./search";

const source = readFileSync(new URL("./search.ts", import.meta.url), "utf8");

describe("parseSearchQuery", () => {
  it("extracts sail number and country prefix from SGP 4652", () => {
    const res = parseSearchQuery("SGP 4652");
    expect(res.countryPrefix).toBe("SGP");
    expect(res.extractedSailNumber).toBe("4652");
  });

  it("extracts sail number from SGP4652 without space", () => {
    const res = parseSearchQuery("SGP4652");
    expect(res.countryPrefix).toBe("SGP");
    expect(res.extractedSailNumber).toBe("4652");
  });

  it("extracts sail number from SIN-3133", () => {
    const res = parseSearchQuery("SIN-3133");
    expect(res.countryPrefix).toBe("SIN");
    expect(res.extractedSailNumber).toBe("3133");
  });

  it("extracts pure digit sail number", () => {
    const res = parseSearchQuery("224245");
    expect(res.extractedSailNumber).toBe("224245");
  });

  it("expands club abbreviations for CSC and SAFYC", () => {
    const resCsc = parseSearchQuery("Lucas CSC");
    expect(resCsc.clubExpansions).toContain("Changi Sailing Club");

    const resSaf = parseSearchQuery("SAFYC");
    expect(resSaf.clubExpansions).toContain("SAF Yacht Club");
  });

  it("does not add private-field expansions", () => {
    const resRi = parseSearchQuery("RI");
    expect(resRi.clubExpansions).toEqual([]);
  });

  it("handles complex multi-term queries cleanly", () => {
    const res = parseSearchQuery("Kenan Tan SGP 1 SAFYC");
    expect(res.countryPrefix).toBe("SGP");
    expect(res.extractedSailNumber).toBe("1");
    expect(res.clubExpansions).toContain("SAF Yacht Club");
  });
});

describe("limitSearchResults", () => {
  it("returns the full roster unless a caller sets a finite limit", () => {
    expect(limitSearchResults([1, 2, 3])).toEqual([1, 2, 3]);
    expect(limitSearchResults([1, 2, 3], undefined)).toEqual([1, 2, 3]);
    expect(limitSearchResults([1, 2, 3], Number.NaN)).toEqual([1, 2, 3]);
    expect(limitSearchResults([1, 2, 3], 2)).toEqual([1, 2]);
    expect(limitSearchResults([1, 2, 3], 0)).toEqual([]);
    expect(source).not.toContain("f.limit ?? 500");
    const directory = readFileSync(new URL("../app/sailors/page.tsx", import.meta.url), "utf8");
    expect(directory).not.toContain("limit: 500");
  });
});

describe("ILCA 4 directory membership", () => {
  it("keeps sailors with an ILCA 4 sail number, national-list place, or published ILCA 4 result", () => {
    expect(isIlca4DirectorySailor({ ilca4NationalList: true, sailNumberIlca4: null })).toBe(true);
    expect(isIlca4DirectorySailor({ ilca4NationalList: false, sailNumberIlca4: "224245" })).toBe(true);
    expect(isIlca4DirectorySailor({ ilca4NationalList: false, sailNumberIlca4: null, hasIlca4Result: true })).toBe(true);
    expect(isIlca4DirectorySailor({ ilca4NationalList: false, sailNumberIlca4: "  ", hasIlca4Result: false })).toBe(false);
  });
});

describe("ILCA 6 and ILCA 7 directory membership", () => {
  it("keeps ILCA 6 sailors from the national list or a published ILCA 6 result", () => {
    expect(isIlca6DirectorySailor({ name: "Kenan Kee Zen Tan", ilca6NationalList: null, hasIlca6Result: false })).toBe(true);
    expect(isIlca6DirectorySailor({ name: "Not On List", ilca6NationalList: true, hasIlca6Result: false })).toBe(true);
    expect(isIlca6DirectorySailor({ name: "Not On List", ilca6NationalList: false, hasIlca6Result: true })).toBe(true);
    expect(isIlca6DirectorySailor({ name: "Not On List", ilca6NationalList: false, hasIlca6Result: false })).toBe(false);
  });

  it("keeps ILCA 7 sailors only when they have a published ILCA 7 result", () => {
    expect(isIlca7DirectorySailor({ hasIlca7Result: true })).toBe(true);
    expect(isIlca7DirectorySailor({ hasIlca7Result: false })).toBe(false);
  });
});

describe("public search projection", () => {
  it("caches one minimal public sailor directory for all public filters", () => {
    expect(source).toContain("getCachedSearchSailorDirectory()");
    expect(source).toContain("sailorMatchesPublicSearch");
    expect(source).not.toContain(".where(and(...conditions))");
  });

  it("does not read or filter private school, squad, DOB, weight, or equipment fields", () => {
    const projection = source.slice(
      source.indexOf("const searchSailorColumns"),
      source.indexOf("const getCachedSearchSailorDirectory")
    );
    for (const privateField of [
      "school:",
      "nationalSquadStatus:",
      "dob:",
      "weight:",
      "equipmentNotes:",
    ]) {
      expect(projection).not.toContain(privateField);
    }
    expect(source).not.toContain("SCHOOL_ABBREVIATIONS");
    expect(source).not.toContain("birthYearFrom");
    expect(source).not.toContain("birthYearTo");
    expect(source).not.toContain("squad:");
  });

  it("uses the published regatta cache instead of querying draft rows during public search", () => {
    expect(source).toContain("getCachedPublicRegattas()");
    expect(source).not.toContain("from(regattas)");
  });
});

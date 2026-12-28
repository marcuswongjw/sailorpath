import { describe, expect, it } from "vitest";
import {
  collapseIlca6SailorsByIdentity,
  isOnIlca6NationalListByName,
  isSailorOnIlca6NationalList,
  isSingaporeNationality,
  ILCA6_NATIONAL_RANKING_NAMES,
} from "./ilca6NationalList";

describe("isOnIlca6NationalListByName", () => {
  it("matches list size", () => {
    expect(ILCA6_NATIONAL_RANKING_NAMES.length).toBe(29);
  });

  it("matches Last, First and reordered names", () => {
    expect(isOnIlca6NationalListByName("Tan, Kenan Kee Zen")).toBe(true);
    expect(isOnIlca6NationalListByName("Kenan Kee Zen Tan")).toBe(true);
    expect(isOnIlca6NationalListByName("Carlyle, Keira")).toBe(true);
    expect(isOnIlca6NationalListByName("Keira Carlyle")).toBe(true);
    expect(isOnIlca6NationalListByName("van Riel, Lucien Franciscus Henricus")).toBe(true);
    expect(isOnIlca6NationalListByName("Lucien Franciscus Henricus van Riel")).toBe(true);
  });

  it("rejects unknown sailors", () => {
    expect(isOnIlca6NationalListByName("Not On List")).toBe(false);
  });

  it("matches unique shortened and expanded list names", () => {
    expect(isOnIlca6NationalListByName("Austin Yeo")).toBe(true);
    expect(isOnIlca6NationalListByName("Keira Marie Carlyle")).toBe(true);
    expect(isOnIlca6NationalListByName("Sarah Yong")).toBe(true);
    expect(isOnIlca6NationalListByName("Angela Sabbatino")).toBe(false);
  });
});

describe("collapseIlca6SailorsByIdentity", () => {
  it("keeps one live profile for shortened, reversed, and expanded list names", () => {
    const { sailors, canonicalIdBySailorId } = collapseIlca6SailorsByIdentity(
      [
        { id: "11111111-1111-4111-8111-111111111111", name: "Austin Yeo Jia Yu" },
        { id: "sailor-ilca6-austin-yeo", name: "Austin Yeo" },
        { id: "sailor-ilca6-austin-jia-yu-yeo", name: "Austin Jia Yu Yeo" },
        { id: "22222222-2222-4222-8222-222222222222", name: "Keira Carlyle" },
        { id: "sailor-ilca6-keira-marie-carlyle", name: "Keira Marie Carlyle" },
      ],
      new Map([
        ["11111111-1111-4111-8111-111111111111", 8],
        ["22222222-2222-4222-8222-222222222222", 24],
      ])
    );

    expect(sailors.map((sailor) => sailor.name).sort()).toEqual([
      "Austin Yeo Jia Yu",
      "Keira Carlyle",
    ]);
    expect(canonicalIdBySailorId.get("sailor-ilca6-austin-yeo")).toBe(
      "11111111-1111-4111-8111-111111111111"
    );
    expect(canonicalIdBySailorId.get("sailor-ilca6-keira-marie-carlyle")).toBe(
      "22222222-2222-4222-8222-222222222222"
    );
  });
});

describe("isSailorOnIlca6NationalList", () => {
  it("prefers explicit DB flag", () => {
    expect(
      isSailorOnIlca6NationalList({
        name: "Not On List",
        ilca6NationalList: true,
      })
    ).toBe(true);
    expect(
      isSailorOnIlca6NationalList({
        name: "Tan, Kenan Kee Zen",
        ilca6NationalList: false,
      })
    ).toBe(false);
  });

  it("falls back to seed name when flag unset", () => {
    expect(
      isSailorOnIlca6NationalList({
        name: "Tan, Kenan Kee Zen",
        ilca6NationalList: null,
      })
    ).toBe(true);
  });
});

describe("isSingaporeNationality", () => {
  it("accepts SGP variants", () => {
    expect(isSingaporeNationality("SGP")).toBe(true);
    expect(isSingaporeNationality("Singapore")).toBe(true);
    expect(isSingaporeNationality("SG")).toBe(true);
  });

  it("rejects others", () => {
    expect(isSingaporeNationality("THA")).toBe(false);
    expect(isSingaporeNationality(null)).toBe(false);
  });
});

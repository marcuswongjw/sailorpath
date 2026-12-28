import { describe, expect, it } from "vitest";
import { ilca6NationalListIdentity } from "./ilca6NationalList";
import { nameTokenKey } from "./nameMatch";
import { getStaticIlca6RankingsData } from "./ilca6ResultsData";

describe("ILCA 6 static ranking sailors", () => {
  it("keeps one sailor row per national-list identity", () => {
    const { sailors, results } = getStaticIlca6RankingsData();
    const tokens = sailors.map(
      (sailor) => ilca6NationalListIdentity(sailor.name) || nameTokenKey(sailor.name)
    );
    expect(new Set(tokens).size).toBe(sailors.length);
    expect(results.every((result) => sailors.some((sailor) => sailor.id === result.sailorId))).toBe(true);
    expect(sailors.filter((sailor) => sailor.ilca6NationalList).length).toBeLessThanOrEqual(29);
    expect(sailors.some((sailor) => sailor.name === "Austin Yeo" && sailor.ilca6NationalList)).toBe(false);
    expect(sailors.some((sailor) => sailor.name === "Angela Sabbatino" && sailor.ilca6NationalList)).toBe(false);
  });
});

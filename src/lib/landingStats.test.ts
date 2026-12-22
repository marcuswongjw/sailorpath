import { describe, expect, it } from "vitest";
import { formatAthleteCount, formatRegattaCount } from "./landingStats";

describe("landing totals", () => {
  it("floors sailor counts of 100 or more down to the nearest hundred", () => {
    expect(formatAthleteCount(890)).toBe("800+");
    expect(formatAthleteCount(832)).toBe("800+");
    expect(formatAthleteCount(899)).toBe("800+");
    expect(formatAthleteCount(150)).toBe("100+");
    expect(formatAthleteCount(900)).toBe("900+");
  });

  it("floors sailor counts under 100 down to the nearest ten", () => {
    expect(formatAthleteCount(42)).toBe("40+");
  });

  it("groups large sailor totals with thousands separators", () => {
    expect(formatAthleteCount(8_102)).toBe("8,100+");
    expect(formatAthleteCount(8_432)).toBe("8,400+");
    expect(formatAthleteCount(10_950)).toBe("10,900+");
  });

  it("keeps the published fallback when the count is missing", () => {
    expect(formatAthleteCount(0)).toBe("0");
    expect(formatAthleteCount(Number.NaN)).toBe("—");
    expect(formatRegattaCount(Number.NaN)).toBe("—");
  });

  it("prints the regatta total as a whole number", () => {
    expect(formatRegattaCount(130)).toBe("130");
    expect(formatRegattaCount(1_204)).toBe("1,204");
  });
});

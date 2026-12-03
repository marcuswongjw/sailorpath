import { describe, expect, it } from "vitest";
import robots from "./robots";

describe("private route crawler exclusions", () => {
  it("does not invite crawlers into private journals or account APIs", () => {
    const rules = robots().rules;
    expect(Array.isArray(rules)).toBe(false);
    if (Array.isArray(rules)) throw new Error("Expected shared crawler rule");
    expect(rules.disallow).toEqual(expect.arrayContaining(["/logbook", "/account", "/api/"]));
    expect(rules.allow).toBe("/");
  });
});

import { describe, expect, it } from "vitest";
import { POST } from "@/app/api/usage/route";
import { extractRefFromUrl } from "@/lib/clientUsage";
import { sanitizeUsageMeta, serializeUsageMeta, USAGE_EVENT_TYPES } from "@/lib/usage";

describe("POST /api/usage", () => {
  it.each(["claim_submit", "claim_approved", "claim_rejected"])("rejects client-spoofed %s before database work", async (eventType) => {
    const response = await POST(new Request("https://sailorpath.com/api/usage", { method: "POST", body: JSON.stringify({ eventType }) }));
    expect(response.status).toBe(400);
    await expect(response.json()).resolves.toEqual({ error: "Server-owned eventType" });
  });

  it("rejects custom event names before any analytics write", async () => {
    const response = await POST(
      new Request("https://sailorpath.com/api/usage", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({ eventType: "invented_event" }),
      })
    );

    expect(response.status).toBe(400);
    await expect(response.json()).resolves.toEqual({
      error: "Unsupported eventType",
    });
  });

  it("rejects oversized analytics payloads", async () => {
    const response = await POST(
      new Request("https://sailorpath.com/api/usage", {
        method: "POST",
        headers: {
          "content-type": "application/json",
          "content-length": "4097",
        },
        body: JSON.stringify({ eventType: "page_view" }),
      })
    );

    expect(response.status).toBe(413);
  });
});

describe("sanitizeUsageMeta", () => {
  it("accepts only opaque journey ids and closed error categories", () => {
    const journeyId = "00000000-0000-4000-8000-000000000001";
    expect(sanitizeUsageMeta({ journeyId, errorKind: "network", note: "private" })).toEqual({ journeyId, errorKind: "network" });
    expect(sanitizeUsageMeta({ journeyId: "email@example.com", errorKind: "private failure text" })).toBeNull();
  });

  it("persists explicit QA booleans and closed traffic/submission tags, never free text or retry inflation", () => {
    expect(sanitizeUsageMeta({ qa: true, isInternal: false, trafficType: "test", submissionKind: "reopened" })).toEqual({ qa: true, isInternal: false, trafficType: "test", submissionKind: "reopened" });
    expect(sanitizeUsageMeta({ qa: "yes", isInternal: "private identity", trafficType: "email@example.com", submissionKind: "pending_retry" })).toBeNull();
  });

  it("keeps valid bounded JSON and correlation keys with maximal metadata", () => {
    const journeyId = "00000000-0000-4000-8000-000000000001";
    const raw = Object.fromEntries(["vid", "source", "refHost", "ref", "fleet", "geography", "topic", "from", "to"].map(k => [k, "x".repeat(80)]));
    const serialized = serializeUsageMeta({ ...raw, claimId: journeyId, journeyId, created: true, status: "pending", submissionKind: "created", qa: true, trafficType: "qa" })!;
    expect(serialized.length).toBeLessThanOrEqual(500);
    expect(JSON.parse(serialized)).toMatchObject({ claimId: journeyId, journeyId, created: true, status: "pending", submissionKind: "created", qa: true, trafficType: "qa" });
  });

  it("keeps allowlisted keys and drops PII-like extras", () => {
    expect(
      sanitizeUsageMeta({
        vid: "abc",
        source: "google",
        device: "mobile",
        email: "leak@example.com",
        name: "Secret Sailor",
        note: "private",
        fleet: "gold",
        year: 2026,
      })
    ).toEqual({
      vid: "abc",
      source: "google",
      device: "mobile",
      fleet: "gold",
      year: 2026,
    });
  });

  it("returns null for empty / non-objects", () => {
    expect(sanitizeUsageMeta(null)).toBeNull();
    expect(sanitizeUsageMeta({ email: "x" })).toBeNull();
  });

  it("keeps ref and supports funnel event types", () => {
    expect(sanitizeUsageMeta({ ref: "pattaya-2026" })).toEqual({
      ref: "pattaya-2026",
    });
    expect(USAGE_EVENT_TYPES).toContain("claim_cta_click");
    expect(USAGE_EVENT_TYPES).toContain("claim_form_open");
    expect(USAGE_EVENT_TYPES).toContain("login_start");
    expect(extractRefFromUrl("/sailors/alex?claim=1&ref=pattaya-2026")).toBe(
      "pattaya-2026"
    );
    expect(extractRefFromUrl("/sailors/alex")).toBeNull();
  });
});

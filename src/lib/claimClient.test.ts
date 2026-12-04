import { describe, expect, it, vi } from "vitest";
import {
  buildClaimSubmitBody,
  CLAIM_NOTE_MIN,
  isClaimNoteReady,
  submitClaimRequest,
} from "./claimClient";

describe("claim client helpers", () => {
  it("passes only an opaque journey id into the claim body", () => {
    const input = { sailorId: "s1", relation: "sailor", note: "I am the fixture sailor" };
    const journeyId = "00000000-0000-4000-8000-000000000001";
    expect(buildClaimSubmitBody({ ...input, journeyId })).toMatchObject({ journeyId });
    expect(buildClaimSubmitBody({ ...input, journeyId: "private@example.com" })).not.toHaveProperty("journeyId");
  });

  it.each([[401, "sign_in"], [429, "rate_limited"], [400, "request_rejected"], [503, "server"]])("classifies claim HTTP %s without copying error text into analytics", async (status, errorKind) => {
    const fetchImpl = vi.fn().mockResolvedValueOnce(Response.json({})).mockResolvedValueOnce(Response.json({ error: "Private fixture text" }, { status: Number(status) }));
    const result = await submitClaimRequest({ sailorId: "s1", relation: "sailor", note: "I am the fixture sailor" }, fetchImpl);
    expect(result).toMatchObject({ ok: false, errorKind });
  });

  it("requires a minimum note length", () => {
    expect(isClaimNoteReady("short")).toBe(false);
    expect(isClaimNoteReady("a".repeat(CLAIM_NOTE_MIN))).toBe(true);
    expect(isClaimNoteReady("  enough text here  ")).toBe(true);
  });

  it("builds a valid claim body for the happy path", () => {
    const body = buildClaimSubmitBody({
      sailorId: "  sailor-1  ",
      relation: "parent",
      note: "  Parent of Test Sailor  ",
      heardAbout: "  Coach / Sailing Club / Team  ",
      sessionId: "sess-1",
      vid: "vid-1",
      source: "Google",
      device: "mobile",
    });
    expect(body).toEqual({
      sailorId: "sailor-1",
      relation: "parent",
      note: "Parent of Test Sailor",
      heardAbout: "Coach / Sailing Club / Team",
      sessionId: "sess-1",
      vid: "vid-1",
      source: "google",
      device: "mobile",
    });
  });

  it("rejects incomplete forms", () => {
    expect(
      buildClaimSubmitBody({
        sailorId: "",
        relation: "parent",
        note: "long enough note",
      })
    ).toBeNull();
    expect(
      buildClaimSubmitBody({
        sailorId: "s1",
        relation: "coach",
        note: "long enough note",
      })
    ).toBeNull();
    expect(
      buildClaimSubmitBody({
        sailorId: "s1",
        relation: "parent",
        note: "short",
      })
    ).toBeNull();
  });

  it("submitClaimRequest posts ensure-profile then claims on success", async () => {
    const fetchImpl = vi.fn(async (input: RequestInfo | URL) => {
      const url = String(input);
      if (url.includes("ensure-profile")) {
        return new Response("{}", { status: 200 });
      }
      return new Response(
        JSON.stringify({
          ok: true,
          message: "Claim submitted for Test.",
        }),
        { status: 200 }
      );
    });

    const result = await submitClaimRequest(
      {
        sailorId: "s1",
        relation: "parent",
        note: "Parent of Test Sailor",
      },
      fetchImpl as unknown as typeof fetch
    );

    expect(result).toEqual({
      ok: true,
      status: "pending",
      message: "Claim submitted for Test.",
    });
    expect(fetchImpl).toHaveBeenCalledTimes(2);
    expect(String(fetchImpl.mock.calls[0][0])).toContain("/api/auth/ensure-profile");
    expect(String(fetchImpl.mock.calls[1][0])).toContain("/api/claims");
  });

  it("surfaces API errors from submitClaimRequest", async () => {
    const fetchImpl = vi.fn(async (input: RequestInfo | URL) => {
      const url = String(input);
      if (url.includes("ensure-profile")) {
        return new Response("{}", { status: 200 });
      }
      return new Response(JSON.stringify({ error: "Already claimed" }), {
        status: 400,
      });
    });

    const result = await submitClaimRequest(
      {
        sailorId: "s1",
        relation: "parent",
        note: "Parent of Test Sailor",
      },
      fetchImpl as unknown as typeof fetch
    );
    expect(result).toMatchObject({
      ok: false,
      status: "error",
      message: "Already claimed",
    });
  });

  it("rejects incomplete notes before calling the network", async () => {
    const fetchImpl = vi.fn();
    const result = await submitClaimRequest(
      {
        sailorId: "s1",
        relation: "parent",
        note: "short",
      },
      fetchImpl as unknown as typeof fetch
    );
    expect(result.ok).toBe(false);
    expect(fetchImpl).not.toHaveBeenCalled();
  });

  it("handles network failures on claim submit", async () => {
    const fetchImpl = vi.fn(async (input: RequestInfo | URL) => {
      const url = String(input);
      if (url.includes("ensure-profile")) {
        return new Response("{}", { status: 200 });
      }
      throw new TypeError("Failed to fetch");
    });

    const result = await submitClaimRequest(
      {
        sailorId: "s1",
        relation: "parent",
        note: "Parent of Test Sailor",
      },
      fetchImpl as unknown as typeof fetch
    );
    expect(result.ok).toBe(false);
    expect(result.status).toBe("error");
    expect(result.message.length).toBeGreaterThan(0);
  });

  it.each([401, 500])("does not submit a claim when account setup fails with %s", async (status) => {
    const fetchImpl = vi.fn().mockResolvedValue(new Response("{}", { status }));
    const result = await submitClaimRequest({ sailorId: "s1", relation: "sailor", note: "I am the fixture sailor" }, fetchImpl);
    expect(result.ok).toBe(false);
    expect(fetchImpl).toHaveBeenCalledOnce();
    expect(result.message).toMatch(status === 401 ? /sign in again/i : /prepare your account/i);
  });

  it.each(["{}", "null", "[]", "not json", '{"ok":false}', '{"ok":"true"}']) (
    "does not pretend an unconfirmed response is a submitted claim: %s", async (body) => {
      const fetchImpl = vi.fn().mockResolvedValueOnce(new Response("{}", { status: 200 }))
        .mockResolvedValueOnce(new Response(body, { status: 200 }));
      const result = await submitClaimRequest({ sailorId: "s1", relation: "sailor", note: "I am the fixture sailor" }, fetchImpl);
      expect(result).toMatchObject({ ok: false, status: "error" });
      expect(result.message).toMatch(/check my account/i);
    }
  );

  it("does not propagate a non-text API error into the UI", async () => {
    const fetchImpl = vi.fn().mockResolvedValueOnce(new Response("{}", { status: 200 }))
      .mockResolvedValueOnce(Response.json({ error: { unexpected: true } }, { status: 400 }));
    const result = await submitClaimRequest({ sailorId: "s1", relation: "sailor", note: "I am the fixture sailor" }, fetchImpl);
    expect(result).toMatchObject({ ok: false, status: "error", message: "Claim failed. Please try again." });
  });
});

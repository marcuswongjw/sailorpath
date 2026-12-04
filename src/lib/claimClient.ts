/**
 * Client-side claim form helpers (testable without mounting React).
 */

import type { ClaimRelation } from "@/lib/claimRelation";
import { parseClaimRelation } from "@/lib/claimRelation";
import { normalizeClaimJourneyId } from "@/lib/claimTelemetry";

export const CLAIM_NOTE_MIN = 8;

export const HEARD_ABOUT_OPTIONS = [
  "Coach / Sailing Club / Team",
  "Fellow Sailor / Parent (Word of mouth)",
  "Social Media (Instagram / Facebook)",
  "Google / Web search",
  "Others",
] as const;

export type HeardAboutOption = (typeof HEARD_ABOUT_OPTIONS)[number];

export function isClaimNoteReady(note: string): boolean {
  return note.trim().length >= CLAIM_NOTE_MIN;
}

export type ClaimSubmitInput = {
  sailorId: string;
  relation: ClaimRelation | string;
  note: string;
  heardAbout?: string;
  sessionId?: string;
  vid?: string;
  source?: string;
  device?: string;
  ref?: string;
  journeyId?: string;
};

export type ClaimSubmitBody = {
  sailorId: string;
  relation: ClaimRelation;
  note: string;
  heardAbout?: string;
  sessionId?: string;
  vid?: string;
  source?: string;
  device?: string;
  ref?: string;
  journeyId?: string;
};

/**
 * Build the JSON body for POST /api/claims.
 * Returns null when the form is not ready to submit.
 */
export function buildClaimSubmitBody(
  input: ClaimSubmitInput
): ClaimSubmitBody | null {
  const relation = parseClaimRelation(input.relation);
  const note = input.note.trim();
  if (!relation || !isClaimNoteReady(note)) return null;
  if (!input.sailorId.trim()) return null;

  const body: ClaimSubmitBody = {
    sailorId: input.sailorId.trim(),
    relation,
    note,
  };
  if (input.heardAbout?.trim()) {
    body.heardAbout = input.heardAbout.trim().slice(0, 200);
  }
  if (input.sessionId?.trim()) body.sessionId = input.sessionId.trim().slice(0, 64);
  if (input.vid?.trim()) body.vid = input.vid.trim().slice(0, 64);
  if (input.source?.trim()) body.source = input.source.trim().toLowerCase().slice(0, 40);
  if (input.device === "mobile" || input.device === "desktop") {
    body.device = input.device;
  }
  if (input.ref?.trim()) body.ref = input.ref.trim().slice(0, 80);
  const journeyId = normalizeClaimJourneyId(input.journeyId);
  if (journeyId) body.journeyId = journeyId;
  return body;
}

export type ClaimSubmitResult =
  | { ok: true; message: string; status: "pending" }
  | { ok: false; message: string; status: "error"; errorKind: "form_invalid" | "account_setup" | "sign_in" | "rate_limited" | "request_rejected" | "server" | "unconfirmed" | "network" };

/**
 * Happy-path claim submit used by ClaimPanel (and tests with a mocked fetch).
 */
export async function submitClaimRequest(
  input: ClaimSubmitInput,
  fetchImpl: typeof fetch = fetch
): Promise<ClaimSubmitResult> {
  const body = buildClaimSubmitBody(input);
  if (!body) {
    return {
      ok: false,
      status: "error",
      errorKind: "form_invalid",
      message: `Add a short note (at least ${CLAIM_NOTE_MIN} characters).`,
    };
  }

  try {
    const accountResponse = await fetchImpl("/api/auth/ensure-profile", {
      method: "POST",
      credentials: "include",
    });
    if (!accountResponse.ok) {
      return {
        ok: false,
        status: "error",
        errorKind: accountResponse.status === 401 ? "sign_in" : "account_setup",
        message: accountResponse.status === 401
          ? "Sign in again to submit your claim."
          : "We couldn’t prepare your account. Please try again before submitting a claim.",
      };
    }
    const res = await fetchImpl("/api/claims", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      credentials: "include",
      body: JSON.stringify(body),
    });
    const raw: unknown = await res.json().catch(() => null);
    const data = raw && typeof raw === "object" && !Array.isArray(raw)
      ? raw as { ok?: unknown; error?: unknown; message?: unknown }
      : null;
    if (!res.ok) {
      return {
        ok: false,
        status: "error",
        errorKind: res.status === 401 ? "sign_in" : res.status === 429 ? "rate_limited" : res.status >= 500 ? "server" : "request_rejected",
        message: typeof data?.error === "string" && data.error
          ? data.error : "Claim failed. Please try again.",
      };
    }
    if (data?.ok !== true) {
      return {
        ok: false,
        status: "error",
        errorKind: "unconfirmed",
        message: "We couldn’t confirm your claim was submitted. Check My account before trying again.",
      };
    }
    return {
      ok: true,
      status: "pending",
      message: typeof data.message === "string" && data.message
        ? data.message : "Claim submitted. Please wait for confirmation.",
    };
  } catch (e) {
    return {
      ok: false,
      status: "error",
      errorKind: "network",
      message: e instanceof Error ? e.message : "Error",
    };
  }
}

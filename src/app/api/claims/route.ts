import { withUserChangeTracking } from "@/lib/userChanges";
import { NextResponse } from "next/server";
import { and, eq, getTableColumns } from "drizzle-orm";
import { getAuthContext, jsonError } from "@/lib/auth";
import { parseJsonRecord } from "@/lib/validate";
import { db } from "@/db";
import { sailorClaims, sailors } from "@/db/schema";
import { sailorClaimsWithoutReferral, isMissingReferralColumn } from "@/lib/sailorClaimStorage";

import { trackUsage } from "@/lib/usage";
import {
  parseClaimRelation,
  relationFromNote,
  type ClaimRelation,
} from "@/lib/claimRelation";
import {
  clientIpFromRequest,
  rateLimitAsync,
  rateLimitResponse,
} from "@/lib/rateLimit";
import { asBoundedText, asUuid } from "@/lib/validate";
import { CLAIM_NOTE_MIN } from "@/lib/claimClient";
import { normalizeClaimJourneyId } from "@/lib/claimTelemetry";

const claimColumns = getTableColumns(sailorClaimsWithoutReferral);

/** Correlate reviewed claims without logging verification notes or contact data. */
function recordSubmission(
  body: Record<string, unknown>,
  role: string,
  claimId: string,
  relation: ClaimRelation,
  created: boolean
) {
  const bounded = (value: unknown, max: number) =>
    typeof value === "string" ? value.trim().slice(0, max) || null : null;
  void trackUsage({
    eventType: "claim_submit",
    path: "/api/claims",
    role,
    sessionId: bounded(body.sessionId, 64),
    meta: {
      claimId,
      journeyId: normalizeClaimJourneyId(body.journeyId),
      created,
      submissionKind: created ? "created" : "reopened",
      qa: typeof body.qa === "boolean" ? body.qa : null,
      isInternal: typeof body.isInternal === "boolean" ? body.isInternal : null,
      trafficType: typeof body.trafficType === "string" && ["public", "qa", "test", "internal"].includes(body.trafficType) ? body.trafficType : null,
      status: "pending",
      relation,
      source: bounded(body.source, 40)?.toLowerCase() || null,
      device: body.device === "mobile" || body.device === "desktop" ? body.device : null,
      vid: bounded(body.vid, 64),
      ref: bounded(body.ref, 80),
    },
  }).catch(() => {
    // Measurement failure must not turn a saved claim into an apparent failure.
  });
}

/** Logged-in user requests to claim a sailor profile */
async function handlePOST(req: Request) {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json(
        { error: "Sign in to claim a profile" },
        { status: 401 }
      );
    }
    const rl = await rateLimitAsync(
      `claims:${auth.userId}:${clientIpFromRequest(req)}`,
      10,
      60 * 60 * 1000
    );
    if (!rl.ok) return rateLimitResponse(rl.retryAfterSec);

    const parsedBody = await parseJsonRecord(req);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const sailorIdR = asUuid(body.sailorId, "sailorId");
    if (!sailorIdR.ok) {
      return NextResponse.json({ error: sailorIdR.error }, { status: 400 });
    }
    const sailorId = sailorIdR.value;

    const relation =
      parseClaimRelation(body.relation) ||
      relationFromNote(typeof body.note === "string" ? body.note : null);
    if (!relation) {
      return NextResponse.json({ error: "Select your relation to the sailor" }, { status: 400 });
    }

    const heardAboutR = asBoundedText(body.heardAbout, {
      max: 200,
      field: "heardAbout",
    });
    const heardAbout =
      heardAboutR.ok && heardAboutR.value ? heardAboutR.value.trim() : null;

    if (typeof body.note !== "string") {
      return NextResponse.json({ error: "Verification note is required" }, { status: 400 });
    }
    const noteR = asBoundedText(body.note, {
      min: CLAIM_NOTE_MIN,
      max: 2000,
      required: true,
      field: "Verification note",
    });
    if (!noteR.ok) {
      return NextResponse.json({ error: noteR.error }, { status: 400 });
    }
    const noteRaw = noteR.value || "";
    // Keep [relation] prefix for admin readability if not already present
    const note =
      noteRaw && !/^\[(parent|sailor|other)\]/i.test(noteRaw)
        ? `[${relation}] ${noteRaw}`
        : noteRaw || `[${relation}]`;

    const [sailor] = await db
      .select({
        id: sailors.id,
        parentId: sailors.parentId,
        name: sailors.name,
      })
      .from(sailors)
      .where(eq(sailors.id, sailorId))
      .limit(1);
    if (!sailor) {
      return NextResponse.json({ error: "Sailor not found" }, { status: 404 });
    }
    if (sailor.parentId === auth.userId) {
      return NextResponse.json(
        { error: "You are already linked to this sailor profile" },
        { status: 400 }
      );
    }

    const existing = await db
      .select({
        id: sailorClaims.id,
        status: sailorClaims.status,
      })
      .from(sailorClaims)
      .where(
        and(
          eq(sailorClaims.sailorId, sailorId),
          eq(sailorClaims.requesterId, auth.userId)
        )
      )
      .limit(1);

    if (existing[0]) {
      if (existing[0].status === "approved") {
        return NextResponse.json(
          { error: "You already have an approved claim for this sailor profile" },
          { status: 400 }
        );
      }
      if (existing[0].status === "pending") {
        return NextResponse.json({
          ok: true,
          claim: existing[0],
          message: "Claim already pending",
        });
      }
      // Re-open previously rejected claim
      let reopened;
      try {
        const [row] = await db
          .update(sailorClaims)
          .set({
            status: "pending",
            source: "user",
            relation,
            heardAbout: heardAbout || null,
            note: note || null,
            updatedAt: new Date(),
          })
          .where(eq(sailorClaims.id, existing[0].id))
          .returning(claimColumns);
        reopened = row;
      } catch (updateErr) {
        if (isMissingReferralColumn(updateErr)) {
          const [fallbackRow] = await db
            .update(sailorClaims)
            .set({
              status: "pending",
              source: "user",
              relation,
              note: note || null,
              updatedAt: new Date(),
            })
            .where(eq(sailorClaims.id, existing[0].id))
            .returning(claimColumns);
          reopened = fallbackRow;
        } else {
          throw updateErr;
        }
      }

      recordSubmission(body, auth.role, reopened.id, relation, false);
      return NextResponse.json({
        ok: true,
        claim: reopened,
        message: `Claim submitted for ${sailor.name}. Please wait for confirmation.`,
      });
    }

    let claim;
    try {
      const [row] = await db
        .insert(sailorClaims)
        .values({
          sailorId,
          requesterId: auth.userId,
          status: "pending",
          relation,
          heardAbout,
          note: note || null,
        })
        .returning(claimColumns);
      claim = row;
    } catch (insertErr) {
      if (isMissingReferralColumn(insertErr)) {
        const [fallbackRow] = await db
          .insert(sailorClaimsWithoutReferral)
          .values({
            sailorId,
            requesterId: auth.userId,
            status: "pending",
            source: "user",
            relation,
            note: note || null,
          })
          .returning(claimColumns);
        claim = fallbackRow;
      } else {
        throw insertErr;
      }
    }

    recordSubmission(body, auth.role, claim.id, relation, true);

    return NextResponse.json({
      ok: true,
      claim,
      message: `Claim submitted for ${sailor.name}. Please wait for confirmation.`,
    });
  } catch (e) {
    console.error("claims POST", e);
    return jsonError(e);
  }
}

export async function GET() {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json({ error: "Unauthorized" }, { status: 401 });
    }
    const rows = await db
      .select(claimColumns)
      .from(sailorClaims)
      .where(eq(sailorClaims.requesterId, auth.userId));
    return NextResponse.json({ claims: rows });
  } catch (e) {
    return jsonError(e);
  }
}

export const POST = withUserChangeTracking("claims", handlePOST);

import { withUserChangeTracking } from "@/lib/userChanges";
import { NextResponse } from "next/server";
import { and, asc, eq } from "drizzle-orm";
import { getAuthContext, jsonError } from "@/lib/auth";
import { asUuid, parseJsonRecord } from "@/lib/validate";
import { canManageSailor } from "@/lib/claimAccess";
import { db } from "@/db";
import { raceObservations, sailors } from "@/db/schema";

async function assertOwner(sailorId: string, userId: string, isAdmin: boolean) {
  const [sailor] = await db
    .select({ id: sailors.id, parentId: sailors.parentId })
    .from(sailors)
    .where(eq(sailors.id, sailorId))
    .limit(1);
  if (!sailor) return { error: "Sailor not found", status: 404 as const };
  const ok = await canManageSailor(
    sailorId,
    userId,
    isAdmin,
    sailor.parentId
  );
  if (!ok) {
    return {
      error: "You can only edit observations after claim is approved",
      status: 403 as const,
    };
  }
  return { sailor };
}

/** List all observations/reflections for a managed sailor. */
export async function GET(req: Request) {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json({ error: "Sign in required" }, { status: 401 });
    }
    const { searchParams } = new URL(req.url);
    const sailorId = String(searchParams.get("sailorId") || "").trim();
    if (!sailorId) {
      return NextResponse.json({ error: "sailorId is required" }, { status: 400 });
    }

    const gate = await assertOwner(
      sailorId,
      auth.userId,
      auth.role === "superadmin"
    );
    if ("error" in gate && gate.error) {
      return NextResponse.json({ error: gate.error }, { status: gate.status });
    }

    const rows = await db
      .select()
      .from(raceObservations)
      .where(eq(raceObservations.sailorId, sailorId))
      .orderBy(asc(raceObservations.regattaId), asc(raceObservations.raceNumber));

    return NextResponse.json({ observations: rows });
  } catch (e) {
    return jsonError(e);
  }
}

/** Create or update a race observation */
async function handlePOST(req: Request) {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json({ error: "Sign in required" }, { status: 401 });
    }
    const parsedBody = await parseJsonRecord(req);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const sailorIdR = asUuid(body.sailorId, "sailorId");
    const regattaIdR = asUuid(body.regattaId, "regattaId");
    const raceNumber = Number(body.raceNumber);
    if (!sailorIdR.ok || !regattaIdR.ok || !Number.isFinite(raceNumber) || raceNumber < 1) {
      return NextResponse.json(
        { error: "Valid sailorId, regattaId, and raceNumber (>=1) required" },
        { status: 400 }
      );
    }
    const sailorId = sailorIdR.value;
    const regattaId = regattaIdR.value;

    const gate = await assertOwner(
      sailorId,
      auth.userId,
      auth.role === "superadmin"
    );
    if ("error" in gate && gate.error) {
      return NextResponse.json({ error: gate.error }, { status: gate.status });
    }

    const position =
      body.position === "" || body.position == null
        ? null
        : Math.round(Number(body.position));
    if (position != null && (!Number.isFinite(position) || position < 1)) {
      return NextResponse.json({ error: "Invalid position" }, { status: 400 });
    }

    const values = {
      sailorId,
      regattaId,
      raceNumber: Math.round(raceNumber),
      position,
      wind:
        body.wind === "" || body.wind == null
          ? null
          : String(body.wind).slice(0, 80),
      note:
        body.note === "" || body.note == null
          ? null
          : String(body.note).slice(0, 1000),
      isPrivate: body.isPrivate === false ? false : true,
      updatedAt: new Date(),
    };

    const [row] = await db
      .insert(raceObservations)
      .values(values)
      .onConflictDoUpdate({
        target: [
          raceObservations.sailorId,
          raceObservations.regattaId,
          raceObservations.raceNumber,
        ],
        set: {
          position: values.position,
          wind: values.wind,
          note: values.note,
          isPrivate: values.isPrivate,
          updatedAt: new Date(),
        },
      })
      .returning();

    // Private observations do not change public rankings or scorecards.
    return NextResponse.json({ ok: true, observation: row });
  } catch (e) {
    console.error("observations POST", e);
    return jsonError(e);
  }
}

async function handleDELETE(req: Request) {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json({ error: "Sign in required" }, { status: 401 });
    }
    const parsedBody = await parseJsonRecord(req);
    if (!parsedBody.ok) return parsedBody.response;
    const idR = asUuid(parsedBody.data.id, "id");
    if (!idR.ok) {
      return NextResponse.json({ error: idR.error }, { status: 400 });
    }
    const id = idR.value;

    const [existing] = await db
      .select()
      .from(raceObservations)
      .where(eq(raceObservations.id, id))
      .limit(1);
    if (!existing) {
      return NextResponse.json({ error: "Not found" }, { status: 404 });
    }

    const gate = await assertOwner(
      existing.sailorId,
      auth.userId,
      auth.role === "superadmin"
    );
    if ("error" in gate && gate.error) {
      return NextResponse.json({ error: gate.error }, { status: gate.status });
    }

    await db
      .delete(raceObservations)
      .where(
        and(
          eq(raceObservations.id, id),
          eq(raceObservations.sailorId, existing.sailorId)
        )
      );

    // Private observations do not change public rankings or scorecards.
    return NextResponse.json({ ok: true });
  } catch (e) {
    return jsonError(e);
  }
}

export const POST = withUserChangeTracking("race_observations", handlePOST);
export const DELETE = withUserChangeTracking("race_observations", handleDELETE);

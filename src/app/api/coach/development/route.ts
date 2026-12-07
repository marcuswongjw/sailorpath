import { withUserChangeTracking } from "@/lib/userChanges";
import { NextResponse } from "next/server";
import { and, eq } from "drizzle-orm";
import { db } from "@/db";
import { coachDevelopmentRecords } from "@/db/schema";
import { jsonError, requireCoach } from "@/lib/auth";
import { asUuid, parseJsonRecord } from "@/lib/validate";
import { canAccessCoachSailor, getCoachSquadDashboard } from "@/lib/coachDashboard";

const TYPES = new Set(["observation", "goal", "attendance"]);
const STATUSES = new Set(["active", "completed", "present", "absent", "planned"]);
const isDate = (value: string) => /^\d{4}-\d{2}-\d{2}$/.test(value);

async function handlePOST(request: Request) {
  try {
    const auth = await requireCoach();
    const parsedBody = await parseJsonRecord(request);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const sailorIdR = asUuid(body.sailorId, "sailorId");
    const type = String(body.type || "").trim();
    const title = String(body.title || "").trim();
    const detail = String(body.detail || "").trim() || null;
    const category = String(body.category || "").trim() || null;
    const recordDate = String(body.recordDate || "").trim();
    const targetDate = String(body.targetDate || "").trim() || null;
    const status = String(body.status || "active").trim();
    const visibility = body.visibility === "shared" ? "shared" : "coach_only";
    const sentiment = body.sentiment === "strength" || body.sentiment === "focus" ? body.sentiment : "neutral";
    if (!sailorIdR.ok || !TYPES.has(type) || !title || title.length > 160 || !isDate(recordDate) || (targetDate && !isDate(targetDate)) || !STATUSES.has(status) || (detail?.length || 0) > 4000) {
      return NextResponse.json({ error: "Check the record type, title, dates, and status" }, { status: 400 });
    }
    const sailorId = sailorIdR.value;
    if (!(await canAccessCoachSailor(auth.userId, sailorId))) return NextResponse.json({ error: "Sailor is not in your coach workspace" }, { status: 404 });
    await db.insert(coachDevelopmentRecords).values({
      coachId: auth.userId, sailorId, type: type as "observation" | "goal" | "attendance",
      category, title, detail, recordDate, status, targetDate,
      visibility, sentiment,
    });
    return NextResponse.json(await getCoachSquadDashboard(auth.userId), { status: 201 });
  } catch (error) { return jsonError(error); }
}

async function handlePATCH(request: Request) {
  try {
    const auth = await requireCoach();
    const parsedBody = await parseJsonRecord(request);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const idR = asUuid(body.id, "id");
    const status = body.status ? String(body.status).trim() : undefined;
    const visibility = body.visibility === "shared" ? "shared" : body.visibility === "coach_only" ? "coach_only" : undefined;
    if (!idR.ok || (!status && !visibility) || (status && !STATUSES.has(status))) {
      return NextResponse.json({ error: "Valid record and updates required" }, { status: 400 });
    }
    const id = idR.value;
    const updatePayload: Record<string, unknown> = { updatedAt: new Date() };
    if (status) updatePayload.status = status;
    if (visibility) updatePayload.visibility = visibility;

    const changed = await db.update(coachDevelopmentRecords).set(updatePayload)
      .where(and(eq(coachDevelopmentRecords.id, id), eq(coachDevelopmentRecords.coachId, auth.userId)))
      .returning({ id: coachDevelopmentRecords.id });
    if (!changed.length) return NextResponse.json({ error: "Record not found" }, { status: 404 });
    return NextResponse.json(await getCoachSquadDashboard(auth.userId));
  } catch (error) { return jsonError(error); }
}

async function handleDELETE(request: Request) {
  try {
    const auth = await requireCoach();
    const id = new URL(request.url).searchParams.get("id")?.trim();
    if (!id) return NextResponse.json({ error: "id required" }, { status: 400 });
    await db.delete(coachDevelopmentRecords).where(and(eq(coachDevelopmentRecords.id, id), eq(coachDevelopmentRecords.coachId, auth.userId)));
    return NextResponse.json(await getCoachSquadDashboard(auth.userId));
  } catch (error) { return jsonError(error); }
}

export const POST = withUserChangeTracking("coach_development", handlePOST);
export const PATCH = withUserChangeTracking("coach_development", handlePATCH);
export const DELETE = withUserChangeTracking("coach_development", handleDELETE);

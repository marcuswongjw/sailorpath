import { withUserChangeTracking } from "@/lib/userChanges";
import { NextResponse } from "next/server";
import { db } from "@/db";
import { coachActionReviews } from "@/db/schema";
import { jsonError, requireCoach } from "@/lib/auth";
import { asUuid, parseJsonRecord } from "@/lib/validate";
import { canAccessCoachSailor, getCoachSquadDashboard } from "@/lib/coachDashboard";

async function handlePUT(request: Request) {
  try {
    const auth = await requireCoach();
    const parsedBody = await parseJsonRecord(request);
    if (!parsedBody.ok) return parsedBody.response;
    const body = parsedBody.data;
    const sailorIdR = asUuid(body.sailorId, "sailorId");
    const actionKey = String(body.actionKey || "").trim();
    const status = String(body.status || "").trim();
    if (!sailorIdR.ok || !actionKey || actionKey.length > 240 || !["reviewed", "dismissed"].includes(status)) return NextResponse.json({ error: "Valid action and status required" }, { status: 400 });
    const sailorId = sailorIdR.value;
    const allowed = await canAccessCoachSailor(auth.userId, sailorId);
    if (!allowed) return NextResponse.json({ error: "Sailor is not in your coach workspace" }, { status: 404 });
    await db.insert(coachActionReviews).values({ coachId: auth.userId, sailorId, actionKey, status: status as "reviewed" | "dismissed" })
      .onConflictDoUpdate({ target: [coachActionReviews.coachId, coachActionReviews.actionKey], set: { sailorId, status: status as "reviewed" | "dismissed", updatedAt: new Date() } });
    return NextResponse.json(await getCoachSquadDashboard(auth.userId));
  } catch (error) { return jsonError(error); }
}

export const PUT = withUserChangeTracking("coach_reviews", handlePUT);

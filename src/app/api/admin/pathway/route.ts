import { NextResponse } from "next/server";
import { and, asc, desc, eq, gte, ilike, or } from "drizzle-orm";
import { db } from "@/db";
import {
  adminPathwayItems,
  adminPathwayPlans,
  regattaEvents,
  regattaResults,
  regattas,
  sailors,
} from "@/db/schema";
import { getAuthContext, jsonError } from "@/lib/auth";
import {
  DEFAULT_PATHWAY_TEMPLATE,
  type PathwayItemKind,
  type PathwayItemPriority,
  type PathwayItemStatus,
  type PathwayStageKey,
} from "@/lib/admin/pathway";

const VALID_STAGES = new Set<PathwayStageKey>([
  "optimist_sgp",
  "ilca4_transition",
  "ilca6_youth",
  "ilca6_senior_olympic",
  "other",
]);
const VALID_KINDS = new Set<PathwayItemKind>([
  "milestone",
  "regatta",
  "training_block",
  "checkpoint",
]);
const VALID_STATUSES = new Set<PathwayItemStatus>([
  "planned",
  "in_progress",
  "completed",
  "paused",
]);
const VALID_PRIORITIES = new Set<PathwayItemPriority>([
  "primary",
  "secondary",
  "stretch",
]);

async function requireSuperadmin(signal?: AbortSignal) {
  const ctx = await getAuthContext(signal);
  if (!ctx) {
    return { error: NextResponse.json({ error: "Unauthorized" }, { status: 401 }) };
  }
  if (ctx.role !== "superadmin") {
    return { error: NextResponse.json({ error: "Forbidden" }, { status: 403 }) };
  }
  return { ctx };
}

async function getOrCreatePlan(userId: string) {
  const existing = await db
    .select()
    .from(adminPathwayPlans)
    .where(eq(adminPathwayPlans.ownerUserId, userId))
    .limit(1);

  if (existing.length > 0) {
    return existing[0];
  }

  const [created] = await db
    .insert(adminPathwayPlans)
    .values({
      ownerUserId: userId,
      title: "Daughter's Sailing Pathway",
      nearTermGoal: "Represent Singapore in Optimist",
      longTermGoal: "Olympic Sailing Campaign (ILCA 6)",
      currentStage: "optimist_sgp",
    })
    .returning();

  await db.insert(adminPathwayItems).values(
    DEFAULT_PATHWAY_TEMPLATE.map((item) => ({
      planId: created.id,
      stage: item.stage,
      kind: item.kind,
      title: item.title,
      priority: item.priority,
      metricTarget: item.metricTarget,
      notes: item.notes,
      sortOrder: item.sortOrder,
      status: "planned" as const,
    }))
  );

  return created;
}

async function loadSailorSnapshot(sailorId: string | null) {
  if (!sailorId) return null;

  const [sailor] = await db
    .select({
      id: sailors.id,
      name: sailors.name,
      handle: sailors.handle,
      club: sailors.club,
      nationality: sailors.nationality,
      gender: sailors.gender,
      sailNumber: sailors.sailNumber,
      sailNumberIlca4: sailors.sailNumberIlca4,
      nationalSquadStatus: sailors.nationalSquadStatus,
      ilca4NationalList: sailors.ilca4NationalList,
      ilca6NationalList: sailors.ilca6NationalList,
    })
    .from(sailors)
    .where(eq(sailors.id, sailorId))
    .limit(1);

  if (!sailor) return null;

  const results = await db
    .select({
      id: regattaResults.id,
      rank: regattaResults.rank,
      totalScore: regattaResults.totalScore,
      nettScore: regattaResults.nettScore,
      regattaId: regattas.id,
      regattaSlug: regattas.slug,
      regattaName: regattas.name,
      date: regattas.date,
      boatClass: regattas.boatClass,
      division: regattas.division,
      totalFleetSize: regattas.totalFleetSize,
      countsForRanking: regattas.countsForRanking,
    })
    .from(regattaResults)
    .innerJoin(regattas, eq(regattaResults.regattaId, regattas.id))
    .where(and(eq(regattaResults.sailorId, sailorId), eq(regattas.status, "published")))
    .orderBy(desc(regattas.date))
    .limit(40);

  const selectionResults = results.filter(
    (r) =>
      r.countsForRanking ||
      /selection|trial|national|snsc|asian|worlds/i.test(r.regattaName)
  );

  const podiums = results.filter((r) => r.rank >= 1 && r.rank <= 3).length;
  const top10s = results.filter((r) => r.rank >= 1 && r.rank <= 10).length;

  return {
    sailor,
    stats: {
      totalPublishedRegattas: results.length,
      podiums,
      top10s,
      classesRaced: Array.from(new Set(results.map((r) => r.boatClass))),
    },
    recentResults: results.slice(0, 15),
    selectionResults: selectionResults.slice(0, 12),
  };
}

export async function GET(request: Request) {
  try {
    const auth = await requireSuperadmin(request.signal);
    if (auth.error) return auth.error;

    const url = new URL(request.url);
    const q = url.searchParams.get("q")?.trim() ?? "";

    if (q.length > 0) {
      const pattern = `%${q}%`;
      const matches = await db
        .select({
          id: sailors.id,
          name: sailors.name,
          handle: sailors.handle,
          club: sailors.club,
          nationality: sailors.nationality,
          gender: sailors.gender,
          sailNumber: sailors.sailNumber,
          sailNumberIlca4: sailors.sailNumberIlca4,
          nationalSquadStatus: sailors.nationalSquadStatus,
          ilca4NationalList: sailors.ilca4NationalList,
        })
        .from(sailors)
        .where(
          or(
            ilike(sailors.name, pattern),
            ilike(sailors.sailNumber, pattern),
            ilike(sailors.sailNumberIlca4, pattern)
          )
        )
        .limit(15);
      return NextResponse.json({ sailors: matches });
    }

    const plan = await getOrCreatePlan(auth.ctx.userId);
    const items = await db
      .select({
        id: adminPathwayItems.id,
        planId: adminPathwayItems.planId,
        stage: adminPathwayItems.stage,
        kind: adminPathwayItems.kind,
        title: adminPathwayItems.title,
        targetDate: adminPathwayItems.targetDate,
        status: adminPathwayItems.status,
        priority: adminPathwayItems.priority,
        regattaEventId: adminPathwayItems.regattaEventId,
        metricTarget: adminPathwayItems.metricTarget,
        notes: adminPathwayItems.notes,
        sortOrder: adminPathwayItems.sortOrder,
        createdAt: adminPathwayItems.createdAt,
        updatedAt: adminPathwayItems.updatedAt,
        eventName: regattaEvents.name,
        eventSlug: regattaEvents.slug,
        eventStartDate: regattaEvents.startDate,
        eventVenue: regattaEvents.venue,
      })
      .from(adminPathwayItems)
      .leftJoin(regattaEvents, eq(adminPathwayItems.regattaEventId, regattaEvents.id))
      .where(eq(adminPathwayItems.planId, plan.id))
      .orderBy(asc(adminPathwayItems.sortOrder), asc(adminPathwayItems.targetDate), asc(adminPathwayItems.createdAt));

    const todayIso = new Date().toISOString().slice(0, 10);
    const upcomingEvents = await db
      .select({
        id: regattaEvents.id,
        name: regattaEvents.name,
        slug: regattaEvents.slug,
        startDate: regattaEvents.startDate,
        endDate: regattaEvents.endDate,
        venue: regattaEvents.venue,
        classes: regattaEvents.classes,
        isSelectionTrial: regattaEvents.isSelectionTrial,
      })
      .from(regattaEvents)
      .where(gte(regattaEvents.startDate, todayIso))
      .orderBy(asc(regattaEvents.startDate))
      .limit(40);

    const snapshot = await loadSailorSnapshot(plan.sailorId);

    return NextResponse.json({
      plan,
      items,
      snapshot,
      upcomingEvents,
    });
  } catch (error) {
    return jsonError(error);
  }
}

export async function POST(request: Request) {
  try {
    const auth = await requireSuperadmin(request.signal);
    if (auth.error) return auth.error;

    const body = await request.json();
    const plan = await getOrCreatePlan(auth.ctx.userId);
    const action = typeof body?.action === "string" ? body.action : "";

    if (action === "update_plan") {
      const currentStage = VALID_STAGES.has(body.currentStage)
        ? (body.currentStage as PathwayStageKey)
        : plan.currentStage;
      const [updated] = await db
        .update(adminPathwayPlans)
        .set({
          sailorId: body.sailorId === null ? null : typeof body.sailorId === "string" ? body.sailorId : plan.sailorId,
          title: typeof body.title === "string" && body.title.trim() ? body.title.trim() : plan.title,
          nearTermGoal: typeof body.nearTermGoal === "string" && body.nearTermGoal.trim() ? body.nearTermGoal.trim() : plan.nearTermGoal,
          longTermGoal: typeof body.longTermGoal === "string" && body.longTermGoal.trim() ? body.longTermGoal.trim() : plan.longTermGoal,
          currentStage,
          notes: typeof body.notes === "string" ? body.notes : plan.notes,
          updatedAt: new Date(),
        })
        .where(eq(adminPathwayPlans.id, plan.id))
        .returning();
      return NextResponse.json({ plan: updated });
    }

    if (action === "upsert_item") {
      const title = typeof body.title === "string" ? body.title.trim() : "";
      if (!title) {
        return NextResponse.json({ error: "Title is required" }, { status: 400 });
      }
      const stage: PathwayStageKey = VALID_STAGES.has(body.stage) ? body.stage : "optimist_sgp";
      const kind: PathwayItemKind = VALID_KINDS.has(body.kind) ? body.kind : "milestone";
      const status: PathwayItemStatus = VALID_STATUSES.has(body.status) ? body.status : "planned";
      const priority: PathwayItemPriority = VALID_PRIORITIES.has(body.priority) ? body.priority : "primary";
      const targetDate = typeof body.targetDate === "string" && /^\d{4}-\d{2}-\d{2}$/.test(body.targetDate)
        ? body.targetDate
        : null;
      const regattaEventId = typeof body.regattaEventId === "string" && body.regattaEventId.trim()
        ? body.regattaEventId.trim()
        : null;
      const metricTarget = typeof body.metricTarget === "string" && body.metricTarget.trim()
        ? body.metricTarget.trim()
        : null;
      const notes = typeof body.notes === "string" && body.notes.trim()
        ? body.notes.trim()
        : null;
      const sortOrder = typeof body.sortOrder === "number" && Number.isFinite(body.sortOrder)
        ? Math.trunc(body.sortOrder)
        : 0;

      if (typeof body.id === "string" && body.id.trim()) {
        const [updated] = await db
          .update(adminPathwayItems)
          .set({
            stage,
            kind,
            title,
            targetDate,
            status,
            priority,
            regattaEventId,
            metricTarget,
            notes,
            sortOrder,
            updatedAt: new Date(),
          })
          .where(and(eq(adminPathwayItems.id, body.id), eq(adminPathwayItems.planId, plan.id)))
          .returning();
        if (!updated) {
          return NextResponse.json({ error: "Item not found" }, { status: 404 });
        }
        return NextResponse.json({ item: updated });
      }

      const [created] = await db
        .insert(adminPathwayItems)
        .values({
          planId: plan.id,
          stage,
          kind,
          title,
          targetDate,
          status,
          priority,
          regattaEventId,
          metricTarget,
          notes,
          sortOrder,
        })
        .returning();
      return NextResponse.json({ item: created }, { status: 201 });
    }

    if (action === "delete_item") {
      if (typeof body.id !== "string" || !body.id.trim()) {
        return NextResponse.json({ error: "Item id is required" }, { status: 400 });
      }
      await db
        .delete(adminPathwayItems)
        .where(and(eq(adminPathwayItems.id, body.id), eq(adminPathwayItems.planId, plan.id)));
      return NextResponse.json({ deleted: true });
    }

    if (action === "seed_template") {
      const existing = await db
        .select({ title: adminPathwayItems.title })
        .from(adminPathwayItems)
        .where(eq(adminPathwayItems.planId, plan.id));
      const existingTitles = new Set(existing.map((r) => r.title.toLowerCase()));
      const missing = DEFAULT_PATHWAY_TEMPLATE.filter(
        (t) => !existingTitles.has(t.title.toLowerCase())
      );
      if (missing.length > 0) {
        await db.insert(adminPathwayItems).values(
          missing.map((item) => ({
            planId: plan.id,
            stage: item.stage,
            kind: item.kind,
            title: item.title,
            priority: item.priority,
            metricTarget: item.metricTarget,
            notes: item.notes,
            sortOrder: item.sortOrder,
            status: "planned" as const,
          }))
        );
      }
      return NextResponse.json({ added: missing.length });
    }

    return NextResponse.json({ error: "Unsupported action" }, { status: 400 });
  } catch (error) {
    return jsonError(error);
  }
}

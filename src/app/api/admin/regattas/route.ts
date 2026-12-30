import { NextResponse } from "next/server";
import { revalidatePath } from "next/cache";
import { requireSuperadmin, jsonError } from "@/lib/auth";
import { db, ensureCoreSchema, withSequentialDatabaseReads } from "@/db";
import { regattaEvents, regattas } from "@/db/schema";
import { eq, and, ne } from "drizzle-orm";
import { slugify } from "@/lib/slug";
import { MIN_RACES_FOR_RANKING } from "@/lib/ranking";
import { asOptionalRaceCount, asPositiveInteger } from "@/lib/validate";
import { revalidatePublicRankings } from "@/lib/revalidatePublic";
import { logAdminChange } from "@/lib/adminChangeLog";
import { linkRegattaEvents } from "@/lib/admin/linkRegattaEvents";
import {
  isRegattaLifecycleStatus,
  REGATTA_LIFECYCLE_STATUSES,
  type RegattaLifecycleStatus,
} from "@/lib/regattaStatus";
import { isKnownSelectionEventId } from "@/lib/selectionEventCatalog";
import {
  externalRegattaImportPolicy,
  normalizeOfficialResultsSourceName,
  normalizeOfficialResultsUrl,
} from "@/lib/externalRegattaImport";

function selectionEventIdFrom(body: {
  isSelectionTrial?: unknown;
  selectionEventId?: unknown;
}): { id: string | null } | { error: string } {
  if (!body.isSelectionTrial) return { id: null };
  const id = String(body.selectionEventId || "").trim();
  if (!id) return { id: null };
  if (!isKnownSelectionEventId(id)) return { error: "Unknown selection event" };
  return { id };
}

function participantConfigFrom(body: Record<string, unknown>):
  | { entryType: "individual" | "crew"; minParticipants: number; maxParticipants: number }
  | { error: string } {
  const entryType = body.entryType === "crew" ? "crew" : "individual";
  if (body.entryType !== undefined && body.entryType !== "crew" && body.entryType !== "individual") {
    return { error: "entryType must be individual or crew" };
  }
  const defaultCount = entryType === "crew" ? 2 : 1;
  const min = asPositiveInteger(
    body.minParticipants == null || body.minParticipants === ""
      ? defaultCount
      : body.minParticipants,
    "minParticipants"
  );
  const max = asPositiveInteger(
    body.maxParticipants == null || body.maxParticipants === ""
      ? defaultCount
      : body.maxParticipants,
    "maxParticipants"
  );
  if (!min.ok) return { error: min.error };
  if (!max.ok) return { error: max.error };
  if (max.value < min.value) {
    return { error: "maxParticipants must be greater than or equal to minParticipants" };
  }
  if (entryType === "individual" && (min.value !== 1 || max.value !== 1)) {
    return { error: "Individual regattas must have exactly one participant per entry" };
  }
  return { entryType, minParticipants: min.value, maxParticipants: max.value };
}

async function syncWeekendSelectionTrial(eventId: string | null | undefined) {
  if (!eventId) return;
  const sheets = await db
    .select({ isSelectionTrial: regattas.isSelectionTrial })
    .from(regattas)
    .where(eq(regattas.eventId, eventId));
  await db
    .update(regattaEvents)
    .set({
      isSelectionTrial: sheets.some((sheet) => sheet.isSelectionTrial),
      updatedAt: new Date(),
    })
    .where(eq(regattaEvents.id, eventId));
  revalidatePath("/calendar");
}

export async function GET(req: Request) {
  try {
    await requireSuperadmin();
    const sp = new URL(req.url).searchParams;
    const all = sp.get("all") === "1" || !sp.has("limit");
    const limitRaw = Number(sp.get("limit"));
    const offsetRaw = Number(sp.get("offset"));
    // Regatta list is usually small; default returns all (capped).
    const limit = all
      ? Math.min(
          2000,
          Number.isFinite(limitRaw) && limitRaw > 0 ? limitRaw : 2000
        )
      : Math.min(
          100,
          Number.isFinite(limitRaw) && limitRaw > 0 ? limitRaw : 50
        );
    const offset = Math.max(0, Number.isFinite(offsetRaw) ? offsetRaw : 0);

    const { count, desc } = await import("drizzle-orm");
    const [rows, totalRow] = await withSequentialDatabaseReads(
      [
        () =>
          db
            .select()
            .from(regattas)
            .orderBy(desc(regattas.date))
            .limit(limit)
            .offset(offset),
        () => db.select({ n: count() }).from(regattas),
      ],
      { label: "admin.regattas.get" }
    );

    return NextResponse.json({
      regattas: rows,
      total: Number(totalRow[0]?.n || 0),
      limit,
      offset,
    });
  } catch (e) {
    return jsonError(e);
  }
}

export async function POST(req: Request) {
  try {
    const auth = await requireSuperadmin();
    if (typeof ensureCoreSchema === "function") {
      await ensureCoreSchema();
    }
    const body = await req.json();

    // Link 2026 calendar weekends to the class sheets already stored.
    // Does not create or publish scoreboards.
    if (body.action === "seed-2026") {
      const linked = await linkRegattaEvents();
      revalidatePublicRankings("regattas:link:2026");
      void logAdminChange({
        actorUserId: auth.userId,
        actorEmail: auth.email,
        action: "regattas_link_2026",
        entityType: "regatta_event",
        summary: `Linked ${linked.linked} class sheets to ${linked.events} events`,
        details: linked,
      });
      return NextResponse.json({
        ok: true,
        ...linked,
        message: `Linked ${linked.linked} class sheets to ${linked.events} events`,
      });
    }

    if (!body.name || !body.date) {
      return NextResponse.json(
        { error: "name and date are required" },
        { status: 400 }
      );
    }
    const slug = slugify(
      (body.slug as string)?.trim() || String(body.name)
    );
    const fleetSizeResult = asPositiveInteger(
      body.totalFleetSize == null || body.totalFleetSize === ""
        ? 50
        : body.totalFleetSize,
      "totalFleetSize"
    );
    if (!fleetSizeResult.ok) {
      return NextResponse.json({ error: fleetSizeResult.error }, { status: 400 });
    }
    const totalFleetSize = fleetSizeResult.value;
    const division = body.division || "Gold";
    const raceCountResult = asOptionalRaceCount(body.raceCount);
    if (!raceCountResult.ok) {
      return NextResponse.json({ error: raceCountResult.error }, { status: 400 });
    }
    const raceCount = raceCountResult.value;
    const geographyInput =
      body.geography != null && String(body.geography).trim()
        ? String(body.geography).trim().toUpperCase().slice(0, 12)
        : "SGP";
    const externalPolicy = externalRegattaImportPolicy(geographyInput);
    const geography = externalPolicy.geography;
    const officialResultsUrl = normalizeOfficialResultsUrl(body.officialResultsUrl);
    const officialResultsSourceName = normalizeOfficialResultsSourceName(
      body.officialResultsSourceName
    );
    const boatClass =
      body.boatClass != null && String(body.boatClass).trim()
        ? String(body.boatClass).trim().slice(0, 40)
        : "Optimist";
    const participantConfig = participantConfigFrom(body);
    if ("error" in participantConfig) {
      return NextResponse.json({ error: participantConfig.error }, { status: 400 });
    }
    let eventId: string | null = null;
    if (body.eventId) {
      const [event] = await db
        .select({ id: regattaEvents.id })
        .from(regattaEvents)
        .where(eq(regattaEvents.id, String(body.eventId)))
        .limit(1);
      if (!event) {
        return NextResponse.json({ error: "Regatta event not found" }, { status: 404 });
      }
      eventId = event.id;
    }
    // Default: counts for series ranking. Off = non-ranking (trial / training / etc.)
    // Fewer than 3 completed races → non-ranking for every class.
    let countsForRanking = body.countsForRanking !== false;
    let finalDivision = division || "Gold";
    if (division === "NonRanking") {
      countsForRanking = false;
      finalDivision = "NonRanking";
    } else if (externalPolicy.forcesNonRanking) {
      // Preserve the organiser's official fleet label, but never score it on an SG board.
      countsForRanking = false;
    } else if (body.countsForRanking === false) {
      countsForRanking = false;
    }
    let rankingNote: string | null = null;
    if (
      raceCount != null &&
      raceCount < MIN_RACES_FOR_RANKING
    ) {
      countsForRanking = false;
      rankingNote = `Regatta with ${raceCount} race(s) is non-ranking (minimum ${MIN_RACES_FOR_RANKING} races required for ranking series).`;
    }

    const venue = body.venue ? String(body.venue).trim() : null;
    const endDate = body.endDate ? String(body.endDate).slice(0, 10) : null;
    const norUrl = body.norUrl ? String(body.norUrl).trim() : null;
    const registrationUrl = body.registrationUrl ? String(body.registrationUrl).trim() : null;
    const isSelectionTrial = Boolean(body.isSelectionTrial);
    const selectionLink = selectionEventIdFrom(body);
    if ("error" in selectionLink) {
      return NextResponse.json({ error: selectionLink.error }, { status: 400 });
    }
    const organizer = body.organizer ? String(body.organizer).trim() : null;
    const scheduleNotes = body.scheduleNotes ? String(body.scheduleNotes).trim() : null;
    if (
      body.status != null &&
      body.status !== "" &&
      !isRegattaLifecycleStatus(body.status)
    ) {
      return NextResponse.json(
        {
          error: `Invalid status. Must be one of: ${REGATTA_LIFECYCLE_STATUSES.join(", ")}`,
        },
        { status: 400 }
      );
    }
    // New class sheets stay unpublished until the Publish step.
    let status: RegattaLifecycleStatus =
      body.status === "in_review" ? "in_review" : "draft";
    if (externalPolicy.requiresOfficialResultsSource) {
      if (!officialResultsUrl || !officialResultsSourceName) {
        return NextResponse.json(
          {
            error:
              "Non-Singapore regattas require an official results URL and source label.",
          },
          { status: 400 }
        );
      }
      status = "in_review";
    }

    const [row] = await db
      .insert(regattas)
      .values({
        eventId,
        name: String(body.name).trim(),
        slug,
        date: String(body.date),
        totalFleetSize,
        division: finalDivision,
        raceCount,
        geography,
        boatClass,
        entryType: participantConfig.entryType,
        minParticipants: participantConfig.minParticipants,
        maxParticipants: participantConfig.maxParticipants,
        countsForRanking,
        venue,
        endDate,
        norUrl,
        registrationUrl,
        officialResultsUrl,
        officialResultsSourceName,
        isSelectionTrial,
        selectionEventId: selectionLink.id,
        organizer,
        scheduleNotes,
        status,
      })
      .onConflictDoNothing({ target: regattas.slug })
      .returning();

    if (!row) {
      const [existingClass] = await db
        .select({
          id: regattas.id,
          name: regattas.name,
          slug: regattas.slug,
          date: regattas.date,
          boatClass: regattas.boatClass,
          division: regattas.division,
        })
        .from(regattas)
        .where(eq(regattas.slug, slug))
        .limit(1);
      return NextResponse.json(
        {
          error: existingClass
            ? `${existingClass.name} already uses this name.`
            : "A class with this name already exists.",
          existing: existingClass ?? null,
        },
        { status: 409 }
      );
    }

    await syncWeekendSelectionTrial(row.eventId);
    revalidatePublicRankings(`regattas:upsert:${row.id}`);
    void logAdminChange({
      actorUserId: auth.userId,
      actorEmail: auth.email,
      action: "regatta.upsert",
      entityType: "regatta",
      entityId: row.id,
      entityLabel: row.name || null,
      summary: `Upserted regatta ${row.name}`,
      details: {
        date: row.date,
        division: row.division,
        boatClass: row.boatClass,
        countsForRanking: row.countsForRanking,
        totalFleetSize: row.totalFleetSize,
      },
      source: "/api/admin/regattas",
    });
    return NextResponse.json({ regatta: row, rankingNote });
  } catch (e) {
    console.error("regattas POST", e);
    return jsonError(e);
  }
}

export async function PATCH(req: Request) {
  try {
    const auth = await requireSuperadmin();
    if (typeof ensureCoreSchema === "function") {
      await ensureCoreSchema();
    }
    const body = await req.json();
    if (!body.id) {
      return NextResponse.json({ error: "id required" }, { status: 400 });
    }
    if (Object.prototype.hasOwnProperty.call(body, "status")) {
      return NextResponse.json(
        {
          error:
            "Publication status must be changed through /api/admin/regattas/:id/publish",
        },
        { status: 400 }
      );
    }

    const patch: Record<string, unknown> = { updatedAt: new Date() };
    if (body.action === "link-event") {
      const eventId = String(body.eventId || "").trim();
      if (!eventId) {
        return NextResponse.json({ error: "Choose a regatta event" }, { status: 400 });
      }
      const [event] = await db
        .select({ id: regattaEvents.id, name: regattaEvents.name })
        .from(regattaEvents)
        .where(eq(regattaEvents.id, eventId))
        .limit(1);
      if (!event) {
        return NextResponse.json({ error: "Regatta event not found" }, { status: 404 });
      }
      patch.eventId = event.id;
    }
    if (body.name !== undefined) patch.name = String(body.name).trim();
    if (body.date !== undefined) patch.date = String(body.date);
    if (body.division !== undefined) patch.division = body.division || "Gold";
    if (body.totalFleetSize !== undefined) {
      const fsr = asPositiveInteger(body.totalFleetSize, "totalFleetSize");
      if (!fsr.ok) {
        return NextResponse.json({ error: fsr.error }, { status: 400 });
      }
      patch.totalFleetSize = fsr.value;
    }
    if (body.raceCount !== undefined) {
      const raceCountResult = asOptionalRaceCount(body.raceCount);
      if (!raceCountResult.ok) {
        return NextResponse.json({ error: raceCountResult.error }, { status: 400 });
      }
      patch.raceCount = raceCountResult.value;
    }
    if (body.geography !== undefined) {
      const geographyInput =
        body.geography === "" || body.geography == null
          ? "SGP"
          : String(body.geography).trim().toUpperCase().slice(0, 12);
      patch.geography = externalRegattaImportPolicy(geographyInput).geography;
    }
    if (body.boatClass !== undefined) {
      patch.boatClass =
        body.boatClass === "" || body.boatClass == null
          ? "Optimist"
          : String(body.boatClass).trim().slice(0, 40);
    }
    if (
      body.entryType !== undefined ||
      body.minParticipants !== undefined ||
      body.maxParticipants !== undefined
    ) {
      const [current] = await db
        .select({
          entryType: regattas.entryType,
          minParticipants: regattas.minParticipants,
          maxParticipants: regattas.maxParticipants,
        })
        .from(regattas)
        .where(eq(regattas.id, String(body.id)))
        .limit(1);
      const participantConfig = participantConfigFrom({
        entryType: body.entryType ?? current?.entryType,
        minParticipants: body.minParticipants ?? current?.minParticipants,
        maxParticipants: body.maxParticipants ?? current?.maxParticipants,
      });
      if ("error" in participantConfig) {
        return NextResponse.json({ error: participantConfig.error }, { status: 400 });
      }
      patch.entryType = participantConfig.entryType;
      patch.minParticipants = participantConfig.minParticipants;
      patch.maxParticipants = participantConfig.maxParticipants;
    }
    if (body.slug !== undefined && body.slug) {
      const slugVal = slugify(String(body.slug));
      if (!slugVal) {
        return NextResponse.json({ error: "Slug cannot be empty" }, { status: 400 });
      }
      const [conflict] = await db
        .select({ id: regattas.id, name: regattas.name })
        .from(regattas)
        .where(and(eq(regattas.slug, slugVal), ne(regattas.id, String(body.id))))
        .limit(1);
      if (conflict) {
        return NextResponse.json(
          {
            error: `Slug "${slugVal}" is already in use by "${conflict.name}". Please choose a different slug.`,
          },
          { status: 409 }
        );
      }
      patch.slug = slugVal;
    }
    if (body.countsForRanking !== undefined) {
      patch.countsForRanking = Boolean(body.countsForRanking);
      if (!body.countsForRanking && patch.division == null) {
        /* keep division unless promoting */
      }
    }
    if (body.venue !== undefined) {
      patch.venue = body.venue === "" || body.venue == null ? null : String(body.venue).trim();
    }
    if (body.endDate !== undefined) {
      patch.endDate = body.endDate === "" || body.endDate == null ? null : String(body.endDate).slice(0, 10);
    }
    if (body.norUrl !== undefined) {
      patch.norUrl = body.norUrl === "" || body.norUrl == null ? null : String(body.norUrl).trim();
    }
    if (body.registrationUrl !== undefined) {
      patch.registrationUrl = body.registrationUrl === "" || body.registrationUrl == null ? null : String(body.registrationUrl).trim();
    }
    if (body.officialResultsUrl !== undefined) {
      const value = normalizeOfficialResultsUrl(body.officialResultsUrl);
      if (body.officialResultsUrl && !value) {
        return NextResponse.json(
          { error: "officialResultsUrl must be a valid http(s) URL" },
          { status: 400 }
        );
      }
      patch.officialResultsUrl = value;
    }
    if (body.officialResultsSourceName !== undefined) {
      patch.officialResultsSourceName = normalizeOfficialResultsSourceName(
        body.officialResultsSourceName
      );
    }
    if (body.isSelectionTrial !== undefined || body.selectionEventId !== undefined) {
      const selectionLink = selectionEventIdFrom({
        isSelectionTrial:
          body.isSelectionTrial !== undefined
            ? body.isSelectionTrial
            : body.selectionEventId
              ? true
              : false,
        selectionEventId: body.selectionEventId,
      });
      if ("error" in selectionLink) {
        return NextResponse.json({ error: selectionLink.error }, { status: 400 });
      }
      if (body.isSelectionTrial !== undefined) {
        patch.isSelectionTrial = Boolean(body.isSelectionTrial);
      }
      patch.selectionEventId = selectionLink.id;
    }
    if (body.organizer !== undefined) {
      patch.organizer = body.organizer === "" || body.organizer == null ? null : String(body.organizer).trim();
    }
    if (body.scheduleNotes !== undefined) {
      patch.scheduleNotes = body.scheduleNotes === "" || body.scheduleNotes == null ? null : String(body.scheduleNotes).trim();
    }
    // Promote / dismiss suggestions
    if (body.action === "promote") {
      patch.countsForRanking = true;
      patch.reviewedAt = new Date();
      if (body.division) patch.division = body.division;
      if (body.geography !== undefined) {
        const geographyInput = String(body.geography || "SGP")
          .trim()
          .toUpperCase()
          .slice(0, 12);
        patch.geography = externalRegattaImportPolicy(geographyInput).geography;
      }
      if (body.boatClass !== undefined) {
        patch.boatClass = String(body.boatClass || "Optimist").slice(0, 40);
      }
      if (!body.division || body.division === "NonRanking") {
        patch.division = "Gold";
      }
    }
    if (body.action === "dismiss") {
      patch.reviewedAt = new Date();
      patch.countsForRanking = false;
    }
    if (body.reviewedAt === null) {
      patch.reviewedAt = null;
    }

    // Resolve effective boat class + race count for ILCA min-races rule
    const [existing] = await db
      .select({
        boatClass: regattas.boatClass,
        raceCount: regattas.raceCount,
        countsForRanking: regattas.countsForRanking,
        geography: regattas.geography,
        officialResultsUrl: regattas.officialResultsUrl,
        officialResultsSourceName: regattas.officialResultsSourceName,
        eventId: regattas.eventId,
      })
      .from(regattas)
      .where(eq(regattas.id, body.id))
      .limit(1);

    const effectiveRaceCount =
      patch.raceCount !== undefined
        ? (patch.raceCount as number | null)
        : existing?.raceCount ?? null;
    const effectiveExternalPolicy = externalRegattaImportPolicy(
      patch.geography ?? existing?.geography
    );
    if (effectiveExternalPolicy.isExternal) {
      patch.countsForRanking = false;
      const sourceUrl =
        (patch.officialResultsUrl as string | null | undefined) ??
        existing?.officialResultsUrl;
      const sourceName =
        (patch.officialResultsSourceName as string | null | undefined) ??
        existing?.officialResultsSourceName;
      if (!sourceUrl || !sourceName) {
        return NextResponse.json(
          {
            error:
              "Non-Singapore regattas require an official results URL and source label.",
          },
          { status: 400 }
        );
      }
      if (body.action === "promote") {
        return NextResponse.json(
          { error: "Non-Singapore regattas cannot be promoted into Singapore rankings." },
          { status: 400 }
        );
      }
    }

    // Promoting an already-ranking regatta would clobber its division /
    // geography / fleet size with suggestion defaults — refuse instead.
    if (body.action === "promote" && existing?.countsForRanking) {
      return NextResponse.json(
        { error: "Regatta already counts for ranking" },
        { status: 409 }
      );
    }
    const races = effectiveRaceCount == null ? null : Number(effectiveRaceCount);
    if (
      body.action === "promote" &&
      races != null &&
      races < MIN_RACES_FOR_RANKING
    ) {
      return NextResponse.json(
        {
          error: `Cannot promote: ${races} completed race(s). Ranking needs at least ${MIN_RACES_FOR_RANKING}.`,
        },
        { status: 400 }
      );
    }
    let rankingNote: string | null = null;
    if (races != null && races < MIN_RACES_FOR_RANKING) {
      patch.countsForRanking = false;
      rankingNote = `Regatta with ${races} race(s) is non-ranking (minimum ${MIN_RACES_FOR_RANKING} races required for ranking series).`;
    }

    const [row] = await db
      .update(regattas)
      .set(patch as typeof regattas.$inferInsert)
      .where(eq(regattas.id, body.id))
      .returning();

    if (!row) {
      return NextResponse.json({ error: "Regatta not found" }, { status: 404 });
    }
    await syncWeekendSelectionTrial(row.eventId);
    if (existing?.eventId && existing.eventId !== row.eventId) {
      await syncWeekendSelectionTrial(existing.eventId);
    }
    revalidatePublicRankings(`regattas:patch:${row.id}`);
    void logAdminChange({
      actorUserId: auth.userId,
      actorEmail: auth.email,
      action: body.action === "promote"
        ? "regatta.promote"
        : body.action === "dismiss"
          ? "regatta.dismiss"
          : "regatta.patch",
      entityType: "regatta",
      entityId: row.id,
      entityLabel: row.name || null,
      summary:
        body.action === "promote"
          ? `Promoted regatta ${row.name} to ranking`
          : body.action === "dismiss"
            ? `Dismissed regatta suggestion ${row.name}`
            : `Updated regatta ${row.name}`,
      details: {
        fields: Object.keys(patch).filter((k) => k !== "updatedAt"),
        action: body.action || null,
      },
      source: "/api/admin/regattas",
    });
    return NextResponse.json({ regatta: row, rankingNote });
  } catch (e) {
    console.error("regattas PATCH", e);
    return jsonError(e);
  }
}

export async function DELETE(req: Request) {
  try {
    const auth = await requireSuperadmin();
    const id = new URL(req.url).searchParams.get("id");
    if (!id) {
      return NextResponse.json({ error: "id required" }, { status: 400 });
    }
    // Results cascade via FK onDelete: cascade
    const deleted = await db
      .delete(regattas)
      .where(eq(regattas.id, id))
      .returning({ id: regattas.id, name: regattas.name });
    if (!deleted[0]) {
      return NextResponse.json({ error: "Regatta not found" }, { status: 404 });
    }
    revalidatePublicRankings(`regattas:delete:${id}`);
    void logAdminChange({
      actorUserId: auth.userId,
      actorEmail: auth.email,
      action: "regatta.delete",
      entityType: "regatta",
      entityId: deleted[0].id,
      entityLabel: deleted[0].name || null,
      summary: `Deleted regatta ${deleted[0].name || id}`,
      source: "/api/admin/regattas",
    });
    return NextResponse.json({ ok: true, id });
  } catch (e) {
    console.error("regattas DELETE", e);
    return jsonError(e);
  }
}

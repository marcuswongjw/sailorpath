import { NextResponse } from "next/server";
import { requireSuperadmin, jsonError } from "@/lib/auth";
import { db } from "@/db";
import { sailors } from "@/db/schema";
import { inArray } from "drizzle-orm";
import {
  hasSilverHistory,
  normalizeNationality,
  normalizeYearsList,
} from "@/lib/seriesMembership";
import { revalidatePublicRankings } from "@/lib/revalidatePublic";
import { adminLog, createAdminRequestId } from "@/lib/adminLog";
import { logAdminChange } from "@/lib/adminChangeLog";

const RANKING_BULK_FIELDS = new Set([
  "goldEntryDate",
  "silverEntryDate",
  "dropDate",
  "currentFleet",
  "ilca4NationalList",
  "ilca6NationalList",
  "sailNumberIlca4",
]);

const ALLOWED = new Set([
  "goldEntryDate",
  "silverEntryDate",
  "dropDate",
  "nationalSquadStatus",
  "currentFleet",
  "school",
  "nationality",
  "natSquadStatusJan25",
  "natSquadStatusJul25",
  "natSquadStatusJan26",
  "natSquadStatusJul26",
  "natSquadStatusJan27",
  "natSquadStatusJul27",
  "club",
  "gender",
  "dob",
  "weight",
  "histRankingJun24",
  "histRankingDec24",
  "histRankingJun25",
  "histRankingDec25",
  "histRankingJun26",
  "histRankingDec26",
  "worlds",
  "european",
  "asian",
  "seaGames",
  "sailNumber",
  "sailNumberIlca4",
  "boardNumber",
  "name",
  "ilca4NationalList",
  "ilca6NationalList",
]);

const NUMERIC = new Set([
  "weight",
  "histRankingJun24",
  "histRankingDec24",
  "histRankingJun25",
  "histRankingDec25",
  "histRankingJun26",
  "histRankingDec26",
]);

const YEARS_LIST = new Set(["worlds", "european", "asian", "seaGames"]);

const BOOLEAN = new Set<string>(["ilca4NationalList", "ilca6NationalList"]);

export async function POST(req: Request) {
  const requestId = createAdminRequestId();
  const t0 = Date.now();
  try {
    const auth = await requireSuperadmin();
    const { sailorIds, field, value, action } = await req.json();

    if (!Array.isArray(sailorIds) || !sailorIds.length) {
      return NextResponse.json({ error: "No sailors selected" }, { status: 400 });
    }

    // Bulk delete
    if (action === "delete") {
      const deleted = await db
        .delete(sailors)
        .where(inArray(sailors.id, sailorIds))
        .returning({ id: sailors.id });
      revalidatePublicRankings(`bulk:delete:${deleted.length}`);
      adminLog({
        requestId,
        action: "bulk.delete",
        path: "/api/admin/bulk",
        role: auth.role,
        actorUserId: auth.userId,
        actorEmail: auth.email,
        entityType: "sailor",
        outcome: "ok",
        ms: Date.now() - t0,
        meta: { count: deleted.length },
      });
      void logAdminChange({
        actorUserId: auth.userId,
        actorEmail: auth.email,
        action: "bulk.delete",
        entityType: "bulk",
        entityId: null,
        entityLabel: null,
        summary: `Bulk deleted ${deleted.length} sailors`,
        details: { count: deleted.length, sailorIds: deleted.map((d) => d.id) },
        source: "/api/admin/bulk",
        requestId,
      });
      return NextResponse.json({
        message: `Deleted ${deleted.length} sailors (and their results).`,
        count: deleted.length,
      });
    }

    if (!ALLOWED.has(field)) {
      return NextResponse.json({ error: "Invalid field" }, { status: 400 });
    }

    let typed: string | number | boolean | null = value;
    if (value === "" || value === "CLEAR") typed = null;
    else if (BOOLEAN.has(field)) {
      const s = String(value).trim().toLowerCase();
      typed = s === "y" || s === "yes" || s === "true" || s === "1";
    } else if (NUMERIC.has(field)) {
      const n = Number(value);
      typed = value === "" || value == null || !Number.isFinite(n) ? null : n;
    } else if (YEARS_LIST.has(field)) {
      typed = value === "" || value == null ? null : normalizeYearsList(value);
    } else if (field === "currentFleet") {
      const { normalizeSgSeriesMembership } = await import(
        "@/lib/seriesMembership"
      );
      if (value === "" || value === "CLEAR" || value == null) {
        typed = "Guest";
      } else {
        typed = normalizeSgSeriesMembership(value) || "Guest";
      }
    } else if (field === "nationality" && typed != null) {
      typed = normalizeNationality(typed);
    }

    // Gold entry & drop must be half-year boundaries (1 Jan / 1 Jul)
    if (
      (field === "goldEntryDate" || field === "dropDate") &&
      typed != null &&
      typed !== ""
    ) {
      const { validateHalfBoundaryDate } = await import("@/lib/datesSg");
      const label =
        field === "goldEntryDate" ? "Gold entry date" : "Drop date";
      const boundaryErr = validateHalfBoundaryDate(String(typed), label);
      if (boundaryErr) {
        return NextResponse.json({ error: boundaryErr }, { status: 400 });
      }
    }

    // Gold entry requires Silver history for each selected sailor
    const settingGold =
      field === "goldEntryDate" && typed != null && typed !== "";
    if (settingGold) {
      const rows = await db
        .select({
          id: sailors.id,
          name: sailors.name,
          silverEntryDate: sailors.silverEntryDate,
          goldEntryDate: sailors.goldEntryDate,
          currentFleet: sailors.currentFleet,
        })
        .from(sailors)
        .where(inArray(sailors.id, sailorIds));
      const blocked = rows.filter((r) => !hasSilverHistory(r));
      if (blocked.length) {
        return NextResponse.json(
          {
            error: `Gold requires Silver history first. Blocked: ${blocked
              .slice(0, 5)
              .map((b) => b.name)
              .join(", ")}${blocked.length > 5 ? "…" : ""}`,
          },
          { status: 400 }
        );
      }
    }

    const patch: Record<string, unknown> = {
      [field]: typed,
      updatedAt: new Date(),
    };
    // Manual bulk nationality clears sail-derived flag
    if (field === "nationality") {
      patch.nationalityFromSail = false;
    }
    // Legacy “current squad” tracks Jul–Dec 2026 period field
    // Keep legacy "current squad" in sync with the latest half when bulk-editing
    if (
      field === "natSquadStatusJul26" ||
      field === "natSquadStatusJan27" ||
      field === "natSquadStatusJul27"
    ) {
      patch.nationalSquadStatus = typed;
    }
    await db.update(sailors).set(patch).where(inArray(sailors.id, sailorIds));

    if (RANKING_BULK_FIELDS.has(String(field))) {
      revalidatePublicRankings(`bulk:${field}:${sailorIds.length}`);
    }

    adminLog({
      requestId,
      action: "bulk.update",
      path: "/api/admin/bulk",
      role: auth.role,
      actorUserId: auth.userId,
      actorEmail: auth.email,
      entityType: "sailor",
      outcome: "ok",
      ms: Date.now() - t0,
      meta: { field: String(field), count: sailorIds.length },
    });
    void logAdminChange({
      actorUserId: auth.userId,
      actorEmail: auth.email,
      action: "bulk.update",
      entityType: "bulk",
      entityId: null,
      entityLabel: String(field),
      summary: `Bulk updated ${field} for ${sailorIds.length} sailors`,
      details: {
        field: String(field),
        count: sailorIds.length,
        value: typed,
      },
      source: "/api/admin/bulk",
      requestId,
    });

    return NextResponse.json({
      message: `Updated ${field} for ${sailorIds.length} sailors`,
    });
  } catch (e) {
    adminLog({
      requestId,
      action: "bulk.mutation",
      path: "/api/admin/bulk",
      outcome: "error",
      ms: Date.now() - t0,
      error: e instanceof Error ? e.message : String(e),
    });
    console.error(e);
    return jsonError(e);
  }
}

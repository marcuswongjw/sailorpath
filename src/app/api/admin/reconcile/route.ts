import { NextResponse } from "next/server";
import { requireSuperadmin, jsonError } from "@/lib/auth";
import { db } from "@/db";
import { regattaResultParticipants, regattaResults, sailorAliases, sailors } from "@/db/schema";
import { normalizeSailorName } from "@/lib/normalize";
import { revalidatePublicRankings } from "@/lib/revalidatePublic";
import { logAdminChange } from "@/lib/adminChangeLog";

export async function POST(req: Request) {
  try {
    const auth = await requireSuperadmin();
    const body = await req.json();
    const { action, rawName, suggestedId, regattaId, rank, nett } = body;

    if (action !== "merge" && action !== "create") {
      return NextResponse.json({ error: "Invalid action" }, { status: 400 });
    }
    if (action === "merge" && !suggestedId) {
      return NextResponse.json({ error: "suggestedId required" }, { status: 400 });
    }
    if (action === "create" && !String(rawName || "").trim()) {
      return NextResponse.json({ error: "rawName required" }, { status: 400 });
    }

    const sailorId = await db.transaction(async (tx) => {
      let resolvedId: string;
      if (action === "merge") {
        resolvedId = String(suggestedId);
        await tx
          .insert(sailorAliases)
          .values({ sailorId: resolvedId, aliasName: rawName })
          .onConflictDoNothing();
      } else {
        const handle =
          String(rawName)
            .toLowerCase()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-|-$/g, "") +
          "-" +
          Date.now().toString(36).slice(-4);
        const [created] = await tx
          .insert(sailors)
          .values({
            name: normalizeSailorName(rawName),
            handle,
            sailNumber: "SGP 000",
            club: "N/A",
          })
          .returning();
        resolvedId = created.id;
        await tx
          .insert(sailorAliases)
          .values({ sailorId: created.id, aliasName: rawName })
          .onConflictDoNothing();
      }

      if (resolvedId && regattaId) {
        const parsedRank = Number(rank);
        const r = Number.isFinite(parsedRank) && parsedRank > 0 ? parsedRank : 999;
        const parsedNett = Number(nett);
        const n =
          nett !== null && nett !== undefined && nett !== "" && Number.isFinite(parsedNett)
            ? parsedNett
            : r;
        const [saved] = await tx
          .insert(regattaResults)
          .values({
            regattaId,
            sailorId: resolvedId,
            rank: r,
            nettScore: n,
          })
          .onConflictDoUpdate({
            target: [regattaResults.sailorId, regattaResults.regattaId],
            set: { rank: r, nettScore: n, updatedAt: new Date() },
          })
          .returning({ id: regattaResults.id });
        if (saved) {
          await tx
            .insert(regattaResultParticipants)
            .values({
              regattaResultId: saved.id,
              sailorId: resolvedId,
              sourceName: String(rawName || "Sailor").trim().slice(0, 200) || "Sailor",
              displayOrder: 1,
              role: "solo",
              matchStatus: "matched",
              rankingCredit: true,
            })
            .onConflictDoNothing({
              target: [
                regattaResultParticipants.regattaResultId,
                regattaResultParticipants.displayOrder,
              ],
            });
        }
      }

      return resolvedId;
    });

    revalidatePublicRankings(`reconcile:${action}`);
    void logAdminChange({
      actorUserId: auth.userId,
      actorEmail: auth.email,
      action: action === "merge" ? "reconcile.merge" : "reconcile.create",
      entityType: "sailor",
      entityId: sailorId,
      entityLabel: String(rawName || "").trim() || null,
      summary: `Reconciled "${rawName}" via ${action}${regattaId ? " with regatta result" : ""}`,
      details: { action, rawName, suggestedId: suggestedId ?? null, regattaId: regattaId ?? null },
      source: "/api/admin/reconcile",
    });

    return NextResponse.json({ ok: true, sailorId });
  } catch (e) {
    console.error(e);
    return jsonError(e);
  }
}

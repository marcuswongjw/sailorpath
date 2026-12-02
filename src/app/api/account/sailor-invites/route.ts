import { NextResponse } from "next/server";
import { and, eq } from "drizzle-orm";
import { revalidatePublicRankings } from "@/lib/revalidatePublic";
import { getAuthContext, jsonError } from "@/lib/auth";
import { db } from "@/db";
import { sailorClaims, sailors } from "@/db/schema";
import { applyClaimAccountRole } from "@/lib/claimAccountRole";
import { parseClaimRelation } from "@/lib/claimRelation";
import { lockInviteProfile } from "@/lib/inviteTransitionLocks";
import { notifyAccountRoleChange } from "@/lib/roleChangeNotify";
import { notifySuperadminAssignedRoleAccepted } from "@/lib/notifications";

// Omit heard_about: invitation responses also work before its optional migration.
const claimColumns = {
  id: sailorClaims.id,
  sailorId: sailorClaims.sailorId,
  requesterId: sailorClaims.requesterId,
  status: sailorClaims.status,
  source: sailorClaims.source,
  relation: sailorClaims.relation,
};

/** Body: { id: string, action: "accept" | "decline" } */
export async function POST(req: Request) {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json({ error: "Sign in required" }, { status: 401 });
    }
    const body = await req.json().catch(() => ({}));
    const id = String(body.id || "").trim();
    const action = String(body.action || "").trim();
    if (!id || !["accept", "decline"].includes(action)) {
      return NextResponse.json(
        { error: "id and action (accept|decline) are required" }, { status: 400 }
      );
    }

    // This lookup only resolves the lock target. No status/identity decision is
    // trusted until the claim has been re-read under the sailor and claim locks.
    const [ref] = await db.select(claimColumns).from(sailorClaims)
      .where(and(eq(sailorClaims.id, id), eq(sailorClaims.requesterId, auth.userId)))
      .limit(1);
    if (!ref) {
      return NextResponse.json({ error: "Request not found" }, { status: 404 });
    }

    const result = await db.transaction(async (tx) => {
      // Same order as admin claim revocation and merge: sailor -> claim -> profile.
      const [sailor] = await tx.select({ parentId: sailors.parentId, name: sailors.name })
        .from(sailors).where(eq(sailors.id, ref.sailorId)).for("update");
      if (!sailor) return { error: "Sailor not found", status: 404 } as const;
      const [claim] = await tx.select(claimColumns).from(sailorClaims)
        .where(eq(sailorClaims.id, id)).for("update");
      if (!claim || claim.requesterId !== auth.userId) {
        return { error: "Request not found", status: 404 } as const;
      }
      if (claim.sailorId !== ref.sailorId) {
        return { error: "Claim moved to another sailor. Reload and retry.", status: 409 } as const;
      }
      if (claim.source !== "admin") {
        return { error: "This request cannot be accepted", status: 400 } as const;
      }
      if ((claim.status === "approved" && action === "accept") ||
          (claim.status === "rejected" && action === "decline")) {
        return { status: claim.status, changed: false } as const;
      }
      if (claim.status !== "pending") {
        return { error: "This request cannot be accepted", status: 400 } as const;
      }

      const relation = parseClaimRelation(claim.relation) || "parent";
      const status = action === "accept" ? "approved" : "rejected";
      const user = action === "accept" ? await lockInviteProfile(tx, auth.userId) : null;
      if (action === "accept" && !user) {
        return { error: "User account not found", status: 404 } as const;
      }
      const now = new Date();
      const [updated] = await tx.update(sailorClaims)
        .set({ status, ...(action === "accept" ? { relation } : {}), updatedAt: now })
        .where(and(
          eq(sailorClaims.id, id), eq(sailorClaims.sailorId, claim.sailorId),
          eq(sailorClaims.requesterId, auth.userId), eq(sailorClaims.source, "admin"),
          eq(sailorClaims.status, "pending")
        ))
        .returning({ id: sailorClaims.id });
      // A trigger or an unexpected competing writer must not partially grant access.
      if (!updated) throw new Error("Invitation changed. Reload and retry.");
      if (action === "decline") return { status, changed: false } as const;

      if (!sailor.parentId || sailor.parentId === auth.userId) {
        const [owner] = await tx.update(sailors).set({
          parentId: auth.userId, ownerRelation: relation, updatedAt: now,
        }).where(eq(sailors.id, claim.sailorId)).returning({ id: sailors.id });
        if (!owner) throw new Error("Sailor ownership changed. Reload and retry.");
      }
      const roleNotice = await applyClaimAccountRole(auth.userId, relation, tx);
      return { status, changed: true, claim, relation, roleNotice, sailor, user: user! } as const;
    });
    if (typeof result.status === "number") {
      return NextResponse.json({ error: result.error }, { status: result.status });
    }
    if (result.changed) {
      // Never send success notifications for a transaction that rolled back.
      await notifySuperadminAssignedRoleAccepted({
        userId: result.user.id, email: result.user.email, name: result.user.fullName,
        assignedRole: result.roleNotice?.nextRole || result.user.role,
        relation: result.relation, sailorName: result.sailor.name,
        source: "/api/account/sailor-invites",
      });
      if (result.roleNotice) {
        await notifyAccountRoleChange({
          ...result.roleNotice, eventId: `claim/${id}/${result.relation}`,
          sailorName: result.sailor.name,
        });
      }
      revalidatePublicRankings(`claim-accept:${result.claim.sailorId}`);
    }
    return NextResponse.json({ ok: true, status: result.status });
  } catch (e) {
    console.error("sailor invite response", e);
    return jsonError(e);
  }
}

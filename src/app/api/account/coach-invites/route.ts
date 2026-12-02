import { NextResponse } from "next/server";
import { and, eq } from "drizzle-orm";
import { getAuthContext, jsonError } from "@/lib/auth";
import { db } from "@/db";
import { coachAccessRequests, profiles } from "@/db/schema";
import { lockCoachInviteRequest, lockInviteProfile } from "@/lib/inviteTransitionLocks";
import { notifyAccountRoleChange } from "@/lib/roleChangeNotify";
import { notifySuperadminAssignedRoleAccepted } from "@/lib/notifications";

/** Body: { token: string, action: "accept" | "decline" } */
export async function POST(req: Request) {
  try {
    const auth = await getAuthContext();
    if (!auth) {
      return NextResponse.json({ error: "Sign in required" }, { status: 401 });
    }
    const body = await req.json().catch(() => ({}));
    const token = String(body.token || "").trim();
    const action = String(body.action || "").trim();
    if (!token || !["accept", "decline"].includes(action)) {
      return NextResponse.json(
        { error: "token and action (accept|decline) are required" }, { status: 400 }
      );
    }

    // Discovery only; revocation/reissue may invalidate this token before locking.
    const [ref] = await db.select({
      id: coachAccessRequests.id, requesterId: coachAccessRequests.requesterId,
    }).from(coachAccessRequests).where(eq(coachAccessRequests.inviteToken, token)).limit(1);
    if (!ref) {
      return NextResponse.json({ error: "Invitation not found" }, { status: 404 });
    }
    const result = await db.transaction(async (tx) => {
      // All coach admin/respond paths use profile -> request to avoid deadlocks.
      const user = await lockInviteProfile(tx, ref.requesterId);
      const request = await lockCoachInviteRequest(tx, ref.id);
      if (!user || !request) return { error: "Invitation not found", status: 404 } as const;
      if (request.requesterId !== ref.requesterId) {
        return { error: "Invitation changed. Reload and retry.", status: 409 } as const;
      }
      if (request.requesterId !== auth.userId) {
        return { error: "Sign in with the invited account to respond", status: 403 } as const;
      }
      if (request.source !== "admin" || request.status !== "pending" || request.inviteToken !== token) {
        return { error: "This invitation is no longer open", status: 400 } as const;
      }
      const status = action === "accept" ? "approved" : "rejected";
      const now = new Date();
      const roleChanged = action === "accept" && user.role !== "superadmin" && user.role !== "coach";
      if (roleChanged) {
        const [updatedRole] = await tx.update(profiles).set({ role: "coach", updatedAt: now })
          .where(and(eq(profiles.id, user.id), eq(profiles.role, user.role)))
          .returning({ id: profiles.id });
        if (!updatedRole) throw new Error("Account role changed. Reload and retry.");
      }
      const [updated] = await tx.update(coachAccessRequests).set({
        status, inviteToken: null, reviewedAt: now, reviewedBy: auth.userId, updatedAt: now,
      }).where(and(
        eq(coachAccessRequests.id, request.id), eq(coachAccessRequests.requesterId, auth.userId),
        eq(coachAccessRequests.source, "admin"), eq(coachAccessRequests.status, "pending"),
        eq(coachAccessRequests.inviteToken, token)
      )).returning({ id: coachAccessRequests.id });
      if (!updated) throw new Error("Invitation changed. Reload and retry.");
      return { status, user, request, roleChanged } as const;
    });
    if (typeof result.status === "number") {
      return NextResponse.json({ error: result.error }, { status: result.status });
    }
    // Notifications run after role and request have committed together.
    if (action === "accept") {
      await notifySuperadminAssignedRoleAccepted({
        userId: result.user.id, email: result.user.email, name: result.user.fullName,
        assignedRole: "coach", source: "/api/account/coach-invites",
      });
      if (result.roleChanged) {
        await notifyAccountRoleChange({
          to: result.user.email, name: result.user.fullName,
          previousRole: result.user.role, nextRole: "coach",
          eventId: `coach-request/${result.request.id}`, relation: "coach",
        });
      }
    }
    return NextResponse.json({ ok: true, status: result.status });
  } catch (error) {
    console.error("coach invite response", error);
    return jsonError(error);
  }
}

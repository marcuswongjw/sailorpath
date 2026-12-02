import { randomBytes } from "crypto";
import { NextResponse } from "next/server";
import { and, asc, desc, eq } from "drizzle-orm";
import { db, withSequentialDatabaseReads } from "@/db";
import { coachAccessRequests, profiles } from "@/db/schema";
import { jsonError, requireSuperadmin } from "@/lib/auth";
import { logAdminChange } from "@/lib/adminChangeLog";
import { notifyCoachInvite } from "@/lib/coachInviteNotify";
import { notifyAccountRoleChange } from "@/lib/roleChangeNotify";
import { lockCoachInviteRequest, lockInviteProfile } from "@/lib/inviteTransitionLocks";

export async function GET(request: Request) {
  try {
    await requireSuperadmin(request?.signal);
    const [requests, coaches] = await withSequentialDatabaseReads(
      [
        () => db.select({
          id: coachAccessRequests.id,
          requesterId: coachAccessRequests.requesterId,
          status: coachAccessRequests.status,
          requestedAt: coachAccessRequests.requestedAt,
          reviewedAt: coachAccessRequests.reviewedAt,
          requesterName: profiles.fullName,
          requesterEmail: profiles.email,
          requesterRole: profiles.role,
          source: coachAccessRequests.source,
        }).from(coachAccessRequests)
          .innerJoin(profiles, eq(coachAccessRequests.requesterId, profiles.id))
          .orderBy(desc(coachAccessRequests.requestedAt)),
        () => db.select({
          id: profiles.id, email: profiles.email, fullName: profiles.fullName,
          role: profiles.role, createdAt: profiles.createdAt,
        }).from(profiles).where(eq(profiles.role, "coach"))
          .orderBy(desc(profiles.updatedAt)),
      ],
      { label: "admin.coach_access.get", signal: request?.signal }
    );
    return NextResponse.json({ requests, coaches });
  } catch (error) {
    return jsonError(error);
  }
}

export async function POST(req: Request) {
  try {
    const auth = await requireSuperadmin();
    const body = await req.json();
    const userId = String(body.userId || "").trim();
    const action = String(body.action || "").trim();
    if (!userId || !["assign", "revoke"].includes(action)) {
      return NextResponse.json(
        { error: "userId and action (assign|revoke) are required" }, { status: 400 }
      );
    }

    const result = await db.transaction(async (tx) => {
      // Matches coach acceptance/review: current profile -> current request(s).
      const user = await lockInviteProfile(tx, userId);
      if (!user) return { error: "User not found", status: 404 } as const;
      if (user.role === "superadmin") {
        return { error: "Cannot modify role of a superadmin", status: 400 } as const;
      }
      const requests = await tx.select({
        id: coachAccessRequests.id, status: coachAccessRequests.status,
        source: coachAccessRequests.source, inviteToken: coachAccessRequests.inviteToken,
      }).from(coachAccessRequests).where(eq(coachAccessRequests.requesterId, userId))
        .orderBy(asc(coachAccessRequests.id)).for("update");
      const now = new Date();
      if (action === "assign") {
        if (user.role === "coach") {
          // Old email links must not remain usable for an already-granted role.
          const cleared = await tx.update(coachAccessRequests).set({ inviteToken: null, updatedAt: now })
            .where(eq(coachAccessRequests.requesterId, userId)).returning({ id: coachAccessRequests.id });
          if (cleared.length !== requests.length) throw new Error("Invitation changed. Reload and retry.");
          return { user, alreadyCoach: true } as const;
        }
        const inviteToken = randomBytes(32).toString("base64url");
        const existingReq = requests[0];
        // Invalidate all old tokens without deleting any historical/duplicate row.
        const cleared = await tx.update(coachAccessRequests).set({ inviteToken: null, updatedAt: now })
          .where(eq(coachAccessRequests.requesterId, userId)).returning({ id: coachAccessRequests.id });
        if (cleared.length !== requests.length) throw new Error("Invitation changed. Reload and retry.");
        if (existingReq) {
          const [updated] = await tx.update(coachAccessRequests).set({
            status: "pending", source: "admin", inviteToken, requestedAt: now,
            reviewedAt: null, reviewedBy: null, updatedAt: now,
          }).where(and(
            eq(coachAccessRequests.id, existingReq.id), eq(coachAccessRequests.requesterId, userId),
            eq(coachAccessRequests.status, existingReq.status), eq(coachAccessRequests.source, existingReq.source)
          )).returning({ id: coachAccessRequests.id });
          if (!updated) throw new Error("Invitation changed. Reload and retry.");
        } else {
          const [created] = await tx.insert(coachAccessRequests).values({
            requesterId: userId, status: "pending", source: "admin", inviteToken,
          }).returning({ id: coachAccessRequests.id });
          if (!created) throw new Error("Could not save the invitation");
        }
        return { user, inviteToken } as const;
      }

      // Preserve the existing explicit revoke policy: reset non-superadmins to sailor.
      const [updatedRole] = await tx.update(profiles).set({ role: "sailor", updatedAt: now })
        .where(and(eq(profiles.id, userId), eq(profiles.role, user.role)))
        .returning({ id: profiles.id });
      if (!updatedRole) throw new Error("Account role changed. Reload and retry.");
      // Revoke every matching request/token; never destructively deduplicate.
      const revoked = await tx.update(coachAccessRequests).set({
        status: "rejected", inviteToken: null, reviewedAt: now,
        reviewedBy: auth.userId, updatedAt: now,
      }).where(eq(coachAccessRequests.requesterId, userId)).returning({ id: coachAccessRequests.id });
      if (revoked.length !== requests.length) throw new Error("Request changed. Reload and retry.");
      return { user, revoked: true } as const;
    });
    if ("error" in result) {
      return NextResponse.json({ error: result.error }, { status: result.status });
    }
    const { user } = result;
    if ("alreadyCoach" in result) {
      return NextResponse.json({ ok: true, alreadyCoach: true, user });
    }
    // External effects are outside the transaction, after all writes committed.
    if (typeof result.inviteToken === "string") {
      await notifyCoachInvite({ to: user.email, name: user.fullName, token: result.inviteToken });
      await logAdminChange({
        actorUserId: auth.userId, actorEmail: auth.email,
        action: "coach_role_invited", entityType: "profile", entityId: user.id,
        entityLabel: user.fullName,
        summary: `Invited ${user.fullName} (${user.email}) to accept coach access`,
        details: { targetUserId: user.id, targetEmail: user.email, previousRole: user.role, awaitingAccept: true },
        source: "/api/admin/coach-access",
      });
      return NextResponse.json({ ok: true, invited: true, user });
    }
    await logAdminChange({
      actorUserId: auth.userId, actorEmail: auth.email,
      action: "coach_role_revoked", entityType: "profile", entityId: user.id,
      entityLabel: user.fullName,
      summary: `Revoked coach role for ${user.fullName} (${user.email})`,
      details: { targetUserId: user.id, targetEmail: user.email, previousRole: user.role, newRole: "sailor" },
      source: "/api/admin/coach-access",
    });
    if (user.role !== "sailor") {
      await notifyAccountRoleChange({
        to: user.email, name: user.fullName, previousRole: user.role, nextRole: "sailor",
      });
    }
    return NextResponse.json({ ok: true, user: { ...user, role: "sailor" } });
  } catch (error) {
    console.error("admin direct coach assign", error);
    return jsonError(error);
  }
}

export async function PATCH(req: Request) {
  try {
    const auth = await requireSuperadmin();
    const body = await req.json();
    const id = String(body.id || "").trim();
    const action = String(body.action || "").trim();
    if (!id || !["approve", "reject"].includes(action)) {
      return NextResponse.json(
        { error: "id and action (approve|reject) are required" }, { status: 400 }
      );
    }
    // Resolve only the profile lock target, then re-read request identity/state.
    const [ref] = await db.select({ requesterId: coachAccessRequests.requesterId })
      .from(coachAccessRequests).where(eq(coachAccessRequests.id, id)).limit(1);
    if (!ref) return NextResponse.json({ error: "Request not found" }, { status: 404 });
    const result = await db.transaction(async (tx) => {
      const user = await lockInviteProfile(tx, ref.requesterId);
      const request = await lockCoachInviteRequest(tx, id);
      if (!request || !user) return { error: "Request not found", status: 404 } as const;
      if (request.requesterId !== ref.requesterId) {
        return { error: "Request changed. Reload and retry.", status: 409 } as const;
      }
      if (action === "approve" && request.source === "admin") {
        return { error: "Waiting for this user to accept or decline the email", status: 400 } as const;
      }
      const status = action === "approve" ? "approved" : "rejected";
      // A stale approve must not reopen a rejected/revoked request. A fresh user
      // request or admin invitation is required. Repeated approvals are no-ops.
      if (action === "approve" && request.status === "rejected") {
        return { error: "This request is no longer open", status: 400 } as const;
      }
      const changed = request.status !== status;
      const roleChanged = changed && action === "approve" && user.role !== "superadmin" && user.role !== "coach";
      const now = new Date();
      if (roleChanged) {
        const [updatedRole] = await tx.update(profiles).set({ role: "coach", updatedAt: now })
          .where(and(eq(profiles.id, user.id), eq(profiles.role, user.role)))
          .returning({ id: profiles.id });
        if (!updatedRole) throw new Error("Account role changed. Reload and retry.");
      }
      const [updated] = await tx.update(coachAccessRequests).set({
        status, inviteToken: null, reviewedAt: now,
        reviewedBy: auth.userId, updatedAt: now,
      }).where(and(
        eq(coachAccessRequests.id, id), eq(coachAccessRequests.requesterId, user.id),
        eq(coachAccessRequests.source, request.source), eq(coachAccessRequests.status, request.status)
      )).returning({ id: coachAccessRequests.id });
      if (!updated) throw new Error("Request changed. Reload and retry.");
      // Rejecting a request does not demote an existing coach; explicit revoke does.
      return { user, status, changed, roleChanged } as const;
    });
    if (typeof result.status === "number") {
      return NextResponse.json({ error: result.error }, { status: result.status });
    }
    if (result.changed) {
      await logAdminChange({
        actorUserId: auth.userId, actorEmail: auth.email,
        action: action === "approve" ? "coach_access_approved" : "coach_access_rejected",
        entityType: "profile", entityId: result.user.id, entityLabel: result.user.fullName,
        summary: `${action === "approve" ? "Approved" : "Rejected"} coach access for ${result.user.fullName}`,
        details: { requestId: id, requesterEmail: result.user.email },
        source: "/api/admin/coach-access",
      });
    }
    if (result.roleChanged) {
      await notifyAccountRoleChange({
        to: result.user.email, name: result.user.fullName,
        previousRole: result.user.role, nextRole: "coach",
        eventId: `coach-request/${id}`, relation: "coach",
      });
    }
    return NextResponse.json({ ok: true, status: result.status });
  } catch (error) {
    console.error("admin coach access", error);
    return jsonError(error);
  }
}

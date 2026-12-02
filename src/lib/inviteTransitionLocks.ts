import { eq } from "drizzle-orm";
import type { db } from "@/db";
import { coachAccessRequests, profiles } from "@/db/schema";

// Call only inside the caller's transaction. Coach transitions lock the profile
// first, then request rows; sailor transitions lock sailor, claim, then profile.
export type InviteWriteDatabase = Pick<typeof db, "select" | "update">;

export async function lockInviteProfile(tx: InviteWriteDatabase, userId: string) {
  const [profile] = await tx
    .select({
      id: profiles.id,
      email: profiles.email,
      fullName: profiles.fullName,
      role: profiles.role,
    })
    .from(profiles)
    .where(eq(profiles.id, userId))
    .for("update");
  return profile;
}

export async function lockCoachInviteRequest(tx: InviteWriteDatabase, id: string) {
  const [request] = await tx
    .select({
      id: coachAccessRequests.id,
      requesterId: coachAccessRequests.requesterId,
      status: coachAccessRequests.status,
      source: coachAccessRequests.source,
      inviteToken: coachAccessRequests.inviteToken,
    })
    .from(coachAccessRequests)
    .where(eq(coachAccessRequests.id, id))
    .for("update");
  return request;
}

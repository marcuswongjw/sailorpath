import { and, eq } from "drizzle-orm";
import type { db } from "@/db";
import { profiles } from "@/db/schema";
import {
  profileRoleFromRelation,
  type ClaimRelation,
} from "@/lib/claimRelation";

export type ClaimRoleNotice = {
  to: string;
  name: string | null;
  previousRole: string;
  nextRole: string;
  relation: "parent" | "sailor";
};

/**
 * Sets profiles.role for a parent or sailor claim.
 * Coach and superadmin accounts are left unchanged and are not emailed.
 * Returns the notice even when the role string was already correct, so an
 * approval still tells the user.
 * Requires the caller's transaction to keep the profile write atomic with approval.
 * Call after the sailor and claim locks; re-read the role under a profile lock.
 */
export async function applyClaimAccountRole(
  userId: string,
  relation: ClaimRelation,
  database: Pick<typeof db, "select" | "update">
): Promise<ClaimRoleNotice | null> {
  const targetRole = profileRoleFromRelation(relation);
  if (!targetRole) return null;
  const [prof] = await database
    .select({
      role: profiles.role,
      email: profiles.email,
      fullName: profiles.fullName,
    })
    .from(profiles)
    .where(eq(profiles.id, userId))
    .for("update");
  if (!prof || prof.role === "superadmin" || prof.role === "coach") return null;
  if (prof.role !== targetRole) {
    const [updated] = await database
      .update(profiles)
      .set({ role: targetRole, updatedAt: new Date() })
      .where(and(eq(profiles.id, userId), eq(profiles.role, prof.role)))
      .returning({ id: profiles.id });
    if (!updated) throw new Error("Account role changed. Reload and retry.");
  }
  return {
    to: prof.email,
    name: prof.fullName,
    previousRole: prof.role,
    nextRole: targetRole,
    relation: targetRole,
  };
}

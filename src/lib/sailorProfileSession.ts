import { cookies } from "next/headers";
import { getSailorByHandle } from "@/lib/queries";
import { loadShareSailor, loadShareSailorResults } from "@/lib/publicShareData";
import { getAuthContext } from "@/lib/auth";
import { resolveProfileAccess } from "@/lib/viewAs";
import { canManageSailor } from "@/lib/claimAccess";
import { getProfileFollowState } from "@/lib/followedSailorsQuery";
import { buildSailorProfileView } from "@/lib/sailorProfileView";
import type { SailorProfileViewProps } from "@/components/sailor-profile/types";

function requestMayHaveSession(cookieNames: string[]): boolean {
  return cookieNames.some(
    (name) =>
      name.startsWith("sailorpath-public-auth") ||
      name.startsWith("sailorpath-admin-auth") ||
      name.startsWith("sb-") ||
      name.includes("supabase-auth-token")
  );
}

export async function loadSailorProfileSession(
  sailorHandle: string,
  query: { edit?: string; claim?: string; ref?: string } = {}
): Promise<SailorProfileViewProps | null> {
  const cached = await loadShareSailor(sailorHandle);
  if (!cached) return null;

  const editIntent = query.edit === "1";
  const claimIntent = query.claim === "1";
  const claimRef = typeof query.ref === "string" && query.ref.trim() ? query.ref.trim().slice(0, 80) : null;

  let sailor = cached;
  let access = resolveProfileAccess({
    userId: null,
    role: null,
    sailorParentId: null,
  });
  let auth: Awaited<ReturnType<typeof getAuthContext>> | null = null;

  const cookieStore = await cookies();
  const mayHaveSession = requestMayHaveSession(cookieStore.getAll().map((cookie) => cookie.name));
  auth = mayHaveSession ? await getAuthContext().catch(() => null) : null;

  if (auth?.userId) {
    const currentSailor = await getSailorByHandle(sailorHandle).catch(() => null);
    if (currentSailor) {
      let hasApprovedClaim = false;
      if (currentSailor.parentId !== auth.userId) {
        hasApprovedClaim = await canManageSailor(
          currentSailor.id,
          auth.userId,
          false,
          currentSailor.parentId
        ).catch(() => false);
      }
      access = resolveProfileAccess({
        userId: auth.userId,
        role: auth.role,
        sailorParentId: currentSailor.parentId,
        hasApprovedClaim,
      });
      if (access.canSeePrivate) sailor = currentSailor;
    }
  }

  const results = await loadShareSailorResults(sailor.id).catch(() => []);
  let followControl: SailorProfileViewProps["followControl"] = {
    sailorId: sailor.id,
    following: false,
    disabled: access.isOwner,
    nextPath: `/sailors/${encodeURIComponent(sailor.handle)}`,
  };
  if (auth?.userId) {
    const followState = await getProfileFollowState(auth.userId, sailor.id, access.isOwner);
    followControl = {
      sailorId: sailor.id,
      following: followState.following,
      disabled: followState.disabled,
      nextPath: `/sailors/${encodeURIComponent(sailor.handle)}`,
    };
  }

  return buildSailorProfileView({
    sailor,
    results,
    canSeePrivate: access.canSeePrivate,
    canClaim: access.canClaim,
    isOwner: access.isOwner,
    isLoggedIn: Boolean(auth?.userId),
    editIntent,
    claimIntent,
    claimRef,
    followControl,
  });
}

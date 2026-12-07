"use client";

import { useQuery } from "@tanstack/react-query";
import { adminQueryKeys } from "@/components/admin/adminQueryKeys";
import { adminJson } from "@/components/admin/adminFetch";
import { coachRequestsFromCache } from "@/components/admin/coachAccessCache";
import { totalPendingAdminInboxItems } from "@/lib/admin/adminInboxCounts";
import type {
  AdminInboxQueueStates,
  AdminQueueState,
} from "@/lib/admin/adminInboxCounts";

function queueState(query: {
  data: unknown;
  isError: boolean;
  isSuccess: boolean;
  dataUpdatedAt: number;
}): AdminQueueState {
  return {
    status: query.isError
      ? query.data !== undefined
        ? "stale"
        : "unavailable"
      : query.isSuccess
        ? "ready"
        : "loading",
    updatedAt: query.dataUpdatedAt,
  };
}

type ClaimNotification = { status?: string; createdAt?: string | null };
type DatedRow = { createdAt?: string | null; requestedAt?: string | null };

function earliest(values: Array<string | null | undefined>): number | null {
  let best: number | null = null;
  for (const value of values) {
    if (!value) continue;
    const time = new Date(value).getTime();
    if (!Number.isFinite(time)) continue;
    if (best == null || time < best) best = time;
  }
  return best;
}

/** Actionable inbox queue counts and oldest-first landing view (60s poll). */
export function useAdminNotifications(isSuperadmin: boolean) {
  const claimsQuery = useQuery({
    queryKey: adminQueryKeys.claims(),
    enabled: isSuperadmin,
    refetchInterval: 60_000,
    refetchIntervalInBackground: false,
    queryFn: async ({ signal }) => {
      const data = await adminJson<{ claims?: ClaimNotification[] }>(
        "/api/admin/claims",
        { signal },
      );
      return (data.claims || []) as ClaimNotification[];
    },
  });

  const supportQuery = useQuery({
    queryKey: adminQueryKeys.support("new"),
    enabled: isSuperadmin,
    refetchInterval: 60_000,
    refetchIntervalInBackground: false,
    queryFn: async ({ signal }) => {
      const data = await adminJson<{ messages?: DatedRow[] }>(
        "/api/support?status=new",
        { signal },
      );
      return (data.messages || []) as DatedRow[];
    },
  });

  const coachAccessQuery = useQuery({
    queryKey: adminQueryKeys.coachAccess(),
    enabled: isSuperadmin,
    refetchInterval: 60_000,
    refetchIntervalInBackground: false,
    queryFn: async ({ signal }) => {
      const data = await adminJson<{
        requests?: Array<ClaimNotification & DatedRow>;
        coaches?: unknown[];
      }>("/api/admin/coach-access", { signal });
      return {
        requests: (Array.isArray(data.requests) ? data.requests : []) as Array<
          ClaimNotification & DatedRow
        >,
        coaches: Array.isArray(data.coaches) ? data.coaches : [],
      };
    },
  });

  const suggestionsQuery = useQuery({
    queryKey: adminQueryKeys.regattaSuggestions(),
    enabled: isSuperadmin,
    refetchInterval: 60_000,
    refetchIntervalInBackground: false,
    queryFn: async ({ signal }) => {
      return adminJson<{ count?: number; suggestions?: unknown[] }>(
        "/api/admin/regatta-suggestions",
        { signal },
      );
    },
  });

  const claimsPendingCount = (claimsQuery.data ?? []).filter(
    (claim) => claim.status === "pending",
  ).length;
  const supportNewCount = supportQuery.data?.length ?? 0;
  const coachPendingCount = coachRequestsFromCache(
    coachAccessQuery.data,
  ).filter((request) => request.status === "pending").length;
  const suggestionsCount = Number(suggestionsQuery.data?.count ?? 0);
  const inboxQueueCounts = {
    suggestions: suggestionsCount,
    claims: claimsPendingCount,
    coaches: coachPendingCount,
    support: supportNewCount,
  };
  const inboxNotifCount = totalPendingAdminInboxItems(inboxQueueCounts);
  const inboxQueueStates: AdminInboxQueueStates = {
    suggestions: queueState(suggestionsQuery),
    claims: queueState(claimsQuery),
    coaches: queueState(coachAccessQuery),
    support: queueState(supportQuery),
  };
  const retryInbox = () => {
    void claimsQuery.refetch();
    void supportQuery.refetch();
    void coachAccessQuery.refetch();
    void suggestionsQuery.refetch();
  };

  const pendingClaims = (claimsQuery.data ?? []).filter(
    (claim) => claim.status === "pending",
  );
  const pendingCoaches = coachRequestsFromCache(coachAccessQuery.data).filter(
    (request) => request.status === "pending",
  ) as Array<ClaimNotification & DatedRow>;
  const suggestionRows = (
    Array.isArray(suggestionsQuery.data?.suggestions)
      ? suggestionsQuery.data.suggestions
      : []
  ) as DatedRow[];
  const queues = [
    {
      view: "suggestions" as const,
      count: suggestionsCount,
      at: earliest(suggestionRows.map((row) => row.createdAt)),
    },
    {
      view: "claims" as const,
      count: claimsPendingCount,
      at: earliest(pendingClaims.map((claim) => claim.createdAt)),
    },
    {
      view: "coaches" as const,
      count: coachPendingCount,
      at: earliest(
        pendingCoaches.map(
          (request) => request.requestedAt || request.createdAt,
        ),
      ),
    },
    {
      view: "support" as const,
      count: supportNewCount,
      at: earliest((supportQuery.data ?? []).map((row) => row.createdAt)),
    },
  ].filter((queue) => queue.count > 0);
  queues.sort(
    (a, b) =>
      (a.at ?? Number.MAX_SAFE_INTEGER) - (b.at ?? Number.MAX_SAFE_INTEGER),
  );
  const inboxLandingView = queues[0]?.view ?? "claims";

  return {
    claimsPendingCount,
    supportNewCount,
    coachPendingCount,
    suggestionsCount,
    inboxQueueCounts,
    inboxNotifCount,
    inboxLandingView,
    inboxQueueStates,
    retryInbox,
  };
}

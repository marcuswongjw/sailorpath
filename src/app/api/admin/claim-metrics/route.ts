import { NextResponse } from "next/server";
import { requireSuperadmin, jsonError } from "@/lib/auth";
import { databasePool, withDatabaseDeadline } from "@/db";
import {
  aggregateClaimMetrics, buildClaimMetricsQuery, parseClaimMetricsWindow,
  ClaimMetricsInputError, ClaimMetricsCapacityError, CLAIM_METRICS_QUERY_TIMEOUT_MS,
  type ClaimMetricsAggregateRow,
} from "@/lib/claimMetrics";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";
export const maxDuration = 30;
const headers = { "Cache-Control": "private, no-store" };

/** Aggregate-only; auth is checked before parameter validation or metrics reads. */
export async function GET(request: Request) {
  try {
    await withDatabaseDeadline(() => requireSuperadmin(request.signal), CLAIM_METRICS_QUERY_TIMEOUT_MS, request.signal);
    const window = parseClaimMetricsWindow(new URL(request.url).searchParams);
    const query = buildClaimMetricsQuery(window);
    // pg supports query_timeout at runtime; @types/pg only declares the pool option.
    const queryConfig = { ...query, query_timeout: CLAIM_METRICS_QUERY_TIMEOUT_MS };
    const rows = await withDatabaseDeadline(async () => (
      await databasePool.query<ClaimMetricsAggregateRow>(queryConfig)
    ).rows, CLAIM_METRICS_QUERY_TIMEOUT_MS, request.signal);
    return NextResponse.json(aggregateClaimMetrics(rows[0], window), { headers });
  } catch (error) {
    if (error instanceof ClaimMetricsInputError) {
      return NextResponse.json({ error: error.message }, { status: 400, headers });
    }
    if (error instanceof ClaimMetricsCapacityError) {
      return NextResponse.json({ error: error.message, metricsAvailable: false }, { status: 503, headers });
    }
    if (error instanceof Error && (error.message === "UNAUTHORIZED" || error.message === "FORBIDDEN")) {
      return jsonError(error);
    }
    // Do not serialize database errors, SQL, parameters or partial fake-zero stats.
    return NextResponse.json({ error: "Claim metrics temporarily unavailable", metricsAvailable: false }, {
      status: 503, headers: { ...headers, "Retry-After": "2" },
    });
  }
}

import { NextResponse } from "next/server";
import { requireSuperadmin, jsonError } from "@/lib/auth";
import { getAdminStats, StatsTimeoutError, withStatsQueryTimeout } from "@/lib/adminStats";

export const dynamic = "force-dynamic";
export const runtime = "nodejs";
export const maxDuration = 30;

/**
 * Lean live Stats for the admin console.
 * COUNT aggregates only — few SQL round-trips.
 */
export async function GET(request: Request) {
  try {
    await withStatsQueryTimeout(requireSuperadmin());
    const forceRefresh =
      new URL(request.url).searchParams.get("refresh") === "1";
    const stats = await getAdminStats({ useCache: !forceRefresh });
    return NextResponse.json(stats, {
      headers: {
        // Account activity is private; the server keeps a 60s cache unless refresh=1.
        "Cache-Control": "private, no-store",
      },
    });
  } catch (e) {
    console.error("[admin/stats]", e);
    if (e instanceof StatsTimeoutError) {
      return NextResponse.json({ error: e.message }, { status: 503 });
    }
    return jsonError(e);
  }
}

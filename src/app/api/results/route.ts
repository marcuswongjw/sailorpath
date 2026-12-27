import { NextResponse } from "next/server";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultsView } from "@/lib/publishedResults";

export async function GET(request: Request) {
  const url = new URL(request.url);
  try {
    const rows = await getCachedPublicRegattas();
    const state = publishedResultsView(rows, {
      class: url.searchParams.get("class") || undefined,
      country: url.searchParams.get("country") || undefined,
      region: url.searchParams.get("region") || undefined,
      year: url.searchParams.get("year") || undefined,
      q: url.searchParams.get("q") || undefined,
      page: url.searchParams.get("page") || undefined,
    });
    return NextResponse.json(state, {
      headers: { "Cache-Control": "public, s-maxage=60, stale-while-revalidate=300" },
    });
  } catch {
    return NextResponse.json({ error: "Results unavailable" }, { status: 503 });
  }
}

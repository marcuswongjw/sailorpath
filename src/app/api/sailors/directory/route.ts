import { NextResponse } from "next/server";
import { loadSailorDirectoryPage } from "@/lib/loadSailorDirectoryPage";

export async function GET(request: Request) {
  const url = new URL(request.url);
  try {
    const payload = await loadSailorDirectoryPage({
      q: url.searchParams.get("q") || undefined,
      query: url.searchParams.get("query") || undefined,
      fleet: url.searchParams.get("fleet") || undefined,
      club: url.searchParams.get("club") || undefined,
      nationality: url.searchParams.get("nationality") || undefined,
      page: url.searchParams.get("page") || undefined,
    });
    return NextResponse.json(payload, {
      headers: { "Cache-Control": "public, s-maxage=60, stale-while-revalidate=300" },
    });
  } catch {
    return NextResponse.json({ error: "Directory unavailable" }, { status: 503 });
  }
}

import { NextResponse } from "next/server";
import { loadSailorProfileSession } from "@/lib/sailorProfileSession";

export const dynamic = "force-dynamic";

const PRIVATE_HEADERS = {
  "Cache-Control": "private, no-store, max-age=0",
};

export async function GET(
  request: Request,
  context: { params: Promise<{ id: string }> }
) {
  const { id } = await context.params;
  const url = new URL(request.url);
  try {
    const view = await loadSailorProfileSession(id, {
      edit: url.searchParams.get("edit") || undefined,
      claim: url.searchParams.get("claim") || undefined,
      ref: url.searchParams.get("ref") || undefined,
    });
    if (!view) {
      return NextResponse.json({ error: "Not found" }, { status: 404, headers: PRIVATE_HEADERS });
    }
    return NextResponse.json({ view }, { headers: PRIVATE_HEADERS });
  } catch {
    return NextResponse.json({ error: "Unavailable" }, { status: 503, headers: PRIVATE_HEADERS });
  }
}

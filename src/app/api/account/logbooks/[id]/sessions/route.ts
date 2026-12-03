import { privateJson, privateOptions, privateRoute, readJson } from "@/lib/logbook/http";
import { createSession, listSessions } from "@/lib/logbook/service";
import { pagination, parseId } from "@/lib/logbook/validation";
export const runtime = "nodejs";
type Context = { params: Promise<{ id: string }> };
export async function GET(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id } = await context.params;
    return privateJson(await listSessions(owner, parseId(id), pagination(new URL(request.url).searchParams)));
  });
}
export async function POST(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id } = await context.params;
    const result = await createSession(owner, parseId(id), parseId(request.headers.get("idempotency-key") ?? ""), await readJson(request));
    return privateJson(result, result.replayed ? 200 : 201);
  });
}
export function OPTIONS() { return privateOptions("GET, HEAD, POST, OPTIONS"); }

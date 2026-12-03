import { privateJson, privateOptions, privateRoute, readJson } from "@/lib/logbook/http";
import { deleteSession, getSession, updateSession } from "@/lib/logbook/service";
import { deleteSessionSchema, parse, parseId, patchSessionSchema } from "@/lib/logbook/validation";
export const runtime = "nodejs";
type Context = { params: Promise<{ id: string; sessionId: string }> };
export async function GET(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id, sessionId } = await context.params;
    return privateJson(await getSession(owner, parseId(id), parseId(sessionId)));
  });
}
export async function PATCH(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id, sessionId } = await context.params;
    return privateJson(await updateSession(owner, parseId(id), parseId(sessionId), parse(patchSessionSchema, await readJson(request))));
  });
}
export async function DELETE(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id, sessionId } = await context.params;
    const body = parse(deleteSessionSchema, await readJson(request));
    return privateJson(await deleteSession(owner, parseId(id), parseId(sessionId), body.expected_revision));
  });
}
export function OPTIONS() { return privateOptions("GET, HEAD, PATCH, DELETE, OPTIONS"); }

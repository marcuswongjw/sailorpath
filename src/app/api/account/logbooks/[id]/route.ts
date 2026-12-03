import { privateJson, privateOptions, privateRoute, readJson } from "@/lib/logbook/http";
import { updateLogbook } from "@/lib/logbook/service";
import { parse, parseId, patchLogbookSchema } from "@/lib/logbook/validation";
export const runtime = "nodejs";
type Context = { params: Promise<{ id: string }> };
export async function PATCH(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id } = await context.params;
    return privateJson(await updateLogbook(owner, parseId(id), parse(patchLogbookSchema, await readJson(request))));
  });
}
export function OPTIONS() { return privateOptions("PATCH, OPTIONS"); }

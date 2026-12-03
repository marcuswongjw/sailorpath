import { privateJson, privateOptions, privateRoute } from "@/lib/logbook/http";
import { exportLogbook } from "@/lib/logbook/service";
import { parseId } from "@/lib/logbook/validation";
export const runtime = "nodejs";
type Context = { params: Promise<{ id: string }> };
export async function GET(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id } = await context.params;
    const book = parseId(id);
    return privateJson(await exportLogbook(owner, book), 200, { "Content-Disposition": `attachment; filename="sailorpath-logbook-${book}.json"` });
  });
}
export function OPTIONS() { return privateOptions("GET, HEAD, OPTIONS"); }

import { privateJson, privateOptions, privateRoute } from "@/lib/logbook/http";
import { resultOptions } from "@/lib/logbook/service";
import { parseId } from "@/lib/logbook/validation";
export const runtime = "nodejs";
type Context = { params: Promise<{ id: string }> };
export async function GET(request: Request, context: Context) {
  return privateRoute(request, async (owner) => {
    const { id } = await context.params;
    return privateJson(await resultOptions(owner, parseId(id), new URL(request.url).searchParams.get("q")?.trim() ?? ""));
  });
}
export function OPTIONS() { return privateOptions("GET, HEAD, OPTIONS"); }

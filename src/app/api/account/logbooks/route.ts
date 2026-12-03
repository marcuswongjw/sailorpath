import { privateJson, privateOptions, privateRoute, readJson } from "@/lib/logbook/http";
import { ensureLogbook, listLogbooks } from "@/lib/logbook/service";
import { createLogbookSchema, parse } from "@/lib/logbook/validation";
export const runtime = "nodejs";
export async function GET(request: Request) {
  return privateRoute(request, async (owner) => privateJson(await listLogbooks(owner)));
}
export async function POST(request: Request) {
  return privateRoute(request, async (owner) => {
    const body = parse(createLogbookSchema, await readJson(request));
    return privateJson(await ensureLogbook(owner, body.title));
  });
}
export function OPTIONS() { return privateOptions("GET, HEAD, POST, OPTIONS"); }

import { getAuthContext } from "@/lib/auth";
import { LogbookError } from "./validation";

export const PRIVATE_HEADERS = { "Cache-Control": "private, no-store", "Vary": "Cookie", "X-Content-Type-Options": "nosniff" };
export function privateJson(body: unknown, status = 200, headers?: HeadersInit): Response {
  const merged = new Headers(headers);
  for (const [key, value] of Object.entries(PRIVATE_HEADERS)) merged.set(key, value);
  return Response.json(body, { status, headers: merged });
}
/** Cookie auth has no trusted non-browser exemption: every mutation needs Origin. */
export function assertSameOrigin(request: Request) {
  const origin = request.headers.get("origin");
  const site = request.headers.get("sec-fetch-site");
  if (!origin || origin !== new URL(request.url).origin || (site && site !== "same-origin" && site !== "none")) {
    throw new LogbookError(403, "CSRF", "Use this site's signed-in form to make changes.");
  }
}
export async function readJson(request: Request): Promise<unknown> {
  if (request.headers.get("content-type")?.split(";")[0].trim().toLowerCase() !== "application/json") {
    throw new LogbookError(415, "CONTENT_TYPE", "Send an application/json request.");
  }
  const maximum = 64 * 1024;
  const length = request.headers.get("content-length");
  if (length && (!/^\d+$/.test(length) || Number(length) > maximum)) throw new LogbookError(413, "BODY_LIMIT", "Request is too large.");
  if (!request.body) throw new LogbookError(400, "JSON", "Send a JSON object.");
  const reader = request.body.getReader();
  const decoder = new TextDecoder("utf-8", { fatal: true });
  let size = 0;
  let text = "";
  try {
    while (true) {
      const chunk = await reader.read();
      if (chunk.done) break;
      size += chunk.value.byteLength;
      if (size > maximum) { await reader.cancel(); throw new LogbookError(413, "BODY_LIMIT", "Request is too large."); }
      text += decoder.decode(chunk.value, { stream: true });
    }
    text += decoder.decode();
    return JSON.parse(text) as unknown;
  } catch (error) {
    if (error instanceof LogbookError) throw error;
    throw new LogbookError(400, "JSON", "Send valid JSON.");
  } finally { reader.releaseLock(); }
}
export async function privateRoute(request: Request, operation: (userId: string) => Promise<Response>): Promise<Response> {
  try {
    const auth = await getAuthContext();
    if (!auth) throw new LogbookError(401, "UNAUTHORIZED", "Sign in required.");
    // This is a stale-tab precondition, never a source of ownership authority.
    const expectedAccount = request.headers.get("x-logbook-account");
    if (expectedAccount !== null && expectedAccount !== auth.userId) {
      throw new LogbookError(409, "ACCOUNT_CHANGED", "Your signed-in account changed. Reload your logbook before saving.");
    }
    if (!["GET", "HEAD", "OPTIONS"].includes(request.method)) assertSameOrigin(request);
    return await operation(auth.userId);
  } catch (error) {
    if (error instanceof LogbookError) return privateJson({ error: error.message, code: error.code, ...(error.fields ? { fields: error.fields } : {}) }, error.status);
    // Do not pass pg errors to jsonError, console, analytics, or error tracing:
    // constraint errors can contain complete private row bodies.
    return privateJson({ error: "Private logbook temporarily unavailable. Please retry.", code: "UNAVAILABLE" }, 503);
  }
}
export function privateOptions(methods: string): Response {
  return new Response(null, { status: 204, headers: { ...PRIVATE_HEADERS, Allow: methods } });
}

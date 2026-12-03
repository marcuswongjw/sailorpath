import { getAuthContext } from "@/lib/auth";
import { LogbookError } from "./validation";

export const PRIVATE_HEADERS = { "Cache-Control": "private, no-store", "Vary": "Cookie", "X-Content-Type-Options": "nosniff" };
/** Total upload/read budget, not an idle timeout reset by each incoming chunk. */
export const JSON_BODY_TIMEOUT_MS = 5_000;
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
function requestAborted(): LogbookError {
  return new LogbookError(408, "REQUEST_ABORTED", "Request was cancelled.");
}
function assertNotAborted(request: Request) {
  if (request.signal.aborted) throw requestAborted();
}
export async function readJson(request: Request): Promise<unknown> {
  assertNotAborted(request);
  if (request.headers.get("content-type")?.split(";")[0].trim().toLowerCase() !== "application/json") {
    throw new LogbookError(415, "CONTENT_TYPE", "Send an application/json request.");
  }
  const maximum = 64 * 1024;
  const length = request.headers.get("content-length");
  if (length && (!/^\d+$/.test(length) || Number(length) > maximum)) throw new LogbookError(413, "BODY_LIMIT", "Request is too large.");
  if (!request.body) throw new LogbookError(400, "JSON", "Send a JSON object.");
  const reader = request.body.getReader();
  const decoder = new TextDecoder("utf-8", { fatal: true });
  const deadline = Date.now() + JSON_BODY_TIMEOUT_MS;
  const timeoutError = () => new LogbookError(408, "BODY_TIMEOUT", "Request body timed out.");
  let interrupted: LogbookError | undefined;
  let rejectInterrupted!: (error: LogbookError) => void;
  const interruption = new Promise<never>((_resolve, reject) => { rejectInterrupted = reject; });
  const interrupt = (error: LogbookError) => {
    if (interrupted) return;
    interrupted = error;
    rejectInterrupted(error);
  };
  const onAbort = () => interrupt(requestAborted());
  const timer = setTimeout(() => interrupt(timeoutError()), JSON_BODY_TIMEOUT_MS);
  request.signal.addEventListener("abort", onAbort, { once: true });
  const checkReadBudget = () => {
    if (interrupted) throw interrupted;
    assertNotAborted(request);
    // A continuously ready stream must not starve the timer by filling microtasks.
    if (Date.now() >= deadline) throw timeoutError();
  };
  let size = 0;
  let text = "";
  let complete = false;
  try {
    while (true) {
      checkReadBudget();
      const chunk = await Promise.race([reader.read(), interruption]);
      checkReadBudget();
      if (chunk.done) break;
      size += chunk.value.byteLength;
      if (size > maximum) throw new LogbookError(413, "BODY_LIMIT", "Request is too large.");
      text += decoder.decode(chunk.value, { stream: true });
    }
    text += decoder.decode();
    const value = JSON.parse(text) as unknown;
    complete = true;
    return value;
  } catch (error) {
    if (error instanceof LogbookError) throw error;
    throw new LogbookError(400, "JSON", "Send valid JSON.");
  } finally {
    clearTimeout(timer);
    request.signal.removeEventListener("abort", onAbort);
    if (!complete) {
      // Adapter cleanup may never settle (or reject); do not delay the response.
      try { void reader.cancel().catch(() => {}); } catch { /* best-effort cleanup */ }
    }
    reader.releaseLock();
  }
}
export async function privateRoute(request: Request, operation: (userId: string) => Promise<Response>): Promise<Response> {
  try {
    assertNotAborted(request);
    const auth = await getAuthContext(request.signal);
    assertNotAborted(request);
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

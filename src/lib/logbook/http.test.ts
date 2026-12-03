import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ auth: vi.fn(), service: vi.fn() }));
vi.mock("@/lib/auth", () => ({ getAuthContext: mocks.auth }));
vi.mock("@/lib/logbook/service", () => Object.fromEntries([
  "ensureLogbook", "listLogbooks", "updateLogbook", "exportLogbook", "resultOptions",
  "createSession", "listSessions", "deleteSession", "getSession", "updateSession",
].map((name) => [name, mocks.service])));
import { JSON_BODY_TIMEOUT_MS, privateJson, readJson } from "./http";
import * as root from "@/app/api/account/logbooks/route";
import * as book from "@/app/api/account/logbooks/[id]/route";
import * as download from "@/app/api/account/logbooks/[id]/export/route";
import * as options from "@/app/api/account/logbooks/[id]/result-options/route";
import * as sessions from "@/app/api/account/logbooks/[id]/sessions/route";
import * as session from "@/app/api/account/logbooks/[id]/sessions/[sessionId]/route";

const owner = "00000000-0000-4000-8000-000000000001";
const id = "00000000-0000-4000-8000-000000000002";
const url = "https://sailorpath.test/api/account/logbooks";
const encoder = new TextEncoder();
const context = () => ({ params: Promise.resolve({ id, sessionId: id }) });
const operations = [
  ["root GET", "GET", (r: Request) => root.GET(r)],
  ["root POST", "POST", (r: Request) => root.POST(r)],
  ["book PATCH", "PATCH", (r: Request) => book.PATCH(r, context())],
  ["export GET", "GET", (r: Request) => download.GET(r, context())],
  ["options GET", "GET", (r: Request) => options.GET(r, context())],
  ["sessions GET", "GET", (r: Request) => sessions.GET(r, context())],
  ["sessions POST", "POST", (r: Request) => sessions.POST(r, context())],
  ["session GET", "GET", (r: Request) => session.GET(r, context())],
  ["session PATCH", "PATCH", (r: Request) => session.PATCH(r, context())],
  ["session DELETE", "DELETE", (r: Request) => session.DELETE(r, context())],
] as const;
const mutations = operations.filter(([, method]) => method !== "GET");
function request(method: string, extra: Record<string, string> = {}, body: BodyInit = "{}", signal?: AbortSignal) {
  return new Request(url, {
    method,
    headers: { Origin: "https://sailorpath.test", "Content-Type": "application/json", "Idempotency-Key": id, ...extra },
    ...(method !== "GET" ? { body, duplex: "half" } : {}),
    signal,
  } as RequestInit);
}
function expectPrivate(response: Response) {
  expect(response.headers.get("cache-control")).toBe("private, no-store");
  expect(response.headers.get("vary")).toBe("Cookie");
  expect(response.headers.get("x-content-type-options")).toBe("nosniff");
  expect(response.headers.get("access-control-allow-origin")).toBeNull();
  expect(response.headers.get("access-control-allow-credentials")).toBeNull();
}
function partialBody(cancel = vi.fn<() => Promise<void> | void>()) {
  let controller!: ReadableStreamDefaultController<Uint8Array>;
  const body = new ReadableStream<Uint8Array>({
    start(value) { controller = value; controller.enqueue(encoder.encode("{")); },
    cancel,
  });
  return { body, cancel, controller };
}
beforeEach(() => {
  mocks.auth.mockReset().mockResolvedValue({ userId: owner, email: null, role: "sailor" });
  mocks.service.mockReset().mockResolvedValue({ ok: true });
});
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); });

describe("real private logbook route stream bounds", () => {
  it.each(mutations)("%s stops a never-closing upload at the total deadline before mutation", async (_name, method, handler) => {
    vi.useFakeTimers();
    const { body, cancel } = partialBody();
    const req = request(method, {}, body);
    let response: Response | undefined;
    const pending = handler(req).then((value) => { response = value; });
    await vi.advanceTimersByTimeAsync(JSON_BODY_TIMEOUT_MS - 1);
    expect(response).toBeUndefined();
    expect(mocks.service).not.toHaveBeenCalled();
    await vi.advanceTimersByTimeAsync(1);
    expect(response).toBeDefined();
    await pending;
    expect(response!.status).toBe(408);
    expectPrivate(response!);
    expect(await response!.json()).toEqual({ code: "BODY_TIMEOUT", error: "Request body timed out." });
    expect(cancel).toHaveBeenCalledTimes(1);
    expect(body.locked).toBe(false);
    expect(mocks.auth).toHaveBeenCalledWith(req.signal);
    expect(mocks.service).not.toHaveBeenCalled();
    expect(vi.getTimerCount()).toBe(0);
  });

  it.each(mutations)("%s interrupts a pending read on request abort before mutation", async (_name, method, handler) => {
    vi.useFakeTimers();
    const { body, cancel } = partialBody();
    const abort = new AbortController();
    const req = request(method, {}, body, abort.signal);
    let response: Response | undefined;
    const pending = handler(req).then((value) => { response = value; });
    await vi.advanceTimersByTimeAsync(0);
    abort.abort(new Error("private-abort-reason"));
    await vi.advanceTimersByTimeAsync(0);
    expect(response).toBeDefined();
    await pending;
    expect(response!.status).toBe(408);
    expectPrivate(response!);
    expect(await response!.json()).toEqual({ code: "REQUEST_ABORTED", error: "Request was cancelled." });
    expect(cancel).toHaveBeenCalledTimes(1);
    expect(body.locked).toBe(false);
    expect(mocks.service).not.toHaveBeenCalled();
    expect(vi.getTimerCount()).toBe(0);
  });

  it("does not reset its deadline when slow chunks continue arriving", async () => {
    vi.useFakeTimers();
    const { body, controller, cancel } = partialBody();
    let response: Response | undefined;
    const pending = root.POST(request("POST", {}, body)).then((value) => { response = value; });
    for (let elapsed = 1_000; elapsed < JSON_BODY_TIMEOUT_MS; elapsed += 1_000) {
      await vi.advanceTimersByTimeAsync(1_000);
      controller.enqueue(encoder.encode(" "));
      await vi.advanceTimersByTimeAsync(0);
      expect(response).toBeUndefined();
    }
    await vi.advanceTimersByTimeAsync(1_000);
    expect(response?.status).toBe(408);
    await pending;
    expect(cancel).toHaveBeenCalledTimes(1);
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it.each(["timeout", "abort", "oversize"] as const)("does not await a stalled adapter cancellation after %s", async (failure) => {
    vi.useFakeTimers();
    const cancel = vi.fn(() => new Promise<void>(() => {}));
    const { body, controller } = partialBody(cancel);
    const abort = new AbortController();
    let response: Response | undefined;
    const pending = root.POST(request("POST", {}, body, abort.signal)).then((value) => { response = value; });
    await vi.advanceTimersByTimeAsync(0);
    if (failure === "timeout") await vi.advanceTimersByTimeAsync(JSON_BODY_TIMEOUT_MS);
    if (failure === "abort") { abort.abort(); await vi.advanceTimersByTimeAsync(0); }
    if (failure === "oversize") { controller.enqueue(new Uint8Array(65_536)); await vi.advanceTimersByTimeAsync(0); }
    expect(response).toBeDefined();
    await pending;
    expect(response!.status).toBe(failure === "oversize" ? 413 : 408);
    expectPrivate(response!);
    expect(cancel).toHaveBeenCalledTimes(1);
    expect(body.locked).toBe(false);
    expect(mocks.service).not.toHaveBeenCalled();
    expect(vi.getTimerCount()).toBe(0);
  });

  it("suppresses rejected cancellation diagnostics", async () => {
    vi.useFakeTimers();
    const log = vi.spyOn(console, "error").mockImplementation(() => {});
    const { body } = partialBody(vi.fn(() => Promise.reject(new Error("private-upload-content"))));
    const pending = root.POST(request("POST", {}, body));
    await vi.advanceTimersByTimeAsync(JSON_BODY_TIMEOUT_MS);
    const response = await pending;
    expect(response.status).toBe(408);
    expect(await response.text()).not.toContain("private-upload-content");
    expect(log).not.toHaveBeenCalled();
  });

  it("passes request cancellation to auth and never starts mutation after auth rejects", async () => {
    vi.useFakeTimers();
    mocks.auth.mockImplementation((signal: AbortSignal) => new Promise((_resolve, reject) => {
      signal.addEventListener("abort", () => reject(new Error("private-auth-cancellation")), { once: true });
    }));
    const abort = new AbortController();
    const req = request("POST", {}, "{}", abort.signal);
    const pending = root.POST(req);
    expect(mocks.auth).toHaveBeenCalledWith(req.signal);
    abort.abort();
    const response = await pending;
    expect(response.status).toBe(503);
    expectPrivate(response);
    expect(await response.json()).toEqual({ error: "Private logbook temporarily unavailable. Please retry.", code: "UNAVAILABLE" });
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it("rejects an already-aborted request before auth or mutation", async () => {
    const abort = new AbortController();
    abort.abort(new Error("private-reason"));
    const response = await root.POST(request("POST", {}, "{}", abort.signal));
    expect(response.status).toBe(408);
    expectPrivate(response);
    expect((await response.json()).code).toBe("REQUEST_ABORTED");
    expect(mocks.auth).not.toHaveBeenCalled();
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it("checks cancellation again after auth resolves", async () => {
    const abort = new AbortController();
    mocks.auth.mockImplementation(async () => { abort.abort(); return { userId: owner }; });
    const response = await root.POST(request("POST", {}, "{}", abort.signal));
    expect(response.status).toBe(408);
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it("valid streamed JSON reaches the consumer once with normalized validated input", async () => {
    vi.useFakeTimers();
    const bytes = encoder.encode('{"title":"  A sail ☀  "}');
    const body = new ReadableStream<Uint8Array>({
      start(controller) {
        for (const byte of bytes) controller.enqueue(new Uint8Array([byte]));
        controller.close();
      },
    });
    const response = await root.POST(request("POST", {}, body));
    expect(response.status).toBe(200);
    expectPrivate(response);
    expect(mocks.service).toHaveBeenCalledExactlyOnceWith(owner, "A sail ☀");
    expect(vi.getTimerCount()).toBe(0);
    expect(body.locked).toBe(false);
  });

  it("does not retry an uncertain mutation failure or expose private service data", async () => {
    const log = vi.spyOn(console, "error").mockImplementation(() => {});
    mocks.service.mockRejectedValue(new Error("private-diary-value"));
    const response = await root.POST(request("POST"));
    expect(response.status).toBe(503);
    expectPrivate(response);
    expect(await response.text()).not.toContain("private-diary-value");
    expect(mocks.service).toHaveBeenCalledTimes(1);
    expect(log).not.toHaveBeenCalled();
  });
});

describe("JSON byte, encoding, and cleanup boundaries", () => {
  it("accepts exactly 65536 bytes and rejects 65537 bytes without Content-Length", async () => {
    const make = (count: number) => request("POST", {}, `"${"x".repeat(count - 2)}"`);
    await expect(readJson(make(65_536))).resolves.toHaveLength(65_534);
    await expect(readJson(make(65_537))).rejects.toMatchObject({ status: 413, code: "BODY_LIMIT" });
  });

  it("measures actual UTF-8 bytes rather than decoded character count or declared length", async () => {
    await expect(readJson(request("POST", { "Content-Length": "1" }, `"${"é".repeat(32_768)}"`))).rejects.toMatchObject({ status: 413, code: "BODY_LIMIT" });
  });

  it.each(["-1", "NaN", "65537"])("rejects malformed or excessive declared length %s before reading", async (length) => {
    const req = request("POST", { "Content-Length": length });
    await expect(readJson(req)).rejects.toMatchObject({ status: 413, code: "BODY_LIMIT" });
    expect(req.body!.locked).toBe(false);
  });

  it("requires JSON content type and accepts normalized media type parameters", async () => {
    await expect(readJson(request("POST", { "Content-Type": "text/plain" }))).rejects.toMatchObject({ status: 415, code: "CONTENT_TYPE" });
    await expect(readJson(request("POST", { "Content-Type": "Application/JSON; charset=utf-8" }))).resolves.toEqual({});
  });

  it("returns sanitized invalid UTF-8 through the actual mutation route", async () => {
    const response = await root.POST(request("POST", {}, new Uint8Array([0xff])));
    expect(response.status).toBe(400);
    expectPrivate(response);
    expect(await response.json()).toEqual({ code: "JSON", error: "Send valid JSON." });
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it("sanitizes body stream failures without reflecting or logging their contents", async () => {
    const log = vi.spyOn(console, "error").mockImplementation(() => {});
    const body = new ReadableStream<Uint8Array>({ start(controller) { controller.error(new Error("private-stream-data")); } });
    const response = await root.POST(request("POST", {}, body));
    expect(response.status).toBe(400);
    expectPrivate(response);
    expect(await response.json()).toEqual({ code: "JSON", error: "Send valid JSON." });
    expect(log).not.toHaveBeenCalled();
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it.each(["{}", "{", '"é"'])("removes abort listeners, timers, and the stream lock for %j", async (input) => {
    vi.useFakeTimers();
    const req = request("POST", {}, input);
    const added = vi.spyOn(req.signal, "addEventListener");
    const removed = vi.spyOn(req.signal, "removeEventListener");
    await readJson(req).catch(() => {});
    expect(added).toHaveBeenCalledWith("abort", expect.any(Function), { once: true });
    expect(removed).toHaveBeenCalledWith("abort", added.mock.calls[0][1]);
    expect(vi.getTimerCount()).toBe(0);
    expect(req.body!.locked).toBe(false);
  });
});

describe("maintained route auth, account, CSRF, and privacy guard matrix", () => {
  it.each(operations)("%s denies missing auth before calling service", async (_name, method, handler) => {
    mocks.auth.mockResolvedValue(null);
    const req = request(method);
    const response = await handler(req);
    expect(response.status).toBe(401);
    expectPrivate(response);
    expect(mocks.auth).toHaveBeenCalledWith(req.signal);
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it.each(operations)("%s rejects stale-account preconditions without changing ownership", async (_name, method, handler) => {
    const response = await handler(request(method, { "X-Logbook-Account": id }));
    expect(response.status).toBe(409);
    expectPrivate(response);
    expect((await response.json()).code).toBe("ACCOUNT_CHANGED");
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it.each(mutations)("%s denies sibling-origin mutations", async (_name, method, handler) => {
    const response = await handler(request(method, { Origin: "https://admin.sailorpath.test", "Sec-Fetch-Site": "same-site" }));
    expect(response.status).toBe(403);
    expectPrivate(response);
    expect(mocks.service).not.toHaveBeenCalled();
  });

  it.each([root, book, download, options, sessions, session])("OPTIONS returns method metadata without auth or credentialed CORS", (route) => {
    const response = route.OPTIONS();
    expect(response.status).toBe(204);
    expectPrivate(response);
    expect(response.body).toBeNull();
    expect(mocks.auth).not.toHaveBeenCalled();
  });

  it("overrides caller headers that would expose private JSON to a shared cache", () => {
    const response = privateJson({ ok: true }, 200, { "Cache-Control": "public", Vary: "Origin", "X-Content-Type-Options": "unsafe" });
    expectPrivate(response);
  });
});

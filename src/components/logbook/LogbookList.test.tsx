/** @vitest-environment jsdom */
import "@testing-library/jest-dom/vitest";
import { act, cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Logbook, SailingSession } from "@/lib/logbook/types";
import { LogbookList } from "./LogbookList";

const book: Logbook = { id: "book", title: "My logbook", connected_sailor_id: null, created_at: "", updated_at: "" };
const staleId = "00000000-0000-4000-8000-000000000123";
const saved: SailingSession = { id: "saved", logbook_id: book.id, status: "saved", revision: 1, session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "training", what_happened: "Private sailing reflection", focus_tags: [], result_links: [], personal_result: null, created_at: "", updated_at: "" };
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status });
function deferred<T>() {
  let resolve!: (value: T) => void;
  let reject!: (reason: unknown) => void;
  const promise = new Promise<T>((done, fail) => { resolve = done; reject = fail; });
  return { promise, resolve, reject };
}
function mockBook(handler: (url: string, init: RequestInit) => Promise<Response>) {
  const fetchMock = vi.fn((url: string, init: RequestInit) => {
    if (url === "/api/account") return Promise.resolve(json({ user: { id: "account" } }));
    if (url === "/api/account/logbooks") return Promise.resolve(json({ logbooks: [book] }));
    return handler(url, init);
  });
  vi.stubGlobal("fetch", fetchMock);
  return fetchMock;
}
function downloadSpies() {
  const createObjectURL = vi.fn(() => "blob:private-export");
  const revokeObjectURL = vi.fn();
  vi.stubGlobal("URL", class extends URL {
    static createObjectURL = createObjectURL;
    static revokeObjectURL = revokeObjectURL;
  });
  const click = vi.spyOn(HTMLAnchorElement.prototype, "click").mockImplementation(() => {});
  const blob = vi.spyOn(globalThis, "Blob");
  return { createObjectURL, revokeObjectURL, click, blob };
}
afterEach(() => { cleanup(); vi.useRealTimers(); vi.restoreAllMocks(); vi.unstubAllGlobals(); });

describe("list feedback is independent of successful list loading", () => {
  it.each([404, 503])("keeps a valid empty book, summary, first-sail CTA and export when optional feedback returns %i", async (status) => {
    mockBook(async (url) => url.endsWith(`/sessions/${staleId}`)
      ? json({ error: "Saved entry unavailable" }, status)
      : json({ sessions: [], has_more: false }));
    render(<main id="main-content"><LogbookList savedId={staleId} /></main>);
    expect(await screen.findByRole("link", { name: "Log your first sail" })).toBeInTheDocument();
    await act(async () => { await Promise.resolve(); });
    expect(screen.getByRole("region", { name: "Logbook summary" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Export private logbook (JSON)" })).toBeEnabled();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.queryByText("Entry saved — Saved to your private logbook")).not.toBeInTheDocument();
    expect(screen.getAllByRole("main")).toHaveLength(1);
  });
  it("shows loaded entries and does not wait for optional saved-entry feedback", async () => {
    const feedback = deferred<Response>();
    mockBook(async (url) => {
      if (url.endsWith(`/sessions/${staleId}`)) return feedback.promise;
      return json({ sessions: url.includes("status=saved") ? [saved] : [], has_more: false });
    });
    render(<LogbookList savedId={staleId} />);
    expect(await screen.findByText(saved.what_happened!)).toBeInTheDocument();
    expect(screen.getByRole("region", { name: "Logbook summary" })).toBeInTheDocument();
    expect(screen.queryByText("Loading your sessions and drafts…")).not.toBeInTheDocument();
    await act(async () => { feedback.resolve(json({ error: "Missing" }, 404)); await feedback.promise; });
    expect(screen.getByText(saved.what_happened!)).toBeInTheDocument();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });
  it("retries genuine list failures independently of a stale saved target", async () => {
    let failLists = true;
    mockBook(async (url) => {
      if (url.endsWith(`/sessions/${staleId}`)) return json({ error: "Missing" }, 404);
      return failLists ? json({ error: "Unavailable" }, 503) : json({ sessions: [], has_more: false });
    });
    render(<LogbookList savedId={staleId} />);
    expect(await screen.findByRole("alert")).toHaveTextContent("This is not an empty logbook");
    expect(screen.queryByRole("link", { name: "Log your first sail" })).not.toBeInTheDocument();
    failLists = false;
    fireEvent.click(screen.getByRole("button", { name: "Retry loading" }));
    expect(await screen.findByRole("link", { name: "Log your first sail" })).toBeInTheDocument();
    await act(async () => { await Promise.resolve(); });
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });
});

describe("private export stays within its original account lifecycle", () => {
  it("downloads normal owner export JSON and revokes its object URL", async () => {
    const body = { format: "sailorpath.private-logbook.v1", sessions: [saved] };
    const fetchMock = mockBook(async (url) => url.endsWith("/export") ? json(body) : json({ sessions: [], has_more: false }));
    const { createObjectURL, revokeObjectURL, click, blob } = downloadSpies();
    render(<LogbookList />);
    const exportButton = await screen.findByRole("button", { name: "Export private logbook (JSON)" });
    vi.useFakeTimers();
    await act(async () => { fireEvent.click(exportButton); });
    expect(createObjectURL).toHaveBeenCalledTimes(1);
    expect(blob).toHaveBeenCalledWith([JSON.stringify(body, null, 2)], { type: "application/json" });
    expect(click).toHaveBeenCalledTimes(1);
    expect(click.mock.instances[0]).toMatchObject({ download: "sailorpath-private-logbook.json", href: "blob:private-export" });
    const request = fetchMock.mock.calls.find(([url]) => url.endsWith("/export"))!;
    expect(request[1].headers).toMatchObject({ "X-Logbook-Account": "account" });
    expect(request[1].signal?.aborted).toBe(false);
    expect(exportButton).toBeEnabled();
    act(() => { vi.advanceTimersByTime(1000); });
    expect(revokeObjectURL).toHaveBeenCalledWith("blob:private-export");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });
  it.each(["logout", "unmount"] as const)("aborts export and prevents Blob/URL/download after %s even when fetch ignores cancellation", async (teardown) => {
    const pending = deferred<Response>();
    const fetchMock = mockBook(async (url) => url.endsWith("/export") ? pending.promise : json({ sessions: [], has_more: false }));
    const { createObjectURL, click, blob } = downloadSpies();
    const view = render(<LogbookList />);
    fireEvent.click(await screen.findByRole("button", { name: "Export private logbook (JSON)" }));
    await waitFor(() => expect(fetchMock.mock.calls.some(([url]) => url.endsWith("/export"))).toBe(true));
    const signal = fetchMock.mock.calls.find(([url]) => url.endsWith("/export"))![1].signal!;
    expect(signal.aborted).toBe(false);
    act(() => { if (teardown === "logout") window.dispatchEvent(new Event("sailorpath:logbook-logout")); else view.unmount(); });
    expect(signal.aborted).toBe(true);
    if (teardown === "logout") expect(screen.getByRole("link", { name: "Sign in to your logbook" })).toBeInTheDocument();
    // Resolve the already-authorized request despite its aborted signal: the
    // immediate pre-download epoch check must still suppress all file effects.
    await act(async () => { pending.resolve(json({ sessions: [{ what_happened: "ACCOUNT_A_PRIVATE_SENTINEL" }] })); await pending.promise; });
    expect(blob).not.toHaveBeenCalled();
    expect(createObjectURL).not.toHaveBeenCalled();
    expect(click).not.toHaveBeenCalled();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });
  it("prevents a download when logout occurs after HTTP success but before JSON parsing completes", async () => {
    const parsedBody = deferred<unknown>();
    const response = json({});
    const parse = vi.spyOn(response, "json").mockReturnValue(parsedBody.promise);
    mockBook(async (url) => url.endsWith("/export") ? response : json({ sessions: [], has_more: false }));
    const { createObjectURL, click, blob } = downloadSpies();
    render(<LogbookList />);
    fireEvent.click(await screen.findByRole("button", { name: "Export private logbook (JSON)" }));
    await waitFor(() => expect(parse).toHaveBeenCalled());
    act(() => { window.dispatchEvent(new Event("sailorpath:logbook-logout")); });
    await act(async () => { parsedBody.resolve({ sessions: [saved] }); await parsedBody.promise; });
    expect(screen.getByRole("link", { name: "Sign in to your logbook" })).toBeInTheDocument();
    expect(blob).not.toHaveBeenCalled();
    expect(createObjectURL).not.toHaveBeenCalled();
    expect(click).not.toHaveBeenCalled();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });
  it.each(["logout", "unmount"] as const)("suppresses late export errors after %s", async (teardown) => {
    const pending = deferred<Response>();
    mockBook(async (url) => url.endsWith("/export") ? pending.promise : json({ sessions: [], has_more: false }));
    const { createObjectURL, click } = downloadSpies();
    const view = render(<LogbookList />);
    fireEvent.click(await screen.findByRole("button", { name: "Export private logbook (JSON)" }));
    act(() => { if (teardown === "logout") window.dispatchEvent(new Event("sailorpath:logbook-logout")); else view.unmount(); });
    await act(async () => { pending.reject(new Error("Delayed connection failure")); await pending.promise.catch(() => {}); });
    if (teardown === "logout") expect(screen.getByRole("link", { name: "Sign in to your logbook" })).toBeInTheDocument();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(createObjectURL).not.toHaveBeenCalled();
    expect(click).not.toHaveBeenCalled();
  });
  it("shows export failure without hiding successful empty lists or their retryable export button", async () => {
    mockBook(async (url) => url.endsWith("/export") ? json({ error: "Unavailable" }, 503) : json({ sessions: [], has_more: false }));
    render(<LogbookList />);
    fireEvent.click(await screen.findByRole("button", { name: "Export private logbook (JSON)" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Your private export could not be downloaded");
    expect(screen.getByRole("link", { name: "Log your first sail" })).toBeInTheDocument();
    expect(screen.getByRole("region", { name: "Logbook summary" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Export private logbook (JSON)" })).toBeEnabled();
    expect(screen.queryByRole("button", { name: "Retry loading" })).not.toBeInTheDocument();
  });
});

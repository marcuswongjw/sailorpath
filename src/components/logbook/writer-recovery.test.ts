/** @vitest-environment jsdom */
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Logbook, SailingSession, SessionInput } from "@/lib/logbook/types";
import { privateRequest, SessionWriter, type QueueRecovery } from "./client";

const book: Logbook = { id: "book", title: "My logbook", connected_sailor_id: null, created_at: "", updated_at: "" };
const draft: SessionInput = { status: "draft", session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "training", what_happened: "Mine" };
const resource = (input: SessionInput = draft, revision = 1): SailingSession => ({ ...input, id: "session", logbook_id: "book", revision, focus_tags: input.focus_tags ?? [], result_links: [], personal_result: null, created_at: "", updated_at: "" });
const response = (session: SailingSession) => new Response(JSON.stringify({ session }), { status: 200 });
function deferred<T>() { let resolve!: (value: T) => void; const promise = new Promise<T>((done) => { resolve = done; }); return { promise, resolve }; }
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); vi.unstubAllGlobals(); });

describe("durable writer conflict and discard recovery", () => {
  it("keeps a replayed-create conflict latched in every published snapshot and after JSON restore", async () => {
    const theirs = resource({ ...draft, what_happened: "Theirs" }, 2);
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("lost create acknowledgement")).mockResolvedValueOnce(response(theirs));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    const snapshots: QueueRecovery[] = [];
    writer.subscribeRecovery((snapshot) => snapshots.push(snapshot));
    await expect(writer.write(draft)).rejects.toMatchObject({ status: 0 });
    await expect(writer.write(draft)).rejects.toMatchObject({ status: 409 });
    const published = snapshots.filter((value) => value.session?.revision === 2);
    expect(published.length).toBeGreaterThan(0);
    expect(published.every((value) => value.conflict === true)).toBe(true);
    const stored = JSON.parse(JSON.stringify(writer.snapshot())) as QueueRecovery;
    const restored = new SessionWriter(async () => book, null, stored, book);
    await expect(restored.write(draft)).rejects.toMatchObject({ status: 409 });
    await expect(restored.settleForDiscard()).rejects.toMatchObject({ status: 409 });
    expect(restored.hasPendingChanges).toBe(true);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls.every(([, init]) => init.method === "POST")).toBe(true);
  });

  it("fails closed on an ambiguous legacy create snapshot without a conflict marker", async () => {
    const recovery: QueueRecovery = { createKey: "legacy", original: draft, session: resource({ ...draft, what_happened: "Theirs" }, 2), uncertainPatch: null };
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    const restored = new SessionWriter(async () => book, null, recovery, book);
    await expect(restored.write(draft)).rejects.toMatchObject({ status: 409 });
    expect(fetchMock).not.toHaveBeenCalled();
    expect(recovery.conflict).toBeUndefined(); // The caller's recovery object is not mutated.
  });

  it("waits for an in-flight create before returning the draft revision for discard, without a corrective PATCH", async () => {
    const pending = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise); vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    const save = writer.write(draft);
    await vi.waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const discard = writer.settleForDiscard();
    expect(writer.hasPendingChanges).toBe(true);
    pending.resolve(response(resource()));
    await save;
    await expect(discard).resolves.toMatchObject({ revision: 1, what_happened: "Mine" });
    expect(writer.hasPendingChanges).toBe(false);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it("settles a lost create using only the immutable original body and idempotency key", async () => {
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("lost response")).mockResolvedValueOnce(response(resource()));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    await expect(writer.write(draft)).rejects.toMatchObject({ status: 0 });
    expect(writer.hasPendingChanges).toBe(true);
    await expect(writer.settleForDiscard()).resolves.toMatchObject({ revision: 1 });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["POST", "POST"]);
    expect(fetchMock.mock.calls[1][1].body).toBe(fetchMock.mock.calls[0][1].body);
    expect(fetchMock.mock.calls[1][1].headers).toEqual(fetchMock.mock.calls[0][1].headers);
  });

  it("does not create or retry when discarding a definitively rejected create", async () => {
    const fetchMock = vi.fn().mockResolvedValueOnce(new Response(JSON.stringify({ error: "Invalid" }), { status: 422 }));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    await expect(writer.write(draft)).rejects.toMatchObject({ status: 422 });
    await expect(writer.settleForDiscard()).resolves.toBeNull();
    expect(writer.hasPendingChanges).toBe(false);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it("reads an uncertain PATCH acknowledgement before discard without replaying it", async () => {
    const initial = resource();
    const changed = { ...draft, what_happened: "Committed B" };
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("lost PATCH acknowledgement"))
      .mockRejectedValueOnce(new Error("read offline")).mockResolvedValueOnce(response(resource(changed, 2)));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, initial);
    await expect(writer.write(changed)).rejects.toMatchObject({ status: 0 });
    await expect(writer.settleForDiscard()).resolves.toMatchObject({ revision: 2, what_happened: "Committed B" });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["PATCH", undefined, undefined]);
    expect(writer.snapshot().uncertainPatch).toBeNull();
  });

  it("retains the old CAS token and uncertainty when a discard read cannot prove a PATCH committed", async () => {
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("offline"))
      .mockResolvedValueOnce(response(resource())).mockResolvedValueOnce(response(resource()));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, resource());
    await expect(writer.write({ ...draft, what_happened: "Pending B" })).rejects.toMatchObject({ status: 0 });
    await expect(writer.settleForDiscard()).resolves.toMatchObject({ revision: 1 });
    expect(writer.snapshot().uncertainPatch).toMatchObject({ revision: 1, input: { what_happened: "Pending B" } });
    expect(writer.hasPendingChanges).toBe(true);
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["PATCH", undefined, undefined]);
  });

  it("does not adopt a newer mismatching revision during discard reconciliation", async () => {
    const theirs = resource({ ...draft, what_happened: "Another device" }, 2);
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("offline"))
      .mockRejectedValueOnce(new Error("read offline")).mockResolvedValueOnce(response(theirs));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, resource());
    await expect(writer.write({ ...draft, what_happened: "Pending B" })).rejects.toMatchObject({ status: 0 });
    await expect(writer.settleForDiscard()).rejects.toMatchObject({ status: 409 });
    expect(writer.current?.revision).toBe(1);
    const restored = new SessionWriter(async () => book, null, JSON.parse(JSON.stringify(writer.snapshot())), book);
    await expect(restored.settleForDiscard()).rejects.toMatchObject({ status: 409 });
    expect(fetchMock).toHaveBeenCalledTimes(3);
  });

  it("does not reconcile or follow up a late PATCH response after writer retirement", async () => {
    const pending = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise); vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, resource());
    const save = writer.write({ ...draft, what_happened: "Pending B" });
    await vi.waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    writer.retire();
    pending.resolve(response(resource({ ...draft, what_happened: "Pending B" }, 2)));
    await expect(save).rejects.toThrow("no longer active");
    expect(writer.hasPendingChanges).toBe(false);
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it("never returns a finalized saved entry as a deletable draft", async () => {
    const writer = new SessionWriter(async () => book, resource({ ...draft, status: "saved" }));
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    await expect(writer.settleForDiscard()).rejects.toMatchObject({ status: 409 });
    expect(fetchMock).not.toHaveBeenCalled();
  });
});

describe("privateRequest cancellation composition", () => {
  function abortableFetch() {
    return vi.fn((_path: string, init: RequestInit) => new Promise<Response>((_resolve, reject) => {
      if (init.signal?.aborted) reject(init.signal.reason);
      else init.signal?.addEventListener("abort", () => reject(init.signal?.reason), { once: true });
    }));
  }
  it("forwards caller cancellation and removes its listener and timeout", async () => {
    vi.useFakeTimers();
    const caller = new AbortController();
    const remove = vi.spyOn(caller.signal, "removeEventListener");
    const fetchMock = abortableFetch(); vi.stubGlobal("fetch", fetchMock);
    const pending = privateRequest("/export", { signal: caller.signal });
    const rejection = expect(pending).rejects.toMatchObject({ status: 0 });
    caller.abort();
    await rejection;
    expect(fetchMock.mock.calls[0][1].signal?.aborted).toBe(true);
    expect(remove).toHaveBeenCalledWith("abort", expect.any(Function));
    expect(vi.getTimerCount()).toBe(0);
  });
  it("retains the private timeout even when the caller supplied a signal", async () => {
    vi.useFakeTimers();
    const caller = new AbortController();
    const fetchMock = abortableFetch(); vi.stubGlobal("fetch", fetchMock);
    const pending = privateRequest("/export", { signal: caller.signal });
    const rejection = expect(pending).rejects.toMatchObject({ status: 0 });
    await vi.advanceTimersByTimeAsync(15_000);
    await rejection;
    expect(fetchMock.mock.calls[0][1].signal?.aborted).toBe(true);
    expect(caller.signal.aborted).toBe(false);
    expect(vi.getTimerCount()).toBe(0);
  });
  it("passes an already-aborted caller as aborted rather than starting an uncancellable request", async () => {
    const caller = new AbortController(); caller.abort();
    const fetchMock = abortableFetch(); vi.stubGlobal("fetch", fetchMock);
    await expect(privateRequest("/export", { signal: caller.signal })).rejects.toMatchObject({ status: 0 });
    expect(fetchMock.mock.calls[0][1].signal?.aborted).toBe(true);
  });
  it("cleans up caller and timeout resources on success", async () => {
    vi.useFakeTimers();
    const caller = new AbortController();
    const remove = vi.spyOn(caller.signal, "removeEventListener");
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(new Response(JSON.stringify({ ok: true }))));
    await expect(privateRequest("/export", { signal: caller.signal })).resolves.toEqual({ ok: true });
    expect(remove).toHaveBeenCalledWith("abort", expect.any(Function));
    expect(vi.getTimerCount()).toBe(0);
  });
});

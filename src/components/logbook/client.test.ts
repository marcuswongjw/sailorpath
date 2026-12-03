/** @vitest-environment jsdom */
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Logbook, SailingSession, SessionInput } from "@/lib/logbook/types";
import { LogbookError, matchesInput, SessionWriter } from "./client";

const book: Logbook = { id: "book", title: "My logbook", connected_sailor_id: null, created_at: "", updated_at: "" };
const draft: SessionInput = { status: "draft", session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "training", what_happened: "First text" };
const resource = (input: SessionInput = draft, revision = 1): SailingSession => ({ ...input, id: "session", logbook_id: "book", revision, focus_tags: input.focus_tags ?? [], result_links: [], personal_result: null, created_at: "", updated_at: "" });
const response = (session: SailingSession) => new Response(JSON.stringify({ session }), { status: 200 });
function deferred<T>() { let resolve!: (value: T) => void; const promise = new Promise<T>((done) => { resolve = done; }); return { promise, resolve }; }
afterEach(() => vi.unstubAllGlobals());

describe("private session write queue", () => {
  it("retries the immutable original create with the same UUID, then PATCHes newer text", async () => {
    const newer = { ...draft, what_happened: "Newer typed text", status: "saved" as const };
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("lost response"))
      .mockResolvedValueOnce(response(resource()))
      .mockResolvedValueOnce(response(resource(newer, 2)));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    await expect(writer.write(draft)).rejects.toBeInstanceOf(LogbookError);
    const result = await writer.write(newer);
    expect(result.revision).toBe(2);
    const [first, second, patch] = fetchMock.mock.calls as [string, RequestInit][];
    expect(first[0]).toBe("/api/account/logbooks/book/sessions");
    expect(second[1].body).toBe(first[1].body);
    expect(second[1].headers).toEqual(first[1].headers);
    expect(second[1]).toEqual(expect.objectContaining({ credentials: "same-origin", cache: "no-store" }));
    expect(patch[1].method).toBe("PATCH");
    expect(JSON.parse(patch[1].body as string)).toEqual({ ...newer, expected_revision: 1 });
  });
  it("serializes final save behind the in-flight autosave and finalizes the same session", async () => {
    const create = deferred<Response>();
    const saved = { ...draft, status: "saved" as const, what_happened: "Latest" };
    const fetchMock = vi.fn().mockReturnValueOnce(create.promise).mockResolvedValueOnce(response(resource(saved, 2)));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    const autosave = writer.write(draft);
    const final = writer.write(saved);
    await vi.waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    expect(fetchMock.mock.calls[0][1].method).toBe("POST");
    create.resolve(response(resource()));
    await autosave;
    await expect(final).resolves.toEqual(resource(saved, 2));
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls[1][0]).toBe("/api/account/logbooks/book/sessions/session");
    expect(fetchMock.mock.calls[1][1].method).toBe("PATCH");
  });
  it("reconciles a lost PATCH response only when the full intended state matches", async () => {
    const initial = resource({ ...draft, status: "saved" });
    const changed = { ...draft, status: "saved" as const, what_happened: "Updated", next_action: "Try a start" };
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("timeout"))
      .mockResolvedValueOnce(response(resource(changed, 2)));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, initial);
    await expect(writer.write(changed)).resolves.toEqual(resource(changed, 2));
    expect(fetchMock.mock.calls[1][1].method).toBeUndefined();
    expect(writer.snapshot().uncertainPatch).toBeNull();
  });
  it("does not silently adopt a newer revision after a mismatching PATCH reconciliation", async () => {
    const initial = resource({ ...draft, status: "saved" });
    const changed = { ...draft, status: "saved" as const, what_happened: "Mine" };
    const theirs = resource({ ...changed, what_happened: "Theirs" }, 2);
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("timeout")).mockResolvedValueOnce(response(theirs));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, initial);
    await expect(writer.write(changed)).rejects.toMatchObject({ status: 409 });
    await expect(writer.write(changed)).rejects.toMatchObject({ status: 409 });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(writer.current).toEqual(initial);
  });
  it("retries an uncertain PATCH with its original CAS revision when an owner read still shows that revision", async () => {
    const initial = resource({ ...draft, status: "saved" });
    const changed = { ...draft, status: "saved" as const, what_happened: "Mine" };
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("offline"))
      .mockResolvedValueOnce(response(initial)).mockResolvedValueOnce(response(initial))
      .mockResolvedValueOnce(response(resource(changed, 2)));
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book, initial);
    await expect(writer.write(changed)).rejects.toMatchObject({ status: 0 });
    await expect(writer.write(changed)).resolves.toEqual(resource(changed, 2));
    const writes = fetchMock.mock.calls.filter(([, init]) => init.method === "PATCH");
    expect(writes).toHaveLength(2);
    expect(writes[0][1].body).toBe(writes[1][1].body);
  });
  it("keeps reflection edits independent of unavailable result links", async () => {
    const initial = { ...resource({ ...draft, status: "saved" }), result_links: [{ id: "link", link_kind: "personal_result" as const, regatta_id: null, regatta_result_id: null, available: false, label: null, rank: null, score: null }] };
    const input = { ...draft, status: "saved" as const, what_happened: "Reflection update" };
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response({ ...initial, ...input, revision: 2, result_links: initial.result_links, personal_result: null })));
    await expect(new SessionWriter(async () => book, initial).write(input)).resolves.toMatchObject({ revision: 2, result_links: initial.result_links });
  });
  it("retires a queue so a late create response cannot trigger another write", async () => {
    const create = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValue(create.promise);
    vi.stubGlobal("fetch", fetchMock);
    const writer = new SessionWriter(async () => book);
    const pending = writer.write(draft);
    await vi.waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    writer.retire(); create.resolve(response(resource()));
    await expect(pending).rejects.toThrow("no longer active");
    await expect(writer.write({ ...draft, status: "saved" })).rejects.toThrow("no longer active");
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });
  it("compares child result targets without provenance/display metadata", () => {
    const session = resource();
    session.personal_result = { label: "Practice", finish_position: 2, fleet_size: 10, provenance: "self_reported" };
    expect(matchesInput(session, { personal_result: { label: "Practice", finish_position: 2, fleet_size: 10 } })).toBe(true);
    expect(matchesInput(session, { personal_result: { label: "Practice", finish_position: 3, fleet_size: 10 } })).toBe(false);
  });
});

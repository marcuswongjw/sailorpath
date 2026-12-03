/** @vitest-environment jsdom */
import "@testing-library/jest-dom/vitest";
import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { Logbook, SailingSession, SessionInput } from "@/lib/logbook/types";
import { SessionEditor } from "./SessionEditor";
import { SessionWriter } from "./client";
import { clearDeviceDraft, deviceKey, emptyForm, formInput, readDeviceDraft, saveDeviceDraft } from "./form-state";

const router = vi.hoisted(() => ({ push: vi.fn() }));
vi.mock("next/navigation", () => ({ useRouter: () => router }));
const book: Logbook = { id: "book", title: "My logbook", connected_sailor_id: null, created_at: "", updated_at: "" };
const context = { accountId: "account", book, ensureBook: async () => book };
const input = (status: "draft" | "saved", text: string): SessionInput => ({ ...formInput(emptyForm(), status), session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "training", what_happened: text });
function resource(value: SessionInput, revision = 1): SailingSession {
  return { ...value, id: "session", logbook_id: "book", revision, focus_tags: value.focus_tags ?? [], result_links: [], personal_result: null, created_at: "", updated_at: "" };
}
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status });
const response = (value: SessionInput, revision = 1) => json({ session: resource(value, revision) });
function deferred<T>() { let resolve!: (value: T) => void; const promise = new Promise<T>((done) => { resolve = done; }); return { promise, resolve }; }
const reflection = () => screen.getByRole("textbox", { name: /What happened/ });
async function mount(initial?: SailingSession, onCancel?: () => void) {
  const view = render(<SessionEditor context={context} initial={initial} onCancel={onCancel} />);
  await act(async () => { await Promise.resolve(); });
  return view;
}
function unloadBlocked() {
  const event = new Event("beforeunload", { cancelable: true });
  window.dispatchEvent(event);
  return event.defaultPrevented;
}
function logoutBlocked() {
  const event = new Event("sailorpath:logbook-before-logout", { cancelable: true });
  window.dispatchEvent(event);
  return event.defaultPrevented;
}
beforeEach(() => {
  localStorage.clear(); router.push.mockClear();
  window.history.replaceState({}, "", "/logbook/new");
  vi.spyOn(window, "confirm").mockReturnValue(true);
  vi.stubGlobal("requestAnimationFrame", (callback: FrameRequestCallback) => { callback(0); return 0; });
});
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); vi.unstubAllGlobals(); });

describe("editor acknowledgements and leave guards", () => {
  it("guards a pending draft revert and autosaves visible A after B acknowledges at revision 2", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const pending = deferred<Response>(); const correction = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise).mockReturnValueOnce(correction.promise);
    vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("draft", "A")));
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    fireEvent.change(reflection(), { target: { value: "B" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    fireEvent.change(reflection(), { target: { value: "A" } });
    expect(unloadBlocked()).toBe(true);
    vi.mocked(window.confirm).mockReturnValue(false);
    expect(logoutBlocked()).toBe(true);
    const click = new MouseEvent("click", { bubbles: true, cancelable: true, button: 0 });
    screen.getByRole("link", { name: "My logbook" }).dispatchEvent(click);
    expect(click.defaultPrevented).toBe(true);
    await act(async () => { pending.resolve(response(input("draft", "B"), 2)); });
    expect(reflection()).toHaveValue("A");
    expect(unloadBlocked()).toBe(true);
    expect(readDeviceDraft(deviceKey("account", "session"), "account")).toMatchObject({ form: { what_happened: "A" }, recovery: { session: { what_happened: "B", revision: 2 } } });
    await act(async () => { vi.advanceTimersByTime(800); });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(JSON.parse(fetchMock.mock.calls[1][1].body)).toMatchObject({ what_happened: "A", status: "draft", expected_revision: 2 });
    expect(unloadBlocked()).toBe(true);
    await act(async () => { correction.resolve(response(input("draft", "A"), 3)); });
    expect(screen.getByText("Draft saved online")).toBeInTheDocument();
    expect(unloadBlocked()).toBe(false);
    expect(logoutBlocked()).toBe(false);
    expect(reflection()).toHaveValue("A");
  });

  it("keeps saved-entry revert A dirty after B commits, without autosaving buffered saved edits", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const pending = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise).mockResolvedValueOnce(response(input("saved", "A"), 3));
    vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("saved", "A")));
    fireEvent.change(reflection(), { target: { value: "B" } });
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));
    await act(async () => { await Promise.resolve(); });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    fireEvent.change(reflection(), { target: { value: "A" } });
    expect(unloadBlocked()).toBe(true);
    await act(async () => { pending.resolve(response(input("saved", "B"), 2)); });
    expect(screen.getByText(/An earlier version was saved online/)).toBeInTheDocument();
    expect(reflection()).toHaveValue("A");
    expect(unloadBlocked()).toBe(true);
    vi.mocked(window.confirm).mockReturnValue(false);
    expect(logoutBlocked()).toBe(true);
    await act(async () => { vi.advanceTimersByTime(3200); });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(router.push).not.toHaveBeenCalled();
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Save changes" })); });
    expect(JSON.parse(fetchMock.mock.calls[1][1].body)).toMatchObject({ what_happened: "A", status: "saved", expected_revision: 2 });
    expect(router.push).toHaveBeenCalledWith("/logbook?saved=session");
    expect(unloadBlocked()).toBe(false);
  });

  it("correctively clears a draft even when the latest form no longer contains meaningful text", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const pending = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise).mockImplementationOnce((_url: string, init: RequestInit) => response(JSON.parse(init.body as string), 2));
    vi.stubGlobal("fetch", fetchMock);
    await mount();
    fireEvent.change(reflection(), { target: { value: "Temporary B" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    const original = JSON.parse(fetchMock.mock.calls[0][1].body) as SessionInput;
    fireEvent.change(reflection(), { target: { value: "" } });
    expect(unloadBlocked()).toBe(true);
    await act(async () => { pending.resolve(response(original)); });
    await act(async () => { vi.advanceTimersByTime(800); });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(JSON.parse(fetchMock.mock.calls[1][1].body)).toMatchObject({ what_happened: null, expected_revision: 1 });
    expect(unloadBlocked()).toBe(false);
  });

  it("restores a durable conflict without debounce upload or overwrite, retaining review/copy choices", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const writer = new SessionWriter(async () => book);
    const stored = { ...emptyForm(), session_type: "training" as const, what_happened: "Mine" };
    saveDeviceDraft(deviceKey("account", "new"), { version: 1, accountId: "account", bookId: "book", form: stored, recovery: { ...writer.snapshot(), original: formInput(stored, "draft"), session: resource(input("draft", "Theirs"), 2), conflict: true }, updatedAt: "" });
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    await mount();
    fireEvent.click(screen.getByRole("button", { name: "Restore device draft" }));
    expect(reflection()).toHaveValue("Mine");
    expect(screen.getByRole("button", { name: "Review newer version" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Save my text as a new entry" })).toBeInTheDocument();
    await act(async () => { vi.advanceTimersByTime(3200); });
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Save entry" })); });
    expect(fetchMock).not.toHaveBeenCalled();
    expect(readDeviceDraft(deviceKey("account", "new"), "account")?.recovery.conflict).toBe(true);
    expect(unloadBlocked()).toBe(true);
  });

  it("keeps guards and immutable recovery after an offline pending revert without an autonomous retry loop", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const pending = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise).mockRejectedValueOnce(new Error("read offline"));
    vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("draft", "A")));
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    fireEvent.change(reflection(), { target: { value: "B" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    fireEvent.change(reflection(), { target: { value: "A" } });
    await act(async () => { pending.resolve(json({ error: "Unavailable" }, 503)); });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(unloadBlocked()).toBe(true);
    expect(readDeviceDraft(deviceKey("account", "session"), "account")).toMatchObject({ form: { what_happened: "A" }, recovery: { uncertainPatch: { revision: 1, input: { what_happened: "B" } } } });
    await act(async () => { vi.advanceTimersByTime(6400); });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    fetchMock.mockResolvedValueOnce(response(input("draft", "A")))
      .mockResolvedValueOnce(response(input("draft", "B"), 2))
      .mockResolvedValueOnce(response(input("draft", "A"), 3));
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Retry save" })); });
    expect(JSON.parse(fetchMock.mock.calls[3][1].body)).toMatchObject({ what_happened: "B", expected_revision: 1 });
    expect(JSON.parse(fetchMock.mock.calls[4][1].body)).toMatchObject({ what_happened: "A", expected_revision: 2 });
    expect(unloadBlocked()).toBe(false);
    expect(reflection()).toHaveValue("A");
  });

  it("resumes corrective autosave after an explicit draft retry acknowledges B while visible text reverted to A", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const retry = deferred<Response>();
    const fetchMock = vi.fn().mockResolvedValueOnce(json({ error: "Unavailable" }, 503))
      .mockRejectedValueOnce(new Error("read offline"))
      .mockResolvedValueOnce(response(input("draft", "A")))
      .mockReturnValueOnce(retry.promise)
      .mockResolvedValueOnce(response(input("draft", "A"), 3));
    vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("draft", "A")));
    fireEvent.change(reflection(), { target: { value: "B" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Retry save" })); });
    expect(fetchMock).toHaveBeenCalledTimes(4);
    fireEvent.change(reflection(), { target: { value: "A" } });
    await act(async () => { retry.resolve(response(input("draft", "B"), 2)); });
    expect(reflection()).toHaveValue("A");
    expect(unloadBlocked()).toBe(true);
    await act(async () => { vi.advanceTimersByTime(800); });
    expect(fetchMock).toHaveBeenCalledTimes(5);
    expect(JSON.parse(fetchMock.mock.calls[4][1].body)).toMatchObject({ what_happened: "A", status: "draft", expected_revision: 2 });
    expect(unloadBlocked()).toBe(false);
    expect(router.push).not.toHaveBeenCalled();
  });
});

describe("device recovery ownership", () => {
  it.each(["save", "discard", "opt-out"] as const)("editor A %s does not clear editor B's only recovery copy", async (action) => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const fetchMock = vi.fn().mockImplementation((_url: string, init: RequestInit) => response(JSON.parse(init.body as string)));
    vi.stubGlobal("fetch", fetchMock);
    const editorA = render(<SessionEditor context={context} />);
    const editorB = render(<SessionEditor context={context} />);
    await act(async () => { await Promise.resolve(); });
    const a = within(editorA.container); const b = within(editorB.container);
    fireEvent.click(a.getByRole("radio", { name: "Training" }));
    fireEvent.change(editorA.container.querySelector('[name="what_happened"]')!, { target: { value: "A's completed entry" } });
    fireEvent.change(editorB.container.querySelector('[name="what_happened"]')!, { target: { value: "B's only recovery copy" } });
    fireEvent.click(b.getByRole("checkbox", { name: "Keep draft on this device" }));
    const key = deviceKey("account", "new");
    const original = localStorage.getItem(key);
    if (action === "save") await act(async () => { fireEvent.click(a.getByRole("button", { name: "Save entry" })); });
    if (action === "discard") await act(async () => { fireEvent.click(a.getByRole("button", { name: "Discard draft" })); });
    if (action === "opt-out") {
      fireEvent.click(a.getByRole("checkbox", { name: "Keep draft on this device" }));
      expect(a.getByRole("checkbox", { name: "Keep draft on this device" })).not.toBeChecked();
      expect(a.getByText(/Another editor has a draft/)).toBeInTheDocument();
    }
    expect(localStorage.getItem(key)).toBe(original);
    expect(readDeviceDraft(key, "account")?.form.what_happened).toBe("B's only recovery copy");
    expect(b.getByText("Device draft saved. This is not an online save.")).toBeInTheDocument();
    expect(b.getByRole("checkbox", { name: "Keep draft on this device" })).toBeChecked();
    expect(fetchMock).toHaveBeenCalledTimes(action === "save" ? 1 : 0);
  });

  it("reports external storage replacement honestly and does not reclaim or clear another editor's record", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    await mount();
    fireEvent.change(reflection(), { target: { value: "My device copy" } });
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    const key = deviceKey("account", "new");
    const mine = readDeviceDraft(key, "account")!;
    const replacement = { ...mine, ownerId: "other-editor", recovery: { ...mine.recovery, createKey: "other-create" }, form: { ...mine.form, what_happened: "Other draft" } };
    act(() => {
      localStorage.setItem(key, JSON.stringify(replacement));
      window.dispatchEvent(new StorageEvent("storage", { key }));
    });
    expect(screen.getByText(/device draft was replaced or removed elsewhere/)).toBeInTheDocument();
    expect(screen.getByRole("checkbox", { name: "Keep draft on this device" })).not.toBeChecked();
    expect(screen.queryByText("Device draft saved. This is not an online save.")).not.toBeInTheDocument();
    fireEvent.change(reflection(), { target: { value: "Still only in memory" } });
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Discard draft" })); });
    expect(readDeviceDraft(key, "account")).toEqual(replacement);
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("an explicit restore claims an editor's record and immediately warns its former same-tab owner", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const original = await mount(); const a = within(original.container);
    fireEvent.change(original.container.querySelector('[name="what_happened"]')!, { target: { value: "Shared draft" } });
    fireEvent.click(a.getByRole("checkbox", { name: "Keep draft on this device" }));
    const second = await mount(); const b = within(second.container);
    const before = readDeviceDraft(deviceKey("account", "new"), "account")!;
    fireEvent.click(b.getByRole("button", { name: "Restore device draft" }));
    expect(readDeviceDraft(deviceKey("account", "new"), "account")?.ownerId).not.toBe(before.ownerId);
    expect(a.getByRole("checkbox", { name: "Keep draft on this device" })).not.toBeChecked();
    expect(a.getByText(/device draft was replaced or removed elsewhere/)).toBeInTheDocument();
    expect(b.getByRole("checkbox", { name: "Keep draft on this device" })).toBeChecked();
    expect(second.container.querySelector('[name="what_happened"]')).toHaveValue("Shared draft");
    expect(clearDeviceDraft(deviceKey("account", "new"), before)).toBe(true);
    expect(readDeviceDraft(deviceKey("account", "new"), "account")?.form.what_happened).toBe("Shared draft");
  });

  it("requires another explicit choice if the stored draft changed after the restore prompt was loaded", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const writer = new SessionWriter(async () => book);
    const stored = { version: 1 as const, accountId: "account", bookId: "book", form: { ...emptyForm(), what_happened: "First draft" }, recovery: writer.snapshot(), updatedAt: "first" };
    const key = deviceKey("account", "new");
    saveDeviceDraft(key, stored);
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    await mount();
    const changed = { ...stored, ownerId: "second-editor", form: { ...stored.form, what_happened: "Replacement draft" }, updatedAt: "second" };
    localStorage.setItem(key, JSON.stringify(changed));
    fireEvent.click(screen.getByRole("button", { name: "Restore device draft" }));
    expect(reflection()).toHaveValue("");
    expect(screen.getByText(/device draft changed elsewhere/)).toBeInTheDocument();
    expect(localStorage.getItem(key)).toBe(JSON.stringify(changed));
    fireEvent.click(screen.getByRole("button", { name: "Restore device draft" }));
    expect(reflection()).toHaveValue("Replacement draft");
    expect(fetchMock).not.toHaveBeenCalled();
  });
});

describe("draft discard does not save discarded fields", () => {
  it("deletes a loaded draft with invalid duration directly, without a PATCH or validation prerequisite", async () => {
    const onCancel = vi.fn();
    const fetchMock = vi.fn().mockResolvedValue(json({ deleted: true })); vi.stubGlobal("fetch", fetchMock);
    await mount(resource({ ...input("draft", "Online reflection"), duration_minutes: 60 }), onCancel);
    fireEvent.click(screen.getByRole("button", { name: /Add details/ }));
    fireEvent.change(screen.getByLabelText(/Duration/), { target: { value: "0" } });
    fireEvent.click(screen.getByRole("button", { name: "Done — back to entry" }));
    fireEvent.click(screen.getByRole("button", { name: "Discard draft" }));
    await waitFor(() => expect(onCancel).toHaveBeenCalledTimes(1));
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["DELETE"]);
    expect(JSON.parse(fetchMock.mock.calls[0][1].body)).toEqual({ expected_revision: 1 });
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
  });

  it("waits for an in-flight draft write, then deletes its acknowledged revision without saving invalid edits", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const pending = deferred<Response>(); const onCancel = vi.fn();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise).mockResolvedValueOnce(json({ deleted: true }));
    vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("draft", "A")), onCancel);
    fireEvent.change(reflection(), { target: { value: "B" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    fireEvent.click(screen.getByRole("button", { name: /Add details/ }));
    fireEvent.change(screen.getByLabelText(/Duration/), { target: { value: "0" } });
    fireEvent.click(screen.getByRole("button", { name: "Done — back to entry" }));
    fireEvent.click(screen.getByRole("button", { name: "Discard draft" }));
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(onCancel).not.toHaveBeenCalled();
    await act(async () => { pending.resolve(response(input("draft", "B"), 2)); });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["PATCH", "DELETE"]);
    expect(JSON.parse(fetchMock.mock.calls[1][1].body)).toEqual({ expected_revision: 2 });
    expect(onCancel).toHaveBeenCalledTimes(1);
  });

  it("recovers a lost create acknowledgement using its valid original, then discards without uploading invalid local edits", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const onCancel = vi.fn();
    const fetchMock = vi.fn().mockRejectedValueOnce(new Error("lost create acknowledgement"))
      .mockImplementationOnce((_url: string, init: RequestInit) => response(JSON.parse(init.body as string)))
      .mockResolvedValueOnce(json({ deleted: true }));
    vi.stubGlobal("fetch", fetchMock);
    await mount(undefined, onCancel);
    fireEvent.change(reflection(), { target: { value: "Valid original draft" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    fireEvent.click(screen.getByRole("button", { name: /Add details/ }));
    fireEvent.change(screen.getByLabelText(/Duration/), { target: { value: "0" } });
    fireEvent.click(screen.getByRole("button", { name: "Done — back to entry" }));
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Discard draft" })); });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["POST", "POST", "DELETE"]);
    expect(fetchMock.mock.calls[1][1].body).toBe(fetchMock.mock.calls[0][1].body);
    expect(fetchMock.mock.calls[1][1].headers).toEqual(fetchMock.mock.calls[0][1].headers);
    expect(JSON.parse(fetchMock.mock.calls[2][1].body)).toEqual({ expected_revision: 1 });
    expect(onCancel).toHaveBeenCalledTimes(1);
  });

  it("offers discard-only retry after a lost DELETE acknowledgement, without autosaving discarded valid text", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const pending = deferred<Response>(); const onCancel = vi.fn();
    const fetchMock = vi.fn().mockReturnValueOnce(pending.promise)
      .mockRejectedValueOnce(new Error("lost DELETE acknowledgement"))
      .mockResolvedValueOnce(json({ deleted: true }));
    vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("draft", "A")), onCancel);
    fireEvent.change(reflection(), { target: { value: "B" } });
    await act(async () => { vi.advanceTimersByTime(800); });
    fireEvent.change(reflection(), { target: { value: "Discarded C" } });
    fireEvent.click(screen.getByRole("button", { name: "Discard draft" }));
    await act(async () => { pending.resolve(response(input("draft", "B"), 2)); });
    expect(screen.getByRole("button", { name: "Retry discard" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Retry save" })).not.toBeInTheDocument();
    await act(async () => { vi.advanceTimersByTime(6400); });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["PATCH", "DELETE"]);
    expect(onCancel).not.toHaveBeenCalled();
    expect(unloadBlocked()).toBe(true);
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Retry discard" })); });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["PATCH", "DELETE", "DELETE"]);
    expect(fetchMock.mock.calls[2][1].body).toBe(fetchMock.mock.calls[1][1].body);
    expect(onCancel).toHaveBeenCalledTimes(1);
  });

  it("never retries a failed draft discard as a save or upgrades a conflicting DELETE revision", async () => {
    const onCancel = vi.fn();
    const fetchMock = vi.fn().mockResolvedValue(json({ error: "Revision conflict" }, 409)); vi.stubGlobal("fetch", fetchMock);
    await mount(resource(input("draft", "A")), onCancel);
    fireEvent.click(screen.getByRole("button", { name: /Add details/ }));
    fireEvent.change(screen.getByLabelText(/Duration/), { target: { value: "0" } });
    fireEvent.click(screen.getByRole("button", { name: "Done — back to entry" }));
    await act(async () => { fireEvent.click(screen.getByRole("button", { name: "Discard draft" })); });
    expect(fetchMock.mock.calls.map(([, init]) => init.method)).toEqual(["DELETE"]);
    expect(onCancel).not.toHaveBeenCalled();
    expect(screen.getByRole("button", { name: "Review newer version" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: "Retry save" })).not.toBeInTheDocument();
    expect(unloadBlocked()).toBe(true);
  });

  it("retains only the application's root main landmark", async () => {
    const view = render(<main id="main-content"><SessionEditor context={context} initial={resource(input("draft", "A"))} /></main>);
    await act(async () => { await Promise.resolve(); });
    expect(view.container.querySelector("main#main-content > main")).toBeNull();
    expect(screen.getAllByRole("main")).toHaveLength(1);
  });
});

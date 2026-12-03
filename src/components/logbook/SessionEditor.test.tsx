/** @vitest-environment jsdom */
import "@testing-library/jest-dom/vitest";
import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import type { Logbook, SailingSession, SessionInput } from "@/lib/logbook/types";
import { SessionEditor } from "./SessionEditor";
import { deviceKey, emptyForm, formInput, readDeviceDraft, saveDeviceDraft, validateForm } from "./form-state";
import { SessionWriter } from "./client";

const router = vi.hoisted(() => ({ push: vi.fn() }));
vi.mock("next/navigation", () => ({ useRouter: () => router }));
const book: Logbook = { id: "book", title: "My logbook", connected_sailor_id: null, created_at: "", updated_at: "" };
const context = { accountId: "account", book, ensureBook: async () => book };
function session(input: SessionInput, revision = 1): SailingSession {
  return { ...input, id: "session", logbook_id: "book", revision, focus_tags: input.focus_tags ?? [], result_links: [], personal_result: input.personal_result ? { ...input.personal_result, provenance: "self_reported" } : null, created_at: "", updated_at: "" };
}
const response = (input: SessionInput, revision = 1) => new Response(JSON.stringify({ session: session(input, revision) }), { status: 200 });
function deferred<T>() { let resolve!: (value: T) => void; const promise = new Promise<T>((done) => { resolve = done; }); return { promise, resolve }; }
const reflection = () => screen.getByRole("textbox", { name: /What happened/ });
async function mount(initial?: SailingSession) {
  render(<SessionEditor context={context} initial={initial} />);
  await act(async () => { await Promise.resolve(); });
}
beforeEach(() => {
  localStorage.clear(); router.push.mockClear();
  vi.spyOn(window, "confirm").mockReturnValue(true);
  vi.stubGlobal("requestAnimationFrame", (callback: FrameRequestCallback) => { callback(0); return 0; });
});
afterEach(() => { vi.useRealTimers(); vi.restoreAllMocks(); vi.unstubAllGlobals(); });

describe("private sail editor", () => {
  it("starts with no session type and focuses the explicit-type error without sending a request", async () => {
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    await mount();
    expect(screen.getByRole("radio", { name: "Training" })).not.toBeChecked();
    expect(screen.getByRole("radio", { name: "Racing" })).not.toBeChecked();
    expect(screen.getByRole("radio", { name: "Recreational" })).not.toBeChecked();
    expect(screen.getByText(/Official result linking is not available in this release/)).toBeInTheDocument();
    expect(screen.queryByText(/Adding a result link later/)).not.toBeInTheDocument();
    fireEvent.change(reflection(), { target: { value: "A thoughtful sail" } });
    fireEvent.click(screen.getByRole("button", { name: "Save entry" }));
    expect(screen.getByRole("alert")).toHaveTextContent("Choose Training, Racing or Recreational.");
    expect(screen.getByRole("radio", { name: "Training" })).toHaveFocus();
    expect(fetchMock).not.toHaveBeenCalled();
  });
  it("retains all text and gives truthful retry feedback when a save fails", async () => {
    vi.stubGlobal("fetch", vi.fn().mockRejectedValue(new Error("offline")));
    await mount();
    fireEvent.click(screen.getByRole("radio", { name: "Recreational" }));
    fireEvent.change(reflection(), { target: { value: "Kept my balance in the gusts.\nTry again tomorrow." } });
    fireEvent.click(screen.getByRole("button", { name: "Save entry" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Not saved online");
    expect(reflection()).toHaveValue("Kept my balance in the gusts.\nTry again tomorrow.");
    expect(screen.getByRole("button", { name: "Retry save" })).toBeEnabled();
    expect(screen.queryByText(/Entry saved —/)).not.toBeInTheDocument();
    expect(router.push).not.toHaveBeenCalled();
  });
  it("does not replace newer typed text with an older autosave response and serializes finalization", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const create = deferred<Response>(); const patch = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(create.promise).mockReturnValueOnce(patch.promise);
    vi.stubGlobal("fetch", fetchMock);
    await mount();
    fireEvent.click(screen.getByRole("radio", { name: "Training" }));
    fireEvent.change(reflection(), { target: { value: "First reflection" } });
    await act(async () => { vi.advanceTimersByTime(800); await Promise.resolve(); });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    const original = JSON.parse(fetchMock.mock.calls[0][1].body as string) as SessionInput;
    fireEvent.change(reflection(), { target: { value: "Newer reflection while saving" } });
    fireEvent.click(screen.getByRole("button", { name: "Save entry" }));
    expect(fetchMock).toHaveBeenCalledTimes(1);
    await act(async () => { create.resolve(response(original)); await Promise.resolve(); });
    expect(reflection()).toHaveValue("Newer reflection while saving");
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls[1][1].method).toBe("PATCH");
    const final = JSON.parse(fetchMock.mock.calls[1][1].body as string) as SessionInput & { expected_revision: number };
    expect(final.status).toBe("saved"); expect(final.what_happened).toBe("Newer reflection while saving"); expect(final.expected_revision).toBe(1);
    expect(router.push).not.toHaveBeenCalled();
    await act(async () => { patch.resolve(response(final, 2)); await Promise.resolve(); });
    expect(router.push).toHaveBeenCalledWith("/logbook?saved=session");
    expect(fetchMock.mock.calls.filter(([, init]) => init.method === "POST")).toHaveLength(1);
  });
  it("does not show success if the sailor types more while final save is pending", async () => {
    const pending = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValue(pending.promise); vi.stubGlobal("fetch", fetchMock);
    await mount();
    fireEvent.click(screen.getByRole("radio", { name: "Racing" }));
    fireEvent.change(reflection(), { target: { value: "First" } });
    fireEvent.click(screen.getByRole("button", { name: "Save entry" }));
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const original = JSON.parse(fetchMock.mock.calls[0][1].body as string) as SessionInput;
    fireEvent.change(reflection(), { target: { value: "Latest text not in request" } });
    await act(async () => { pending.resolve(response(original)); });
    expect(reflection()).toHaveValue("Latest text not in request");
    expect(screen.getByText(/An earlier version was saved online/)).toBeInTheDocument();
    expect(router.push).not.toHaveBeenCalled();
  });
  it("buffers existing saved edits and preserves conflicting text without a stale overwrite", async () => {
    const initial = session({ ...formInput(emptyForm(), "saved"), session_type: "training", what_happened: "Online text" });
    const fetchMock = vi.fn().mockResolvedValue(new Response(JSON.stringify({ error: "Revision conflict", code: "REVISION_CONFLICT" }), { status: 409 }));
    vi.stubGlobal("fetch", fetchMock);
    await mount(initial);
    fireEvent.change(reflection(), { target: { value: "My unsaved version" } });
    expect(fetchMock).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Save changes" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Your text has been kept");
    expect(reflection()).toHaveValue("My unsaved version");
    expect(screen.getByRole("button", { name: "Review newer version" })).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Save my text as a new entry" })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(JSON.parse(fetchMock.mock.calls[0][1].body as string)).toMatchObject({ status: "saved", expected_revision: 1 });
  });
  it("never stores reflection text by default; device storage requires opt-in and is account scoped", async () => {
    vi.stubGlobal("fetch", vi.fn());
    await mount();
    fireEvent.change(reflection(), { target: { value: "Private local text" } });
    expect(localStorage.length).toBe(0);
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    expect(await screen.findByText("Device draft saved. This is not an online save.")).toBeInTheDocument();
    expect(readDeviceDraft(deviceKey("account", "new"), "account")?.form.what_happened).toBe("Private local text");
    expect(readDeviceDraft(deviceKey("account", "new"), "another-account")).toBeNull();
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    expect(localStorage.length).toBe(0);
  });
  it("reports unavailable device storage instead of claiming persistence", async () => {
    vi.spyOn(Storage.prototype, "setItem").mockImplementation(() => { throw new Error("quota"); });
    await mount();
    fireEvent.change(reflection(), { target: { value: "Still in memory" } });
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    expect(await screen.findByText(/Device storage is unavailable or full/)).toBeInTheDocument();
    expect(screen.queryByText("Device draft saved. This is not an online save.")).not.toBeInTheDocument();
    expect(reflection()).toHaveValue("Still in memory");
  });
  it("persists the immutable in-flight create separately from newer text and clears the device copy after save", async () => {
    vi.useFakeTimers({ toFake: ["setTimeout", "clearTimeout"] });
    const create = deferred<Response>();
    const fetchMock = vi.fn().mockReturnValueOnce(create.promise).mockImplementationOnce((_url: string, init: RequestInit) => {
      return Promise.resolve(response(JSON.parse(init.body as string) as SessionInput, 2));
    });
    vi.stubGlobal("fetch", fetchMock);
    await mount();
    fireEvent.click(screen.getByRole("checkbox", { name: "Keep draft on this device" }));
    fireEvent.click(screen.getByRole("radio", { name: "Training" }));
    fireEvent.change(reflection(), { target: { value: "Original create text" } });
    await act(async () => { vi.advanceTimersByTime(800); await Promise.resolve(); });
    const key = deviceKey("account", "new");
    expect(readDeviceDraft(key, "account")?.recovery.original?.what_happened).toBe("Original create text");
    fireEvent.change(reflection(), { target: { value: "Newer text while create is uncertain" } });
    const recovery = readDeviceDraft(key, "account");
    expect(recovery?.form.what_happened).toBe("Newer text while create is uncertain");
    expect(recovery?.recovery.original?.what_happened).toBe("Original create text");
    expect(recovery?.recovery.createKey).toBe((fetchMock.mock.calls[0][1].headers as Record<string, string>)["Idempotency-Key"]);
    fireEvent.click(screen.getByRole("button", { name: "Save entry" }));
    await act(async () => { create.resolve(response(recovery!.recovery.original!)); await Promise.resolve(); });
    expect(router.push).toHaveBeenCalledWith("/logbook?saved=session");
    expect(localStorage.getItem(key)).toBeNull();
  });
  it("requires an explicit restore choice and never uploads a stored draft automatically", async () => {
    const stored = { ...emptyForm(), what_happened: "Recovered private thought", session_type: "training" as const };
    const writer = new SessionWriter(async () => book);
    saveDeviceDraft(deviceKey("account", "new"), { version: 1, accountId: "account", bookId: "book", form: stored, recovery: writer.snapshot(), updatedAt: "" });
    const fetchMock = vi.fn(); vi.stubGlobal("fetch", fetchMock);
    await mount();
    expect(screen.getByRole("button", { name: "Restore device draft" })).toBeInTheDocument();
    expect(reflection()).toHaveValue("");
    expect(screen.getByRole("button", { name: "Save entry" })).toBeDisabled();
    expect(fetchMock).not.toHaveBeenCalled();
    fireEvent.click(screen.getByRole("button", { name: "Restore device draft" }));
    expect(reflection()).toHaveValue("Recovered private thought");
    expect(screen.getByRole("checkbox", { name: "Keep draft on this device" })).toBeChecked();
  });
});

describe("private logbook form rules", () => {
  it("rejects impossible/future dates and invalid optional duration without discarding values", () => {
    const form = { ...emptyForm(), session_date: "2026-02-30", duration_minutes: "0", what_happened: "   " };
    expect(validateForm(form, true)).toMatchObject({ session_date: "Choose a real calendar date.", duration_minutes: expect.stringContaining("1,440"), what_happened: "Write a short reflection before saving.", session_type: expect.any(String) });
    expect(form.duration_minutes).toBe("0");
    expect(validateForm({ ...form, session_date: "2999-01-01" }, false).session_date).toContain("not a planned sail");
  });
  it("keeps unknown duration and current distinct from zero / observed none", () => {
    const form = emptyForm();
    expect(formInput(form, "draft")).toMatchObject({ duration_minutes: null, current_strength: null, session_type: null });
    expect(formInput({ ...form, current_strength: "none" }, "draft").current_strength).toBe("none");
  });
});

/** @vitest-environment jsdom */
import "@testing-library/jest-dom/vitest";
import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Logbook, SailingSession } from "@/lib/logbook/types";
import { LogbookList } from "./LogbookList";
import { LogbookBoundary, useLogbookContext } from "./LogbookBoundary";
import { LogbookEntry, NewLogbookEntry } from "./LogbookEntry";
import { ResultLinkPicker } from "./ResultLinkPicker";
import { SessionCard } from "./SessionCard";

vi.mock("next/navigation", () => ({ useRouter: () => ({ push: vi.fn() }) }));
const book: Logbook = { id: "book", title: "My logbook", connected_sailor_id: null, created_at: "", updated_at: "" };
const entry = (id: string, duration: number | null = null, status: "saved" | "draft" = "saved"): SailingSession => ({ id, logbook_id: "book", status, session_date: "2026-01-01", session_timezone: "Asia/Singapore", session_type: "recreational", what_happened: `Reflection ${id}`, next_action: "Find clear air", duration_minutes: duration, revision: 1, focus_tags: [], result_links: [], personal_result: null, created_at: "", updated_at: "" });
const json = (value: unknown, status = 200) => new Response(JSON.stringify(value), { status });
afterEach(() => { vi.restoreAllMocks(); vi.unstubAllGlobals(); });

describe("private logbook access and lists", () => {
  it("offers sign-in with a safe return path and never claims a signed-out logbook is empty", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(json({ error: "Sign in required" }, 401)));
    render(<NewLogbookEntry />);
    const signIn = await screen.findByRole("link", { name: "Sign in to your logbook" });
    expect(signIn).toHaveAttribute("href", "/login?next=%2Flogbook%2Fnew");
    expect(screen.queryByText("Saved sails")).not.toBeInTheDocument();
    expect(screen.getByText(/needs no claimed profile/)).toBeInTheDocument();
  });
  it("separates auth/server failure from both signed-out and empty states", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(json({ error: "Unavailable" }, 503)));
    render(<LogbookList />);
    expect(await screen.findByRole("alert")).toHaveTextContent("This is not an empty logbook");
    expect(screen.queryByRole("link", { name: "Sign in to your logbook" })).not.toBeInTheDocument();
    expect(screen.queryByText("Your next sail starts with the last one.")).not.toBeInTheDocument();
  });
  it("does not create a journal when a claim-free account opens an empty logbook", async () => {
    const fetchMock = vi.fn().mockResolvedValueOnce(json({ user: { id: "account" }, owned: [] })).mockResolvedValueOnce(json({ logbooks: [] }));
    vi.stubGlobal("fetch", fetchMock);
    render(<LogbookList />);
    expect(await screen.findByRole("link", { name: "Log your first sail" })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls.every(([, init]) => !init.method)).toBe(true);
    expect(fetchMock.mock.calls[1][1].headers["X-Logbook-Account"]).toBe("account");
  });
  it("does not reopen private content when a load resolves after logout", async () => {
    let resolve!: (response: Response) => void;
    const delayed = new Promise<Response>((done) => { resolve = done; });
    const fetchMock = vi.fn().mockResolvedValueOnce(json({ user: { id: "account" } })).mockReturnValueOnce(delayed);
    vi.stubGlobal("fetch", fetchMock);
    render(<LogbookBoundary returnPath="/logbook"><p>Private content</p></LogbookBoundary>);
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    act(() => { window.dispatchEvent(new Event("sailorpath:logbook-logout")); });
    expect(screen.getByRole("link", { name: "Sign in to your logbook" })).toBeInTheDocument();
    await act(async () => { resolve(json({ logbooks: [book] })); await delayed; });
    expect(screen.queryByText("Private content")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Sign in to your logbook" })).toBeInTheDocument();
  });
  it("binds lazy journal creation to the original account even after the auth recheck", async () => {
    let ensureBook!: () => Promise<Logbook>;
    function Probe() { ensureBook = useLogbookContext().ensureBook; return <p>Private content</p>; }
    const fetchMock = vi.fn().mockResolvedValueOnce(json({ user: { id: "account" } }))
      .mockResolvedValueOnce(json({ logbooks: [] }))
      .mockResolvedValueOnce(json({ user: { id: "account" } }))
      .mockResolvedValueOnce(json({ error: "Account changed", code: "ACCOUNT_CHANGED" }, 409));
    vi.stubGlobal("fetch", fetchMock);
    render(<LogbookBoundary returnPath="/logbook"><Probe /></LogbookBoundary>);
    await screen.findByText("Private content");
    await expect(ensureBook()).rejects.toMatchObject({ status: 409, code: "ACCOUNT_CHANGED" });
    expect(fetchMock.mock.calls[3][1].headers["X-Logbook-Account"]).toBe("account");
  });
  it("keeps drafts out of totals and labels partial saved-duration summaries as loaded", async () => {
    const first = entry("first", 60); const unknown = entry("unknown"); const draft = entry("unfinished", 1440, "draft");
    const fetchMock = vi.fn().mockImplementation((url: string) => {
      if (url === "/api/account") return Promise.resolve(json({ user: { id: "account" } }));
      if (url === "/api/account/logbooks") return Promise.resolve(json({ logbooks: [book] }));
      if (url.includes("status=draft")) return Promise.resolve(json({ sessions: [draft], has_more: false }));
      return Promise.resolve(json(url.includes("offset=2") ? { sessions: [entry("more", 30)], has_more: false } : { sessions: [first, unknown], has_more: true }));
    });
    vi.stubGlobal("fetch", fetchMock);
    render(<LogbookList />);
    const stats = await screen.findByRole("region", { name: "Logbook summary" });
    expect(within(stats).getByText("1h")).toBeInTheDocument();
    expect(within(stats).getByText(/Known duration, loaded entries/)).toBeInTheDocument();
    expect(within(stats).queryByText("25h")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Resume draft" })).toHaveAttribute("href", "/logbook/unfinished");
    fireEvent.click(screen.getByRole("button", { name: "Load more saved sails" }));
    await waitFor(() => expect(within(stats).getByText("1h 30m")).toBeInTheDocument());
    expect(fetchMock.mock.calls.some(([url]) => url.includes("status=saved&limit=30&offset=2"))).toBe(true);
    expect(screen.queryByRole("button", { name: "Load more saved sails" })).not.toBeInTheDocument();
  });
  it("verifies and highlights a backdated save outside the loaded first page without including it twice in totals", async () => {
    const fetchMock = vi.fn().mockImplementation((url: string) => {
      if (url === "/api/account") return Promise.resolve(json({ user: { id: "account" } }));
      if (url === "/api/account/logbooks") return Promise.resolve(json({ logbooks: [book] }));
      if (url.endsWith("/sessions/backdated")) return Promise.resolve(json({ session: entry("backdated", 45) }));
      if (url.includes("status=draft")) return Promise.resolve(json({ sessions: [], has_more: false }));
      return Promise.resolve(json({ sessions: [entry("recent", 60)], has_more: true }));
    });
    vi.stubGlobal("fetch", fetchMock);
    render(<LogbookList savedId="backdated" />);
    expect(await screen.findByText("Entry saved — Saved to your private logbook")).toBeInTheDocument();
    expect(screen.getByRole("region", { name: "Just saved entry" })).toHaveTextContent("Reflection backdated");
    expect(screen.getByRole("region", { name: "Logbook summary" })).toHaveTextContent("1h");
    expect(screen.getByRole("region", { name: "Logbook summary" })).not.toHaveTextContent("1h 45m");
    expect(screen.getByRole("link", { name: "View entry" })).toHaveAttribute("href", "/logbook/backdated");
    expect(screen.getByText("Your reflection is private.")).toBeInTheDocument();
    expect(screen.queryByText(/Linking an official result is optional/)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /add race result link/i })).not.toBeInTheDocument();
  });
  it("keeps the root main as the only landmark during entry loading and read view, with private context and unavailable historical links intact", async () => {
    const saved = entry("session");
    saved.personal_result = { label: "Club race", finish_position: 3, fleet_size: 12, provenance: "self_reported" };
    saved.result_links = [{ id: "historical", link_kind: "personal_result", regatta_id: null, regatta_result_id: null, available: false, label: "Unverified historical label", rank: 1, score: 0 }];
    let resolve!: (response: Response) => void;
    const delayed = new Promise<Response>((done) => { resolve = done; });
    const fetchMock = vi.fn((url: string) => {
      if (url === "/api/account") return Promise.resolve(json({ user: { id: "account" } }));
      if (url === "/api/account/logbooks") return Promise.resolve(json({ logbooks: [book] }));
      return delayed;
    });
    vi.stubGlobal("fetch", fetchMock);
    render(<main id="main-content"><LogbookEntry sessionId="session" /></main>);
    await screen.findByText("Opening your entry…");
    expect(screen.getAllByRole("main")).toHaveLength(1);
    await act(async () => { resolve(json({ session: saved })); await delayed; });
    expect(await screen.findByRole("heading", { name: "Your sailing entry" })).toBeInTheDocument();
    expect(screen.getAllByRole("main")).toHaveLength(1);
    expect(screen.getByText("Reflection session")).toBeInTheDocument();
    expect(screen.getByText("Private · Self-reported")).toBeInTheDocument();
    expect(screen.getByText("Club race: 3 of 12")).toBeInTheDocument();
    expect(screen.getAllByText("Linked result unavailable")).toHaveLength(2);
    expect(screen.queryByText("Unverified historical label")).not.toBeInTheDocument();
    expect(screen.queryByText("Published rank: 1")).not.toBeInTheDocument();
    expect(screen.getByRole("heading", { name: "Official-result links unavailable" })).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /Add race result link/ })).not.toBeInTheDocument();
    expect(fetchMock.mock.calls.some(([url]) => url.includes("result-options"))).toBe(false);
  });
  it("keeps only the root main when an entry is unavailable", async () => {
    vi.stubGlobal("fetch", vi.fn((url: string) => Promise.resolve(json(url === "/api/account" ? { user: { id: "account" } } : url === "/api/account/logbooks" ? { logbooks: [book] } : { error: "Missing" }, url.includes("/sessions/") ? 404 : 200))));
    render(<main id="main-content"><LogbookEntry sessionId="missing" /></main>);
    expect(await screen.findByRole("alert")).toHaveTextContent("This entry is unavailable");
    expect(screen.getAllByRole("main")).toHaveLength(1);
  });
});

describe("optional result references", () => {
  const context = { accountId: "account", book, ensureBook: async () => book };
  it("shows every reference with read-only provenance and an unavailable state", () => {
    const saved = entry("session");
    saved.result_links = [
      { id: "one", link_kind: "sheet_context", regatta_id: "sheet", regatta_result_id: null, available: true, label: "Published event", rank: null, score: null },
      { id: "two", link_kind: "personal_result", regatta_id: "sheet", regatta_result_id: "result", available: true, label: "Published participation", rank: 3, score: 12 },
      { id: "three", link_kind: "personal_result", regatta_id: null, regatta_result_id: null, available: false, label: null, rank: null, score: null },
    ];
    render(<SessionCard session={saved} full />);
    expect(screen.getByText("Official event / sheet context")).toBeInTheDocument();
    expect(screen.getByText("My official result")).toBeInTheDocument();
    expect(screen.getByText("Published rank: 3")).toBeInTheDocument();
    expect(screen.getByText("Linked result unavailable")).toBeInTheDocument();
    expect(screen.getByText("Reflection session")).toBeInTheDocument();
  });
  it("discloses the disabled feature immediately without suggesting a working search, connection or link action", () => {
    const saved = entry("session");
    const fetchMock = vi.fn().mockRejectedValue(new Error("No official linking requests should be made"));
    vi.stubGlobal("fetch", fetchMock);
    render(<><SessionCard session={saved} full /><ResultLinkPicker context={context} session={saved} onSaved={vi.fn()} /></>);
    expect(screen.getByRole("heading", { name: "Official-result links unavailable" })).toBeInTheDocument();
    expect(screen.getByText(/not available in this release/)).toBeInTheDocument();
    expect(screen.getByText(/edit your entry and add a private self-reported finish/)).toBeInTheDocument();
    expect(screen.getByText("Reflection session")).toBeInTheDocument();
    expect(screen.queryByRole("button", { name: /Add race result link|Link sheet context|Link my official result|Connect selected profile/ })).not.toBeInTheDocument();
    expect(screen.queryByRole("textbox", { name: /Find an official/ })).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /verified claim/ })).not.toBeInTheDocument();
    expect(fetchMock).not.toHaveBeenCalled();
  });
  it("removes historical references only after explicit confirmation using an empty CAS patch, preserving private context", async () => {
    const saved = entry("session");
    saved.personal_result = { finish_position: 3, fleet_size: 12, provenance: "self_reported" };
    saved.result_links = [{ id: "old", link_kind: "personal_result", regatta_id: null, regatta_result_id: null, available: false, label: null, rank: null, score: null }];
    const onSaved = vi.fn();
    const confirm = vi.spyOn(window, "confirm").mockReturnValueOnce(false).mockReturnValueOnce(true);
    const updated = { ...saved, result_links: [], revision: 2 };
    const fetchMock = vi.fn().mockResolvedValue(json({ session: updated }));
    vi.stubGlobal("fetch", fetchMock);
    render(<ResultLinkPicker context={context} session={saved} onSaved={onSaved} />);
    const remove = screen.getByRole("button", { name: "Remove all private result references" });
    fireEvent.click(remove);
    expect(fetchMock).not.toHaveBeenCalled();
    expect(onSaved).not.toHaveBeenCalled();
    fireEvent.click(remove);
    await waitFor(() => expect(onSaved).toHaveBeenCalledWith(updated));
    expect(confirm).toHaveBeenCalledWith(expect.stringContaining("self-reported finish and official results will not be changed"));
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(fetchMock.mock.calls[0][0]).toBe("/api/account/logbooks/book/sessions/session");
    expect(fetchMock.mock.calls[0][1]).toMatchObject({ method: "PATCH", cache: "no-store", credentials: "same-origin" });
    expect(JSON.parse(fetchMock.mock.calls[0][1].body)).toEqual({ result_links: [], expected_revision: 1 });
  });
  it("keeps the saved reflection and historical references intact when removal conflicts", async () => {
    const saved = entry("session");
    saved.result_links = [{ id: "old", link_kind: "sheet_context", regatta_id: null, regatta_result_id: null, available: false, label: null, rank: null, score: null }];
    const onSaved = vi.fn();
    vi.spyOn(window, "confirm").mockReturnValue(true);
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(json({ error: "Entry changed", code: "REVISION_CONFLICT" }, 409)));
    render(<><SessionCard session={saved} full /><ResultLinkPicker context={context} session={saved} onSaved={onSaved} /></>);
    fireEvent.click(screen.getByRole("button", { name: "Remove all private result references" }));
    expect(await screen.findByRole("alert")).toHaveTextContent("no stale overwrite was made");
    expect(onSaved).not.toHaveBeenCalled();
    expect(screen.getByText("Reflection session")).toBeInTheDocument();
    expect(screen.getAllByText("Linked result unavailable")).toHaveLength(2);
    expect(screen.getByRole("button", { name: "Remove all private result references" })).toBeEnabled();
  });
});

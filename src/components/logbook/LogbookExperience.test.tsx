/** @vitest-environment jsdom */
import "@testing-library/jest-dom/vitest";
import { act, fireEvent, render, screen, waitFor, within } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import type { Logbook, ResultOptions, SailingSession } from "@/lib/logbook/types";
import { LogbookList } from "./LogbookList";
import { LogbookBoundary, useLogbookContext } from "./LogbookBoundary";
import { NewLogbookEntry } from "./LogbookEntry";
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
  it("uses the exact options, identity connection, and CAS session-link envelopes", async () => {
    const saved = entry("session"); const onSaved = vi.fn();
    const options: ResultOptions = { identities: [{ id: "identity", name: "My verified identity" }], sheets: [{ id: "sheet", name: "Official sheet", start_date: "2026-01-01", class_key: "optimist" }], results: [{ id: "result", regatta_id: "sheet", label: "Matched participation", rank: 2, score: 8 }] };
    const fetchMock = vi.fn().mockImplementation((url: string, init: RequestInit) => {
      if (url.includes("result-options")) return Promise.resolve(json(options));
      if (url.endsWith("/book")) return Promise.resolve(json({ logbook: { ...book, connected_sailor_id: "identity" } }));
      return Promise.resolve(json({ session: { ...saved, revision: 2, result_links: [{ id: "linked", link_kind: "personal_result", regatta_id: "sheet", regatta_result_id: "result", available: true, label: "Matched participation", rank: 2, score: 8 }] }, sent: init.method }));
    });
    vi.stubGlobal("fetch", fetchMock);
    render(<ResultLinkPicker context={context} session={saved} onSaved={onSaved} />);
    fireEvent.click(screen.getByRole("button", { name: /Add race result link/ }));
    expect(await screen.findByText("Matched participation")).toBeInTheDocument();
    expect(fetchMock.mock.calls.every(([, init]) => init.cache === "no-store" && init.credentials === "same-origin")).toBe(true);
    fireEvent.change(screen.getByLabelText("Connect a verified self-profile (optional)"), { target: { value: "identity" } });
    fireEvent.click(screen.getByRole("button", { name: "Connect selected profile" }));
    await screen.findByText(/Verified profile connected to this logbook/);
    expect(fetchMock.mock.calls.some(([url, init]) => url.endsWith("/book") && JSON.parse(init.body as string).connected_sailor_id === "identity")).toBe(true);
    fireEvent.click(screen.getByRole("button", { name: "Link my official result" }));
    await waitFor(() => expect(onSaved).toHaveBeenCalled());
    const patch = fetchMock.mock.calls.find(([url]) => url.endsWith("/sessions/session"));
    expect(patch?.[1].method).toBe("PATCH");
    expect(JSON.parse(patch?.[1].body as string)).toEqual({ result_links: [{ link_kind: "personal_result", regatta_id: "sheet", regatta_result_id: "result" }], expected_revision: 1 });
  });
  it("does not block the saved reflection when official options are unavailable", async () => {
    const saved = entry("session");
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(json({ error: "Unavailable" }, 503)));
    render(<><SessionCard session={saved} full /><ResultLinkPicker context={context} session={saved} onSaved={vi.fn()} /></>);
    fireEvent.click(screen.getByRole("button", { name: /Add race result link/ }));
    expect(await screen.findByRole("alert")).toHaveTextContent("Your entry is already saved");
    expect(screen.getByText("Reflection session")).toBeInTheDocument();
  });
});

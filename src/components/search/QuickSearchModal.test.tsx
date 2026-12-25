/** @vitest-environment jsdom */
import React, { useState } from "react";
import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import userEvent from "@testing-library/user-event";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { QuickSearchModal } from "./QuickSearchModal";

const push = vi.hoisted(() => vi.fn());
vi.mock("next/navigation", () => ({ useRouter: () => ({ push }) }));
vi.mock("next/link", () => ({
  default: ({ href, onClick, ...props }: React.ComponentProps<"a">) => (
    <a {...props} href={href} onClick={(event) => {
      event.preventDefault();
      onClick?.(event);
      push(href);
    }} />
  ),
}));

const showModalDescriptor = Object.getOwnPropertyDescriptor(HTMLDialogElement.prototype, "showModal");
const closeDescriptor = Object.getOwnPropertyDescriptor(HTMLDialogElement.prototype, "close");
let showModal: ReturnType<typeof vi.fn>;

beforeEach(() => {
  // jsdom has no modal top layer. Model only the native open/close contract;
  // actual browser inertness and Tab containment still need browser coverage.
  showModal = vi.fn(function (this: HTMLDialogElement) { this.open = true; });
  Object.defineProperty(HTMLDialogElement.prototype, "showModal", { configurable: true, value: showModal });
  Object.defineProperty(HTMLDialogElement.prototype, "close", { configurable: true, value: function (this: HTMLDialogElement) {
    this.open = false;
    this.dispatchEvent(new Event("close"));
  } });
});

afterEach(() => {
  vi.unstubAllGlobals();
  vi.restoreAllMocks();
  push.mockReset();
  if (showModalDescriptor) Object.defineProperty(HTMLDialogElement.prototype, "showModal", showModalDescriptor);
  else Reflect.deleteProperty(HTMLDialogElement.prototype, "showModal");
  if (closeDescriptor) Object.defineProperty(HTMLDialogElement.prototype, "close", closeDescriptor);
  else Reflect.deleteProperty(HTMLDialogElement.prototype, "close");
});

const response = (sailors: unknown[] = [], regattas: unknown[] = []) => ({
  ok: true, json: async () => ({ sailors, regattas }),
});
const sailor = { id: "kim", name: "Kimberly Tan", handle: "kimberly", sailNumber: "115", nationality: "SGP", club: "CSC" };
const regatta = { id: "cup", name: "NSC Cup", href: "/regattas/nsc-cup", date: "2026-08-01", venue: "NSC" };
const deferred = <T,>() => {
  let resolve!: (value: T) => void;
  const promise = new Promise<T>((resolvePromise) => { resolve = resolvePromise; });
  return { promise, resolve };
};

function SearchTrigger({ onClose }: { onClose?: () => void }) {
  const [open, setOpen] = useState(false);
  return <>
    <button onClick={() => setOpen(true)}>Open search</button>
    <button>Background action</button>
    {open && <QuickSearchModal isOpen onClose={() => { onClose?.(); setOpen(false); }} />}
  </>;
}

describe("quick search sailor labels", () => {
  it("shows the recorded Indian nationality for both Krishna matches and links to the right profile", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([
      { id: "krishna", name: "Krishna Venkitachalam Ramakrishnan", handle: "krishna-venkitachalam-ramakrishnan-94z5qb6", sailNumber: "1639", nationality: "IND", club: "YAI" },
      { id: "shreya", name: "Shreya Krishna Lakshminarayanan", handle: "shreya-krishna", sailNumber: "1632", nationality: "IND", club: "YAI" },
    ])));
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "krish" } });
    expect(await screen.findByText("IND 1639")).toBeInTheDocument();
    expect(screen.getByText("IND 1632")).toBeInTheDocument();
    expect(screen.queryByText("SGP 1639")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Krishna Venkitachalam Ramakrishnan/ })).toHaveAttribute("href", "/sailors/krishna-venkitachalam-ramakrishnan-94z5qb6");
    fireEvent.keyDown(screen.getByRole("searchbox"), { key: "Enter" });
    expect(push).toHaveBeenCalledWith("/sailors/krishna-venkitachalam-ramakrishnan-94z5qb6");
  });

  it("keeps international prefixes and hides placeholder sail numbers", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([
      { id: "nz", name: "New Zealand sailor", handle: "nz", sailNumber: "NZL 4818", nationality: "NZL", club: "Club" },
      { id: "empty", name: "Board sailor", handle: "board", sailNumber: "NONE4", nationality: "SGP", boardNumber: "29", club: "Club" },
    ])));
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "sailor" } });
    expect(await screen.findByText("NZL 4818")).toBeInTheDocument();
    expect(screen.getByText("Board 29")).toBeInTheDocument();
    expect(screen.queryByText(/SGP NZL|NONE4/)).not.toBeInTheDocument();
  });

  it("hides empty and placeholder club labels", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([
      { id: "mikaela", name: "Mikaela Tolia", handle: "mikaela-tolia", sailNumber: "1", nationality: "SGP", club: "N/A" },
      { id: "blank", name: "Blank Club", handle: "blank-club", sailNumber: "2", nationality: "SGP", club: "" },
      { id: "csc", name: "Club Sailor", handle: "club-sailor", sailNumber: "3", nationality: "SGP", club: "CSC" },
    ])));
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "sailor" } });
    expect(await screen.findByText("Mikaela Tolia")).toBeInTheDocument();
    expect(screen.queryByText("N/A")).not.toBeInTheDocument();
    expect(screen.queryByText("Club not listed")).not.toBeInTheDocument();
    expect(screen.getByText("CSC")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Close search" })).toHaveTextContent("Close");
  });
});

describe("quick search modal and keyboard navigation", () => {
  it("uses showModal, focuses search, and returns focus after Escape and native cancel", async () => {
    const user = userEvent.setup();
    const onClose = vi.fn();
    render(<SearchTrigger onClose={onClose} />);
    const trigger = screen.getByRole("button", { name: "Open search" });
    await user.click(trigger);
    expect(showModal).toHaveBeenCalledOnce();
    expect(screen.getByRole("dialog")).toHaveAttribute("open");
    expect(screen.getByRole("dialog")).toHaveAttribute("closedby", "any");
    expect(screen.getByRole("searchbox")).toHaveFocus();
    await user.keyboard("{Escape}");
    expect(onClose).toHaveBeenCalledOnce();
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();
    expect(trigger).toHaveFocus();
    await user.click(trigger);
    fireEvent(screen.getByRole("dialog"), new Event("cancel", { cancelable: true }));
    expect(onClose).toHaveBeenCalledTimes(2);
    expect(trigger).toHaveFocus();
  });

  it("returns focus after explicit close, backdrop dismissal, and parent-driven unmount", async () => {
    const user = userEvent.setup();
    render(<SearchTrigger />);
    const trigger = screen.getByRole("button", { name: "Open search" });
    await user.click(trigger);
    await user.click(screen.getByRole("button", { name: "Close search" }));
    expect(trigger).toHaveFocus();
    await user.click(trigger);
    const dialog = screen.getByRole("dialog");
    vi.spyOn(dialog, "getBoundingClientRect").mockReturnValue({ top: 20, bottom: 100, left: 20, right: 100 } as DOMRect);
    fireEvent.click(screen.getByRole("searchbox"));
    expect(dialog).toHaveAttribute("open");
    fireEvent.click(dialog, { clientX: 5, clientY: 5 });
    expect(trigger).toHaveFocus();
    expect(screen.queryByRole("dialog")).not.toBeInTheDocument();

    const view = render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    expect(screen.getByRole("searchbox")).toHaveFocus();
    view.unmount();
    await waitFor(() => expect(trigger).toHaveFocus());
  });

  it("returns focus for an externally closed controlled dialog and preserves focus in StrictMode", async () => {
    const trigger = document.createElement("button");
    document.body.appendChild(trigger);
    trigger.focus();
    const view = render(<React.StrictMode><QuickSearchModal isOpen onClose={vi.fn()} /></React.StrictMode>);
    await act(async () => {});
    expect(screen.getByRole("searchbox")).toHaveFocus();
    view.rerender(<React.StrictMode><QuickSearchModal isOpen={false} onClose={vi.fn()} /></React.StrictMode>);
    await waitFor(() => expect(trigger).toHaveFocus());
    view.unmount();
    trigger.remove();
  });

  it("moves actual link focus with arrows, wraps across result groups and opens the focused result", async () => {
    const user = userEvent.setup();
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([sailor], [regatta])));
    render(<SearchTrigger />);
    await user.click(screen.getByRole("button", { name: "Open search" }));
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "cup" } });
    const eventLink = await screen.findByRole("link", { name: /NSC Cup/ });
    const sailorLink = screen.getByRole("link", { name: /Kimberly Tan/ });
    expect(screen.getByRole("status")).toHaveTextContent("2 quick results");
    expect(screen.getByRole("searchbox")).toHaveAccessibleDescription(/Tap a result|focus results/);
    await user.keyboard("{ArrowDown}");
    expect(eventLink).toHaveFocus();
    await user.keyboard("{ArrowDown}");
    expect(sailorLink).toHaveFocus();
    await user.keyboard("{ArrowDown}");
    expect(eventLink).toHaveFocus();
    await user.keyboard("{ArrowUp}");
    expect(sailorLink).toHaveFocus();
    await user.keyboard("{Enter}");
    expect(push).toHaveBeenCalledWith("/sailors/kimberly");
    expect(screen.getByRole("button", { name: "Open search" })).toHaveFocus();
  });

  it("preserves regatta discovery when opening all results", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([], [regatta])));
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: " NSC Cup " } });
    expect(await screen.findByRole("link", { name: /NSC Cup/ })).toHaveAttribute("href", "/regattas/nsc-cup");
    const broadLink = screen.getByRole("link", { name: "See all sailors and regattas" });
    expect(broadLink).toHaveAttribute("href", "/search?q=NSC%20Cup");
    fireEvent.click(broadLink);
    expect(push).toHaveBeenCalledWith("/search?q=NSC%20Cup");
  });
});

describe("quick search recovery", () => {
  it("separates idle, loading and successful empty state, and makes no-match Enter open full search", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response()));
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    const input = screen.getByRole("searchbox");
    expect(screen.getByRole("status")).toHaveTextContent(/Search by sailor name/);
    fireEvent.change(input, { target: { value: "no event" } });
    expect(screen.getByRole("status")).toHaveTextContent("Searching sailors and regattas");
    expect(screen.queryByText(/No quick results/)).not.toBeInTheDocument();
    expect(await screen.findByText(/No quick results for “no event”/)).toBeInTheDocument();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "See all sailors and regattas" })).toHaveAttribute("href", "/search?q=no%20event");
    fireEvent.keyDown(input, { key: "ArrowUp" });
    expect(input).toHaveFocus();
    fireEvent.keyDown(input, { key: "Enter" });
    expect(push).toHaveBeenCalledWith("/search?q=no%20event");
  });

  it.each(["http", "network", "invalid"])("shows a truthful %s failure and recovers via visible retry", async (failure) => {
    const fetchMock = vi.fn();
    if (failure === "http") fetchMock.mockResolvedValueOnce({ ok: false });
    else if (failure === "network") fetchMock.mockRejectedValueOnce(new Error("offline"));
    else fetchMock.mockResolvedValueOnce({ ok: true, json: async () => ({ error: "Unavailable", sailors: [], regattas: [] }) });
    fetchMock.mockResolvedValueOnce(response([sailor]));
    vi.stubGlobal("fetch", fetchMock);
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    expect(await screen.findByRole("alert")).toHaveTextContent("Search is temporarily unavailable");
    expect(screen.queryByText(/No quick results/)).not.toBeInTheDocument();
    expect(screen.getByRole("searchbox")).toHaveValue("Kimberly");
    fireEvent.click(screen.getByRole("button", { name: "Try again" }));
    expect(screen.getByRole("status")).toHaveTextContent("Searching sailors and regattas");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it("clears old-query matches immediately and does not suggest no match when the new query fails", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValueOnce(response([sailor])).mockResolvedValueOnce({ ok: false }));
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "Kimberly" } });
    await screen.findByRole("link", { name: /Kimberly Tan/ });
    fireEvent.change(input, { target: { value: "another" } });
    expect(screen.queryByRole("link", { name: /Kimberly Tan/ })).not.toBeInTheDocument();
    expect(screen.queryByText(/No quick results/)).not.toBeInTheDocument();
    await screen.findByRole("alert");
    fireEvent.keyDown(input, { key: "Enter" });
    expect(push).toHaveBeenCalledWith("/search?q=another");
  });

  it("ignores a late old-query JSON response even when fetch does not honor abort", async () => {
    const oldJson = deferred<{ sailors: unknown[]; regattas: unknown[] }>();
    const fetchMock = vi.fn().mockResolvedValueOnce({ ok: true, json: () => oldJson.promise }).mockResolvedValueOnce(response([], [regatta]));
    vi.stubGlobal("fetch", fetchMock);
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "old" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const oldSignal = fetchMock.mock.calls[0][1].signal as AbortSignal;
    fireEvent.change(input, { target: { value: "cup" } });
    expect(oldSignal.aborted).toBe(true);
    await screen.findByRole("link", { name: /NSC Cup/ });
    await act(async () => { oldJson.resolve({ sailors: [sailor], regattas: [] }); });
    expect(screen.queryByRole("link", { name: /Kimberly Tan/ })).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: /NSC Cup/ })).toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent("1 quick result for “cup”");
  });

  it("ignores stale failures while the newer query remains loading, with Enter using the current query", async () => {
    const oldJson = deferred<{ error: string }>();
    const pending = deferred<ReturnType<typeof response>>();
    const fetchMock = vi.fn().mockResolvedValueOnce({ ok: true, json: () => oldJson.promise }).mockReturnValueOnce(pending.promise);
    vi.stubGlobal("fetch", fetchMock);
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "old" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    fireEvent.change(input, { target: { value: "NSC Cup" } });
    await act(async () => { oldJson.resolve({ error: "Unavailable" }); });
    expect(screen.getByRole("status")).toHaveTextContent("Searching sailors and regattas");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.queryByText(/No quick results/)).not.toBeInTheDocument();
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    fireEvent.keyDown(input, { key: "Enter" });
    expect(push).toHaveBeenCalledWith("/search?q=NSC%20Cup");
    expect((fetchMock.mock.calls[1][1].signal as AbortSignal).aborted).toBe(true);
    await act(async () => { pending.resolve(response([sailor])); });
    expect(screen.queryByRole("link", { name: /Kimberly Tan/ })).not.toBeInTheDocument();
  });

  it("does not abort or restart the same trimmed query and cancels on clear and close", async () => {
    const pending = deferred<ReturnType<typeof response>>();
    const fetchMock = vi.fn().mockReturnValue(pending.promise);
    vi.stubGlobal("fetch", fetchMock);
    render(<QuickSearchModal isOpen onClose={vi.fn()} />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "cup" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const signal = fetchMock.mock.calls[0][1].signal as AbortSignal;
    fireEvent.change(input, { target: { value: " cup " } });
    expect(signal.aborted).toBe(false);
    fireEvent.click(screen.getByRole("button", { name: "Clear query" }));
    expect(signal.aborted).toBe(true);
    await act(async () => { pending.resolve(response([sailor])); });
    expect(screen.getByRole("status")).toHaveTextContent(/Search by sailor name/);
    expect(screen.queryByRole("link", { name: /Kimberly Tan/ })).not.toBeInTheDocument();
    fireEvent.change(input, { target: { value: "cup" } });
    fireEvent.click(screen.getByRole("button", { name: "Close search" }));
    await new Promise((resolve) => setTimeout(resolve, 220));
    expect(fetchMock).toHaveBeenCalledTimes(1);
  });
});

/** @vitest-environment jsdom */
import { act, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, describe, expect, it, vi } from "vitest";
import { ClaimProfileSearch } from "./ClaimProfileSearch";
import { trackClientUsage } from "@/lib/clientUsage";

vi.mock("@/lib/clientUsage", () => ({ trackClientUsage: vi.fn() }));

afterEach(() => {
  vi.unstubAllGlobals();
  vi.useRealTimers();
  vi.clearAllMocks();
});

const sailor = { id: "kim", name: "Kimberly Tan", handle: "kimberly", sailNumber: "SGP 115", club: "CSC" };
const response = (sailors: unknown[] = []) => ({ ok: true, json: async () => ({ sailors }) });
const deferred = <T,>() => {
  let resolve!: (value: T) => void;
  const promise = new Promise<T>((resolvePromise) => { resolve = resolvePromise; });
  return { promise, resolve };
};

describe("claim profile search", () => {
  it("records search, result and selected-match stages without the search or sailor data", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([sailor])));
    render(<ClaimProfileSearch claimRef="fixture-campaign" />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    const link = await screen.findByRole("link", { name: /Kimberly Tan/ });
    fireEvent.click(link);
    expect(trackClientUsage).toHaveBeenCalledWith("claim_search", "/claim-flow", { ref: "fixture-campaign" });
    expect(trackClientUsage).toHaveBeenCalledWith("claim_search_result", "/claim-flow", { status: "success", matched: true, ref: "fixture-campaign" });
    expect(trackClientUsage).toHaveBeenCalledWith("claim_match_select", "/claim-flow", { ref: "fixture-campaign" });
    expect(JSON.stringify(vi.mocked(trackClientUsage).mock.calls)).not.toMatch(/Kimberly|SGP 115|CSC/);
  });

  it("stays idle below two characters and separates loading from successful empty results", async () => {
    const fetchMock = vi.fn().mockResolvedValue(response());
    vi.stubGlobal("fetch", fetchMock);
    render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox", { name: "Search sailor profile to claim" });
    expect(screen.getByRole("status")).toHaveTextContent("Enter at least two characters");
    fireEvent.change(input, { target: { value: "k" } });
    expect(fetchMock).not.toHaveBeenCalled();
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
    fireEvent.change(input, { target: { value: " no profile " } });
    expect(screen.getByRole("status")).toHaveTextContent("Searching profiles");
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
    expect(await screen.findByText("No matching profile found for this search.")).toBeInTheDocument();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Browse the full directory" })).toHaveAttribute("href", "/sailors?q=no%20profile");
    expect(screen.getByRole("link", { name: "support about a missing profile" })).toHaveAttribute("href", "/support");
    expect(screen.queryByRole("link", { name: /create an account/i })).not.toBeInTheDocument();
    expect(screen.getByText(/Creating an account does not create a sailor profile/)).toBeInTheDocument();
    expect(screen.queryByText(/start a new logbook/)).not.toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledWith("/api/search?type=sailors&limit=6&q=no%20profile", expect.objectContaining({ signal: expect.any(AbortSignal) }));
  });

  it("renders matching profiles with claim links and announces the result count", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([sailor, { id: "other", name: "ILCA sailor", handle: "ilca sailor", sailNumberIlca4: "224245" }])));
    render(<ClaimProfileSearch />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "sailor" } });
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toHaveAttribute("href", "/sailors/kimberly?claim=1");
    expect(screen.getByRole("link", { name: /ILCA sailor/ })).toHaveAttribute("href", "/sailors/ilca%20sailor?claim=1");
    expect(screen.getByText("224245")).toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent("2 matching profiles found");
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
  });

  it("preserves a bounded campaign as data on encoded profile links, not in the search request", async () => {
    const fetchMock = vi.fn().mockResolvedValue(response([{ ...sailor, handle: "kim/lee?claim=0#profile" }]));
    vi.stubGlobal("fetch", fetchMock);
    const ref = " club &claim=0&next=https://elsewhere.test/#invite ";
    render(<ClaimProfileSearch claimRef={ref} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    const link = await screen.findByRole("link", { name: /Kimberly Tan/ });
    expect(link).toHaveAttribute("href", `/sailors/kim%2Flee%3Fclaim%3D0%23profile?claim=1&ref=${encodeURIComponent(ref.trim())}`);
    const selected = new URL(link.getAttribute("href")!, "https://sailorpath.test");
    expect(selected.searchParams.get("claim")).toBe("1");
    expect([...selected.searchParams.keys()]).toEqual(["claim", "ref"]);
    expect(selected.hash).toBe("");
    expect(fetchMock).toHaveBeenCalledWith("/api/search?type=sailors&limit=6&q=Kimberly", expect.objectContaining({ signal: expect.any(AbortSignal) }));
  });

  it("caps campaign refs in result links at 80 characters", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([sailor])));
    render(<ClaimProfileSearch claimRef={` ${"c".repeat(100)} `} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toHaveAttribute("href", `/sailors/kimberly?claim=1&ref=${"c".repeat(80)}`);
  });

  it.each([null, "", "  "])("omits an empty campaign from result links: %j", async (claimRef) => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(response([sailor])));
    render(<ClaimProfileSearch claimRef={claimRef} />);
    fireEvent.change(screen.getByRole("searchbox"), { target: { value: "Kimberly" } });
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toHaveAttribute("href", "/sailors/kimberly?claim=1");
  });

  it("debounces a valid query for 220ms and cancels the earlier timer", async () => {
    vi.useFakeTimers();
    const fetchMock = vi.fn().mockResolvedValue(response([sailor]));
    vi.stubGlobal("fetch", fetchMock);
    render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "Ki" } });
    await act(async () => { vi.advanceTimersByTime(219); });
    expect(fetchMock).not.toHaveBeenCalled();
    fireEvent.change(input, { target: { value: "Kimberly" } });
    await act(async () => { vi.advanceTimersByTime(219); });
    expect(fetchMock).not.toHaveBeenCalled();
    await act(async () => { vi.advanceTimersByTime(1); });
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(fetchMock.mock.calls[0][0]).toBe("/api/search?type=sailors&limit=6&q=Kimberly");
    expect(screen.getByRole("status")).toHaveTextContent("1 matching profile found");
  });

  it.each(["http", "network", "invalid", "missing sailors", "non-array", "bad json"])("does not claim a profile is absent during a %s failure and retries the same query", async (failure) => {
    const fetchMock = vi.fn();
    if (failure === "http") fetchMock.mockResolvedValueOnce({ ok: false });
    else if (failure === "network") fetchMock.mockRejectedValueOnce(new Error("offline"));
    else if (failure === "missing sailors") fetchMock.mockResolvedValueOnce({ ok: true, json: async () => ({}) });
    else if (failure === "non-array") fetchMock.mockResolvedValueOnce({ ok: true, json: async () => ({ sailors: {} }) });
    else if (failure === "bad json") fetchMock.mockResolvedValueOnce({ ok: true, json: async () => { throw new Error("Invalid JSON"); } });
    else fetchMock.mockResolvedValueOnce({ ok: true, json: async () => ({ error: "Search failed", sailors: [] }) });
    fetchMock.mockResolvedValueOnce(response([sailor]));
    vi.stubGlobal("fetch", fetchMock);
    render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "Kimberly" } });
    expect(await screen.findByRole("alert")).toHaveTextContent("Profile search is temporarily unavailable");
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /missing profile/ })).not.toBeInTheDocument();
    expect(input).toHaveValue("Kimberly");
    fireEvent.click(screen.getByRole("button", { name: "Try again" }));
    expect(input).toHaveFocus();
    expect(screen.getByRole("status")).toHaveTextContent("Searching profiles");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expect(await screen.findByRole("link", { name: /Kimberly Tan/ })).toBeInTheDocument();
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(fetchMock.mock.calls[0][0]).toBe(fetchMock.mock.calls[1][0]);
  });

  it("clears old-query matches and empty messages before fetching a different valid query", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValueOnce(response([sailor])).mockResolvedValueOnce(response()).mockResolvedValueOnce({ ok: false }));
    render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "Kimberly" } });
    await screen.findByRole("link", { name: /Kimberly Tan/ });
    fireEvent.change(input, { target: { value: "missing" } });
    expect(screen.queryByRole("link", { name: /Kimberly Tan/ })).not.toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent("Searching profiles");
    await screen.findByText("No matching profile found for this search.");
    fireEvent.change(input, { target: { value: "another" } });
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /missing profile/ })).not.toBeInTheDocument();
    await screen.findByRole("alert");
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
  });

  it("ignores an old-query response after a newer query succeeds even if abort is ignored", async () => {
    const oldJson = deferred<{ sailors: unknown[] }>();
    const fetchMock = vi.fn().mockResolvedValueOnce({ ok: true, json: () => oldJson.promise }).mockResolvedValueOnce(response([sailor]));
    vi.stubGlobal("fetch", fetchMock);
    render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "old" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const signal = fetchMock.mock.calls[0][1].signal as AbortSignal;
    fireEvent.change(input, { target: { value: "Kimberly" } });
    expect(signal.aborted).toBe(true);
    await screen.findByRole("link", { name: /Kimberly Tan/ });
    await act(async () => { oldJson.resolve({ sailors: [] }); });
    expect(screen.getByRole("link", { name: /Kimberly Tan/ })).toBeInTheDocument();
    expect(screen.getByRole("status")).toHaveTextContent("1 matching profile found");
    expect(screen.queryByText(/No matching profile/)).not.toBeInTheDocument();
  });

  it("ignores stale failures without ending the newer query's loading state", async () => {
    const oldJson = deferred<{ sailors: unknown[]; error?: string }>();
    const latest = deferred<ReturnType<typeof response>>();
    const fetchMock = vi.fn().mockResolvedValueOnce({ ok: true, json: () => oldJson.promise }).mockReturnValueOnce(latest.promise);
    vi.stubGlobal("fetch", fetchMock);
    render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "old" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    fireEvent.change(input, { target: { value: "Kimberly" } });
    await act(async () => { oldJson.resolve({ sailors: [], error: "Unavailable" }); });
    expect(screen.getByRole("status")).toHaveTextContent("Searching profiles");
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    await act(async () => { latest.resolve(response([sailor])); });
    expect(screen.getByRole("link", { name: /Kimberly Tan/ })).toBeInTheDocument();
  });

  it("does not abort the same trimmed query and cancels on a short query and unmount", async () => {
    const pending = deferred<ReturnType<typeof response>>();
    const fetchMock = vi.fn().mockReturnValue(pending.promise);
    vi.stubGlobal("fetch", fetchMock);
    const view = render(<ClaimProfileSearch />);
    const input = screen.getByRole("searchbox");
    fireEvent.change(input, { target: { value: "Kimberly" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const signal = fetchMock.mock.calls[0][1].signal as AbortSignal;
    fireEvent.change(input, { target: { value: " Kimberly " } });
    expect(signal.aborted).toBe(false);
    fireEvent.change(input, { target: { value: "k" } });
    expect(signal.aborted).toBe(true);
    await act(async () => { pending.resolve(response([sailor])); });
    expect(screen.getByRole("status")).toHaveTextContent("Enter at least two characters");
    expect(screen.queryByRole("link", { name: /Kimberly Tan/ })).not.toBeInTheDocument();
    fireEvent.change(input, { target: { value: "Kimberly" } });
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(2));
    const latestSignal = fetchMock.mock.calls[1][1].signal as AbortSignal;
    view.unmount();
    expect(latestSignal.aborted).toBe(true);
  });
});

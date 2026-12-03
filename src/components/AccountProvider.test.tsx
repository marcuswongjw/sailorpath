/** @vitest-environment jsdom */
import { Activity, useLayoutEffect } from "react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { act, render, screen, waitFor } from "@testing-library/react";
import { AccountProvider, useAccount } from "./AccountProvider";
import { createBrowserSupabase } from "@/lib/supabase/browser";

const router = vi.hoisted(() => ({ replace: vi.fn(), refresh: vi.fn() }));
vi.mock("next/navigation", () => ({ useRouter: () => router }));
vi.mock("@/lib/supabase/browser", () => ({ createBrowserSupabase: vi.fn() }));

// Auth identity is the user ID, not email or the event name.
const userA = { id: "b38b4d34-e751-48fd-bbfa-98420587af04", email: "admin@example.invalid" };
const userB = { id: "a38b4d34-e751-48fd-bbfa-98420587af05", email: "sailor@example.invalid" };
const accountA = {
  email: userA.email,
  user: { id: userA.id },
  role: "superadmin",
  isSuperadmin: true,
  owned: [{ id: "owned-A", name: "Private A", handle: "private-a" }],
};
const accountB = {
  email: userB.email,
  user: { id: userB.id },
  role: "sailor",
  isSuperadmin: false,
  owned: [{ id: "owned-B", name: "Private B", handle: "private-b" }],
};
const json = (body: unknown, status = 200) => new Response(JSON.stringify(body), { status });
function deferred<T>() {
  let resolve!: (value: T) => void;
  const promise = new Promise<T>((done) => { resolve = done; });
  return { promise, resolve };
}

let account!: ReturnType<typeof useAccount>;
function Consumer() {
  const current = useAccount();
  useLayoutEffect(() => { account = current; }, [current]);
  return <div data-testid="ready">{current.ready ? "yes" : "no"}</div>;
}
function expectAccount(expected: typeof accountA | typeof accountB) {
  expect(account.email).toBe(expected.email);
  expect(account.role).toBe(expected.role);
  expect(account.isSuperadmin).toBe(expected.isSuperadmin);
  expect(account.owned).toEqual(expected.owned);
}
function expectCleared(email: string | null = null) {
  expect(account.email).toBe(email);
  expect(account.role).toBeNull();
  expect(account.isSuperadmin).toBe(false);
  expect(account.owned).toEqual([]);
}

describe("AccountProvider", () => {
  let authCallback: ((event: string, session: { user: typeof userA } | null) => void) | undefined;
  let getSession: ReturnType<typeof vi.fn>;
  let subscribe: ReturnType<typeof vi.fn>;
  let unsubscribe: ReturnType<typeof vi.fn>;
  let signOut: ReturnType<typeof vi.fn>;
  let fetchMock: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    vi.clearAllMocks();
    authCallback = undefined;
    document.cookie = "sb-auth-token=test-session; path=/";
    localStorage.clear();
    getSession = vi.fn().mockResolvedValue({ data: { session: { user: userA } } });
    unsubscribe = vi.fn();
    subscribe = vi.fn().mockImplementation((cb) => {
      authCallback = cb;
      return { data: { subscription: { unsubscribe } } };
    });
    signOut = vi.fn().mockResolvedValue({ error: null });
    vi.mocked(createBrowserSupabase).mockReturnValue({
      auth: { getSession, onAuthStateChange: subscribe, signOut },
    } as unknown as ReturnType<typeof createBrowserSupabase>);
    fetchMock = vi.fn().mockResolvedValue(json(accountA));
    vi.stubGlobal("fetch", fetchMock);
  });

  afterEach(() => {
    vi.useRealTimers();
    vi.restoreAllMocks();
    vi.unstubAllGlobals();
  });

  function mount() {
    return render(<AccountProvider><Consumer /></AccountProvider>);
  }
  async function mountLoaded() {
    const view = mount();
    await waitFor(() => {
      expectAccount(accountA);
      expect(subscribe).toHaveBeenCalledTimes(1);
    });
    return view;
  }
  async function emit(event: string, user: typeof userA | null) {
    await act(async () => { authCallback!(event, user ? { user } : null); });
  }
  function beginRefresh() {
    let pending!: Promise<void>;
    act(() => { pending = account.refresh(); });
    return pending;
  }
  function signalForCall(index: number): AbortSignal {
    return fetchMock.mock.calls[index][1].signal;
  }

  it("loads superadmin role and owned sailors on 200 OK from /api/account", async () => {
    await mountLoaded();
    expect(screen.getByTestId("ready")).toHaveTextContent("yes");
    expect(fetchMock).toHaveBeenCalledWith("/api/account", expect.objectContaining({ credentials: "include" }));
  });

  it("preserves identity, role and ownership on same-user 503 revalidation", async () => {
    await mountLoaded();
    fetchMock.mockResolvedValueOnce(json({ error: "Unavailable" }, 503));
    await emit("USER_UPDATED", userA);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expectAccount(accountA);
  });

  it("preserves same-user state when revalidation fails offline", async () => {
    await mountLoaded();
    fetchMock.mockRejectedValueOnce(new Error("offline"));
    await act(async () => { await account.refresh(); });
    expectAccount(accountA);
  });

  it("preserves same-user state on timeout and ignores a response settling after abort", async () => {
    await mountLoaded();
    vi.useFakeTimers();
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    const refresh = beginRefresh();
    await act(async () => { vi.advanceTimersByTime(10_000); });
    expect(signalForCall(1).aborted).toBe(true);
    await act(async () => {
      delayed.resolve(json({ ...accountA, role: "sailor", isSuperadmin: false, owned: [] }));
      await refresh;
    });
    expectAccount(accountA);
    expect(vi.getTimerCount()).toBe(0);
  });

  it("clears ownership and privileges on an explicit same-user 401 without dropping auth email", async () => {
    await mountLoaded();
    fetchMock.mockResolvedValueOnce(json({ error: "Unauthorized" }, 401));
    await emit("TOKEN_REFRESHED", userA);
    expectCleared(userA.email);
  });

  it("clears the former identity synchronously on a user-ID switch even when the new load returns 503", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    // Deliberately reuse the email: only the actual auth ID identifies a switch.
    const differentUser = { ...userB, email: userA.email };
    act(() => { authCallback!("SIGNED_IN", { user: differentUser }); });
    expectCleared(userA.email);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    await act(async () => { delayed.resolve(json({ error: "Unavailable" }, 503)); });
    expectCleared(userA.email);
  });

  it("ignores account A's delayed refresh after account B has loaded", async () => {
    await mountLoaded();
    vi.useFakeTimers();
    // This mock intentionally ignores AbortSignal so the epoch guard is tested.
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise).mockResolvedValueOnce(json(accountB));
    const refresh = beginRefresh();
    await emit("SIGNED_IN", userB);
    expectAccount(accountB);
    expect(signalForCall(1).aborted).toBe(true);
    expect(vi.getTimerCount()).toBe(0);
    await act(async () => { delayed.resolve(json(accountA)); await refresh; });
    expectAccount(accountB);
  });

  it("ignores an old response body already being parsed when the auth identity changes", async () => {
    await mountLoaded();
    const body = deferred<typeof accountA>();
    const parse = vi.fn().mockReturnValue(body.promise);
    fetchMock.mockResolvedValueOnce({ ok: true, status: 200, json: parse }).mockResolvedValueOnce(json(accountB));
    const refresh = beginRefresh();
    await waitFor(() => expect(parse).toHaveBeenCalledTimes(1));
    await emit("SIGNED_IN", userB);
    await act(async () => { body.resolve(accountA); await refresh; });
    expectAccount(accountB);
  });

  it("keeps the newer same-user refresh when an older success arrives last", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    const newer = { ...accountA, owned: [{ id: "new-claim", name: "New claim", handle: "new-claim" }] };
    fetchMock.mockReturnValueOnce(delayed.promise).mockResolvedValueOnce(json(newer));
    const olderRefresh = beginRefresh();
    await act(async () => { await account.refresh(); });
    expect(signalForCall(1).aborted).toBe(true);
    await act(async () => { delayed.resolve(json(accountA)); await olderRefresh; });
    expectAccount(newer);
  });

  it("does not let an older same-user 401 clear a newer successful refresh", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise).mockResolvedValueOnce(json(accountA));
    const olderRefresh = beginRefresh();
    await act(async () => { await account.refresh(); });
    await act(async () => { delayed.resolve(json({ error: "Unauthorized" }, 401)); await olderRefresh; });
    expectAccount(accountA);
  });

  it("ignores a delayed refresh after an auth SIGNED_OUT event", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    const refresh = beginRefresh();
    await emit("SIGNED_OUT", null);
    expectCleared();
    expect(signalForCall(1).aborted).toBe(true);
    await act(async () => { delayed.resolve(json(accountA)); await refresh; });
    expectCleared();
  });

  it("retires account work as soon as confirmed explicit logout begins, not after signOut settles", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    const logout = deferred<{ error: null }>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    signOut.mockReturnValueOnce(logout.promise);
    const refresh = beginRefresh();
    let logoutPromise!: Promise<void>;
    act(() => { logoutPromise = account.signOut(); });
    await waitFor(() => expect(signOut).toHaveBeenCalledTimes(1));
    expectCleared();
    expect(signalForCall(1).aborted).toBe(true);
    await act(async () => { delayed.resolve(json(accountA)); await refresh; });
    expectCleared();
    // Auth callbacks during explicit logout must not start another account load.
    await emit("TOKEN_REFRESHED", userA);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    await act(async () => { logout.resolve({ error: null }); await logoutPromise; });
    expectCleared();
    expect(router.replace).toHaveBeenCalledWith("/");
    expect(router.refresh).toHaveBeenCalledTimes(1);
  });

  it("ignores a pre-logout response that arrives after explicit signOut completes", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    const refresh = beginRefresh();
    await act(async () => { await account.signOut(); });
    await act(async () => { delayed.resolve(json(accountA)); await refresh; });
    expectCleared();
  });

  it("preserves the cancellable logout guard, retirement event and device-draft cleanup", async () => {
    await mountLoaded();
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    const refresh = beginRefresh();
    const draftKey = `sailorpath:private-logbook:v1:${userA.id}:new`;
    localStorage.setItem(draftKey, "private draft");
    localStorage.setItem("unrelated", "keep");
    const block = (event: Event) => event.preventDefault();
    const retired = vi.fn();
    window.addEventListener("sailorpath:logbook-before-logout", block);
    window.addEventListener("sailorpath:logbook-logout", retired);
    try {
      await act(async () => { await account.signOut(); });
      expect(signOut).not.toHaveBeenCalled();
      expect(router.replace).not.toHaveBeenCalled();
      expect(retired).not.toHaveBeenCalled();
      expect(localStorage.getItem(draftKey)).toBe("private draft");
      expect(signalForCall(1).aborted).toBe(false);
      expectAccount(accountA);
      window.removeEventListener("sailorpath:logbook-before-logout", block);
      await act(async () => { await account.signOut(); });
      expect(retired).toHaveBeenCalledTimes(1);
      expect(localStorage.getItem(draftKey)).toBeNull();
      expect(localStorage.getItem("unrelated")).toBe("keep");
      expect(signalForCall(1).aborted).toBe(true);
      await act(async () => { delayed.resolve(json(accountA)); await refresh; });
      expectCleared();
    } finally {
      window.removeEventListener("sailorpath:logbook-before-logout", block);
      window.removeEventListener("sailorpath:logbook-logout", retired);
    }
  });

  it("observes identity changes while the initial account request is still pending", async () => {
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise).mockResolvedValueOnce(json(accountB));
    mount();
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    expect(subscribe).toHaveBeenCalledTimes(1);
    await emit("SIGNED_IN", userB);
    expectAccount(accountB);
    await act(async () => { delayed.resolve(json(accountA)); });
    expectAccount(accountB);
  });

  it("aborts initial account loading and cleans up its listener without installing one after unmount", async () => {
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    const view = mount();
    await waitFor(() => expect(fetchMock).toHaveBeenCalledTimes(1));
    const subscriptionsBeforeCleanup = subscribe.mock.calls.length;
    const retainedCallback = authCallback;
    view.unmount();
    expect(signalForCall(0).aborted).toBe(true);
    expect(unsubscribe).toHaveBeenCalledTimes(subscriptionsBeforeCleanup);
    await act(async () => { delayed.resolve(json(accountA)); });
    expect(subscribe).toHaveBeenCalledTimes(subscriptionsBeforeCleanup);
    const retired = vi.fn();
    window.addEventListener("sailorpath:logbook-logout", retired);
    const draftKey = `sailorpath:private-logbook:v1:${userA.id}:new`;
    localStorage.setItem(draftKey, "keep after cleanup");
    try {
      await act(async () => { retainedCallback?.("SIGNED_IN", { user: userB }); });
      expect(retired).not.toHaveBeenCalled();
      expect(localStorage.getItem(draftKey)).toBe("keep after cleanup");
      expect(fetchMock).toHaveBeenCalledTimes(1);
    } finally {
      window.removeEventListener("sailorpath:logbook-logout", retired);
    }
  });

  it("never installs an auth listener when unmounted during getSession", async () => {
    const session = deferred<{ data: { session: { user: typeof userA } } }>();
    getSession.mockReturnValueOnce(session.promise);
    const view = mount();
    await waitFor(() => expect(getSession).toHaveBeenCalledTimes(1));
    view.unmount();
    await act(async () => { session.resolve({ data: { session: { user: userA } } }); });
    expect(subscribe).not.toHaveBeenCalled();
    expect(fetchMock).not.toHaveBeenCalled();
  });

  it("retires device drafts on an auth identity switch while preserving unrelated storage", async () => {
    await mountLoaded();
    const draftKey = `sailorpath:private-logbook:v1:${userA.id}:new`;
    localStorage.setItem(draftKey, "private draft");
    localStorage.setItem("unrelated", "keep");
    const retired = vi.fn();
    window.addEventListener("sailorpath:logbook-logout", retired);
    try {
      fetchMock.mockResolvedValueOnce(json(accountB));
      await emit("SIGNED_IN", userB);
      expect(retired).toHaveBeenCalledTimes(1);
      expect(localStorage.getItem(draftKey)).toBeNull();
      expect(localStorage.getItem("unrelated")).toBe("keep");
      expectAccount(accountB);
    } finally {
      window.removeEventListener("sailorpath:logbook-logout", retired);
    }
  });

  it("can load a newly signed-in identity after explicit logout has completed", async () => {
    await mountLoaded();
    await act(async () => { await account.signOut(); });
    expectCleared();
    fetchMock.mockResolvedValueOnce(json(accountB));
    await emit("SIGNED_IN", userB);
    expectAccount(accountB);
  });

  it("ignores an initial getSession snapshot settling after explicit logout", async () => {
    const session = deferred<{ data: { session: { user: typeof userA } } }>();
    getSession.mockReturnValueOnce(session.promise);
    mount();
    await waitFor(() => expect(getSession).toHaveBeenCalledTimes(1));
    await act(async () => { await account.signOut(); });
    await act(async () => { session.resolve({ data: { session: { user: userA } } }); });
    expectCleared();
    expect(fetchMock).not.toHaveBeenCalled();
    expect(subscribe).toHaveBeenCalledTimes(1);
  });

  it("clears retained account state when effects resume with a different user and a 503", async () => {
    const tree = (mode: "visible" | "hidden") => (
      <Activity mode={mode}><AccountProvider><Consumer /></AccountProvider></Activity>
    );
    const view = render(tree("visible"));
    await waitFor(() => expectAccount(accountA));
    view.rerender(tree("hidden"));
    expect(unsubscribe).toHaveBeenCalledTimes(1);
    getSession.mockResolvedValueOnce({ data: { session: { user: userB } } });
    fetchMock.mockResolvedValueOnce(json({ error: "Unavailable" }, 503));
    view.rerender(tree("visible"));
    await waitFor(() => {
      expectCleared(userB.email);
      expect(fetchMock).toHaveBeenCalledTimes(2);
      expect(subscribe).toHaveBeenCalledTimes(2);
    });
  });

  it("retires retained identity and private recovery when effects resume without auth cookies", async () => {
    const tree = (mode: "visible" | "hidden") => (
      <Activity mode={mode}><AccountProvider><Consumer /></AccountProvider></Activity>
    );
    const view = render(tree("visible"));
    await waitFor(() => expectAccount(accountA));
    const delayed = deferred<Response>();
    fetchMock.mockReturnValueOnce(delayed.promise);
    const refresh = beginRefresh();
    const draftKey = `sailorpath:private-logbook:v1:${userA.id}:new`;
    localStorage.setItem(draftKey, "private recovery");
    localStorage.setItem("unrelated", "keep");
    const retired = vi.fn();
    window.addEventListener("sailorpath:logbook-logout", retired);
    try {
      view.rerender(tree("hidden"));
      expect(unsubscribe).toHaveBeenCalledTimes(1);
      document.cookie = "sb-auth-token=; max-age=0; path=/";
      view.rerender(tree("visible"));
      await waitFor(() => {
        expectCleared();
        expect(account.ready).toBe(true);
      });
      expect(retired).toHaveBeenCalledTimes(1);
      expect(localStorage.getItem(draftKey)).toBeNull();
      expect(localStorage.getItem("unrelated")).toBe("keep");
      expect(getSession).toHaveBeenCalledTimes(1);
      expect(subscribe).toHaveBeenCalledTimes(1);
      expect(signalForCall(1).aborted).toBe(true);
      await act(async () => { delayed.resolve(json(accountA)); await refresh; });
      expectCleared();
    } finally {
      window.removeEventListener("sailorpath:logbook-logout", retired);
    }
  });

  it("finishes the no-auth-cookie guest path without importing auth or fetching account data", async () => {
    document.cookie = "sb-auth-token=; max-age=0; path=/";
    mount();
    await waitFor(() => expect(screen.getByTestId("ready")).toHaveTextContent("yes"));
    expectCleared();
    expect(createBrowserSupabase).not.toHaveBeenCalled();
    expect(fetchMock).not.toHaveBeenCalled();
  });
});

/** @vitest-environment jsdom */
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { act, render, screen, fireEvent } from "@testing-library/react";
import { renderToString } from "react-dom/server";
import { getIlcaIntakeOptions, IlcaRankingsView } from "./IlcaRankingsView";
import type { IlcaBoatClass, IlcaRankedSailor } from "@/lib/ilcaRanking";

vi.mock("@/lib/clientUsage", () => ({ trackClientUsage: vi.fn() }));

vi.mock("next/link", () => ({
  default: ({
    children,
    href,
    ...rest
  }: {
    children: React.ReactNode;
    href: string;
    [key: string]: unknown;
  }) => {
    const anchorProps = { ...rest };
    delete anchorProps.prefetch;
    return <a href={href} {...anchorProps}>{children}</a>;
  },
}));

const mockSailors: IlcaRankedSailor[] = [
  {
    rank: 1,
    sailorId: "s1",
    name: "Alex Tan",
    handle: "alextan",
    gender: "M",
    birthYear: 2011,
    ageInIntakeYear: 15,
    nationality: "SGP",
    bestThreePoints: [30, 29, 28],
    totalPoints: 87,
    eventScores: [
      {
        regattaId: "reg1",
        regattaName: "Event One",
        date: "2026-02-01",
        place: 1,
        fleetSize: 30,
        points: 30,
        isDns: false,
      },
      {
        regattaId: "reg2",
        regattaName: "Event Two",
        date: "2026-03-01",
        place: 2,
        fleetSize: 30,
        points: 29,
        isDns: false,
      },
      {
        regattaId: "reg3",
        regattaName: "Event Three",
        date: "2026-04-01",
        place: 3,
        fleetSize: 30,
        points: 28,
        isDns: false,
      },
      {
        regattaId: "reg4",
        regattaName: "Event Four",
        date: "2026-05-01",
        place: 4,
        fleetSize: 30,
        points: 27,
        isDns: false,
      },
    ],
  },
];

describe("getIlcaIntakeOptions", () => {
  it("offers the current half and earlier halves, not future periods", () => {
    const october = getIlcaIntakeOptions(new Date("2026-10-17T04:00:00Z"));
    expect(october.map((option) => option.label)).toEqual([
      "Jul – Dec 2026",
      "Jan – Jun 2026",
      "Jul – Dec 2025",
      "Jan – Jun 2025",
      "Jul – Dec 2024",
      "Jan – Jun 2024",
    ]);
    expect(october[0]).toMatchObject({ kind: "january", year: 2027 });
    expect(october.some((option) => option.label.includes("2027"))).toBe(false);

    const march = getIlcaIntakeOptions(new Date("2026-03-15T00:00:00Z"));
    expect(march[0]).toMatchObject({ kind: "july", year: 2026, label: "Jan – Jun 2026" });
    expect(march.some((option) => option.label === "Jul – Dec 2026")).toBe(false);
  });
});

describe("IlcaRankingsView", () => {
  it("renders ILCA 4 standings, exclusion checkboxes, and selection links", () => {
    render(
      <IlcaRankingsView
        initialRanked={mockSailors}
        initialIntakeKind="july"
        initialIntakeYear={2026}
        initialLabel="July 2026"
        initialAsOf="2026-06-30"
      />
    );

    expect(screen.getByText("National standings")).toBeInTheDocument();
    expect(screen.getByText(/Projected National Squad & 2026 Selection Trials/i)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Selection Trials/i })).toBeInTheDocument();
    expect(screen.getByText("Uncheck a regatta to exclude it from Best 3 of 5")).toBeInTheDocument();
    expect(screen.getAllByText("Feb 26").length).toBeGreaterThan(0);
    expect(screen.getAllByText("May 26").length).toBeGreaterThan(0);
    expect(screen.getAllByText("Alex Tan").length).toBeGreaterThanOrEqual(1);
  });

  it("handles regatta exclusion toggle and updates what-if view", () => {
    render(
      <IlcaRankingsView
        initialRanked={mockSailors}
        initialIntakeKind="july"
        initialIntakeYear={2026}
        initialLabel="July 2026"
        initialAsOf="2026-06-30"
      />
    );

    // Desktop checkboxes
    const checkboxes = screen.getAllByRole("checkbox");
    expect(checkboxes.length).toBeGreaterThanOrEqual(1);

    // Uncheck Event One
    fireEvent.click(checkboxes[0]);

    // What-if banner should be visible
    expect(screen.getByText(/What-if scenario · 1 event excluded/i)).toBeInTheDocument();

    // Reset button should appear
    expect(screen.getAllByText("84").length).toBeGreaterThan(0);
    const resetButtons = screen.getAllByRole("button", { name: "Return to current standings" });
    expect(resetButtons.length).toBeGreaterThanOrEqual(1);

    // Click reset
    fireEvent.click(resetButtons[0]);
    expect(screen.queryByText(/What-if scenario/i)).toBeNull();
    expect(screen.getAllByText("87").length).toBeGreaterThan(0);
  });

  it("hides Born when the birth year is unknown", () => {
    render(
      <IlcaRankingsView
        initialRanked={[
          { ...mockSailors[0], birthYear: 2011 },
          {
            ...mockSailors[0],
            sailorId: "s2",
            name: "No Year",
            handle: "no-year",
            birthYear: null,
          },
        ]}
        initialIntakeKind="july"
        initialIntakeYear={2026}
        initialLabel="July 2026"
        initialAsOf="2026-06-30"
      />
    );

    expect(screen.getAllByText(/Born 2011/).length).toBeGreaterThan(0);
    expect(screen.queryByText(/Born —/)).toBeNull();
    expect(screen.queryByText(/Born –/)).toBeNull();
  });
});

function deferred<T>() {
  let resolve!: (value: T) => void;
  let reject!: (reason: unknown) => void;
  const promise = new Promise<T>((resolvePromise, rejectPromise) => {
    resolve = resolvePromise;
    reject = rejectPromise;
  });
  return { promise, resolve, reject };
}

function response(data: unknown, ok = true): Response {
  return { ok, json: vi.fn().mockResolvedValue(data) } as unknown as Response;
}

function boardData(name: string, asOf: string) {
  return {
    asOf,
    ranked: [{
      ...mockSailors[0],
      sailorId: name,
      name,
      handle: name.toLowerCase().replaceAll(" ", "-"),
      eventScores: mockSailors[0].eventScores.map((event) => ({ ...event, date: asOf })),
    }],
  };
}

function initialView(boatClass: IlcaBoatClass = "ILCA 4") {
  return (
    <IlcaRankingsView
      boatClass={boatClass}
      initialRanked={mockSailors}
      initialIntakeKind="july"
      initialIntakeYear={2026}
      initialLabel="July 2026"
      initialAsOf="2026-06-30"
    />
  );
}

function switchPeriod(value: string, boatClass = "ILCA 4") {
  fireEvent.change(screen.getByRole("combobox", { name: `Select ${boatClass} intake period` }), {
    target: { value },
  });
}

function expectBoardBusy(busy: boolean) {
  const boards = screen.getAllByRole("region", { name: /ILCA \d standings for/ });
  expect(boards).toHaveLength(2);
  boards.forEach((board) => expect(board).toHaveAttribute("aria-busy", String(busy)));
}

describe("IlcaRankingsView request consistency", () => {
  const fetchMock = vi.fn<typeof fetch>();

  beforeEach(() => {
    fetchMock.mockReset();
    vi.stubGlobal("fetch", fetchMock);
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("preserves the initial server-rendered snapshot without fetching on mount", () => {
    const html = renderToString(initialView());
    expect(html).toContain("Alex Tan");
    expect(html).toContain("Jan – Jun 2026");
    expect(html).toContain("2026-06-30");

    render(initialView());
    expect(fetchMock).not.toHaveBeenCalled();
    expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jan – Jun 2026 standings · Cutoff 2026-06-30.");
    expectBoardBusy(false);
  });

  it("keeps the latest board, cutoff, period, and exclusions when bodies finish in reverse order", async () => {
    const olderBody = deferred<unknown>();
    const olderResponse = { ok: true, json: vi.fn(() => olderBody.promise) } as unknown as Response;
    const newer = deferred<Response>();
    fetchMock.mockResolvedValueOnce(olderResponse).mockImplementationOnce(() => newer.promise);
    render(initialView());

    await act(async () => { switchPeriod("january|2026"); });
    expect(olderResponse.json).toHaveBeenCalledOnce();
    const olderSignal = fetchMock.mock.calls[0][1]?.signal;
    switchPeriod("july|2025");
    expect(olderSignal?.aborted).toBe(true);
    expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Updating standings for Jan – Jun 2025");
    expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jan – Jun 2026 standings (cutoff 2026-06-30)");
    expectBoardBusy(true);

    await act(async () => { newer.resolve(response(boardData("Latest Sailor", "2025-06-30"))); });
    fireEvent.click(screen.getAllByRole("checkbox")[0]);
    expect(screen.getByText(/What-if scenario · 1 event excluded/)).toBeInTheDocument();

    await act(async () => { olderBody.resolve(boardData("Superseded Sailor", "2025-12-31")); });
    expect(screen.getByRole("combobox", { name: "Select ILCA 4 intake period" })).toHaveValue("july|2025");
    expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jan – Jun 2025 standings · Cutoff 2025-06-30.");
    expect(screen.getAllByText("Latest Sailor")).toHaveLength(2);
    expect(screen.queryByText("Superseded Sailor")).not.toBeInTheDocument();
    expect(screen.queryByText("Alex Tan")).not.toBeInTheDocument();
    expect(screen.getByText(/What-if scenario · 1 event excluded/)).toBeInTheDocument();
    expect(screen.getAllByRole("checkbox")[0]).not.toBeChecked();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expectBoardBusy(false);
  });

  it.each(["unavailable", "HTTP error", "missing cutoff"])(
    "retains and honestly labels the previous board after a failed switch (%s)",
    async (failure) => {
      const pending = deferred<Response>();
      fetchMock.mockImplementationOnce(() => pending.promise);
      render(initialView());
      fireEvent.click(screen.getAllByRole("checkbox")[0]);
      fireEvent.change(screen.getByRole("combobox", { name: "Filter by gender" }), { target: { value: "M" } });
      switchPeriod("january|2026");

      await act(async () => {
        pending.resolve(failure === "missing cutoff"
          ? response({ ranked: boardData("Incomplete Sailor", "2025-12-31").ranked })
          : response({ error: "Temporary outage", unavailable: failure === "unavailable" }, failure !== "HTTP error"));
      });

      const alert = screen.getByRole("alert");
      expect(alert).toHaveTextContent("Could not load Jul – Dec 2025 standings");
      expect(alert).toHaveTextContent("Still showing Jan – Jun 2026 standings (cutoff 2026-06-30)");
      expect(screen.getByRole("combobox", { name: "Select ILCA 4 intake period" })).toHaveValue("january|2026");
      expect(screen.getByRole("combobox", { name: "Filter by gender" })).toHaveValue("M");
      expect(screen.getAllByText("Alex Tan")).toHaveLength(2);
      expect(screen.getAllByText("84")).toHaveLength(2);
      expect(screen.getByText(/What-if scenario · 1 event excluded/)).toBeInTheDocument();
      expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jan – Jun 2026 standings · Cutoff 2026-06-30.");
      expect(screen.getByRole("button", { name: "Retry loading Jul – Dec 2025 standings" })).toBeEnabled();
      expectBoardBusy(false);
    }
  );

  it.each(["fetch rejection", "body rejection", "unavailable response"])(
    "ignores stale error/finally while the newer request is pending (%s)",
    async (failure) => {
      const older = deferred<Response>();
      const olderBody = deferred<unknown>();
      const newer = deferred<Response>();
      fetchMock.mockImplementationOnce(() => older.promise).mockImplementationOnce(() => newer.promise);
      render(initialView());
      switchPeriod("january|2026");
      if (failure !== "fetch rejection") {
        await act(async () => {
          older.resolve({ ok: true, json: () => olderBody.promise } as unknown as Response);
        });
      }
      switchPeriod("july|2025");

      await act(async () => {
        if (failure === "fetch rejection") older.reject(new Error("Stale network error"));
        else if (failure === "body rejection") olderBody.reject(new Error("Stale body error"));
        else olderBody.resolve({ unavailable: true, error: "Stale service error" });
      });

      expect(screen.queryByRole("alert")).not.toBeInTheDocument();
      expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Updating standings for Jan – Jun 2025");
      expectBoardBusy(true);

      await act(async () => { newer.resolve(response(boardData("Newest Sailor", "2025-06-30"))); });
      expect(screen.getAllByText("Newest Sailor")).toHaveLength(2);
      expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jan – Jun 2025 standings · Cutoff 2025-06-30.");
      expect(screen.queryByRole("alert")).not.toBeInTheDocument();
      expectBoardBusy(false);
    }
  );

  it("does not replace the latest failure with a superseded successful response", async () => {
    const older = deferred<Response>();
    const newer = deferred<Response>();
    fetchMock.mockImplementationOnce(() => older.promise).mockImplementationOnce(() => newer.promise);
    render(initialView());
    switchPeriod("january|2026");
    switchPeriod("july|2025");
    await act(async () => { newer.reject(new Error("Latest request failed")); });
    const lateResponse = response(boardData("Stale Sailor", "2025-12-31"));
    await act(async () => { older.resolve(lateResponse); });

    expect(lateResponse.json).not.toHaveBeenCalled();
    expect(screen.getByRole("alert")).toHaveTextContent("Latest request failed");
    expect(screen.getByRole("alert")).toHaveTextContent("Could not load Jan – Jun 2025 standings");
    expect(screen.getAllByText("Alex Tan")).toHaveLength(2);
    expect(screen.queryByText("Stale Sailor")).not.toBeInTheDocument();
    expectBoardBusy(false);
  });

  it.each(["ILCA 4", "ILCA 6", "ILCA 7"] as const)(
    "retries the selected period and atomically replaces the board after success (%s)",
    async (boatClass) => {
      const retry = deferred<Response>();
      fetchMock.mockRejectedValueOnce(new Error("Please retry")).mockImplementationOnce(() => retry.promise);
      render(initialView(boatClass));
      fireEvent.click(screen.getAllByRole("checkbox")[0]);
      fireEvent.change(screen.getByRole("combobox", { name: "Filter by gender" }), { target: { value: "M" } });
      await act(async () => { switchPeriod("january|2026", boatClass); });

      fireEvent.click(screen.getByRole("button", { name: "Retry loading Jul – Dec 2025 standings" }));
      const expectedUrl = `/api/rankings?fleet=${boatClass.replaceAll(" ", "")}&intake=january&year=2026`;
      expect(fetchMock.mock.calls.map(([url]) => url)).toEqual([expectedUrl, expectedUrl]);
      expect(fetchMock.mock.calls[1][1]?.credentials).toBe("same-origin");
      expect(fetchMock.mock.calls[1][1]?.signal).not.toBe(fetchMock.mock.calls[0][1]?.signal);
      expect(screen.queryByRole("alert")).not.toBeInTheDocument();
      expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Updating standings for Jul – Dec 2025");
      expect(screen.getAllByText("Alex Tan")).toHaveLength(2);
      expectBoardBusy(true);

      await act(async () => { retry.resolve(response(boardData("Retry Sailor", "2025-12-31"))); });
      expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jul – Dec 2025 standings · Cutoff 2025-12-31.");
      expect(screen.getAllByText("Retry Sailor")).toHaveLength(2);
      expect(screen.queryByText("Alex Tan")).not.toBeInTheDocument();
      expect(screen.queryByText(/What-if scenario/)).not.toBeInTheDocument();
      expect(screen.getAllByRole("checkbox")[0]).toBeChecked();
      expect(screen.getByRole("combobox", { name: "Filter by gender" })).toHaveValue("M");
      expect(screen.queryByRole("alert")).not.toBeInTheDocument();
      expect(screen.queryByRole("button", { name: /Retry loading/ })).not.toBeInTheDocument();
      expectBoardBusy(false);
      expect(screen.getByRole("link", { name: "ILCA 4" })).toHaveAttribute("href", "/sg/ilca4");
      expect(screen.getByRole("link", { name: "ILCA 6" })).toHaveAttribute("href", "/sg/ilca6");
      expect(screen.getByRole("link", { name: "ILCA 7" })).toHaveAttribute("href", "/sg/ilca7");
    }
  );

  it("commits a successful empty board with its new period and cutoff", async () => {
    fetchMock.mockResolvedValueOnce(response({ ranked: [], asOf: "2025-12-31" }));
    render(initialView());
    await act(async () => { switchPeriod("january|2026"); });

    expect(screen.queryByText("Alex Tan")).not.toBeInTheDocument();
    expect(screen.getByRole("status", { name: "Rankings update" })).toHaveTextContent("Showing Jul – Dec 2025 standings · Cutoff 2025-12-31.");
    expect(screen.getByText(/No ILCA 4 ranking results for listed sailors on or before 2025-12-31/)).toBeInTheDocument();
    expect(screen.queryByRole("alert")).not.toBeInTheDocument();
    expectBoardBusy(false);
  });

  it.each(["fetch success", "fetch rejection", "body success", "body rejection"])(
    "aborts on unmount and safely ignores late completion (%s)",
    async (completion) => {
      const pending = deferred<Response>();
      const body = deferred<unknown>();
      const lateResponse = response(boardData("Unmounted Sailor", "2025-12-31"));
      fetchMock.mockImplementationOnce(() => pending.promise);
      const { unmount } = render(initialView());
      switchPeriod("january|2026");
      if (completion.startsWith("body")) {
        await act(async () => {
          pending.resolve({ ok: true, json: () => body.promise } as unknown as Response);
        });
      }
      const signal = fetchMock.mock.calls[0][1]?.signal;
      expect(signal?.aborted).toBe(false);
      unmount();
      expect(signal?.aborted).toBe(true);

      await act(async () => {
        if (completion === "fetch success") pending.resolve(lateResponse);
        else if (completion === "fetch rejection") pending.reject(new Error("Late fetch error"));
        else if (completion === "body success") body.resolve(boardData("Unmounted Sailor", "2025-12-31"));
        else body.reject(new Error("Late body error"));
      });
      expect(lateResponse.json).not.toHaveBeenCalled();
      expect(screen.queryByRole("status")).not.toBeInTheDocument();
      expect(screen.queryByRole("alert")).not.toBeInTheDocument();
      expect(fetchMock).toHaveBeenCalledOnce();
    }
  );
});

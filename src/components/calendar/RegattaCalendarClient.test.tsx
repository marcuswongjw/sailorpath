/** @vitest-environment jsdom */
import { render, screen, fireEvent } from "@testing-library/react";
import { describe, it, expect, vi, beforeEach } from "vitest";
import { RegattaCalendarClient } from "./RegattaCalendarClient";
import type { RegattaRecord } from "@/lib/ranking";
import { PENDING_REGATTAS } from "@/lib/calendar/pendingRegattas";

const mockRouter = {
  push: vi.fn(),
  replace: vi.fn(),
  refresh: vi.fn(),
};

vi.mock("next/navigation", () => ({
  useRouter: () => mockRouter,
  usePathname: () => "/calendar",
  useSearchParams: () => new URLSearchParams(),
}));

const mockUseAccount = vi.fn();
vi.mock("@/components/AccountProvider", () => ({
  useAccount: () => mockUseAccount(),
}));

const mockEvents: RegattaRecord[] = [
  {
    id: "reg-1",
    name: "Singapore National Sailing Championships 2099",
    slug: "singapore-national-sailing-championships-2099",
    date: "2099-06-19",
    endDate: "2099-06-22",
    boatClass: "Optimist",
    division: "Gold",
    venue: "National Sailing Centre",
    organizer: "Singapore Sailing Federation",
    norUrl: "https://singaporesailing.org/nor/snsc-2099.pdf",
    registrationUrl: "https://singaporesailing.org/events/snsc-2099",
    isSelectionTrial: true,
    scheduleNotes: "Official selection trial for World Championship team",
    totalFleetSize: 85,
    countsForRanking: true,
    region: "Singapore",
  },
  {
    id: "reg-2",
    name: "ILCA Singapore Open 2099",
    slug: "ilca-singapore-open-2099",
    date: "2099-07-10",
    endDate: "2099-07-12",
    boatClass: "ILCA 4",
    division: "Both",
    venue: "Changi Sailing Club",
    organizer: "Changi Sailing Club",
    norUrl: "https://csc.org.sg/nor-ilca-2099.pdf",
    isSelectionTrial: false,
    scheduleNotes: "Annual open ranking event",
    totalFleetSize: 42,
    countsForRanking: true,
    region: "Singapore",
  },
  {
    id: "reg-3",
    name: "Past Regatta 2020",
    slug: "past-regatta-2020",
    date: "2020-01-15",
    endDate: "2020-01-16",
    boatClass: "WingFoil",
    division: "Both",
    venue: "East Coast Park",
    organizer: "SSF",
    isSelectionTrial: false,
    totalFleetSize: 20,
    countsForRanking: true,
    region: "Singapore",
  },
  {
    id: "reg-4",
    name: "Eastern Seaboard Regatta 2099",
    slug: "eastern-seaboard-regatta-2099",
    date: "2099-10-29",
    endDate: "2099-10-31",
    boatClass: "Optimist",
    venue: "Royal Varuna Yacht Club, Pattaya, Thailand",
    organizer: "RVYC",
    isSelectionTrial: false,
    region: "Asia",
    campaignBudget: {
      totalEstimatedSgd: 2736,
      regattaCostsLabel: "THB 12,500 (~SGD 486) — Entry THB 4.5k, Charter THB 8k",
      clinicLabel: "THB 6,000 (~SGD 233) — 3-day tuning clinic",
      flightsLabel: "SGD 550 — Return flights for 2 pax",
      lodgingLabel: "THB 22,000 (~SGD 855) — 5 nights hotel",
      notes: "Drive time approx 1.5h from BKK airport.",
    },
    totalFleetSize: 90,
    countsForRanking: false,
  },
];

describe("RegattaCalendarClient", () => {
  const pending = PENDING_REGATTAS.map((event) => ({ ...event, year: "2099" }));
  beforeEach(() => {
    vi.clearAllMocks();
    sessionStorage.clear();
    mockUseAccount.mockReturnValue({
      email: "sailor@example.com",
      ready: true,
      role: "member",
      isSuperadmin: false,
      owned: [],
      signOut: vi.fn(),
    });
  });

  it("shows the end month (and year across New Year) in the date badge when an event spans months", () => {
    render(
      <RegattaCalendarClient
        regattas={[
          {
            ...mockEvents[0],
            id: "cross-month",
            name: "Cross Month Regatta 2099",
            slug: "cross-month-regatta-2099",
            date: "2099-01-30",
            endDate: "2099-02-04",
          },
          {
            ...mockEvents[0],
            id: "cross-year",
            name: "New Year Regatta 2099",
            slug: "new-year-regatta-2099",
            date: "2099-12-30",
            endDate: "2100-01-02",
          },
          mockEvents[0],
        ]}
      />
    );
    expect(screen.getByText("to 4 FEB")).toBeInTheDocument();
    expect(screen.getByText("to 2 JAN 2100")).toBeInTheDocument();
    expect(screen.getByText("to 22")).toBeInTheDocument();
  });

  it("allows visitors to browse without signing in", () => {
    mockUseAccount.mockReturnValue({
      email: null,
      ready: true,
      role: null,
      isSuperadmin: false,
      owned: [],
      signOut: vi.fn(),
    });

    render(<RegattaCalendarClient regattas={mockEvents} />);

    expect(screen.getByRole("heading", { name: "Regattas" })).toBeInTheDocument();
    expect(screen.getByPlaceholderText(/search regattas or venues/i)).toBeInTheDocument();
  });

  it("shows active filters and clears them without clearing the search", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);
    fireEvent.change(screen.getByRole("searchbox", { name: "Search regattas or venues" }), { target: { value: "Singapore" } });
    fireEvent.click(screen.getByText("Filters"));
    const singapore = screen.getByRole("button", { name: /Singapore/ });
    fireEvent.click(singapore);
    expect(singapore).toHaveAttribute("aria-pressed", "true");
    expect(screen.getByText("Filters (1 active)")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "Clear filters" }));
    expect(singapore).toHaveAttribute("aria-pressed", "false");
    expect(screen.getByRole("searchbox", { name: "Search regattas or venues" })).toHaveValue("Singapore");
  });

  it("normalizes calendar chips and accepts a legacy class label without mixing board disciplines", () => {
    render(<RegattaCalendarClient initialClass="WingFoil" regattas={[
      { ...mockEvents[0], id: "wing", name: "Wing showcase", slug: "wing-showcase", boatClass: "Wingfoil", classes: ["Wingfoil", "WingFoil"] },
      { ...mockEvents[0], id: "wind", name: "Wind showcase", slug: "wind-showcase", boatClass: "WindFoil", classes: ["WindFoil"] },
    ]} />);
    expect(screen.getByRole("heading", { name: "Wing showcase" })).toBeInTheDocument();
    expect(screen.queryByRole("heading", { name: "Wind showcase" })).not.toBeInTheDocument();
    expect(screen.getAllByText("WingFoil", { exact: true })).toHaveLength(2);
    expect(screen.queryByText("Wingfoil", { exact: true })).not.toBeInTheDocument();
  });

  it("shows an undated event without a fabricated date, countdown or calendar export", () => {
    render(<RegattaCalendarClient regattas={mockEvents} pendingRegattas={pending} initialSearch="45th Lake Garda" />);
    const section = screen.getByRole("region", { name: "Regattas awaiting confirmed dates" });
    expect(section).toHaveTextContent("45th Lake Garda Meeting Optimist");
    expect(section).toHaveTextContent("Exact dates are awaiting confirmation");
    expect(screen.queryByRole("button", { name: /Add to Calendar/ })).not.toBeInTheDocument();
    expect(screen.queryByText("No regattas matching your filters")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Official event website" })).toHaveAttribute("href", "https://fragliavelariva.it/");
  });

  it("applies calendar region and class filters to undated events", () => {
    render(<RegattaCalendarClient regattas={mockEvents} pendingRegattas={pending} initialSearch="45th Lake Garda" />);
    fireEvent.click(screen.getByRole("button", { name: /Singapore/ }));
    expect(screen.queryByText("45th Lake Garda Meeting Optimist")).not.toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "All Regions" }));
    expect(screen.getByText("45th Lake Garda Meeting Optimist")).toBeInTheDocument();
    fireEvent.click(screen.getByRole("button", { name: "ILCA 4" }));
    expect(screen.queryByText("45th Lake Garda Meeting Optimist")).not.toBeInTheDocument();
  });

  it("hides an undated planning card after a dated record is available", () => {
    const dated = { ...mockEvents[0], slug: pending[0].slug, name: pending[0].name };
    render(<RegattaCalendarClient regattas={[dated]} pendingRegattas={pending} initialSearch="45th Lake Garda" />);
    expect(screen.queryByRole("region", { name: "Regattas awaiting confirmed dates" })).not.toBeInTheDocument();
    expect(screen.getAllByText("45th Lake Garda Meeting Optimist")).toHaveLength(1);
  });

  it("does not delay browsing while account auth initializes", () => {
    mockUseAccount.mockReturnValue({
      email: null,
      ready: false,
      role: null,
      isSuperadmin: false,
      owned: [],
      signOut: vi.fn(),
    });

    render(<RegattaCalendarClient regattas={mockEvents} />);

    expect(screen.getByRole("heading", { name: "Regattas" })).toBeInTheDocument();
  });

  it("renders calendar events and initial view when logged in", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    expect(screen.getByText("Regattas")).toBeInTheDocument();
    expect(screen.getByPlaceholderText(/search regattas or venues/i)).toBeInTheDocument();
    expect(screen.getByText("Singapore National Sailing Championships 2099")).toBeInTheDocument();
    expect(screen.getByText("ILCA Singapore Open 2099")).toBeInTheDocument();
    expect(screen.getByText("Eastern Seaboard Regatta 2099")).toBeInTheDocument();
    expect(screen.queryByText(/official selection trial for world championship team/i)).not.toBeInTheDocument();
    expect(screen.queryByText("Ranking Regatta")).not.toBeInTheDocument();
    expect(screen.queryByText("National Series Ranking")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "ILCA Singapore Open 2099" })).toHaveAttribute(
      "href",
      "/regattas/ilca-singapore-open-2099"
    );
    expect(
      screen.getByRole("link", { name: "Singapore National Sailing Championships 2099" })
    ).toHaveAttribute("href", "/regattas/singapore-national-sailing-championships-2099");
  });

  it("shows ranking status on matching class results, never on the event", () => {
    const result = { ...mockEvents[0], geography: "SG", raceCount: 3 };
    render(<RegattaCalendarClient regattas={mockEvents} resultSheetsByEvent={{ [result.slug]: [result, { ...result, id: "wing", boatClass: "WingFoil" }] }} initialClass="optimist" />);
    expect(screen.getByText("Counts for Singapore national ranking")).toBeInTheDocument();
    expect(screen.queryByText(/WingFoil.*results/)).not.toBeInTheDocument();
    expect(screen.queryByText("Ranking Regatta")).not.toBeInTheDocument();
  });

  it("preserves filters in the return address", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);
    fireEvent.click(screen.getByRole("button", { name: /^ILCA 4$/i }));
    fireEvent.change(screen.getByPlaceholderText(/search regattas or venues/i), { target: { value: "Changi" } });
    expect(location.search).toContain("class=ilca4");
    expect(location.search).toContain("q=Changi");
  });

  it("resolves a workspace event identifier despite a changed display title and can clear it", () => {
    const selected = { ...mockEvents[0], name: "Eastern Seaboard Regatta 2099", slug: "eastern-seaboard-2099" };
    render(<RegattaCalendarClient regattas={[selected, mockEvents[1]]} initialEvent="eastern-seaboard-2099" initialYear="2099" />);
    expect(screen.getByText(selected.name)).toBeInTheDocument();
    expect(screen.queryByText(mockEvents[1].name)).not.toBeInTheDocument();
    expect(location.search).toContain("event=eastern-seaboard-2099");
    fireEvent.click(screen.getByRole("button", { name: "Show all regattas" }));
    expect(screen.getByText(mockEvents[1].name)).toBeInTheDocument();
    expect(location.search).not.toContain("event=");
  });

  it("filters events when typing in search", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    const searchInput = screen.getByPlaceholderText(/search regattas or venues/i);
    fireEvent.change(searchInput, { target: { value: "Changi" } });

    expect(screen.queryByText("Singapore National Sailing Championships 2099")).not.toBeInTheDocument();
    expect(screen.getByText("ILCA Singapore Open 2099")).toBeInTheDocument();
  });

  it("filters events by boat class", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    const ilcaButton = screen.getByRole("button", { name: /^ILCA 4$/i });
    fireEvent.click(ilcaButton);

    expect(screen.queryByText("Singapore National Sailing Championships 2099")).not.toBeInTheDocument();
    expect(screen.getByText("ILCA Singapore Open 2099")).toBeInTheDocument();
  });

  it("filters events by region", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    const asiaButton = screen.getByRole("button", { name: /🌏 Asia/i });
    fireEvent.click(asiaButton);

    expect(screen.getByText("Eastern Seaboard Regatta 2099")).toBeInTheDocument();
    expect(screen.queryByText("Singapore National Sailing Championships 2099")).not.toBeInTheDocument();
    expect(screen.queryByText("ILCA Singapore Open 2099")).not.toBeInTheDocument();
  });

  it("filters events by selection trial toggle", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    const trialsToggle = screen.getByRole("button", { name: /selection trials only/i });
    fireEvent.click(trialsToggle);

    expect(screen.getByText("Singapore National Sailing Championships 2099")).toBeInTheDocument();
    expect(screen.queryByText("ILCA Singapore Open 2099")).not.toBeInTheDocument();
    expect(screen.queryByText("Eastern Seaboard Regatta 2099")).not.toBeInTheDocument();
  });

  it("renders Notice of Race and Registration action links", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    const norLinks = screen.getAllByRole("link", { name: /notice of race/i });
    expect(norLinks.length).toBeGreaterThan(0);
    expect(norLinks[0]).toHaveAttribute("href", "https://singaporesailing.org/nor/snsc-2099.pdf");

    const registerLink = screen.getByRole("link", { name: /register \/ enter/i });
    expect(registerLink).toHaveAttribute("href", "https://singaporesailing.org/events/snsc-2099");
  });

  it("renders Official Notice Board link for racingrulesofsailing portals", () => {
    const onbEvents: RegattaRecord[] = [
      {
        ...mockEvents[0],
        id: "reg-onb",
        norUrl: "https://www.racingrulesofsailing.org/documents/14487/event",
      },
    ];
    render(<RegattaCalendarClient regattas={onbEvents} />);

    const onbLink = screen.getByRole("link", { name: /official notice board/i });
    expect(onbLink).toBeInTheDocument();
    expect(onbLink).toHaveAttribute("href", "https://www.racingrulesofsailing.org/documents/14487/event");
  });

  it("toggles between upcoming regattas and past regattas", () => {
    render(<RegattaCalendarClient regattas={mockEvents} />);

    const pastTab = screen.getByRole("button", { name: /past regattas/i });
    fireEvent.click(pastTab);

    expect(screen.getByText("Past Regatta 2020")).toBeInTheDocument();
    expect(screen.queryByText("Singapore National Sailing Championships 2099")).not.toBeInTheDocument();
    expect(screen.getByRole("link", { name: "Past Regatta 2020" })).toHaveAttribute(
      "href",
      "/regattas/past-regatta-2020?calendar=past"
    );
  });

  it("restores the past tab from the calendar address", () => {
    render(
      <RegattaCalendarClient
        regattas={mockEvents}
        initialTimelineTab="past"
      />
    );

    expect(screen.getByText("Past Regatta 2020")).toBeInTheDocument();
    expect(screen.queryByText("Singapore National Sailing Championships 2099")).not.toBeInTheDocument();
  });

  it("filters multi-class pending 2027 regattas across ILCA 4, ILCA 6, and Selection Trials Only", () => {
    render(
      <RegattaCalendarClient
        regattas={mockEvents}
        pendingRegattas={pending}
        initialSearch="Pesta Sukan Regatta 2027"
      />
    );

    expect(screen.getByText("Pesta Sukan Regatta 2027")).toBeInTheDocument();
    expect(screen.getByText("Official Selection Trial")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /^ILCA 4$/i }));
    expect(screen.getByText("Pesta Sukan Regatta 2027")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /^ILCA 6$/i }));
    expect(screen.getByText("Pesta Sukan Regatta 2027")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /selection trials only/i }));
    expect(screen.getByText("Pesta Sukan Regatta 2027")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: /^Optimist$/i }));
    expect(screen.queryByText("Pesta Sukan Regatta 2027")).not.toBeInTheDocument();
  });
});

"use client";

import Link from "next/link";
import { useState } from "react";
import { confirmAdminLeave } from "./adminLeaveGuard";
import {
  BarChart3,
  Calendar,
  Compass,
  Gauge,
  Inbox,
  Megaphone,
  Settings,
  FilePenLine,
  Menu,
  Users,
} from "lucide-react";
import {
  serializeAdminArea,
  type AdminArea,
  type AdminInboxView,
} from "@/components/admin/adminNav";

type Item = {
  area: AdminArea | "editorial" | "messages" | "pathway";
  label: string;
  href: string;
  active: boolean;
  count?: number;
};

function areaHref(state: Parameters<typeof serializeAdminArea>[0]) {
  return `/admin?${serializeAdminArea(state)}`;
}

const childIdle =
  "inline-flex min-h-11 items-center gap-2 rounded-lg px-3 text-sm font-semibold text-slate-800 hover:bg-slate-100 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-600";
const childCurrent =
  "inline-flex min-h-11 items-center gap-2 rounded-lg bg-[var(--sp-harbour-teal)] px-3 text-sm font-semibold text-white focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-600";

export function AdminSidebar({
  activeArea,
  sailorsView = "directory",
  inboxView = "claims",
  insightsView = "metrics",
  settingsView = "audit",
  eventsView = "card",
  inboxCount = 0,
  queueCounts = {},
  landingView = "claims",
  inboxIncomplete = false,
  onNavigate = confirmAdminLeave,
}: {
  activeArea: AdminArea | "editorial" | "messages" | "pathway";
  sailorsView?: string;
  inboxView?: string;
  insightsView?: string;
  settingsView?: string;
  eventsView?: string;
  inboxCount?: number;
  queueCounts?: Partial<Record<AdminInboxView, number>>;
  landingView?: AdminInboxView;
  inboxIncomplete?: boolean;
  onNavigate?: (href: string) => boolean;
}) {
  const [mobileOpen, setMobileOpen] = useState(false);
  const items: Item[] = [
    {
      area: "overview",
      label: "Today",
      href: areaHref({
        area: "overview",
        view: "home",
        event: null,
        sheet: null,
      }),
      active: activeArea === "overview",
    },
    {
      area: "events",
      label: "Events & results",
      href: areaHref({
        area: "events",
        view: "card",
        event: null,
        sheet: null,
      }),
      active: activeArea === "events",
    },
    {
      area: "sailors",
      label: "Sailors",
      href: areaHref({
        area: "sailors",
        view: "directory",
        event: null,
        sheet: null,
      }),
      active: activeArea === "sailors",
    },
    {
      area: "inbox",
      label: "Inbox",
      href: areaHref({
        area: "inbox",
        view: landingView,
        event: null,
        sheet: null,
      }),
      active: activeArea === "inbox",
      count: inboxCount,
    },
    {
      area: "editorial",
      label: "Editorial",
      href: "/admin/news",
      active: activeArea === "editorial",
    },
    {
      area: "messages",
      label: "Messages",
      href: "/admin/messages",
      active: activeArea === "messages",
    },
    {
      area: "insights",
      label: "Insights",
      href: areaHref({
        area: "insights",
        view: "metrics",
        event: null,
        sheet: null,
      }),
      active: activeArea === "insights",
    },
    {
      area: "settings",
      label: "Settings & audit",
      href: areaHref({
        area: "settings",
        view: "audit",
        event: null,
        sheet: null,
      }),
      active: activeArea === "settings",
    },
    {
      area: "pathway",
      label: "Pathway",
      href: "/admin/pathway",
      active: activeArea === "pathway",
    },
  ];

  const guardLink = (href: string, event: { preventDefault: () => void }) => {
    if (!onNavigate(href)) event.preventDefault();
    else setMobileOpen(false);
  };

  const subnav: {
    key: string;
    href: string;
    label: string;
    current: boolean;
    count?: number;
  }[] =
    activeArea === "events"
      ? [
          {
            key: "card",
            href: areaHref({
              area: "events",
              view: "card",
              event: null,
              sheet: null,
            }),
            label: "All events",
            current:
              eventsView === "card" ||
              eventsView === "results" ||
              eventsView === "readiness",
          },
          {
            key: "board",
            href: areaHref({
              area: "events",
              view: "board",
              event: null,
              sheet: null,
            }),
            label: "Board & foil classes",
            current: eventsView === "board",
          },
          {
            key: "missing-results",
            href: areaHref({
              area: "events",
              view: "missing-results",
              event: null,
              sheet: null,
            }),
            label: "Missing results",
            current: eventsView === "missing-results",
          },
          {
            key: "ready-to-publish",
            href: areaHref({
              area: "events",
              view: "ready-to-publish",
              event: null,
              sheet: null,
            }),
            label: "Ready for review",
            current: eventsView === "ready-to-publish",
          },
          {
            key: "attention",
            href: areaHref({
              area: "events",
              view: "attention",
              event: null,
              sheet: null,
            }),
            label: "Data health",
            current: eventsView === "attention",
          },
          {
            key: "import",
            href: areaHref({
              area: "events",
              view: "import",
              event: null,
              sheet: null,
            }),
            label: "Import",
            current: eventsView === "import",
          },
          {
            key: "result-imports",
            href: "/admin/result-imports",
            label: "Source inbox",
            current: eventsView === "result-imports",
          },
        ]
      : activeArea === "sailors"
        ? (
            [
              ["directory", "Directory"],
              ["duplicates", "Duplicates"],
              ["promotions", "Promotions"],
              ["selection", "Selection"],
              ["ilca", "ILCA 4 squad"],
            ] as const
          ).map(([view, label]) => ({
            key: view,
            href: areaHref({ area: "sailors", view, event: null, sheet: null }),
            label,
            current: sailorsView === view,
          }))
        : activeArea === "inbox"
          ? (
              [
                ["suggestions", "Suggestions"],
                ["claims", "Claims"],
                ["coaches", "Coach access"],
                ["support", "Support"],
              ] as const
            ).map(([view, label]) => ({
              key: view,
              href: areaHref({ area: "inbox", view, event: null, sheet: null }),
              label,
              current: inboxView === view,
              count: queueCounts[view],
            }))
          : activeArea === "insights"
            ? (
                [
                  ["metrics", "Platform metrics"],
                  ["gold-form", "Gold form & watchlist"],
                  ["user-changes", "User changes"],
                ] as const
              ).map(([view, label]) => ({
                key: view,
                href: areaHref({
                  area: "insights",
                  view,
                  event: null,
                  sheet: null,
                }),
                label,
                current: insightsView === view,
              }))
            : activeArea === "settings"
              ? [
                  {
                    key: "audit",
                    href: areaHref({
                      area: "settings",
                      view: "audit",
                      event: null,
                      sheet: null,
                    }),
                    label: "Audit log",
                    current: settingsView === "audit",
                  },
                  {
                    key: "tools",
                    href: areaHref({
                      area: "settings",
                      view: "tools",
                      event: null,
                      sheet: null,
                    }),
                    label: "Maintenance",
                    current: settingsView === "tools",
                  },
                  {
                    key: "changelog",
                    href: areaHref({
                      area: "settings",
                      view: "changelog",
                      event: null,
                      sheet: null,
                    }),
                    label: "Release notes",
                    current: settingsView === "changelog",
                  },
                ]
              : [];

  return (
    <div className="p-3">
      <button
        type="button"
        aria-expanded={mobileOpen}
        aria-controls="admin-workspace-links"
        onClick={() => setMobileOpen(!mobileOpen)}
        className="flex min-h-11 w-full items-center justify-between text-sm font-bold text-slate-900 lg:hidden"
      >
        Admin navigation <Menu className="h-4 w-4" aria-hidden="true" />
      </button>
      <div
        id="admin-workspace-links"
        className={mobileOpen ? "block" : "hidden lg:block"}
      >
        <ul className="flex flex-col gap-1">
          {items.map((item) => (
            <li key={item.area}>
              <Link
                href={item.href}
                aria-current={item.active ? "page" : undefined}
                onNavigate={(event) => guardLink(item.href, event)}
                className={`flex min-h-11 w-full items-center justify-between gap-2 rounded-lg px-3 text-sm font-semibold focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-orange-600 ${
                  item.active
                    ? "bg-[var(--sp-harbour-teal)] text-white"
                    : "text-slate-900 hover:bg-slate-100"
                }`}
              >
                <span className="inline-flex items-center gap-2">
                  {item.area === "editorial" && (
                    <FilePenLine className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "messages" && (
                    <Megaphone className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "pathway" && (
                    <Compass className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "overview" && (
                    <Gauge className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "events" && (
                    <Calendar className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "sailors" && (
                    <Users className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "inbox" && (
                    <Inbox className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "insights" && (
                    <BarChart3 className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.area === "settings" && (
                    <Settings className="h-4 w-4" aria-hidden="true" />
                  )}
                  {item.label}
                </span>
                {item.area === "inbox" && inboxIncomplete ? (
                  <span className="text-xs text-amber-800">Check</span>
                ) : (
                  item.count != null &&
                  item.count > 0 && (
                    <span className="min-w-6 rounded-full bg-rose-600 px-1.5 text-center text-[11px] font-black text-white">
                      {item.count > 9 ? "9+" : item.count}
                    </span>
                  )
                )}
              </Link>
            </li>
          ))}
        </ul>
        {subnav.length > 0 && (
          <ul
            className="mt-3 flex flex-col gap-1 border-t border-slate-200 pt-3"
            aria-label="Workspace tools"
          >
            {subnav.map((link) => (
              <li key={link.key}>
                <Link
                  href={link.href}
                  aria-current={link.current ? "page" : undefined}
                  onNavigate={(event) => guardLink(link.href, event)}
                  className={link.current ? childCurrent : childIdle}
                >
                  <span>{link.label}</span>
                  {link.count != null && link.count > 0 ? (
                    <span
                      className={`min-w-6 rounded-full px-1.5 text-center text-[11px] font-black ${
                        link.current
                          ? "bg-white/20 text-white"
                          : "bg-rose-600 text-white"
                      }`}
                    >
                      {link.count > 9 ? "9+" : link.count}
                    </span>
                  ) : null}
                </Link>
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}

export function adminPageTitle(area: AdminArea, view: string): string {
  if (area === "events") {
    if (view === "board") return "Board & foil classes";
    if (view === "import") return "Import";
    if (view === "missing-results") return "Missing results";
    if (view === "ready-to-publish") return "Ready for review";
    if (view === "attention") return "Event data health";
    if (view === "wingfoil") return "WingFoil";
    if (view === "techno293") return "Techno 293";
    return "Events & results";
  }
  if (area === "sailors") {
    if (view === "duplicates") return "Duplicate sailors";
    if (view === "promotions") return "Promotions";
    if (view === "selection") return "Selection";
    if (view === "ilca") return "ILCA 4 squad";
    return "Sailors";
  }
  if (area === "inbox") {
    if (view === "suggestions") return "Suggestions";
    if (view === "coaches") return "Coach access";
    if (view === "support") return "Support";
    return "Claims";
  }
  if (area === "insights") {
    if (view === "gold-form") return "Gold fleet form & watchlist";
    if (view === "user-changes") return "User changes";
    if (view === "metrics") return "Platform metrics";
    return "Optimist analysis";
  }
  if (area === "settings") {
    if (view === "changelog") return "Changelog";
    if (view === "tools") return "Maintenance";
    return "Audit log";
  }
  return "Today";
}

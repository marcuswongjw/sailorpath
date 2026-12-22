"use client";

import type { KeyboardEvent } from "react";
import type { ProfileIlcaClass } from "@/lib/profileClasses";
import { isProfileIlcaClass } from "@/lib/profileClasses";
import type { BoardDiscipline } from "@/lib/boardProfile";

export type ProfileClassTab = "optimist" | ProfileIlcaClass | BoardDiscipline | "journey";
export type ProfileSectionTab = "overview" | "results" | "awards" | "journey" | "equipment";

type Props = {
  dualClass: boolean;
  preferIlcaFirst: boolean;
  activeTab: ProfileClassTab;
  sectionTab?: ProfileSectionTab;
  optimistCount: number;
  ilcaCount: number;
  journeyCount: number;
  awardsCount?: number;
  /** Count for the class currently on screen. */
  resultsCount?: number;
  showStanding: boolean;
  showEquipment: boolean;
  /** Keep Milestones reachable when an owner has none yet. */
  showMilestones?: boolean;
  /** Current class label shown as a subtle context chip in the sticky bar. */
  classLabel?: string;
  onTabChange: (tab: ProfileClassTab) => void;
  onSectionTabChange?: (tab: ProfileSectionTab) => void;
};

function sectionButtonClass(active: boolean): string {
  return `shrink-0 rounded-full px-4 py-2 min-h-11 text-[13px] font-bold touch-manipulation transition cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-harbour ${
    active
      ? "bg-harbour text-sailcloth shadow-xs ring-2 ring-harbour/25 underline decoration-2 underline-offset-4"
      : "border border-cool-veil bg-warm-white text-charcoal hover:bg-aqua-mist hover:text-harbour"
  }`;
}

/** Section strip. Class selection lives once, beside the sailor’s name. */
export function ProfileClassNavigation({
  activeTab,
  sectionTab = "overview",
  optimistCount,
  ilcaCount,
  journeyCount,
  awardsCount = 0,
  resultsCount: resultsCountProp,
  showStanding,
  showEquipment,
  showMilestones,
  classLabel,
  onSectionTabChange,
}: Props) {
  const resultsCount =
    resultsCountProp ?? (isProfileIlcaClass(activeTab) ? ilcaCount : optimistCount);
  const milestonesVisible = showMilestones ?? journeyCount > 0;

  const visibleTabs: Array<{
    id: ProfileSectionTab;
    label: string;
    count?: number;
    countTone?: "orange" | "slate";
  }> = [
    { id: "overview", label: "Overview" },
    {
      id: "results",
      label: "Regattas",
      count: resultsCount > 0 ? resultsCount : undefined,
      countTone: "slate",
    },
    ...(awardsCount != null && awardsCount > 0
      ? [{ id: "awards" as const, label: "Awards", count: awardsCount, countTone: "orange" as const }]
      : []),
    ...(milestonesVisible
      ? [
          {
            id: "journey" as const,
            label: "Milestones",
            count: journeyCount > 0 ? journeyCount : undefined,
            countTone: "slate" as const,
          },
        ]
      : []),
    ...(showEquipment ? [{ id: "equipment" as const, label: "Equipment" }] : []),
  ];

  const handleSelect = (tab: ProfileSectionTab) => {
    onSectionTabChange?.(tab);
    if (typeof window !== "undefined") {
      const el = document.getElementById("profile-tabs");
      if (el) {
        const rect = el.getBoundingClientRect();
        if (rect.top < 0) {
          el.scrollIntoView({ behavior: "smooth", block: "start" });
        }
      }
    }
  };

  const handleTabKeyDown = (event: KeyboardEvent<HTMLButtonElement>, index: number) => {
    const count = visibleTabs.length;
    if (count < 2) return;
    let nextIndex: number | null = null;
    if (event.key === "ArrowRight") nextIndex = (index + 1) % count;
    else if (event.key === "ArrowLeft") nextIndex = (index - 1 + count) % count;
    else if (event.key === "Home") nextIndex = 0;
    else if (event.key === "End") nextIndex = count - 1;
    if (nextIndex == null) return;
    event.preventDefault();
    const nextTab = visibleTabs[nextIndex];
    handleSelect(nextTab.id);
    if (typeof document !== "undefined") {
      document.getElementById(`profile-tab-${nextTab.id}`)?.focus();
    }
  };

  return (
    <nav
      id="profile-tabs"
      aria-label="Profile sections"
      className="sticky top-14 sm:top-16 z-20 flex items-center gap-2 rounded-2xl px-2 py-2 bg-sailcloth/95 backdrop-blur-md border border-cool-veil/80 shadow-2xs"
    >
      <div
        role="tablist"
        aria-label="Profile sections"
        className="sp-tabs-scroll flex-1 min-w-0 items-center gap-2"
      >
        {visibleTabs.map((tab, index) => {
          const active = sectionTab === tab.id;
          return (
            <button
              key={tab.id}
              id={`profile-tab-${tab.id}`}
              type="button"
              role="tab"
              aria-selected={active}
              aria-controls={`profile-panel-${tab.id}`}
              tabIndex={active ? 0 : -1}
              onClick={() => handleSelect(tab.id)}
              onKeyDown={(e) => handleTabKeyDown(e, index)}
              className={sectionButtonClass(active)}
            >
              {tab.label}
              {tab.count != null && (
                <span
                  className={`ml-1.5 tabular-nums ${
                    active
                      ? "text-sailcloth/90"
                      : tab.countTone === "orange"
                        ? "text-racing-orange"
                        : "text-slate-soft"
                  }`}
                >
                  {tab.count}
                </span>
              )}
            </button>
          );
        })}
      </div>

      {classLabel && (
        <span className="hidden sm:inline-flex shrink-0 items-center rounded-full bg-aqua-mist/70 border border-cool-veil px-3 py-1 text-[11px] font-bold text-harbour">
          {classLabel}
        </span>
      )}
    </nav>
  );
}

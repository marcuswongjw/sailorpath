"use client";

import { useState } from "react";
import Link from "next/link";
import { ClassSilhouetteIcon } from "@/components/ui/ClassSilhouetteIcon";

export type ClassDirectoryDiscipline = "dinghy" | "double" | "windsurfing" | "foiling";

export type ClassDirectoryHubItem = {
  href: string;
  name: string;
  className: string;
  discipline: ClassDirectoryDiscipline;
  disciplineTag: string;
  note: string;
  sheetCountLabel: string | null;
  latestDateLabel: string | null;
};

type FilterKey = "all" | ClassDirectoryDiscipline;

const FILTER_OPTIONS: readonly { key: FilterKey; label: string }[] = [
  { key: "all", label: "All" },
  { key: "dinghy", label: "Single-Handed Dinghy" },
  { key: "double", label: "Double-Handed" },
  { key: "windsurfing", label: "Windsurfing" },
  { key: "foiling", label: "Foiling & Wing" },
];

export function ClassDirectoryGrid({ hubs }: { hubs: readonly ClassDirectoryHubItem[] }) {
  const [selected, setSelected] = useState<FilterKey>("all");

  const filteredHubs =
    selected === "all" ? hubs : hubs.filter((hub) => hub.discipline === selected);

  return (
    <div className="space-y-5">
      <div
        role="group"
        aria-label="Filter class guides by discipline"
        className="flex flex-wrap gap-2"
      >
        {FILTER_OPTIONS.map((option) => {
          const count =
            option.key === "all"
              ? hubs.length
              : hubs.filter((hub) => hub.discipline === option.key).length;
          const isActive = selected === option.key;
          return (
            <button
              key={option.key}
              type="button"
              onClick={() => setSelected(option.key)}
              aria-pressed={isActive}
              className={`inline-flex min-h-9 items-center gap-1.5 rounded-full border px-3.5 py-1.5 text-xs font-bold transition focus-visible:outline-2 focus-visible:outline-offset-2 sm:text-sm ${
                isActive
                  ? "border-harbour bg-harbour text-sailcloth"
                  : "border-cool-veil bg-warm-white text-harbour-shadow hover:border-harbour/60"
              }`}
            >
              <span>{option.label}</span>
              <span
                className={`rounded-full px-1.5 py-0.5 text-[11px] font-bold ${
                  isActive ? "bg-white/20 text-sailcloth" : "bg-aqua-mist text-harbour"
                }`}
              >
                {count}
              </span>
            </button>
          );
        })}
      </div>

      <div className="grid gap-4 md:grid-cols-2">
        {filteredHubs.map((hub) => (
          <Link
            key={hub.href}
            href={hub.href}
            className="group flex flex-col justify-between rounded-2xl border border-cool-veil bg-warm-white p-6 shadow-xs transition hover:border-harbour"
          >
            <div>
              <div className="flex items-start justify-between gap-3">
                <div className="flex items-center gap-3">
                  <span className="inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-cool-veil bg-sailcloth text-harbour">
                    <ClassSilhouetteIcon boatClass={hub.className} className="h-6 w-6 text-harbour" />
                  </span>
                  <div className="min-w-0">
                    <span className="inline-flex rounded-md bg-aqua-mist px-2 py-0.5 text-[11px] font-bold uppercase tracking-wider text-harbour">
                      {hub.disciplineTag}
                    </span>
                    <h3 className="mt-1 text-2xl font-black text-harbour-shadow">{hub.name}</h3>
                  </div>
                </div>
                <span
                  aria-hidden="true"
                  className="mt-1 shrink-0 text-base font-bold text-harbour transition-transform group-hover:translate-x-0.5"
                >
                  →
                </span>
              </div>
              <p className="mt-3 text-sm leading-6 text-slate-soft">{hub.note}</p>
            </div>
            {hub.sheetCountLabel ? (
              <p className="mt-4 text-sm font-semibold text-harbour">
                {hub.sheetCountLabel}
                {hub.latestDateLabel ? ` · Latest ${hub.latestDateLabel}` : ""}
              </p>
            ) : null}
          </Link>
        ))}
      </div>
    </div>
  );
}

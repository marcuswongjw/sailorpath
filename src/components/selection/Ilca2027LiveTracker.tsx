"use client";

import { useState } from "react";
import type {
  Ilca2027SelectionPayload,
  Ilca2027SeriesId,
} from "@/lib/ilca2027Selection";

export function Ilca2027LiveTracker({
  data,
}: {
  data: Ilca2027SelectionPayload;
}) {
  const [activeId, setActiveId] = useState<Ilca2027SeriesId>(
    data.series[0]?.id ?? "langkawi"
  );
  const activeSeries =
    data.series.find((s) => s.id === activeId) ?? data.series[0];

  if (!activeSeries) return null;

  return (
    <section
      aria-labelledby={`ilca-2027-tracker-${data.boatClass}`}
      className="rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-5 shadow-xs space-y-4"
    >
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-wider text-[var(--sp-harbour-teal)]">
            2027 Live Selection Tracker · {data.boatClass}
          </p>
          <h2
            id={`ilca-2027-tracker-${data.boatClass}`}
            className="text-base sm:text-lg font-black text-[var(--sp-harbour-shadow)]"
          >
            {activeSeries.title}
          </h2>
        </div>

        <div className="inline-flex flex-wrap items-center gap-1 rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] p-1 text-xs">
          {data.series.map((s) => (
            <button
              key={s.id}
              type="button"
              onClick={() => setActiveId(s.id)}
              className={`rounded-lg px-3 py-1.5 font-bold transition-colors ${
                s.id === activeSeries.id
                  ? "bg-[var(--sp-harbour-teal)] text-white"
                  : "text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
              }`}
            >
              {s.shortLabel}
            </button>
          ))}
        </div>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-3 gap-2.5">
        {activeSeries.matched.map((ev, idx) => {
          const hasRegatta = Boolean(ev.regatta);
          return (
            <div
              key={ev.def.id}
              className={`rounded-xl border p-3 flex items-start gap-2.5 ${
                hasRegatta
                  ? "border-emerald-500/30 bg-emerald-50/50"
                  : "border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)]"
              }`}
            >
              <span
                className={`mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center rounded-full text-xs font-black ${
                  hasRegatta
                    ? "bg-emerald-100 text-emerald-800"
                    : "bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] text-[var(--sp-slate-soft)]"
                }`}
              >
                {idx + 1}
              </span>
              <div className="min-w-0 flex-1">
                <div className="flex items-center justify-between gap-2">
                  <p className="text-xs font-bold text-[var(--sp-harbour-shadow)] truncate">
                    {ev.def.label}
                  </p>
                  <span
                    className={`text-[10px] font-bold px-2 py-0.5 rounded-full ${
                      hasRegatta
                        ? "bg-emerald-100 text-emerald-800"
                        : "bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] text-[var(--sp-slate-soft)]"
                    }`}
                  >
                    {hasRegatta ? "Scored" : "Scheduled"}
                  </span>
                </div>
                <p className="text-xs text-[var(--sp-slate-soft)] mt-0.5">
                  {ev.def.dateFrom} to {ev.def.dateTo}
                </p>
              </div>
            </div>
          );
        })}
      </div>

      {activeSeries.combinedScores.length > 0 ? (
        <div className="rounded-xl border border-[var(--sp-cool-veil)] overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs border-collapse">
              <thead className="bg-[var(--sp-sailcloth)] text-[11px] uppercase tracking-wider text-[var(--sp-slate-soft)]">
                <tr>
                  <th className="px-3 py-2.5 w-10">#</th>
                  <th className="px-3 py-2.5">Sailor</th>
                  <th className="px-3 py-2.5 text-center">Gender</th>
                  <th className="px-3 py-2.5 text-center">Born</th>
                  <th className="px-3 py-2.5 text-right">Nett</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[var(--sp-cool-veil)]">
                {activeSeries.combinedScores.slice(0, 15).map((row, i) => (
                  <tr key={row.sailorId}>
                    <td className="px-3 py-2 font-mono text-[var(--sp-slate-soft)]">
                      #{i + 1}
                    </td>
                    <td className="px-3 py-2 font-bold text-[var(--sp-harbour-shadow)]">
                      {row.name}
                    </td>
                    <td className="px-3 py-2 text-center">{row.gender || "—"}</td>
                    <td className="px-3 py-2 text-center font-mono">
                      {row.birthYear || "—"}
                    </td>
                    <td className="px-3 py-2 text-right font-mono font-bold text-[var(--sp-harbour-shadow)]">
                      {row.combinedScore}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      ) : (
        <p className="text-xs text-[var(--sp-slate-soft)]">
          Live combined standings will populate automatically once 23rd SAFYC Regatta (30–31 January 2027) {data.boatClass} results are published.
        </p>
      )}
    </section>
  );
}

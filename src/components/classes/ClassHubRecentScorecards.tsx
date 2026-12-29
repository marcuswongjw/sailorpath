import Link from "next/link";
import type { ClassHubRecentCard } from "@/lib/classHubRecentResults";

export function ClassHubRecentScorecards({
  cards,
  classLabel,
  emptyMessage,
  unavailable = false,
  unavailableMessage,
}: {
  cards: readonly ClassHubRecentCard[];
  classLabel?: string;
  emptyMessage?: string;
  unavailable?: boolean;
  unavailableMessage?: string;
}) {
  if (!cards.length) {
    const message = unavailable
      ? unavailableMessage || "Published scorecards are temporarily unavailable. Please try again shortly."
      : emptyMessage || (classLabel ? `No published ${classLabel} scorecards yet.` : "No published scorecards yet.");
    return (
      <div className="flex flex-col gap-3 rounded-2xl border border-dashed border-cool-veil bg-warm-white p-5 sm:flex-row sm:items-center sm:justify-between">
        <p className="text-sm text-slate-soft">{message}</p>
        {!unavailable ? (
          <Link
            href="/support"
            className="inline-flex shrink-0 items-center gap-1 text-sm font-semibold text-harbour hover:underline"
          >
            Submit official results
            <span aria-hidden="true">→</span>
          </Link>
        ) : null}
      </div>
    );
  }

  return (
    <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
      {cards.map((card) => (
        <li key={card.key}>
          <Link
            href={card.href}
            className="group flex h-full items-start justify-between gap-3 rounded-2xl border border-cool-veil bg-warm-white p-4 transition hover:border-harbour/60"
          >
            <div className="flex min-w-0 flex-col">
              <span className="text-sm font-bold text-harbour-shadow">{card.name}</span>
              {card.meta ? <span className="mt-1 text-xs text-slate-soft">{card.meta}</span> : null}
            </div>
            <span
              aria-hidden="true"
              className="shrink-0 text-sm text-harbour transition-transform group-hover:translate-x-0.5"
            >
              →
            </span>
          </Link>
        </li>
      ))}
    </ul>
  );
}

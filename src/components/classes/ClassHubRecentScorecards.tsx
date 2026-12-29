import Link from "next/link";
import type { ClassHubRecentCard } from "@/lib/classHubRecentResults";

export function ClassHubRecentScorecards({ cards }: { cards: readonly ClassHubRecentCard[] }) {
  if (!cards.length) return null;
  return (
    <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
      {cards.map((card) => (
        <li key={card.key}>
          <Link
            href={card.href}
            className="flex h-full flex-col rounded-2xl border border-cool-veil bg-warm-white p-4 transition hover:border-harbour/60"
          >
            <span className="text-sm font-bold text-harbour-shadow">{card.name}</span>
            {card.meta ? <span className="mt-1 text-xs text-slate-soft">{card.meta}</span> : null}
          </Link>
        </li>
      ))}
    </ul>
  );
}

import { formatShortDate } from "@/lib/dates";
import type { PublicClassRegattaRow } from "@/lib/publicDataLoader";
import type { RegattaRecord } from "@/lib/ranking";
import { sailingClassKeyOf, type SailingClassKey } from "@/lib/classRegistry";

export type ClassHubRecentCard = {
  key: string;
  href: string;
  name: string;
  meta: string;
  sortDate: string;
};

function cardMeta(
  date: string,
  fleetSize?: number | null,
  raceCount?: number | null,
  unitLabel = "sailors",
): string {
  return [
    date ? formatShortDate(date) : null,
    fleetSize ? `${fleetSize} ${unitLabel}` : null,
    raceCount ? `${raceCount} ${raceCount === 1 ? "race" : "races"}` : null,
  ]
    .filter(Boolean)
    .join(" · ");
}

export function canonicalClassHubCards(
  regattas: readonly RegattaRecord[],
  classKey: SailingClassKey,
  options?: { unitLabel?: string },
): ClassHubRecentCard[] {
  return regattas
    .filter(
      (row) =>
        sailingClassKeyOf(row.boatClass) === classKey &&
        (row.importedEntryCount ?? row.totalFleetSize) > 0,
    )
    .map((row) => {
      const sortDate = row.endDate || row.date;
      return {
        key: `canonical:${row.slug}`,
        href: `/regattas/${encodeURIComponent(row.eventSlug || row.slug)}`,
        name: row.name,
        meta: cardMeta(sortDate, row.totalFleetSize, row.raceCount, options?.unitLabel),
        sortDate,
      };
    });
}

export function specialistClassHubCards(
  rows: readonly PublicClassRegattaRow[],
): ClassHubRecentCard[] {
  return rows
    .filter((row) => row.source?.kind === "special_scorecard" && row.competitorCount > 0)
    .map((row) => ({
      key: row.id,
      href: row.canonicalHref,
      name: row.name,
      meta: cardMeta(row.endDate || row.startDate, row.competitorCount),
      sortDate: row.endDate || row.startDate,
    }));
}

export function mergeClassHubCards(
  canonical: readonly ClassHubRecentCard[],
  specialist: readonly ClassHubRecentCard[],
  limit?: number,
): ClassHubRecentCard[] {
  const merged = [...canonical, ...specialist].sort(
    (a, b) => b.sortDate.localeCompare(a.sortDate) || a.name.localeCompare(b.name),
  );
  return typeof limit === "number" ? merged.slice(0, limit) : merged;
}

export function classHubResultsNote(cards: readonly ClassHubRecentCard[]): string | null {
  if (!cards.length) return null;
  const latest = cards[0]?.sortDate;
  return `${cards.length} published ${cards.length === 1 ? "sheet" : "sheets"}${
    latest ? ` · Latest ${formatShortDate(latest)}` : ""
  }.`;
}

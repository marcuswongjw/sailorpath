import { classFilterLabel, classFilterMatches, classFilterOptions, compareClassLabels, sailingClassDisplayLabel } from "@/lib/classPresentation";
import { eventMatchesQuery } from "@/lib/eventSearch";
import { findEventSliceForRegattaSlug } from "@/lib/regattaEvents";
import { groupedHubForSlug, savedEventHubForSlug } from "@/lib/regattaEventGroups";
import { geographySelectOptions, normalizeGeography } from "@/lib/countries";
import { resolveSailingClass } from "@/lib/classRegistry";
import { landingEventGroupKey } from "@/lib/landingContent";
import { pageNumber } from "@/components/Pagination";
import type { RegattaRecord } from "@/lib/ranking";

export type PublicRegatta = RegattaRecord;
export type ResultsFilters = {
  class?: string;
  country?: string;
  region?: string;
  year?: string;
  q?: string;
  page?: string;
};

export function hrefFor(row: PublicRegatta, all: PublicRegatta[]) {
  const explicit = savedEventHubForSlug(row.slug, all);
  if (explicit?.fleetKey) return `/regattas/${explicit.event.slug}/results/${explicit.fleetKey}`;
  const registered = findEventSliceForRegattaSlug(row.slug);
  if (registered) return `/regattas/${registered.event.slug}/results/${registered.slice.key}`;
  const saved = groupedHubForSlug(row.slug, all);
  if (saved?.fleetKey) return `/regattas/${saved.event.slug}/results/${saved.fleetKey}`;
  return `/regattas/${encodeURIComponent(row.slug)}`;
}

export function hubHrefFor(row: PublicRegatta, all: PublicRegatta[]) {
  const explicit = savedEventHubForSlug(row.slug, all);
  if (explicit) return `/regattas/${explicit.event.slug}`;
  const registered = findEventSliceForRegattaSlug(row.slug);
  if (registered) return `/regattas/${registered.event.slug}`;
  const saved = groupedHubForSlug(row.slug, all);
  if (saved) return `/regattas/${saved.event.slug}`;
  return hrefFor(row, all);
}

export function groupVisibleResults(visible: PublicRegatta[], all: PublicRegatta[]) {
  const groups = new Map<string, PublicRegatta[]>();
  const order: string[] = [];
  for (const row of visible) {
    const key = landingEventGroupKey(row, all);
    const existing = groups.get(key);
    if (existing) {
      existing.push(row);
      continue;
    }
    groups.set(key, [row]);
    order.push(key);
  }
  return order.map((key) => groups.get(key)!);
}

export function fleetChipLabel(row: PublicRegatta) {
  return sailingClassDisplayLabel(row.boatClass) || row.division || "Scorecard";
}

function classChipLabel(row: PublicRegatta) {
  return classFilterLabel(row.boatClass) || row.boatClass || "Scorecard";
}

export function uniqueClassChips(fleets: PublicRegatta[]) {
  const chips: { label: string; row: PublicRegatta }[] = [];
  const seen = new Set<string>();
  for (const fleet of fleets) {
    const label = classChipLabel(fleet);
    const key = label.toLowerCase();
    if (seen.has(key)) continue;
    seen.add(key);
    chips.push({ label, row: fleet });
  }
  return chips.sort((left, right) => compareClassLabels(left.label, right.label));
}

export function publishedResultsView(rows: PublicRegatta[], filters: ResultsFilters, today = new Date().toISOString().slice(0, 10)) {
  const completed = rows.filter((row) => String(row.endDate || row.date).slice(0, 10) < today);
  const selectedClass = filters.class && filters.class !== "all" ? classFilterLabel(filters.class) : "all";
  const selectedYear = filters.year && filters.year !== "all" ? filters.year : "all";
  const selectedCountry = filters.country && filters.country !== "all"
    ? normalizeGeography(filters.country) || "all"
    : "all";
  const classes = classFilterOptions([
    ...completed.map((row) => row.boatClass),
    ...(selectedClass === "all" ? [] : [selectedClass]),
  ]);
  const years = [...new Set([
    ...completed.map((row) => String(row.date).slice(0, 4)).filter((year) => /^\d{4}$/.test(year)),
    ...(selectedYear === "all" ? [] : [selectedYear]),
  ])].sort((a, b) => b.localeCompare(a));
  const countryNames = new Map(geographySelectOptions().map((country) => [country.code, country.name]));
  const countries = [...new Set([
    ...completed.map((row) => normalizeGeography(row.geography)).filter((code): code is string => Boolean(code)),
    ...(selectedCountry === "all" ? [] : [selectedCountry]),
  ])].map((code) => ({ code, name: countryNames.get(code) || code }))
    .sort((a, b) => a.name.localeCompare(b.name));
  const q = (filters.q || "").toLowerCase().trim();
  const visible = completed.filter((row) => {
    if (selectedYear !== "all" && !String(row.date).startsWith(selectedYear)) return false;
    if (selectedCountry !== "all" && normalizeGeography(row.geography) !== selectedCountry) return false;
    if (filters.region && filters.region !== "all" && String(row.region || "Singapore").toLowerCase() !== filters.region.toLowerCase()) return false;
    if (selectedClass !== "all") {
      const matchesClass = classFilterMatches(row.boatClass, selectedClass);
      if (!matchesClass && (resolveSailingClass(selectedClass) || !`${row.boatClass || ""} ${row.division || ""}`.toLowerCase().includes(selectedClass.toLowerCase()))) return false;
    }
    return eventMatchesQuery(row, q);
  }).sort((a, b) => String(b.date).localeCompare(String(a.date)));

  const grouped = groupVisibleResults(visible, rows);
  const page = pageNumber(filters.page, grouped.length);
  const pageGroups = grouped.slice((page - 1) * 30, page * 30);
  return {
    filters,
    selectedClass,
    selectedYear,
    selectedCountry,
    classes,
    years,
    countries,
    groupedCount: grouped.length,
    page,
    pageCards: pageGroups.map((fleets) => {
      const row = fleets[0]!;
      const groupedEvent = fleets.length > 1;
      return {
        key: landingEventGroupKey(row, rows),
        title: groupedEvent ? undefined : row.name,
        groupedEvent,
        date: row.date,
        venue: row.venue,
        fleetLabel: fleetChipLabel(row),
        coverage: groupedEvent ? null : row,
        fleetSize: row.totalFleetSize || 0,
        raceCount: row.raceCount || 0,
        cardHref: groupedEvent ? hubHrefFor(row, rows) : hrefFor(row, rows),
        chips: groupedEvent
          ? uniqueClassChips(fleets).map((chip) => ({ label: chip.label, href: hrefFor(chip.row, rows) }))
          : [],
        name: row.name,
        slug: row.slug,
        eventName: row.eventName,
      };
    }),
    hasSecondaryFilters: Boolean(
      selectedCountry !== "all" ||
        selectedYear !== "all" ||
        (filters.region && filters.region !== "all")
    ),
    hasAnyFilter: Boolean(q || selectedClass !== "all" || selectedCountry !== "all" || selectedYear !== "all" || (filters.region && filters.region !== "all")),
  };
}

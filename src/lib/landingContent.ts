import type { RegattaRecord } from "@/lib/ranking";
import { organiserResultStatus } from "@/lib/resultCardStatus";
import { nationalityLabelForCode } from "@/lib/countries";
import { findEventSliceForRegattaSlug } from "@/lib/regattaEvents";
import { groupedHubForSlug, savedEventHubForSlug } from "@/lib/regattaEventGroups";

export function recentLandingResults(rows: RegattaRecord[], today: string, counts?: Record<string, number>) {
  return rows.filter((row) => {
    const end = String(row.endDate || row.date || "").slice(0, 10);
    return Boolean(end && end <= today && row.totalFleetSize > 0 && (row.raceCount || 0) > 0 &&
      (!counts || (counts[row.id] || 0) > 0));
  }).sort((a, b) => String(b.endDate || b.date).localeCompare(String(a.endDate || a.date)) || a.name.localeCompare(b.name));
}

export function landingEventGroupKey(row: RegattaRecord, allRows: RegattaRecord[]): string {
  if (row.eventSlug?.trim()) {
    return `event:${row.eventSlug.trim().toLowerCase()}`;
  }
  const saved = savedEventHubForSlug(row.slug, allRows);
  if (saved) {
    return `event:${saved.event.slug.toLowerCase()}`;
  }
  const registered = findEventSliceForRegattaSlug(row.slug);
  if (registered) {
    return `event:${registered.event.slug.toLowerCase()}`;
  }
  const grouped = groupedHubForSlug(row.slug, allRows);
  if (grouped) {
    return `group:${grouped.event.slug.toLowerCase()}`;
  }
  return `row:${row.id || row.slug}`;
}

/**
 * Selects up to `limit` recent completed scorecards, prioritising distinct
 * parent regatta events so a single multi-fleet regatta does not occupy every
 * featured slot on the landing page. Backfills from remaining fleet sheets only
 * when fewer than `limit` distinct events exist.
 */
export function distinctRecentLandingResults(
  rows: RegattaRecord[],
  today: string,
  counts?: Record<string, number>,
  limit = 3,
): RegattaRecord[] {
  const sorted = recentLandingResults(rows, today, counts);
  const seenEvents = new Set<string>();
  const primary: RegattaRecord[] = [];
  const overflow: RegattaRecord[] = [];

  for (const row of sorted) {
    const key = landingEventGroupKey(row, rows);
    if (!seenEvents.has(key)) {
      seenEvents.add(key);
      primary.push(row);
    } else {
      overflow.push(row);
    }
  }

  return [...primary, ...overflow].slice(0, limit);
}

export function landingAdditionalFleetCount(
  row: RegattaRecord,
  scoredRows: RegattaRecord[],
  allRows: RegattaRecord[],
): number {
  const key = landingEventGroupKey(row, allRows);
  if (key.startsWith("row:")) return 0;
  let matching = 0;
  for (const candidate of scoredRows) {
    if (landingEventGroupKey(candidate, allRows) === key) {
      matching += 1;
    }
  }
  return Math.max(0, matching - 1);
}

export function landingRegattaName(row: Pick<RegattaRecord, "name" | "eventName">): string {
  const raw = String(row.name || row.eventName || "").trim();
  const stripped = raw
    .replace(
      /\s*\((?:[^)]*\b(?:Optimist|ILCA\s*[467]?|Laser|Gold|Silver|Bronze|Emerald|Open|Main|Intermediate|Green|Newborn|Boys|Girls|Men|Women|Youth|Overall|Fleet|Class\s*[AB]|29er|420|iQFOiL|WindFoil|Windfoil|WingFoil|Wingfoil|Windsurfing|Techno(?:\s*293)?|X-?15)\b[^)]*)\)\s*$/i,
      "",
    )
    .replace(/\s+(?:—|–)\s+[^—–]+$/, "")
    .replace(/\s+/g, " ")
    .trim();
  return stripped || raw;
}

export function landingResultStatus(row: RegattaRecord) {
  return organiserResultStatus(row);
}

export function landingCountry(row: RegattaRecord): string {
  const label = nationalityLabelForCode(row.geography);
  return label === "—" ? "" : label.split(" — ").at(-1) || label;
}

/** Validate the stored calendar day without shifting date-only fields by timezone. */
function validLandingYmd(value: string | null | undefined): string | null {
  const ymd = String(value ?? "").trim().slice(0, 10);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(ymd)) return null;
  const date = new Date(`${ymd}T00:00:00Z`);
  if (Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== ymd) return null;
  return ymd;
}

export function formatLandingDate(value: string): string {
  const ymd = validLandingYmd(value);
  if (!ymd) return "Date to be confirmed";
  const date = new Date(`${ymd}T00:00:00Z`);
  return new Intl.DateTimeFormat("en-SG", { day: "numeric", month: "short", year: "numeric", timeZone: "UTC" }).format(date);
}

type LandingEventDates = Pick<RegattaRecord, "date" | "endDate">;

export function formatLandingDateRange(row: LandingEventDates): string {
  const start = validLandingYmd(row.date);
  if (!start) return "Date to be confirmed";
  const startLabel = formatLandingDate(start);
  if (!row.endDate?.trim()) return startLabel;
  const end = validLandingYmd(row.endDate);
  if (!end || end < start) return `${startLabel} · End date to be confirmed`;
  if (end === start) return startLabel;
  if (start.slice(0, 7) === end.slice(0, 7)) {
    const startDay = String(Number(start.slice(8, 10)));
    const endDay = String(Number(end.slice(8, 10)));
    const monthYear = new Intl.DateTimeFormat("en-SG", { month: "short", year: "numeric", timeZone: "UTC" }).format(new Date(`${end}T00:00:00Z`));
    return `${startDay}–${endDay} ${monthYear}`;
  }
  return `${startLabel} – ${formatLandingDate(end)}`;
}

export function landingVenueLabel(row: Pick<RegattaRecord, "venue" | "organizer">): string {
  const venue = String(row.venue || "").trim();
  const organizer = String(row.organizer || "").trim();
  if (venue.includes(",")) {
    const club = venue.split(",")[0]?.trim();
    if (club) return club;
  }
  if (venue) return venue;
  if (organizer) return organizer;
  return "Singapore";
}

/** Schedule timing only; this does not assert live racing or final results. */
export function landingEventTiming(row: LandingEventDates, today: string): "Ongoing" | "Upcoming" | null {
  const start = validLandingYmd(row.date);
  const current = validLandingYmd(today);
  if (!start || !current) return null;
  if (start > current) return "Upcoming";
  // With no end date, only the stored start day is known, not a multi-day span.
  if (!row.endDate?.trim()) return start === current ? "Ongoing" : null;
  const end = validLandingYmd(row.endDate);
  if (!end || end < start) return null;
  return current <= end ? "Ongoing" : null;
}

export function upcomingLandingEvents(rows: RegattaRecord[], today: string) {
  return rows.filter((row) => landingEventTiming(row, today) !== null)
    .sort((a, b) => validLandingYmd(a.date)!.localeCompare(validLandingYmd(b.date)!) || a.name.localeCompare(b.name)).slice(0, 3);
}

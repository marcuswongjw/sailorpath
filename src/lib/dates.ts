const SHORT_MONTHS = [
  "Jan",
  "Feb",
  "Mar",
  "Apr",
  "May",
  "Jun",
  "Jul",
  "Aug",
  "Sep",
  "Oct",
  "Nov",
  "Dec",
] as const;

/**
 * Formats an ISO date string (YYYY-MM-DD...) as "18 Dec 2026" without
 * timezone shifting. Returns the trimmed input if it does not start with
 * a valid YYYY-MM-DD date.
 */
export function formatShortDate(value: string | Date | null | undefined): string {
  const ymd = String(value || "").slice(0, 10);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(ymd)) return ymd;
  const month = SHORT_MONTHS[Number(ymd.slice(5, 7)) - 1];
  if (!month) return ymd;
  return `${Number(ymd.slice(8, 10))} ${month} ${ymd.slice(0, 4)}`;
}

/**
 * Formats an ISO date string (YYYY-MM-DD...) as "Jan '26" for compact chart axes.
 */
export function formatMonthYearShort(value: string | Date | null | undefined): string {
  const ymd = String(value || "").slice(0, 10);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(ymd)) return ymd.slice(0, 10);
  const month = SHORT_MONTHS[Number(ymd.slice(5, 7)) - 1];
  return month ? `${month} '${ymd.slice(2, 4)}` : ymd.slice(0, 7);
}

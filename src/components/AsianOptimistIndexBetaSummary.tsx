import Link from "next/link";
import { ChevronRight, ExternalLink } from "lucide-react";
import { AsianIndexTable } from "@/components/AsianIndexTable";
import {
  ASIAN_INDEX_CHECK_LABELS,
  ASIAN_INDEX_GRADES,
  ASIAN_INDEX_GRADE_75_CRITERIA,
  ASIAN_INDEX_METHODOLOGY_PATH,
  ASIAN_INDEX_PROPOSED_REGISTER,
  ASIAN_INDEX_SELECTION_LIMITS,
  type AsianIndexGrade,
} from "@/lib/asianOptimistIndexBeta";
import { ASIAN_OPTIMIST_INDEX_SOURCE_PDF_URL } from "@/lib/asianOptimistIndex";
import {
  formatAsianIndexDateRange,
  type AsianOptimistIndexQualifierSource,
} from "@/lib/asianOptimistIndexQualifiers";

const REGISTER_HEADERS = ["Event", "Host", "Dates", "Starters", "MNAs", "Races", "Status"] as const;
const NOMINATION_HEADERS = ["Event", "Host", "Dates", "Starters", "MNAs", "Check"] as const;

function liveRegisterRows(qualifiers: readonly AsianOptimistIndexQualifierSource[], grade: AsianIndexGrade) {
  return qualifiers
    .filter((entry) => entry.grade === grade)
    .map((entry) => [
      entry.name,
      entry.hostNoc || entry.hostCountry,
      formatAsianIndexDateRange(entry.startDate, entry.endDate),
      entry.resultCount ?? "—",
      entry.verifiedMnas ?? "—",
      entry.raceCount ?? "—",
      <span key="status" className="font-semibold text-harbour">
        {entry.resultStatus === "verified" ? "Scored" : entry.resultStatus === "scheduled" ? "Scheduled" : "Awaiting final"}
      </span>,
    ]);
}

function normalizeEventName(name: string) {
  return name.toLowerCase().replace(/[^a-z0-9]+/g, " ").trim();
}

function isSameRegisterEvent(liveName: string, proposedName: string) {
  const live = normalizeEventName(liveName);
  const proposed = normalizeEventName(proposedName);
  if (live.includes(proposed) || proposed.includes(live)) return true;
  return live.includes("asian oceanian championship") && proposed.includes("asian oceanian championship");
}

function nominationRows(qualifiers: readonly AsianOptimistIndexQualifierSource[]) {
  const liveIds = new Set(qualifiers.map((entry) => entry.id));
  return ASIAN_INDEX_PROPOSED_REGISTER.filter((entry) => {
    if (entry.check !== "open" && entry.check !== "unverified") return false;
    if (liveIds.has(entry.id)) return false;
    return !qualifiers.some((live) => isSameRegisterEvent(live.name, entry.name));
  }).map((entry) => [
    entry.name,
    entry.host,
    entry.dates,
    entry.starters ?? "—",
    entry.verifiedMnas ?? "—",
    <span key="status" className="font-semibold text-harbour">
      {ASIAN_INDEX_CHECK_LABELS[entry.check]}
    </span>,
  ]);
}

export function AsianOptimistIndexBetaSummary({
  qualifiers = [],
}: {
  qualifiers?: readonly AsianOptimistIndexQualifierSource[];
}) {
  return (
    <section
      aria-label="Scoring rules and event register"
      className="mx-auto max-w-7xl px-4 pt-5 sm:px-6 lg:px-8 space-y-3"
    >
      <details className="sp-accordion group rounded-2xl border border-cool-veil bg-warm-white shadow-sm">
        <summary className="flex list-none [&::-webkit-details-marker]:hidden items-center gap-2 px-5 py-4 text-base font-extrabold text-harbour cursor-pointer select-none">
          <ChevronRight className="h-4 w-4 shrink-0 text-slate-soft transition-transform group-open:rotate-90" aria-hidden="true" />
          Scoring rules &amp; selection limits
        </summary>
        <div className="border-t border-cool-veil px-5 py-4 space-y-5 text-sm leading-6 text-charcoal">
          <div className="grid gap-3 sm:grid-cols-3">
            <div className="rounded-xl bg-sailcloth p-3.5">
              <p className="text-xs font-bold uppercase tracking-wide text-slate-soft">Formula (V2)</p>
              <p className="mt-1">
                <code className="font-bold text-harbour">Ceiling × ((N − P + 1) ÷ N)^1.65 × Race × Recency</code>
              </p>
            </div>
            <div className="rounded-xl bg-sailcloth p-3.5">
              <p className="text-xs font-bold uppercase tracking-wide text-slate-soft">Best 3 &amp; recency</p>
              <p className="mt-1">Best 3 eligible results. Recency is 100% for 0–180 days, tapers linearly to 80% at 365 days, then stays at 80%. One-off events leave after 12 months; recognised annual series roll over when the next edition is verified.</p>
            </div>
            <div className="rounded-xl bg-sailcloth p-3.5">
              <p className="text-xs font-bold uppercase tracking-wide text-slate-soft">Eligibility</p>
              <p className="mt-1">Eligible Asian/Oceanian MNAs, age ≤ 15 in calendar year.</p>
            </div>
          </div>

          <AsianIndexTable
            caption="Event tiers, point ceilings, host rules and gates"
            headers={["Tier (Ceiling)", "Events", "Host", "Gates"]}
            rows={ASIAN_INDEX_GRADES.map((grade) => [
              `${grade.ceilingRange} · ${grade.label}`,
              grade.events,
              grade.host,
              grade.gates,
            ])}
          />

          <div>
            <p className="font-bold text-harbour">Selection limits (Best 3)</p>
            <ol className="mt-1.5 list-decimal space-y-1 pl-5 text-sm text-charcoal">
              {ASIAN_INDEX_SELECTION_LIMITS.map((limit) => (
                <li key={limit}>{limit}</li>
              ))}
            </ol>
            <p className="mt-2 text-xs text-slate-soft">
              Regional opens require {ASIAN_INDEX_GRADE_75_CRITERIA.starters}+ starters across{" "}
              {ASIAN_INDEX_GRADE_75_CRITERIA.verifiedMnas}+ MNAs and{" "}
              {ASIAN_INDEX_GRADE_75_CRITERIA.completedRaces}+ completed races (3 races at 0.85×; 4+ at 1.00×).
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-4 text-sm font-bold">
            <Link
              href={ASIAN_INDEX_METHODOLOGY_PATH}
              className="text-harbour underline decoration-aqua underline-offset-4 hover:text-racing-deep"
            >
              Read full methodology →
            </Link>
            <a
              href={ASIAN_OPTIMIST_INDEX_SOURCE_PDF_URL}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center gap-1.5 text-harbour hover:text-racing-deep hover:underline"
            >
              2025 baseline PDF
              <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
            </a>
          </div>
        </div>
      </details>

      <details className="sp-accordion group rounded-2xl border border-cool-veil bg-warm-white shadow-sm">
        <summary className="flex list-none [&::-webkit-details-marker]:hidden items-center gap-2 px-5 py-4 text-base font-extrabold text-harbour cursor-pointer select-none">
          <ChevronRight className="h-4 w-4 shrink-0 text-slate-soft transition-transform group-open:rotate-90" aria-hidden="true" />
          2026–27 event register &amp; nominations
        </summary>
        <div className="border-t border-cool-veil px-5 py-4 space-y-5">
          {([
            [200, "Grade 200 · World Championship (max 1)", "Live Grade 200 world championship"],
            [150, "Grade 150 · Championships (max 2)", "Live Grade 150 championships"],
            [75, "Grade 75 · International Opens (max 1 per host country)", "Live Grade 75 international opens"],
            [40, "50–70 · National Championships (max 1)", "Live 50–70 national championships"],
          ] as const).map(([grade, heading, caption]) => {
            const rows = liveRegisterRows(qualifiers, grade);
            if (rows.length === 0) return null;
            return (
              <div key={grade}>
                <p className="mb-2 text-xs font-extrabold uppercase tracking-wide text-slate-soft">{heading}</p>
                <AsianIndexTable
                  caption={caption}
                  headers={REGISTER_HEADERS}
                  rows={rows}
                  numericColumns={[3, 4, 5]}
                />
              </div>
            );
          })}
          {nominationRows(qualifiers).length > 0 ? (
            <div>
              <p className="mb-2 text-xs font-extrabold uppercase tracking-wide text-slate-soft">Open nominations</p>
              <AsianIndexTable
                caption="Events still open for nomination or awaiting verification"
                headers={NOMINATION_HEADERS}
                rows={nominationRows(qualifiers)}
                numericColumns={[3, 4]}
              />
            </div>
          ) : null}
          <p className="text-xs leading-5 text-slate-soft">
            Associations, clubs, coaches, and parents may nominate Grade 75 opens and national championships before racing with event dates, Notice of Race, and fleet format.
          </p>
        </div>
      </details>
    </section>
  );
}

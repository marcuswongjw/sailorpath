"use client";

import { useId, useState } from "react";
import { BadgeCheck, Check, Share2 } from "lucide-react";
import { ResultScoringGuide } from "@/components/ResultScoringGuide";
import { describeRaceScore } from "@/lib/raceScorePresentation";
import Link from "next/link";
import { formatGenderLabel } from "@/lib/gender";
import { getPercentileBadge } from "@/lib/ranking";
import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import { trackClientUsage } from "@/lib/clientUsage";
import { useAccountOptional } from "@/components/AccountProvider";
import type { getResultsForRegatta } from "@/lib/queries";
import type { OfficialRaceResultInput } from "@/types/raceResult";

type PublicRegattaResult = Awaited<
  ReturnType<typeof getResultsForRegatta>
>[number];

type Props = {
  results: PublicRegattaResult[];
  totalFleetSize: number;
  raceCount?: number | null;
  accent: "orange" | "sky";
  pendingIdentityReview?: boolean;
  importNotice?: string;
  isLoggedIn?: boolean;
  eventRef?: string | null;
};

type SortKey = "rank" | "name" | "nationality" | "gender" | "birthYear" | "total" | "nett";
type SortDir = "asc" | "desc";

const accentClasses = {
  orange: {
    rank: "text-[var(--sp-racing-orange)]",
    link: "hover:text-[var(--sp-racing-orange)]",
  },
  sky: {
    rank: "text-[var(--sp-harbour-teal)]",
    link: "hover:text-[var(--sp-harbour-teal)]",
  },
} as const;

/** Row background tints for top 3 */
function podiumRowClass(rank: number | null | undefined): string {
  if (rank === 1) return "bg-[#FFF9DB]";
  if (rank === 2) return "bg-[#F5F5F5]";
  if (rank === 3) return "bg-[#FBF2E7]";
  return "";
}

function raceValue(race: OfficialRaceResultInput | undefined) {
  if (!race) return "—";
  return race.rawValue || String(race.score);
}

function raceValueClass(race: OfficialRaceResultInput | undefined) {
  if (!race) return "text-[var(--sp-charcoal-slate)]";
  if (race.discarded) return "text-[var(--sp-charcoal)] line-through";
  if (race.scoringCode) return "text-amber-800 font-bold bg-amber-50 rounded px-1";
  return "text-[var(--sp-charcoal-slate)]";
}

function RaceScore({ race, raceNumber }: { race: OfficialRaceResultInput | undefined; raceNumber: number }) {
  const description = describeRaceScore(race, raceNumber);
  return (
    <span title={description} className={raceValueClass(race)}>
      <span aria-hidden="true">{raceValue(race)}</span>
      <span className="sr-only">{description}</span>
    </span>
  );
}

function claimProfileHref(
  handle: string,
  options?: { isLoggedIn?: boolean; eventRef?: string | null }
): string {
  const params = new URLSearchParams({ claim: "1" });
  const ref = options?.eventRef?.trim();
  if (ref) params.set("ref", ref.slice(0, 80));
  const target = `/sailors/${handle}?${params.toString()}`;
  return options?.isLoggedIn ? target : `/login?next=${encodeURIComponent(target)}`;
}

function unclaimedSailors(result: PublicRegattaResult): { handle: string; name: string }[] {
  const links: { handle: string; name: string }[] = [];
  const seen = new Set<string>();
  const add = (
    handle: string | null | undefined,
    name: string | null | undefined,
    claimed: boolean | undefined
  ) => {
    const safeHandle = String(handle || "").trim();
    if (!safeHandle || claimed !== false || seen.has(safeHandle)) return;
    seen.add(safeHandle);
    links.push({ handle: safeHandle, name: String(name || "").trim() || safeHandle });
  };
  add(result.handle, result.sailorName, result.profileClaimed);
  for (const member of result.participants || []) {
    add(member.handle, member.sailorName || member.sourceName, member.profileClaimed);
  }
  return links;
}

function ClaimProfileLinks({
  result,
  isLoggedIn,
  eventRef,
}: {
  result: PublicRegattaResult;
  isLoggedIn?: boolean;
  eventRef?: string | null;
}) {
  const links = unclaimedSailors(result);
  if (!links.length) return null;
  return (
    <div className="mt-1 flex flex-col gap-0.5">
      {links.map((link) => (
        <Link prefetch={false}
          key={link.handle}
          href={claimProfileHref(link.handle, { isLoggedIn, eventRef })}
          onClick={() =>
            trackClientUsage("claim_cta_click", null, {
              ref: eventRef?.trim() || null,
            })
          }
          className="text-[11px] font-semibold leading-snug text-[var(--sp-harbour-teal)] hover:underline"
          aria-label={
            links.length > 1
              ? `Is this you or your child? Claim profile for ${link.name}`
              : "Is this you or your child? Claim profile"
          }
        >
          Is this you or your child? Claim profile
        </Link>
      ))}
    </div>
  );
}

function crewSummary(result: PublicRegattaResult): string | null {
  const members = (result.participants || [])
    .slice()
    .sort((a, b) => a.displayOrder - b.displayOrder);
  if (members.length < 2) return null;
  return members
    .map((member) => {
      const name = member.sailorName || member.sourceName;
      return member.role === "unknown" ? name : `${name} (${member.role})`;
    })
    .join(" / ");
}

const CJK_REGEX = /[\u3000-\u303f\u3040-\u309f\u30a0-\u30ff\uff00-\uff9f\u4e00-\u9faf\u3400-\u4dbf]/;

function secondaryEntryLabel(result: PublicRegattaResult): { text: string; lang?: string } | null {
  if (result.entryType === "crew" || (result.participants && result.participants.length > 1)) {
    return null;
  }
  const raw = (result.entryLabel || result.participants?.[0]?.sourceName || "").trim();
  if (!raw) return null;

  const primary = (result.sailorName || "").trim().toLowerCase();
  if (raw.toLowerCase() === primary) return null;

  const isCjk = CJK_REGEX.test(raw);
  if (isCjk) {
    return { text: raw, lang: "ja" };
  }

  const cleanRaw = raw.replace(/[^a-zA-Z0-9]/g, "").toLowerCase();
  const cleanPrimary = primary.replace(/[^a-zA-Z0-9]/g, "").toLowerCase();
  if (cleanRaw && cleanRaw === cleanPrimary) return null;

  return { text: raw };
}

/** Sort indicator shown inside column headers */
function SortIcon({ active, dir }: { active: boolean; dir: SortDir }) {
  return (
    <span
      aria-hidden
      className={`ml-1 inline-block text-[10px] leading-none transition-opacity ${active ? "opacity-100" : "opacity-30"}`}
    >
      {active ? (dir === "asc" ? "▲" : "▼") : "⇅"}
    </span>
  );
}

export function PublicRegattaResults({
  results,
  totalFleetSize,
  accent,
  pendingIdentityReview = false,
  importNotice,
  isLoggedIn = false,
  eventRef = null,
}: Props) {
  const colors = accentClasses[accent];
  const viewId = useId();
  const account = useAccountOptional();
  const effectiveIsLoggedIn = isLoggedIn || Boolean(account?.email);

  const importedRaceCount = results.reduce(
    (max, result) =>
      Math.max(max, ...result.raceResults.map((race) => race.raceNumber), 0),
    0
  );
  const hasRaceResults = importedRaceCount > 0;
  const raceNumbers = hasRaceResults
    ? Array.from({ length: importedRaceCount }, (_, index) => index + 1)
    : [];

  // ── Search, country filter & sort state ──────────────────────────────
  const [searchQuery, setSearchQuery] = useState("");
  const [countryFilter, setCountryFilter] = useState<string>("all");
  const [sortKey, setSortKey] = useState<SortKey>("rank");
  const [sortDir, setSortDir] = useState<SortDir>("asc");
  const [copiedRowKey, setCopiedRowKey] = useState<string | null>(null);

  const distinctCountries = Array.from(
    new Set(
      results
        .map((r) => (r.nationality || "").trim().toUpperCase())
        .filter(Boolean)
    )
  ).sort();

  const handleShareRow = async (r: PublicRegattaResult) => {
    if (typeof window === "undefined") return;
    const url = `${window.location.origin}/sailors/${r.handle}`;
    const rankLabel = r.rank != null ? `#${r.rank} of ${totalFleetSize}` : "Finished";
    const text = `${r.sailorName} (${rankLabel}) on SailorPath`;
    if (typeof navigator !== "undefined" && typeof navigator.share === "function") {
      try {
        await navigator.share({ title: r.sailorName, text, url });
        return;
      } catch {
        // User cancelled or share failed; fall back to clipboard.
      }
    }
    if (typeof navigator !== "undefined" && navigator.clipboard) {
      try {
        await navigator.clipboard.writeText(`${text} ${url}`);
        const rowKey = `${r.sailorId}-${r.regattaId}`;
        setCopiedRowKey(rowKey);
        window.setTimeout(() => setCopiedRowKey((k) => (k === rowKey ? null : k)), 2000);
      } catch {
        // Ignore clipboard errors.
      }
    }
  };

  function handleSort(key: SortKey) {
    if (sortKey === key) {
      setSortDir((d) => (d === "asc" ? "desc" : "asc"));
    } else {
      setSortKey(key);
      setSortDir("asc");
    }
  }

  function sortValue(r: PublicRegattaResult, key: SortKey): string | number {
    switch (key) {
      case "rank": return r.rank ?? 9999;
      case "name": return r.sailorName?.toLowerCase() ?? "";
      case "nationality": return r.nationality?.toLowerCase() ?? "";
      case "gender": return formatGenderLabel(r.gender)?.toLowerCase() ?? "";
      case "birthYear": return r.birthYear ?? 9999;
      case "total": return r.totalScore ?? 9999;
      case "nett": return r.nettScore ?? 9999;
    }
  }

  const normalizedQuery = searchQuery.trim().toLowerCase();
  const filtered = results.filter((r) => {
    if (
      countryFilter !== "all" &&
      (r.nationality || "").trim().toUpperCase() !== countryFilter
    ) {
      return false;
    }
    if (!normalizedQuery) return true;
    if (r.sailorName?.toLowerCase().includes(normalizedQuery)) return true;
    if (r.entryLabel?.toLowerCase().includes(normalizedQuery)) return true;
    if (r.sailNumber?.toLowerCase().includes(normalizedQuery)) return true;
    if (r.nationality?.toLowerCase().includes(normalizedQuery)) return true;
    return (r.participants || []).some((p) =>
      (p.sailorName || p.sourceName || "").toLowerCase().includes(normalizedQuery)
    );
  });

  const sorted = [...filtered].sort((a, b) => {
    const va = sortValue(a, sortKey);
    const vb = sortValue(b, sortKey);
    const cmp = typeof va === "string" ? va.localeCompare(vb as string) : (va as number) - (vb as number);
    return sortDir === "asc" ? cmp : -cmp;
  });

  const { claimedCount, totalSailorCount } = (() => {
    const seen = new Map<string, boolean>();
    for (const r of results) {
      if (r.participants && r.participants.length > 0) {
        for (const m of r.participants) {
          const key = m.id || m.handle || "";
          if (key && !seen.has(key)) seen.set(key, Boolean(m.profileClaimed));
        }
      } else {
        const key = r.sailorId || r.handle || "";
        if (key && !seen.has(key)) seen.set(key, Boolean(r.profileClaimed));
      }
    }
    let claimed = 0;
    for (const v of seen.values()) {
      if (v) claimed += 1;
    }
    return { claimedCount: claimed, totalSailorCount: seen.size || results.length };
  })();

  function thProps(key: SortKey, label: string, extraClass = "") {
    const isActive = sortKey === key;
    return {
      onClick: () => handleSort(key),
      role: "columnheader" as const,
      "aria-sort": isActive ? (sortDir === "asc" ? "ascending" : "descending") : ("none" as "ascending" | "descending" | "none"),
      className: `px-3 py-3 ${extraClass} cursor-pointer select-none whitespace-nowrap hover:text-[#2D6A6F] transition-colors ${isActive ? "text-[#2D6A6F]" : ""}`,
      tabIndex: 0,
      onKeyDown: (e: React.KeyboardEvent) => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); handleSort(key); } },
    };
  }

  const resultsTable = (
    <div
      id={viewId + "-table"}
      role="region"
      aria-label="Scrollable regatta results"
      aria-describedby={results.length ? viewId + "-scroll-help" : undefined}
      tabIndex={0}
      className="sp-regatta-table-wrap relative w-full min-w-0 max-w-full overflow-x-auto overscroll-x-contain rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-xs focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-harbour"
    >
      <table
        className={`sp-regatta-table w-full ${hasRaceResults ? "min-w-[1050px]" : "min-w-[680px]"} text-left text-sm`}
        aria-label="Regatta results"
      >
        <thead className="bg-[var(--sp-sailcloth)] text-xs uppercase text-[var(--sp-charcoal)] font-bold border-b border-[var(--sp-cool-veil)]">
          <tr>
            <th {...thProps("rank", "Rank", "sticky left-0 z-20 w-14 min-w-14 max-w-14 bg-[var(--sp-sailcloth)] text-center")}>
              Rank <SortIcon active={sortKey === "rank"} dir={sortDir} />
            </th>
            <th {...thProps("name", "Name", "sticky left-14 z-20 min-w-40 max-w-52 bg-[var(--sp-sailcloth)] shadow-[2px_0_0_var(--sp-cool-veil)]")}>
              Name <SortIcon active={sortKey === "name"} dir={sortDir} />
            </th>
            <th {...thProps("nationality", "Nationality", "text-center")}>
              Nationality <SortIcon active={sortKey === "nationality"} dir={sortDir} />
            </th>
            <th {...thProps("gender", "Gender", "text-center")}>
              Gender <SortIcon active={sortKey === "gender"} dir={sortDir} />
            </th>
            <th {...thProps("birthYear", "Birth year", "text-center")}>
              Birth year <SortIcon active={sortKey === "birthYear"} dir={sortDir} />
            </th>
            {raceNumbers.map((raceNumber) => (
              <th key={raceNumber} className="px-2 py-3 text-center">
                R{raceNumber}
              </th>
            ))}
            <th {...thProps("total", "Total", "text-center")}>
              Total <SortIcon active={sortKey === "total"} dir={sortDir} />
            </th>
            <th
              {...thProps("nett", "Nett", "text-center font-black text-[var(--sp-harbour-teal)]")}
            >
              Nett <SortIcon active={sortKey === "nett"} dir={sortDir} />
            </th>
            <th className="px-3 py-3">Percentile</th>
          </tr>
        </thead>
        <tbody>
          {sorted.map((result) => {
            const badge = getPercentileBadge(result.rank, totalFleetSize);
            const overseas = Boolean(result.isOverseasCommitment);
            const dns = Boolean(result.isDns) && !overseas;
            const races = new Map(result.raceResults.map((race) => [race.raceNumber, race]));
            const podiumTint = podiumRowClass(result.rank);
            const crew = crewSummary(result);
            const secondary = secondaryEntryLabel(result);
            return (
              <tr
                key={`${result.sailorId}-${result.regattaId}`}
                className={`border-t border-[var(--sp-cool-veil)] hover:brightness-95 transition-colors ${podiumTint}`}
              >
                <td className={`sp-col-rank sticky left-0 z-10 w-14 min-w-14 max-w-14 px-3 py-3 text-center ${podiumTint || "bg-[var(--sp-warm-white)]"}`}>
                  <RankMedalBadge
                    rank={result.rank}
                    suffix={overseas ? "†" : dns ? "*" : ""}
                    nonPodiumClassName={colors.rank}
                  />
                </td>
                <td className={`sp-col-name sticky left-14 z-10 min-w-40 max-w-52 px-3 py-3 break-words shadow-[2px_0_0_var(--sp-cool-veil)] ${podiumTint || "bg-[var(--sp-warm-white)]"}`}>
                  <div className="flex flex-wrap items-center gap-1.5">
                    <Link
                      href={`/sailors/${result.handle}`}
                      prefetch={false}
                      className={`${colors.link} inline-flex flex-col items-start font-bold text-[var(--sp-harbour-shadow)]`}
                    >
                      <span>{result.sailorName}</span>
                      {secondary && (
                        <span
                          lang={secondary.lang}
                          className="text-xs font-normal leading-tight text-[var(--sp-charcoal)] opacity-75"
                        >
                          {secondary.text}
                        </span>
                      )}
                    </Link>
                    {result.profileClaimed === true && (
                      <span className="inline-flex items-center gap-0.5 rounded-full border border-emerald-200 bg-emerald-50 px-1.5 py-0.5 text-[11px] font-semibold text-emerald-700">
                        <BadgeCheck className="h-3 w-3 shrink-0" aria-hidden="true" />
                        Claimed
                      </span>
                    )}
                  </div>
                  <ClaimProfileLinks
                    result={result}
                    isLoggedIn={effectiveIsLoggedIn}
                    eventRef={eventRef}
                  />
                  {crew && (
                    <p className="mt-0.5 text-[11px] font-semibold text-[var(--sp-harbour-teal)]">
                      Crew · {crew}
                      {result.entrySailNumber ? ` · Sail ${result.entrySailNumber}` : ""}
                    </p>
                  )}
                  {result.participants && result.participants.length > 1 && (
                    <div className="mt-1 flex flex-wrap gap-1 items-center">
                      {result.participants.map((member) => (
                        member.handle ? (
                          <Link prefetch={false}
                            key={member.id || member.handle}
                            href={`/sailors/${member.handle}`}
                            className="inline-flex items-center gap-1 rounded bg-[var(--sp-sailcloth)] px-1.5 py-0.5 text-[11px] font-semibold text-[var(--sp-harbour-shadow)] hover:bg-[var(--sp-cool-veil)] transition-colors border border-[var(--sp-cool-veil)]"
                          >
                            <span className="text-[10px] uppercase font-bold text-[var(--sp-charcoal)] opacity-75">{member.role}:</span>
                            <span className="hover:underline">{member.sailorName || member.sourceName}</span>
                          </Link>
                        ) : null
                      ))}
                    </div>
                  )}
                </td>
                <td className="sp-col-meta px-3 py-3 text-center font-mono text-[var(--sp-charcoal)]">
                  <span className="sp-mobile-meta-label">Nationality: </span>{result.nationality || "—"}
                </td>
                <td className="sp-col-meta px-3 py-3 text-center text-[var(--sp-charcoal)]">
                  <span className="sp-mobile-meta-label">Gender: </span>{formatGenderLabel(result.gender)}
                </td>
                <td className="sp-col-meta px-3 py-3 text-center font-mono text-[var(--sp-charcoal)]">
                  <span className="sp-mobile-meta-label">Born: </span>{result.birthYear ?? "—"}
                </td>
                {raceNumbers.map((raceNumber) => {
                  const race = races.get(raceNumber);
                  return (
                    <td
                      key={raceNumber}
                      data-mobile-label={`R${raceNumber}`}
                      className={`sp-col-race px-2 py-3 text-center font-mono text-xs font-semibold tabular-nums ${raceValueClass(race)}`}
                      title={race?.discarded ? "Discarded score" : race?.scoringCode || undefined}
                    >
                      <RaceScore race={race} raceNumber={raceNumber} />
                    </td>
                  );
                })}
                <td
                  data-mobile-label="Total"
                  className="sp-col-total px-3 py-3 text-center font-mono text-[var(--sp-charcoal-slate)]"
                >
                  {result.totalScore ?? "—"}
                </td>
                <td
                  data-mobile-label="Nett"
                  className="sp-col-nett px-3 py-3 text-center font-mono font-bold text-[var(--sp-harbour-shadow)]"
                >
                  {result.nettScore ?? "—"}
                </td>
                <td className="sp-col-badge px-3 py-3">
                  <div className="flex flex-wrap items-center gap-1.5">
                    {overseas && (
                      <span className="rounded-full border border-sky-200 bg-sky-50 px-2 py-0.5 text-[11px] font-bold text-sky-800">
                        Overseas
                      </span>
                    )}
                    {dns && (
                      <span className="rounded-full border border-rose-200 bg-rose-50 px-2 py-0.5 text-[11px] font-bold text-rose-800">
                        DNS
                      </span>
                    )}
                    <span className={`rounded-full px-2 py-0.5 text-[11px] font-bold ${badge.className}`}>
                      {badge.label}
                    </span>
                    <button
                      type="button"
                      onClick={() => void handleShareRow(result)}
                      aria-label={`Share ${result.sailorName}'s result`}
                      title="Share result"
                      className="inline-flex min-h-9 min-w-9 sm:min-h-8 sm:min-w-8 items-center justify-center rounded-full border border-cool-veil bg-warm-white px-2 py-0.5 text-[11px] font-semibold text-harbour hover:bg-aqua-mist transition-colors cursor-pointer touch-manipulation"
                    >
                      {copiedRowKey === `${result.sailorId}-${result.regattaId}` ? (
                        <Check className="h-3 w-3 text-emerald-600" aria-hidden="true" />
                      ) : (
                        <Share2 className="h-3 w-3" aria-hidden="true" />
                      )}
                    </button>
                  </div>
                </td>
              </tr>
            );
          })}
          {results.length > 0 && sorted.length === 0 ? (
            <tr>
              <td colSpan={8 + raceNumbers.length} className="px-4 py-8 text-center text-sm font-semibold text-slate-soft">
                No sailors match “{searchQuery.trim()}”.
              </td>
            </tr>
          ) : null}
        </tbody>
      </table>
    </div>
  );

  return (
    <>
      {importNotice ? (
        <p role="status" className="rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-950">
          {importNotice}
        </p>
      ) : pendingIdentityReview && results.length < totalFleetSize && (
        <p role="status" className="rounded-xl border border-amber-200 bg-amber-50 px-4 py-3 text-sm text-amber-950">
          Partial import: {results.length} of {totalFleetSize} entries are shown.{" "}
          {totalFleetSize - results.length} entries await sailor identity review.
        </p>
      )}
      {results.length > 0 && (
        <div className="space-y-2.5">
          <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
            <div className="flex flex-1 items-center gap-2 min-w-0">
              <input
                type="search"
                value={searchQuery}
                onChange={(event) => setSearchQuery(event.target.value)}
                placeholder="Filter by sailor, sail no., or country..."
                aria-label="Filter sailors"
                className="min-h-11 w-full sm:max-w-xs rounded-xl border border-cool-veil bg-warm-white px-3 text-base sm:text-sm text-charcoal placeholder:text-slate-soft outline-none focus:border-aqua focus:ring-2 focus:ring-aqua/25"
              />
              {normalizedQuery ? (
                <span className="shrink-0 text-xs font-semibold text-slate-soft">
                  {sorted.length} of {results.length}
                </span>
              ) : null}
            </div>
            {claimedCount > 0 && (
              <span className="inline-flex items-center gap-1.5 self-start sm:self-auto rounded-full border border-emerald-200 bg-emerald-50/80 px-3 py-1 text-xs font-semibold text-emerald-800">
                <BadgeCheck className="h-3.5 w-3.5 text-emerald-600 shrink-0" aria-hidden="true" />
                {claimedCount} of {totalSailorCount} {totalSailorCount === 1 ? "sailor" : "sailors"} {claimedCount === 1 ? "has" : "have"} claimed
              </span>
            )}
            <div className="sm:hidden flex flex-wrap items-center gap-2">
              <label htmlFor={viewId + "-sort"} className="text-xs font-bold uppercase tracking-wide text-slate-soft">Sort</label>
              <select id={viewId + "-sort"} aria-label="Sort results" value={sortKey} onChange={(event) => { setSortKey(event.target.value as SortKey); setSortDir("asc"); }} className="min-h-11 min-w-0 flex-1 rounded-xl border border-cool-veil bg-warm-white px-3 text-base text-charcoal">
                <option value="rank">Rank</option><option value="name">Name</option><option value="nationality">Nationality</option><option value="gender">Gender</option><option value="birthYear">Birth year</option><option value="total">Total</option><option value="nett">Nett</option>
              </select>
              <button type="button" onClick={() => setSortDir((direction) => direction === "asc" ? "desc" : "asc")} className="sp-secondary min-h-11 px-3 text-sm font-semibold" aria-label={sortDir === "asc" ? "Change to descending order" : "Change to ascending order"}>{sortDir === "asc" ? "Ascending" : "Descending"}</button>
            </div>
          </div>
          <ResultScoringGuide codes={results.flatMap((result) => result.raceResults.map((race) => race.scoringCode || ""))} hasDnsEntries={results.some((result) => result.isDns && !result.isOverseasCommitment)} hasOverseasEntries={results.some((result) => result.isOverseasCommitment)} />
          {distinctCountries.length > 1 && (
            <div className="flex items-center gap-1.5 overflow-x-auto pb-1" role="group" aria-label="Filter by country">
              <button
                type="button"
                onClick={() => setCountryFilter("all")}
                className={`min-h-9 shrink-0 rounded-full border px-3 text-xs font-semibold transition-colors cursor-pointer touch-manipulation ${
                  countryFilter === "all"
                    ? "border-harbour bg-harbour text-white"
                    : "border-cool-veil bg-warm-white text-harbour-shadow hover:bg-aqua-mist"
                }`}
              >
                All ({results.length})
              </button>
              {distinctCountries.map((code) => (
                <button
                  key={code}
                  type="button"
                  onClick={() => setCountryFilter((prev) => (prev === code ? "all" : code))}
                  className={`min-h-9 shrink-0 rounded-full border px-3 text-xs font-semibold transition-colors cursor-pointer touch-manipulation ${
                    countryFilter === code
                      ? "border-harbour bg-harbour text-white"
                      : "border-cool-veil bg-warm-white text-harbour-shadow hover:bg-aqua-mist"
                  }`}
                >
                  {code}
                </button>
              ))}
            </div>
          )}
          <p role="status" className="sr-only">Sorted by {sortKey}, {sortDir === "asc" ? "ascending" : "descending"}.</p>
          <p id={viewId + "-scroll-help"} className="hidden sm:block text-xs leading-5 text-slate-soft">
            Scroll across to compare {hasRaceResults ? "race scores and totals" : "totals"}. Rank and sailor names stay in view. Missing scores are shown as —.
          </p>
        </div>
      )}
      {resultsTable}
    </>
  );
}

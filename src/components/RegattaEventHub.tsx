import { hasOverallPrizeWinners } from "@/lib/regattaPrizes";
import { connection } from "next/server";
import { compareClassLabels } from "@/lib/classPresentation";
import { lookupPublicSailorIdentities } from "@/lib/search";
import { RegattaFleetPodium } from "@/components/RegattaFleetPodium";
import { prizeWinnerProfileHandles } from "@/lib/prizeWinnerProfiles";
import { qualifyingParticipation } from "@/lib/qualifyingParticipation";
import { eventHubCategoryLabel, eventHubSplitLabel, groupEventHubCategoryTabs, withPublishedEventSlices } from "@/lib/regattaEventGroups";
import { nationalRankingLabel } from "@/lib/calendar/publicRegattas";
import Link from "next/link";
import { ExternalLink, FileText } from "lucide-react";
import { RegattaOverview } from "@/components/RegattaOverview";
import { DbOffline } from "@/components/DbOffline";
import { PublicRegattaResults } from "@/components/PublicRegattaResults";
import { RegattaPrizeWinners } from "@/components/RegattaPrizeWinners";
import { RankMedalBadge } from "@/components/ui/RankMedalBadge";
import { DbUnavailableError } from "@/db";
import {
  defaultEventFleetKey,
  getSliceResultAvailability,
  getStaticBoardRegatta,
  resolveEventSlices,
  type RegattaEventDef,
  type RegattaEventSliceDef,
  type ResolvedEventSlice,
} from "@/lib/regattaEvents";
import { fillUnlistedPrizeWinners } from "@/lib/prizeWinnersFromResults";
import { getPrizeFleetDefinitions, getPrizeDefinitionsForSheet, prizeNameKey } from "@/lib/regattaPrizes";
import { getCachedPublicRegattas, getResultsForRegatta } from "@/lib/queries";
import type { RegattaRecord } from "@/lib/ranking";
import type { Techno293Regatta } from "@/lib/techno293";
import type { WingfoilRegatta } from "@/lib/wingfoil";

type Props = {
  event: RegattaEventDef;
  /** Requested ?fleet= value; falls back to the first slice with data. */
  activeFleet?: string | null;
  calendarView?: "past" | null;
};

function seriesPageHref(series: RegattaEventSliceDef["series"]): string | null {
  if (series === "x15") return "/classes/x15";
  if (series === "wingfoil") return "/sg/wingfoil";
  if (series === "techno293") return "/sg/techno293";
  if (series === "ilca4") return "/sg/ilca4";
  if (series === "ilca6") return "/sg/ilca6";
  if (series === "ilca7") return "/sg/ilca7";
  if (series === "optimist") return "/sg/optimist/gold";
  if (series === "29er") return "/regattas";
  if (series === "iqfoil") return "/sg/iqfoil";
  return null;
}

function prizeViewForSlice(event: RegattaEventDef, slice: ResolvedEventSlice) {
  if (slice.regatta) {
    const fromRow = getPrizeDefinitionsForSheet(slice.regatta);
    if (fromRow) return fromRow;
  }
  if (!slice.def.prizeFleetName) return null;
  return getPrizeFleetDefinitions(event.slug, slice.def.prizeFleetName);
}

function sliceStatusText(slice: ResolvedEventSlice): string {
  if (slice.regatta) {
    const qualifyingCount = qualifyingParticipation(slice.regatta.slug);
    return `${slice.regatta.totalFleetSize} competitors${qualifyingCount ? ` · ${qualifyingCount} in qualifying` : ""}`;
  }
  const avail = getSliceResultAvailability(slice);
  if (avail.status === "unavailable") {
    return "Results not published yet";
  }
  return avail.label;
}

function EventLinkChip({
  href,
  label,
}: {
  href: string;
  label: string;
}) {
  return (
    <a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      className="inline-flex items-center gap-1.5 rounded-full border border-[var(--sp-harbour-shadow)] bg-[var(--sp-warm-white)] px-3 py-1 text-xs font-bold text-[var(--sp-harbour-shadow)] hover:bg-[var(--sp-sailcloth)] transition-colors"
    >
      <FileText className="h-3 w-3" aria-hidden />
      {label}
      <ExternalLink className="h-2.5 w-2.5" aria-hidden />
    </a>
  );
}


function BoardClassPanel({
  slice,
  profileHandles,
}: {
  slice: RegattaEventSliceDef;
  profileHandles: Record<string, string>;
}) {
  const board = getStaticBoardRegatta(slice) as
    | WingfoilRegatta
    | Techno293Regatta
    | null;
  const classHref = seriesPageHref(slice.series);

  if (!board || !board.results?.length) {
    return (
      <div className="rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-6 text-center shadow-xs">
        <p className="text-sm font-semibold text-[var(--sp-charcoal-slate)]">
          No {slice.label} results published yet.
        </p>
      </div>
    );
  }

  const top3 = board.results.slice(0, 3);

  return (
    <div className="space-y-4">
      {top3.length > 0 && (
        <div className="space-y-2">
          <h3 className="text-xs font-black uppercase tracking-wider text-[var(--sp-slate-soft)]">
            Podium Finishers
          </h3>
          <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
            {top3.map((r) => (
              <div
                key={`${r.rank}-${r.name}`}
                className="flex items-center gap-3 rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-3.5 shadow-2xs"
              >
                <RankMedalBadge rank={r.rank} className="h-7 w-7 text-xs" />
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-bold text-[var(--sp-harbour-shadow)]">
                    {profileHandles[prizeNameKey(r.name)] ? <Link prefetch={false} href={`/sailors/${encodeURIComponent(profileHandles[prizeNameKey(r.name)])}`} className="hover:underline">{r.name}</Link> : r.name}
                  </p>
                  <p className="truncate text-xs text-[var(--sp-charcoal-slate)]">
                    {[r.sailNumber, r.club || r.schoolName].filter(Boolean).join(" · ")}
                  </p>
                </div>
                <div className="text-right">
                  <span className="font-mono text-sm font-black text-[var(--sp-harbour-teal)]">
                    {r.nettScore}
                  </span>
                  <span className="block text-[10px] text-[var(--sp-slate-soft)]">nett</span>
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      <p className="text-[12px] sm:text-xs text-[var(--sp-charcoal-slate)] leading-relaxed">
        {board.dates} · {board.format} · {board.scoringSystem}
      </p>
      <BoardResultsTable results={board.results} />
      {classHref && (
        <p className="text-[13px] text-[var(--sp-slate-soft)]">
          Full {slice.label} series scorecards live on the{" "}
          <Link prefetch={false}
            href={classHref}
            className="font-semibold text-[var(--sp-harbour-teal)] hover:underline"
          >
            {slice.label} page
          </Link>
          .
        </p>
      )}
    </div>
  );
}

type BoardResult = NonNullable<
  (WingfoilRegatta | Techno293Regatta)["results"]
>[number];

function BoardResultsTable({ results }: { results: BoardResult[] }) {
  const raceCount = results.reduce(
    (max, result) => Math.max(max, result.races.length),
    0
  );
  return (
    <div className="sp-regatta-table-wrap overflow-x-auto rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-xs">
      <table className="sp-regatta-table w-full min-w-[720px] text-left text-sm">
        <thead className="bg-[var(--sp-sailcloth)] text-xs uppercase text-[var(--sp-charcoal)] font-bold border-b border-[var(--sp-cool-veil)]">
          <tr>
            <th className="sticky left-0 z-20 w-14 min-w-14 max-w-14 bg-[var(--sp-sailcloth)] px-3 py-3 text-center">Rank</th>
            <th className="sticky left-14 z-20 min-w-40 max-w-52 bg-[var(--sp-sailcloth)] px-3 py-3 shadow-[2px_0_0_var(--sp-cool-veil)]">Name</th>
            <th className="px-3 py-3 text-center">Sail no.</th>
            <th className="px-3 py-3">School / Club</th>
            {Array.from({ length: raceCount }, (_, index) => (
              <th key={index} className="px-2 py-3 text-center">
                R{index + 1}
              </th>
            ))}
            <th className="px-3 py-3 text-center font-black text-[var(--sp-harbour-teal)]">
              Nett
            </th>
          </tr>
        </thead>
        <tbody>
          {results.map((result) => (
            <tr
              key={`${result.rank}-${result.sailNumber}-${result.name}`}
              className="border-t border-[var(--sp-cool-veil)] hover:bg-[var(--sp-sailcloth)]/50 transition-colors"
            >
              <td className="sp-col-rank sticky left-0 z-10 w-14 min-w-14 max-w-14 bg-[var(--sp-warm-white)] px-3 py-3 text-center font-black tabular-nums">
                <RankMedalBadge
                  rank={result.rank}
                  nonPodiumClassName="font-mono text-[var(--sp-harbour-teal)]"
                />
              </td>
              <td className="sp-col-name sticky left-14 z-10 min-w-40 max-w-52 bg-[var(--sp-warm-white)] px-3 py-3 font-bold text-[var(--sp-harbour-shadow)] shadow-[2px_0_0_var(--sp-cool-veil)]">
                {result.name}
              </td>
              <td className="sp-col-meta px-3 py-3 text-center font-mono text-[var(--sp-charcoal-slate)]">
                {result.sailNumber}
              </td>
              <td className="sp-col-meta px-3 py-3 text-[var(--sp-charcoal-slate)]">
                {result.schoolName || result.club || "—"}
              </td>
              {Array.from({ length: raceCount }, (_, index) => {
                const race = result.races[index];
                return (
                  <td
                    key={index}
                    data-mobile-label={`R${index + 1}`}
                    className={`sp-col-race px-2 py-3 text-center font-mono text-xs font-semibold tabular-nums ${
                      !race
                        ? "text-[var(--sp-charcoal-slate)]"
                        : race.isDiscarded
                          ? "text-[var(--sp-charcoal)] line-through"
                          : race.code
                            ? "text-[var(--sp-racing-deep)]"
                            : "text-[var(--sp-charcoal)]"
                    }`}
                    title={race?.isDiscarded ? "Discarded score" : race?.code}
                  >
                    {race ? race.code || race.score : "—"}
                  </td>
                );
              })}
              <td
                data-mobile-label="Nett"
                className="sp-col-nett px-3 py-3 text-center font-mono font-bold tabular-nums text-[var(--sp-harbour-shadow)]"
              >
                {result.nettScore}
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}

async function DbSlicePanel({
  regatta,
  def,
  prizeView,
}: {
  regatta: RegattaRecord;
  def: RegattaEventSliceDef;
  prizeView: ReturnType<typeof prizeViewForSlice>;
}) {
  let results;
  try {
    results = await getResultsForRegatta(regatta.id);
  } catch (error) {
    // A temporary outage must never become the shared cached scorecard.
    await connection();
    const message =
      error instanceof DbUnavailableError ? error.message : "DB error";
    return <DbOffline message={message} />;
  }
  const accent =
    def.series === "ilca4" || def.series === "ilca6" || def.series === "ilca7" || def.series === "29er"
      ? "sky"
      : "orange";
  const eventYear = Number(String(regatta.date || "").slice(0, 4));
  const fleets = prizeView
    ? fillUnlistedPrizeWinners(prizeView.fleets, results, eventYear)
    : [];
  const winners = fleets.flatMap((fleet) =>
    fleet.categories.flatMap((category) => category.winners)
  );
  const profileHandles = prizeWinnerProfileHandles(winners, results);
  return (
    <div className="space-y-3">
      {prizeView && fleets.length > 0 && (
        <RegattaPrizeWinners
          schedule={{ ...prizeView.schedule, fleets }}
          profileHandles={profileHandles}
        />
      )}
      {prizeView?.schedule.recordedPodiumPolicy !== "official-categories-only" &&
        !hasOverallPrizeWinners(fleets) && <RegattaFleetPodium results={results} />}
      <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-[var(--sp-charcoal-slate)]">
        <div className="flex flex-wrap items-center gap-x-2.5 gap-y-1">
          <span className="font-semibold text-[var(--sp-harbour-shadow)]">
            {nationalRankingLabel(regatta)}
          </span>
        </div>
        {regatta.officialResultsUrl && (
          <EventLinkChip href={regatta.officialResultsUrl} label="Official Results" />
        )}
      </div>
      {results.length === 0 ? (
        <div className="rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-6 text-center shadow-xs">
          <p className="text-sm font-semibold text-[var(--sp-charcoal-slate)]">
            No {def.label} results published yet.
          </p>
        </div>
      ) : (
        <PublicRegattaResults
          results={results}
          totalFleetSize={regatta.totalFleetSize}
          raceCount={regatta.raceCount}
          accent={accent}
          eventRef={regatta.slug}
          pendingIdentityReview={regatta.scheduleNotes?.includes("awaiting identity review")}
          importNotice={regatta.scheduleNotes && /Partial import:|combined PY/i.test(regatta.scheduleNotes)
            ? regatta.scheduleNotes : undefined}
        />
      )}
      <p className="text-xs text-[var(--sp-slate-soft)]">
        Parentheses indicate a discarded race score · * DNS · † Overseas commitment
      </p>
    </div>
  );
}

/**
 * Public event hub: one page per physical regatta with a tab per
 * class/division slice (pilot: SNSC 2026).
 */
export async function RegattaEventHub({ event: sourceEvent, activeFleet, calendarView }: Props) {
  let event = sourceEvent;
  let slices: ResolvedEventSlice[];
  try {
    const allRegattas = await getCachedPublicRegattas();
    event = withPublishedEventSlices(event, allRegattas);
    slices = resolveEventSlices(event, allRegattas);
  } catch (error) {
    await connection();
    const message =
      error instanceof DbUnavailableError ? error.message : "DB error";
    return <DbOffline message={message} />;
  }

  const activeKey =
    activeFleet && event.slices.some((s) => s.key === activeFleet)
      ? activeFleet
      : defaultEventFleetKey(event, slices);
  const active = slices.find((s) => s.def.key === activeKey) ?? slices[0];
  if (!active) return null;
  const categoryTabs = groupEventHubCategoryTabs(slices).sort((a, b) => compareClassLabels(a.label, b.label));
  const activeCategory = categoryTabs.find((tab) => tab.slices.some((slice) => slice.def.key === active.def.key)) ?? categoryTabs[0];
  const prizeView = prizeViewForSlice(event, active);
  let staticProfileHandles: Record<string, string> = {};
  if (!active.regatta) {
    const board = getStaticBoardRegatta(active.def);
    const winners = [
      ...(prizeView?.fleets.flatMap((fleet) => fleet.categories.flatMap((category) => category.winners)) || []),
      ...(board?.results?.slice(0, 3).map((row) => ({ sailorName: row.name, sailNumber: row.sailNumber, rank: row.rank, prizeTitle: "" })) || []),
    ];
    const people = await lookupPublicSailorIdentities(
      winners.flatMap((winner) => winner.sailorName.split("/").map((name) => name.trim())),
      winners.map((winner) => winner.sailNumber || "").filter(Boolean)
    ).catch(() => []);
    staticProfileHandles = prizeWinnerProfileHandles(winners, people);
  }

  const hasPublishedResults = slices.some((slice) =>
    slice.regatta
      ? (slice.regatta.raceCount || 0) > 0
      : Boolean(getStaticBoardRegatta(slice.def)?.results?.length)
  );

  return (
    <div className="mx-auto w-full min-w-0 max-w-7xl space-y-4 px-3 py-5 sm:space-y-5 sm:px-4 sm:py-8">
      <RegattaOverview
        name={event.name}
        dates={event.datesText}
        venue={event.venue}
        organiser={event.organizer}
        classes={event.slices.map((slice) => eventHubCategoryLabel(slice))}
        status={hasPublishedResults ? "Results available" : "Event overview"}
        registrationUrl={event.registrationUrl}
        noticeBoardUrl={event.officialNoticeBoardUrl}
        noticeOfRaceUrl={event.noticeOfRaceUrl}
        websiteUrl={event.websiteUrl}
        summary={event.scheduleSummary}
        backHref={calendarView === "past" ? "/calendar?view=past" : "/calendar"}
        compactForResults={hasPublishedResults}
      />
      {event.seriesLinks && event.seriesLinks.length > 0 && (
        <div className="flex flex-wrap items-center gap-2 text-xs">
          <span className="font-bold text-[var(--sp-slate-soft)]">Series:</span>
          {event.seriesLinks.map((sl) => (
            <span
              key={sl.seriesId}
              className="inline-flex items-center gap-1 rounded-lg border border-amber-200 bg-amber-50/70 px-2 py-0.5 text-amber-900 font-semibold"
            >
              <span>{sl.seriesName}</span>
              <span className="text-amber-700 font-mono text-[11px] font-bold">({sl.roundLabel})</span>
            </span>
          ))}
        </div>
      )}

      <div className="space-y-2">
        <nav
          aria-label="Classes at this event"
          className="sp-tabs-scroll border-b border-[var(--sp-cool-veil)]"
          role="tablist"
        >
          {categoryTabs.map((tab) => {
            const isActive = tab.key === activeCategory?.key;
            return (
              <Link prefetch={false}
                key={tab.key}
                href={`/regattas/${encodeURIComponent(event.slug)}/results/${encodeURIComponent(tab.hrefKey)}`}
                role="tab"
                aria-current={isActive ? "page" : undefined}
                aria-selected={isActive}
                className={`
                  relative inline-flex items-center gap-1.5 whitespace-nowrap px-3.5 py-2.5 transition-colors mr-1 last:mr-0
                  border-b-2 -mb-px min-h-11
                  focus-visible:outline-2 focus-visible:outline-[#2D6A6F] focus-visible:rounded
                  ${isActive
                    ? "border-b-[#2D6A6F] text-[#2D6A6F] font-black"
                    : "border-b-transparent text-[var(--sp-charcoal)] font-semibold hover:text-[#2D6A6F] hover:bg-[var(--sp-sailcloth)]"
                  }
                `}
              >
                <span className="text-[13px] leading-tight">
                  {tab.label}
                </span>
                {tab.fleetCount ? (
                  <span className={`rounded-full px-1.5 py-0.5 text-[10px] font-bold tabular-nums ${isActive ? "bg-[var(--sp-aqua-mist)] text-[#2D6A6F]" : "bg-[var(--sp-sailcloth)] text-[var(--sp-slate-soft)]"}`}>
                    {tab.fleetCount}
                  </span>
                ) : null}
              </Link>
            );
          })}
        </nav>
        {activeCategory && activeCategory.slices.length > 1 && (
          <nav aria-label={`${activeCategory.label} fleets`} className="flex flex-wrap gap-2 pt-1">
            {activeCategory.slices.map((slice) => {
              const isActive = slice.def.key === active.def.key;
              const splitLabel = eventHubSplitLabel(slice.def) || slice.def.label;
              return (
                <Link
                  prefetch={false}
                  key={slice.def.key}
                  href={`/regattas/${encodeURIComponent(event.slug)}/results/${encodeURIComponent(slice.def.key)}`}
                  aria-current={isActive ? "page" : undefined}
                  className={`inline-flex min-h-9 items-center rounded-full px-2.5 py-1 text-xs font-bold ${
                    isActive
                      ? "bg-harbour text-white"
                      : "bg-aqua-mist text-harbour hover:bg-harbour hover:text-white"
                  }`}
                >
                  {splitLabel}
                  {slice.regatta?.totalFleetSize ? ` · ${slice.regatta.totalFleetSize}` : ""}
                </Link>
              );
            })}
          </nav>
        )}
        <p className="text-xs font-semibold text-[var(--sp-slate-soft)]">
          {sliceStatusText(active)}
        </p>
      </div>

      {!active.regatta && prizeView && (
        <RegattaPrizeWinners
          schedule={{ ...prizeView.schedule, fleets: prizeView.fleets }}
          profileHandles={staticProfileHandles}
        />
      )}

      {active.regatta ? (
        <DbSlicePanel regatta={active.regatta} def={active.def} prizeView={prizeView} />
      ) : (
        <BoardClassPanel slice={active.def} profileHandles={staticProfileHandles} />
      )}
    </div>
  );
}

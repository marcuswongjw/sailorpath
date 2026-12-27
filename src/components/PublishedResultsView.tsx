import { Pagination } from "@/components/Pagination";
import { resultCoverageLabel } from "@/lib/resultCardStatus";
import Link from "next/link";
import { formatShortDate } from "@/lib/dates";
import { landingRegattaName } from "@/lib/landingContent";
import type { publishedResultsView } from "@/lib/publishedResults";

const controlClassName = "min-h-11 w-full rounded-xl border border-cool-veil bg-white px-3 py-2 text-base sm:text-sm text-charcoal focus-visible:outline-2 focus-visible:outline-harbour";

type ResultsState = ReturnType<typeof publishedResultsView>;

export function PublishedResultsView({ state }: { state: ResultsState }) {
  const { filters, selectedClass, selectedYear, selectedCountry, classes, years, countries, groupedCount, page, pageCards, hasSecondaryFilters, hasAnyFilter } = state;
  return (
    <div className="mx-auto max-w-6xl space-y-7 px-4 py-10 sm:px-6 sm:py-14">
      <header className="max-w-2xl">
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Results</p>
        <h1 className="mt-2 text-3xl font-black tracking-tight text-harbour-shadow sm:text-4xl">Published scorecards</h1>
        <p className="mt-3 text-base leading-7 text-slate-soft">Completed events, grouped with every published fleet on the same card.</p>
      </header>
      <form action="/results" method="get" className="space-y-3 rounded-2xl border border-cool-veil bg-warm-white p-4">
        <div className="grid items-end gap-3 sm:grid-cols-[1fr_12rem_auto]">
          <label className="space-y-1 text-sm font-semibold text-charcoal">
            <span>Search</span>
            <input type="search" name="q" defaultValue={filters.q} placeholder="Event or venue" className={controlClassName} />
          </label>
          <label className="space-y-1 text-sm font-semibold text-charcoal">
            <span>Class</span>
            <select name="class" defaultValue={selectedClass} className={controlClassName}>
              <option value="all">All classes</option>
              {classes.map((boatClass) => <option key={boatClass} value={boatClass}>{boatClass === "ILCA" ? "ILCA (all)" : boatClass}</option>)}
            </select>
          </label>
          <div className="flex items-center gap-2">
            <button type="submit" className="sp-primary min-h-11 flex-1 sm:flex-none rounded-xl px-5 py-2 text-sm font-bold text-white">Filter results</button>
            {hasAnyFilter && (
              <Link href="/results" className="inline-flex min-h-11 items-center rounded-xl border border-cool-veil bg-white px-3 text-xs font-semibold text-harbour hover:bg-sailcloth">
                Clear
              </Link>
            )}
          </div>
        </div>
        <details open={hasSecondaryFilters} className="border-t border-cool-veil pt-3">
          <summary className="w-fit cursor-pointer rounded py-1 text-sm font-semibold text-harbour focus-visible:outline-2 focus-visible:outline-harbour">
            More filters{hasSecondaryFilters ? " · active" : ""}
          </summary>
          <div className="mt-3 grid gap-3 sm:grid-cols-2">
            <label className="space-y-1 text-sm font-semibold text-charcoal">
              <span>Country</span>
              <select name="country" defaultValue={selectedCountry} className={controlClassName}>
                <option value="all">All countries</option>
                {countries.map((country) => <option key={country.code} value={country.code}>{country.name}</option>)}
              </select>
            </label>
            <label className="space-y-1 text-sm font-semibold text-charcoal">
              <span>Year</span>
              <select name="year" defaultValue={selectedYear} className={controlClassName}>
                <option value="all">All years</option>
                {years.map((year) => <option key={year} value={year}>{year}</option>)}
              </select>
            </label>
          </div>
        </details>
        {filters.region && filters.region !== "all" && <input type="hidden" name="region" value={filters.region} />}
      </form>
      <section aria-label="Published scorecards" className="space-y-3">
        {pageCards.length ? pageCards.map((card) => {
          const title = card.groupedEvent ? landingRegattaName(card) : card.name;
          return (
            <article key={card.key} className="rounded-2xl border border-cool-veil bg-warm-white p-5 transition hover:border-harbour/50 hover:shadow-sm">
              <Link prefetch={false} href={card.cardHref} className="block">
                <div className="flex flex-wrap items-start justify-between gap-2">
                  <div>
                    <h2 className="text-lg font-bold text-harbour-shadow">{title}</h2>
                    <p className="mt-1 text-sm text-slate-soft">{formatShortDate(card.date)} · {card.venue || "Venue pending"}</p>
                  </div>
                  {!card.groupedEvent && (
                    <span className="rounded-full bg-aqua-mist px-2.5 py-1 text-xs font-bold text-harbour">{card.fleetLabel}</span>
                  )}
                </div>
                {!card.groupedEvent && card.coverage && resultCoverageLabel(card.coverage) && <p className="mt-2 text-sm text-charcoal">{resultCoverageLabel(card.coverage)}</p>}
                {!card.groupedEvent && (
                  <p className="mt-3 text-sm text-charcoal">{card.fleetSize} sailors in source fleet · {card.raceCount} races</p>
                )}
              </Link>
              {card.groupedEvent && (
                <div className="mt-3 flex flex-wrap gap-2">
                  {card.chips.map((chip) => (
                    <Link
                      prefetch={false}
                      key={chip.label}
                      href={chip.href}
                      className="inline-flex min-h-9 items-center rounded-full bg-aqua-mist px-2.5 py-1 text-xs font-bold text-harbour hover:bg-harbour hover:text-white"
                    >
                      {chip.label}
                    </Link>
                  ))}
                </div>
              )}
            </article>
          );
        }) : (
          <div className="rounded-2xl border border-dashed border-cool-veil p-8 text-center text-sm text-slate-soft">No published scorecards match these filters.</div>
        )}
      </section>
      <Pagination path="/results" filters={filters} page={page} total={groupedCount} />
    </div>
  );
}

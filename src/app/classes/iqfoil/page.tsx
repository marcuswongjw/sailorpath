import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries, sailingClassKeyOf } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "iQFOiL class hub | SailorPath",
  description:
    "iQFOiL is the Olympic one-design hydrofoil windsurfing class. Class specs, sail divisions, Youth & Junior pathway, and published iQFOiL results on SailorPath.",
  alternates: { canonical: "/classes/iqfoil" },
};

export const dynamic = "force-dynamic";

const iqfoilClassHref = "https://www.iqfoilclassofficial.org/";

const quickFacts = [
  { label: "Status", value: "Olympic One-Design", detail: "Men’s & Women’s Windsurfing since Paris 2024" },
  { label: "Senior sails", value: "8.0 m² · 7.3 m²", detail: "Men 8.0 m² · Women 7.3 m² (post-2024 rules)" },
  { label: "Youth & Junior", value: "U19 · U17", detail: "Youth 8.0 / 7.3 m² · Junior 5.0 / 6.0 / 7.0 m²" },
  { label: "Racing formats", value: "Course · Slalom · Marathon", detail: "High-speed foiling from ~6 knots" },
] as const;

const divisions = [
  {
    division: "Junior (U17)",
    sail: "5.0 · 6.0 · 7.0 m²",
    notes: "Entry foiling divisions for youth sailors stepping up from Techno 293",
  },
  {
    division: "Youth Women (U19)",
    sail: "7.3 m²",
    notes: "Bridges junior foiling directly into the Women’s Senior fleet",
  },
  {
    division: "Youth Men (U19)",
    sail: "8.0 m²",
    notes: "Matches the updated Men’s Senior sail area for a direct pathway",
  },
  {
    division: "Senior Women",
    sail: "7.3 m²",
    notes: "Olympic Women’s Windsurfing configuration",
  },
  {
    division: "Senior Men",
    sail: "8.0 m²",
    notes: "Olympic Men’s Windsurfing configuration (downscaled from 9.0 m² after Paris 2024)",
  },
] as const;

const history = [
  {
    year: "2019",
    title: "Selected for the Olympic Games",
    body: "World Sailing selected the Starboard iQFOiL one-design hydrofoil windsurfing package to replace the RS:X as the Olympic windsurfing equipment from Paris 2024.",
    href: iqfoilClassHref,
    source: "iQFOiL Class",
  },
  {
    year: "2024",
    title: "Olympic debut in Marseille",
    body: "iQFOiL made its Olympic debut at Paris 2024 with course racing, sprint slalom, and marathon formats across Men’s and Women’s fleets.",
    href: iqfoilClassHref,
    source: "iQFOiL Class",
  },
  {
    year: "2025+",
    title: "Accessible Olympic sail sizing",
    body: "Following Paris 2024, the class and World Sailing adopted 8.0 m² sails for Men and 7.3 m² sails for Women, aligning Senior and Youth U19 rig sizes and lowering the weight barrier.",
    href: iqfoilClassHref,
    source: "iQFOiL Class",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=iQFOiL", "All published iQFOiL results worldwide"],
  ["/results?class=iQFOiL&country=SGP", "Singapore iQFOiL results"],
  ["/sg/iqfoil", "Singapore iQFOiL overview & results"],
  ["/classes/techno293", "Techno 293 class hub, the youth windsurfing pathway"],
  ["/classes/x15", "X-15 class hub, one-design wingfoil racing"],
] as const;

async function iqfoilHubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentSheets: RegattaRecord[];
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find(
      (item) => item.name === "iQFOiL",
    );
    const recentSheets = regattas
      .filter(
        (row) =>
          sailingClassKeyOf(row.boatClass) === "iqfoil" &&
          (row.importedEntryCount ?? row.totalFleetSize) > 0,
      )
      .sort(
        (a, b) =>
          (b.endDate || b.date).localeCompare(a.endDate || a.date) ||
          a.name.localeCompare(b.name),
      )
      .slice(0, 6);
    return { summary, recentSheets };
  } catch {
    return { summary: undefined, recentSheets: [] };
  }
}

export default async function IqfoilClassHub() {
  const { summary: results, recentSheets } = await iqfoilHubData();
  const resultsNote = results
    ? `${results.sheetCount} published ${results.sheetCount === 1 ? "sheet" : "sheets"}${
        results.latestDate ? ` · Latest ${formatShortDate(results.latestDate)}` : ""
      }.`
    : null;

  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-6 sm:space-y-12 sm:px-6 sm:py-12">
      {/* HERO & QUICK FACTS */}
      <header className="overflow-hidden rounded-3xl border border-harbour/15 bg-harbour-shadow text-sailcloth shadow-md">
        <div className="grid gap-6 px-5 py-6 sm:gap-8 sm:px-10 sm:py-10 lg:grid-cols-[1.08fr_1fr] lg:items-center">
          <div className="min-w-0">
            <span className="inline-flex rounded-full border border-soft-aqua/30 bg-white/10 px-3 py-1 text-xs font-bold uppercase tracking-[0.14em] text-soft-aqua">
              Class hub · Olympic Foiling Windsurfing
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              iQFOiL
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              The Olympic one-design hydrofoil windsurfing class. Strict one-design boards,
              foils, and sails let sailors race course, sprint slalom, and marathon formats
              from Youth U17 through the Olympic Games.
            </p>

            <nav
              aria-label="On this iQFOiL page"
              className="-mx-5 mt-5 flex gap-2 overflow-x-auto overscroll-x-contain px-5 pb-1 text-xs font-bold sm:mx-0 sm:mt-6 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0 sm:text-sm"
            >
              {[
                ["#results", "Published results"],
                ["#divisions", "Divisions & sails"],
                ["#history", "Class history"],
                ["#sailorpath", "On SailorPath"],
              ].map(([href, label]) => (
                <a
                  key={href}
                  href={href}
                  className="inline-flex min-h-10 shrink-0 items-center rounded-xl border border-soft-aqua/30 bg-white/10 px-3.5 py-2 text-sailcloth transition hover:border-soft-aqua hover:bg-white/15 focus-visible:outline-2 focus-visible:outline-offset-4"
                >
                  {label}
                </a>
              ))}
            </nav>

            <div className="mt-5 flex flex-wrap gap-3">
              <a
                href={iqfoilClassHref}
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                iQFOiL Class
              </a>
              <Link
                href="/classes"
                className="inline-flex items-center gap-2 rounded-xl border border-soft-aqua/40 px-4 py-2.5 text-sm font-bold text-sailcloth hover:bg-white/10"
              >
                All classes
              </Link>
            </div>
          </div>

          <div className="min-w-0 overflow-hidden rounded-2xl border border-soft-aqua/25 bg-white/5 shadow-inner">
            <div className="relative aspect-[16/10] w-full overflow-hidden bg-harbour sm:aspect-[3/2]">
              {/* eslint-disable-next-line @next/next/no-img-element -- LCP hero image with explicit dimensions and high fetchpriority */}
              <img
                src="/classes/iqfoil/iqfoil-brest-2023.jpg"
                alt="Hélène Noesmoen foiling on an iQFOiL hydrofoil windsurfing board in Brest"
                fetchPriority="high"
                width="1280"
                height="853"
                className="block h-full w-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-harbour-shadow/95 via-harbour-shadow/25 to-transparent" />
              {results ? (
                <div className="absolute top-3 left-3 flex flex-wrap items-center gap-1.5 sm:gap-2">
                  <span className="rounded-full bg-soft-aqua px-2.5 py-1 text-[11px] font-bold text-harbour-shadow shadow-xs sm:px-3 sm:text-xs">
                    {results.sheetCount} published {results.sheetCount === 1 ? "sheet" : "sheets"}
                  </span>
                  {results.latestDate ? (
                    <span className="rounded-full bg-harbour-shadow/85 px-2.5 py-1 text-[11px] font-semibold text-sailcloth backdrop-blur-xs sm:px-3 sm:text-xs">
                      Latest {formatShortDate(results.latestDate)}
                    </span>
                  ) : null}
                </div>
              ) : null}
              <div className="absolute right-3 bottom-3 left-3 sm:right-4 sm:left-4">
                <p className="text-xs font-semibold text-soft-aqua">
                  iQFOiL hydrofoil windsurfing in Brest · Photo: IPoriel / Wikimedia Commons (CC BY-SA 4.0)
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Senior, Youth &amp; Junior iQFOiL scorecards from Singapore and international events
              </p>
              <Link
                href="/results?class=iQFOiL"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="iQFOiL class quick facts"
          className="grid grid-cols-2 gap-px border-t border-soft-aqua/15 bg-soft-aqua/15 lg:grid-cols-4"
        >
          {quickFacts.map((fact) => (
            <div key={fact.label} className="min-w-0 bg-harbour-shadow/95 px-4 py-3.5 sm:px-6 sm:py-4">
              <dt className="text-[10px] font-bold uppercase tracking-wider text-soft-aqua/80 sm:text-[11px]">
                {fact.label}
              </dt>
              <dd className="mt-1 text-sm font-black text-sailcloth sm:text-base">{fact.value}</dd>
              <dd className="mt-0.5 text-[11px] leading-4 text-soft-aqua/75 sm:text-xs">{fact.detail}</dd>
            </div>
          ))}
        </dl>
      </header>

      {/* RECENT PUBLISHED IQFOIL SHEETS */}
      <section id="results" aria-labelledby="iqfoil-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="iqfoil-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published iQFOiL results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published iQFOiL regatta scorecards on SailorPath. ${resultsNote}`
                : "Published iQFOiL scorecards from Singapore and international events."}
            </p>
          </div>
          <Link
            href="/results?class=iQFOiL"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse iQFOiL results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
          </Link>
        </div>

        {recentSheets.length ? (
          <ul className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {recentSheets.map((sheet) => (
              <li key={sheet.slug}>
                <Link
                  href={`/regattas/${encodeURIComponent(sheet.eventSlug || sheet.slug)}`}
                  className="flex h-full flex-col rounded-2xl border border-cool-veil bg-warm-white p-4 transition hover:border-harbour/60"
                >
                  <span className="text-sm font-bold text-harbour-shadow">{sheet.name}</span>
                  <span className="mt-1 text-xs text-slate-soft">
                    {formatShortDate(sheet.endDate || sheet.date)}
                    {sheet.totalFleetSize ? ` · ${sheet.totalFleetSize} sailors` : ""}
                    {sheet.raceCount ? ` · ${sheet.raceCount} ${sheet.raceCount === 1 ? "race" : "races"}` : ""}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        ) : null}
      </section>

      {/* DIVISIONS & SAILS */}
      <section id="divisions" aria-labelledby="iqfoil-divisions-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Equipment &amp; pathway</p>
          <h2 id="iqfoil-divisions-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
            iQFOiL divisions &amp; sail sizes
          </h2>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-soft">
            One-design boards and hydrofoils are paired with division-matched sail areas so junior
            and youth riders can progress smoothly into the Olympic Senior fleets.
          </p>
          <ul role="list" className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {divisions.map((item) => (
              <li key={item.division} className="rounded-xl border border-cool-veil/90 bg-aqua-mist/25 p-4">
                <div className="flex items-center justify-between gap-2">
                  <span className="text-sm font-black text-harbour-shadow">{item.division}</span>
                  <span className="rounded-md bg-warm-white px-2 py-0.5 text-xs font-bold text-harbour shadow-2xs">
                    {item.sail}
                  </span>
                </div>
                <p className="mt-2 text-xs leading-5 text-slate-soft">{item.notes}</p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      {/* CLASS HISTORY */}
      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="iqfoil-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
        <h2 id="iqfoil-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          From Olympic selection to global foiling pathway
        </h2>
        <ol className="mt-5 space-y-4 border-l border-cool-veil pl-5">
          {history.map((item) => (
            <li key={item.year} className="relative">
              <span className="absolute -left-[1.84rem] top-1.5 h-2.5 w-2.5 rounded-full bg-harbour" />
              <p className="text-sm font-black text-harbour">{item.year}</p>
              <h3 className="mt-0.5 text-sm font-bold text-charcoal">{item.title}</h3>
              <p className="mt-1 text-sm leading-6 text-slate-soft">{item.body}</p>
              <a
                href={item.href}
                target="_blank"
                rel="noreferrer"
                className="mt-1 inline-flex items-center gap-1 text-xs font-semibold text-harbour hover:underline"
              >
                <ExternalLink className="h-3.5 w-3.5" />
                {item.source}
              </a>
            </li>
          ))}
        </ol>
      </section>

      {/* ON SAILORPATH */}
      <section id="sailorpath" aria-labelledby="iqfoil-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="iqfoil-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Published iQFOiL scorecards from Singapore and international events, alongside the
          Techno 293 youth windsurfing pathway.
          {resultsNote ? ` ${resultsNote}` : ""}
        </p>
        <ul className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {sailorPathLinks.map(([href, label]) => (
            <li key={href}>
              <Link
                href={href}
                className="flex h-full items-center justify-between rounded-2xl border border-cool-veil bg-warm-white p-4 text-sm font-bold text-harbour-shadow transition hover:border-harbour/35"
              >
                <span>{label}</span>
                <span aria-hidden className="text-harbour">→</span>
              </Link>
            </li>
          ))}
        </ul>
      </section>

      <ClassHubFooter
        links={[
          { href: iqfoilClassHref, label: "iQFOiL Class", external: true },
          { href: "/results?class=iQFOiL", label: "iQFOiL results" },
        ]}
      />
    </div>
  );
}

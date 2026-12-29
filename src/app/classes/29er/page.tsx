import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries, sailingClassKeyOf } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "29er class hub | SailorPath",
  description:
    "The 29er is the international youth double-handed high-performance skiff designed by Julian Bethwaite. Class specs, 49er/49erFX pathway, and published 29er results on SailorPath.",
  alternates: { canonical: "/classes/29er" },
};

export const dynamic = "force-dynamic";

const class29erHref = "https://www.29er.org/";

const quickFacts = [
  { label: "Hull length", value: "4.45 m", detail: "High-performance double-handed skiff" },
  { label: "Upwind sail area", value: "12.5 m²", detail: "Mainsail & self-tacking jib" },
  { label: "Asymmetric spinnaker", value: "15.00 m²", detail: "Retractable bowsprit gennaker" },
  { label: "Crew setup", value: "2 sailors · 1 trapeze", detail: "Youth pathway to 49er & 49erFX" },
] as const;

const history = [
  {
    year: "1997–1998",
    title: "Designed by Julian Bethwaite",
    body: "Australian designer Julian Bethwaite designed the 29er in 1997 (first built in 1998) as a smaller, accessible youth skiff built on the same high-speed planing principles as the Olympic 49er.",
    href: class29erHref,
    source: "International 29er Class",
  },
  {
    year: "Youth Worlds",
    title: "World Sailing Youth skiff pathway",
    body: "The 29er became the global youth double-handed skiff class, raced at the Youth Sailing World Championships in Male/Mixed and Female divisions as the stepping stone into the Olympic 49er and 49erFX.",
    href: class29erHref,
    source: "International 29er Class",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=29er", "All published 29er results worldwide"],
  ["/results?class=29er&country=SGP", "Singapore 29er results"],
  ["/classes/420", "420 class hub, double-handed trapeze dinghy"],
  ["/classes", "Explore all classes on SailorPath"],
] as const;

async function class29erHubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentSheets: RegattaRecord[];
  hasSingaporeSheets: boolean;
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find(
      (item) => item.name === "29er",
    );
    const matching = regattas.filter(
      (row) =>
        sailingClassKeyOf(row.boatClass) === "29er" &&
        (row.importedEntryCount ?? row.totalFleetSize) > 0,
    );
    const hasSingaporeSheets = matching.some(
      (row) => (row.geography || "").toUpperCase() === "SGP",
    );
    const recentSheets = matching
      .sort(
        (a, b) =>
          (b.endDate || b.date).localeCompare(a.endDate || a.date) ||
          a.name.localeCompare(b.name),
      )
      .slice(0, 6);
    return { summary, recentSheets, hasSingaporeSheets };
  } catch {
    return { summary: undefined, recentSheets: [], hasSingaporeSheets: false };
  }
}

export default async function Class29erHub() {
  const { summary: results, recentSheets, hasSingaporeSheets } = await class29erHubData();
  const visibleSailorPathLinks = sailorPathLinks.filter(
    ([href]) => hasSingaporeSheets || !href.includes("country=SGP"),
  );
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
              Class hub · Youth One-Design Skiff
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              29er
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              A fast, strict one-design double-handed skiff with a single trapeze and
              asymmetric spinnaker, serving as the international youth pathway into the
              Olympic 49er and 49erFX classes.
            </p>

            <nav
              aria-label="On this 29er page"
              className="-mx-5 mt-5 flex gap-2 overflow-x-auto overscroll-x-contain px-5 pb-1 text-xs font-bold sm:mx-0 sm:mt-6 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0 sm:text-sm"
            >
              {[
                ["#results", "Published results"],
                ["#boat", "The boat & pathway"],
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
                href={class29erHref}
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                International 29er Class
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
                src="/classes/29er/29er-gennaker-2021.jpg"
                alt="29er youth skiffs racing downwind under asymmetric spinnakers with crews on trapeze"
                fetchPriority="high"
                width="1280"
                height="748"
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
                  29er fleet racing downwind under gennakers · Photo: Mef.ellingen / Wikimedia Commons (CC BY-SA 4.0)
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Published 29er regatta scorecards with connected helm &amp; crew records
              </p>
              <Link
                href="/results?class=29er"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="29er class quick facts"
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

      {/* RECENT PUBLISHED 29ER SHEETS */}
      <section id="results" aria-labelledby="class29er-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="class29er-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published 29er results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published 29er regatta scorecards on SailorPath. ${resultsNote}`
                : "Published 29er scorecards from Singapore and international events."}
            </p>
          </div>
          <Link
            href="/results?class=29er"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse 29er results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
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
                    {sheet.totalFleetSize ? ` · ${sheet.totalFleetSize} boats` : ""}
                    {sheet.raceCount ? ` · ${sheet.raceCount} ${sheet.raceCount === 1 ? "race" : "races"}` : ""}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        ) : null}
      </section>

      {/* THE BOAT & PATHWAY */}
      <section id="boat" aria-label="29er class description" className="scroll-mt-20 grid gap-4 md:grid-cols-2 sm:scroll-mt-24">
        <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">The boat</p>
          <h2 className="mt-2 text-lg font-black text-harbour-shadow">Strict one-design skiff</h2>
          <p className="mt-2 text-sm leading-6 text-slate-soft">
            At 4.45 m long with a 12.5 m² upwind sail plan (fully battened mainsail and self-tacking jib)
            plus a 15.00 m² asymmetric spinnaker on a retractable bowsprit, the 29er planes quickly
            both upwind and downwind with the crew on a single trapeze.
          </p>
        </article>
        <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Who races it</p>
          <h2 className="mt-2 text-lg font-black text-harbour-shadow">Youth skiff pathway</h2>
          <p className="mt-2 text-sm leading-6 text-slate-soft">
            Contested in Open, Female, Mixed, and Under 17 divisions at 29er World and continental
            championships, developing apparent-wind skiff handling for teams progressing into the
            Olympic 49er and 49erFX classes.
          </p>
        </article>
      </section>

      {/* CLASS HISTORY */}
      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="class29er-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
        <h2 id="class29er-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          From Sydney skiff design to Youth Worlds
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
      <section id="sailorpath" aria-labelledby="class29er-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="class29er-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Published 29er regatta scorecards linking both helm and crew profiles across regional and international events.
          {resultsNote ? ` ${resultsNote}` : ""}
        </p>
        <ul className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {visibleSailorPathLinks.map(([href, label]) => (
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
          { href: class29erHref, label: "International 29er Class", external: true },
          { href: "/results?class=29er", label: "29er results" },
        ]}
      />
    </div>
  );
}

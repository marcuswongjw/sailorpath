import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries, sailingClassKeyOf } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "420 class hub | SailorPath",
  description:
    "The International 420 is the classic youth double-handed trapeze and spinnaker dinghy designed by Christian Maury. Class specs, 470 pathway, and published 420 results on SailorPath.",
  alternates: { canonical: "/classes/420" },
};

export const dynamic = "force-dynamic";

const class420Href = "https://www.420sailing.org/";

const quickFacts = [
  { label: "Hull length", value: "4.20 m", detail: "Named for its 4.20 m overall length" },
  { label: "Upwind sail area", value: "10.25 m²", detail: "7.45 m² mainsail + 2.8 m² jib" },
  { label: "Jib & spinnaker", value: "2.8 · 9.0 m²", detail: "Headsail and symmetrical spinnaker" },
  { label: "Crew setup", value: "2 sailors", detail: "Classic youth pathway to Olympic 470" },
] as const;

const history = [
  {
    year: "1959",
    title: "Designed by Christian Maury in France",
    body: "French naval architect Christian Maury designed the 4.20-metre fibreglass dinghy for the Socoa sailing school, creating a light, responsive two-person trainer with trapeze and spinnaker.",
    href: class420Href,
    source: "International 420 Class",
  },
  {
    year: "Global youth class",
    title: "Pathway into the Olympic 470",
    body: "Raced across more than 40 nations in Open, Women’s, Mixed, and Under 17 divisions, the International 420 has long been the primary youth double-handed dinghy feeding the Olympic Mixed 470.",
    href: class420Href,
    source: "International 420 Class",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=420", "All published 420 results worldwide"],
  ["/results?class=420&country=SGP", "Singapore 420 results"],
  ["/classes/29er", "29er class hub, youth double-handed skiff"],
  ["/classes", "Explore all classes on SailorPath"],
] as const;

async function class420HubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentSheets: RegattaRecord[];
  hasSingaporeSheets: boolean;
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find(
      (item) => item.name === "420",
    );
    const matching = regattas.filter(
      (row) =>
        sailingClassKeyOf(row.boatClass) === "420" &&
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

export default async function Class420Hub() {
  const { summary: results, recentSheets, hasSingaporeSheets } = await class420HubData();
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
              Class hub · International Double-Handed Dinghy
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              420
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              The 4.20-metre double-handed trapeze and spinnaker dinghy administered by
              the International 420 Class Association — a cornerstone of youth team
              racing and the direct pathway into the Olympic Mixed 470.
            </p>

            <nav
              aria-label="On this 420 page"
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
                href={class420Href}
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                International 420 Class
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
                src="/classes/420/420-spain-racing.jpg"
                alt="A two-person crew racing an International 420 dinghy through waves in Spain"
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
                  International 420 dinghy racing in Spain · Photo: Iván Morales Velázquez / Wikimedia Commons (CC BY-SA 4.0)
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Published 420 regatta scorecards with connected helm &amp; crew records
              </p>
              <Link
                href="/results?class=420"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="420 class quick facts"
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

      {/* RECENT PUBLISHED 420 SHEETS */}
      <section id="results" aria-labelledby="class420-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="class420-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published 420 results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published 420 regatta scorecards on SailorPath. ${resultsNote}`
                : "Published 420 scorecards from Singapore and international events."}
            </p>
          </div>
          <Link
            href="/results?class=420"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse 420 results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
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
      <section id="boat" aria-label="420 class description" className="scroll-mt-20 grid gap-4 md:grid-cols-2 sm:scroll-mt-24">
        <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">The boat</p>
          <h2 className="mt-2 text-lg font-black text-harbour-shadow">Classic trapeze &amp; spinnaker dinghy</h2>
          <p className="mt-2 text-sm leading-6 text-slate-soft">
            At 4.20 m overall, the International 420 carries a 10.25 m² combined upwind sail area
            (7.45 m² mainsail and 2.8 m² headsail) plus a 9.0 m² symmetrical spinnaker. A single
            trapeze and pole-flown spinnaker make it a two-person trainer for boat-handling, rig
            tuning, and fleet racing.
          </p>
        </article>
        <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Who races it</p>
          <h2 className="mt-2 text-lg font-black text-harbour-shadow">Youth &amp; 470 pathway</h2>
          <p className="mt-2 text-sm leading-6 text-slate-soft">
            Raced in Open, Women’s, Mixed, and Under 17 divisions at 420 World Championships and
            Youth Sailing World Championships, preparing helm-and-crew partnerships for the Olympic
            Mixed 470 and collegiate dinghy sailing.
          </p>
        </article>
      </section>

      {/* CLASS HISTORY */}
      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="class420-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
        <h2 id="class420-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          From Socoa in 1959 to a global youth fleet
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
      <section id="sailorpath" aria-labelledby="class420-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="class420-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Published 420 regatta scorecards linking both helm and crew profiles across regional and international events.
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
          { href: class420Href, label: "International 420 Class", external: true },
          { href: "/results?class=420", label: "420 results" },
        ]}
      />
    </div>
  );
}

import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries, sailingClassKeyOf } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "ILCA 4 class hub | SailorPath",
  description:
    "The ILCA 4 (formerly Laser 4.7) is the youth single-handed dinghy pathway class. Class overview from ILCA, plus SailorPath Singapore standings, selection, and published results.",
  alternates: { canonical: "/classes/ilca4" },
};

export const dynamic = "force-dynamic";

const ilcaHandbookHref =
  "https://ilcasailing.org/wp-content/uploads/2026/08/HANDBOOK-2026-with-Aug-26-Updates-LR.pdf";
const ilcaYouthWorldsHref =
  "https://2026ilca4youth.ilca-worlds.org/wp-content/uploads/sites/34/2025/09/NOR-2026-ILCA-4Y-DEN-Final.pdf";

const quickFacts = [
  { label: "Hull length", value: "4.23 m", detail: "Shared ILCA one-design hull" },
  { label: "Sail area", value: "4.70 m²", detail: "About 33% smaller than ILCA 7" },
  { label: "Rig setup", value: "Pre-bent lower mast", detail: "Swap lower mast & sail to step up" },
  { label: "Youth bands", value: "Under 16 & Under 18", detail: "Plus open racing for lighter sailors" },
] as const;

const pathwayRigs = [
  {
    rig: "ILCA 4",
    formerName: "Laser 4.7",
    sailArea: "4.70 m²",
    role: "Youth entry rig after Optimist; lighter sailors",
    current: true,
    href: null,
  },
  {
    rig: "ILCA 6",
    formerName: "Laser Radial",
    sailArea: "5.76 m²",
    role: "Youth pathway & Women’s Olympic single-handed class",
    current: false,
    href: "/classes/ilca6",
  },
  {
    rig: "ILCA 7",
    formerName: "Laser Standard",
    sailArea: "7.06 m²",
    role: "Full-rig Men’s Olympic single-handed class",
    current: false,
    href: "/classes/ilca7",
  },
] as const;

const history = [
  {
    year: "1971",
    title: "The Laser as a one-design dinghy",
    body: "Bruce Kirby’s Laser used one hull, one rig, and identical fittings so racing would turn on the sailor. ILCA later kept that hull and added smaller rigs for lighter sailors.",
    href: "https://ilca.au/about-us/",
    source: "ILCA Australia class history",
  },
  {
    year: "4.7 rig",
    title: "A lighter pathway rig",
    body: "The ILCA 4 uses the same hull with a short pre-bent lower mast and a 4.70 m² sail, about 33% smaller than the ILCA 7. ILCA describes it as the rig for lighter sailors graduating from Optimist.",
    href: ilcaHandbookHref,
    source: "ILCA handbook",
  },
  {
    year: "2019–2020",
    title: "Laser 4.7 becomes ILCA 4",
    body: "The Laser class was renamed ILCA. The 4.7 rig is now ILCA 4, the youth step from Optimist toward ILCA 6 and ILCA 7.",
    href: "https://ilca.au/about-us/",
    source: "ILCA Australia class history",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=ILCA%204", "All published ILCA 4 results worldwide"],
  ["/results?class=ILCA%204&country=SGP", "Singapore ILCA 4 results"],
  ["/sg/ilca4", "Singapore ILCA 4 National Ranking (Best 3 of 5)"],
  ["/sg/ilca4/selection", "Singapore ILCA 4 National Squad selection (member access)"],
  ["/sailors?fleet=ilca4", "Browse ILCA 4 sailor directory"],
  ["/sg/ilca6", "Singapore ILCA 6 ranking, the next pathway class"],
] as const;

async function ilca4HubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentSheets: RegattaRecord[];
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find(
      (item) => item.name === "ILCA 4",
    );
    const recentSheets = regattas
      .filter(
        (row) =>
          sailingClassKeyOf(row.boatClass) === "ilca4" &&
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

export default async function Ilca4ClassHub() {
  const { summary: results, recentSheets } = await ilca4HubData();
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
              Class hub · ILCA One-Design
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              ILCA 4
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              The youth single-handed dinghy pathway class (4.70 m² rig) administered
              by the International Laser Class Association (ILCA), bridging junior
              classes into Olympic ILCA 6 and ILCA 7 sailing.
            </p>

            <nav
              aria-label="On this ILCA 4 page"
              className="-mx-5 mt-5 flex gap-2 overflow-x-auto overscroll-x-contain px-5 pb-1 text-xs font-bold sm:mx-0 sm:mt-6 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0 sm:text-sm"
            >
              {[
                ["#results", "Published results"],
                ["#pathway", "Boat & ILCA pathway"],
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
                href="https://www.ilcasailing.org/"
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                ILCA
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
                src="/news/snsc-2026-ilca-fleet.webp"
                alt="A line of ILCA dinghies beside a race committee boat on the water at the 2026 Singapore National Sailing Championships"
                fetchPriority="high"
                width="1600"
                height="1067"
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
                  ILCA fleet at the 2026 Singapore National Sailing Championships · Photo: Singapore Sailing Federation event album
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Singapore ranking, selection trials &amp; worldwide ILCA 4 scorecards
              </p>
              <Link
                href="/results?class=ILCA%204"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="ILCA 4 class quick facts"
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

      {/* RECENT PUBLISHED ILCA 4 SHEETS */}
      <section id="results" aria-labelledby="ilca4-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="ilca4-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published ILCA 4 results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published ILCA 4 regatta scorecards on SailorPath. ${resultsNote}`
                : "Published ILCA 4 scorecards from Singapore and worldwide events."}
            </p>
          </div>
          <Link
            href="/results?class=ILCA%204"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse ILCA 4 results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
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

      {/* THE BOAT, ELIGIBILITY & ILCA RIG PATHWAY */}
      <section id="pathway" aria-label="ILCA 4 class description" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="grid gap-4 md:grid-cols-2">
          <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">The boat</p>
            <h2 className="mt-2 text-lg font-black text-harbour-shadow">Strict one-design</h2>
            <p className="mt-2 text-sm leading-6 text-slate-soft">
              Uses the standard 4.23 m ILCA hull with a shorter pre-bent lower mast and 4.70 m² sail,
              allowing sailors to step up to ILCA 6 and ILCA 7 by changing only the lower mast and sail.
            </p>
          </article>
          <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Who races it</p>
            <h2 className="mt-2 text-lg font-black text-harbour-shadow">Youth U16 and U18</h2>
            <p className="mt-2 text-sm leading-6 text-slate-soft">
              ILCA youth events use the age a sailor becomes in the championship year.
              The ILCA 4 prize bands are Under 16 and Under 18. The 2026 ILCA 4 Youth
              World Championship was open to sailors at least 12 and not yet 18 in that year.
              ILCA also allows open ILCA 4 racing for lighter sailors of any age.
            </p>
          </article>
        </div>

        <div className="grid gap-5 lg:grid-cols-[1.15fr_0.95fr] lg:items-stretch">
          <div className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">One hull, three rigs</p>
            <h2 className="mt-1 text-lg font-black text-harbour-shadow sm:text-xl">
              The ILCA rig pathway
            </h2>
            <p className="mt-2 text-sm leading-6 text-slate-soft">
              Every ILCA dinghy shares the same 4.23 m hull, top mast, boom, and foils. Sailors move up as they grow by changing only the lower mast section and sail.
            </p>
            <ul role="list" className="mt-4 grid gap-3 sm:grid-cols-3">
              {pathwayRigs.map((item) => (
                <li
                  key={item.rig}
                  className={`flex flex-col justify-between rounded-xl border p-3.5 ${
                    item.current
                      ? "border-harbour bg-aqua-mist/45"
                      : "border-cool-veil/90 bg-aqua-mist/20"
                  }`}
                >
                  <div>
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-sm font-black text-harbour-shadow">{item.rig}</span>
                      <span className="rounded-md bg-warm-white px-2 py-0.5 text-xs font-bold text-harbour shadow-2xs">
                        {item.sailArea}
                      </span>
                    </div>
                    <p className="mt-1 text-[11px] font-semibold text-slate-soft">
                      Formerly {item.formerName}
                    </p>
                    <p className="mt-2 text-xs leading-5 text-charcoal">{item.role}</p>
                  </div>
                  {item.href ? (
                    <Link
                      href={item.href}
                      className="mt-3 inline-flex items-center gap-1 text-xs font-bold text-harbour hover:underline"
                    >
                      Explore {item.rig} →
                    </Link>
                  ) : (
                    <span className="mt-3 text-xs font-bold text-harbour">Current hub</span>
                  )}
                </li>
              ))}
            </ul>
          </div>

          <figure className="flex flex-col justify-between overflow-hidden rounded-2xl border border-cool-veil bg-warm-white">
            <div className="aspect-[3/2] w-full overflow-hidden bg-harbour-shadow">
              {/* eslint-disable-next-line @next/next/no-img-element -- Self-hosted ILCA fleet photo with lazy loading and explicit dimensions */}
              <img
                src="/news/australia-youth-championships.jpg"
                alt="ILCA fleet racing on the River Derwent in Hobart at the 2026 ILCA Oceania & Australian Open & Youth Championships"
                loading="lazy"
                width="800"
                height="533"
                className="block h-full w-full object-cover"
              />
            </div>
            <figcaption className="p-4 text-xs leading-5 text-slate-soft">
              <span className="font-bold text-harbour-shadow">ILCA fleet racing:</span>{" "}
              River Derwent in Hobart during the 2026 ILCA Oceania &amp; Australian Open &amp; Youth Championships. Photo © Jane Austin / via Sail-World.
            </figcaption>
          </figure>
        </div>
      </section>

      {/* CLASS HISTORY */}
      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="ilca4-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
        <h2 id="ilca4-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          From the Laser 4.7 to the global youth pathway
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
        <p className="mt-5 text-sm leading-6 text-slate-soft">
          Age bands and Youth Worlds eligibility come from the{" "}
          <a href={ilcaHandbookHref} target="_blank" rel="noreferrer" className="font-semibold text-harbour hover:underline">
            ILCA handbook
          </a>{" "}
          and the{" "}
          <a href={ilcaYouthWorldsHref} target="_blank" rel="noreferrer" className="font-semibold text-harbour hover:underline">
            2026 ILCA 4 Youth Worlds notice of race
          </a>
          .
        </p>
      </section>

      {/* ON SAILORPATH */}
      <section id="sailorpath" aria-labelledby="ilca4-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="ilca4-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Singapore ILCA 4 High Ranking Points (Best 3 of 5), National Squad selection
          for registered members, and published ILCA 4 scorecards from Singapore and worldwide events.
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
          { href: "/results?class=ILCA%204", label: "ILCA 4 results" },
          { href: "/sg/ilca4", label: "Singapore ILCA 4 ranking" },
        ]}
      />
    </div>
  );
}

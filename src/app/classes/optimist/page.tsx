import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries, sailingClassKeyOf } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "Optimist class hub | SailorPath",
  description:
    "The Optimist is a single-handed one-design pram for young sailors. Class history from the International Optimist Dinghy Association, plus SailorPath links.",
  alternates: { canonical: "/classes/optimist" },
};

export const dynamic = "force-dynamic";

const iodaHistoryHref =
  "https://www.optiworld.org/default/news/new/text/clark-mills-the-designer-of-the-optimist-inducted-into-us-hall-of-fame";
const iodaAnniversaryHref =
  "https://www.optiworld.org/default/news/new/text/2023-worlds-nor-is-posted";

const quickFacts = [
  { label: "Hull length", value: "2.31 m", detail: "Strict one-design pram hull" },
  { label: "Sail area", value: "3.3 m²", detail: "Single sprit-rigged mainsail" },
  { label: "Minimum hull weight", value: "35 kg", detail: "Dry hull under IODA class rules" },
  { label: "Age eligibility", value: "Through year turning 15", detail: "IODA championship rule (31 Dec)" },
] as const;

const history = [
  {
    year: "1947",
    title: "Clearwater, Florida",
    body: "Clark Mills designed the pram for the Optimist Club after Clifford McKay asked for a cheap boat children could build and sail. Mills gave the design away and took no royalties.",
    href: iodaHistoryHref,
    source: "IODA account",
  },
  {
    year: "1958",
    title: "Denmark",
    body: "Axel Damgaard took a boat home to Denmark. The rig was modified, and that boat became the International Optimist.",
    href: iodaHistoryHref,
    source: "IODA account",
  },
  {
    year: "1962",
    title: "First World Championship",
    body: "IODA records the Optimist World Championship from 1962. The 2023 championship marked the 60th anniversary of that event.",
    href: iodaAnniversaryHref,
    source: "IODA notice",
  },
  {
    year: "1973",
    title: "International class",
    body: "The Optimist became an IYRU, now World Sailing, international class. IODA marked the 50th anniversary of that recognition in 2023.",
    href: iodaAnniversaryHref,
    source: "IODA notice",
  },
] as const;

const internationalLinks = [
  ["/results?class=Optimist", "All published Optimist results"],
  ["/regattas/2026-optimist-world-championship", "2026 Optimist World Championship"],
  ["/regattas/2026-optimist-asian-oceania-championship", "2026 Optimist Asian & Oceanian Championship"],
  ["/optimist/asian-index", "Asian and Oceania Optimist Index, V2.3"],
  ["/optimist/asian-index/methodology", "Index methodology"],
] as const;

const singaporeLinks = [
  ["/sg/optimist/gold", "Singapore Optimist Gold Ranking"],
  ["/sg/optimist/silver", "Singapore Optimist Silver Ranking"],
  ["/sg/optimist/selection", "Singapore Optimist selection trials (member access)"],
] as const;

async function optimistHubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentSheets: RegattaRecord[];
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find(
      (item) => item.name === "Optimist",
    );
    const recentSheets = regattas
      .filter(
        (row) =>
          sailingClassKeyOf(row.boatClass) === "optimist" &&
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

export default async function OptimistClassHub() {
  const { summary: results, recentSheets } = await optimistHubData();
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
              Class hub · IODA One-Design
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              The Optimist
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              A single-handed one-design pram for young sailors, with a sprit sail.
              The International Optimist Dinghy Association administers the class.
            </p>

            <nav
              aria-label="On this Optimist page"
              className="-mx-5 mt-5 flex gap-2 overflow-x-auto overscroll-x-contain px-5 pb-1 text-xs font-bold sm:mx-0 sm:mt-6 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0 sm:text-sm"
            >
              {[
                ["#results", "Published results"],
                ["#sailorpath", "Standings & Index"],
                ["#boat", "The boat & rules"],
                ["#history", "Class history"],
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
                href="https://www.optiworld.org/"
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                IODA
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
                src="/news/cincapura-2026-optimist-fleet.webp"
                alt="Optimist dinghies sailing together at Cincapura Regatta 2026, showing box-shaped hulls, sprit sails, and Optimist class insignia"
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
                  Optimist fleet racing at the 2026 Cincapura Regatta · Photo: Singapore Sailing Federation event album
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Club, national, continental &amp; World Championship scorecards
              </p>
              <Link
                href="/results?class=Optimist"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="Optimist class quick facts"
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

      {/* RECENT PUBLISHED OPTIMIST SHEETS */}
      <section id="results" aria-labelledby="optimist-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="optimist-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published Optimist results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published Optimist regatta scorecards on SailorPath. ${resultsNote}`
                : "Published Optimist scorecards from club, national, continental, and world championship racing."}
            </p>
          </div>
          <Link
            href="/results?class=Optimist"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            All published Optimist results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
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

      {/* ON SAILORPATH: STANDINGS, INDEX & SINGAPORE RACING */}
      <section id="sailorpath" aria-labelledby="optimist-sailorpath-heading" className="scroll-mt-20 space-y-6 sm:scroll-mt-24">
        <div className="grid gap-6 lg:grid-cols-[1.2fr_1fr] lg:items-start">
          <div className="space-y-5">
            <div>
              <h2 id="optimist-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
                On SailorPath
              </h2>
              <p className="mt-2 text-xl font-black text-harbour-shadow sm:text-2xl">
                Singapore fleets &amp; international coverage
              </p>
              <p className="mt-3 text-sm leading-6 text-slate-soft">
                SailorPath publishes Optimist scorecards from club, national, continental, and
                world championship racing. Singapore Optimist racing is split into Gold and Silver
                fleets. Gold is the ranking fleet for sailors who have entered Gold. Silver is the
                development ranking fleet. Both use Best 3 of 5. Selection trials are available to
                registered members. The SailorPath Asian and Oceania Optimist Index is an
                independent SailorPath initiative, not an official index.
                {resultsNote ? ` ${resultsNote}` : ""}
              </p>
            </div>

            <div className="space-y-4">
              <div>
                <h3 className="text-xs font-bold uppercase tracking-wider text-harbour">
                  Singapore racing
                </h3>
                <ul className="mt-2.5 grid gap-3 sm:grid-cols-2">
                  {singaporeLinks.map(([href, label]) => (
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
              </div>

              <div>
                <h3 className="text-xs font-bold uppercase tracking-wider text-harbour">
                  International &amp; Asian coverage
                </h3>
                <ul className="mt-2.5 grid gap-3 sm:grid-cols-2">
                  {internationalLinks.map(([href, label]) => (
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
              </div>
            </div>
          </div>

          <figure className="overflow-hidden rounded-2xl border border-cool-veil bg-warm-white">
            <div className="aspect-[16/10] w-full overflow-hidden bg-harbour-shadow">
              {/* eslint-disable-next-line @next/next/no-img-element -- Self-hosted regional racing photo with lazy loading and explicit dimensions */}
              <img
                src="/news/rsyc-optimist-gold-knockout-2026.jpg"
                alt="Optimist sailors racing beside the marina at the RSYC Gold Fleet Knockout Championship in October 2026"
                loading="lazy"
                width="1200"
                height="630"
                className="block h-full w-full object-cover"
              />
            </div>
            <figcaption className="p-4 text-xs leading-5 text-slate-soft">
              <span className="font-bold text-harbour-shadow">Singapore Optimist racing:</span>{" "}
              Opening day of the RSYC Optimist Gold Fleet Knockout Championship, October 2026. Photo: RSYC official event album.
            </figcaption>
          </figure>
        </div>
      </section>

      {/* THE BOAT & ELIGIBILITY */}
      <section id="boat" aria-label="Optimist class description" className="scroll-mt-20 grid gap-5 lg:grid-cols-[1fr_1.05fr] sm:scroll-mt-24">
        <div className="grid gap-4 content-start">
          <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">The boat</p>
            <h2 className="mt-2 text-lg font-black text-harbour-shadow">Closed one-design</h2>
            <p className="mt-2 text-sm leading-6 text-slate-soft">
              IODA class rules say that, except where a variation is allowed, Optimists are alike
              in hull, construction, weight, spars, and sail plan. The flat-bottomed 2.31 m pram
              uses a 3.3 m² sprit sail with a minimum dry hull weight of 35 kg.
            </p>
          </article>
          <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Who races it</p>
            <h2 className="mt-2 text-lg font-black text-harbour-shadow">Through the year they turn 15</h2>
            <p className="mt-2 text-sm leading-6 text-slate-soft">
              IODA championship eligibility allows a sailor to enter until 31 December of the year
              in which they turn 15. That is the IODA championship rule.
            </p>
          </article>
        </div>

        <figure className="flex flex-col justify-between overflow-hidden rounded-2xl border border-cool-veil bg-warm-white">
          <div className="aspect-[3/2] w-full overflow-hidden bg-harbour-shadow">
            {/* eslint-disable-next-line @next/next/no-img-element -- Self-hosted Optimist dinghy profile photo with lazy loading and explicit dimensions */}
            <img
              src="/news/pesta-sukan-2026-optimist.webp"
              alt="An Optimist sailor standing in a dinghy on the water at Pesta Sukan 2026, showing the pram hull and sprit sail"
              loading="lazy"
              width="1600"
              height="1067"
              className="block h-full w-full object-cover"
            />
          </div>
          <figcaption className="p-4 text-xs leading-5 text-slate-soft">
            <span className="font-bold text-harbour-shadow">One-design pram &amp; sprit rig:</span>{" "}
            An Optimist sailor on the water at Pesta Sukan 2026. Photo: Singapore Sailing Federation event album.
          </figcaption>
        </figure>
      </section>

      {/* CLASS HISTORY */}
      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="optimist-history-heading"
      >
        <div className="grid gap-6 lg:grid-cols-[1.2fr_0.9fr] lg:items-start">
          <div>
            <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
            <h2 id="optimist-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
              From a Florida pram to the world championship class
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
          </div>

          <figure className="overflow-hidden rounded-2xl border border-cool-veil bg-aqua-mist/20">
            <div className="aspect-[3/2] w-full overflow-hidden bg-harbour-shadow">
              {/* eslint-disable-next-line @next/next/no-img-element -- Public-domain archive Worlds photo with lazy loading and explicit dimensions */}
              <img
                src="/news/optimist-worlds-archive.jpg"
                alt="Optimist dinghies at the start of a World Championship race in Uruguay in 2007"
                loading="lazy"
                width="752"
                height="500"
                className="block h-full w-full object-cover"
              />
            </div>
            <figcaption className="p-4 text-xs leading-5 text-slate-soft">
              <span className="font-bold text-harbour-shadow">World Championship archive:</span>{" "}
              Optimist World Championship start in Uruguay, 2007. Photo: Manlio Ferrari / Wikimedia Commons (public domain).
            </figcaption>
          </figure>
        </div>
      </section>

      <ClassHubFooter
        links={[
          { href: "/results?class=Optimist", label: "Optimist results" },
          { href: "/optimist/asian-index", label: "Asian & Oceania Index" },
        ]}
      />
    </div>
  );
}

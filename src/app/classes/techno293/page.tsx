import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries, sailingClassKeyOf } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";

export const metadata: Metadata = {
  title: "Techno 293 class hub | SailorPath",
  description:
    "Techno 293 One Design is the global youth windsurfing pathway class (U13, U15, U17). Class specs, rig progression, Singapore series, and published results on SailorPath.",
  alternates: { canonical: "/classes/techno293" },
};

export const dynamic = "force-dynamic";

const t293ClassHref = "https://www.techno293.org/";

const quickFacts = [
  { label: "Board length", value: "293 cm", detail: "79 cm beam · 205 L volume" },
  { label: "Hull weight", value: "Approx. 13 kg", detail: "Strict one-design Ace-Tec board" },
  { label: "Youth sails", value: "5.8 · 6.8 · 7.8 m²", detail: "Scaled across U13, U15, and U17" },
  { label: "Appendages", value: "Daggerboard & fin", detail: "Retractable 60 cm daggerboard" },
] as const;

const divisions = [
  {
    division: "Under 13 (U13)",
    sail: "5.8 m² (or 5.0 m²)",
    notes: "Entry youth racing rig on the same 293 cm one-design board",
  },
  {
    division: "Under 15 (U15)",
    sail: "6.8 m² and/or 5.8 m²",
    notes: "Core junior championship division across regional and World events",
  },
  {
    division: "Under 17 (U17)",
    sail: "7.8 m² and/or 6.8 m²",
    notes: "Youth Olympic Games and senior youth pathway division before iQFOiL",
  },
  {
    division: "Techno 293 Plus",
    sail: "8.5 m²",
    notes: "Open racing on the same 293 cm hull; 7.8 m² or 6.8 m² may be registered as a change-down sail",
  },
] as const;

const history = [
  {
    year: "2005",
    title: "World Sailing youth one-design",
    body: "The Techno 293 One Design was adopted as a World Sailing class in 2005, giving clubs a durable 205-litre board with a retractable daggerboard for light-to-strong wind racing.",
    href: t293ClassHref,
    source: "Techno 293 Class",
  },
  {
    year: "2010–2026",
    title: "Youth Olympic Games & global pathway",
    body: "Techno 293 has served as the Youth Olympic Games windsurfing equipment (including Singapore 2010, Nanjing 2014, Buenos Aires 2018, and Dakar 2026) and remains the primary stepping stone into iQFOiL.",
    href: t293ClassHref,
    source: "Techno 293 Class",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=Techno%20293", "All published Techno 293 results worldwide"],
  ["/results?class=Techno%20293&country=SGP", "Singapore Techno 293 results"],
  ["/sg/techno293", "Singapore Techno 293 series"],
  ["/classes/iqfoil", "iQFOiL class hub, the Olympic foiling step"],
] as const;

async function techno293HubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentSheets: RegattaRecord[];
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find(
      (item) => item.name === "Techno 293",
    );
    const recentSheets = regattas
      .filter(
        (row) =>
          sailingClassKeyOf(row.boatClass) === "techno293" &&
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

export default async function Techno293ClassHub() {
  const { summary: results, recentSheets } = await techno293HubData();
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
              Class hub · Youth One-Design Windsurfing
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              Techno 293
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              The global youth one-design windsurfing class. Every sailor races on the
              same 293 cm, 205-litre board with a retractable daggerboard, scaling sail
              size from U13 through U17 on the pathway into iQFOiL.
            </p>

            <nav
              aria-label="On this Techno 293 page"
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
                href={t293ClassHref}
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                Techno 293 Class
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
                src="/news/dakar-2026-kate-teo.jpg"
                alt="Singapore’s Kate Teo racing Techno 293 at the Dakar 2026 Youth Olympic Games"
                fetchPriority="high"
                width="1447"
                height="1068"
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
                  Singapore’s Kate Teo racing Techno 293 at Dakar 2026 YOG · Photo: Nic Bothma / OIS / IOC, via Team Singapore
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Singapore Techno 293 series &amp; published international scorecards
              </p>
              <Link
                href="/results?class=Techno%20293"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="Techno 293 class quick facts"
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

      {/* RECENT PUBLISHED TECHNO 293 SHEETS */}
      <section id="results" aria-labelledby="t293-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="t293-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published Techno 293 results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published Techno 293 regatta scorecards on SailorPath. ${resultsNote}`
                : "Published Techno 293 scorecards from Singapore and international events."}
            </p>
          </div>
          <Link
            href="/results?class=Techno%20293"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse Techno 293 results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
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
      <section id="divisions" aria-labelledby="t293-divisions-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">One board, four rigs</p>
          <h2 id="t293-divisions-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
            Techno 293 age divisions &amp; sail sizes
          </h2>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-soft">
            All youth competitors race on the exact same 293 cm hull and step up sail size by age division.
          </p>
          <ul role="list" className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            {divisions.map((item) => (
              <li key={item.division} className="rounded-xl border border-cool-veil/90 bg-aqua-mist/25 p-4">
                <span className="text-sm font-black text-harbour-shadow">{item.division}</span>
                <p className="mt-1 inline-flex rounded-md bg-warm-white px-2 py-0.5 text-xs font-bold text-harbour shadow-2xs">
                  {item.sail}
                </p>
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
        aria-labelledby="t293-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
        <h2 id="t293-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          The global youth windsurfing foundation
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
      <section id="sailorpath" aria-labelledby="t293-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="t293-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Singapore Techno 293 series and published international scorecards, connecting into the iQFOiL pathway.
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
    </div>
  );
}

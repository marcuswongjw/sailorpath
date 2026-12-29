import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import {
  canonicalClassHubCards,
  classHubResultsNote,
  mergeClassHubCards,
} from "@/lib/classHubRecentResults";
import { ClassHubRecentScorecards } from "@/components/classes/ClassHubRecentScorecards";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "Windfoil class hub | SailorPath",
  description:
    "Windfoil is windsurfing on a hydrofoil, with a mast and sail. Formula Windsurfing Foil Division rules, Singapore results, and published Windfoil scorecards on SailorPath.",
  alternates: { canonical: "/classes/windfoil-windsurfing" },
};

export const dynamic = "force-dynamic";

const formulaWindsurfingHref = "https://www.sailing.org/classes/formula-windsurfing/";
const formulaRulesHref = "https://www.sailing.org/tools/documents/FW2021CR26032021-%5b27194%5d.pdf";

const quickFacts = [
  { label: "Equipment", value: "Board, rig & foil", detail: "Mast and sail, hydrofoil instead of a fin" },
  { label: "World Sailing", value: "Formula Foil Division", detail: "International class since 2001" },
  { label: "Foil sail limits", value: "8.0–12.5 m²", detail: "Junior 8.0 · Youth/Women 9.0 · Men 12.5" },
  { label: "Singapore", value: "Published results", detail: "No SailorPath national ranking" },
] as const;

const divisions = [
  {
    division: "Foil Division",
    detail: "Hydrofoil windsurfing",
    notes: "Formula Windsurfing Foil Division uses one foil: 1 mast, 2 fuselages, 2 front wings, and 2 back wings. SailorPath publishes these fleets as Windfoil.",
  },
  {
    division: "Age divisions",
    detail: "Open, Women, Youth, Junior",
    notes: "Formula Windsurfing Youth is under 20 and Junior is under 17 on 31 December of the competition year. Event notices decide which divisions are scored.",
  },
  {
    division: "iQFOiL",
    detail: "Olympic one-design foiling",
    notes: "iQFOiL is the separate Olympic one-design hydrofoil windsurfing class. SailorPath keeps iQFOiL results on the iQFOiL class hub.",
  },
  {
    division: "WingFoil",
    detail: "Handheld wing racing",
    notes: "WingFoil uses a handheld wing, not a mast-and-sail rig. SailorPath keeps WingFoil results on the WingFoil class hub.",
  },
] as const;

const history = [
  {
    year: "2001",
    title: "Formula Windsurfing becomes an International class",
    body: "World Sailing adopted Formula Windsurfing as an International Class so production windsurfers from registered manufacturers can race under open class rules, with measurement-controlled foils, rigs, and sails.",
    href: formulaWindsurfingHref,
    source: "World Sailing Formula Windsurfing",
  },
  {
    year: "2021",
    title: "Fin and Foil divisions in the class rules",
    body: "The Formula Windsurfing class rules effective 31 March 2021 keep separate Fin and Foil divisions. Foil Division sail maxima are 12.5 m² for Men, 9.0 m² for Women and Youth, and 8.0 m² for Junior.",
    href: formulaRulesHref,
    source: "Formula Windsurfing class rules",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=Windfoil", "All published Windfoil results worldwide"],
  ["/results?class=Windfoil&country=SGP", "Singapore Windfoil results"],
  ["/classes/iqfoil", "iQFOiL class hub, Olympic foiling windsurfing"],
  ["/classes/wingfoil", "WingFoil class hub, handheld wing racing"],
  ["/calendar?class=windfoil", "Windfoil calendar"],
] as const;

async function windfoilHubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentCards: ReturnType<typeof mergeClassHubCards>;
}> {
  try {
    const regattas = await getCachedPublicRegattas();
    const summary = publishedResultClassSummaries(regattas).find((item) => item.name === "Windfoil");
    const recentCards = mergeClassHubCards(canonicalClassHubCards(regattas, "windfoil"), [], 6);
    return { summary, recentCards };
  } catch {
    return { summary: undefined, recentCards: [] };
  }
}

export default async function WindfoilClassHub() {
  const { summary: results, recentCards } = await windfoilHubData();
  const resultsNote = results
    ? `${results.sheetCount} published ${results.sheetCount === 1 ? "sheet" : "sheets"}${
        results.latestDate ? ` · Latest ${formatShortDate(results.latestDate)}` : ""
      }.`
    : classHubResultsNote(recentCards);

  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-6 sm:space-y-12 sm:px-6 sm:py-12">
      <header className="overflow-hidden rounded-3xl border border-harbour/15 bg-harbour-shadow text-sailcloth shadow-md">
        <div className="grid gap-6 px-5 py-6 sm:gap-8 sm:px-10 sm:py-10 lg:grid-cols-[1.08fr_1fr] lg:items-center">
          <div className="min-w-0">
            <span className="inline-flex rounded-full border border-soft-aqua/30 bg-white/10 px-3 py-1 text-xs font-bold uppercase tracking-[0.14em] text-soft-aqua">
              Class hub · Hydrofoil windsurfing
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              Windfoil
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              Windfoil racing uses a windsurfing board, mast, and sail with a hydrofoil.
              SailorPath publishes Windfoil scorecards from Singapore and international events.
              There is no national ranking for this class. iQFOiL and WingFoil are separate classes.
            </p>

            <nav
              aria-label="On this Windfoil page"
              className="-mx-5 mt-5 flex gap-2 overflow-x-auto overscroll-x-contain px-5 pb-1 text-xs font-bold sm:mx-0 sm:mt-6 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0 sm:text-sm"
            >
              {[
                ["#results", "Published results"],
                ["#divisions", "Classes & equipment"],
                ["#history", "Class rules"],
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
                href={formulaWindsurfingHref}
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                World Sailing Formula Windsurfing
              </a>
              <Link
                href="/results?class=Windfoil"
                className="inline-flex items-center gap-2 rounded-xl border border-soft-aqua/40 px-4 py-2.5 text-sm font-bold text-sailcloth hover:bg-white/10"
              >
                Windfoil results
              </Link>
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
                src="/classes/windfoil-windsurfing/windfoil-eilat.jpg"
                alt="Windsurfer foiling above the water on a hydrofoil windsurfing board in Eilat"
                fetchPriority="high"
                width="900"
                height="600"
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
                  Hydrofoil windsurfing in Eilat · Photo: Uv59 / Wikimedia Commons (CC BY-SA 4.0)
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Published Windfoil scorecards from Singapore and international events
              </p>
              <Link
                href="/results?class=Windfoil"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="Windfoil class quick facts"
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

      <section id="results" aria-labelledby="windfoil-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="windfoil-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published Windfoil results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published Windfoil regatta scorecards on SailorPath. ${resultsNote}`
                : "Published Windfoil scorecards from Singapore and international events."}
            </p>
          </div>
          <Link
            href="/results?class=Windfoil"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse Windfoil results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
          </Link>
        </div>
        <ClassHubRecentScorecards cards={recentCards} classLabel="Windfoil" />
      </section>

      <section id="divisions" aria-labelledby="windfoil-divisions-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Equipment and classes</p>
          <h2 id="windfoil-divisions-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
            Formula Foil Division, iQFOiL, and WingFoil
          </h2>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-soft">
            Windfoil is hydrofoil windsurfing. Event notices say whether Formula Windsurfing
            Foil Division or another equipment rule applies. GPS speed events publish speeds, not
            race-point scorecards.
          </p>
          <ul role="list" className="mt-5 grid gap-3 sm:grid-cols-2">
            {divisions.map((item) => (
              <li key={item.division} className="rounded-xl border border-cool-veil/90 bg-aqua-mist/25 p-4">
                <span className="text-sm font-black text-harbour-shadow">{item.division}</span>
                <p className="mt-1 inline-flex rounded-md bg-warm-white px-2 py-0.5 text-xs font-bold text-harbour shadow-2xs">
                  {item.detail}
                </p>
                <p className="mt-2 text-xs leading-5 text-slate-soft">{item.notes}</p>
              </li>
            ))}
          </ul>
        </div>
      </section>

      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="windfoil-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class rules</p>
        <h2 id="windfoil-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          How Windfoil racing is organised
        </h2>
        <ol className="mt-5 space-y-4 border-l border-cool-veil pl-5">
          {history.map((item) => (
            <li key={item.title} className="relative">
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

      <section id="sailorpath" aria-labelledby="windfoil-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="windfoil-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Published Windfoil scorecards, plus the separate iQFOiL and WingFoil class hubs.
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
          { href: formulaWindsurfingHref, label: "World Sailing Formula Windsurfing", external: true },
          { href: "/calendar?class=windfoil", label: "Windfoil calendar" },
        ]}
      />
    </div>
  );
}

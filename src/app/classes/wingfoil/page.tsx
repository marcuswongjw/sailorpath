import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, ExternalLink } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries } from "@/lib/classRegistry";
import { formatShortDate } from "@/lib/dates";
import { loadPublicBoardClassData } from "@/lib/boardClassPublicData";
import {
  canonicalClassHubCards,
  classHubResultsNote,
  mergeClassHubCards,
  specialistClassHubCards,
  type ClassHubRecentCard,
} from "@/lib/classHubRecentResults";
import { ClassHubRecentScorecards } from "@/components/classes/ClassHubRecentScorecards";
import { ClassHubFooter } from "@/components/classes/ClassHubFooter";

export const metadata: Metadata = {
  title: "WingFoil class hub | SailorPath",
  description:
    "WingFoil racing uses a handheld wing, board, and hydrofoil. Formula Wing and WingFoil Open class rules, Singapore series links, and published WingFoil results on SailorPath.",
  alternates: { canonical: "/classes/wingfoil" },
};

export const dynamic = "force-dynamic";

const iwsaHref = "https://wingfoilracing.com/";
const formulaWingRulesHref = "https://wingfoilracing.com/wp-content/uploads/2025/01/CR-FWF_20250123.pdf";
const openClassRulesHref = "https://wingfoilracing.com/wp-content/uploads/2025/01/CR-WFO_20250120.pdf";

const quickFacts = [
  { label: "Equipment", value: "Wing, board & foil", detail: "Handheld wing, no mast-and-sail rig" },
  { label: "Formula Wing", value: "World Sailing class", detail: "IWSA rules from 1 May 2025" },
  { label: "Open racing", value: "WingFoil Open", detail: "Separate IWSA open-class rules" },
  { label: "Singapore", value: "Series & events", detail: "No SailorPath national ranking" },
] as const;

const divisions = [
  {
    division: "Formula Wing",
    detail: "Registered series-production wings and foils",
    notes: "From 1 May 2025, IWSA Formula Wing events require registered wings and hydrofoil systems. Boards remain unregulated at this stage. A competitor may register one hull, one foil mast, up to two foil gliders, and up to two wings.",
  },
  {
    division: "WingFoil Open",
    detail: "Open-class wingfoil racing",
    notes: "IWSA publishes separate WingFoil Open Racing class rules. Event notices decide which class rules apply.",
  },
  {
    division: "X-15",
    detail: "One-design wingfoil class",
    notes: "X-15 is a separate World Sailing one-design class with its own board, wing, and foil rules. SailorPath keeps X-15 results on the X-15 class hub.",
  },
  {
    division: "Singapore fleets",
    detail: "Youth, open, and masters racing",
    notes: "Singapore monsoon Grands Prix and national championships publish WingFoil scorecards. Age and gender divisions follow each event notice.",
  },
] as const;

const history = [
  {
    year: "2025",
    title: "Formula Wing and Open class rules updated",
    body: "The International Wing Sports Association updated Formula Wing and WingFoil Open Racing class rules, effective 1 May 2025. Formula Wing then required registered series-production wings and foils.",
    href: formulaWingRulesHref,
    source: "IWSA Formula Wing class rules",
  },
  {
    year: "2025",
    title: "Formula Wing approved as a World Sailing class",
    body: "Singapore Sailing Federation reporting records Formula Wing as an approved World Sailing class. International racing is organised through the IWSA WingFoil Racing programme.",
    href: iwsaHref,
    source: "IWSA WingFoil Racing",
  },
] as const;

const sailorPathLinks = [
  ["/results?class=WingFoil", "All published WingFoil results worldwide"],
  ["/results?class=WingFoil&country=SGP", "Singapore WingFoil results"],
  ["/sg/wingfoil", "Singapore WingFoil series and scorecards"],
  ["/classes/x15", "X-15 class hub, one-design wingfoil racing"],
  ["/calendar?class=wingfoil", "WingFoil calendar"],
] as const;

async function wingfoilHubData(): Promise<{
  summary: ReturnType<typeof publishedResultClassSummaries>[number] | undefined;
  recentCards: ClassHubRecentCard[];
  publishedCount: number;
  latestDate: string | null;
}> {
  const [regattas, boardData] = await Promise.all([
    getCachedPublicRegattas().catch(() => []),
    loadPublicBoardClassData("wingfoil").catch(() => null),
  ]);
  const summary = publishedResultClassSummaries(regattas).find(
    (item) => item.name === "WingFoil",
  );
  const allCards = mergeClassHubCards(
    canonicalClassHubCards(regattas, "wingfoil"),
    specialistClassHubCards(boardData?.publishedRows || []),
  );
  return {
    summary,
    recentCards: allCards.slice(0, 6),
    publishedCount: allCards.length || summary?.sheetCount || 0,
    latestDate: allCards[0]?.sortDate || summary?.latestDate || null,
  };
}

export default async function WingfoilClassHub() {
  const { recentCards, publishedCount, latestDate } = await wingfoilHubData();
  const resultsNote = publishedCount
    ? `${publishedCount} published ${publishedCount === 1 ? "sheet" : "sheets"}${
        latestDate ? ` · Latest ${formatShortDate(latestDate)}` : ""
      }.`
    : classHubResultsNote(recentCards);

  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-6 sm:space-y-12 sm:px-6 sm:py-12">
      <header className="overflow-hidden rounded-3xl border border-harbour/15 bg-harbour-shadow text-sailcloth shadow-md">
        <div className="grid gap-6 px-5 py-6 sm:gap-8 sm:px-10 sm:py-10 lg:grid-cols-[1.08fr_1fr] lg:items-center">
          <div className="min-w-0">
            <span className="inline-flex rounded-full border border-soft-aqua/30 bg-white/10 px-3 py-1 text-xs font-bold uppercase tracking-[0.14em] text-soft-aqua">
              Class hub · Wing, board &amp; hydrofoil
            </span>
            <h1 className="mt-3.5 text-3xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              WingFoil
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              WingFoil racing uses a handheld wing, a board, and a hydrofoil. SailorPath
              publishes Singapore monsoon-series scorecards and other WingFoil results.
              There is no national ranking for this class. X-15 is the separate one-design
              wingfoil class.
            </p>

            <nav
              aria-label="On this WingFoil page"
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
                href={iwsaHref}
                target="_blank"
                rel="noreferrer"
                className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
              >
                <ExternalLink className="h-4 w-4" />
                IWSA WingFoil Racing
              </a>
              <Link
                href="/sg/wingfoil"
                className="inline-flex items-center gap-2 rounded-xl border border-soft-aqua/40 px-4 py-2.5 text-sm font-bold text-sailcloth hover:bg-white/10"
              >
                Singapore series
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
                src="/classes/wingfoil/wingfoil-maui.jpg"
                alt="Rider wingfoiling across ocean swell in Maui, Hawaii"
                fetchPriority="high"
                width="1280"
                height="854"
                className="block h-full w-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-harbour-shadow/95 via-harbour-shadow/25 to-transparent" />
              {publishedCount ? (
                <div className="absolute top-3 left-3 flex flex-wrap items-center gap-1.5 sm:gap-2">
                  <span className="rounded-full bg-soft-aqua px-2.5 py-1 text-[11px] font-bold text-harbour-shadow shadow-xs sm:px-3 sm:text-xs">
                    {publishedCount} published {publishedCount === 1 ? "sheet" : "sheets"}
                  </span>
                  {latestDate ? (
                    <span className="rounded-full bg-harbour-shadow/85 px-2.5 py-1 text-[11px] font-semibold text-sailcloth backdrop-blur-xs sm:px-3 sm:text-xs">
                      Latest {formatShortDate(latestDate)}
                    </span>
                  ) : null}
                </div>
              ) : null}
              <div className="absolute right-3 bottom-3 left-3 sm:right-4 sm:left-4">
                <p className="text-xs font-semibold text-soft-aqua">
                  Wingfoiling in Maui, Hawaii · Photo: Kirt Edblom / Wikimedia Commons (CC BY-SA 2.0)
                </p>
              </div>
            </div>
            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Singapore WingFoil series &amp; published international scorecards
              </p>
              <Link
                href="/results?class=WingFoil"
                className="inline-flex min-h-10 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth sm:w-auto sm:text-sm"
              >
                Browse results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        <dl
          aria-label="WingFoil class quick facts"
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

      <section id="results" aria-labelledby="wingfoil-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Recent scorecards</p>
            <h2 id="wingfoil-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published WingFoil results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsNote
                ? `Latest published WingFoil regatta scorecards on SailorPath. ${resultsNote}`
                : "Published WingFoil scorecards from Singapore and international events."}
            </p>
          </div>
          <Link
            href="/results?class=WingFoil"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse WingFoil results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
          </Link>
        </div>

        <ClassHubRecentScorecards cards={recentCards} classLabel="WingFoil" />
      </section>

      <section id="divisions" aria-labelledby="wingfoil-divisions-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Equipment and classes</p>
          <h2 id="wingfoil-divisions-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
            Formula Wing, Open racing, and X-15
          </h2>
          <p className="mt-2 max-w-2xl text-sm leading-6 text-slate-soft">
            WingFoil is not one closed equipment box. Event notices say whether Formula Wing,
            WingFoil Open, or another class rule applies. GPS speed events publish speeds, not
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
          <p className="mt-4 text-xs leading-5 text-slate-soft">
            Open-class rules:{" "}
            <a href={openClassRulesHref} target="_blank" rel="noreferrer" className="font-semibold text-harbour hover:underline">
              IWSA WingFoil Open Racing class rules
            </a>
            .
          </p>
        </div>
      </section>

      <section
        id="history"
        className="scroll-mt-20 rounded-2xl border border-cool-veil bg-warm-white p-5 sm:scroll-mt-24 sm:p-6"
        aria-labelledby="wingfoil-history-heading"
      >
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class rules</p>
        <h2 id="wingfoil-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          How WingFoil racing is organised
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

      <section id="sailorpath" aria-labelledby="wingfoil-sailorpath-heading" className="scroll-mt-20 sm:scroll-mt-24">
        <h2 id="wingfoil-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Singapore WingFoil series scorecards, published international results, and the separate
          X-15 one-design hub.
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
          { href: iwsaHref, label: "IWSA WingFoil Racing", external: true },
          { href: "/calendar?class=wingfoil", label: "WingFoil calendar" },
        ]}
      />
    </div>
  );
}

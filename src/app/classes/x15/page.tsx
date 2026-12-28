import type { Metadata } from "next";
import Link from "next/link";
import {
  CalendarDays,
  ExternalLink,
  MapPin,
  ArrowRight,
  Award,
  Globe,
  ChevronDown,
  Sparkles,
} from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { getCachedX15PerformanceIndex, type X15PerformanceIndexSnapshot } from "@/lib/x15IndexData";
import { X15PerformanceIndexSection } from "@/components/X15PerformanceIndexSection";
import { formatShortDate } from "@/lib/dates";
import type { RegattaRecord } from "@/lib/ranking";
import {
  X15_ASIANS_2026,
  X15_EQUIPMENT_OVERVIEW,
  X15_HISTORY,
  X15_NATIONAL_ASSOCIATIONS,
  X15_QUICK_FACTS,
  X15_SOURCE_CHECKED_ON,
  X15_WORLDS_2026,
  publishedX15Sheets,
  x15WorldsStatus,
} from "@/lib/x15";
import { X15_LISTINGS, X15_OFFICIAL_CALENDAR_URL } from "@/lib/x15Calendar";

export const dynamic = "force-dynamic";
export const metadata: Metadata = {
  title: "X-15 wingfoil racing, events & results | SailorPath",
  description: "X-15 is World Sailing’s one-design wingfoil class. SailorPath publishes the 2026 Worlds and Asian Cup results, the Performance Index, equipment, and the 2027 calendar.",
  alternates: { canonical: "/classes/x15" },
  robots: { index: true, follow: true },
};

function OfficialLink({
  href,
  ariaLabel,
  children,
}: {
  href: string;
  ariaLabel?: string;
  children: React.ReactNode;
}) {
  return (
    <a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      aria-label={ariaLabel}
      className="inline-flex min-h-10 items-center gap-1.5 py-1 text-sm font-semibold text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-offset-4"
    >
      <span>{children}</span>
      <ExternalLink aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
    </a>
  );
}

export default async function X15ClassHub() {
  const worlds = X15_WORLDS_2026;
  const today = new Intl.DateTimeFormat("en-CA", {
    timeZone: "Asia/Bangkok",
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(new Date());
  let hasReviewedResults = false;
  let hasAsianCupResults = false;
  let publishedSheets: RegattaRecord[] = [];
  let indexSnapshot: X15PerformanceIndexSnapshot | null = null;
  let resultsUnavailable = false;
  try {
    const [regattas, snapshot] = await Promise.all([
      getCachedPublicRegattas(),
      getCachedX15PerformanceIndex().catch(() => null),
    ]);
    publishedSheets = publishedX15Sheets(regattas);
    hasReviewedResults = publishedSheets.some((row) => row.eventSlug === worlds.eventSlug);
    hasAsianCupResults = publishedSheets.some((row) => row.eventSlug === "x15-asian-cup-2026");
    indexSnapshot = snapshot;
  } catch {
    resultsUnavailable = true;
    hasReviewedResults = false;
  }
  const status = resultsUnavailable
    ? "Results temporarily unavailable"
    : x15WorldsStatus(today, hasReviewedResults);
  const asianCupStatus = resultsUnavailable
    ? "Results temporarily unavailable"
    : hasAsianCupResults
      ? "Results available"
      : today < "2026-12-18"
        ? "Upcoming"
        : today <= "2026-12-20"
          ? "Racing window"
          : "Awaiting reviewed results";
  const confirmedEvents = X15_LISTINGS.filter(
    (item) => item.startDate && item.endDate >= today,
  );
  const provisionalEvents = X15_LISTINGS.filter((item) => !item.startDate);

  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-6 sm:space-y-12 sm:px-6 sm:py-12">
      {/* HERO & QUICK FACTS */}
      <header className="overflow-hidden rounded-3xl border border-harbour/15 bg-harbour-shadow text-sailcloth shadow-md">
        <div className="grid gap-6 px-5 py-6 sm:gap-8 sm:px-10 sm:py-10 lg:grid-cols-[1.08fr_1fr] lg:items-center">
          <div className="min-w-0">
            <div className="flex flex-wrap items-center gap-2.5 sm:gap-3">
              {/* eslint-disable-next-line @next/next/no-img-element -- Self-hosted class wordmark with explicit dimensions */}
              <img
                src="/classes/x15/x15-logo-white.png"
                alt="International X-15 Class logo"
                width="152"
                height="40"
                className="block h-7 w-auto object-contain sm:h-8"
              />
              <span className="rounded-full border border-soft-aqua/30 bg-white/10 px-2.5 py-1 text-[11px] font-bold uppercase tracking-[0.12em] text-soft-aqua sm:px-3 sm:text-xs">
                World Sailing One-Design
              </span>
            </div>

            <h1 className="mt-3.5 text-2xl font-black tracking-tight sm:mt-4 sm:text-5xl">
              The X-15
            </h1>
            <p className="mt-3 max-w-xl text-sm leading-6 text-soft-aqua sm:text-base sm:leading-7">
              World Sailing’s one-design wingfoil class. Every division races the
              same 82-litre board, with wing size and mast matched to age and gender.
            </p>

            <nav
              aria-label="On this X-15 page"
              className="-mx-5 mt-5 flex gap-2 overflow-x-auto overscroll-x-contain px-5 pb-1 text-xs font-bold sm:mx-0 sm:mt-6 sm:flex-wrap sm:overflow-visible sm:px-0 sm:pb-0 sm:text-sm"
            >
              {[
                ...(indexSnapshot && indexSnapshot.totalEvents > 0
                  ? [["#index", "Performance Index"]]
                  : []),
                ["#results", "Published results"],
                ["#events", "2026 championships"],
                ["#calendar", "2027 calendar"],
                ["#equipment", "Equipment & divisions"],
                ["#about-class", "The class"],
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
          </div>

          <div className="min-w-0 overflow-hidden rounded-2xl border border-soft-aqua/25 bg-white/5 shadow-inner">
            <div className="relative aspect-[16/10] w-full overflow-hidden bg-harbour sm:aspect-[3/2]">
              {/* eslint-disable-next-line @next/next/no-img-element -- LCP hero image with explicit dimensions and high fetchpriority */}
              <img
                src="/classes/x15/jomtien-pattaya-lineup.jpg"
                alt="X-15 wingfoil riders foiling in line off Jomtien Beach at the 2026 Asian Cup in Pattaya, Thailand"
                fetchPriority="high"
                width="1200"
                height="799"
                className="block h-full w-full object-cover"
              />
              <div className="absolute inset-0 bg-gradient-to-t from-harbour-shadow/95 via-harbour-shadow/30 to-transparent" />
              <div className="absolute top-3 left-3 flex flex-wrap items-center gap-1.5 sm:gap-2">
                <span className="rounded-full bg-soft-aqua px-2.5 py-1 text-[11px] font-bold text-harbour-shadow shadow-xs sm:px-3 sm:text-xs">
                  {asianCupStatus}
                </span>
                <span className="rounded-full bg-harbour-shadow/85 px-2.5 py-1 text-[11px] font-semibold text-sailcloth backdrop-blur-xs sm:px-3 sm:text-xs">
                  63 riders · 15 nations entered
                </span>
              </div>
              <div className="absolute right-3 bottom-3 left-3 sm:right-4 sm:left-4">
                <h2 className="text-base font-black text-sailcloth sm:text-xl">{X15_ASIANS_2026.name}</h2>
                <div className="mt-1 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs font-semibold text-soft-aqua sm:text-sm">
                  <span className="inline-flex items-center gap-1.5">
                    <CalendarDays aria-hidden="true" className="h-3.5 w-3.5 shrink-0 sm:h-4 sm:w-4" />
                    {X15_ASIANS_2026.dates}
                  </span>
                  <span className="inline-flex items-center gap-1.5">
                    <MapPin aria-hidden="true" className="h-3.5 w-3.5 shrink-0 sm:h-4 sm:w-4" />
                    {X15_ASIANS_2026.venue}
                  </span>
                </div>
              </div>
            </div>

            <div className="flex flex-col gap-3 p-4 sm:flex-row sm:flex-wrap sm:items-center sm:justify-between">
              <p className="text-xs text-soft-aqua/90">
                Latest completed championship · 2026 season closed in Thailand
              </p>
              <Link
                href="/regattas/x15-asian-cup-2026"
                className="inline-flex min-h-11 w-full items-center justify-center gap-2 rounded-xl bg-soft-aqua px-4 py-2.5 text-xs font-bold text-harbour-shadow transition hover:bg-sailcloth focus-visible:outline-2 focus-visible:outline-offset-4 sm:w-auto sm:text-sm"
              >
                Asian Cup results
                <ArrowRight aria-hidden="true" className="h-3.5 w-3.5 shrink-0" />
              </Link>
            </div>
          </div>
        </div>

        {/* AT-A-GLANCE QUICK FACTS BAR (2x2 on mobile to halve vertical height, 4 cols on desktop) */}
        <dl
          aria-label="X-15 class quick facts"
          className="grid grid-cols-2 gap-px border-t border-soft-aqua/15 bg-soft-aqua/15 lg:grid-cols-4"
        >
          {X15_QUICK_FACTS.map((fact) => (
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

      {/* LIVE X-15 PERFORMANCE INDEX */}
      {indexSnapshot && indexSnapshot.totalEvents > 0 ? (
        <X15PerformanceIndexSection snapshot={indexSnapshot} />
      ) : null}

      <section id="results" aria-labelledby="x15-results-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">On SailorPath</p>
            <h2 id="x15-results-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Published X-15 results
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              {resultsUnavailable
                ? "Published X-15 scorecards are temporarily unavailable. Please try again shortly."
                : publishedSheets.length
                  ? `${publishedSheets.length} published X-15 ${publishedSheets.length === 1 ? "sheet" : "sheets"} on SailorPath.`
                  : "Published X-15 scorecards will appear here once they are available."}
            </p>
          </div>
          <Link
            href="/results?class=X-15"
            className="inline-flex min-h-11 items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:text-sm"
          >
            Browse X-15 results <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
          </Link>
        </div>
        {publishedSheets.length ? (
          <ul className="grid gap-3 sm:grid-cols-2">
            {publishedSheets.map((sheet) => (
              <li key={sheet.slug}>
                <Link
                  href={`/regattas/${encodeURIComponent(sheet.eventSlug || sheet.slug)}`}
                  className="flex h-full flex-col rounded-2xl border border-cool-veil bg-warm-white p-4 transition hover:border-harbour/60"
                >
                  <span className="text-sm font-bold text-harbour-shadow">{sheet.name}</span>
                  <span className="mt-1 text-xs text-slate-soft">
                    {formatShortDate(sheet.endDate || sheet.date)}
                    {sheet.totalFleetSize ? ` · ${sheet.totalFleetSize} riders` : ""}
                    {sheet.raceCount ? ` · ${sheet.raceCount} ${sheet.raceCount === 1 ? "race" : "races"}` : ""}
                  </span>
                </Link>
              </li>
            ))}
          </ul>
        ) : null}
      </section>

      {/* 2026 CHAMPIONSHIP */}
      <section id="events" aria-labelledby="x15-events-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24">
        <div>
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Completed 2026 season</p>
          <h2 id="x15-events-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
            2026 championships
          </h2>
        </div>

        <div className="grid gap-5 md:grid-cols-2 md:gap-6">
          {/* IBIZA WORLDS CARD */}
          <article className="flex flex-col justify-between overflow-hidden rounded-2xl border border-cool-veil bg-warm-white shadow-2xs">
            <div>
              <div className="relative aspect-[16/9] w-full overflow-hidden bg-harbour-shadow">
                {/* eslint-disable-next-line @next/next/no-img-element -- Below-the-fold event card image with lazy loading and explicit dimensions */}
                <img
                  src="/classes/x15/asian-training-fleet.jpg"
                  alt="Four X-15 wingfoil racers foiling in close formation during championship racing"
                  loading="lazy"
                  width="1200"
                  height="1060"
                  className="block h-full w-full object-cover"
                />
                <div className="absolute top-3 left-3 flex flex-wrap gap-1.5 sm:gap-2">
                  <span className="rounded-lg bg-harbour-shadow/90 px-2.5 py-1 text-xs font-bold text-sailcloth backdrop-blur-xs">
                    Spain · Worlds
                  </span>
                  <span className="rounded-lg bg-soft-aqua px-2.5 py-1 text-xs font-bold text-harbour-shadow">
                    {status}
                  </span>
                </div>
              </div>

              <div className="p-4 sm:p-6">
                <h3 className="text-lg font-black text-harbour-shadow sm:text-xl">{worlds.name}</h3>
                <dl className="mt-3 grid grid-cols-1 gap-2.5 rounded-xl bg-aqua-mist/50 p-3 text-xs sm:grid-cols-2 sm:gap-3">
                  <div className="min-w-0">
                    <dt className="font-bold text-slate-soft">Dates</dt>
                    <dd className="mt-0.5 font-bold text-charcoal">{worlds.dates}</dd>
                  </div>
                  <div className="min-w-0">
                    <dt className="font-bold text-slate-soft">Venue &amp; Host</dt>
                    <dd className="mt-0.5 font-semibold text-charcoal">
                      {worlds.venue} · {worlds.organiser}
                    </dd>
                  </div>
                </dl>

                <p className="mt-3.5 text-sm leading-6 text-charcoal sm:mt-4">
                  The inaugural World Championships brought 107 riders from 24 nations to Port Nàutic Ibiza. Five world titles were awarded across senior, youth and junior divisions.
                </p>

                <p className="mt-4 text-xs font-bold uppercase tracking-wider text-slate-soft">
                  World titles announced by the class
                </p>
                <ul role="list" className="mt-2 flex flex-wrap gap-1.5">
                  {worlds.advertisedTitles.map((title) => (
                    <li
                      key={title}
                      className="rounded-lg border border-cool-veil bg-aqua-mist px-2.5 py-1 text-xs font-semibold text-harbour"
                    >
                      {title}
                    </li>
                  ))}
                </ul>
              </div>
            </div>

            <div className="space-y-2 border-t border-cool-veil/70 bg-aqua-mist/25 px-4 py-3.5 sm:px-6 sm:py-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <OfficialLink href={worlds.websiteUrl}>Event information and official documents</OfficialLink>
                <Link
                  href={`/regattas/${worlds.eventSlug}`}
                  aria-label={`SailorPath event page for ${worlds.name}`}
                  className="inline-flex min-h-10 items-center text-xs font-bold text-harbour hover:underline"
                >
                  SailorPath event page →
                </Link>
              </div>
            </div>
          </article>

          {/* THAILAND ASIAN CUP & EMERGING NATIONS CLINIC CARD */}
          <article className="flex flex-col justify-between overflow-hidden rounded-2xl border border-cool-veil bg-warm-white shadow-2xs">
            <div>
              <div className="relative aspect-[16/9] w-full overflow-hidden bg-harbour-shadow">
                {/* eslint-disable-next-line @next/next/no-img-element -- Below-the-fold event card image with lazy loading and explicit dimensions */}
                <img
                  src="/classes/x15/jomtien-pattaya-lineup.jpg"
                  alt="Four X-15 wingfoil riders foiling in line off the Jomtien Beach skyline in Pattaya, Thailand"
                  loading="lazy"
                  width="1200"
                  height="799"
                  className="block h-full w-full object-cover"
                />
                <div className="absolute top-3 left-3 flex flex-wrap gap-1.5 sm:gap-2">
                  <span className="rounded-lg bg-harbour-shadow/90 px-2.5 py-1 text-xs font-bold text-sailcloth backdrop-blur-xs">
                    Thailand · Asia
                  </span>
                  <span className="rounded-lg bg-soft-aqua px-2.5 py-1 text-xs font-bold text-harbour-shadow">
                    {asianCupStatus}
                  </span>
                </div>
              </div>

              <div className="p-4 sm:p-6">
                <h3 className="text-lg font-black text-harbour-shadow sm:text-xl">{X15_ASIANS_2026.name}</h3>
                <dl className="mt-3 grid grid-cols-1 gap-2.5 rounded-xl bg-aqua-mist/50 p-3 text-xs sm:grid-cols-2 sm:gap-3">
                  <div className="min-w-0">
                    <dt className="font-bold text-slate-soft">Racing Window</dt>
                    <dd className="mt-0.5 font-bold text-charcoal">{X15_ASIANS_2026.dates}</dd>
                  </div>
                  <div className="min-w-0">
                    <dt className="font-bold text-slate-soft">Clinic &amp; Training</dt>
                    <dd className="mt-0.5 font-bold text-harbour">
                      {X15_ASIANS_2026.training} · {X15_ASIANS_2026.clinicName}
                    </dd>
                  </div>
                </dl>

                <p className="mt-3 flex items-center gap-1.5 text-xs font-semibold text-slate-soft">
                  <MapPin aria-hidden="true" className="h-3.5 w-3.5 shrink-0 text-harbour" />
                  {X15_ASIANS_2026.venue}
                </p>

                <p className="mt-3 text-sm leading-6 text-charcoal">
                  The first X-15 Asian Cup closed the 2026 season at Amara Watersports Club, after training and the Emerging Nations Clinic. The class preview listed 63 entered riders from 15 nations.
                </p>
              </div>
            </div>

            <div className="space-y-2 border-t border-cool-veil/70 bg-aqua-mist/25 px-4 py-3.5 sm:px-6 sm:py-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <OfficialLink href="https://x-15class.org/blog/news/15-nations-to-line-up-at-the-first-x-15-asian-cup/">Class preview and entry report</OfficialLink>
                <Link
                  href="/regattas/x15-asian-cup-2026"
                  aria-label={`SailorPath event page for ${X15_ASIANS_2026.name}`}
                  className="inline-flex min-h-10 items-center text-xs font-bold text-harbour hover:underline"
                >
                  SailorPath event page →
                </Link>
              </div>
            </div>
          </article>
        </div>
      </section>

      {/* 2026–2027 INTERNATIONAL CIRCUIT CALENDAR */}
      <section id="calendar" aria-labelledby="x15-calendar-heading" className="scroll-mt-20 space-y-6 sm:scroll-mt-24">
        <div className="flex flex-col gap-3 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">International circuit</p>
            <h2 id="x15-calendar-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              X-15 event calendar (2027)
            </h2>
            <p className="mt-1 text-sm text-slate-soft">
              Based on the International X-15 Class calendar checked on {X15_SOURCE_CHECKED_ON}. Completed 2026 championships are listed above. Check the official calendar for changes; events with confirmed dates link to SailorPath event pages.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-3 sm:gap-4">
            <Link
              href="/calendar?class=x15"
              className="inline-flex min-h-11 w-full items-center justify-center gap-1.5 rounded-xl bg-harbour px-4 py-2.5 text-xs font-bold text-sailcloth transition hover:bg-harbour-shadow sm:w-auto sm:text-sm"
            >
              Filter in Regatta Calendar <ArrowRight aria-hidden="true" className="h-4 w-4 shrink-0" />
            </Link>
            <OfficialLink href={X15_OFFICIAL_CALENDAR_URL}>Official X-15 events page</OfficialLink>
          </div>
        </div>

        {/* CONFIRMED DATES GRID */}
        <div className="space-y-3">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h3 className="text-base font-bold text-harbour-shadow">
              Confirmed event dates ({confirmedEvents.length})
            </h3>
            <span className="text-xs text-slate-soft">Tap any event for schedule &amp; Notice of Race links</span>
          </div>
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {confirmedEvents.map((event) => (
              <article
                key={event.slug}
                className="flex flex-col justify-between rounded-2xl border border-cool-veil bg-warm-white p-4 transition hover:border-harbour/60 hover:shadow-xs"
              >
                <div>
                  <div className="flex items-center justify-between gap-2">
                    <span className="inline-flex items-center gap-1 rounded-md bg-aqua-mist px-2.5 py-0.5 text-xs font-bold text-harbour">
                      <CalendarDays aria-hidden="true" className="h-3 w-3 shrink-0" />
                      {event.period}
                    </span>
                    <span className="text-xs font-semibold text-slate-soft">{event.region}</span>
                  </div>
                  <h4 className="mt-2.5 text-base font-bold text-harbour-shadow">
                    <Link href={`/regattas/${event.slug}`} className="hover:underline">
                      {event.name}
                    </Link>
                  </h4>
                  <p className="mt-1.5 flex items-start gap-1.5 text-xs text-slate-soft">
                    <MapPin aria-hidden="true" className="mt-0.5 h-3.5 w-3.5 shrink-0 text-harbour" />
                    <span>{event.venue}</span>
                  </p>
                </div>
                <div className="mt-4 flex flex-wrap items-center justify-between gap-2 border-t border-cool-veil/60 pt-2.5 text-xs">
                  <Link
                    href={`/regattas/${event.slug}`}
                    aria-label={`Event overview for ${event.name}`}
                    className="inline-flex min-h-9 items-center font-bold text-harbour hover:underline"
                  >
                    Event overview →
                  </Link>
                  {event.registrationUrl ? (
                    <a
                      href={event.registrationUrl}
                      target="_blank"
                      rel="noopener noreferrer"
                      aria-label={`Register for ${event.name}`}
                      className="inline-flex min-h-9 items-center rounded-lg bg-aqua-mist px-3 py-1 font-bold text-harbour hover:bg-soft-aqua/40"
                    >
                      Register ↗
                    </a>
                  ) : null}
                </div>
              </article>
            ))}
          </div>
        </div>

        {/* PROVISIONAL 2027 CALENDAR DISCLOSURE (Heading outside <summary> per accessibility guidelines) */}
        <div className="space-y-2">
          <h3 className="sr-only">2027 provisional calendar</h3>
          <details className="group rounded-2xl border border-cool-veil bg-warm-white p-4 sm:p-5">
            <summary className="flex cursor-pointer list-none flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <div className="flex flex-wrap items-center gap-2">
                  <span className="text-base font-bold text-harbour-shadow">
                    2027 provisional calendar — month or exact dates TBC
                  </span>
                  <span className="rounded-full bg-aqua-mist px-2.5 py-0.5 text-xs font-bold text-harbour">
                    {provisionalEvents.length} provisional stops
                  </span>
                </div>
                <p className="mt-1 text-xs leading-5 text-slate-soft">
                  Includes 2027 World Championships (venue to be confirmed), European Championships (Ibiza), X-15 Games Malaysia (Langkawi), Hong Kong, Thailand, Italy, UK and America One Racing Foiling Tour stops.
                </p>
              </div>
              <span className="inline-flex min-h-10 shrink-0 items-center justify-center gap-1.5 rounded-xl border border-cool-veil bg-aqua-mist/40 px-3.5 py-2 text-xs font-bold text-harbour">
                <span>Show all {provisionalEvents.length} provisional events</span>
                <ChevronDown aria-hidden="true" className="h-4 w-4 shrink-0 transition-transform group-open:rotate-180" />
              </span>
            </summary>

            <div className="mt-4 grid gap-3 border-t border-cool-veil pt-4 sm:mt-5 sm:grid-cols-2 sm:pt-5 lg:grid-cols-3">
              {provisionalEvents.map((event) => (
                <article key={event.slug} className="rounded-xl border border-cool-veil/80 bg-aqua-mist/20 p-3.5">
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-xs font-bold text-harbour">{event.period}</span>
                    <span className="rounded-md bg-warm-white px-2 py-0.5 text-[11px] font-semibold text-slate-soft">
                      {event.region}
                    </span>
                  </div>
                  <h4 className="mt-1.5 text-sm font-bold text-harbour-shadow">
                    <Link href={`/regattas/${event.slug}`} className="inline-flex min-h-8 items-center hover:underline">
                      {event.name}
                    </Link>
                  </h4>
                  <p className="mt-0.5 text-xs text-slate-soft">{event.venue}</p>
                </article>
              ))}
            </div>
          </details>
        </div>
      </section>

      {/* ONE-DESIGN EQUIPMENT & DIVISIONS SECTION */}
      <section id="equipment" aria-labelledby="x15-equipment-heading" className="scroll-mt-20 space-y-5 sm:scroll-mt-24 sm:space-y-6">
        <div className="flex flex-col gap-2 sm:flex-row sm:flex-wrap sm:items-end sm:justify-between">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">Strict one-design hardware</p>
            <h2 id="x15-equipment-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
              Official X-15 equipment &amp; division setup
            </h2>
            <p className="mt-1 max-w-2xl text-sm text-slate-soft">
              Every rider competes on the same 82-litre board platform and modular foil system, scaling wing area and mast construction by age and gender division.
            </p>
          </div>
          <div className="flex flex-wrap gap-x-4 gap-y-1">
            <OfficialLink href={X15_EQUIPMENT_OVERVIEW.equipmentUrl}>Official equipment guide</OfficialLink>
            <OfficialLink href={X15_EQUIPMENT_OVERVIEW.rulesUrl}>Class rules &amp; constitution</OfficialLink>
          </div>
        </div>

        {/* 3 VISUAL HARDWARE CARDS (Horizontal touch snap-carousel on mobile, 3-col grid on md+) */}
        <div className="-mx-4 flex snap-x snap-mandatory gap-4 overflow-x-auto overscroll-x-contain px-4 pb-2 md:mx-0 md:grid md:grid-cols-3 md:gap-5 md:overflow-visible md:px-0 md:pb-0">
          {X15_EQUIPMENT_OVERVIEW.hardwareCards.map((card) => (
            <article
              key={card.title}
              className="flex w-[82vw] max-w-[320px] shrink-0 snap-center flex-col overflow-hidden rounded-2xl border border-cool-veil bg-warm-white shadow-2xs md:w-auto md:max-w-none md:shrink"
            >
              <div className="aspect-[4/3] w-full overflow-hidden bg-sailcloth sm:aspect-square">
                {/* eslint-disable-next-line @next/next/no-img-element -- Self-hosted equipment image with lazy loading and explicit dimensions */}
                <img
                  src={card.imageSrc}
                  alt={card.imageAlt}
                  loading="lazy"
                  width={card.width}
                  height={card.height}
                  className="block h-full w-full object-cover"
                />
              </div>
              <div className="flex flex-1 flex-col justify-between p-4 sm:p-5">
                <div>
                  <p className="text-xs font-bold uppercase tracking-wider text-harbour">{card.subtitle}</p>
                  <h3 className="mt-1 text-base font-black text-harbour-shadow sm:text-lg">{card.title}</h3>
                  <p className="mt-2 text-xs leading-5 text-charcoal">{card.description}</p>
                </div>
              </div>
            </article>
          ))}
        </div>

        {/* DIVISION-BY-DIVISION MATRIX CARDS (2-column compact grid on mobile, 3-col on desktop) */}
        <div className="rounded-2xl border border-cool-veil bg-warm-white p-4 sm:p-6">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div>
              <h3 className="text-base font-black text-harbour-shadow sm:text-lg">
                Allowed wing sizes &amp; mast by division
              </h3>
              <p className="mt-1 text-xs leading-5 text-slate-soft">
                Board: {X15_EQUIPMENT_OVERVIEW.board} · Default front wing: {X15_EQUIPMENT_OVERVIEW.defaultFrontFoil} · {X15_EQUIPMENT_OVERVIEW.tailAndFuselage}
              </p>
            </div>
            <span className="rounded-full bg-aqua-mist px-3 py-1 text-xs font-bold text-harbour">
              2026 Class Rules
            </span>
          </div>

          <ul role="list" className="mt-4 grid grid-cols-2 gap-2.5 sm:gap-3 lg:grid-cols-3">
            {X15_EQUIPMENT_OVERVIEW.divisions.map((item) => (
              <li
                key={item.division}
                className="min-w-0 rounded-xl border border-cool-veil/90 bg-aqua-mist/35 p-3 sm:p-4"
              >
                <div className="flex flex-col gap-1 sm:flex-row sm:items-center sm:justify-between sm:gap-2">
                  <span className="text-sm font-black text-harbour-shadow sm:text-base">{item.division}</span>
                  <span className="inline-flex w-fit rounded-md bg-warm-white px-2 py-0.5 text-[11px] font-bold text-harbour shadow-2xs sm:px-2.5 sm:text-xs">
                    Wings: {item.wings}
                  </span>
                </div>
                <div className="mt-2 space-y-0.5 text-[11px] sm:mt-2.5 sm:space-y-1 sm:text-xs">
                  <p className="font-semibold text-charcoal">
                    <span className="text-slate-soft">Mast:</span> {item.mast}
                  </p>
                  <p className="text-slate-soft">
                    <span>Foil:</span> {item.foil}
                  </p>
                </div>
              </li>
            ))}
          </ul>

          <p className="mt-4 flex items-start gap-2 text-xs leading-5 text-slate-soft sm:items-center">
            <Sparkles aria-hidden="true" className="mt-0.5 h-3.5 w-3.5 shrink-0 text-harbour sm:mt-0" />
            <span>{X15_EQUIPMENT_OVERVIEW.evolutionPolicy}</span>
          </p>
        </div>
      </section>

      {/* ABOUT X-15, SOUTHEAST ASIA PHOTO FEATURE, NATIONAL ASSOCIATIONS & TIMELINE */}
      <section id="about-class" aria-labelledby="x15-about-heading" className="scroll-mt-20 space-y-6 sm:scroll-mt-24">
        <div className="grid gap-5 lg:grid-cols-[1.15fr_1fr] lg:gap-6">
          <div className="flex flex-col justify-between rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-harbour">Class background</p>
              <h2 id="x15-about-heading" className="mt-1 text-xl font-black text-harbour-shadow sm:text-2xl">
                What is X-15?
              </h2>
              <p className="mt-3 text-sm leading-6 text-charcoal sm:leading-7">
                X-15 is World Sailing’s first official one-design wingfoil racing class, recognised at the World Sailing Annual Conference in Dún Laoghaire, Ireland on 8 November 2025. Named in tribute to aeronautical engineer and windsurfing/winging co-inventor Jim Drake (designer of the North American X-15 rocket plane), the class standardises boards, foils and wings so race results reflect rider skill and tactics rather than an equipment arms race.
              </p>
              <p className="mt-3 text-sm leading-6 text-charcoal sm:leading-7">
                In Southeast Asia, X-15 debuted at Pattaya (Dec 2024) and the 44th Singapore Open at Constant Wind Sea Sports Centre (Feb 2025), followed by the 22nd Langkawi International Regatta Perdana (Feb 2026) and the first Asian Cup in Jomtien (Dec 2026). The next Singapore stop on the class calendar is the 46th Singapore Open (Jan 2027). Through Starboard’s Plastic Impact Program and WIF Foundation, each X-15 board removes 6 kg of coastal plastic and plants three mangrove trees.
              </p>
            </div>
            <div className="mt-4 flex flex-wrap gap-x-5 gap-y-1 border-t border-cool-veil/70 pt-3.5 sm:mt-5 sm:pt-4">
              <OfficialLink href="https://x-15class.org/">Explore the official class website</OfficialLink>
              <OfficialLink href="https://x-15class.org/about/">World Sailing recognition &amp; story</OfficialLink>
            </div>
          </div>

          <figure className="flex flex-col justify-between overflow-hidden rounded-2xl border border-cool-veil bg-warm-white">
            <div className="aspect-[16/9] w-full overflow-hidden bg-harbour-shadow">
              {/* eslint-disable-next-line @next/next/no-img-element -- Self-hosted regional racing photo with lazy loading and explicit dimensions */}
              <img
                src="/classes/x15/langkawi-fleet-action.jpg"
                alt="Two X-15 wingfoil riders foiling across tropical waters at the 2026 Langkawi International Regatta Perdana in Malaysia"
                loading="lazy"
                width="1200"
                height="675"
                className="block h-full w-full object-cover"
              />
            </div>
            <figcaption className="p-4 text-xs leading-5 text-slate-soft sm:p-5">
              <span className="font-bold text-harbour-shadow">Southeast Asia circuit in action:</span> Riders from seven nations competed across 11 races at the 22nd Langkawi International Regatta Perdana (February 2026), with Singapore youth siblings Ryo and Kate Bateman finishing 5th and 6th overall. Photo via <cite>International X-15 Class</cite>.
            </figcaption>
          </figure>
        </div>

        <div className="grid gap-5 lg:grid-cols-2 lg:gap-6">
          <div className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex items-center gap-2">
                <Globe aria-hidden="true" className="h-5 w-5 shrink-0 text-harbour" />
                <h3 className="text-lg font-bold text-harbour-shadow">
                  National associations &amp; class contacts
                </h3>
              </div>
              <OfficialLink href="https://x-15class.org/national-associations/">All national bodies</OfficialLink>
            </div>
            <p className="mt-2 text-sm text-slate-soft">
              Twelve national sailing federations and wingfoil class associations coordinate X-15 fleets across Asia-Pacific, Europe and the Americas.
            </p>
            <ul role="list" className="mt-4 grid gap-2 sm:grid-cols-2">
              {X15_NATIONAL_ASSOCIATIONS.map((assoc) => (
                <li key={assoc.country} className="rounded-xl border border-cool-veil/70 bg-aqua-mist/20 px-3 py-2 text-xs">
                  <span className="font-bold text-harbour-shadow">{assoc.country}:</span>{" "}
                  <a
                    href={assoc.href}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex min-h-8 items-center font-semibold text-harbour hover:underline"
                  >
                    {assoc.body}
                  </a>
                </li>
              ))}
            </ul>
          </div>

          <div className="space-y-2">
            <h3 className="sr-only">How the class developed (2023–2026)</h3>
            <details className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6" open>
              <summary className="flex min-h-10 cursor-pointer items-center gap-2 text-lg font-bold text-harbour-shadow">
                <Award aria-hidden="true" className="h-5 w-5 shrink-0 text-harbour" />
                <span>How the class developed (2023–2026)</span>
              </summary>
              <ol role="list" className="mt-4 space-y-5 border-l-2 border-harbour/30 pl-5 sm:mt-5">
                {X15_HISTORY.map((item) => (
                  <li key={item.date} className="relative">
                    <span
                      aria-hidden="true"
                      className="absolute top-1.5 -left-[1.45rem] h-2.5 w-2.5 rounded-full bg-harbour ring-4 ring-warm-white"
                    />
                    <p className="text-xs font-bold text-harbour">{item.date}</p>
                    <h4 className="mt-0.5 font-bold text-charcoal">{item.title}</h4>
                    <p className="mt-1 text-sm leading-6 text-slate-soft">{item.copy}</p>
                    <div className="mt-1">
                      <OfficialLink href={item.href} ariaLabel={`Class report: ${item.title}`}>
                        Class report
                      </OfficialLink>
                    </div>
                  </li>
                ))}
              </ol>
            </details>
          </div>
        </div>
      </section>

      <footer className="flex flex-wrap items-center gap-x-5 gap-y-2 border-t border-cool-veil pt-6 text-sm">
        <OfficialLink href={X15_OFFICIAL_CALENDAR_URL}>Official class calendar</OfficialLink>
        <Link href="/calendar?class=x15" className="inline-flex min-h-10 items-center font-semibold text-harbour hover:underline">
          X-15 regatta calendar
        </Link>
        <Link href="/classes" className="inline-flex min-h-10 items-center font-semibold text-harbour hover:underline">
          Explore all classes
        </Link>
        <Link href="/support" className="inline-flex min-h-10 items-center font-semibold text-harbour hover:underline">
          Suggest a correction
        </Link>
      </footer>
    </div>
  );
}

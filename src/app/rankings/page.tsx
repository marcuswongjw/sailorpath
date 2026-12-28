import Link from "next/link";
import { Trophy, Sailboat, Medal, Globe } from "lucide-react";
import type { Metadata } from "next";
import { shareMetadata } from "@/lib/publicSeo";
import { currentPeriodFromSgToday } from "@/lib/datesSg";
import {
  defaultIlcaIntake,
  getCachedFleetRankings,
  getCachedIlcaRankings,
} from "@/lib/queries";
import { toPublicRankedSailors } from "@/lib/publicRankings";
import { getLiveAsianOptimistIndexData } from "@/lib/asianOptimistIndexLive";

export const metadata: Metadata = shareMetadata({
  title: "Singapore Sailing Rankings & Race Results | SailorPath",
  description:
    "View Singapore Optimist Gold and Silver, ILCA 4 and ILCA 6 rankings, and the Asian & Oceania Optimist Index.",
  canonicalPath: "/rankings",
});

export const revalidate = 3600;

function formatSailorCount(count: number | null): string | null {
  if (count == null || count <= 0) return null;
  return `${count} ${count === 1 ? "sailor" : "sailors"}`;
}

export default async function RankingsHubPage() {
  let goldCount: number | null = null;
  let silverCount: number | null = null;
  let asianIndexCount: number | null = null;
  let ilca4Count: number | null = null;
  let ilca6Count: number | null = null;
  let ilca4Label: string | null = null;
  let ilca6Label: string | null = null;

  const period = currentPeriodFromSgToday();
  const periodLabel = `${period.half} ${period.year}`;
  const { kind, year } = defaultIlcaIntake();

  if (process.env.NEXT_PHASE !== "phase-production-build") {
    const [goldRes, silverRes, asianRes, ilca4Res, ilca6Res] =
      await Promise.allSettled([
        getCachedFleetRankings("Gold", period.year, period.half),
        getCachedFleetRankings("Silver", period.year, period.half),
        getLiveAsianOptimistIndexData(),
        getCachedIlcaRankings("ILCA 4", kind, year),
        getCachedIlcaRankings("ILCA 6", kind, year),
      ]);

    if (goldRes.status === "fulfilled") {
      goldCount = toPublicRankedSailors(goldRes.value).length;
    }
    if (silverRes.status === "fulfilled") {
      silverCount = toPublicRankedSailors(silverRes.value).length;
    }
    if (asianRes.status === "fulfilled") {
      asianIndexCount = asianRes.value.entries.length;
    }
    if (ilca4Res.status === "fulfilled") {
      ilca4Count = ilca4Res.value.ranked.length;
      ilca4Label = ilca4Res.value.label;
    }
    if (ilca6Res.status === "fulfilled") {
      ilca6Count = ilca6Res.value.ranked.length;
      ilca6Label = ilca6Res.value.label;
    }
  }

  return (
    <div className="mx-auto max-w-3xl px-4 py-12 sm:py-16 space-y-10">
      <div className="text-center space-y-3">
        <h1 className="text-2xl sm:text-3xl font-black text-[var(--sp-harbour-shadow)] tracking-tight">
          Current rankings
        </h1>
        <p className="text-sm text-[var(--sp-slate-soft)] max-w-lg mx-auto leading-relaxed">
          Explore Singapore Optimist and ILCA rankings and the regional Asian &amp; Oceania Optimist Index.
        </p>
      </div>

      {/* Optimist Series */}
      <div className="space-y-3">
        <div className="flex items-center gap-2 border-b border-[var(--sp-cool-veil)] pb-2">
          <Trophy className="h-4 w-4 text-[var(--sp-racing-orange)]" />
          <h2 className="text-xs font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
            Optimist
          </h2>
          <Link
            href="/classes/optimist"
            className="ml-auto text-xs font-semibold text-[var(--sp-harbour-teal)] hover:underline"
          >
            Class hub
          </Link>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <Link
            href="/sg/optimist/gold"
            className="group flex flex-col rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-5 shadow-xs hover:border-[var(--sp-racing-orange)] hover:shadow-md transition-all"
          >
            <div className="flex items-start justify-between gap-2 mb-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--sp-racing-mist)]/30">
                <Trophy className="h-5 w-5 text-[var(--sp-racing-orange)]" />
              </div>
              {formatSailorCount(goldCount) && (
                <span className="rounded-full bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--sp-harbour-shadow)] tabular-nums">
                  {formatSailorCount(goldCount)}
                </span>
              )}
            </div>
            <h3 className="text-base font-bold text-[var(--sp-harbour-shadow)] group-hover:text-[var(--sp-racing-orange)] transition-colors">
              Optimist Gold
            </h3>
            <p className="text-xs text-[var(--sp-slate-soft)] mt-1.5 leading-relaxed">
              Singapore Optimist Gold Fleet ranking
            </p>
            <p className="mt-auto pt-3 text-[11px] font-semibold text-[var(--sp-slate-soft)]">
              {periodLabel}
            </p>
          </Link>

          <Link
            href="/sg/optimist/silver"
            className="group flex flex-col rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-5 shadow-xs hover:border-[var(--sp-harbour-teal)] hover:shadow-md transition-all"
          >
            <div className="flex items-start justify-between gap-2 mb-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--sp-aqua-mist)]">
                <Medal className="h-5 w-5 text-[var(--sp-harbour-teal)]" />
              </div>
              {formatSailorCount(silverCount) && (
                <span className="rounded-full bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--sp-harbour-shadow)] tabular-nums">
                  {formatSailorCount(silverCount)}
                </span>
              )}
            </div>
            <h3 className="text-base font-bold text-[var(--sp-harbour-shadow)] group-hover:text-[var(--sp-harbour-teal)] transition-colors">
              Optimist Silver
            </h3>
            <p className="text-xs text-[var(--sp-slate-soft)] mt-1.5 leading-relaxed">
              Singapore Optimist Silver Fleet ranking
            </p>
            <p className="mt-auto pt-3 text-[11px] font-semibold text-[var(--sp-slate-soft)]">
              {periodLabel}
            </p>
          </Link>

          <Link
            href="/optimist/asian-index"
            className="group flex flex-col rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-5 shadow-xs hover:border-[var(--sp-harbour-teal)] hover:shadow-md transition-all"
          >
            <div className="flex items-start justify-between gap-2 mb-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--sp-aqua-mist)]">
                <Globe className="h-5 w-5 text-[var(--sp-harbour-teal)]" />
              </div>
              {formatSailorCount(asianIndexCount) && (
                <span className="rounded-full bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--sp-harbour-shadow)] tabular-nums">
                  {formatSailorCount(asianIndexCount)}
                </span>
              )}
            </div>
            <h3 className="text-base font-bold text-[var(--sp-harbour-shadow)] group-hover:text-[var(--sp-harbour-teal)] transition-colors">
              Asian &amp; Oceania Index
            </h3>
            <p className="text-xs text-[var(--sp-slate-soft)] mt-1.5 leading-relaxed">
              Season Points (V2 Beta) from each sailor&apos;s Best 3 results across World, continental, regional open, and national championship tiers.
            </p>
          </Link>
        </div>
      </div>

      {/* ILCA Series */}
      <div className="space-y-3">
        <div className="flex items-center gap-2 border-b border-[var(--sp-cool-veil)] pb-2">
          <Sailboat className="h-4 w-4 text-[var(--sp-harbour-teal)]" />
          <h2 className="text-xs font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
            ILCA
          </h2>
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <Link
            href="/sg/ilca4"
            className="group flex flex-col rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-5 shadow-xs hover:border-[var(--sp-harbour-teal)] hover:shadow-md transition-all"
          >
            <div className="flex items-start justify-between gap-2 mb-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--sp-aqua-mist)]">
                <Sailboat className="h-5 w-5 text-[var(--sp-harbour-teal)]" />
              </div>
              {formatSailorCount(ilca4Count) && (
                <span className="rounded-full bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--sp-harbour-shadow)] tabular-nums">
                  {formatSailorCount(ilca4Count)}
                </span>
              )}
            </div>
            <h3 className="text-base font-bold text-[var(--sp-harbour-shadow)] group-hover:text-[var(--sp-harbour-teal)] transition-colors">
              ILCA 4
            </h3>
            <p className="text-xs text-[var(--sp-slate-soft)] mt-1.5 leading-relaxed">
              Singapore ILCA 4 national ranking
            </p>
            {ilca4Label && (
              <p className="mt-auto pt-3 text-[11px] font-semibold text-[var(--sp-slate-soft)]">
                {ilca4Label}
              </p>
            )}
          </Link>

          <Link
            href="/sg/ilca6"
            className="group flex flex-col rounded-2xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-5 shadow-xs hover:border-[var(--sp-harbour-teal)] hover:shadow-md transition-all"
          >
            <div className="flex items-start justify-between gap-2 mb-3">
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[var(--sp-aqua-mist)]">
                <Sailboat className="h-5 w-5 text-[var(--sp-harbour-teal)]" />
              </div>
              {formatSailorCount(ilca6Count) && (
                <span className="rounded-full bg-[var(--sp-sailcloth)] border border-[var(--sp-cool-veil)] px-2.5 py-0.5 text-[11px] font-bold text-[var(--sp-harbour-shadow)] tabular-nums">
                  {formatSailorCount(ilca6Count)}
                </span>
              )}
            </div>
            <h3 className="text-base font-bold text-[var(--sp-harbour-shadow)] group-hover:text-[var(--sp-harbour-teal)] transition-colors">
              ILCA 6
            </h3>
            <p className="text-xs text-[var(--sp-slate-soft)] mt-1.5 leading-relaxed">
              Singapore ILCA 6 national ranking
            </p>
            {ilca6Label && (
              <p className="mt-auto pt-3 text-[11px] font-semibold text-[var(--sp-slate-soft)]">
                {ilca6Label}
              </p>
            )}
          </Link>

        </div>
      </div>

      <p className="text-center text-xs text-[var(--sp-slate-soft)] pt-4">
        <Link href="/" className="font-medium hover:text-[var(--sp-harbour-shadow)] transition-colors">
          ← Back to home
        </Link>
      </p>
    </div>
  );
}

import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowRight, Globe, Trophy, UserRound } from "lucide-react";
import { eq, asc } from "drizzle-orm";
import { db, getDatabaseUrlMeta, withDatabaseRetry } from "@/db";
import { sailors } from "@/db/schema";
import { getCachedPublicRegattas } from "@/lib/queries";
import { nationalityLabelForCode, normalizeNationalityCode } from "@/lib/countries";
import { isIndexablePublicSailor, shareMetadata } from "@/lib/publicSeo";

export const revalidate = 3600;

export async function generateMetadata({
  params,
}: {
  params: Promise<{ code: string }>;
}): Promise<Metadata> {
  const { code } = await params;
  const normalized = normalizeNationalityCode(code) || code.toUpperCase();
  const label = nationalityLabelForCode(normalized);
  return shareMetadata({
    title: `${label} (${normalized}) Sailing Results & Sailors | SailorPath`,
    description: `Published regatta scorecards and sailor profiles representing ${label} (${normalized}) on SailorPath.`,
    canonicalPath: `/countries/${normalized.toLowerCase()}`,
  });
}

export default async function CountryHubPage({
  params,
}: {
  params: Promise<{ code: string }>;
}) {
  const { code } = await params;
  const normalized = normalizeNationalityCode(code);
  if (!normalized) notFound();

  const label = nationalityLabelForCode(normalized);
  const allRegattas = await getCachedPublicRegattas().catch(() => []);
  const countryRegattas = allRegattas
    .filter((r) => normalizeNationalityCode(r.geography) === normalized)
    .slice(0, 30);

  const countrySailors = getDatabaseUrlMeta()
    ? await withDatabaseRetry(
        () =>
          db
            .select({
              id: sailors.id,
              name: sailors.name,
              handle: sailors.handle,
              sailNumber: sailors.sailNumber,
              club: sailors.club,
            })
            .from(sailors)
            .where(eq(sailors.nationality, normalized))
            .orderBy(asc(sailors.name))
            .limit(80),
        { label: `country.${normalized}.sailors` }
      )
        .then((rows) => rows.filter((r) => isIndexablePublicSailor(r)))
        .catch(() => [])
    : [];

  if (countryRegattas.length === 0 && countrySailors.length === 0) {
    notFound();
  }

  return (
    <div className="min-h-screen bg-sailcloth text-charcoal">
      <div className="mx-auto max-w-6xl px-4 py-8 sm:px-6 sm:py-12 lg:px-8">
        <Link
          href="/countries"
          className="inline-flex min-h-10 items-center text-sm font-semibold text-harbour hover:underline"
        >
          ← All countries
        </Link>

        <header className="mt-3 flex flex-col gap-4 border-b border-cool-veil pb-6 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-[0.16em] text-harbour">
              <Globe className="h-3.5 w-3.5" aria-hidden="true" />
              {normalized}
            </p>
            <h1 className="mt-1 text-2xl font-bold tracking-tight text-harbour-shadow sm:text-4xl">
              {label}
            </h1>
            <p className="mt-2 text-sm text-slate-soft">
              {countryRegattas.length} published {countryRegattas.length === 1 ? "regatta sheet" : "regatta sheets"} · {countrySailors.length} {countrySailors.length === 80 ? "80+" : ""} indexed sailors
            </p>
          </div>
          <div className="flex flex-wrap gap-2">
            <Link
              href={`/optimist/asian-index?country=${encodeURIComponent(normalized)}`}
              className="sp-secondary inline-flex min-h-10 items-center gap-2 px-4 text-xs font-semibold sm:text-sm"
            >
              Asian &amp; Oceania Index ({normalized})
              <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
            </Link>
            <Link
              href={`/sailors?nationality=${encodeURIComponent(normalized)}`}
              className="sp-primary inline-flex min-h-10 items-center gap-2 px-4 text-xs font-semibold sm:text-sm"
            >
              Search all {normalized} sailors
            </Link>
          </div>
        </header>

        {countryRegattas.length > 0 && (
          <section className="mt-8" aria-labelledby="country-regattas-heading">
            <h2 id="country-regattas-heading" className="flex items-center gap-2 text-lg font-bold text-harbour-shadow">
              <Trophy className="h-4 w-4 text-racing-orange" aria-hidden="true" />
              Published regattas in {label}
            </h2>
            <div className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
              {countryRegattas.map((r) => (
                <Link
                  key={r.id}
                  href={`/regattas/${encodeURIComponent(r.slug)}`}
                  className="group flex flex-col justify-between rounded-2xl border border-cool-veil bg-warm-white p-4 shadow-2xs transition-all hover:border-reef-line hover:bg-aqua-mist"
                >
                  <div>
                    <p className="text-xs font-bold uppercase tracking-wide text-harbour">
                      {r.endDate || r.date} · {r.boatClass || "Optimist"}
                    </p>
                    <h3 className="mt-1.5 text-sm font-bold leading-snug text-harbour-shadow group-hover:text-harbour">
                      {r.name}
                    </h3>
                    {r.venue ? <p className="mt-1 text-xs text-slate-soft">{r.venue}</p> : null}
                  </div>
                  <p className="mt-3 text-xs font-semibold text-harbour">
                    {r.totalFleetSize} entries · {r.raceCount} races →
                  </p>
                </Link>
              ))}
            </div>
          </section>
        )}

        {countrySailors.length > 0 && (
          <section className="mt-10" aria-labelledby="country-sailors-heading">
            <h2 id="country-sailors-heading" className="flex items-center gap-2 text-lg font-bold text-harbour-shadow">
              <UserRound className="h-4 w-4 text-harbour" aria-hidden="true" />
              Sailors representing {label}
            </h2>
            <div className="mt-4 grid gap-2.5 sm:grid-cols-2 lg:grid-cols-4">
              {countrySailors.map((s) => (
                <Link
                  key={s.id}
                  href={`/sailors/${s.handle}`}
                  className="flex min-h-12 flex-col justify-center rounded-xl border border-cool-veil bg-warm-white px-3.5 py-2.5 transition-colors hover:border-reef-line hover:bg-aqua-mist"
                >
                  <p className="truncate text-sm font-semibold text-harbour-shadow">{s.name}</p>
                  <p className="truncate text-xs text-slate-soft">
                    {[s.sailNumber, s.club && s.club !== "N/A" ? s.club : null].filter(Boolean).join(" · ") || normalized}
                  </p>
                </Link>
              ))}
            </div>
          </section>
        )}
      </div>
    </div>
  );
}

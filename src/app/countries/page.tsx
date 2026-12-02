import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, Globe } from "lucide-react";
import { getCachedPublicRegattas } from "@/lib/queries";
import { nationalityLabelForCode, normalizeNationalityCode } from "@/lib/countries";
import { shareMetadata } from "@/lib/publicSeo";

export const revalidate = 3600;

export const metadata: Metadata = shareMetadata({
  title: "Countries & Sailing Authorities | SailorPath",
  description:
    "Browse published regatta results and sailors by country and national sailing authority across Asia, Oceania, and worldwide.",
  canonicalPath: "/countries",
});

export default async function CountriesIndexPage() {
  const regattas = await getCachedPublicRegattas().catch(() => []);
  const byCountry = new Map<string, { code: string; name: string; regattaCount: number; latestDate: string }>();

  for (const r of regattas) {
    const code = normalizeNationalityCode(r.geography);
    if (!code) continue;
    const existing = byCountry.get(code);
    const date = String(r.endDate || r.date || "");
    if (existing) {
      existing.regattaCount += 1;
      if (date > existing.latestDate) existing.latestDate = date;
    } else {
      byCountry.set(code, {
        code,
        name: nationalityLabelForCode(code),
        regattaCount: 1,
        latestDate: date,
      });
    }
  }

  const countries = Array.from(byCountry.values()).sort(
    (a, b) => b.regattaCount - a.regattaCount || a.name.localeCompare(b.name)
  );

  return (
    <div className="min-h-screen bg-sailcloth text-charcoal">
      <div className="mx-auto max-w-6xl px-4 py-8 sm:px-6 sm:py-12 lg:px-8">
        <header className="max-w-2xl">
          <p className="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-[0.16em] text-harbour">
            <Globe className="h-3.5 w-3.5" aria-hidden="true" />
            National Authorities &amp; Regions
          </p>
          <h1 className="mt-2 text-2xl font-bold tracking-tight text-harbour-shadow sm:text-4xl">
            Countries on SailorPath
          </h1>
          <p className="mt-2 text-sm leading-6 text-slate-soft sm:text-base">
            Explore published regatta scorecards and sailors by country or national sailing authority.
          </p>
        </header>

        <div className="mt-8 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {countries.map((c) => (
            <Link
              key={c.code}
              href={`/countries/${c.code.toLowerCase()}`}
              className="group flex min-h-14 items-center justify-between rounded-2xl border border-cool-veil bg-warm-white p-4 shadow-2xs transition-all hover:border-reef-line hover:bg-aqua-mist"
            >
              <div className="min-w-0">
                <p className="truncate text-base font-bold text-harbour-shadow group-hover:text-harbour">
                  {c.name}
                </p>
                <p className="mt-0.5 text-xs text-slate-soft">
                  {c.code} · {c.regattaCount} {c.regattaCount === 1 ? "result sheet" : "result sheets"}
                </p>
              </div>
              <ArrowRight className="h-4 w-4 shrink-0 text-harbour transition-transform group-hover:translate-x-1" aria-hidden="true" />
            </Link>
          ))}
        </div>
      </div>
    </div>
  );
}

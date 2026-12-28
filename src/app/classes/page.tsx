import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultClassSummaries } from "@/lib/classRegistry";
import { PUBLIC_CLASS_DIRECTORY_LINKS } from "@/lib/publicClassHubs";
import { formatShortDate } from "@/lib/dates";
import { ClassSilhouetteIcon } from "@/components/ui/ClassSilhouetteIcon";
import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = {
  title: "Class hubs | SailorPath",
  description: "Explore sailing classes, published scorecards, Singapore standings and class guides on SailorPath.",
  alternates: { canonical: "/classes" },
};

export const dynamic = "force-dynamic";

const hubs = [
  {
    href: "/classes/x15",
    name: "X-15",
    status: "Class",
    note: "Worlds and Asian Championship context, with class history and the X-15 Performance Index.",
  },
  {
    href: "/classes/optimist",
    name: "Optimist",
    status: "Class",
    note: "The one-design pram for young sailors, with class history and links to Singapore standings and the Asian & Oceania Optimist Index.",
  },
  {
    href: "/classes/ilca4",
    name: "ILCA 4",
    status: "Class",
    note: "The youth single-handed dinghy pathway class, with links to Singapore standings, member selection, and published ILCA 4 results.",
  },
] as const;

function sheetCountLabel(count: number): string {
  return `${count} published ${count === 1 ? "sheet" : "sheets"}`;
}

export default async function ClassesIndexPage() {
  let classes: ReturnType<typeof publishedResultClassSummaries> = [];
  let available = true;
  try {
    classes = publishedResultClassSummaries(await getCachedPublicRegattas());
  } catch {
    available = false;
  }
  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-10 sm:px-6 sm:py-14">
      <header className="rounded-3xl border border-harbour/15 bg-harbour-shadow px-6 py-8 text-sailcloth shadow-sm sm:px-10 sm:py-12">
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-soft-aqua">
          Class hubs
        </p>
        <h1 className="mt-3 text-3xl font-black tracking-tight sm:text-5xl">
          Classes on SailorPath
        </h1>
        <p className="mt-4 max-w-2xl text-base leading-7 text-soft-aqua sm:text-lg">
          Browse published results by class, explore Singapore standings and
          learn about the boats and boards behind the racing.
        </p>
      </header>

      <section aria-label="Classes with published results" className="space-y-4">
        <h2 className="text-2xl font-bold text-harbour-shadow">Classes with published results</h2>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {classes.map((item) => {
            const extraLinks = PUBLIC_CLASS_DIRECTORY_LINKS[item.name] ?? [];
            return (
              <article key={item.name} className="rounded-2xl border border-cool-veil bg-warm-white p-6">
                <div className="flex items-center gap-3">
                  <span className="inline-flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-cool-veil bg-sailcloth text-harbour">
                    <ClassSilhouetteIcon boatClass={item.name} className="h-6 w-6 text-harbour" />
                  </span>
                  <h3 className="text-xl font-bold text-harbour-shadow">{item.name}</h3>
                </div>
                <p className="mt-3 text-sm text-slate-soft">
                  {sheetCountLabel(item.sheetCount)}
                  {item.latestDate ? ` · Latest ${formatShortDate(item.latestDate)}` : ""}
                </p>
                <Link href={`/results?class=${encodeURIComponent(item.name)}`} className="mt-3 block text-sm font-semibold text-harbour hover:underline">Browse {item.name} results</Link>
                {extraLinks.map((link) => (
                  <Link key={link.href} href={link.href} className="mt-3 block text-sm font-semibold text-harbour hover:underline">{link.label}</Link>
                ))}
              </article>
            );
          })}
        </div>
        {!classes.length && <p className="text-sm text-slate-soft">{available ? "No published class scorecards are available yet." : "Class results are temporarily unavailable. Please try again shortly."}</p>}
      </section>

      <section className="space-y-4" aria-label="Class guides">
        <h2 className="text-2xl font-bold text-harbour-shadow">Class guides</h2>
        <div className="grid gap-4 md:grid-cols-2">
        {hubs.map((hub) => (
          <Link
            key={hub.href}
            href={hub.href}
            className="rounded-2xl border border-cool-veil bg-warm-white p-6 shadow-xs hover:border-harbour"
          >
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">{hub.status}</p>
            <h2 className="mt-2 text-2xl font-black text-harbour-shadow">{hub.name}</h2>
            <p className="mt-3 text-sm leading-6 text-slate-soft">{hub.note}</p>
          </Link>
        ))}
        </div>
      </section>
    </div>
  );
}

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
    className: "X-15",
    status: "Class",
    note: "World Sailing’s one-design wingfoil class, with the completed 2026 Worlds and Asian Cup, published results, and the X-15 Performance Index.",
  },
  {
    href: "/classes/optimist",
    name: "Optimist",
    className: "Optimist",
    status: "Class",
    note: "The one-design pram for young sailors, with class history, Singapore Gold and Silver standings, published results, and the Asian & Oceania Optimist Index.",
  },
  {
    href: "/classes/ilca4",
    name: "ILCA 4",
    className: "ILCA 4",
    status: "Class",
    note: "The youth single-handed dinghy pathway class, with ILCA age bands, Singapore standings, member selection, and published ILCA 4 results.",
  },
  {
    href: "/classes/ilca6",
    name: "ILCA 6",
    className: "ILCA 6",
    status: "Class",
    note: "The Women’s Olympic single-handed dinghy and youth pathway class (5.76 m² rig), with Singapore standings, 2027 selection policies, and published ILCA 6 results.",
  },
  {
    href: "/classes/ilca7",
    name: "ILCA 7",
    className: "ILCA 7",
    status: "Class",
    note: "The Men’s Olympic full-rig single-handed dinghy (7.06 m² rig), with class history and published ILCA 7 results.",
  },
  {
    href: "/classes/iqfoil",
    name: "iQFOiL",
    className: "iQFOiL",
    status: "Class",
    note: "The Olympic one-design hydrofoil windsurfing class, with Senior, Youth, and Junior sail divisions and published iQFOiL results.",
  },
  {
    href: "/classes/techno293",
    name: "Techno 293",
    className: "Techno 293",
    status: "Class",
    note: "The global youth one-design windsurfing pathway class (U13, U15, U17), with Singapore series links and published Techno 293 results.",
  },
  {
    href: "/classes/wingfoil",
    name: "WingFoil",
    className: "WingFoil",
    status: "Class",
    note: "Handheld wing, board, and hydrofoil racing, with Formula Wing and Open class rules, Singapore series links, and published WingFoil results.",
  },
  {
    href: "/classes/windfoil-windsurfing",
    name: "Windfoil",
    className: "Windfoil",
    status: "Class",
    note: "Hydrofoil windsurfing with a mast and sail, with Formula Windsurfing Foil Division rules and published Windfoil results.",
  },
  {
    href: "/classes/29er",
    name: "29er",
    className: "29er",
    status: "Class",
    note: "The youth double-handed high-performance skiff pathway into 49er and 49erFX, with class specs and published 29er results.",
  },
  {
    href: "/classes/420",
    name: "420",
    className: "420",
    status: "Class",
    note: "The classic youth double-handed trapeze and spinnaker dinghy feeding the Olympic 470, with class specs and published 420 results.",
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
  const summaries = new Map(classes.map((item) => [item.name, item]));
  const guideClassNames = new Set<string>(hubs.map((hub) => hub.className));
  const otherClasses = classes.filter((item) => !guideClassNames.has(item.name));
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
          Open a class guide for the boat, who races it, and the SailorPath
          results and standings for that class. Classes that do not yet have a
          guide are listed with their published scorecards below.
        </p>
      </header>

      <section className="space-y-4" aria-label="Class guides">
        <h2 className="text-2xl font-bold text-harbour-shadow">Class guides</h2>
        <div className="grid gap-4 md:grid-cols-2">
        {hubs.map((hub) => {
          const summary = summaries.get(hub.className);
          return (
          <Link
            key={hub.href}
            href={hub.href}
            className="rounded-2xl border border-cool-veil bg-warm-white p-6 shadow-xs hover:border-harbour"
          >
            <p className="text-xs font-bold uppercase tracking-wider text-harbour">{hub.status}</p>
            <h3 className="mt-2 text-2xl font-black text-harbour-shadow">{hub.name}</h3>
            <p className="mt-3 text-sm leading-6 text-slate-soft">{hub.note}</p>
            {summary ? (
              <p className="mt-3 text-sm font-semibold text-harbour">
                {sheetCountLabel(summary.sheetCount)}
                {summary.latestDate ? ` · Latest ${formatShortDate(summary.latestDate)}` : ""}
              </p>
            ) : null}
          </Link>
          );
        })}
        </div>
      </section>

      <section aria-label="Classes with published results" className="space-y-4">
        <h2 className="text-2xl font-bold text-harbour-shadow">Classes with published results</h2>
        <p className="max-w-2xl text-sm leading-6 text-slate-soft">
          Published scorecards for classes that do not yet have a dedicated guide.
        </p>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {otherClasses.map((item) => {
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
    </div>
  );
}

import type { Metadata } from "next";
import Link from "next/link";
import { ExternalLink } from "lucide-react";

export const metadata: Metadata = {
  title: "ILCA 4 class hub | SailorPath",
  description:
    "The ILCA 4 (formerly Laser 4.7) is the youth single-handed dinghy pathway class. Class overview from ILCA, plus SailorPath Singapore standings, selection, and published results.",
  alternates: { canonical: "/classes/ilca4" },
};

const history = [
  {
    year: "1971",
    title: "The Laser & one-design simplicity",
    body: "Bruce Kirby and Ian Bruce launched the Laser as a strict one-design single-handed dinghy with identical hulls and spars, putting racing focus squarely on sailor skill.",
  },
  {
    year: "1990s–2020",
    title: "Laser 4.7 to ILCA 4",
    body: "The 4.7 m² rig opened the Laser platform to lighter youth sailors transitioning out of junior prams like the Optimist, and was renamed ILCA 4 as the global pathway rig into ILCA 6 and ILCA 7.",
  },
] as const;

const sailorPathLinks = [
  ["/sg/ilca4", "Singapore ILCA 4 National Ranking (Best 3 of 5)"],
  ["/sg/ilca4/selection", "Singapore ILCA 4 National Squad selection (member access)"],
  ["/results?class=ILCA%204&country=SGP", "Singapore ILCA 4 results"],
  ["/results?class=ILCA%204", "All published ILCA 4 results worldwide"],
  ["/sailors?fleet=ilca4", "Browse ILCA 4 sailor directory"],
] as const;

export default function Ilca4ClassHub() {
  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-10 sm:px-6 sm:py-14">
      <header className="rounded-3xl border border-harbour/15 bg-harbour-shadow px-6 py-8 text-sailcloth shadow-sm sm:px-10 sm:py-12">
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-soft-aqua">
          Class hub
        </p>
        <h1 className="mt-3 text-3xl font-black tracking-tight sm:text-5xl">
          ILCA 4
        </h1>
        <p className="mt-4 max-w-2xl text-base leading-7 text-soft-aqua sm:text-lg">
          The youth single-handed dinghy pathway class (4.7 m² rig) administered
          by the International Laser Class Association (ILCA), bridging junior
          classes into Olympic ILCA 6 and ILCA 7 sailing.
        </p>
        <div className="mt-6 flex flex-wrap gap-3">
          <a
            href="https://www.ilcasailing.org/"
            target="_blank"
            rel="noreferrer"
            className="sp-primary inline-flex items-center gap-2 px-4 py-2.5 text-sm font-bold"
          >
            <ExternalLink className="h-4 w-4" />
            ILCA
          </a>
          <Link
            href="/classes"
            className="inline-flex items-center gap-2 rounded-xl border border-soft-aqua/40 px-4 py-2.5 text-sm font-bold text-sailcloth hover:bg-white/10"
          >
            All classes
          </Link>
        </div>
      </header>

      <section className="grid gap-4 md:grid-cols-2" aria-label="ILCA 4 class description">
        <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">The boat</p>
          <p className="mt-2 text-lg font-black text-harbour-shadow">Strict one-design</p>
          <p className="mt-2 text-sm leading-6 text-slate-soft">
            Uses the standard ILCA hull with a shorter lower mast and 4.7 m² sail,
            allowing sailors to step up to ILCA 6 and ILCA 7 by changing only the lower mast and sail.
          </p>
        </article>
        <article className="rounded-2xl border border-cool-veil bg-warm-white p-5">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Who races it</p>
          <p className="mt-2 text-lg font-black text-harbour-shadow">Youth U16 & U18 pathway</p>
          <p className="mt-2 text-sm leading-6 text-slate-soft">
            Ideal for sailors roughly 50–65 kg graduating from Optimist or starting single-handed youth racing,
            with Youth World Championships contested in Boys and Girls divisions (U18 & U16).
          </p>
        </article>
      </section>

      <section className="rounded-2xl border border-cool-veil bg-warm-white p-5 sm:p-6" aria-labelledby="ilca4-history-heading">
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">Class history</p>
        <h2 id="ilca4-history-heading" className="mt-2 text-2xl font-black text-harbour-shadow">
          From the Laser 4.7 to the global youth pathway
        </h2>
        <ol className="mt-5 space-y-4 border-l border-cool-veil pl-5">
          {history.map((item) => (
            <li key={item.year} className="relative">
              <span className="absolute -left-[1.84rem] top-1.5 h-2.5 w-2.5 rounded-full bg-harbour" />
              <p className="text-sm font-black text-harbour">{item.year}</p>
              <h3 className="mt-0.5 text-sm font-bold text-charcoal">{item.title}</h3>
              <p className="mt-1 text-sm leading-6 text-slate-soft">{item.body}</p>
            </li>
          ))}
        </ol>
      </section>

      <section aria-labelledby="ilca4-sailorpath-heading">
        <h2 id="ilca4-sailorpath-heading" className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          On SailorPath
        </h2>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-slate-soft">
          Singapore ILCA 4 High Ranking Points (Best 3 of 5), National Squad selection
          for registered members, and published ILCA 4 scorecards from Singapore and worldwide events.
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

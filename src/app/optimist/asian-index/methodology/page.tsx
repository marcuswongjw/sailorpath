import type { Metadata } from "next";
import Link from "next/link";
import { AsianIndexTable } from "@/components/AsianIndexTable";
import {
  ASIAN_INDEX_BETA_DRAFT_DATE,
  ASIAN_INDEX_BETA_REVISION,
  ASIAN_INDEX_BETA_REVISION_DATE,
  ASIAN_INDEX_GRADES,
  ASIAN_INDEX_GRADE_75_CRITERIA,
  ASIAN_INDEX_MNA_REGIONS,
  ASIAN_INDEX_PATH,
  ASIAN_INDEX_SELECTION_LIMITS,
  asianIndexPointsV2,
  asianIndexRecencyWeight,
} from "@/lib/asianOptimistIndexBeta";

export const dynamic = "force-dynamic";

export const metadata: Metadata = {
  title: "SailorPath Asian and Oceania Optimist Index Methodology | SailorPath",
  description:
    "V3 methodology for the SailorPath Asian and Oceania Optimist Index: Best-3 selection, convex scoring curve, depth-adjusted ceilings, and smooth recency taper.",
  alternates: { canonical: "/optimist/asian-index/methodology" },
};

const SECTIONS = [
  ["purpose", "1. Overview & eligibility"],
  ["grades", "2. Event tiers, ceilings & split fleets"],
  ["points", "3. Convex Points, race weight & recency"],
  ["selection", "4. Best-3 selection limits & ties"],
  ["examples", "5. Worked examples"],
  ["revisions", "6. Governance & revision log"],
] as const;

function Section({
  id,
  title,
  children,
}: {
  id: string;
  title: string;
  children: React.ReactNode;
}) {
  return (
    <section id={id} aria-labelledby={`${id}-heading`} className="scroll-mt-24 pt-9">
      <h2 id={`${id}-heading`} className="text-2xl font-extrabold tracking-tight text-harbour">
        {title}
      </h2>
      <div className="mt-3 space-y-4 text-[15px] leading-7 text-charcoal">{children}</div>
    </section>
  );
}

function Sub({ title }: { title: string }) {
  return <h3 className="pt-2 text-lg font-extrabold text-harbour">{title}</h3>;
}

function Bullets({ items }: { items: readonly React.ReactNode[] }) {
  return (
    <ul className="list-disc space-y-1.5 pl-5">
      {items.map((item, index) => (
        <li key={index}>{item}</li>
      ))}
    </ul>
  );
}

const fmt = (value: number) => value.toFixed(2);

const EXAMPLE_1 = [
  ["Worlds", 200, 284, 33, 69, 12, false, "2026-06-28", "Count (1 of 3)"],
  ["Asian & Oceanian Championship", 150, 131, 1, 21, 10, false, "2026-12-19", "Count (2 of 3)"],
  ["Regatta of Champions (R.O.C.)", 150, 45, 8, 22, 14, true, "2026-11-14", "Count (3 of 3; N_eff = 150)"],
  ["Regional Open (Home)", 75, 106, 2, 6, 11, false, "2026-03-17", "Outside Best 3"],
] as const;

const EXAMPLE_2 = [
  ["Asian & Oceanian Championship", 150, 131, 8, 21, 10, false, "2026-12-19", "Count (1 of 3)"],
  ["Singapore Open (SYSC)", 75, 106, 3, 6, 11, false, "2026-03-17", "Count (2 of 3)"],
  ["Hong Kong Open (HKODA)", 75, 53, 4, 8, 9, false, "2026-10-19", "Count (3 of 3)"],
  ["Hong Kong Race Week", 75, 77, 10, 7, 9, false, "2026-02-01", "Excluded by Regional Open host cap"],
  ["National Championship (50–70)", 40, 83, 2, 7, 6, false, "2026-09-13", "Outside Best 3"],
] as const;

type ExampleRow = readonly [string, 200 | 150 | 75 | 40, number, number, number, number, boolean, string, string];

function examplePoints(row: ExampleRow, now?: Date) {
  const [, grade, n, p, mnas, races, isRoc, endDate] = row;
  return asianIndexPointsV2({
    grade,
    starters: n,
    place: p,
    verifiedMnas: mnas,
    raceCount: races,
    isInviteOnlyElite: isRoc,
    endDate: now ? endDate : undefined,
    now,
  });
}

function exampleRows(rows: readonly ExampleRow[], now: Date) {
  return rows.map((row) => {
    const [name, , n, p, , , , endDate, treatment] = row;
    return [
      name,
      n,
      p,
      fmt(examplePoints(row)),
      `${asianIndexRecencyWeight(endDate, now).toFixed(3)}×`,
      fmt(examplePoints(row, now)),
      treatment,
    ];
  });
}

function formatMethodologyDate(date: Date) {
  return new Intl.DateTimeFormat("en-GB", {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "UTC",
  }).format(date);
}

const COMPARISON_PLACES = [1, 10, 25, 50, 75, 100] as const;

export default function AsianOptimistIndexMethodologyPage() {
  const now = new Date();
  const asOf = formatMethodologyDate(now);
  const ex1Sum = EXAMPLE_1.slice(0, 3).reduce((sum, row) => sum + examplePoints(row), 0);
  const ex1LiveSum = EXAMPLE_1.slice(0, 3).reduce((sum, row) => sum + examplePoints(row, now), 0);
  const ex2Sum = EXAMPLE_2.slice(0, 3).reduce((sum, row) => sum + examplePoints(row), 0);
  const ex2LiveSum = EXAMPLE_2.slice(0, 3).reduce((sum, row) => sum + examplePoints(row, now), 0);

  return (
    <div className="min-h-screen bg-sailcloth pb-16">
      <header className="border-b border-harbour-shadow bg-harbour text-white">
        <div className="mx-auto max-w-4xl px-4 py-10 sm:px-6 lg:py-12">
          <Link
            href={ASIAN_INDEX_PATH}
            className="text-sm font-bold text-soft-aqua hover:text-white hover:underline"
          >
            ← SailorPath Asian and Oceania Optimist Index
          </Link>
          <p className="mt-4 text-xs font-extrabold uppercase tracking-[0.18em] text-soft-aqua">
            Methodology · {ASIAN_INDEX_BETA_REVISION}
          </p>
          <h1 className="mt-2 font-display text-3xl font-extrabold tracking-tight sm:text-5xl">
            Asian &amp; Oceania Optimist Index: Methodology
          </h1>
          <p className="mt-3 text-base leading-7 text-sailcloth">
            {ASIAN_INDEX_BETA_REVISION}, dated {ASIAN_INDEX_BETA_REVISION_DATE}. This is the 2026 year-end edition.
            V2 launched on {ASIAN_INDEX_BETA_DRAFT_DATE}. V3 keeps that Best-3 formula, convex scoring curve,
            depth-adjusted event ceilings, and smooth recency taper.
            This is an independent analytical index, not an official IODA or national federation ranking.
            On 1 January 2027 the ranking year advances, so sailors born in 2011 age out of the Optimist Index.
          </p>
        </div>
      </header>

      <div className="mx-auto max-w-4xl px-4 sm:px-6">
        <nav
          aria-label="Methodology sections"
          className="mt-6 rounded-xl border border-cool-veil bg-warm-white p-4 shadow-sm"
        >
          <p className="text-xs font-bold uppercase tracking-wide text-slate-soft">On this page</p>
          <ol className="mt-2 grid gap-x-6 gap-y-1 text-sm font-semibold text-harbour sm:grid-cols-2">
            {SECTIONS.map(([id, label]) => (
              <li key={id}>
                <a href={`#${id}`} className="underline-offset-2 hover:text-racing-deep hover:underline">
                  {label}
                </a>
              </li>
            ))}
          </ol>
        </nav>

        <Section id="purpose" title="1. Overview & eligibility">
          <p>
            The <strong>SailorPath Asian and Oceania Optimist Index</strong> is an independent analytical index of
            published Optimist results. It is not an official IODA or national federation ranking and must not be used
            as a team-selection tool. Event organisers, juries, and national authorities remain the authority for
            official results.
          </p>
          <p id="eligibility">A sailor appears in the live Index when:</p>
          <Bullets
            items={[
              "their recorded MNA representation belongs to Asia or Oceania (listed below);",
              "their recorded birth year, when available, indicates Optimist age eligibility (15 or under in the current calendar year); and",
              "they have at least one verified, positive-point result in a designated event within the active window.",
            ]}
          />
          <p>
            The index can include sailors whose birth year is not recorded. Their age eligibility is not yet
            confirmed, and the standings label those rows Unconfirmed. Missing sex is shown as — and is not treated as
            male. Representation, ages, fleet sizes and source evidence remain subject to review.
          </p>
          <AsianIndexTable
            caption="Eligible Asian and Oceanian MNA codes by region"
            headers={["Region", "Eligible MNA codes"]}
            rows={ASIAN_INDEX_MNA_REGIONS.map((r) => [r.region, r.codes.join(", ")])}
          />
        </Section>

        <Section id="grades" title="2. Event tiers, ceilings & split fleets">
          <p>
            The Index uses four designated event tiers with depth-adjusted point ceilings so larger, more international opens
            and deeper national championships earn proportionally higher maximum points than smaller fleets. Regional
            opens require at least {ASIAN_INDEX_GRADE_75_CRITERIA.starters} starters across{" "}
            {ASIAN_INDEX_GRADE_75_CRITERIA.verifiedMnas}+ MNAs and {ASIAN_INDEX_GRADE_75_CRITERIA.completedRaces}+
            completed races.
          </p>
          <AsianIndexTable
            caption="Event tiers, ceilings, host scope and gates"
            headers={["Tier (Ceiling)", "Events", "Host", "Gates"]}
            rows={ASIAN_INDEX_GRADES.map((g) => [`${g.ceilingRange} · ${g.label}`, g.events, g.host, g.gates])}
          />
          <Sub title="Qualifying-split fleets & invite-only championships" />
          <p>
            When an event runs a qualifying series and then splits into Gold and Silver fleets, the Index scores the{" "}
            <strong>combined recorded fleet size</strong> (<code>N = Gold + Silver</code>) with Silver finishers placed
            continuously behind Gold (<code>Gold 1..G</code>, <code>Silver G+1..G+S</code>). This rule applies to every
            qualifying-split event, including <strong>Eastern Seaboard</strong>, <strong>R.O.C. Kosmos</strong>,{" "}
            <strong>LYSC</strong>, the <strong>Australian Open fleet</strong>, and the{" "}
            <strong>New Zealand Open fleet</strong>.
          </p>
          <p>
            Gold and Silver fleets that are ranking or pathway divisions, rather than a qualifying split of one
            championship fleet, stay separate. <strong>SYSC</strong> and <strong>SNSC</strong> score the Optimist Gold
            championship fleet only. Intermediate, Green, White, and other development fleets are not scored. Separate
            Boys and Girls divisions (for example Europeans and Taiwan President&apos;s Cup) use their own division
            fleet size.
          </p>
          <p>
            For the invite-only <strong>Regatta of Champions (R.O.C.)</strong>, where all 45 starters are invited
            national/regional champions, the Index applies an effective elite field size of <code>N_eff = 150</code> so
            mid-fleet finishes against champions are not penalized like back-of-fleet finishes in an open regatta.
          </p>
          <Sub title="HKODA Open and National Championships" />
          <p>
            The HKODA Open and National Championships is one combined Hong Kong event. The Notice of Race opens the
            Main Fleet to all Optimist sailors and awards both an Open Championship, open to every Main Fleet
            competitor, and a National Championship for eligible Hong Kong sailors. The Index scores that Main Fleet
            once, as Hong Kong&apos;s Grade 75 open, using the recorded open fleet. Intermediate and Green fleets are
            not scored. Hong Kong currently has no separate designated national championship on the live register, so
            a Hong Kong sailor&apos;s HKODA result uses the Hong Kong open host cap and cannot also count Hong Kong
            Race Week.
          </p>
        </Section>

        <Section id="points" title="3. Convex Points, race weight & recency">
          <p className="rounded-lg bg-warm-white p-4 text-center text-lg font-extrabold text-harbour">
            Points = Ceiling × ((N_eff − P + 1) ÷ N_eff)^1.65 × RaceWeight × RecencyWeight
          </p>
          <Bullets
            items={[
              <>
                <strong>Convex finish curve (exponent 1.65):</strong> Rewards top-fleet and Gold-fleet finishes
                meaningfully more than mid- or back-of-fleet finishes, preventing a Bronze-fleet finish at Worlds from
                outscoring a win at a major regional international open.
              </>,
              <>
                <strong>Depth-adjusted ceilings:</strong> Worlds = <code>200</code>; Continental &amp; R.O.C. ={" "}
                <code>150</code>; Regional Opens = <code>75 + 15 × min(1, N/100) + 10 × min(1, MNAs/10)</code> (capped
                at <code>100</code>); National Championships = <code>50 + 20 × min(1, N/80)</code> (capped at{" "}
                <code>70</code>). A 0.9× ceiling factor for boys or girls Grade 75 fleets under 40
                starters is unused on the live register, because Regional Opens require at least 40
                starters.
              </>,
              <>
                <strong>Race-count weight:</strong> Events with <code>4+</code> completed races score at{" "}
                <code>1.00×</code>. Short-series Regional Opens and National Championships with <code>3</code>{" "}
                completed races score at <code>0.85×</code> instead of dropping to zero.
              </>,
              <>
                <strong>Three clocks:</strong> Results count at <code>100%</code> for the first <code>180</code> days
                after the event end date, then taper linearly to <code>80%</code> at <code>365</code> days and stay at
                that <code>80%</code> floor afterwards. A one-off event that is not part of a recognised annual series
                then leaves the Index 12 months after its end date. A recognised annual series stays until the next
                edition concludes and its verified scorecards are published, then that newer edition replaces it.
              </>,
              <>
                <strong>Rounding:</strong> Totals are computed using full precision and rounded to two decimal places
                for display.
              </>,
            ]}
          />
        </Section>

        <Section id="selection" title="4. Best-3 selection limits & ties">
          <p>
            To eliminate regional calendar-volume bias between sailors who can attend 6+ regional opens and sailors from
            countries that primarily race Worlds, Continentals, and their National Championship, the Index counts each
            sailor&apos;s highest-scoring <strong>Best 3</strong> combination satisfying all five rules:
          </p>
          <ol className="list-decimal space-y-1.5 pl-5">
            {ASIAN_INDEX_SELECTION_LIMITS.map((limit) => (
              <li key={limit}>{limit}</li>
            ))}
          </ol>
          <p>
            Sailing additional events is always pure upside: a lower result can never reduce a sailor&apos;s Best-3
            total. Ties on total Season Points are broken by highest championship points, then best Asian &amp;
            Oceanian anchor finish.
          </p>
        </Section>

        <Section id="examples" title="5. Worked examples">
          <p>
            These worked examples were published with V2 on 21 December 2026. The 1.00× columns keep
            that publication recency. Live recency and live points are calculated as of {asOf}.
          </p>
          <Sub title="Example 1: Championship sailor with 3 elite starts" />
          <AsianIndexTable
            caption="Example 1 results, publication points, and live recency"
            headers={["Result", "N", "P", "1.00× Points", "Live recency", "Live points", "Treatment"]}
            rows={exampleRows(EXAMPLE_1, now)}
            numericColumns={[1, 2, 3, 4, 5]}
          />
          <p>
            Sum of unrounded Best-3 scores at 1.00× recency → displayed Season Points:{" "}
            <strong>{fmt(ex1Sum)}</strong>. As of {asOf}, the same Best 3 with live recency is{" "}
            <strong>{fmt(ex1LiveSum)}</strong>. A Worlds finish from 28 June 2026 is already below
            the publication total.
          </p>

          <Sub title="Example 2: Regional open circuit sailor with host cap" />
          <AsianIndexTable
            caption="Example 2 results, publication points, and live recency"
            headers={["Result", "N", "P", "1.00× Points", "Live recency", "Live points", "Treatment"]}
            rows={exampleRows(EXAMPLE_2, now)}
            numericColumns={[1, 2, 3, 4, 5]}
          />
          <p>
            Sum of unrounded Best-3 scores at 1.00× recency → displayed Season Points:{" "}
            <strong>{fmt(ex2Sum)}</strong>. As of {asOf}, the same Best 3 with live recency is{" "}
            <strong>{fmt(ex2LiveSum)}</strong>. The national row uses the 50–70 ceiling; 68.61
            is not a 40-point national score.
          </p>

          <Sub title="Points comparison across tiers (100-boat fleet, 1.00× recency)" />
          <AsianIndexTable
            caption="Points by place in a 100-starter competition (10 MNAs for Regional Open)"
            headers={["Place", "Worlds (200)", "Continental (150)", "Regional Open (100)", "National (70)"]}
            rows={COMPARISON_PLACES.map((place) => [
              place,
              fmt(asianIndexPointsV2({ grade: 200, starters: 100, place })),
              fmt(asianIndexPointsV2({ grade: 150, starters: 100, place })),
              fmt(asianIndexPointsV2({ grade: 75, starters: 100, place, verifiedMnas: 10 })),
              fmt(asianIndexPointsV2({ grade: 40, starters: 100, place })),
            ])}
            numericColumns={[1, 2, 3, 4]}
          />
        </Section>

        <Section id="revisions" title="6. Governance & revision log">
          <p>
            Standings and event registers recompute from SailorPath&apos;s published regatta records.
            Corrections to results or sailor birth years/MNAs can update the live Index on a subsequent revalidation
            cycle. Event gates, starter counts, identity matching and source evidence remain under review; the Index
            should not be used for team selection.
          </p>
          <AsianIndexTable
            caption="Methodology revision log"
            headers={["Version", "Date", "Changes"]}
            rows={[
              ["0.1–0.3", "18 October 2026", "Initial consultation drafts defining formula, caps, and Grade 75/40 criteria."],
              [
                "V1 (Beta)",
                "18 October 2026",
                "Expanded scope to include Oceania (AUS, NZL, etc.) alongside Asia; launched at /optimist/asian-index.",
              ],
              [
                "V1.1 (Beta)",
                "16 November 2026",
                "Promoted Worlds to Grade 200 (max 1); retained Continentals and added R.O.C. at Grade 150 (max 2); combined Gold+Silver qualifying-split fleets (Kosmos 122, Eastern Seaboard 135); moved standings to live DB scoring. Power Rating, 90-day Form, and U13 / Next-Gen views were drafted in the scoring library and are not shown on the live V2 Index.",
              ],
              [
                "V2 (Beta)",
                "21 December 2026",
                "Moved from Best-5 linear points to Best-3 convex scoring (((N_eff−P+1)/N_eff)^1.65) to remove regional volume bias and back-of-fleet distortion; added depth-adjusted ceilings for Regional Opens (75–100) and Nationals (50–70); applied effective elite field N_eff = 150 for invite-only R.O.C.; added 0.85× weight for 3-race nationals/opens and smooth 100%→80% recency taper (180–365 days); registered 58th All Japan 2026.",
              ],
              [
                "V2.1 (Beta)",
                "27 December 2026",
                "Published one Gold/Silver rule: combine every qualifying-split fleet (Eastern Seaboard 135, Kosmos 122, LYSC 99, Australian Open 90, New Zealand Open 86) and keep ranking/pathway Gold fleets separate (SYSC, SNSC). Intermediate and other development fleets stay unscored.",
              ],
              [
                "V2.2 (Beta)",
                "28 December 2026",
                "Showed the calculation date, recency weights, unconfirmed ages, and unknown sex on the live Index; published HKODA as Hong Kong's Grade 75 open and the three recency clocks; date-stamped the worked examples and showed live recency beside them; labelled national example points as 50–70; linked Index results to canonical event-hub sheets.",
              ],
              [
                "V2.3 (Beta)",
                "28 December 2026",
                "Designated 38th Phuket King's Cup 2026 Optimist as a Thailand Grade 75 open (59 starters, 10 races, 6 MNAs) after the official notice-board HTML matched the published sheet. Dropped Japan from the open national-championship nomination list now that All Japan 2026 is scored.",
              ],
              [
                "V2.3",
                "28 December 2026",
                "Graduated the V2 Index out of Beta across SailorPath while retaining the independent non-IODA governance note and live source-backed recomputation.",
              ],
              [
                "V3",
                "29 December 2026",
                "First stable year-end edition after V2.3. Best-3 formula unchanged. Proposed-register notes aligned with the live scored register, including the 2026 Asian & Oceanian Championship, Mussanah Race Week, and Thailand Youth Nationals. Standings remain on the 2026 age year until 1 January 2027, when sailors born in 2011 age out.",
              ],
            ]}
          />
        </Section>
      </div>
    </div>
  );
}

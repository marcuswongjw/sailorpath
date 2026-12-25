import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it } from "vitest";
import { PublicRegattaResults } from "./PublicRegattaResults";

describe("PublicRegattaResults", () => {
  it("preserves mixed review reasons without inventing an identity-only shortfall", () => {
    const notice = "Partial import: 30 of 35 class entries imported; 5 awaiting identity or source review.";
    const html = renderToStaticMarkup(
      <PublicRegattaResults accent="orange" totalFleetSize={35} results={[]} pendingIdentityReview importNotice={notice} />
    );
    expect(html).toContain(notice);
    expect(html).not.toContain("entries await sailor identity review");
  });

  it("explains class subsets of a combined handicap fleet without labelling them missing entries", () => {
    const notice = "Original combined PY handicap standings; class subset, with original ranks and scores.";
    const html = renderToStaticMarkup(
      <PublicRegattaResults accent="sky" totalFleetSize={34} results={[]} importNotice={notice} />
    );
    expect(html).toContain(notice);
    expect(html).not.toContain("identity review");
  });
  it("shows the imported count and official fleet size when identities are deferred", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults accent="orange" totalFleetSize={4} results={[]} pendingIdentityReview />
    );
    expect(html).toContain('role="status"');
    expect(html).toContain("Partial import: 0 of 4 entries are shown.");
    expect(html).toContain("4 entries await sailor identity review.");
  });

  it("does not imply an identity hold for ordinary result tables", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults accent="orange" totalFleetSize={4} results={[]} />
    );
    expect(html).not.toContain("Partial import:");
  });

  it("renders every race and preserves discard and penalty notation", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults
        accent="orange"
        totalFleetSize={77}
        raceCount={6}
        results={[
          {
            resultId: "result-1",
            sailorId: "sailor-1",
            regattaId: "regatta-1",
            rank: 1,
            nettScore: 11,
            totalScore: 27,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Test Sailor",
            sailNumber: "SGP 1234",
            handle: "test-sailor",
            gender: "female",
            sailorGender: "female",
            birthYear: 2012,
            nationality: "SGP",
            sailorNationality: "SGP",
            raceResults: [
              {
                regattaResultId: "result-1",
                raceNumber: 1,
                score: 1,
                scoringCode: null,
                discarded: false,
                rawValue: "1",
              },
              {
                regattaResultId: "result-1",
                raceNumber: 6,
                score: 78,
                scoringCode: "DSQ",
                discarded: true,
                rawValue: "(78 DSQ)",
              },
            ],
          },
        ]}
      />
    );

    expect(html).toContain("Nationality: ");
    expect(html).toContain("Gender: ");
    expect(html).toContain("Born: ");
    expect(html).toContain("R1");
    expect(html).toContain("R6");
    expect(html).not.toContain("<article");
    expect(html).toContain("(78 DSQ)");
    expect(html).toContain('title="Discarded score"');
    // Phones get the score plus a small superscript code instead of "(78 DSQ)",
    // which is wider than a 52px race chip.
    expect(html).toMatch(/aria-hidden="true" class="[^"]*max-lg:inline-flex">78<sup[^>]*>DSQ<\/sup>/);
    expect(html).not.toContain("Percentile");
    expect(html).not.toContain("Top 20%");
  });

  it("does not render phantom race columns when no race-by-race results have been imported yet", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults
        accent="sky"
        totalFleetSize={50}
        raceCount={6}
        results={[
          {
            resultId: "res-only-totals",
            sailorId: "sailor-totals",
            regattaId: "regatta-totals",
            rank: 1,
            nettScore: 10,
            totalScore: 10,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Total Only Sailor",
            sailNumber: "SGP 99",
            handle: "total-only",
            gender: "male",
            sailorGender: "male",
            birthYear: 2011,
            nationality: "SGP",
            sailorNationality: "SGP",
            raceResults: [],
          },
        ]}
      />
    );

    expect(html).not.toContain(">R1<");
    expect(html).not.toContain(">R6<");
    expect(html).not.toContain("published race score");
    expect(html).toContain("Total Only Sailor");
    expect(html).toContain("Total");
    expect(html).toContain("Nett");
    expect(html).not.toContain("Is this you or your child?");
    expect(html).not.toContain(">Claim<");
  });

  it("links an unclaimed sailor to claim, and skips a claimed sailor", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults
        accent="orange"
        totalFleetSize={12}
        eventRef="pattaya-2026"
        results={[
          {
            resultId: "open-result",
            sailorId: "sailor-open",
            regattaId: "regatta-1",
            rank: 2,
            nettScore: 8,
            totalScore: 10,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Open Sailor",
            sailNumber: "SGP 1",
            handle: "open-sailor",
            profileClaimed: false,
            raceResults: [],
          },
          {
            resultId: "claimed-result",
            sailorId: "sailor-claimed",
            regattaId: "regatta-1",
            rank: 1,
            nettScore: 4,
            totalScore: 6,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Claimed Sailor",
            sailNumber: "SGP 2",
            handle: "claimed-sailor",
            profileClaimed: true,
            raceResults: [],
          },
        ]}
      />
    );

    expect(html).toContain("Is this you or your child?");
    expect(html).toContain('aria-label="Claim profile for Open Sailor"');
    expect(html).toContain(">Claim profile<");
    expect(html).toContain('href="/login?next=%2Fsailors%2Fopen-sailor%3Fclaim%3D1%26ref%3Dpattaya-2026"');
    expect(html).toContain('href="/sailors/claimed-sailor"');
    expect(html).toContain("Claimed");
    expect(html).toContain("1 of 2 sailors has claimed");
    expect(html).not.toContain("next=%2Fsailors%2Fclaimed-sailor");

    const loggedInHtml = renderToStaticMarkup(
      <PublicRegattaResults
        accent="orange"
        totalFleetSize={12}
        isLoggedIn
        eventRef="pattaya-2026"
        results={[
          {
            resultId: "open-result",
            sailorId: "sailor-open",
            regattaId: "regatta-1",
            rank: 2,
            nettScore: 8,
            totalScore: 10,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Open Sailor",
            sailNumber: "SGP 1",
            handle: "open-sailor",
            profileClaimed: false,
            raceResults: [],
          },
        ]}
      />
    );
    expect(loggedInHtml).toContain('href="/sailors/open-sailor?claim=1&amp;ref=pattaya-2026"');
  });

  it("labels a crewed boat entry without duplicating its score row", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults
        accent="orange"
        totalFleetSize={12}
        results={[
          {
            resultId: "crew-result",
            sailorId: "sailor-1",
            regattaId: "regatta-crew",
            rank: 1,
            nettScore: 8,
            totalScore: 11,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Seth Low / Amos Tham",
            sailNumber: "SGP 29",
            handle: "seth-low",
            raceResults: [],
            entryType: "crew",
            entrySailNumber: "SGP 29",
            participants: [
              {
                id: "participant-1",
                resultId: "crew-result",
                sailorId: "sailor-1",
                sailorName: "Seth Low",
                handle: "seth-low",
                sourceName: "Seth Low",
                displayOrder: 1,
                role: "helm",
                matchStatus: "matched",
                rankingCredit: false,
              },
              {
                id: "participant-2",
                resultId: "crew-result",
                sailorId: "sailor-2",
                sailorName: "Amos Tham",
                handle: "amos-tham",
                sourceName: "Amos Tham",
                displayOrder: 2,
                role: "crew",
                matchStatus: "matched",
                rankingCredit: false,
              },
            ],
          },
        ]}
      />
    );

    expect(html).toContain("Crew · Seth Low (helm) / Amos Tham (crew) · Sail SGP 29");
    expect((html.match(/Seth Low \/ Amos Tham/g) || []).length).toBeGreaterThan(0);
  });

  it("renders primary English name with native Japanese Kanji as secondary subtext", () => {
    const html = renderToStaticMarkup(
      <PublicRegattaResults
        accent="orange"
        totalFleetSize={81}
        results={[
          {
            resultId: "res-jpn-1",
            sailorId: "sailor-shoi",
            regattaId: "regatta-all-japan",
            rank: 1,
            nettScore: 9,
            totalScore: 14,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Shoi Fujita",
            entryLabel: "藤田 翔伊",
            sailNumber: "JPN 3407",
            handle: "opti-jpn-shoi-fujita-3407",
            raceResults: [],
          },
          {
            resultId: "res-sgp-1",
            sailorId: "sailor-ethan",
            regattaId: "regatta-all-japan",
            rank: 2,
            nettScore: 12,
            totalScore: 18,
            isDns: false,
            isOverseasCommitment: false,
            sailorName: "Ethan Chia",
            entryLabel: "ETHAN CHIA",
            sailNumber: "SGP 111",
            handle: "ethan-chia",
            raceResults: [],
          },
        ]}
      />
    );

    // English names rendered as primary text inside links
    expect(html).toContain("Shoi Fujita");
    expect(html).toContain("Ethan Chia");

    // Kanji rendered with Japanese language attribute and subtle style
    expect(html).toContain('lang="ja"');
    expect(html).toContain("藤田 翔伊");

    // Case-insensitive duplicate entry label is suppressed (not rendered as secondary text)
    expect(html).not.toContain(">ETHAN CHIA<");
  });

  it("hides demographic columns that are populated for under 10% of rows", () => {
    const rows = Array.from({ length: 20 }, (_, index) => ({
      resultId: `sparse-${index}`,
      sailorId: `sailor-${index}`,
      regattaId: "regatta-sparse",
      rank: index + 1,
      nettScore: 10 + index,
      totalScore: 10 + index,
      isDns: false,
      isOverseasCommitment: false,
      sailorName: `Sailor ${index + 1}`,
      sailNumber: `SGP ${1000 + index}`,
      handle: `sailor-${index}`,
      nationality: "SGP",
      gender: index === 0 ? "male" : null,
      birthYear: index === 0 ? 2012 : null,
      raceResults: [],
    }));
    const html = renderToStaticMarkup(
      <PublicRegattaResults accent="sky" totalFleetSize={20} results={rows} />
    );

    expect(html).toContain("Nationality: ");
    expect(html).not.toContain("Gender: ");
    expect(html).not.toContain("Born: ");
  });

  it("hides a column filled for under a quarter of rows even when it passes 10%", () => {
    const rows = Array.from({ length: 20 }, (_, index) => ({
      resultId: `quarter-${index}`,
      sailorId: `sailor-q-${index}`,
      regattaId: "regatta-quarter",
      rank: index + 1,
      nettScore: 10 + index,
      totalScore: 10 + index,
      isDns: false,
      isOverseasCommitment: false,
      sailorName: `Sailor ${index + 1}`,
      sailNumber: `SGP ${2000 + index}`,
      handle: `sailor-q-${index}`,
      nationality: "SGP",
      gender: index < 3 ? "female" : null,
      birthYear: index < 3 ? 2012 : null,
      raceResults: [],
    }));
    const html = renderToStaticMarkup(
      <PublicRegattaResults accent="sky" totalFleetSize={20} results={rows} />
    );

    expect(html).toContain("Nationality: ");
    expect(html).not.toContain("Gender: ");
    expect(html).not.toContain("Born: ");
  });
});

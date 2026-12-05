import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { expect, it } from "vitest";

const sql = readFileSync(resolve("scripts/content/publish-event-retrospectives-2026-12-05.sql"), "utf8");
const expected = [
  ["all-japan-optimist-2026-hayama-championship-scorecard", "2026-11-22T16:00:00.000Z", "Open the Hayama Optimist scorecard", 1349],
  ["queensland-optimist-2026-three-fleets-from-bowen", "2026-11-28T16:00:00.000Z", "Explore the Queensland event and choose a fleet", 1521],
  ["sail-melbourne-2026-explore-class-scorecards", "2026-11-30T16:00:00.000Z", "Browse Sail Melbourne’s class scorecards", 1699],
] as const;

it("publishes only the three approved event articles with separate archive and actual timestamps", async () => {
  const db = new PGlite();
  try {
    // This isolated in-memory schema never connects to production or regatta tables.
    await db.exec(`CREATE TABLE news_articles (
      slug text PRIMARY KEY, kind text, title text, summary text, body text,
      author_display_name text, source_url text, source_label text,
      related_class text, related_region text, tags jsonb, status text,
      published_at timestamptz, updated_at timestamptz, reviewed_at timestamptz
    );`);
    const localSql = sql.replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;");
    await db.exec(localSql);
    const { rows } = await db.query<Record<string, unknown>>("SELECT * FROM news_articles");
    expect(rows).toHaveLength(3);
    for (const [slug, publishedAt, sourceLabel, bodyLength] of expected) {
      const row = rows.find((item) => item.slug === slug)!;
      expect(row).toMatchObject({ status: "published", kind: "result_report", source_label: sourceLabel, author_display_name: "SailorPath" });
      expect(new Date(row.published_at as string).toISOString()).toBe(publishedAt);
      expect(new Date(row.updated_at as string).getTime()).toBeGreaterThan(new Date(publishedAt).getTime());
      expect(row.reviewed_at).toEqual(row.updated_at);
      expect((row.body as string).length).toBe(bodyLength);
      expect(row.body).not.toMatch(/\[\d+\]|EDITORIAL|ARTICLE BODY|REVIEW REFERENCES|DRAFT|sourceUrl:|!\[/);
      expect(row.tags).not.toContain("pdf-verified");
      expect(row.source_url).toMatch(/^https:\/\/sailorpath\.com\/regattas\//);
    }
    for (const slug of [expected[1][0], expected[2][0]]) {
      expect(rows.find((row) => row.slug === slug)?.body).toContain("Final status not confirmed");
    }
    await expect(db.exec(localSql)).rejects.toThrow("already exists");
    await db.exec("ROLLBACK;");
    expect((await db.query("SELECT * FROM news_articles")).rows).toHaveLength(3);
    expect(sql).not.toMatch(/INSERT INTO public\.(?:regattas|sailors|profiles)|UPDATE |DELETE FROM /i);
  } finally {
    await db.close();
  }
});

import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { expect, it } from "vitest";

const sql = readFileSync(
  resolve("scripts/content/publish-december-asian-championships-2026-12-22.sql"),
  "utf8"
);

it("publishes only the December 2026 Asian championships recap with guarded metadata", async () => {
  const db = new PGlite();
  try {
    await db.exec(`CREATE TABLE news_articles (
      id serial PRIMARY KEY, slug text UNIQUE NOT NULL, kind text, title text NOT NULL,
      summary text NOT NULL, body text NOT NULL, author_display_name text NOT NULL,
      source_url text, source_label text, related_class text, related_region text,
      tags jsonb, status text NOT NULL, published_at timestamptz, updated_at timestamptz,
      reviewed_at timestamptz
    );`);
    const localSql = sql.replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;");
    await db.exec(localSql);
    const { rows } = await db.query<Record<string, unknown>>("SELECT * FROM news_articles");
    expect(rows).toHaveLength(1);
    const row = rows[0];
    expect(row).toMatchObject({
      slug: "singapore-podiums-december-2026-asian-championships",
      status: "published",
      kind: "result_report",
      related_class: "Optimist",
      related_region: "Asia",
      source_url: "https://sailorpath.com/regattas/6th-ilca-asian-championships-2026-pattaya",
      source_label: "Explore the December championship scorecards",
      author_display_name: "SailorPath",
    });
    expect(new Date(row.published_at as string).toISOString()).toBe("2026-12-21T16:00:00.000Z");
    expect(new Date(row.updated_at as string).getTime()).toBeGreaterThan(
      new Date(row.published_at as string).getTime()
    );
    expect(row.reviewed_at).toEqual(row.updated_at);
    const body = row.body as string;
    expect(body).toContain("Ashlyn Tham");
    expect(body).toContain("131 sailors from 21 nations");
    expect(body).toContain("provisional");
    expect(body).not.toMatch(/\[\d+\]|EDITORIAL|DRAFT|sourceUrl:|!\[/);
    expect(row.tags).not.toContain("pdf-verified");
    await expect(db.exec(localSql)).rejects.toThrow(/already exists/);
  } finally {
    await db.close();
  }
});

it("maps the recap to an existing cover image", () => {
  const news = readFileSync(resolve("src/lib/news.ts"), "utf8");
  expect(news).toContain('"singapore-podiums-december-2026-asian-championships": {');
  expect(existsSync(resolve("public/news/asian-championships-2026-cover.webp"))).toBe(true);
});

import { createHash } from "node:crypto";
import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { pgcrypto } from "@electric-sql/pglite/contrib/pgcrypto";
import { expect, it } from "vitest";
import { parseNewsBody } from "@/lib/newsBody";

const sql = readFileSync(resolve("scripts/content/publish-singapore-optimist-record-2027-01-02.sql"), "utf8");
const sha = (b: string) => createHash("sha256").update(b, "utf8").digest("hex");

it("publishes the Singapore Optimist record post with two inline photos", async () => {
  const db = new PGlite({ extensions: { pgcrypto } });
  try {
    await db.exec(`CREATE EXTENSION IF NOT EXISTS pgcrypto;
      CREATE TABLE news_articles (
        id serial PRIMARY KEY, slug text UNIQUE NOT NULL, kind text, title text NOT NULL,
        summary text NOT NULL, body text NOT NULL, author_display_name text NOT NULL,
        source_url text, source_label text, related_class text, related_region text,
        related_sailor_id text, tags jsonb, status text NOT NULL, published_at timestamptz,
        updated_at timestamptz, reviewed_at timestamptz
      );`);
    const bodies = [...sql.matchAll(/\$body\$([\s\S]*?)\$body\$/g)].map((m) => m[1]);
    expect(bodies).toHaveLength(1);
    await db.exec(
      sql
        .replace(/'[0-9a-f]{64}'/g, () => `'${sha(bodies[0])}'`)
        .replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;")
    );
    const { rows } = await db.query<{ body: string; status: string; published_at: string; related_class: string }>(
      "SELECT body, status, published_at, related_class FROM news_articles WHERE slug='singapore-optimist-record'"
    );
    expect(rows).toHaveLength(1);
    expect(rows[0].status).toBe("published");
    expect(rows[0].related_class).toBe("Optimist");
    expect(new Date(rows[0].published_at).toISOString()).toBe("2027-01-02T04:00:00.000Z");
    const blocks = parseNewsBody(rows[0].body);
    expect(blocks[0].type).toBe("paragraph");
    expect(blocks.at(-1)?.type).toBe("paragraph");
    const figures = blocks.filter((b) => b.type === "figure");
    expect(figures.map((f) => (f.type === "figure" ? f.src : ""))).toEqual([
      "/news/singapore-optimist-record-nigel-tan.webp",
      "/news/singapore-optimist-record-ashlea-tham.webp",
    ]);
    expect(rows[0].body).not.toMatch(/!\[[^\]]*\n/); // every figure is a single block line
    expect(rows[0].body).toContain("23 points behind Rok Verderber");
  } finally {
    await db.close();
  }
});

it("maps the record post to its committed cover and inline images", () => {
  const news = readFileSync(resolve("src/lib/news.ts"), "utf8");
  expect(news).toContain('"singapore-optimist-record": {');
  expect(news).toContain("/news/singapore-optimist-record-cover.webp");
  expect(news).toContain('"Photos: Team Singapore / Sport Singapore"');
  for (const f of ["cover", "nigel-tan", "ashlea-tham"]) {
    expect(existsSync(resolve(`public/news/singapore-optimist-record-${f}.webp`))).toBe(true);
  }
});

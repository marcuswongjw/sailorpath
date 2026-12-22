import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { pgcrypto } from "@electric-sql/pglite/contrib/pgcrypto";
import { expect, it } from "vitest";

const sql = readFileSync(
  resolve("scripts/content/publish-x15-and-icr-posts-2026-12-22.sql"),
  "utf8"
);
const SLUGS = [
  "x15-asian-cup-2026-singapore-u17-podium",
  "rfbyc-international-classes-regatta-2026-optimist-1-2",
];

const X15_BODY =
  "The X-15 Asian Cup 2026 took place at Amara Watersports Club in Jomtien, Pattaya, Thailand, from 18 to 20 December.";
const ICR_BODY =
  "Jedd Lam (SGP 2000) finished on 10 points from 15, with a win in race five and another in race nine.";

async function createDrafts() {
  const db = new PGlite({ extensions: { pgcrypto } });
  await db.exec(`CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE TABLE news_articles (
      id serial PRIMARY KEY, slug text UNIQUE NOT NULL, kind text, title text NOT NULL,
      summary text NOT NULL, body text NOT NULL, author_display_name text NOT NULL,
      source_url text, source_label text, related_class text, related_region text,
      tags jsonb, status text NOT NULL, published_at timestamptz, updated_at timestamptz,
      reviewed_at timestamptz
    );`);
  for (const [slug, body, day] of [
    [SLUGS[0], X15_BODY, "2026-12-20T16:00:00Z"],
    [SLUGS[1], ICR_BODY, "2026-12-07T16:00:00Z"],
  ]) {
    await db.query(
      `INSERT INTO news_articles (slug, kind, title, summary, body, author_display_name, status, published_at, updated_at)
       VALUES ($1, 'result_report', 'T', 'S', $2, 'SailorPath', 'draft', $3, now())`,
      [slug, body, day]
    );
  }
  return db;
}

function withReviewedHashes(drafts: { slug: string; h: string }[]) {
  const cases = drafts
    .map((d) => `('${d.slug}','${d.h}')`)
    .join(",\n");
  return sql
    .replace(/\(VALUES [\s\S]*?\) AS v\(slug, h\)/, `(VALUES ${cases}) AS v(slug, h)`)
    .replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;");
}

async function hashes(db: PGlite) {
  const { rows } = await db.query<{ slug: string; h: string }>(
    "SELECT slug, encode(sha256(convert_to(body,'UTF8')),'hex') h FROM news_articles ORDER BY slug"
  );
  return rows;
}

it("publishes exactly the two reviewed drafts and keeps their backdated dates", async () => {
  const db = await createDrafts();
  try {
    await db.exec(withReviewedHashes(await hashes(db)));
    const { rows } = await db.query<Record<string, unknown>>(
      "SELECT * FROM news_articles ORDER BY published_at"
    );
    expect(rows.map((r) => r.slug)).toEqual([SLUGS[1], SLUGS[0]]);
    for (const row of rows) {
      expect(row.status).toBe("published");
      expect(row.reviewed_at).toEqual(row.updated_at);
    }
    expect(new Date(rows[0].published_at as string).toISOString()).toBe("2026-12-07T16:00:00.000Z");
    expect(new Date(rows[1].published_at as string).toISOString()).toBe("2026-12-20T16:00:00.000Z");
  } finally {
    await db.close();
  }
});

it("refuses to publish when a draft body changed after review", async () => {
  const db = await createDrafts();
  try {
    const pinned = withReviewedHashes(await hashes(db));
    await db.query(`UPDATE news_articles SET body = body || ' edited' WHERE slug = $1`, [SLUGS[0]]);
    await expect(db.exec(pinned)).rejects.toThrow(/changed since review/);
    await db.exec("ROLLBACK").catch(() => {});
    const { rows } = await db.query<{ status: string }>("SELECT status FROM news_articles");
    expect(rows.every((r) => r.status === "draft")).toBe(true);
  } finally {
    await db.close();
  }
});

it("maps both posts to committed cover images", () => {
  const news = readFileSync(resolve("src/lib/news.ts"), "utf8");
  for (const [slug, file] of [
    [SLUGS[0], "public/news/x15-asian-cup-2026-cover.webp"],
    [SLUGS[1], "public/news/rfbyc-icr-2026-cover.webp"],
  ]) {
    expect(news).toContain(`"${slug}": {`);
    expect(news).toContain(`/news/${file.split("/").pop()}`);
    expect(existsSync(resolve(file))).toBe(true);
  }
});

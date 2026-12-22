import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { pgcrypto } from "@electric-sql/pglite/contrib/pgcrypto";
import { expect, it } from "vitest";

const sql = readFileSync(
  resolve("scripts/content/publish-ilca-open-and-phuket-posts-2026-12-22.sql"),
  "utf8"
);
const SLUGS = [
  "singapore-ilca-open-2026-wai-zhi-tong-wins",
  "phuket-kings-cup-2026-dinghy-final-results",
];

const ILCA_BODY =
  "The 49th Singapore ILCA Open took place at NSRCC Seasports Centre on the Changi coast on 5 and 6 December, hosted by SAF Yacht Club. Fifty-five sailors raced in the ILCA 4 and ILCA 6 fleets, and the regatta counts towards the Singapore national ranking.";
const PHUKET_BODY =
  "The 38th Phuket King's Cup Regatta ran from 5 to 12 December 2026, with the international dinghy classes racing for four days from 7 to 10 December off Kata Beach. Final results are now published on SailorPath for three of those fleets: Optimist, ILCA 4 and 420.";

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
    [SLUGS[0], ILCA_BODY, "2026-12-06T16:00:00Z"],
    [SLUGS[1], PHUKET_BODY, "2026-12-10T16:00:00Z"],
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
    expect(rows.map((r) => r.slug)).toEqual([SLUGS[0], SLUGS[1]]);
    for (const row of rows) {
      expect(row.status).toBe("published");
      expect(row.reviewed_at).toEqual(row.updated_at);
    }
    expect(new Date(rows[0].published_at as string).toISOString()).toBe("2026-12-06T16:00:00.000Z");
    expect(new Date(rows[1].published_at as string).toISOString()).toBe("2026-12-10T16:00:00.000Z");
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
    [SLUGS[0], "public/news/singapore-ilca-open-2026-cover.webp"],
    [SLUGS[1], "public/news/phuket-kings-cup-2026-cover.webp"],
  ]) {
    expect(news).toContain(`"${slug}": {`);
    expect(news).toContain(`/news/${file.split("/").pop()}`);
    expect(existsSync(resolve(file))).toBe(true);
  }
});

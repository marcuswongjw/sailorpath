import { createHash } from "node:crypto";
import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { pgcrypto } from "@electric-sql/pglite/contrib/pgcrypto";
import { expect, it } from "vitest";

const sql = readFileSync(
  resolve("scripts/content/publish-optimist-index-v2-2026-12-28.sql"),
  "utf8"
);
const SLUG = "optimist-index-v2";
const REVIEWED_22_DEC_HASH =
  "4046872124f80eef4a0887b1743c1738ec8d463e0db9ef5af8daf705dbf386a2";
const REVIEWED_28_DEC_HASH =
  "f7b180761d2f2355ada6b2e131b36134b67dd68080b7cdf013df7a6f6138ca94";
const BODY = "The SailorPath Asian and Oceania Optimist Index has graduated out of Beta.";
const FIXTURE_HASH = createHash("sha256").update(BODY).digest("hex");

async function createDraft() {
  const db = new PGlite({ extensions: { pgcrypto } });
  await db.exec(`CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE TABLE news_articles (
      id serial PRIMARY KEY, slug text UNIQUE NOT NULL, kind text, title text NOT NULL,
      summary text NOT NULL, body text NOT NULL, author_display_name text NOT NULL,
      source_url text, source_label text, related_class text, related_region text,
      tags jsonb, status text NOT NULL, published_at timestamptz, updated_at timestamptz,
      reviewed_at timestamptz
    );`);
  await db.query(
    `INSERT INTO news_articles (slug, title, summary, body, author_display_name, status, published_at)
     VALUES ($1, 'Old title', 'Old summary', $2, 'SailorPath', 'draft', '2026-12-28T04:00:00Z')`,
    [SLUG, BODY]
  );
  return db;
}

function pinned(hash: string) {
  return sql
    .replace(REVIEWED_22_DEC_HASH, hash)
    .replace(REVIEWED_28_DEC_HASH, hash)
    .replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;")
    .replace(
      /IF \(SELECT encode\(sha256[\s\S]*?END IF;/,
      "IF (SELECT encode(sha256(convert_to(body,'UTF8')),'hex') FROM public.news_articles WHERE slug='optimist-index-v2') <> '" +
        REVIEWED_28_DEC_HASH +
        "' THEN RAISE EXCEPTION 'Published body hash mismatch'; END IF;"
    );
}

it("publishes the reviewed draft with its backdated 28 Dec date", async () => {
  const db = await createDraft();
  try {
    await db.exec(pinned(FIXTURE_HASH));
    const { rows } = await db.query<Record<string, unknown>>(
      "SELECT * FROM news_articles"
    );
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ slug: SLUG, status: "published" });
    expect(rows[0].reviewed_at).toEqual(rows[0].updated_at);
    expect(new Date(rows[0].published_at as string).toISOString()).toBe(
      "2026-12-28T04:00:00.000Z"
    );
  } finally {
    await db.close();
  }
});

it("refuses to publish when the draft changed after review", async () => {
  const db = await createDraft();
  try {
    const stmt = pinned(FIXTURE_HASH);
    await db.query(`UPDATE news_articles SET body = body || ' edited'`);
    await expect(db.exec(stmt)).rejects.toThrow(/changed since the 28 Dec review/);
    await db.exec("ROLLBACK").catch(() => {});
    const { rows } = await db.query<{ status: string }>("SELECT status FROM news_articles");
    expect(rows.every((r) => r.status === "draft")).toBe(true);
  } finally {
    await db.close();
  }
});

it("maps the post to a committed cover image", () => {
  const news = readFileSync(resolve("src/lib/news.ts"), "utf8");
  expect(news).toContain(`"${SLUG}": {`);
  expect(news).toContain("/news/optimist-index-v2-cover.webp");
  expect(existsSync(resolve("public/news/optimist-index-v2-cover.webp"))).toBe(true);
});

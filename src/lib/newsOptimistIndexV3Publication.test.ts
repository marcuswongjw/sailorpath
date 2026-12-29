import { createHash } from "node:crypto";
import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { pgcrypto } from "@electric-sql/pglite/contrib/pgcrypto";
import { expect, it } from "vitest";

const sql = readFileSync(
  resolve("scripts/content/publish-optimist-index-v3-2026-12-30.sql"),
  "utf8"
);
const SLUG = "optimist-index-v3";
const BODY = readFileSync(
  resolve("scripts/content/optimist-index-v3-2026-12-30-body.txt"),
  "utf8"
).replace(/\n$/, "");
const BODY_HASH = createHash("sha256").update(BODY).digest("hex");

async function createDb() {
  const db = new PGlite({ extensions: { pgcrypto } });
  await db.exec(`CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE TABLE news_articles (
      id serial PRIMARY KEY, slug text UNIQUE NOT NULL, kind text, title text NOT NULL,
      summary text NOT NULL, body text NOT NULL, author_display_name text NOT NULL,
      source_url text, source_label text, related_class text, related_region text,
      tags jsonb, status text NOT NULL, published_at timestamptz, updated_at timestamptz,
      reviewed_at timestamptz
    );`);
  return db;
}

function executableSql() {
  return sql.replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;");
}

it("publishes the V3 year-end post with its 30 Dec date", async () => {
  const db = await createDb();
  try {
    await db.exec(executableSql());
    const { rows } = await db.query<Record<string, unknown>>(
      "SELECT * FROM news_articles"
    );
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({
      slug: SLUG,
      status: "published",
      title: "The Optimist Index closes 2026 at V3",
    });
    expect(rows[0].body).toBe(BODY);
    expect(createHash("sha256").update(String(rows[0].body)).digest("hex")).toBe(
      BODY_HASH
    );
    expect(new Date(rows[0].published_at as string).toISOString()).toBe(
      "2026-12-30T04:00:00.000Z"
    );
  } finally {
    await db.close();
  }
});

it("refuses to insert the V3 post twice", async () => {
  const db = await createDb();
  try {
    await db.exec(executableSql());
    await expect(db.exec(executableSql())).rejects.toThrow(
      /already exists: optimist-index-v3/
    );
    await db.exec("ROLLBACK").catch(() => {});
    const { rows } = await db.query<{ slug: string }>(
      "SELECT slug FROM news_articles"
    );
    expect(rows).toHaveLength(1);
  } finally {
    await db.close();
  }
});

it("maps the post to a committed cover image", () => {
  const news = readFileSync(resolve("src/lib/news.ts"), "utf8");
  expect(news).toContain(`"${SLUG}": {`);
  expect(news).toContain("/news/optimist-index-v3-cover.webp");
  expect(existsSync(resolve("public/news/optimist-index-v3-cover.webp"))).toBe(
    true
  );
  expect(sql).toContain(BODY_HASH);
  expect(sql).not.toContain("optimist-index-v2");
});

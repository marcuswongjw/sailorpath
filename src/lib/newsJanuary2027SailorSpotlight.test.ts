import { createHash } from "node:crypto";
import { readFileSync, existsSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { pgcrypto } from "@electric-sql/pglite/contrib/pgcrypto";
import { expect, it } from "vitest";
import { parseNewsBody } from "@/lib/newsBody";

const sql = readFileSync(
  resolve("scripts/content/publish-sailor-spotlight-adison-ein-2027-01-01.sql"),
  "utf8"
);
const ANNOUNCEMENT_BODY =
  "SailorPath now carries results from Optimist and ILCA regattas across Asia and beyond, from Children's Day regattas to the SEA Games and the ILCA Asian & Open Championships. We are starting a new series, Sailor Spotlight, that uses them to tell a sailor's season.\n## How it works\nEach spotlight takes one sailor.";
async function createPublishedAnnouncement() {
  const db = new PGlite({ extensions: { pgcrypto } });
  await db.exec(`CREATE EXTENSION IF NOT EXISTS pgcrypto;
    CREATE TABLE news_articles (
      id serial PRIMARY KEY, slug text UNIQUE NOT NULL, kind text, title text NOT NULL,
      summary text NOT NULL, body text NOT NULL, author_display_name text NOT NULL,
      source_url text, source_label text, related_class text, related_region text,
      related_sailor_id text, tags jsonb, status text NOT NULL, published_at timestamptz,
      updated_at timestamptz, reviewed_at timestamptz
    );`);
  await db.query(
    `INSERT INTO news_articles (slug, kind, title, summary, body, author_display_name, status, published_at, updated_at)
     VALUES ('sailor-spotlight-series', 'class_announcement', 'T', 'S', $1, 'SailorPath', 'published', '2027-01-01T12:00:00+08:00', now())`,
    [ANNOUNCEMENT_BODY]
  );
  return db;
}
function pinnedSql(seriesHash: string) {
  const bodies = [...sql.matchAll(/\$body\$([\s\S]*?)\$body\$/g)].map((m) => m[1]);
  const sha = (b: string) => createHash("sha256").update(b, "utf8").digest("hex");
  const hashes = [seriesHash, sha(bodies[0]), sha(bodies[1])];
  let i = 0;
  return sql
    .replace(/'[0-9a-f]{64}'/g, () => `'${hashes[i++]}'`)
    .replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;");
}

it("publishes the Adison spotlight and reformats the announcement body", async () => {
  const db = await createPublishedAnnouncement();
  try {
    const { rows } = await db.query<{ h: string }>(
      "SELECT encode(sha256(convert_to(body,'UTF8')),'hex') h FROM news_articles"
    );
    await db.exec(pinnedSql(rows[0].h));
    const { rows: all } = await db.query<{ slug: string; status: string; published_at: string; body: string }>(
      "SELECT slug, status, published_at, body FROM news_articles ORDER BY published_at"
    );
    expect(all.map((r) => r.slug)).toEqual(["sailor-spotlight-series", "sailor-spotlight-adison-ein"]);
    expect(all.every((r) => r.status === "published")).toBe(true);
    expect(new Date(all[1].published_at).toISOString()).toBe("2027-01-01T07:00:00.000Z");
    for (const row of all) {
      const blocks = parseNewsBody(row.body);
      expect(blocks[0].type).toBe("paragraph");
      expect(blocks.some((b) => b.type === "heading")).toBe(true);
      expect(blocks.at(-1)?.type).toBe("paragraph");
    }
  } finally {
    await db.close();
  }
});

it("maps both Sailor Spotlight posts to committed cover images", () => {
  const news = readFileSync(resolve("src/lib/news.ts"), "utf8");
  for (const [slug, file] of [
    ["sailor-spotlight-series", "public/news/sailor-spotlight-series-cover.webp"],
    ["sailor-spotlight-adison-ein", "public/news/sailor-spotlight-adison-ein-cover.webp"],
  ]) {
    expect(news).toContain(`"${slug}": {`);
    expect(news).toContain(`/news/${file.split("/").pop()}`);
    expect(existsSync(resolve(file))).toBe(true);
  }
});

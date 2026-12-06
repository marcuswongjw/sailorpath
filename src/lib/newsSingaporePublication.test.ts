import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { expect, it } from "vitest";

const sql = readFileSync(resolve("scripts/content/publish-singapore-recaps-2026-12-06.sql"), "utf8");
const payload = JSON.parse(readFileSync(resolve("scripts/content/singapore-recaps-approved-2026-12-06.json"), "utf8"));
const localSql = sql.replace(/SELECT pg_advisory_xact_lock\([^;]+;/, "SELECT 1;");

type Article = { id: string; slug: string; title: string; summary: string; body: string; source_url: string; source_label: string; expected_updated_at: string; published_at: string; body_sha256: string };
const articles: Article[] = payload.articles;
async function seed() {
  const db = new PGlite();
  await db.exec(`CREATE TABLE news_articles (
    id uuid PRIMARY KEY, slug text UNIQUE, title text, summary text, body text,
    source_url text, source_label text, status text, published_at timestamptz,
    updated_at timestamptz, reviewed_at timestamptz, author_display_name text,
    tags jsonb, kind text
  );`);
  for (const a of articles) {
    await db.query(`INSERT INTO news_articles (id,slug,title,summary,body,source_url,source_label,status,published_at,updated_at,author_display_name,tags,kind)
      VALUES ($1,$2,$3,$4,$5,$6,$7,'draft',NULL,$8,'SailorPath','["preserved-tag"]','result_report')`,
    [a.id,a.slug,a.title,a.summary,a.body,a.source_url,a.source_label,a.expected_updated_at]);
  }
  await db.exec(`INSERT INTO news_articles (id,slug,title,status,updated_at) VALUES ('00000000-0000-0000-0000-000000000001','held-index-announcement','Held Index','draft','2026-12-01');`);
  return db;
}

it("publishes only the three approved drafts while retaining exact copy and independent actual timestamps", async () => {
  const db = await seed();
  try {
    await db.exec(localSql);
    const { rows } = await db.query<Record<string, unknown>>("SELECT id,slug,title,summary,body,source_url,source_label,status,published_at,updated_at,reviewed_at,author_display_name,tags,kind FROM news_articles LIMIT 4");
    expect(rows).toHaveLength(4);
    for (const a of articles) {
      const row = rows.find(r => r.slug === a.slug)!;
      expect(row).toMatchObject({ id:a.id, status:"published", title:a.title, summary:a.summary, body:a.body, source_url:a.source_url, source_label:a.source_label, author_display_name:"SailorPath", tags:["preserved-tag"], kind:"result_report" });
      expect(new Date(row.published_at as string).toISOString()).toBe(new Date(a.published_at).toISOString());
      expect(new Date(row.updated_at as string).getTime()).toBeGreaterThan(new Date(a.published_at).getTime());
      expect(row.reviewed_at).toEqual(row.updated_at);
      expect(a.body).not.toMatch(/!\[|\[\d+\]|EDITORIAL|ARTICLE BODY|\*\*/);
      expect(a.body.toLowerCase()).toContain("final");
    }
    expect(rows.find(r => r.slug === "held-index-announcement")).toMatchObject({status:"draft",published_at:null,reviewed_at:null,title:"Held Index"});
    await expect(db.exec(localSql)).rejects.toThrow("no longer unpublished");
    await db.exec("ROLLBACK;");
    expect(sql).not.toMatch(/(?:UPDATE|INSERT INTO|DELETE FROM) public\.(?:regattas|results|sailors|profiles)/i);
  } finally { await db.close(); }
});

it.each(["body", "updated_at", "source_label"])("aborts all three publications when an approved draft’s %s changes", async field => {
  const db = await seed();
  try {
    const value = field === "updated_at" ? "2026-12-06T07:00:00Z" : "Concurrent editor change";
    await db.query(`UPDATE news_articles SET ${field}=$1 WHERE id=$2`, [value, articles[1].id]);
    await expect(db.exec(localSql)).rejects.toThrow("Approved draft changed");
    await db.exec("ROLLBACK;");
    const {rows} = await db.query<{status:string;published_at:string|null}>("SELECT status,published_at FROM news_articles LIMIT 4");
    expect(rows).toHaveLength(4);
    expect(rows.every(r => r.status === "draft" && r.published_at === null)).toBe(true);
  } finally { await db.close(); }
});

import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { beforeEach, expect, it, vi } from "vitest";

const rows = vi.hoisted(() => ({ published: [] as Record<string, unknown>[] }));
vi.mock("next/cache", () => ({ unstable_cache: (fn: unknown) => fn }));
vi.mock("@/db", () => ({ db: { select: () => ({ from: () => ({ where: () => ({ orderBy: async () => rows.published }) }) }) } }));
import { formatNewsDate, listPublishedNews } from "./news";
beforeEach(() => { rows.published = []; });

it("gives every published release update a relevant local image, description and credit", async () => {
  const articles = await listPublishedNews();
  expect(articles).toHaveLength(10);
  for (const article of articles) {
    expect(article.imageUrl).toMatch(/^\/news\//);
    expect(article.imageAlt?.length).toBeGreaterThan(20);
    expect(article.imageCaption).toBeTruthy();
    expect(article.imageCredit).toBeTruthy();
    const path = resolve("public", article.imageUrl!.slice(1));
    expect(existsSync(path)).toBe(true);
    if (path.endsWith(".svg")) expect(readFileSync(path, "utf8")).not.toMatch(/<script|<foreignObject|href=/i);
  }
});

it("attaches the same media when an article comes from the published database", async () => {
  rows.published = [{ slug: "a-clearer-public-sailing-record", title: "Saved title", summary: "Saved summary", body: "Saved copy", kind: "product_update", authorDisplayName: "SailorPath", publishedAt: new Date("2026-10-15T00:00:00+08:00"), updatedAt: new Date("2026-11-03T00:00:00+08:00"), tags: [] }];
  const articles = await listPublishedNews();
  const article = articles.find((item) => item.slug === "a-clearer-public-sailing-record");
  expect(article).toMatchObject({ title: "Saved title", summary: "Saved summary", body: "Saved copy", imageUrl: "/news/ui-public-records-desktop.jpg" });
  expect(articles.filter((item) => item.slug === article!.slug)).toHaveLength(1);
});

it("attaches the approved logbook cover without a visible caption or credit", async () => {
  rows.published = [{ slug: "your-next-sail-starts-with-the-last-one", title: "Your next sail starts with the last one", summary: "Private sailing logbook", body: "Introduced on 3 December 2026.", kind: "product_update", authorDisplayName: "SailorPath", publishedAt: new Date("2026-12-04T15:26:47+08:00"), updatedAt: new Date("2026-12-04T15:26:47+08:00"), tags: ["logbook"] }];
  const articles = await listPublishedNews();
  const article = articles.find((item) => item.slug === "your-next-sail-starts-with-the-last-one");
  expect(article).toMatchObject({ imageUrl: "/news/log-a-sail-cover.webp", imageCaption: "", imageCredit: "", imageCreditUrl: null });
  expect(article?.imageAlt).toContain("illustrated notebook");
  expect(existsSync(resolve("public", article!.imageUrl!.slice(1)))).toBe(true);
});

it("attaches the approved sharing cover and preserves the requested archive date", async () => {
  rows.published = [{ slug: "a-better-way-to-share-a-sailing-result", title: "A better way to share a sailing result", summary: "Share a public fleet scorecard", body: "Copy the scorecard’s address from your browser.", kind: "product_update", authorDisplayName: "SailorPath", publishedAt: new Date("2026-11-18T00:00:00+08:00"), updatedAt: new Date("2026-12-04T08:15:00Z"), tags: ["sharing"] }];
  const article = (await listPublishedNews()).find((item) => item.slug === "a-better-way-to-share-a-sailing-result");
  expect(article).toMatchObject({ imageUrl: "/news/share-scorecard-cover.webp", imageCaption: "", imageCredit: "", imageCreditUrl: null, publishedAt: "2026-11-17T16:00:00.000Z", updatedAt: "2026-12-04T08:15:00.000Z" });
  expect(article?.imageAlt).toContain("orange link symbol");
  expect(formatNewsDate(article!.publishedAt)).toBe("18 November 2026");
  expect(existsSync(resolve("public", article!.imageUrl!.slice(1)))).toBe(true);
});

it.each([
  ["all-japan-optimist-2026-hayama-championship-scorecard", "/news/hayama-optimist-2026-cover.webp", "2026-11-23", "23 November 2026"],
  ["queensland-optimist-2026-three-fleets-from-bowen", "/news/queensland-optimist-2026-cover.webp", "2026-11-29", "29 November 2026"],
  ["sail-melbourne-2026-explore-class-scorecards", "/news/sail-melbourne-2026-cover.webp", "2026-12-01", "1 December 2026"],
])("attaches the approved event cover and archive date for %s", async (slug, imageUrl, date, label) => {
  rows.published = [{ slug, title: "Approved event title", summary: "Event scorecard guide", body: "Approved event copy", kind: "result_report", authorDisplayName: "SailorPath", publishedAt: new Date(`${date}T00:00:00+08:00`), updatedAt: new Date("2026-12-05T02:30:00Z"), tags: ["scorecards"] }];
  const article = (await listPublishedNews()).find((item) => item.slug === slug)!;
  expect(article).toMatchObject({ imageUrl, imageCaption: "", imageCredit: "", imageCreditUrl: null, updatedAt: "2026-12-05T02:30:00.000Z" });
  expect(article.imageAlt).toContain("conceptual illustration");
  expect(article.imageAlt).toContain("not event photography");
  expect(formatNewsDate(article.publishedAt)).toBe(label);
  expect(existsSync(resolve("public", imageUrl.slice(1)))).toBe(true);
});

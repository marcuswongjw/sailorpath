import { existsSync, readFileSync } from "node:fs";
import { resolve } from "node:path";
import { renderToStaticMarkup } from "react-dom/server";
import { expect, it, vi } from "vitest";
const rows = vi.hoisted(() => ({ published: [] as Record<string,unknown>[] }));
vi.mock("next/cache", () => ({ unstable_cache: (fn: unknown) => fn }));
vi.mock("@/db", () => ({ db: { select: () => ({ from: () => ({ where: () => ({ orderBy: async () => rows.published, limit: async () => rows.published }) }) }) } }));
import { listPublishedNews } from "@/lib/news";
import NewsArticlePage, { generateMetadata } from "./page";
const payload = JSON.parse(readFileSync(resolve("scripts/content/singapore-recaps-approved-2026-12-06.json"), "utf8"));

type Approved = {slug:string;title:string;summary:string;body:string;published_at:string;source_url:string;source_label:string;image_url:string;image_album_url:string};
it.each(payload.articles as Approved[])("renders the approved uncropped event photo and source for $slug", async a => {
  rows.published = [{slug:a.slug,title:a.title,summary:a.summary,body:a.body,kind:"result_report",authorDisplayName:"SailorPath",publishedAt:new Date(a.published_at),updatedAt:new Date("2026-12-06T07:00:00Z"),tags:[],sourceUrl:a.source_url,sourceLabel:a.source_label}];
  const published = (await listPublishedNews()).find(r => r.slug === a.slug)!;
  expect(published).toMatchObject({imageUrl:a.image_url,imageUncropped:true,imageCreditUrl:a.image_album_url});
  expect(published.imageAlt!.length).toBeGreaterThan(40);
  expect(published.imageCaption).toBeTruthy();
  expect(published.imageCredit).toContain("photographer not stated");
  expect(existsSync(resolve("public",a.image_url.slice(1)))).toBe(true);
  const params = Promise.resolve({slug:a.slug});
  const html = renderToStaticMarkup(await NewsArticlePage({params}));
  expect(html).toContain(a.image_url);
  expect(html).toContain('class="w-full h-auto"');
  expect(html).toContain(`<a href="${a.image_album_url}"`);
  expect(html).toContain("Source: Singapore Sailing Federation event album; photographer not stated.");
  expect(html).toContain(`href="${a.source_url}"`);
  expect(html).toContain(a.source_label);
  expect(html).toContain("Last updated 6 December 2026");
  expect(html).not.toContain("Private editorial");
  expect(html).not.toContain("Reuse permission");
  expect(await generateMetadata({params})).toMatchObject({alternates:{canonical:`/news/${a.slug}`},openGraph:{images:[{url:a.image_url,alt:published.imageAlt}],publishedTime:new Date(a.published_at).toISOString(),modifiedTime:"2026-12-06T07:00:00.000Z"}});
  if (a.slug.startsWith("cincapura")) {
    expect(published.imageAlt).toContain("Optimist");
    expect(published.imageUrl).not.toContain("on-water");
    expect(published.imageCaption).not.toContain("ILCA");
  }
});

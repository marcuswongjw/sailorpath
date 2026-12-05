import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({ getArticle: vi.fn() }));

vi.mock("@/lib/news", () => ({
  formatNewsDate: (iso: string) => new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "long", year: "numeric", timeZone: "Asia/Singapore" }).format(new Date(iso)),
  getPublishedNewsArticle: mocks.getArticle,
}));
vi.mock("next/navigation", () => ({
  notFound: () => {
    throw new Error("NOT_FOUND");
  },
}));

import NewsArticlePage, { generateMetadata } from "./page";

const article = {
  slug: "x-15-pilot-opens-ahead-of-worlds",
  title: "X-15 pilot opens ahead of Worlds",
  summary: "A source-led class update.",
  body: "The pilot is live.\n\nNo numbered ranking is published.",
  kind: "class_announcement" as const,
  authorDisplayName: "SailorPath",
  publishedAt: "2026-10-15T00:00:00.000+08:00",
  updatedAt: "2026-10-15T00:00:00.000+08:00",
  relatedClass: "X-15",
  relatedRegion: "International",
  sourceUrl: "https://example.com/source",
  sourceLabel: "Organiser source",
  tags: ["x-15"],
};

describe("published news article route", () => {
  beforeEach(() => vi.clearAllMocks());

  it("renders a published article and its source link", async () => {
    mocks.getArticle.mockResolvedValue(article);
    const element = await NewsArticlePage({
      params: Promise.resolve({ slug: article.slug }),
    });
    const html = renderToStaticMarkup(element);

    expect(html).toContain(article.title);
    expect(html).toContain("No numbered ranking is published.");
    expect(html).toContain("Organiser source");
    expect(html).toContain("https://example.com/source");
    expect(html).toContain('href="/classes/x15"');
  });

  it("renders the logbook cover and CTA without the removed caption", async () => {
    const logbook = { ...article, slug: "your-next-sail-starts-with-the-last-one", title: "Your next sail starts with the last one", relatedClass: null, kind: "product_update", publishedAt: "2026-12-04T07:30:00.000Z", updatedAt: "2026-12-04T07:30:00.000Z", imageUrl: "/news/log-a-sail-cover.webp", imageAlt: "Illustrated sailing logbook", imageCaption: "", imageCredit: "", sourceUrl: "https://sailorpath.com/logbook", sourceLabel: "Open your private logbook" };
    mocks.getArticle.mockResolvedValue(logbook);
    const params = Promise.resolve({ slug: logbook.slug });
    const html = renderToStaticMarkup(await NewsArticlePage({ params }));
    expect(html).toContain(logbook.imageUrl);
    expect(html).toContain('href="https://sailorpath.com/logbook"');
    expect(html).not.toContain("<figcaption");
    expect(html).not.toContain("AI-assisted artwork");
    expect(await generateMetadata({ params })).toMatchObject({ openGraph: { publishedTime: logbook.publishedAt, images: [{ url: logbook.imageUrl, alt: logbook.imageAlt }] } });
  });

  it("renders the approved sharing post dated 18 November with a caption-free cover", async () => {
    const sharing = { ...article, slug: "a-better-way-to-share-a-sailing-result", title: "A better way to share a sailing result", relatedClass: null, kind: "product_update", body: "Copy the scorecard’s address from your browser.", publishedAt: "2026-11-17T16:00:00.000Z", updatedAt: "2026-12-04T08:15:00.000Z", imageUrl: "/news/share-scorecard-cover.webp", imageAlt: "Illustrated public scorecard and phone joined by an orange link symbol", imageCaption: "", imageCredit: "", sourceUrl: "https://sailorpath.com/results", sourceLabel: "Browse published scorecards" };
    mocks.getArticle.mockResolvedValue(sharing);
    const params = Promise.resolve({ slug: sharing.slug });
    const html = renderToStaticMarkup(await NewsArticlePage({ params }));
    expect(html).toContain(sharing.imageUrl);
    expect(html).toMatch(/<time datetime="2026-11-17T16:00:00\.000Z">18 November 2026<\/time>/i);
    expect(html).toContain("Last updated 4 December 2026");
    expect(html).toContain('href="https://sailorpath.com/results"');
    expect(html).not.toContain("<figcaption");
    expect(await generateMetadata({ params })).toMatchObject({ openGraph: { publishedTime: sharing.publishedAt, modifiedTime: sharing.updatedAt, images: [{ url: sharing.imageUrl, alt: sharing.imageAlt }] } });
  });

  it.each([
    ["all-japan-optimist-2026-hayama-championship-scorecard", "All Japan Optimist 2026: the Hayama championship scorecard", "2026-11-22T16:00:00.000Z", "23 November 2026", "/news/hayama-optimist-2026-cover.webp", "https://sailorpath.com/regattas/58th-all-japan-optimist-sailing-championship-2026/results/optimist", "Open the Hayama Optimist scorecard"],
    ["queensland-optimist-2026-three-fleets-from-bowen", "Queensland Optimist 2026: three fleets from Bowen", "2026-11-28T16:00:00.000Z", "29 November 2026", "/news/queensland-optimist-2026-cover.webp", "https://sailorpath.com/regattas/qioda-queensland-optimist-state-championships-2026", "Explore the Queensland event and choose a fleet"],
    ["sail-melbourne-2026-explore-class-scorecards", "Sail Melbourne 2026: explore the class scorecards", "2026-11-30T16:00:00.000Z", "1 December 2026", "/news/sail-melbourne-2026-cover.webp", "https://sailorpath.com/regattas/sail-melbourne-2026", "Browse Sail Melbourne’s class scorecards"],
  ])("renders the approved archive date, cover and scorecard CTA for %s", async (slug, title, publishedAt, dateLabel, imageUrl, sourceUrl, sourceLabel) => {
    const event = { ...article, slug, title, relatedClass: null, kind: "result_report", body: "Available scorecard views.\n\n### Check the status\n\nFinal status not confirmed.", publishedAt, updatedAt: "2026-12-05T02:30:00.000Z", imageUrl, imageAlt: "Conceptual sailing illustration; not event photography", imageCaption: "", imageCredit: "", sourceUrl, sourceLabel };
    mocks.getArticle.mockResolvedValue(event);
    const params = Promise.resolve({ slug });
    const html = renderToStaticMarkup(await NewsArticlePage({ params }));
    expect(html).toContain(title);
    expect(html).toMatch(new RegExp(`<time datetime="${publishedAt.replaceAll(".", "\\.")}">${dateLabel}</time>`, "i"));
    expect(html).toContain("Last updated 5 December 2026");
    expect(html).toContain(imageUrl);
    expect(html).toContain(`href="${sourceUrl}"`);
    expect(html).toContain(sourceLabel);
    expect(html).toContain("Final status not confirmed.");
    expect(html).not.toContain("<figcaption");
    expect(html).not.toContain("EDITORIAL NOTES");
    expect(await generateMetadata({ params })).toMatchObject({ alternates: { canonical: `/news/${slug}` }, openGraph: { publishedTime: publishedAt, modifiedTime: event.updatedAt, images: [{ url: imageUrl, alt: event.imageAlt }] } });
  });

  it("places the parent demo screenshot beneath the overview heading", async () => {
    mocks.getArticle.mockResolvedValue({ ...article, slug: "parent-workspace-gear-coach-notes", relatedClass: null, body: "Introduction.\n\n## Start with the overview\n\nOverview details." });
    const html = renderToStaticMarkup(await NewsArticlePage({ params: Promise.resolve({ slug: "parent-workspace-gear-coach-notes" }) }));
    const heading = html.indexOf("Start with the overview");
    const screenshot = html.indexOf("/news/ui-parent-workspace-desktop.jpg");
    const text = html.indexOf("Overview details.");
    expect(heading).toBeGreaterThan(-1);
    expect(screenshot).toBeGreaterThan(heading);
    expect(text).toBeGreaterThan(screenshot);
    expect(html).toContain("uses sample data");
  });

  it("returns a real not-found boundary for an unknown or unpublished article", async () => {
    mocks.getArticle.mockResolvedValue(null);

    await expect(
      NewsArticlePage({ params: Promise.resolve({ slug: "not-published" }) })
    ).rejects.toThrow("NOT_FOUND");
  });

  it("creates canonical metadata only for published articles", async () => {
    mocks.getArticle.mockResolvedValue(article);

    await expect(
      generateMetadata({ params: Promise.resolve({ slug: article.slug }) })
    ).resolves.toMatchObject({
      title: `${article.title} | SailorPath`,
      alternates: { canonical: `/news/${article.slug}` },
    });
  });
});

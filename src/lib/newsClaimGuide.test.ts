import { existsSync } from "node:fs";
import { resolve } from "node:path";
import { renderToStaticMarkup } from "react-dom/server";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { CLAIM_GUIDE_ARTICLE, CLAIM_GUIDE_FAQS, CLAIM_GUIDE_SLUG } from "./claimGuide";

const state = vi.hoisted(() => ({ rows: [] as Record<string, unknown>[], fail: false }));
vi.mock("next/cache", () => ({ unstable_cache: (fn: unknown) => fn }));
vi.mock("@/db", () => ({
  db: {
    select: () => ({
      from: () => ({
        where: () => ({
          orderBy: async () => { if (state.fail) throw new Error("fixture database unavailable"); return state.rows; },
          limit: async () => { if (state.fail) throw new Error("fixture database unavailable"); return state.rows; },
        }),
      }),
    }),
  },
}));
vi.mock("next/navigation", () => ({ notFound: () => { throw new Error("NOT_FOUND"); } }));

import { formatNewsDate, getPublishedNewsArticle, listPublishedNews } from "./news";
import { parseNewsBody } from "./newsBody";
import NewsArticlePage, { generateMetadata } from "../app/news/[slug]/page";

beforeEach(() => { state.rows = []; state.fail = false; });
afterEach(() => vi.restoreAllMocks());

describe("approved claim-guide publication", () => {
  it("features the guide in the successful public catalog without needing a new database write", async () => {
    const list = await listPublishedNews();
    expect(list[0].slug).toBe(CLAIM_GUIDE_SLUG);
    expect(list.filter((row) => row.slug === CLAIM_GUIDE_SLUG)).toHaveLength(1);
    expect(await getPublishedNewsArticle(CLAIM_GUIDE_SLUG)).toEqual(CLAIM_GUIDE_ARTICLE);
    expect(formatNewsDate(CLAIM_GUIDE_ARTICLE.publishedAt)).toBe("18 December 2026");
  });

  it("keeps the approved guide available during an unavailable database read", async () => {
    state.fail = true;
    const warn = vi.spyOn(console, "warn").mockImplementation(() => {});
    expect((await listPublishedNews())[0].slug).toBe(CLAIM_GUIDE_SLUG);
    expect(await getPublishedNewsArticle(CLAIM_GUIDE_SLUG)).toEqual(CLAIM_GUIDE_ARTICLE);
    expect(warn).toHaveBeenCalledTimes(2);
  });

  it("preserves published database precedence and deduplicates the guide by slug", async () => {
    state.rows = [{ ...CLAIM_GUIDE_ARTICLE, title: "Reviewed database title", publishedAt: new Date(CLAIM_GUIDE_ARTICLE.publishedAt), updatedAt: new Date(CLAIM_GUIDE_ARTICLE.updatedAt) }];
    const matches = (await listPublishedNews()).filter((row) => row.slug === CLAIM_GUIDE_SLUG);
    expect(matches).toHaveLength(1);
    expect(matches[0].title).toBe("Reviewed database title");
    expect((await getPublishedNewsArticle(CLAIM_GUIDE_SLUG))?.title).toBe("Reviewed database title");
  });

  it("keeps unknown and unsafe article paths behind the existing not-found boundary", async () => {
    expect(await getPublishedNewsArticle("not-a-published-guide")).toBeNull();
    expect(await getPublishedNewsArticle("../claim-profile")).toBeNull();
    await expect(NewsArticlePage({ params: Promise.resolve({ slug: "not-a-published-guide" }) })).rejects.toThrow("NOT_FOUND");
  });

  it("renders the approved guide, working claim/support links, cover and publication metadata", async () => {
    const params = Promise.resolve({ slug: CLAIM_GUIDE_SLUG });
    const html = renderToStaticMarkup(await NewsArticlePage({ params }));
    expect(html).toContain("How to claim your SailorPath profile");
    expect(html).toContain("18 December 2026");
    expect(html).toContain('href="https://sailorpath.com/claim-profile?ref=site_claim_guide_202612"');
    expect(html).toContain('href="/support"');
    expect(html).toContain("Find and claim a profile");
    expect(html).toContain("Sign in before submitting a profile claim.");
    expect(existsSync(resolve("public", CLAIM_GUIDE_ARTICLE.imageUrl.slice(1)))).toBe(true);
    expect(await generateMetadata({ params })).toMatchObject({
      alternates: { canonical: `/news/${CLAIM_GUIDE_SLUG}` },
      openGraph: { publishedTime: CLAIM_GUIDE_ARTICLE.publishedAt, images: [{ url: CLAIM_GUIDE_ARTICLE.imageUrl, alt: CLAIM_GUIDE_ARTICLE.imageAlt }] },
    });
  });

  it("uses supported body blocks and preserves required review and account-owned logbook boundaries", () => {
    const body = CLAIM_GUIDE_ARTICLE.body;
    expect(parseNewsBody(body).filter((block) => block.type === "heading")).toHaveLength(4);
    expect(body).not.toMatch(/\[[^\]]+\]\(|\*\*/);
    expect(body).toContain("Claim requests are reviewed before management access is granted.");
    expect(body).toContain("Do not include passwords, identity documents or private diary details.");
    expect(body).toContain("does not give access to another account’s journal");
    expect(CLAIM_GUIDE_FAQS).toHaveLength(4);
    expect(CLAIM_GUIDE_FAQS[3].answer).toContain("Management access follows approval.");
  });
});

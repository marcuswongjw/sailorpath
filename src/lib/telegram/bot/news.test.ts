import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const runAfter = vi.fn(async (task: () => unknown) => {
  await task();
});
vi.mock("next/server", () => ({ after: (task: () => unknown) => runAfter(task) }));
vi.mock("@/lib/news", () => ({ newsArticleCoverImageUrl: () => "/news/cover.webp" }));

import {
  absoluteHttpsImage,
  announceNewsArticleToTelegram,
  buildTelegramNewsPost,
  newsArticleUrl,
  publishNewsArticleToTelegram,
  telegramNewsAutopostEnabled,
  telegramNewsManualSendEnabled,
} from "./news";

const BOT_ENV = {
  TELEGRAM_BOT_TOKEN: "123:abc",
  TELEGRAM_BOT_USERNAME: "sailorpathbot",
  TELEGRAM_WEBHOOK_SECRET: "secret",
};

function telegramResponse(ok: boolean, description?: string) {
  return new Response(JSON.stringify(ok ? { ok: true } : { ok: false, description }), {
    status: ok ? 200 : 400,
  });
}

const article = {
  slug: "optimist-index-v3",
  title: "Optimist Index v3 <new>",
  summary: "A clearer ranking for Optimist sailors & coaches. ".repeat(80),
};

describe("telegramNewsAutopostEnabled", () => {
  it("needs a chat id", () => {
    expect(telegramNewsAutopostEnabled({})).toBe(false);
    expect(telegramNewsAutopostEnabled({ TELEGRAM_NEWS_CHAT_ID: "  " })).toBe(false);
  });
  it("is on when the chat id is set", () => {
    expect(telegramNewsAutopostEnabled({ TELEGRAM_NEWS_CHAT_ID: "@sailorpath" })).toBe(true);
  });
  it("never posts from preview or development builds", () => {
    expect(
      telegramNewsAutopostEnabled({ TELEGRAM_NEWS_CHAT_ID: "@sailorpath", VERCEL_ENV: "preview" })
    ).toBe(false);
    expect(
      telegramNewsAutopostEnabled({ TELEGRAM_NEWS_CHAT_ID: "@sailorpath", VERCEL_ENV: "production" })
    ).toBe(true);
  });
  it("can be paused with TELEGRAM_NEWS_AUTOPOST=0", () => {
    expect(
      telegramNewsAutopostEnabled({ TELEGRAM_NEWS_CHAT_ID: "@sailorpath", TELEGRAM_NEWS_AUTOPOST: "0" })
    ).toBe(false);
  });
  it("keeps manual send available when autopost is paused", () => {
    const env = { TELEGRAM_NEWS_CHAT_ID: "@sailorpath", TELEGRAM_NEWS_AUTOPOST: "0" };
    expect(telegramNewsAutopostEnabled(env)).toBe(false);
    expect(telegramNewsManualSendEnabled(env)).toBe(true);
    expect(telegramNewsManualSendEnabled({})).toBe(false);
  });
});

describe("post building", () => {
  it("builds the public article link", () => {
    expect(newsArticleUrl("a/b")).toBe("https://sailorpath.com/news/a%2Fb");
  });
  it("accepts relative covers as absolute https urls and rejects non-https", () => {
    expect(absoluteHttpsImage("/news/x.webp")).toBe("https://sailorpath.com/news/x.webp");
    expect(absoluteHttpsImage("http://sailorpath.com/x.jpg")).toBeNull();
    expect(absoluteHttpsImage(null)).toBeNull();
  });
  it("escapes html and caps the caption at 1024 characters", () => {
    const post = buildTelegramNewsPost(article, { limit: 1024 });
    expect(post.html.length).toBeLessThanOrEqual(1024);
    expect(post.html).toContain("&lt;new&gt;");
    expect(post.html.startsWith("<b>Optimist Index v3 &lt;new&gt;</b>")).toBe(true);
    expect(post.html).toContain("&amp;");
    expect(post.html.endsWith("…")).toBe(true);
    expect(post.buttonUrl).toBe("https://sailorpath.com/news/optimist-index-v3");
  });
});

describe("publishNewsArticleToTelegram", () => {
  it("skips when no channel is configured", async () => {
    const fetchImpl = vi.fn();
    await expect(
      publishNewsArticleToTelegram(article, { env: BOT_ENV, fetchImpl })
    ).resolves.toBe("skipped_disabled");
    expect(fetchImpl).not.toHaveBeenCalled();
  });
  it("skips when the bot is not configured", async () => {
    const fetchImpl = vi.fn();
    await expect(
      publishNewsArticleToTelegram(article, {
        env: { TELEGRAM_NEWS_CHAT_ID: "@sailorpath" },
        fetchImpl,
      })
    ).resolves.toBe("skipped_bot");
    expect(fetchImpl).not.toHaveBeenCalled();
  });
  it("posts a photo with caption and button to the channel", async () => {
    const fetchImpl = vi.fn(async () => telegramResponse(true));
    const result = await publishNewsArticleToTelegram(
      { ...article, imageUrl: "/news/cover.webp" },
      { env: { ...BOT_ENV, TELEGRAM_NEWS_CHAT_ID: "@sailorpath" }, fetchImpl }
    );
    expect(result).toBe("sent");
    expect(fetchImpl).toHaveBeenCalledTimes(1);
    const [url, init] = fetchImpl.mock.calls[0] as unknown as [string, RequestInit];
    expect(url).toBe("https://api.telegram.org/bot123:abc/sendPhoto");
    const body = JSON.parse(String(init.body));
    expect(body.chat_id).toBe("@sailorpath");
    expect(body.photo).toBe("https://sailorpath.com/news/cover.webp");
    expect(body.caption.length).toBeLessThanOrEqual(1024);
    expect(body.reply_markup.inline_keyboard[0][0]).toEqual({
      text: "Read the full story",
      url: "https://sailorpath.com/news/optimist-index-v3",
    });
  });
  it("falls back to a text message when the photo fails", async () => {
    const fetchImpl = vi
      .fn()
      .mockResolvedValueOnce(telegramResponse(false, "PHOTO_INVALID_DIMENSIONS"))
      .mockResolvedValueOnce(telegramResponse(true));
    const result = await publishNewsArticleToTelegram(
      { ...article, imageUrl: "https://cdn.example/cover.webp" },
      { env: { ...BOT_ENV, TELEGRAM_NEWS_CHAT_ID: "-100123" }, fetchImpl }
    );
    expect(result).toBe("sent_text");
    const [url, init] = fetchImpl.mock.calls[1] as unknown as [string, RequestInit];
    expect(url).toBe("https://api.telegram.org/bot123:abc/sendMessage");
    expect(JSON.parse(String(init.body)).chat_id).toBe("-100123");
  });
  it("manual send ignores the autopost pause but not missing config", async () => {
    const fetchImpl = vi.fn(async () => telegramResponse(true));
    const paused = {
      ...BOT_ENV,
      TELEGRAM_NEWS_CHAT_ID: "@sailorpath",
      TELEGRAM_NEWS_AUTOPOST: "0",
      VERCEL_ENV: "production",
    };
    await expect(
      publishNewsArticleToTelegram(article, { env: paused, fetchImpl })
    ).resolves.toBe("skipped_disabled");
    await expect(
      publishNewsArticleToTelegram(article, { env: paused, fetchImpl, manual: true })
    ).resolves.toBe("sent_text");
    await expect(
      publishNewsArticleToTelegram(article, {
        env: { ...paused, VERCEL_ENV: "preview" },
        fetchImpl,
        manual: true,
      })
    ).resolves.toBe("skipped_disabled");
  });
  it("reports failure without throwing", async () => {
    const fetchImpl = vi.fn(async () => telegramResponse(false, "chat not found"));
    await expect(
      publishNewsArticleToTelegram(article, {
        env: { ...BOT_ENV, TELEGRAM_NEWS_CHAT_ID: "@nope" },
        fetchImpl,
      })
    ).resolves.toBe("failed");
  });
});

describe("announceNewsArticleToTelegram", () => {
  const saved = { ...process.env };
  beforeEach(() => {
    runAfter.mockClear();
    vi.stubGlobal("fetch", vi.fn(async () => telegramResponse(true)));
  });
  afterEach(() => {
    process.env = { ...saved };
    vi.unstubAllGlobals();
  });
  it("schedules nothing when auto-post is off", () => {
    delete process.env.TELEGRAM_NEWS_CHAT_ID;
    announceNewsArticleToTelegram(article);
    expect(runAfter).not.toHaveBeenCalled();
  });
  it("schedules the post with the curated cover image when enabled", async () => {
    Object.assign(process.env, BOT_ENV, { TELEGRAM_NEWS_CHAT_ID: "@sailorpath" });
    delete process.env.VERCEL_ENV;
    announceNewsArticleToTelegram(article);
    expect(runAfter).toHaveBeenCalledTimes(1);
    await vi.waitFor(() => expect(fetch).toHaveBeenCalledTimes(1));
    const body = JSON.parse(String((vi.mocked(fetch).mock.calls[0] as [string, RequestInit])[1].body));
    expect(body.photo).toBe("https://sailorpath.com/news/cover.webp");
  });
});

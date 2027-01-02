import { after } from "next/server";
import { newsArticleCoverImageUrl } from "@/lib/news";
import { toTelegramHtml } from "./message";

/**
 * Auto-posts a newly published news article to the SailorPath Telegram channel.
 *
 * Enabled when `TELEGRAM_NEWS_CHAT_ID` is set (e.g. `@sailorpath` or a numeric
 * `-100…` channel id) and the bot (TELEGRAM_BOT_TOKEN) is an admin of that
 * channel. Vercel preview/development deployments never post. Set
 * `TELEGRAM_NEWS_AUTOPOST=0` to pause without removing the chat id.
 */
export const TELEGRAM_NEWS_CHAT_ENV = "TELEGRAM_NEWS_CHAT_ID";
export const TELEGRAM_NEWS_AUTOPOST_ENV = "TELEGRAM_NEWS_AUTOPOST";
export const SAILORPATH_NEWS_ORIGIN = "https://sailorpath.com";

const CAPTION_MAX = 1024;
const TEXT_MAX = 4096;

export type TelegramNewsArticle = {
  slug: string;
  title: string;
  summary: string;
  imageUrl?: string | null;
};

export type TelegramNewsPost = {
  html: string;
  buttonLabel: string;
  buttonUrl: string;
};

type Env = Record<string, string | undefined>;

export function readTelegramNewsChatId(env: Env = process.env): string | null {
  const value = env[TELEGRAM_NEWS_CHAT_ENV]?.trim();
  return value ? value : null;
}

function isProductionDeployment(env: Env): boolean {
  const vercelEnv = env.VERCEL_ENV?.trim();
  return !vercelEnv || vercelEnv === "production";
}

export function telegramNewsAutopostEnabled(env: Env = process.env): boolean {
  if (!readTelegramNewsChatId(env)) return false;
  const toggle = env[TELEGRAM_NEWS_AUTOPOST_ENV]?.trim().toLowerCase();
  if (toggle === "0" || toggle === "false" || toggle === "off") return false;
  return isProductionDeployment(env);
}

/**
 * Admin "Send to Telegram" button: ignores TELEGRAM_NEWS_AUTOPOST (it pauses
 * automatic posts only) but still needs a chat id and a production deploy.
 */
export function telegramNewsManualSendEnabled(env: Env = process.env): boolean {
  return Boolean(readTelegramNewsChatId(env)) && isProductionDeployment(env);
}

/** Same requirement as `isTelegramBotConfigured`, but reads the given env. */
export function telegramBotToken(env: Env = process.env): string | null {
  const token = env.TELEGRAM_BOT_TOKEN?.trim();
  const username = env.TELEGRAM_BOT_USERNAME?.trim();
  const secret = env.TELEGRAM_WEBHOOK_SECRET?.trim();
  return token && username && secret ? token : null;
}

export function newsArticleUrl(
  slug: string,
  origin: string = SAILORPATH_NEWS_ORIGIN
): string {
  return `${origin.replace(/\/+$/, "")}/news/${encodeURIComponent(slug)}`;
}

/** Only absolute https images can be fetched by Telegram from a URL. */
export function absoluteHttpsImage(
  imageUrl: string | null | undefined,
  origin: string = SAILORPATH_NEWS_ORIGIN
): string | null {
  const raw = imageUrl?.trim();
  if (!raw) return null;
  try {
    const url = new URL(raw, origin);
    if (url.protocol !== "https:") return null;
    return url.toString();
  } catch {
    return null;
  }
}

/** Escape for Telegram HTML, then fit within `max` characters without splitting entities. */
function escapeAndFit(text: string, max: number): string {
  const escaped = toTelegramHtml(text.replace(/\s+/g, " ").trim());
  if (escaped.length <= max) return escaped;
  let cut = escaped.slice(0, Math.max(0, max - 1));
  const lastSpace = cut.lastIndexOf(" ");
  if (lastSpace > max * 0.6) cut = cut.slice(0, lastSpace);
  cut = cut.replace(/&[a-zA-Z#0-9]*;?$/, "");
  return `${cut.trimEnd()}…`;
}

/** `limit` is 1024 for a photo caption, 4096 for a plain message. */
export function buildTelegramNewsPost(
  article: TelegramNewsArticle,
  options: { limit?: number; origin?: string } = {}
): TelegramNewsPost {
  const limit = Math.min(options.limit ?? CAPTION_MAX, TEXT_MAX);
  const title = `<b>${escapeAndFit(article.title, 200)}</b>`;
  const summaryBudget = Math.max(0, limit - title.length - 2);
  const summary = summaryBudget > 40 ? escapeAndFit(article.summary, summaryBudget) : "";
  return {
    html: summary ? `${title}\n\n${summary}` : title,
    buttonLabel: "Read the full story",
    buttonUrl: newsArticleUrl(article.slug, options.origin),
  };
}

type FetchLike = (url: string, init: RequestInit) => Promise<Response>;

async function callTelegram(
  fetchImpl: FetchLike,
  token: string,
  method: "sendPhoto" | "sendMessage",
  payload: Record<string, unknown>
): Promise<{ ok: true } | { ok: false; description: string }> {
  try {
    const response = await fetchImpl(`https://api.telegram.org/bot${token}/${method}`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
      signal: AbortSignal.timeout(10_000),
    });
    const body = (await response.json().catch(() => null)) as {
      ok?: boolean;
      description?: string;
    } | null;
    if (response.ok && body?.ok) return { ok: true };
    return { ok: false, description: body?.description || `HTTP ${response.status}` };
  } catch (error) {
    return { ok: false, description: error instanceof Error ? error.message : "request failed" };
  }
}

export type TelegramNewsResult =
  | "sent"
  | "sent_text"
  | "skipped_disabled"
  | "skipped_bot"
  | "failed";

/**
 * Posts the article to the configured channel: a photo with caption when a
 * cover image is available, otherwise a text message. Never throws.
 */
export async function publishNewsArticleToTelegram(
  article: TelegramNewsArticle,
  options: { env?: Env; fetchImpl?: FetchLike; manual?: boolean } = {}
): Promise<TelegramNewsResult> {
  const env = options.env ?? process.env;
  const enabled = options.manual
    ? telegramNewsManualSendEnabled(env)
    : telegramNewsAutopostEnabled(env);
  if (!enabled) return "skipped_disabled";
  const token = telegramBotToken(env);
  if (!token) return "skipped_bot";
  const fetchImpl = options.fetchImpl ?? fetch;
  const chatId = readTelegramNewsChatId(env)!;
  const button = { inline_keyboard: [[{ text: "Read the full story", url: newsArticleUrl(article.slug) }]] };
  const image = absoluteHttpsImage(article.imageUrl);

  if (image) {
    const caption = buildTelegramNewsPost(article, { limit: CAPTION_MAX });
    const photo = await callTelegram(fetchImpl, token, "sendPhoto", {
      chat_id: chatId,
      photo: image,
      caption: caption.html,
      parse_mode: "HTML",
      reply_markup: button,
    });
    if (photo.ok) return "sent";
    console.error("[telegram] news photo post failed, falling back to text", {
      slug: article.slug,
      description: photo.description,
    });
  }

  const text = buildTelegramNewsPost(article, { limit: TEXT_MAX });
  const message = await callTelegram(fetchImpl, token, "sendMessage", {
    chat_id: chatId,
    text: text.html,
    parse_mode: "HTML",
    link_preview_options: { prefer_large_media: true },
    reply_markup: button,
  });
  if (message.ok) return "sent_text";
  console.error("[telegram] news post failed", {
    slug: article.slug,
    description: message.description,
  });
  return "failed";
}

/**
 * Called from the publish paths (admin server actions and /api/admin/news).
 * Runs after the response is sent so publishing never waits on Telegram.
 */
export function announceNewsArticleToTelegram(article: {
  slug: string;
  title: string;
  summary: string;
}): void {
  if (!telegramNewsAutopostEnabled()) return;
  after(async () => {
    try {
      await publishNewsArticleToTelegram({
        ...article,
        imageUrl: newsArticleCoverImageUrl(article.slug),
      });
    } catch (error) {
      console.error("[telegram] news announcement crashed", {
        slug: article.slug,
        message: error instanceof Error ? error.message : "unknown",
      });
    }
  });
}

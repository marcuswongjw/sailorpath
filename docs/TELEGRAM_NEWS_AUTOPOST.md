# Telegram news auto-post

Every article published from **Admin → News** (create + publish, or draft →
publish) is posted once to the SailorPath Telegram channel. Edits to an
already-published article and archive/draft actions do not post.

## What a post looks like

- **Photo post** when the slug has a curated cover in `ARTICLE_MEDIA_BY_SLUG`
  (`src/lib/news.ts`): cover image, bold title, summary (trimmed to Telegram's
  1,024-character caption limit).
- **Text post** when there is no cover, or the photo upload fails (Telegram
  returns an error such as `PHOTO_INVALID_DIMENSIONS`).
- Inline button **"Read the full story"** linking to
  `https://sailorpath.com/news/<slug>` (always the public domain, even when
  publishing from admin.sailorpath.com).

Publishing never waits for Telegram: the post runs in `after()`, so a Telegram
outage cannot fail or slow down the publish action. Failures are logged as
`[telegram] news post failed`.

## One-time setup

1. In Vercel → sailorpath project → Settings → Environment Variables
   (Production), add:
   - `TELEGRAM_NEWS_CHAT_ID` = the channel username with `@` (e.g.
     `@sailorpathnews`) or its numeric id (`-100…`, from forwarding a channel
     post to `@userinfobot` or checking `getUpdates`).
2. In Telegram, add the bot (`TELEGRAM_BOT_TOKEN`'s bot) to the channel as an
   **administrator** with the *Post messages* permission. A bot cannot post to
   a channel it is not an admin of; the error is `chat not found` or `not
   enough rights to send text messages to the chat`.
3. Redeploy (or "Redeploy" the latest deployment) so the new variable is
   picked up.

## Sending existing articles

Open a published article in Admin → News and press **Send to Telegram**. It
posts the saved version (same photo/text rules) and reports the result at the
top of the page. The button only appears for published articles and works even
when auto-post is paused with `TELEGRAM_NEWS_AUTOPOST=0`. Each press posts
again, so press it once per article.

## Controls

| Variable | Effect |
|---|---|
| `TELEGRAM_NEWS_CHAT_ID` unset | Auto-post off |
| `TELEGRAM_NEWS_AUTOPOST=0` | Pause without removing the chat id |
| Vercel `preview` / `development` | Never posts (only `production`) |
| `TELEGRAM_BOT_TOKEN` / `TELEGRAM_BOT_USERNAME` / `TELEGRAM_WEBHOOK_SECRET` missing | Skipped |

## Scope

This posts to the channel only. The separate opt-in bot subscribers
(`telegram_subscriptions`, used by Admin → Telegram broadcasts) are not
messaged by article publishes.

## Code

- `src/lib/telegram/bot/news.ts`: message building, photo/text sending,
  `announceNewsArticleToTelegram`.
- `src/app/admin/news/actions.ts`: server-action publish paths and
  `sendArticleToTelegram`.
- `src/app/api/admin/news/route.ts`: JSON API publish paths.
- `src/lib/telegram/bot/news.test.ts`: tests.

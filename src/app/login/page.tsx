import { headers } from "next/headers";
import LoginFormWithSuspense, { type LoginClaimCard } from "./LoginForm";
import { resolveLoginContext } from "@/lib/auth/loginContext";
import { isGoogleAuthEnabled } from "@/lib/google/auth";
import { getCachedSailorByHandle } from "@/lib/queries";
import { safeAuthNext } from "@/lib/supabase/cookie-options";
import { isTelegramBotConfigured } from "@/lib/telegram/bot/config";
import { isTelegramLoginConfigured } from "@/lib/telegram/config";

export const dynamic = "force-dynamic";

function text(value: unknown): string | null {
  return typeof value === "string" && value.trim() ? value.trim() : null;
}

function requestOrigin(headerStore: Headers): { origin: string; host: string } {
  const host = (headerStore.get("x-forwarded-host") ?? headerStore.get("host") ?? "")
    .split(",")[0]
    .trim();
  const proto = (headerStore.get("x-forwarded-proto") ?? "https").split(",")[0].trim();
  return { origin: `${proto || "https"}://${host || "sailorpath.com"}`, host };
}

/** Public profile fields only, for the small claim card above the heading. */
async function loadClaimSailor(handle: string): Promise<LoginClaimCard | null> {
  try {
    const sailor = await getCachedSailorByHandle(handle);
    if (!sailor) return null;
    return {
      name: sailor.name,
      nationality: text(sailor.nationality) ?? text(sailor.nationalityFromSail),
      sailNumber: text(sailor.sailNumber),
      club: text(sailor.club),
      claimed: Boolean(sailor.parentId),
    };
  } catch {
    // Auth must keep working when the database is unavailable.
    return null;
  }
}

export default async function LoginPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string | string[] }>;
}) {
  const params = await searchParams;
  const rawNext = Array.isArray(params.next) ? params.next[0] : params.next;
  const { origin, host } = requestOrigin(await headers());
  const next = safeAuthNext(rawNext, "/account", host);
  const context = resolveLoginContext(next, origin);
  const sailor = context.kind === "claim" ? await loadClaimSailor(context.handle) : null;

  return (
    <LoginFormWithSuspense
      context={context}
      sailor={sailor}
      googleEnabled={isGoogleAuthEnabled()}
      telegramEnabled={isTelegramLoginConfigured()}
      telegramBotEnabled={isTelegramBotConfigured()}
    />
  );
}

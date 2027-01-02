"use client";

import { Suspense, useState, useSyncExternalStore } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { TelegramMark } from "@/components/TelegramMark";
import { GoogleMark } from "@/components/GoogleMark";
import { claimCardMeta, loginContextCopy, type LoginContext } from "@/lib/auth/loginContext";
import { initials } from "@/components/sailor-profile/helpers";
import { extractRefFromUrl, trackClientUsage } from "@/lib/clientUsage";
import { startGoogleSignIn } from "@/lib/google/auth";
import { GOOGLE_LOGIN_ERRORS } from "@/lib/google/messages";
import { createBrowserSupabase } from "@/lib/supabase/browser";
import { safeAuthNext } from "@/lib/supabase/cookie-options";
import { TELEGRAM_LOGIN_ERRORS } from "@/lib/telegram/messages";

const subscribeToHost = () => () => {};
const getBrowserHost = () => window.location.hostname;
const getServerHost = () => "";

function loginErrorMessage(code: string | null): string | null {
  if (!code) return null;
  return (
    TELEGRAM_LOGIN_ERRORS[code] ??
    GOOGLE_LOGIN_ERRORS[code] ??
    "We couldn’t complete authentication. Please try again."
  );
}

function newHereLine(googleEnabled: boolean, telegramEnabled: boolean): string | null {
  if (googleEnabled && telegramEnabled) {
    return "New here? Google or Telegram creates your account automatically.";
  }
  if (googleEnabled) return "New here? Google creates your account automatically.";
  if (telegramEnabled) return "New here? Telegram creates your account automatically.";
  return null;
}

function providerFootnoteLine(googleEnabled: boolean, telegramEnabled: boolean): string {
  const parts: string[] = [];
  if (googleEnabled) parts.push("Google uses the email on that account.");
  if (telegramEnabled) parts.push("Telegram uses your public name and username.");
  parts.push("We never ask for a phone number.");
  return parts.join(" ");
}

export type LoginClaimCard = {
  name: string;
  nationality: string | null;
  sailNumber: string | null;
  club: string | null;
  claimed: boolean;
};

function ClaimContextCard({ sailor }: { sailor: LoginClaimCard }) {
  const meta = claimCardMeta({
    nationality: sailor.nationality,
    sailNumber: sailor.sailNumber,
    club: sailor.club,
  });
  return (
    <div
      data-testid="login-claim-card"
      className="flex items-center gap-3 rounded-2xl border border-[var(--sp-cool-veil)] bg-white px-4 py-3"
    >
      <span
        aria-hidden
        className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-[var(--sp-harbour-teal)] text-xs font-black text-white"
      >
        {initials(sailor.name)}
      </span>
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-bold text-[var(--sp-harbour-shadow)]">{sailor.name}</p>
        {meta ? <p className="truncate text-xs text-[var(--sp-slate-soft)]">{meta}</p> : null}
      </div>
      {!sailor.claimed ? (
        <span className="shrink-0 rounded-full border border-amber-200 bg-amber-50 px-2.5 py-0.5 text-[11px] font-bold text-amber-800">
          Unclaimed
        </span>
      ) : null}
    </div>
  );
}

const secondaryButtonClass =
  "flex w-full items-center justify-center gap-2 rounded-full border border-[var(--sp-cool-veil)] bg-white py-3 text-sm font-bold text-[var(--sp-harbour-shadow)] hover:bg-[var(--sp-sailcloth)] disabled:opacity-50";

export function LoginForm({
  telegramEnabled,
  googleEnabled,
  telegramBotEnabled = false,
  context = { kind: "generic" },
  sailor = null,
}: {
  telegramEnabled: boolean;
  googleEnabled: boolean;
  telegramBotEnabled?: boolean;
  context?: LoginContext;
  sailor?: LoginClaimCard | null;
}) {
  const searchParams = useSearchParams();
  const currentHost = useSyncExternalStore(
    subscribeToHost,
    getBrowserHost,
    getServerHost
  );
  const nextTarget = safeAuthNext(
    searchParams.get("next"),
    "/account",
    currentHost
  );
  const ref = extractRefFromUrl(nextTarget);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(
    loginErrorMessage(searchParams.get("error"))
  );
  const [message, setMessage] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);
  const [telegramUpdates, setTelegramUpdates] = useState(false);
  const telegramHref = `/auth/telegram?next=${encodeURIComponent(nextTarget)}${
    telegramUpdates ? "&updates=1" : ""
  }`;
  const hasProvider = googleEnabled || telegramEnabled;
  const copy = loginContextCopy(context, {
    claimName: context.kind === "claim" ? sailor?.name : null,
    googleEnabled,
  });
  const hereLine = newHereLine(googleEnabled, telegramEnabled);

  const onGoogle = async () => {
    setBusy(true);
    setError(null);
    setMessage(null);
    trackClientUsage("login_start", "/login", { mode: "google", ref });
    try {
      await startGoogleSignIn(createBrowserSupabase(), window.location.origin, nextTarget);
    } catch (googleError) {
      setError(
        googleError instanceof Error
          ? googleError.message
          : "We couldn’t start Google sign-in. Please try again."
      );
      setBusy(false);
    }
  };

  const onSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError(null);
    setMessage(null);
    trackClientUsage("login_start", "/login", { mode: "email", ref });
    try {
      const supabase = createBrowserSupabase();
      const cleanEmail = email.trim().toLowerCase();
      const { data, error: authError } = await supabase.auth.signInWithPassword({
        email: cleanEmail,
        password,
      });
      if (authError) {
        const msg = authError.message || "Login failed";
        if (/invalid login credentials/i.test(msg)) {
          setError("The email or password is incorrect. Check both and try again.");
        } else if (/email not confirmed/i.test(msg)) {
          setError("Confirm your email before signing in. Check your inbox for the confirmation link.");
        } else {
          setError("We couldn’t sign you in. Try again or contact support if the problem continues.");
        }
        return;
      }
      if (!data.session) {
        setError("We couldn’t complete sign-in. Please try again.");
        return;
      }
      setMessage("Logged in — redirecting…");
      trackClientUsage("login", "/login");
      try {
        const ac = new AbortController();
        const t = setTimeout(() => ac.abort(), 2500);
        await fetch("/api/auth/ensure-profile", {
          method: "POST",
          credentials: "include",
          signal: ac.signal,
        });
        clearTimeout(t);
      } catch {
        /* profile optional until DB live */
      }
      window.location.assign(
        safeAuthNext(
          searchParams.get("next"),
          "/account",
          window.location.hostname
        )
      );
    } catch {
      setError("Account services are temporarily unavailable. Please try again later.");
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="min-h-[70vh] flex items-center justify-center px-4 py-12">
      <div className="w-full max-w-md rounded-3xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-8 space-y-6 shadow-xs">
        {context.kind === "claim" && sailor ? <ClaimContextCard sailor={sailor} /> : null}
        <div className="text-center">
          {copy.eyebrow ? (
            <p className="text-[11px] font-bold uppercase tracking-wider text-[var(--sp-harbour-teal)]">
              {copy.eyebrow}
            </p>
          ) : null}
          <h1 className="text-2xl font-black text-[var(--sp-harbour-shadow)] mt-1">{copy.heading}</h1>
          {copy.subline ? (
            <p className="text-xs text-[var(--sp-slate-soft)] mt-2 leading-relaxed">{copy.subline}</p>
          ) : null}
        </div>
        {message && (
          <p className="text-xs font-bold text-[var(--sp-harbour-teal)] text-center">{message}</p>
        )}
        {error && (
          <p className="text-xs font-bold text-rose-600 text-center leading-relaxed">
            {error}
          </p>
        )}

        {hasProvider ? (
          <div className="space-y-3">
            {googleEnabled ? (
              <button
                type="button"
                disabled={busy}
                onClick={() => void onGoogle()}
                className="sp-btn-primary flex w-full items-center justify-center gap-2 py-3 text-sm font-bold disabled:opacity-50"
              >
                <GoogleMark className="h-5 w-5" />
                Continue with Google
              </button>
            ) : null}
            {telegramEnabled ? (
              <a
                href={telegramHref}
                onClick={() =>
                  trackClientUsage("login_start", "/login", { mode: "telegram", ref })
                }
                className={secondaryButtonClass}
              >
                <TelegramMark className="h-5 w-5" />
                Continue with Telegram
              </a>
            ) : null}
            {telegramEnabled && telegramBotEnabled ? (
              <label className="flex items-start gap-2 text-left text-[11px] leading-relaxed text-[var(--sp-slate-soft)]">
                <input
                  type="checkbox"
                  className="mt-0.5 h-4 w-4 accent-[var(--sp-harbour-teal)]"
                  checked={telegramUpdates}
                  onChange={(event) => setTelegramUpdates(event.target.checked)}
                />
                <span>
                  Let SailorPath message me on Telegram. This is optional, and you can still sign in without it.
                </span>
              </label>
            ) : null}
            <div className="flex items-center gap-3 pt-1">
              <span className="h-px flex-1 bg-[var(--sp-cool-veil)]" />
              <span className="text-[11px] font-bold uppercase tracking-wider text-[var(--sp-slate-soft)]">
                or use email
              </span>
              <span className="h-px flex-1 bg-[var(--sp-cool-veil)]" />
            </div>
          </div>
        ) : null}

        <form onSubmit={onSubmit} className="space-y-4">
          <label className="block space-y-1.5 text-xs font-bold text-[var(--sp-slate-soft)]">
            Email
            <input
              type="email"
              required
              autoComplete="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="you@email.com"
              className="sp-input w-full text-sm font-normal"
            />
          </label>
          <label className="block space-y-1.5 text-xs font-bold text-[var(--sp-slate-soft)]">
            Password
            <input
              type="password"
              required
              autoComplete="current-password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="sp-input w-full text-sm font-normal"
            />
          </label>
          <div className="text-right">
            <Link
              href="/forgot-password"
              className="text-xs font-semibold text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
            >
              Forgot password?
            </Link>
          </div>
          <button
            type="submit"
            disabled={busy}
            className={hasProvider ? secondaryButtonClass : "w-full sp-btn-primary py-3 text-sm font-bold disabled:opacity-50"}
          >
            {busy ? "Signing in…" : hasProvider ? "Log in with email" : "Log in"}
          </button>
        </form>

        {hasProvider && hereLine ? (
          <div className="text-center space-y-1">
            <p className="text-xs font-semibold text-[var(--sp-harbour-shadow)]">{hereLine}</p>
            <p className="text-[11px] leading-relaxed text-[var(--sp-slate-soft)]">
              {providerFootnoteLine(googleEnabled, telegramEnabled)}
            </p>
          </div>
        ) : null}

        {context.kind === "claim" ? (
          <p className="text-center text-xs text-[var(--sp-slate-soft)]">
            Not this sailor?{" "}
            <Link href="/sailors" className="font-bold text-[var(--sp-harbour-teal)] hover:underline">
              Browse profiles →
            </Link>
          </p>
        ) : null}
        {!hasProvider ? (
          <p className="text-center text-xs text-[var(--sp-slate-soft)]">
            <Link
              href={`/register?next=${encodeURIComponent(nextTarget)}`}
              className="text-[var(--sp-harbour-teal)] font-bold hover:underline"
            >
              Create an account with email
            </Link>
          </p>
        ) : null}
      </div>
    </div>
  );
}

export function LoginFormFallback() {
  return (
    <div className="min-h-[70vh] flex items-center justify-center text-slate-500 text-sm">
      Loading…
    </div>
  );
}

export default function LoginFormWithSuspense(props: {
  telegramEnabled: boolean;
  googleEnabled: boolean;
  telegramBotEnabled?: boolean;
  context?: LoginContext;
  sailor?: LoginClaimCard | null;
}) {
  return (
    <Suspense fallback={<LoginFormFallback />}>
      <LoginForm {...props} />
    </Suspense>
  );
}

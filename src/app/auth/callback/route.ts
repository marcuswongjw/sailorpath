import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";
import { NextResponse } from "next/server";
import {
  getAuthCookieOptions,
  safeAuthNext,
} from "@/lib/supabase/cookie-options";
import { googleCallbackFailureTarget } from "@/lib/google/auth";
import { authReturnKindFor, withAuthReturn } from "@/lib/auth/authReturn";

export async function GET(request: Request) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  const next = safeAuthNext(
    searchParams.get("next"),
    "/",
    new URL(request.url).hostname
  );

  const supabaseUrl =
    process.env.NEXT_PUBLIC_SUPABASE_URL || process.env.SUPABASE_URL || "";
  const supabaseAnonKey =
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ||
    process.env.SUPABASE_ANON_KEY ||
    "";

  if (!code || !supabaseUrl || !supabaseAnonKey) {
    const destination = !code
      ? googleCallbackFailureTarget({
          origin,
          next: searchParams.get("next"),
          oauthError: searchParams.get("error"),
        })
      : `${origin}/login?error=${encodeURIComponent("Could not authenticate")}`;
    return NextResponse.redirect(destination);
  }

  const cookieStore = await cookies();
  const cookieOptions = getAuthCookieOptions(new URL(request.url).hostname);
  const cookieWriteOptions = cookieOptions
    ? {
        path: cookieOptions.path,
        sameSite: cookieOptions.sameSite,
        secure: cookieOptions.secure,
      }
    : {};
  const supabase = createServerClient(supabaseUrl, supabaseAnonKey, {
    ...(cookieOptions ? { cookieOptions } : {}),
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          cookiesToSet.forEach(({ name, value, options }) =>
            cookieStore.set(name, value, {
              ...options,
              ...cookieWriteOptions,
            })
          );
        } catch {
          /* ignore */
        }
      },
    },
  });

  const { error } = await supabase.auth.exchangeCodeForSession(code);
  if (error) {
    return NextResponse.redirect(
      `${origin}/login?error=${encodeURIComponent("Could not authenticate")}`
    );
  }

  let createdAt: string | undefined;
  try {
    const {
      data: { user },
    } = await supabase.auth.getUser();
    createdAt = user?.created_at;
    if (user) {
      const { ensureProfileForUser } = await import("@/lib/queries");
      await ensureProfileForUser(user);
    }
  } catch {
    /* DB may be offline; account age is still read above when available */
  }

  // Tell the browser whether this sign-in created an account so it can record
  // `register` vs `login`; AuthReturnBeacon strips the marker on first render.
  const destination = next.startsWith("http") ? next : `${origin}${next}`;
  return NextResponse.redirect(
    withAuthReturn(origin, destination, authReturnKindFor(createdAt))
  );
}

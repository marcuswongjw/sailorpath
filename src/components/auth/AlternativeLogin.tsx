"use client";

import Link from "next/link";
import { useState } from "react";
import { createBrowserSupabase } from "@/lib/supabase/browser";
import { safeAuthNext } from "@/lib/supabase/cookie-options";
import { normalizePhone } from "./phone";

export function AlternativeLogin({ next, googleEnabled, phoneEnabled }: { next: string; googleEnabled: boolean; phoneEnabled: boolean }) {
  const [phone, setPhone] = useState("");
  const [sentPhone, setSentPhone] = useState<string | null>(null);
  const [code, setCode] = useState("");
  const [showPhone, setShowPhone] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [message, setMessage] = useState<string | null>(null);
  if (!googleEnabled && !phoneEnabled) return null;

  const google = async () => {
    setBusy(true);
    setError(null);
    try {
      const destination = safeAuthNext(next, "/account", window.location.hostname);
      const redirectTo = `${window.location.origin}/auth/callback?next=${encodeURIComponent(destination)}`;
      const { error } = await createBrowserSupabase().auth.signInWithOAuth({ provider: "google", options: { redirectTo } });
      if (error) throw error;
    } catch {
      setError("Google sign-in is unavailable. Please try again or use email.");
      setBusy(false);
    }
  };

  const sendCode = async (event: React.FormEvent) => {
    event.preventDefault();
    const number = normalizePhone(phone);
    if (!number) { setError("Enter your phone number with its country code, such as +65."); return; }
    setBusy(true); setError(null); setMessage(null);
    try {
      await createBrowserSupabase().auth.signInWithOtp({ phone: number, options: { shouldCreateUser: false } });
      setSentPhone(number);
      setMessage("If this number is linked to an account, a code has been sent.");
    } catch {
      setError("We couldn’t send a code. Check your number or try again later.");
    } finally { setBusy(false); }
  };

  const verifyCode = async (event: React.FormEvent) => {
    event.preventDefault();
    if (!sentPhone) return;
    setBusy(true); setError(null);
    try {
      const { data, error } = await createBrowserSupabase().auth.verifyOtp({ phone: sentPhone, token: code.trim(), type: "sms" });
      if (error || !data.session) throw error || new Error("No session");
      window.location.assign(safeAuthNext(next, "/account", window.location.hostname));
    } catch {
      setError("The code could not be verified. Check it and try again.");
    } finally { setBusy(false); }
  };

  return <div className="space-y-3 border-t border-cool-veil pt-5">
    {googleEnabled && <button type="button" onClick={() => void google()} disabled={busy} className="w-full rounded-xl border border-cool-veil bg-white px-4 py-3 text-sm font-bold text-harbour-shadow hover:bg-sailcloth disabled:opacity-50">Continue with Google</button>}
    {googleEnabled && <p className="text-center text-xs leading-relaxed text-slate-soft">Continuing with Google can create an account. By continuing, you agree to the <Link href="/terms" className="font-semibold text-harbour underline">Terms</Link> and acknowledge the <Link href="/privacy" className="font-semibold text-harbour underline">Privacy notice</Link>.</p>}
    {phoneEnabled && <>
      <button type="button" onClick={() => { setShowPhone(!showPhone); setError(null); setMessage(null); }} aria-expanded={showPhone} disabled={busy} className="w-full rounded-xl border border-cool-veil bg-white px-4 py-3 text-sm font-bold text-harbour-shadow hover:bg-sailcloth disabled:opacity-50">Log in with mobile number</button>
      {showPhone && <div className="space-y-3 rounded-xl bg-sailcloth p-4">
        <p className="text-xs leading-relaxed text-slate-soft">First link your number in Account settings while signed in. Then use it to receive a login code.</p>
        {!sentPhone ? <form onSubmit={sendCode} className="space-y-3">
          <label className="block text-xs font-bold text-slate-soft">Mobile number<input type="tel" autoComplete="tel" required value={phone} onChange={(event) => setPhone(event.target.value)} placeholder="+65 9123 4567" className="sp-input mt-1 w-full text-sm font-normal" /></label>
          <button type="submit" disabled={busy} className="sp-btn-primary w-full py-2 text-sm disabled:opacity-50">{busy ? "Sending…" : "Send code"}</button>
        </form> : <form onSubmit={verifyCode} className="space-y-3">
          <label className="block text-xs font-bold text-slate-soft">SMS code<input inputMode="numeric" autoComplete="one-time-code" required value={code} onChange={(event) => setCode(event.target.value)} className="sp-input mt-1 w-full text-sm font-normal" /></label>
          <button type="submit" disabled={busy} className="sp-btn-primary w-full py-2 text-sm disabled:opacity-50">{busy ? "Checking…" : "Verify and log in"}</button>
          <button type="button" onClick={() => { setSentPhone(null); setCode(""); setMessage(null); setError(null); }} className="text-xs font-bold text-harbour hover:underline">Use a different number</button>
        </form>}
      </div>}
    </>}
    {message && <p role="status" className="text-xs text-harbour">{message}</p>}
    {error && <p role="alert" className="text-xs text-rose-700">{error}</p>}
  </div>;
}

"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";

export function FollowSailorButton({
  sailorId,
  initiallyFollowing,
  disabled = false,
  disabledReason,
  nextPath = "/following",
  title,
}: {
  sailorId: string;
  initiallyFollowing: boolean;
  disabled?: boolean;
  disabledReason?: string;
  nextPath?: string;
  title?: string;
}) {
  const router = useRouter();
  const [following, setFollowing] = useState(initiallyFollowing);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function toggle() {
    if (disabled || busy) return;
    const next = !following;
    setBusy(true);
    setError(null);
    try {
      const response = await fetch(
        next ? "/api/following" : `/api/following?sailorId=${encodeURIComponent(sailorId)}`,
        {
          method: next ? "POST" : "DELETE",
          credentials: "include",
          headers: next ? { "Content-Type": "application/json" } : undefined,
          body: next ? JSON.stringify({ sailorId }) : undefined,
        }
      );
      const data = await response.json().catch(() => ({}));
      if (response.status === 401) {
        router.push(`/login?next=${encodeURIComponent(nextPath)}`);
        return;
      }
      if (!response.ok) {
        throw new Error(data.error || "Could not update follow");
      }
      setFollowing(Boolean(data.following));
    } catch (err) {
      setError(err instanceof Error ? err.message : "Could not update follow");
    } finally {
      setBusy(false);
    }
  }

  return (
    <form
      action="/api/following"
      method="post"
      className="inline-flex flex-col items-start gap-1"
      onSubmit={(event) => {
        event.preventDefault();
        void toggle();
      }}
    >
      <input type="hidden" name="sailorId" value={sailorId} />
      <input type="hidden" name="next" value={nextPath} />
      <input type="hidden" name="intent" value={following ? "unfollow" : "follow"} />
      <button
        type="submit"
        disabled={disabled || busy}
        aria-pressed={following}
        title={disabled ? disabledReason : title}
        className={`inline-flex min-h-10 items-center gap-1.5 rounded-full border px-4 py-1.5 text-[13px] font-bold transition touch-manipulation shadow-2xs ${
          disabled
            ? "cursor-not-allowed border-cool-veil bg-sailcloth text-slate-soft"
            : following
              ? "cursor-pointer border-harbour/30 bg-aqua-mist text-harbour"
              : "cursor-pointer border-cool-veil bg-warm-white text-charcoal hover:bg-sailcloth"
        }`}
      >
        {busy ? "Saving…" : following ? "Following" : "Follow"}
      </button>
      {error ? <span role="alert" className="text-[11px] font-semibold text-rose-700">{error}</span> : null}
    </form>
  );
}

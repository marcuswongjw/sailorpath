"use client";

import { RefreshCw } from "lucide-react";

export function AdminQueueStatus({
  loading,
  error,
  onRetry,
  label,
}: {
  loading: boolean;
  error: string | null;
  onRetry: () => void;
  label: string;
}) {
  if (loading) {
    return (
      <p role="status" className="text-sm text-slate-600">
        Loading {label}…
      </p>
    );
  }
  if (error) {
    return (
      <div role="alert" className="rounded-xl border border-rose-200 bg-rose-50 px-3 py-2 text-sm text-rose-800">
        <p>{label} could not load.</p>
        <p className="mt-1 text-xs text-rose-700">{error}</p>
        <button
          type="button"
          onClick={onRetry}
          className="mt-2 inline-flex min-h-11 items-center gap-2 text-sm font-semibold text-harbour underline"
        >
          <RefreshCw className="h-4 w-4" aria-hidden="true" />
          Retry {label}
        </button>
      </div>
    );
  }
  return null;
}

import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { DbOffline } from "@/components/DbOffline";
import { ErrorBoundary } from "@/components/ErrorBoundary";
import { SailorProfileView } from "@/components/SailorProfileView";
import { loadSailorProfileSession } from "@/lib/sailorProfileSession";

export const dynamic = "force-dynamic";
export const metadata: Metadata = { robots: { index: false, follow: false } };

export default async function SailorProfileSessionPage({
  params,
  searchParams,
}: {
  params: Promise<{ sailor_handle: string }>;
  searchParams: Promise<{ edit?: string | string[]; claim?: string | string[]; ref?: string | string[] }>;
}) {
  const { sailor_handle } = await params;
  const raw = await searchParams;
  const first = (value?: string | string[]) => (Array.isArray(value) ? value[0] : value);
  const query = { edit: first(raw.edit), claim: first(raw.claim), ref: first(raw.ref) };
  let view;
  try {
    view = await loadSailorProfileSession(sailor_handle, query);
  } catch {
    return <DbOffline />;
  }
  if (!view) notFound();

  return (
    <ErrorBoundary
      fallback={
        <div className="mx-auto max-w-xl px-4 py-16 text-center space-y-3">
          <h1 className="text-xl font-black text-white">Profile failed to load</h1>
          <p className="text-sm text-slate-400">
            Something broke while rendering this profile. Try again, or contact support if it persists.
          </p>
        </div>
      }
    >
      <SailorProfileView {...view} />
    </ErrorBoundary>
  );
}

import { Suspense } from "react";
import type { Metadata } from "next";
import { SailorDirectoryClient } from "@/components/SailorDirectoryClient";
import { SailorDirectoryView } from "@/components/SailorDirectoryView";
import { loadSailorDirectoryPage } from "@/lib/loadSailorDirectoryPage";

export const metadata: Metadata = {
  title: "Sailor directory | SailorPath",
  description: "Browse public competition records by sailor name, sail number, club, nationality and class context.",
};
export const revalidate = 3600;

const emptyFilters = { query: "", fleet: "all", club: "", nationality: "", type: "sailors" as const };

export default async function SailorsPage() {
  let initial: Awaited<ReturnType<typeof loadSailorDirectoryPage>> | null = null;
  try {
    initial = await loadSailorDirectoryPage();
  } catch {
    initial = null;
  }
  const fallback = initial
    ? <SailorDirectoryView {...initial} />
    : <SailorDirectoryView unavailable filters={emptyFilters} />;
  return (
    <Suspense fallback={fallback}>
      <SailorDirectoryClient initial={initial || { unavailable: true, filters: emptyFilters }} />
    </Suspense>
  );
}

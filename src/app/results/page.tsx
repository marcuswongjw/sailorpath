import { Suspense } from "react";
import type { Metadata } from "next";
import { DbOffline } from "@/components/DbOffline";
import { PublishedResultsClient } from "@/components/PublishedResultsClient";
import { PublishedResultsView } from "@/components/PublishedResultsView";
import { getCachedPublicRegattas } from "@/lib/queries";
import { publishedResultsView } from "@/lib/publishedResults";

export const metadata: Metadata = { title: "Published results | SailorPath", description: "Browse completed, published sailing scorecards by event, country, class and year." };
export const revalidate = 3600;

export default async function ResultsPage() {
  let rows: Awaited<ReturnType<typeof getCachedPublicRegattas>> = [];
  try {
    rows = await getCachedPublicRegattas();
  } catch {
    return <DbOffline />;
  }
  const initial = publishedResultsView(rows, {});
  return (
    <Suspense fallback={<PublishedResultsView state={initial} />}>
      <PublishedResultsClient initial={initial} />
    </Suspense>
  );
}

import type { Metadata } from "next";
import { AsianOptimistIndexView } from "@/components/AsianOptimistIndexView";
import { getLiveAsianOptimistIndexData } from "@/lib/asianOptimistIndexLive";
import { shareMetadata } from "@/lib/publicSeo";
import { getCachedPublicRegattas } from "@/lib/queries";

export const dynamic = "force-dynamic";

export const metadata: Metadata = shareMetadata({
  title: "Asian and Oceania Optimist Index | SailorPath",
  description:
    "An independent index of verified Optimist results for sailors representing Asian and Oceanian national authorities.",
  canonicalPath: "/optimist/asian-index",
});

type AsianOptimistIndexPageProps = {
  searchParams?: Promise<{
    page?: string;
    country?: string;
    gender?: string;
    birthYear?: string;
    view?: string;
  }>;
};

export default async function AsianOptimistIndexPage(
  props: AsianOptimistIndexPageProps
) {
  const filters = props.searchParams ? await props.searchParams : undefined;
  const [liveData, publishedRegattas] = await Promise.all([
    getLiveAsianOptimistIndexData(),
    getCachedPublicRegattas().catch(() => []),
  ]);

  return (
    <AsianOptimistIndexView
      entries={liveData.entries}
      qualifiers={liveData.qualifiers}
      qualifierColumns={liveData.qualifierColumns}
      asOf={liveData.asOf}
      calculatedAt={liveData.calculatedAt}
      latestEventDate={liveData.latestEventDate}
      totalFleetSize={liveData.totalFleetSize}
      publishedRegattas={publishedRegattas}
      filters={filters}
    />
  );
}

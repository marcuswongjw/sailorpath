import { ErrorBoundary } from "@/components/ErrorBoundary";
import { Ilca6SelectionView } from "@/components/selection/Ilca6SelectionView";
import { getCachedIlca2027SelectionData } from "@/lib/ilca2027Selection";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "ILCA 6 Selection Policies 2027 | SailorPath",
  description:
    "Official Singapore Sailing Federation 2027 ILCA 6 selection policies for Langkawi International Regatta, China Training Camp, Kieler Woche, ILCA 6 Youth World Championships, and Eastern Seaboard Regatta.",
};

export const dynamic = "force-dynamic";

export default async function Ilca6SelectionPage() {
  const season2027 = await getCachedIlca2027SelectionData("ILCA 6").catch(() => undefined);

  return (
    <ErrorBoundary>
      <Ilca6SelectionView season2027={season2027} />
    </ErrorBoundary>
  );
}

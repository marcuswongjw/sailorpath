import { ErrorBoundary } from "@/components/ErrorBoundary";
import { IlcaSelectionView } from "@/components/selection/IlcaSelectionView";
import { getAuthContext } from "@/lib/auth";
import { ILCA4_SELECTION_SAILORS } from "@/lib/ilcaSelectionData";
import { getCachedIlca2027SelectionData } from "@/lib/ilca2027Selection";
import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "ILCA 4 Selection Trials & 2027 Policies | SailorPath",
  description:
    "Official Singapore ILCA 4 selection policies, 2026 international trial criteria, 2027 selection campaigns, and National Junior Training Squad (NJTS) regulations.",
};

export const dynamic = "force-dynamic";

export default async function IlcaSelectionPage() {
  const [auth, season2027] = await Promise.all([
    getAuthContext().catch(() => null),
    getCachedIlca2027SelectionData("ILCA 4").catch(() => undefined),
  ]);
  const isAuthenticated = Boolean(auth);

  return (
    <ErrorBoundary>
      <IlcaSelectionView
        isAuthenticated={isAuthenticated}
        initialSailors={isAuthenticated ? ILCA4_SELECTION_SAILORS : []}
        season2027={season2027}
      />
    </ErrorBoundary>
  );
}

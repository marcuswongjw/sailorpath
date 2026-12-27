import type { Metadata } from "next";
import { SailorDirectoryView } from "@/components/SailorDirectoryView";
import { UrlHtmlRefresh } from "@/components/UrlHtmlRefresh";
import { loadSailorDirectoryPage } from "@/lib/loadSailorDirectoryPage";

export const metadata: Metadata = {
  title: "Sailor directory | SailorPath",
  description: "Browse public competition records by sailor name, sail number, club, nationality and class context.",
};
export const revalidate = 3600;

const emptyFilters = { query: "", fleet: "all", club: "", nationality: "", type: "sailors" as const };
const directoryKeys = ["q", "query", "fleet", "club", "nationality", "page"] as const;

export default async function SailorsPage() {
  let initial: Awaited<ReturnType<typeof loadSailorDirectoryPage>> | null = null;
  try {
    initial = await loadSailorDirectoryPage();
  } catch {
    initial = null;
  }
  return (
    <>
      <div id="sailors-page">
        {initial ? <SailorDirectoryView {...initial} /> : <SailorDirectoryView unavailable filters={emptyFilters} />}
      </div>
      <UrlHtmlRefresh targetId="sailors-page" endpoint="/search/fragment?view=sailors" keys={directoryKeys} />
    </>
  );
}

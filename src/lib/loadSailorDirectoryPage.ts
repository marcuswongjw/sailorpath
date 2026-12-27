import { searchSailorsEnhanced } from "@/lib/search";
import { directoryFilters, directoryPage, type SailorDirectoryParams } from "@/lib/sailorDirectory";

export async function loadSailorDirectoryPage(params: SailorDirectoryParams = {}) {
  const filters = directoryFilters(params);
  const sailors = await searchSailorsEnhanced(filters);
  return {
    filters,
    params,
    results: directoryPage(sailors, params.page),
    filtered: Boolean(filters.query || filters.fleet !== "all" || filters.club || filters.nationality),
  };
}

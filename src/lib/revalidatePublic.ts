import { revalidatePath, revalidateTag } from "next/cache";
import {
  CACHE_TAG_FLEET_RANKINGS,
  CACHE_TAG_NEWS_ARTICLES,
  PUBLIC_RANKING_CACHE_TAGS,
} from "@/lib/cacheTags";

/**
 * Public ranking / regatta routes that use ISR (`export const revalidate`)
 * or shared `unstable_cache` payloads.
 */
const PUBLIC_RANKING_PATHS = [
  "/",
  "/rankings",
  "/results",
  "/classes",
  "/classes/x15",
  "/classes/wingfoil",
  "/classes/windfoil-windsurfing",
  "/classes/techno293",
  "/countries",
  "/search",
  "/calendar",
  "/sg/optimist/gold",
  "/sg/optimist/silver",
  "/sg/optimist/regattas",
  "/sg/optimist/selection",
  "/sg/ilca4",
  "/sg/ilca4/regattas",
  "/sg/ilca4/selection",
  "/sg/ilca6",
  "/sg/ilca6/selection",
  "/classes/ilca7",
  "/sg/wingfoil",
  "/sg/techno293",
  "/sg/iqfoil",
  "/api/rankings",
] as const;

/**
 * Mark public ranking caches stale after admin import / result / regatta writes.
 *
 * Uses `revalidateTag(..., "max")` (stale-while-revalidate) plus path
 * invalidation so the next visit to Gold/Silver/ILCA/regatta pages refreshes.
 * Immediate expiry would make that visit wait on the database and turn a
 * pooler timeout into a public 503. Safe to call from Route Handlers; never
 * throws to the client.
 */
export function revalidatePublicRankings(reason?: string): void {
  try {
    for (const tag of PUBLIC_RANKING_CACHE_TAGS) {
      revalidateTag(tag, "max");
    }
    for (const path of PUBLIC_RANKING_PATHS) {
      // These are concrete page paths. Invalidating "/" as a layout also
      // expires unrelated profile caches across the whole application.
      revalidatePath(path);
    }
    if (reason && process.env.NODE_ENV !== "production") {
      console.info("[revalidatePublicRankings]", reason);
    }
  } catch (e) {
    console.warn("[revalidatePublicRankings] failed", reason || "", e);
  }
}

/** Refresh the published news index and an optional canonical article route. */
export function revalidatePublicNews(slug?: string): void {
  try {
    revalidateTag(CACHE_TAG_NEWS_ARTICLES, "max");
    revalidatePath("/news");
    if (slug) revalidatePath(`/news/${encodeURIComponent(slug)}`);
  } catch (error) {
    console.warn("[revalidatePublicNews] failed", slug || "", error);
  }
}

/**
 * Invalidate public sailor profile caches when an athlete or parent updates profile details.
 * Refreshes both the canonical `/sailors/[handle]` route and the legacy shorthand `/[handle]`,
 * plus any previous handle routes if the handle changed.
 */
export function revalidatePublicSailor(
  handle: string,
  previousHandle?: string | null
): void {
  try {
    revalidateTag(CACHE_TAG_FLEET_RANKINGS, "max");
    const handles = [handle, previousHandle].filter(
      (h): h is string => typeof h === "string" && h.trim().length > 0
    );
    for (const h of new Set(handles)) {
      const encoded = encodeURIComponent(h);
      revalidatePath(`/sailors/${encoded}`);
      revalidatePath(`/${encoded}`);
    }
    if (process.env.NODE_ENV !== "production") {
      console.info("[revalidatePublicSailor]", handle, previousHandle ?? "");
    }
  } catch (error) {
    console.warn("[revalidatePublicSailor] failed", handle, error);
  }
}


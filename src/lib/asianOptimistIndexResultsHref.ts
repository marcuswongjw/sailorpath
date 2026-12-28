import type { RegattaRecord } from "@/lib/ranking";
import { hubHrefForClassSlug } from "@/lib/regattaEventGroups";

/** Convert a hub URL such as `/regattas/snsc-2026?fleet=optimist-gold` to the canonical sheet path. */
export function asianIndexCanonicalResultsHref(hubHref: string): string {
  const url = new URL(hubHref, "https://sailorpath.local");
  const fleet = url.searchParams.get("fleet");
  return fleet ? `${url.pathname}/results/${fleet}` : url.pathname;
}

/** Public Index result links use the event-hub sheet when the slug can be resolved. */
export function asianIndexResultsHref(
  slug: string,
  published: readonly RegattaRecord[] = []
): string {
  const hub = hubHrefForClassSlug(slug, [...published]);
  return hub ? asianIndexCanonicalResultsHref(hub) : `/sg/optimist/regattas/${slug}`;
}

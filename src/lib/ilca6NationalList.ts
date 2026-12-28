/**
 * ILCA 6 national ranking list helpers.
 *
 * Sourced from the official Singapore Sailing Federation ILCA 6 Fleet National Ranking.
 */

import { nameTokenKey } from "@/lib/nameMatch";

/** Display names as provided by the Singapore Sailing Federation ILCA 6 national ranking. */
export const ILCA6_NATIONAL_RANKING_NAMES: readonly string[] = [
  "Tan, Kenan Kee Zen",
  "Yeo, Austin Jia Yu",
  "Carlyle, Keira",
  "Yong, Sarah Rui-En",
  "Zahedi, Nia",
  "Allan, Gordon Alexander",
  "Oh, Gabi",
  "Wong, Kai Lun",
  "Teo, Jayden",
  "Lai, Darren",
  "Seah, Cleo En Rui",
  "Foo, Yuei Jit",
  "Ang, Justiin",
  "Leow, Aurick You Shun",
  "Oh, Eitan",
  "Yeo, Travis Jia Le",
  "Lee, Charlotte Wee Shuen",
  "Behl, Rohit",
  "Teo, Tiffany",
  "Lu, Zixi",
  "Say, Elizabeth Victoria",
  "Low, Darius Xian Rui",
  "Nair, Asher James",
  "Ho, Jonathan Jian Yi",
  "Khan, Sarfraz Ahmad",
  "Zhi En Tan, Josiah",
  "van Riel, Lucien Franciscus Henricus",
  "Chan, Bryan",
  "Tan, Arabelle En Xi",
] as const;

const NATIONAL_KEYS = new Set(
  ILCA6_NATIONAL_RANKING_NAMES.map((n) => nameTokenKey(n))
);

function nameTokens(name: string): string[] {
  return nameTokenKey(name).split(" ").filter(Boolean);
}

/**
 * Canonical national-list identity for a display name.
 * Exact token matches win. Otherwise a unique shortened or expanded form
 * of one list name is accepted when at least two tokens overlap.
 */
export function ilca6NationalListIdentity(
  name: string | null | undefined
): string | null {
  if (!name || !String(name).trim()) return null;
  const key = nameTokenKey(name);
  if (!key) return null;
  if (NATIONAL_KEYS.has(key)) return key;

  const tokens = new Set(nameTokens(name));
  if (tokens.size < 2) return null;

  const matches = ILCA6_NATIONAL_RANKING_NAMES.filter((listName) => {
    const listTokens = new Set(nameTokens(listName));
    if (listTokens.size < 2) return false;
    const sailorSubset = [...tokens].every((token) => listTokens.has(token));
    const listSubset = [...listTokens].every((token) => tokens.has(token));
    return sailorSubset || listSubset;
  });

  return matches.length === 1 ? nameTokenKey(matches[0]) : null;
}

/** True when the display name matches an ILCA 6 national ranking list entry (order-insensitive). */
export function isOnIlca6NationalListByName(
  name: string | null | undefined
): boolean {
  return ilca6NationalListIdentity(name) != null;
}

/**
 * Ranking membership for ILCA 6:
 * If an admin flag is set, respect it; otherwise fall back to the official SSF seed list.
 */
export function isSailorOnIlca6NationalList(s: {
  name?: string | null;
  ilca6NationalList?: boolean | null;
}): boolean {
  if (s.ilca6NationalList === true) return true;
  if (s.ilca6NationalList === false) return false;
  return isOnIlca6NationalListByName(s.name);
}

function isLiveSailorId(id: string): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(id);
}

/**
 * Collapse ILCA 6 ranking rows that resolve to the same national-list identity.
 * Live database profiles win over static fallback rows.
 */
export function collapseIlca6SailorsByIdentity<T extends { id: string; name: string }>(
  sailors: readonly T[],
  resultCountBySailorId: ReadonlyMap<string, number> = new Map()
): { sailors: T[]; canonicalIdBySailorId: Map<string, string> } {
  const groups = new Map<string, T[]>();
  for (const sailor of sailors) {
    const key = ilca6NationalListIdentity(sailor.name) || `id:${sailor.id}`;
    const group = groups.get(key);
    if (group) group.push(sailor);
    else groups.set(key, [sailor]);
  }

  const canonicalIdBySailorId = new Map<string, string>();
  const collapsed: T[] = [];
  for (const group of groups.values()) {
    const ranked = [...group].sort((a, b) => {
      const liveDelta = Number(isLiveSailorId(b.id)) - Number(isLiveSailorId(a.id));
      if (liveDelta) return liveDelta;
      const resultDelta =
        (resultCountBySailorId.get(b.id) ?? 0) - (resultCountBySailorId.get(a.id) ?? 0);
      if (resultDelta) return resultDelta;
      return b.name.length - a.name.length || a.name.localeCompare(b.name);
    });
    const canonical = ranked[0];
    collapsed.push(canonical);
    for (const sailor of group) canonicalIdBySailorId.set(sailor.id, canonical.id);
  }
  return { sailors: collapsed, canonicalIdBySailorId };
}

export function isSingaporeNationality(
  nationality: string | null | undefined
): boolean {
  const s = String(nationality || "")
    .trim()
    .toUpperCase()
    .replace(/\./g, "");
  if (!s) return false;
  if (s === "SGP" || s === "SG" || s === "SIN") return true;
  if (s === "SINGAPORE" || s === "REPUBLIC OF SINGAPORE") return true;
  return false;
}

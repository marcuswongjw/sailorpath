/**
 * Canonical sailing-class registry.
 *
 * This is the single vocabulary used by public discovery, admin filtering,
 * imports, event hubs, and profile classification. Aliases are intentionally
 * class-scoped: similar board disciplines must never be merged by a loose
 * substring match.
 */

export type SailingClassKey =
  | "optimist"
  | "ilca4"
  | "ilca6"
  | "ilca7"
  | "x15"
  | "wingfoil"
  | "techno293"
  | "iqfoil"
  | "windfoil"
  | "windsurfing-lt"
  | "windsurfing"
  | "29er"
  | "420"
  | "49er"
  | "49erfx";

export type SailingClassDefinition = {
  key: SailingClassKey;
  label: string;
  /** Compact accepted input tokens. See normalizeSailingClassToken. */
  aliases: readonly string[];
  /** Only classes with an implemented federation policy may be ranking-eligible. */
  supportsNationalRanking: boolean;
  /** A known single open fleet. Board disciplines keep an editable official division. */
  fixedOpenDivision?: boolean;
};

export const SAILING_CLASS_REGISTRY: readonly SailingClassDefinition[] = [
  {
    key: "x15", label: "X-15",
    aliases: ["x15", "x15class", "x15wingfoil", "wingfoilx15"],
    supportsNationalRanking: false,
  },
  {
    key: "420",
    label: "420",
    aliases: ["420", "int420", "international420"],
    supportsNationalRanking: false,
    fixedOpenDivision: true,
  },
  {
    key: "optimist",
    label: "Optimist",
    aliases: ["optimist", "opti"],
    supportsNationalRanking: true,
  },
  {
    key: "ilca4",
    label: "ILCA 4",
    aliases: ["ilca4", "ilca", "laser47", "laser4p7"],
    supportsNationalRanking: true,
    fixedOpenDivision: true,
  },
  {
    key: "ilca6",
    label: "ILCA 6",
    aliases: ["ilca6", "laserradial", "radial"],
    supportsNationalRanking: true,
    fixedOpenDivision: true,
  },
  {
    key: "ilca7",
    label: "ILCA 7",
    aliases: ["ilca7", "laserstandard", "standard"],
    supportsNationalRanking: false,
    fixedOpenDivision: true,
  },
  {
    key: "wingfoil",
    label: "WingFoil",
    aliases: ["wingfoil", "wing"],
    supportsNationalRanking: false,
  },
  {
    key: "techno293",
    label: "Techno 293",
    aliases: ["techno293", "t293", "techno"],
    supportsNationalRanking: false,
  },
  {
    key: "iqfoil",
    label: "iQFOiL",
    aliases: ["iqfoil"],
    supportsNationalRanking: false,
  },
  {
    key: "windfoil",
    label: "Windfoil",
    aliases: ["windfoil"],
    supportsNationalRanking: false,
  },
  {
    key: "windsurfing-lt",
    label: "Windsurfing LT",
    aliases: ["windsurfinglt"],
    supportsNationalRanking: false,
  },
  {
    key: "windsurfing",
    label: "Windsurfing",
    aliases: ["windsurfing"],
    supportsNationalRanking: false,
  },
  {
    key: "29er",
    label: "29er",
    aliases: ["29er"],
    supportsNationalRanking: false,
    fixedOpenDivision: true,
  },
  {
    key: "49er",
    label: "49er",
    aliases: ["49er"],
    supportsNationalRanking: false,
    fixedOpenDivision: true,
  },
  {
    key: "49erfx",
    label: "49erFX",
    aliases: ["49erfx"],
    supportsNationalRanking: false,
    fixedOpenDivision: true,
  },
] as const;

export function normalizeSailingClassToken(value: string | null | undefined): string {
  return String(value || "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "");
}

function tokenMatchesDefinition(token: string, definition: SailingClassDefinition): boolean {
  if (!token) return false;

  // The broad Optimist label legitimately appears with Gold/Silver suffixes.
  if (definition.key === "optimist") {
    return token === "opti" || token.startsWith("optimist");
  }

  // Preserve explicit ILCA aliases without allowing a generic ILCA label to
  // accidentally become ILCA 6 or 7.
  if (definition.key === "ilca4") {
    return token === "ilca" || definition.aliases.some((alias) => token === alias);
  }

  // Board class labels can include a published fleet/category suffix. Keep
  // iQFOiL, WingFoil, Windfoil, and Windsurfing as independent identities.
  if (definition.key === "wingfoil") {
    return token === "wing" || token.startsWith("wingfoil");
  }
  if (definition.key === "techno293") {
    return token === "t293" || token.startsWith("techno293") || token === "techno";
  }
  if (definition.key === "iqfoil") return token.startsWith("iqfoil");
  if (definition.key === "windfoil") return token.startsWith("windfoil");
  if (definition.key === "windsurfing-lt") return token.startsWith("windsurfinglt");
  if (definition.key === "windsurfing") {
    return token.startsWith("windsurfing") && !token.startsWith("windsurfinglt");
  }
  if (definition.key === "29er") return token.startsWith("29er");
  if (definition.key === "49erfx") return token.startsWith("49erfx");
  if (definition.key === "49er") return token.startsWith("49er") && !token.startsWith("49erfx");

  return definition.aliases.some((alias) => token === alias);
}

/** Resolve one value to its canonical class. Returns null for unknown classes. */
export function resolveSailingClass(
  value: string | null | undefined
): SailingClassDefinition | null {
  const token = normalizeSailingClassToken(value);
  if (!token) return null;

  // Priority prevents the untagged ILCA fallback from consuming a specific one.
  const priority: SailingClassKey[] = [
    "ilca7",
    "ilca6",
    "ilca4",
    "iqfoil",
    "x15",
    "wingfoil",
    "windfoil",
    "windsurfing-lt",
    "windsurfing",
    "techno293",
    "29er",
    "49erfx",
    "49er",
    "420",
    "optimist",
  ];
  for (const key of priority) {
    const definition = SAILING_CLASS_REGISTRY.find((item) => item.key === key)!;
    if (tokenMatchesDefinition(token, definition)) return definition;
  }
  return null;
}

export function sailingClassKeyOf(value: string | null | undefined): SailingClassKey | null {
  return resolveSailingClass(value)?.key ?? null;
}

export function canonicalBoatClass(value: string | null | undefined): string {
  const raw = String(value || "").trim();
  return resolveSailingClass(raw)?.label || raw;
}

export function sailingClassLabel(value: string | null | undefined): string {
  return resolveSailingClass(value)?.label || String(value || "").trim() || "Other";
}

export function matchesSailingClass(
  value: string | null | undefined,
  requested: SailingClassKey | "all" | "ilca"
): boolean {
  if (requested === "all") return true;
  const key = sailingClassKeyOf(value);
  if (requested === "ilca") {
    return key === "ilca4" || key === "ilca6" || key === "ilca7";
  }
  return key === requested;
}

export function supportsNationalRanking(value: string | null | undefined): boolean {
  return resolveSailingClass(value)?.supportsNationalRanking === true;
}

/**
 * Classes without an approved ranking policy must carry source-confirmed
 * class/fleet, race-count, and non-ranking metadata before an import is saved.
 */
export function requiresExplicitImportMetadata(
  value: string | null | undefined
): boolean {
  const resolved = resolveSailingClass(value);
  return !resolved || !resolved.supportsNationalRanking;
}

export function hasFixedOpenDivision(value: string | null | undefined): boolean {
  return resolveSailingClass(value)?.fixedOpenDivision === true;
}

/** Shared exact alias vocabulary for aggregate SQL; values are bound parameters. */
export function sailingClassAliasRows(): Array<{ token: string; label: string }> {
  return SAILING_CLASS_REGISTRY.flatMap((definition) =>
    [...new Set([normalizeSailingClassToken(definition.label), ...definition.aliases])]
      .map((token) => ({ token, label: definition.label }))
  );
}

export type PublishedResultClassSummary = {
  name: string;
  sheetCount: number;
  latestDate: string | null;
};

function publishedSheetDate(row: { date?: string | null; endDate?: string | null }): string | null {
  const value = String(row.endDate || row.date || "").slice(0, 10);
  return /^\d{4}-\d{2}-\d{2}$/.test(value) ? value : null;
}

/** Published scored sheets grouped by canonical class, with volume and latest date. */
export function publishedResultClassSummaries(
  rows: readonly {
    boatClass?: string | null;
    raceCount?: number | null;
    totalFleetSize: number;
    date?: string | null;
    endDate?: string | null;
  }[]
): PublishedResultClassSummary[] {
  const byClass = new Map<string, { sheetCount: number; latestDate: string | null }>();
  for (const row of rows) {
    if ((row.raceCount || 0) <= 0 || row.totalFleetSize <= 0) continue;
    const name = canonicalBoatClass(row.boatClass);
    if (!name) continue;
    const sheetDate = publishedSheetDate(row);
    const current = byClass.get(name) ?? { sheetCount: 0, latestDate: null };
    current.sheetCount += 1;
    if (sheetDate && (!current.latestDate || sheetDate > current.latestDate)) {
      current.latestDate = sheetDate;
    }
    byClass.set(name, current);
  }
  return [...byClass.entries()]
    .map(([name, summary]) => ({ name, ...summary }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

/** Distinct published classes with scored sheets, independent of featured hubs. */
export function publishedResultClasses(rows: readonly { boatClass?: string | null; raceCount?: number | null; totalFleetSize: number }[]): string[] {
  return publishedResultClassSummaries(rows).map((summary) => summary.name);
}

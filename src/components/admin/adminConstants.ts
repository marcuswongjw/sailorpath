/** Database Management — sailors table columns (visibility prefs in localStorage) */
export const DB_SAILOR_COLUMNS: {
  key: string;
  label: string;
  defaultOn: boolean;
}[] = [
  { key: "name", label: "Name", defaultOn: true },
  { key: "sailNumber", label: "Opti sail #", defaultOn: false },
  { key: "sailNumberIlca4", label: "ILCA 4 sail #", defaultOn: true },
  { key: "boardNumber", label: "Board #", defaultOn: true },
  { key: "ilca4List", label: "ILCA fleets", defaultOn: false },
  { key: "series", label: "SG Optimist", defaultOn: true },
  { key: "best3", label: "Best 3 of 5", defaultOn: true },
  { key: "gender", label: "Gender", defaultOn: true },
  { key: "birthYear", label: "Birth year", defaultOn: true },
  { key: "club", label: "Club", defaultOn: false },
  { key: "nationality", label: "Nationality", defaultOn: false },
  { key: "school", label: "School", defaultOn: false },
  { key: "goldEntry", label: "OP Gold Entry", defaultOn: true },
  { key: "silverEntry", label: "OP Silver Entry", defaultOn: true },
  { key: "dropDate", label: "OP Drop Date", defaultOn: true },
  { key: "squadJan25", label: "Squad Jan 25", defaultOn: false },
  { key: "squadJul25", label: "Squad Jul 25", defaultOn: false },
  { key: "squadJan26", label: "Squad Jan 26", defaultOn: false },
  { key: "squadJul26", label: "Squad Jul 26", defaultOn: true },
  { key: "squadJan27", label: "Squad Jan 27", defaultOn: false },
  { key: "histJun24", label: "Hist Jun 24", defaultOn: false },
  { key: "histDec24", label: "Hist Dec 24", defaultOn: false },
  { key: "histJun25", label: "Hist Jun 25", defaultOn: false },
  { key: "histDec25", label: "Hist Dec 25", defaultOn: false },
  { key: "histJun26", label: "Hist Jun 26", defaultOn: false },
  { key: "histDec26", label: "Hist Dec 26", defaultOn: false },
  { key: "worlds", label: "Worlds", defaultOn: false },
  { key: "european", label: "European", defaultOn: false },
  { key: "asian", label: "Asian", defaultOn: false },
  { key: "seaGames", label: "SEA Games", defaultOn: false },
];

export const DB_COLS_STORAGE = "sp-admin-db-sailor-cols";

export function defaultDbColVisible(): Record<string, boolean> {
  const o: Record<string, boolean> = {};
  for (const c of DB_SAILOR_COLUMNS) o[c.key] = c.defaultOn;
  return o;
}

export type PublicClassDirectoryLink = {
  href: string;
  label: string;
};

/** Extra destinations shown on each /classes card, beyond the class results filter. */
export const PUBLIC_CLASS_DIRECTORY_LINKS: Record<string, readonly PublicClassDirectoryLink[]> = {
  Optimist: [
    { href: "/sg/optimist/gold", label: "Singapore Gold rankings" },
    { href: "/sg/optimist/silver", label: "Singapore Silver rankings" },
    { href: "/optimist/asian-index", label: "Asian & Oceania Index" },
  ],
  "ILCA 4": [{ href: "/sg/ilca4", label: "Singapore ILCA 4 ranking" }],
  "ILCA 6": [{ href: "/sg/ilca6", label: "Singapore ILCA 6 ranking" }],
  "ILCA 7": [{ href: "/results?class=ILCA%207&country=SGP", label: "Singapore ILCA 7 results" }],
  WingFoil: [
    { href: "/classes/wingfoil", label: "WingFoil class guide" },
    { href: "/sg/wingfoil", label: "Singapore WingFoil series" },
  ],
  Windfoil: [{ href: "/classes/windfoil-windsurfing", label: "Windfoil class guide" }],
  "Techno 293": [{ href: "/sg/techno293", label: "Singapore Techno 293 series" }],
  iQFOiL: [{ href: "/sg/iqfoil", label: "Singapore iQFOiL results" }],
  "X-15": [{ href: "/classes/x15#index", label: "X-15 Performance Index" }],
};

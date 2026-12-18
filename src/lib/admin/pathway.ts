export type PathwayStageKey =
  | "optimist_sgp"
  | "ilca4_transition"
  | "ilca6_youth"
  | "ilca6_senior_olympic"
  | "other";

export type PathwayItemKind =
  | "milestone"
  | "regatta"
  | "training_block"
  | "checkpoint";

export type PathwayItemStatus =
  | "planned"
  | "in_progress"
  | "completed"
  | "paused";

export type PathwayItemPriority = "primary" | "secondary" | "stretch";

export type PathwayStageMeta = {
  key: PathwayStageKey;
  label: string;
  shortLabel: string;
  boatClass: string;
  horizon: string;
  summary: string;
};

export const PATHWAY_STAGES: readonly PathwayStageMeta[] = [
  {
    key: "optimist_sgp",
    label: "Stage 1 · Optimist (SGP Squad & Worlds)",
    shortLabel: "Optimist SGP",
    boatClass: "Optimist",
    horizon: "Near-Term (2026–2027)",
    summary:
      "Consistent Gold Fleet speed, SGP National Ranking & Selection Trials qualification, and representing Singapore at Asian & Oceanian / Optimist Worlds.",
  },
  {
    key: "ilca4_transition",
    label: "Stage 2 · ILCA 4 Transition",
    shortLabel: "ILCA 4",
    boatClass: "ILCA 4",
    horizon: "Youth Transition (2027–2029)",
    summary:
      "Physical conditioning and hiking base (45–55 kg target), mastering full-rigged boat handling, and contesting SGP ILCA 4 Ranking, Asian Championships, and ILCA 4 Youth Worlds.",
  },
  {
    key: "ilca6_youth",
    label: "Stage 3 · ILCA 6 Youth & Asian Pathway",
    shortLabel: "ILCA 6 Youth",
    boatClass: "ILCA 6",
    horizon: "Youth Olympic / Asian (2029–2031)",
    summary:
      "Transition into the women's Olympic single-handed rig: World Sailing Youth Worlds, ILCA 6 Youth Worlds, Asian Games / SEA Games squad selection.",
  },
  {
    key: "ilca6_senior_olympic",
    label: "Stage 4 · Olympic Campaign (ILCA 6 Senior)",
    shortLabel: "Olympic Campaign",
    boatClass: "ILCA 6",
    horizon: "Long-Term (LA 2028 / Brisbane 2032)",
    summary:
      "Full-time international World Cup / Princess Sofia / Hyères / World Championships campaign targeting Asian Olympic Qualifier and Olympic Games representation.",
  },
  {
    key: "other",
    label: "Cross-Stage · Strength, Academics & Support",
    shortLabel: "Cross-Stage",
    boatClass: "All",
    horizon: "Ongoing",
    summary:
      "S&C, sports nutrition, injury prevention, academic balance, and international regatta logistics.",
  },
] as const;

export type PathwayTemplateItem = {
  stage: PathwayStageKey;
  kind: PathwayItemKind;
  title: string;
  priority: PathwayItemPriority;
  metricTarget: string;
  notes: string;
  sortOrder: number;
};

export const DEFAULT_PATHWAY_TEMPLATE: readonly PathwayTemplateItem[] = [
  {
    stage: "optimist_sgp",
    kind: "checkpoint",
    title: "SGP Optimist Gold Fleet & Selection Standings",
    priority: "primary",
    metricTarget: "Top 5 Girls / Top 15 Overall SGP Ranking",
    notes: "Track consistency across SGP Best-3-of-5 / Selection Trials without UFD/BFD/OCS.",
    sortOrder: 10,
  },
  {
    stage: "optimist_sgp",
    kind: "milestone",
    title: "Represent Singapore at Optimist Asian & Oceanian / Worlds",
    priority: "primary",
    metricTarget: "Qualify for SGP National Team",
    notes: "Primary near-term goal: earn Singapore national team berth and race international Gold fleet.",
    sortOrder: 20,
  },
  {
    stage: "optimist_sgp",
    kind: "training_block",
    title: "Start-Line Execution & Light-to-Medium Breeze VMG",
    priority: "primary",
    metricTarget: "Clean first-row starts in >80% of trial races",
    notes: "Focused drills at East Coast / Changi / Raffles Marina with video review in SailorPath logbook.",
    sortOrder: 30,
  },
  {
    stage: "ilca4_transition",
    kind: "checkpoint",
    title: "Physical Readiness & Rig Transition Checkpoint",
    priority: "primary",
    metricTarget: "45–55 kg athletic weight + hiking endurance",
    notes: "Coordinate timing of Optimist exit vs. ILCA 4 entry so she peaks rather than burns out.",
    sortOrder: 10,
  },
  {
    stage: "ilca4_transition",
    kind: "regatta",
    title: "SGP ILCA 4 National Ranking Series & Open Regattas",
    priority: "primary",
    metricTarget: "Top 5 Girls / Top 10 Overall SGP ILCA 4",
    notes: "Temasek, Pesta Sukan, SNSC, Singapore ILCA Open — build early ILCA 4 ranking points.",
    sortOrder: 20,
  },
  {
    stage: "ilca4_transition",
    kind: "milestone",
    title: "ILCA Asian Championships & ILCA 4 Youth Worlds",
    priority: "secondary",
    metricTarget: "Gold Fleet / Top 15 Girls",
    notes: "Benchmark against top regional (THA, CHN, MAS, HKG) and European fleets.",
    sortOrder: 30,
  },
  {
    stage: "ilca6_youth",
    kind: "milestone",
    title: "Transition to Women's Olympic Rig (ILCA 6)",
    priority: "primary",
    metricTarget: "58–65 kg target weight & full-breeze hiking",
    notes: "Step up to ILCA 6 when physical frame and upper-body/core strength support 15+ kt upwind.",
    sortOrder: 10,
  },
  {
    stage: "ilca6_youth",
    kind: "regatta",
    title: "World Sailing Youth Worlds / SEA Games / Asian Games Pathway",
    priority: "primary",
    metricTarget: "SGP Youth / Senior National Squad Selection",
    notes: "Key multi-sport & Youth Worlds milestones on the Olympic pathway.",
    sortOrder: 20,
  },
  {
    stage: "ilca6_senior_olympic",
    kind: "milestone",
    title: "Senior European World Cup & Olympic Qualification Campaign",
    priority: "primary",
    metricTarget: "Top-half Gold Fleet at Sailing World Championships / Asian Qualifier",
    notes: "Long-term Olympic campaign horizon (LA 2028 / Brisbane 2032).",
    sortOrder: 10,
  },
  {
    stage: "other",
    kind: "training_block",
    title: "Year-Round S&C, Mobility, Nutrition & School Balance",
    priority: "primary",
    metricTarget: "2–3 S&C sessions/wk + zero overuse injuries",
    notes: "Sustainable multi-year athletic development alongside school commitments.",
    sortOrder: 10,
  },
];

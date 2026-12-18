import { eq, sql } from "drizzle-orm";
import {
  pgTable,
  pgView,
  uuid,
  text,
  timestamp,
  integer,
  boolean,
  date,
  real,
  unique,
  index,
  jsonb,
} from "drizzle-orm/pg-core";
import type { JsonValue } from "@/lib/adminAuditDetails";
import type { ResultsScan } from "@/lib/resultsWorkflow/types";

export const profiles = pgTable("profiles", {
  id: uuid("id").primaryKey().notNull(),
  email: text("email").notNull(),
  fullName: text("full_name").notNull(),
  role: text("role", {
    enum: ["parent", "sailor", "coach", "superadmin"],
  })
    .default("sailor")
    .notNull(),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
  /** Admin product changelog unread watermark (not used for public users yet). */
  lastSeenProductChangelogAt: timestamp("last_seen_product_changelog_at", {
    withTimezone: true,
  }),
  /**
   * Email when a published regatta includes a sailor this profile follows.
   * On by default; account settings can turn it off.
   */
  notifyFollowedResults: boolean("notify_followed_results")
    .default(true)
    .notNull(),
}).enableRLS();

/**
 * One Telegram Login subject per SailorPath account.
 * Matching is by `sub` only — never by display name.
 */
export const telegramIdentities = pgTable(
  "telegram_identities",
  {
    telegramSub: text("telegram_sub").primaryKey().notNull(),
    userId: uuid("user_id")
      .notNull()
      .references(() => profiles.id, { onDelete: "cascade" }),
    telegramUserId: text("telegram_user_id"),
    username: text("username"),
    displayName: text("display_name"),
    photoUrl: text("photo_url"),
    linkedAt: timestamp("linked_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    userIdUnq: unique("telegram_identities_user_id_unq").on(table.userId),
  })
).enableRLS();

/** Opt-in Telegram bot messages. Separate from login so a user can subscribe without OIDC. */
export const telegramSubscriptions = pgTable("telegram_subscriptions", {
  userId: uuid("user_id")
    .primaryKey()
    .notNull()
    .references(() => profiles.id, { onDelete: "cascade" }),
  telegramUserId: text("telegram_user_id"),
  chatId: text("chat_id"),
  username: text("username"),
  displayName: text("display_name"),
  optedIn: boolean("opted_in").default(false).notNull(),
  optedInAt: timestamp("opted_in_at", { withTimezone: true }),
  optedOutAt: timestamp("opted_out_at", { withTimezone: true }),
  blockedAt: timestamp("blocked_at", { withTimezone: true }),
  source: text("source", { enum: ["login", "deeplink"] }).default("deeplink").notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}).enableRLS();

export const telegramLinkTokens = pgTable("telegram_link_tokens", {
  tokenHash: text("token_hash").primaryKey().notNull(),
  userId: uuid("user_id")
    .notNull()
    .references(() => profiles.id, { onDelete: "cascade" }),
  expiresAt: timestamp("expires_at", { withTimezone: true }).notNull(),
  usedAt: timestamp("used_at", { withTimezone: true }),
}).enableRLS();

export const telegramBroadcasts = pgTable("telegram_broadcasts", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  actorUserId: uuid("actor_user_id").references(() => profiles.id, { onDelete: "set null" }),
  body: text("body").notNull(),
  buttonLabel: text("button_label"),
  buttonUrl: text("button_url"),
  audience: text("audience", { enum: ["all", "class", "country"] }).notNull(),
  audienceValue: text("audience_value"),
  status: text("status", { enum: ["sending", "sent"] }).default("sending").notNull(),
  targetedCount: integer("targeted_count").default(0).notNull(),
  deliveredCount: integer("delivered_count").default(0).notNull(),
  failedCount: integer("failed_count").default(0).notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  finishedAt: timestamp("finished_at", { withTimezone: true }),
}).enableRLS();

export const telegramBroadcastDeliveries = pgTable("telegram_broadcast_deliveries", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  broadcastId: uuid("broadcast_id")
    .notNull()
    .references(() => telegramBroadcasts.id, { onDelete: "cascade" }),
  userId: uuid("user_id")
    .notNull()
    .references(() => profiles.id, { onDelete: "cascade" }),
  chatId: text("chat_id").notNull(),
  status: text("status", { enum: ["pending", "sent", "failed", "blocked"] })
    .default("pending")
    .notNull(),
  error: text("error"),
  sentAt: timestamp("sent_at", { withTimezone: true }),
}).enableRLS();

/** A coach may request access, but only a superadmin may grant the coach role. */
export const coachAccessRequests = pgTable(
  "coach_access_requests",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    requesterId: uuid("requester_id")
      .references(() => profiles.id, { onDelete: "cascade" })
      .notNull(),
    status: text("status", {
      enum: ["pending", "approved", "rejected"],
    })
      .default("pending")
      .notNull(),
    requestedAt: timestamp("requested_at", { withTimezone: true })
      .defaultNow()
      .notNull(),
    reviewedAt: timestamp("reviewed_at", { withTimezone: true }),
    reviewedBy: uuid("reviewed_by").references(() => profiles.id, {
      onDelete: "set null",
    }),
    updatedAt: timestamp("updated_at", { withTimezone: true })
      .defaultNow()
      .notNull(),
    /** user = they asked; admin = a superadmin invited them by email */
    source: text("source", { enum: ["user", "admin"] })
      .default("user")
      .notNull(),
    /** Secret for the accept / decline links. Cleared once the invite is decided. */
    inviteToken: text("invite_token"),
  },
  (table) => ({
    requesterUnq: unique("coach_access_requests_requester_unq").on(
      table.requesterId
    ),
    inviteTokenUnq: unique("coach_access_requests_invite_token_unq").on(
      table.inviteToken
    ),
    reviewedByIdx: index("coach_access_requests_reviewed_by_idx").on(
      table.reviewedBy
    ),
    statusRequestedIdx: index("coach_access_requests_status_requested_idx").on(
      table.status,
      table.requestedAt
    ),
  })
).enableRLS();

export const sailors = pgTable("sailors", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  name: text("name").notNull(),
  handle: text("handle").unique().notNull(),
  /** Primary / Optimist sail number */
  sailNumber: text("sail_number").notNull(),
  /**
   * ILCA 4 sail number (optional). Sailors under 15 may hold both
   * Optimist and ILCA 4 numbers; each class tracks latest by regatta date.
   */
  sailNumberIlca4: text("sail_number_ilca4"),
  /**
   * Shared board number for Techno 293, iQFOiL, and WingFoil.
   * Kept off sail_number so an Optimist sail is never overwritten by a plate.
   */
  boardNumber: text("board_number"),
  /**
   * On the official ILCA 4 national ranking list (admin-managed).
   * Public standings only include sailors with this flag.
   */
  ilca4NationalList: boolean("ilca4_national_list").default(false).notNull(),
  /**
   * ILCA 6 national ranking membership.
   * null = unset (ranking falls back to the SSF name seed).
   * true/false is an admin override. Do not default to false.
   */
  ilca6NationalList: boolean("ilca6_national_list"),
  club: text("club").notNull(),
  school: text("school"),
  /** Country / nationality (e.g. Singapore, SGP) — optional */
  nationality: text("nationality"),
  /**
   * True when nationality was auto-derived from sail number prefix
   * (e.g. SGP 115 → SGP), not from import column or manual admin edit.
   */
  nationalityFromSail: boolean("nationality_from_sail")
    .default(false)
    .notNull(),
  /** Public profile photo URL (Supabase Storage or external) */
  avatarUrl: text("avatar_url"),
  bio: text("bio"),
  /** Explicit, owner-controlled public profile fields. All default to private. */
  showSchoolOnPublicProfile: boolean("show_school_on_public_profile")
    .default(false)
    .notNull(),
  showEquipmentOnPublicProfile: boolean("show_equipment_on_public_profile")
    .default(false)
    .notNull(),
  showProfilePhotoOnPublicProfile: boolean("show_profile_photo_on_public_profile")
    .default(true)
    .notNull(),
  showSocialLinksOnPublicProfile: boolean("show_social_links_on_public_profile")
    .default(false)
    .notNull(),
  showSailingMilestonesOnPublicProfile: boolean(
    "show_sailing_milestones_on_public_profile"
  )
    .default(false)
    .notNull(),
  gender: text("gender"),
  nationalSquadStatus: text("national_squad_status"),
  /**
   * SG Series Fleet membership: "Guest" | "Series" (In SG Fleet).
   * Legacy values "Gold"/"Silver" are treated as Series.
   * Ranking Gold vs Silver is derived from goldEntryDate / dropDate only.
   */
  currentFleet: text("current_fleet"),
  instagram: text("instagram"),
  /** Deprecated in UI — column retained for legacy data */
  facebook: text("facebook"),
  natSquadStatusJan25: text("nat_squad_status_jan_25"),
  natSquadStatusJul25: text("nat_squad_status_jul_25"),
  natSquadStatusJan26: text("nat_squad_status_jan_26"),
  natSquadStatusJul26: text("nat_squad_status_jul_26"),
  natSquadStatusJan27: text("nat_squad_status_jan_27"),
  natSquadStatusJul27: text("nat_squad_status_jul_27"),
  histRankingJun24: integer("hist_ranking_jun_24"),
  histRankingDec24: integer("hist_ranking_dec_24"),
  histRankingJun25: integer("hist_ranking_jun_25"),
  histRankingDec25: integer("hist_ranking_dec_25"),
  histRankingJun26: integer("hist_ranking_jun_26"),
  histRankingDec26: integer("hist_ranking_dec_26"),
  /**
   * Overseas representation years — text so multiple years are allowed
   * e.g. "2023, 2025". Migrated from single integer columns.
   */
  worlds: text("worlds_represented_year"),
  european: text("european_represented_year"),
  asian: text("asian_represented_year"),
  seaGames: text("sea_games_represented_year"),
  dob: date("dob"),
  weight: integer("weight"),
  goldEntryDate: date("gold_entry_date"),
  silverEntryDate: date("silver_entry_date"),
  dropDate: date("drop_date"),
  isPublicWeight: boolean("is_public_weight").default(false).notNull(),
  isPublicDob: boolean("is_public_dob").default(false).notNull(),
  isPublicEquipment: boolean("is_public_equipment").default(false).notNull(),
  /** Current Optimist (or primary) equipment — owner-editable */
  hullBrand: text("hull_brand"),
  sailMake: text("sail_make"),
  foilBrand: text("foil_brand"),
  mast: text("mast"),
  equipmentNotes: text("equipment_notes"),
  /** ILCA 4 class equipment (dual-class sailors) */
  hullBrandIlca4: text("hull_brand_ilca4"),
  sailMakeIlca4: text("sail_make_ilca4"),
  foilBrandIlca4: text("foil_brand_ilca4"),
  mastIlca4: text("mast_ilca4"),
  equipmentNotesIlca4: text("equipment_notes_ilca4"),
  /**
   * Owner-edited sailing journey highlights (JSON array).
   * [{ id, when, title, detail }] — key memories, not full results log.
   */
  sailingJourney: text("sailing_journey"),
  parentId: uuid("parent_id").references(() => profiles.id, {
    onDelete: "set null",
  }),
  /**
   * How the linked account relates to this sailor (set on claim approve).
   * parent | sailor | other — drives parent dashboard vs self-profile copy.
   */
  ownerRelation: text("owner_relation", {
    enum: ["parent", "sailor", "other"],
  }),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
},
  (table) => ({
    parentIdIdx: index("sailors_parent_id_idx").on(table.parentId),
    nameIdx: index("sailors_name_idx").on(table.name),
    sailNumberIdx: index("sailors_sail_number_idx").on(table.sailNumber),
    sailNumberIlca4Idx: index("sailors_sail_number_ilca4_idx").on(table.sailNumberIlca4),
  })
).enableRLS();

/** Coach-owned groups. Athlete membership is private and never exposed publicly. */
export const coachSquads = pgTable(
  "coach_squads",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    coachId: uuid("coach_id")
      .references(() => profiles.id, { onDelete: "cascade" })
      .notNull(),
    name: text("name").default("My squad").notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    coachIdIdx: index("coach_squads_coach_id_idx").on(table.coachId),
    coachNameUnq: unique("coach_squads_coach_name_unq").on(
      table.coachId,
      table.name
    ),
  })
).enableRLS();

export const coachSquadMembers = pgTable(
  "coach_squad_members",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    squadId: uuid("squad_id")
      .references(() => coachSquads.id, { onDelete: "cascade" })
      .notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    squadIdIdx: index("coach_squad_members_squad_id_idx").on(table.squadId),
    sailorIdIdx: index("coach_squad_members_sailor_id_idx").on(table.sailorId),
    squadSailorUnq: unique("coach_squad_members_squad_sailor_unq").on(
      table.squadId,
      table.sailorId
    ),
  })
).enableRLS();

/** Coach-owned watchlist, separate from sailors actively managed in a squad. */
export const coachFollowedSailors = pgTable(
  "coach_followed_sailors",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    coachId: uuid("coach_id")
      .references(() => profiles.id, { onDelete: "cascade" })
      .notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    coachSailorUnq: unique("coach_followed_sailors_coach_sailor_unq").on(
      table.coachId,
      table.sailorId
    ),
    sailorIdIdx: index("coach_followed_sailors_sailor_id_idx").on(table.sailorId),
  })
).enableRLS();

/**
 * Any signed-in profile can follow a sailor. Separate from the coach watchlist
 * and from parent/sailor claims.
 */
export const followedSailors = pgTable(
  "followed_sailors",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    followerProfileId: uuid("follower_profile_id")
      .references(() => profiles.id, { onDelete: "cascade" })
      .notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    followerSailorUnq: unique("followed_sailors_follower_sailor_unq").on(
      table.followerProfileId,
      table.sailorId
    ),
    sailorIdIdx: index("followed_sailors_sailor_id_idx").on(table.sailorId),
  })
).enableRLS();

/** Notes written by coach with selective sharing (coach_only vs shared). */
export const coachSailorNotes = pgTable(
  "coach_sailor_notes",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    coachId: uuid("coach_id")
      .references(() => profiles.id, { onDelete: "cascade" })
      .notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    note: text("note").notNull(),
    visibility: text("visibility", { enum: ["coach_only", "shared"] }).default("coach_only").notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    coachSailorUnq: unique("coach_sailor_notes_coach_sailor_unq").on(
      table.coachId,
      table.sailorId
    ),
    sailorIdIdx: index("coach_sailor_notes_sailor_id_idx").on(table.sailorId),
  })
).enableRLS();

/** Structured coaching history: observations, goals, and attendance with selective sharing. */
export const coachDevelopmentRecords = pgTable(
  "coach_development_records",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    coachId: uuid("coach_id").references(() => profiles.id, { onDelete: "cascade" }).notNull(),
    sailorId: uuid("sailor_id").references(() => sailors.id, { onDelete: "cascade" }).notNull(),
    type: text("type", { enum: ["observation", "goal", "attendance"] }).notNull(),
    category: text("category"),
    title: text("title").notNull(),
    detail: text("detail"),
    recordDate: date("record_date").notNull(),
    status: text("status").default("active").notNull(),
    targetDate: date("target_date"),
    visibility: text("visibility", { enum: ["coach_only", "shared"] }).default("coach_only").notNull(),
    sentiment: text("sentiment", { enum: ["strength", "focus", "neutral"] }).default("neutral").notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    coachSailorDateIdx: index("coach_development_records_coach_sailor_date_idx").on(table.coachId, table.sailorId, table.recordDate),
    sailorIdIdx: index("coach_development_records_sailor_id_idx").on(table.sailorId),
  })
).enableRLS();

/** Per-coach acknowledgement state for generated dashboard actions. */
export const coachActionReviews = pgTable(
  "coach_action_reviews",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    coachId: uuid("coach_id").references(() => profiles.id, { onDelete: "cascade" }).notNull(),
    sailorId: uuid("sailor_id").references(() => sailors.id, { onDelete: "cascade" }).notNull(),
    actionKey: text("action_key").notNull(),
    status: text("status", { enum: ["reviewed", "dismissed"] }).notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    coachActionUnq: unique("coach_action_reviews_coach_action_unq").on(table.coachId, table.actionKey),
    sailorIdIdx: index("coach_action_reviews_sailor_id_idx").on(table.sailorId),
  })
).enableRLS();

/** One sailing weekend. Class sheets in `regattas` point at it. */
export const regattaEvents = pgTable("regatta_events", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  name: text("name").notNull(),
  slug: text("slug").unique().notNull(),
  startDate: date("start_date").notNull(),
  endDate: date("end_date"),
  venue: text("venue"),
  organizer: text("organizer"),
  classes: jsonb("classes").$type<string[]>().notNull(),
  norUrl: text("nor_url"),
  registrationUrl: text("registration_url"),
  countsForRanking: boolean("counts_for_ranking").default(true).notNull(),
  isSelectionTrial: boolean("is_selection_trial").default(false).notNull(),
  /** Public calendar line: "Status / Deadline: …". Not shown as schedule notes. */
  keyDeadlines: text("key_deadlines"),
  /** Paragraph under the regatta name on the public event page. Blank uses the built-in text. */
  scheduleSummary: text("schedule_summary"),
  /** Text after "Scoring:" on the public event page. Blank uses the built-in text. */
  scoringRules: text("scoring_rules"),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}).enableRLS();

/** Durable suppression of deleted built-in calendar entries. Server access only. */
export const regattaEventDeletions = pgTable("regatta_event_deletions", {
  slug: text("slug").primaryKey().notNull(),
  deletedAt: timestamp("deleted_at", { withTimezone: true }).defaultNow().notNull(),
}).enableRLS();

/** Private crawler state; no client-role policies or grants. */
export const resultImportMonitors = pgTable("result_import_monitors", {
  eventId: uuid("event_id").primaryKey().references(() => regattaEvents.id, { onDelete: "cascade" }),
  eventUrl: text("event_url"),
  enabled: boolean("enabled").notNull().default(true),
  checkedAt: timestamp("checked_at", { withTimezone: true }),
  report: jsonb("report").$type<ResultsScan>(),
}).enableRLS();

/** Each changed extraction is retained, rather than overwriting the evidence. */
export const resultImportScans = pgTable("result_import_scans", {
  id: uuid("id").primaryKey().defaultRandom(),
  eventId: uuid("event_id").notNull().references(() => regattaEvents.id, { onDelete: "cascade" }),
  fingerprint: text("fingerprint").notNull(),
  report: jsonb("report").$type<ResultsScan>().notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
}, (table) => ({ eventFingerprint: unique().on(table.eventId, table.fingerprint) })).enableRLS();

/** Private scheduler/manual execution history, including failures and empty runs. */
export const resultMonitorRuns = pgTable("result_monitor_runs", {
  id: uuid("id").primaryKey().defaultRandom(),
  trigger: text("trigger").notNull(),
  status: text("status").notNull(),
  startedAt: timestamp("started_at", { withTimezone: true }).defaultNow().notNull(),
  finishedAt: timestamp("finished_at", { withTimezone: true }),
  checkedCount: integer("checked_count").notNull().default(0),
  failedCount: integer("failed_count").notNull().default(0),
}).enableRLS();

export const regattas = pgTable("regattas", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  name: text("name").notNull(),
  slug: text("slug").unique().notNull(),
  /** Weekend this class sheet belongs to. Null until linked. */
  eventId: uuid("event_id").references(() => regattaEvents.id, {
    onDelete: "set null",
  }),
  date: date("date").notNull(),
  totalFleetSize: integer("total_fleet_size").notNull(),
  division: text("division").default("Gold").notNull(),
  /**
   * Number of individual races in this regatta (for sailor race-log observations).
   * Optional until set by admin.
   */
  raceCount: integer("race_count"),
  /** Geography NOC-style code (e.g. SGP, MAS, THA) for multi-geo filtering */
  geography: text("geography").default("SGP").notNull(),
  /** Boat class tag (e.g. Optimist, ILCA 6) */
  boatClass: text("boat_class").default("Optimist").notNull(),
  /** Whether this class sheet scores individual people or a crewed boat entry. */
  entryType: text("entry_type", { enum: ["individual", "crew"] })
    .default("individual")
    .notNull(),
  /** Published entry roster bounds; 29er is 2–2. */
  minParticipants: integer("min_participants").default(1).notNull(),
  maxParticipants: integer("max_participants").default(1).notNull(),
  /**
   * When false, event is logbook-only (e.g. overseas / training) and is
   * excluded from Best 3 of 5 series rankings.
   */
  countsForRanking: boolean("counts_for_ranking").default(true).notNull(),
  /**
   * When set, admin has dismissed or promoted a non-ranking (owner) suggestion.
   * Personal logbook entries (slug log-*) with NULL + countsForRanking=false
   * remain in the admin Suggestions queue; admin-created sheets do not.
   */
  reviewedAt: timestamp("reviewed_at", { withTimezone: true }),
  /** Host venue / sailing club (e.g. National Sailing Centre, Changi Sailing Club) */
  venue: text("venue"),
  /** Multi-day regatta conclusion date (YYYY-MM-DD) */
  endDate: date("end_date"),
  /** Notice of Race / Sailing Instructions PDF URL */
  norUrl: text("nor_url"),
  /** Official entry registration portal URL */
  registrationUrl: text("registration_url"),
  /** Organiser-published final results URL, separate from the Notice of Race. */
  officialResultsUrl: text("official_results_url"),
  /** Human-readable title for the organiser-published result source. */
  officialResultsSourceName: text("official_results_source_name"),
  /** Highlights official Asian Games / Perth Camp / Worlds selection trials */
  isSelectionTrial: boolean("is_selection_trial").default(false).notNull(),
  /** Catalog id from selection events, set on the class sheet. */
  selectionEventId: text("selection_event_id"),
  /** Organizing authority (e.g. Singapore Sailing Federation) */
  organizer: text("organizer"),
  /** Schedule details, tide timings, or logistics notes */
  scheduleNotes: text("schedule_notes"),
  /** Lifecycle state: draft | in_review | published | archived */
  status: text("status", {
    enum: ["draft", "in_review", "published", "archived"],
  })
    .default("draft")
    .notNull(),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
}).enableRLS();

/**
 * Public editorial content. Only published rows cross the public query boundary;
 * author/reviewer identity and draft state remain private workflow data.
 */
export const newsArticles = pgTable(
  "news_articles",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    slug: text("slug").unique().notNull(),
    status: text("status", {
      enum: ["draft", "in_review", "published", "archived"],
    })
      .default("draft")
      .notNull(),
    kind: text("kind", {
      enum: [
        "result_report",
        "correction",
        "class_announcement",
        "product_update",
        "partner_update",
      ],
    })
      .default("product_update")
      .notNull(),
    title: text("title").notNull(),
    summary: text("summary").notNull(),
    body: text("body").notNull(),
    authorDisplayName: text("author_display_name").default("SailorPath").notNull(),
    reviewedBy: uuid("reviewed_by").references(() => profiles.id, {
      onDelete: "set null",
    }),
    reviewedAt: timestamp("reviewed_at", { withTimezone: true }),
    publishedAt: timestamp("published_at", { withTimezone: true }),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
    relatedEventId: uuid("related_event_id").references(() => regattaEvents.id, {
      onDelete: "set null",
    }),
    relatedRegattaId: uuid("related_regatta_id").references(() => regattas.id, {
      onDelete: "set null",
    }),
    relatedClass: text("related_class"),
    relatedRegion: text("related_region"),
    relatedSailorId: uuid("related_sailor_id").references(() => sailors.id, {
      onDelete: "set null",
    }),
    sourceUrl: text("source_url"),
    sourceLabel: text("source_label"),
    tags: jsonb("tags").$type<string[]>().default([]).notNull(),
  },
  (table) => ({
    publicationIdx: index("news_articles_publication_idx").on(
      table.status,
      table.publishedAt
    ),
    relatedEventIdx: index("news_articles_related_event_idx").on(table.relatedEventId),
    relatedRegattaIdx: index("news_articles_related_regatta_idx").on(
      table.relatedRegattaId
    ),
  })
).enableRLS();

/**
 * Published regatta rows for API roles. securityInvoker keeps
 * regattas_public_read in force. Replacing this view without that option
 * clears it on Postgres 15+.
 */
export const publishedRegattas = pgView("published_regattas")
  .with({ securityInvoker: true })
  .as((qb) =>
    qb.select().from(regattas).where(eq(regattas.status, "published"))
  );

export const regattaResults = pgTable(
  "regatta_results",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    /** Organiser-published boat-entry label; may contain more than one sailor. */
    entryLabel: text("entry_label"),
    /** Sail / boat number used for this entry, separate from an athlete profile. */
    entrySailNumber: text("entry_sail_number"),
    /** Board number used for this entry, separate from an athlete profile. */
    entryBoardNumber: text("entry_board_number"),
    /** Snapshot from the regatta sheet; participant rows are the source of truth. */
    entryType: text("entry_type", { enum: ["individual", "crew"] })
      .default("individual")
      .notNull(),
    regattaId: uuid("regatta_id")
      .references(() => regattas.id, { onDelete: "cascade" })
      .notNull(),
    rank: integer("rank").notNull(),
    /**
     * Race nett points (optional). May be null when only ranking points apply
     * (e.g. overseas commitment / DNS with standing-based score).
     */
    nettScore: real("nett_score"),
    /** Gross / total points before discards (optional; from Excel "Total" / "Total Score") */
    totalScore: real("total_score"),
    /**
     * Did not start / did not compete — default score is usually fleet size + 1.
     * Stored so admins can edit the points later.
     */
    isDns: boolean("is_dns").default(false).notNull(),
    /**
     * Score adjusted for SSF-supported overseas commitment (missed ranking regatta).
     * Points are typically set to the sailor’s standing before the trip (editable).
     */
    isOverseasCommitment: boolean("is_overseas_commitment")
      .default(false)
      .notNull(),
    /**
     * Denormalized from sailor at import/sync time for result-level filters
     * (M / F). Source of truth remains sailors.gender.
     */
    gender: text("gender"),
    /**
     * Birth year denormalized from sailor DOB for result-level age buckets.
     * Source of truth remains sailors.dob.
     */
    birthYear: integer("birth_year"),
    /**
     * Denormalized NOC nationality from sailor profile (e.g. SGP).
     * Source of truth remains sailors.nationality.
     */
    nationality: text("nationality"),
    /** Official evidence file URL (PDF or photo in Supabase Storage) */
    evidenceUrl: text("evidence_url"),
    /** Original filename of uploaded evidence document */
    evidenceName: text("evidence_name"),
    /** Type of evidence attached: pdf | image | link */
    evidenceType: text("evidence_type", { enum: ["pdf", "image", "link"] }),
    /** Official online results URL (e.g. Manage2Sail, HalSail, club website) */
    officialUrl: text("official_url"),
    /** Optional notes or division context submitted with evidence */
    evidenceNotes: text("evidence_notes"),
    /**
     * Verification status:
     * - self_reported: logged without official evidence file/link
     * - pending_review: evidence attached, awaiting admin verification
     * - verified: confirmed by platform admin or verified club feed
     * - rejected: rejected upon review
     */
    verificationStatus: text("verification_status", {
      enum: ["self_reported", "pending_review", "verified", "rejected"],
    })
      .default("self_reported")
      .notNull(),
    verifiedAt: timestamp("verified_at", { withTimezone: true }),
    verifiedBy: uuid("verified_by").references(() => profiles.id, {
      onDelete: "set null",
    }),
    createdAt: timestamp("created_at").defaultNow().notNull(),
    updatedAt: timestamp("updated_at").defaultNow().notNull(),
  },
  (table) => ({
    unq: unique().on(table.sailorId, table.regattaId),
    regattaIdIdx: index("regatta_results_regatta_id_idx").on(table.regattaId),
    verificationStatusIdx: index("regatta_results_verification_status_idx").on(
      table.verificationStatus
    ),
  })
).enableRLS();

/**
 * People who sailed a scored boat entry. One result owns one score/race set;
 * individual profiles are linked here instead of making synthetic team sailors.
 */
export const regattaResultParticipants = pgTable(
  "regatta_result_participants",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    regattaResultId: uuid("regatta_result_id")
      .references(() => regattaResults.id, { onDelete: "cascade" })
      .notNull(),
    /** Nullable only while a historical / import identity still needs review. */
    sailorId: uuid("sailor_id").references(() => sailors.id, {
      onDelete: "set null",
    }),
    sourceName: text("source_name").notNull(),
    displayOrder: integer("display_order").notNull(),
    role: text("role", {
      enum: ["solo", "helm", "crew", "member", "unknown"],
    })
      .default("unknown")
      .notNull(),
    matchStatus: text("match_status", {
      enum: ["matched", "needs_review", "unresolved"],
    })
      .default("matched")
      .notNull(),
    /** Explicit future ranking policy; crew rows default to false. */
    rankingCredit: boolean("ranking_credit").default(false).notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    resultOrderUnq: unique("regatta_result_participants_result_order_unq").on(
      table.regattaResultId,
      table.displayOrder
    ),
    sailorResultIdx: index("regatta_result_participants_sailor_result_idx").on(
      table.sailorId,
      table.regattaResultId
    ),
    resultIdx: index("regatta_result_participants_result_idx").on(
      table.regattaResultId,
      table.displayOrder
    ),
  })
).enableRLS();

/** Official race scores published by the event organiser. */
export const regattaRaceResults = pgTable(
  "regatta_race_results",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    regattaResultId: uuid("regatta_result_id")
      .references(() => regattaResults.id, { onDelete: "cascade" })
      .notNull(),
    raceNumber: integer("race_number").notNull(),
    score: real("score").notNull(),
    scoringCode: text("scoring_code"),
    discarded: boolean("discarded").default(false).notNull(),
    rawValue: text("raw_value").notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    unq: unique().on(table.regattaResultId, table.raceNumber),
  })
).enableRLS();

/**
 * Auditable event ledger for the Asian Optimist Index.
 *
 * This is deliberately separate from the Singapore fleet-ranking tables. It
 * records both first-party SailorPath regattas and externally verified Asian
 * results without making an overseas result count for a local ranking.
 */
export const asianOptimistIndexEvents = pgTable(
  "asian_optimist_index_events",
  {
    /** Stable, human-readable import key; for example `sysc-2026-gold`. */
    id: text("id").primaryKey().notNull(),
    name: text("name").notNull(),
    indexRole: text("index_role", {
      enum: ["championship_anchor", "championship", "regional_qualifier", "national_championship"],
    }).notNull(),
    sourceKind: text("source_kind", {
      enum: ["official_result", "sailorpath_regatta"],
    }).notNull(),
    hostCountry: text("host_country").notNull(),
    hostNoc: text("host_noc"),
    startDate: date("start_date").notNull(),
    endDate: date("end_date").notNull(),
    venue: text("venue"),
    /** Organiser-hosted result or evidence URL shown on the public ledger. */
    officialResultsUrl: text("official_results_url").notNull(),
    officialResultsSourceName: text("official_results_source_name").notNull(),
    /** Present only when this source is read directly from SailorPath tables. */
    sailorpathRegattaSlug: text("sailorpath_regatta_slug"),
    regattaSlugs: text("regatta_slugs").array().default(sql`'{}'::text[]`).notNull(),
    resultStatus: text("result_status", {
      enum: ["verified", "awaiting_final", "scheduled"],
    })
      .default("awaiting_final")
      .notNull(),
    fleetSize: integer("fleet_size"),
    raceCount: integer("race_count"),
    discardCount: integer("discard_count"),
    isEligible: boolean("is_eligible").default(true).notNull(),
    grade: integer("grade"),
    shortName: text("short_name"),
    isWorlds: boolean("is_worlds").default(false).notNull(),
    verifiedMnas: integer("verified_mnas"),
    notes: text("notes"),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    seasonDateIdx: index("asian_optimist_index_events_season_date_idx").on(
      table.indexRole,
      table.startDate
    ),
    sailorpathRegattaIdx: index("asian_optimist_index_events_regatta_idx").on(
      table.sailorpathRegattaSlug
    ),
  })
).enableRLS();

/**
 * A conservative cross-event identity used only by the Index.
 *
 * `sailorId` is nullable: an overseas official result must remain visible even
 * before it can be safely matched to a SailorPath profile. Imports use exact
 * normalized name + NOC matching only; sail number by itself never merges two
 * young sailors.
 */
export const asianOptimistIndexSailors = pgTable(
  "asian_optimist_index_sailors",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    identityKey: text("identity_key").unique().notNull(),
    canonicalName: text("canonical_name").notNull(),
    nationality: text("nationality"),
    latestSailNumber: text("latest_sail_number"),
    gender: text("gender"),
    birthYear: integer("birth_year"),
    sailorId: uuid("sailor_id").references(() => sailors.id, {
      onDelete: "set null",
    }),
    matchStatus: text("match_status", {
      enum: ["matched", "unmatched", "needs_review"],
    })
      .default("unmatched")
      .notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    sailorIdIdx: index("asian_optimist_index_sailors_sailor_idx").on(table.sailorId),
    nationalityNameIdx: index("asian_optimist_index_sailors_name_noc_idx").on(
      table.nationality,
      table.canonicalName
    ),
  })
).enableRLS();

/**
 * Conservative cross-profile candidates identified during Index imports.
 * A row is an auditable review prompt only: resolving it must be an explicit
 * admin decision, never an automatic merger of young sailor records.
 */
export const asianOptimistIndexDuplicateReviews = pgTable(
  "asian_optimist_index_duplicate_reviews",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    indexSailorId: uuid("index_sailor_id")
      .references(() => asianOptimistIndexSailors.id, { onDelete: "cascade" })
      .notNull(),
    candidateSailorId: uuid("candidate_sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    confidence: text("confidence", { enum: ["high", "review"] }).notNull(),
    reason: text("reason").notNull(),
    status: text("status", {
      enum: ["open", "dismissed", "resolved"],
    })
      .default("open")
      .notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    indexCandidateUnq: unique("asian_optimist_index_duplicate_reviews_unq").on(
      table.indexSailorId,
      table.candidateSailorId
    ),
    statusIdx: index("asian_optimist_index_duplicate_reviews_status_idx").on(
      table.status,
      table.confidence
    ),
    candidateIdx: index("asian_optimist_index_duplicate_reviews_candidate_idx").on(
      table.candidateSailorId
    ),
  })
).enableRLS();

/**
 * One verified event classification for one Index identity.
 * `raceScores` is an ordered JSON array of the organiser's raw race tokens.
 * It retains penalties and parenthesised discard markers for audit; Index
 * scoring uses the official overall rank rather than recalculating an event score.
 */
export const asianOptimistIndexResults = pgTable(
  "asian_optimist_index_results",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    eventId: text("event_id")
      .references(() => asianOptimistIndexEvents.id, { onDelete: "cascade" })
      .notNull(),
    indexSailorId: uuid("index_sailor_id")
      .references(() => asianOptimistIndexSailors.id, { onDelete: "cascade" })
      .notNull(),
    sourceRank: integer("source_rank").notNull(),
    sourceName: text("source_name").notNull(),
    sourceSailNumber: text("source_sail_number").notNull(),
    sourceNationality: text("source_nationality"),
    sourceGender: text("source_gender"),
    sourceBirthYear: integer("source_birth_year"),
    totalScore: real("total_score"),
    nettScore: real("nett_score"),
    raceScores: jsonb("race_scores").$type<JsonValue>(),
    sourcePage: integer("source_page"),
    verificationStatus: text("verification_status", {
      enum: ["verified", "pending_review", "rejected"],
    })
      .default("pending_review")
      .notNull(),
    createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
  },
  (table) => ({
    eventSailorUnq: unique("asian_optimist_index_results_event_sailor_unq").on(
      table.eventId,
      table.indexSailorId
    ),
    eventRankIdx: index("asian_optimist_index_results_event_rank_idx").on(
      table.eventId,
      table.sourceRank
    ),
    sailorIdx: index("asian_optimist_index_results_sailor_idx").on(table.indexSailorId),
  })
).enableRLS();

export const sailorAliases = pgTable(
  "sailor_aliases",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    aliasName: text("alias_name").unique().notNull(),
    createdAt: timestamp("created_at").defaultNow().notNull(),
  },
  (table) => ({
    sailorIdIdx: index("sailor_aliases_sailor_id_idx").on(table.sailorId),
  })
).enableRLS();

/** Parent/sailor requests to claim a public athlete profile */
export const sailorClaims = pgTable("sailor_claims", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  sailorId: uuid("sailor_id")
    .references(() => sailors.id, { onDelete: "cascade" })
    .notNull(),
  requesterId: uuid("requester_id")
    .references(() => profiles.id, { onDelete: "cascade" })
    .notNull(),
  status: text("status", {
    enum: ["pending", "approved", "rejected"],
  })
    .default("pending")
    .notNull(),
  /** Structured relation from claim form: parent | sailor | other */
  relation: text("relation", {
    enum: ["parent", "sailor", "other"],
  }),
  /** How the claimant heard about SailorPath */
  heardAbout: text("heard_about"),
  /** user = claimant submitted it; admin = superadmin invited this account */
  source: text("source", { enum: ["user", "admin"] })
    .default("user")
    .notNull(),
  note: text("note"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
}).enableRLS();

/**
 * Race-by-race observations (owner / parent).
 * Private by default — only visible when isPrivate=false or viewer is owner.
 */
export const raceObservations = pgTable(
  "race_observations",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    sailorId: uuid("sailor_id")
      .references(() => sailors.id, { onDelete: "cascade" })
      .notNull(),
    regattaId: uuid("regatta_id")
      .references(() => regattas.id, { onDelete: "cascade" })
      .notNull(),
    raceNumber: integer("race_number").notNull(),
    position: integer("position"),
    wind: text("wind"),
    note: text("note"),
    isPrivate: boolean("is_private").default(true).notNull(),
    createdAt: timestamp("created_at").defaultNow().notNull(),
    updatedAt: timestamp("updated_at").defaultNow().notNull(),
  },
  (table) => ({
    unq: unique().on(table.sailorId, table.regattaId, table.raceNumber),
  })
).enableRLS();

/**
 * Equipment change log — optional dated snapshots (legacy; prefer equipment_items).
 */
export const equipmentLogs = pgTable("equipment_logs", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  sailorId: uuid("sailor_id")
    .references(() => sailors.id, { onDelete: "cascade" })
    .notNull(),
  effectiveDate: date("effective_date").notNull(),
  hullBrand: text("hull_brand"),
  sailMake: text("sail_make"),
  foilBrand: text("foil_brand"),
  mast: text("mast"),
  notes: text("notes"),
  regattaId: uuid("regatta_id").references(() => regattas.id, {
    onDelete: "set null",
  }),
  createdAt: timestamp("created_at").defaultNow().notNull(),
}).enableRLS();

/**
 * Multi-item equipment inventory (Optimist / ILCA 4).
 */
export const equipmentItems = pgTable("equipment_items", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  sailorId: uuid("sailor_id")
    .references(() => sailors.id, { onDelete: "cascade" })
    .notNull(),
  boatClass: text("boat_class", {
    enum: ["optimist", "ilca4", "other"],
  })
    .default("optimist")
    .notNull(),
  category: text("category", {
    enum: [
      "hull",
      "sail",
      "mast",
      "boom",
      "sprit",
      "daggerboard",
      "rudder",
      "other",
    ],
  }).notNull(),
  brand: text("brand"),
  model: text("model"),
  label: text("label"),
  status: text("status", {
    enum: ["active", "backup", "retired"],
  })
    .default("active")
    .notNull(),
  condition: text("condition", {
    enum: ["new", "good", "fair", "worn", "replace_soon"],
  })
    .default("good")
    .notNull(),
  isPrimary: boolean("is_primary").default(false).notNull(),
  /** Comma-separated tags: racing,training,spare,overseas */
  tags: text("tags"),
  /** Sail primary wind band: light | medium | heavy */
  windRange: text("wind_range"),
  acquiredOn: date("acquired_on"),
  retiredOn: date("retired_on"),
  useCount: integer("use_count").default(0).notNull(),
  lastUsedOn: date("last_used_on"),
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
}).enableRLS();

/**
 * Private parent notes on a linked sailor (owner only).
 */
export const parentNotes = pgTable("parent_notes", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  sailorId: uuid("sailor_id")
    .references(() => sailors.id, { onDelete: "cascade" })
    .notNull(),
  authorUserId: uuid("author_user_id")
    .references(() => profiles.id, { onDelete: "cascade" })
    .notNull(),
  body: text("body").notNull(),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
}).enableRLS();

/** Individual session/use events for equipment items */
export const equipmentUsages = pgTable("equipment_usages", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  equipmentItemId: uuid("equipment_item_id")
    .references(() => equipmentItems.id, { onDelete: "cascade" })
    .notNull(),
  sailorId: uuid("sailor_id")
    .references(() => sailors.id, { onDelete: "cascade" })
    .notNull(),
  usedOn: date("used_on").notNull(),
  regattaId: uuid("regatta_id").references(() => regattas.id, {
    onDelete: "set null",
  }),
  /** regatta | training | manual | import */
  source: text("source", {
    enum: ["manual", "regatta", "import", "training"],
  })
    .default("manual")
    .notNull(),
  /** Session wind: light | medium | heavy */
  wind: text("wind"),
  note: text("note"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
}).enableRLS();

/** User-submitted support / help requests */
export const supportMessages = pgTable("support_messages", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  userId: uuid("user_id").references(() => profiles.id, {
    onDelete: "set null",
  }),
  email: text("email").notNull(),
  name: text("name"),
  topic: text("topic"),
  body: text("body").notNull(),
  pageUrl: text("page_url"),
  status: text("status", {
    enum: ["new", "read", "resolved"],
  })
    .default("new")
    .notNull(),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
}).enableRLS();

/** Server-only support correspondence and provider acceptance history. */
export const supportDeliveries = pgTable("support_deliveries", {
  id: uuid("id").primaryKey().notNull(),
  messageId: uuid("message_id").notNull().references(() => supportMessages.id, { onDelete: "cascade" }),
  kind: text("kind", { enum: ["acknowledgement", "reply"] }).notNull(),
  recipient: text("recipient").notNull(),
  replyTo: text("reply_to"),
  subject: text("subject").notNull(),
  body: text("body").notNull(),
  status: text("status", { enum: ["sending", "sent", "failed", "skipped"] }).notNull(),
  actorUserId: uuid("actor_user_id").references(() => profiles.id, { onDelete: "set null" }),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}).enableRLS();

/**
 * Privacy-light product usage events (page views, key actions).
 * No free-text PII — path + event type + optional role/session only.
 */
export const usageEvents = pgTable(
  "usage_events",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    /** e.g. page_view, ranking_view, profile_view, import, claim, support */
    eventType: text("event_type").notNull(),
    /** Pathname only, e.g. /sg/optimist/gold — no query strings with tokens */
    path: text("path"),
    /** Optional coarse role if known: public | sailor | parent | coach | superadmin */
    role: text("role"),
    /** Anonymous browser session id (client-generated UUID) */
    sessionId: text("session_id"),
    /** Optional JSON string for small meta (fleet, period) — no emails/names */
    meta: text("meta"),
    createdAt: timestamp("created_at").defaultNow().notNull(),
  },
  (table) => ({
    createdTypeIdx: index("usage_events_created_type_idx").on(
      table.createdAt,
      table.eventType
    ),
  })
).enableRLS();

/**
 * Admin/data audit trail — may include sailor names (superadmin UI only).
 * Distinct from privacy-light usage_events.
 */
export const adminChangeLog = pgTable("admin_change_log", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  actorUserId: uuid("actor_user_id").references(() => profiles.id, {
    onDelete: "set null",
  }),
  actorEmail: text("actor_email"),
  action: text("action").notNull(),
  entityType: text("entity_type").notNull(),
  entityId: uuid("entity_id"),
  entityLabel: text("entity_label"),
  summary: text("summary").notNull(),
  details: jsonb("details").$type<JsonValue>(),
  source: text("source"),
}).enableRLS();

/**
 * Singapore WingFoil Regatta events, rankings, and scorecards.
 * Shared across admin.sailorpath.com and sailorpath.com.
 */
export const wingfoilRegattas = pgTable("wingfoil_regattas", {
  id: text("id").primaryKey().notNull(),
  /** Lifecycle state: draft | in_review | published | archived */
  status: text("status", {
    enum: ["draft", "in_review", "published", "archived"],
  })
    .default("published")
    .notNull(),
  data: jsonb("data").notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true })
    .defaultNow()
    .notNull(),
}).enableRLS();

/**
 * Singapore Techno 293 Regatta events, rankings, and scorecards.
 * Shared across admin.sailorpath.com and sailorpath.com.
 */
export const techno293Regattas = pgTable("techno293_regattas", {
  id: text("id").primaryKey().notNull(),
  /** Lifecycle state: draft | in_review | published | archived */
  status: text("status", {
    enum: ["draft", "in_review", "published", "archived"],
  })
    .default("published")
    .notNull(),
  data: jsonb("data").notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true })
    .defaultNow()
    .notNull(),
}).enableRLS();

/**
 * Superadmin-only frozen baseline snapshots of Gold form & 30 Jun 2027
 * National Ranking projections for retrospective accuracy review.
 */
export const adminGoldPredictionSnapshots = pgTable(
  "admin_gold_prediction_snapshots",
  {
    id: uuid("id").primaryKey().defaultRandom().notNull(),
    label: text("label").notNull(),
    baselineDate: date("baseline_date").notNull(),
    targetDate: date("target_date").default("2027-06-30").notNull(),
    scope: text("scope").default("sg_ranking").notNull(),
    summary: jsonb("summary").$type<JsonValue>().notNull(),
    createdBy: uuid("created_by").references(() => profiles.id, {
      onDelete: "set null",
    }),
    createdAt: timestamp("created_at", { withTimezone: true })
      .defaultNow()
      .notNull(),
  },
).enableRLS();

// Private diary tables. Never include in public result/profile queries.
// Migration additionally owns client grant revocations and update guards.
import { check as diaryCheck, foreignKey as diaryFK, primaryKey as diaryPK, smallint as diarySmallint, uniqueIndex as diaryUniqueIndex, varchar as diaryVarchar } from "drizzle-orm/pg-core";
export const privateLogbooks = pgTable("private_logbooks", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  ownerProfileId: uuid("owner_profile_id").notNull().references(() => profiles.id, { onDelete: "cascade" }),
  subjectKind: text("subject_kind", { enum: ["self", "dependent"] }).default("self").notNull(),
  title: diaryVarchar("title", { length: 120 }).default("My logbook").notNull(),
  subjectLabel: diaryVarchar("subject_label", { length: 120 }),
  connectedSailorId: uuid("connected_sailor_id").references(() => sailors.id, { onDelete: "set null" }),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}, (t) => [
  diaryUniqueIndex("private_logbooks_one_self_per_owner").on(t.ownerProfileId).where(sql`${t.subjectKind} = 'self'`),
  index("private_logbooks_owner_idx").on(t.ownerProfileId, t.createdAt, t.id),
  index("private_logbooks_connected_sailor_idx").on(t.connectedSailorId).where(sql`${t.connectedSailorId} is not null`),
  diaryCheck("private_logbooks_subject_kind_check", sql`${t.subjectKind} in ('self','dependent')`),
  diaryCheck("private_logbooks_title_check", sql`${t.title} ~ '[^[:space:]]'`),
  diaryCheck("private_logbooks_subject_label_check", sql`${t.subjectLabel} is null or ${t.subjectLabel} ~ '[^[:space:]]'`),
  diaryCheck("private_logbooks_dependent_check", sql`${t.subjectKind} <> 'dependent' or ${t.subjectLabel} is not null`),
]).enableRLS();
export const sailingSessions = pgTable("sailing_sessions", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  logbookId: uuid("logbook_id").notNull().references(() => privateLogbooks.id, { onDelete: "cascade" }),
  status: text("status", { enum: ["draft", "saved"] }).default("draft").notNull(),
  revision: integer("revision").default(1).notNull(),
  createRequestId: uuid("create_request_id").notNull(),
  createPayloadHash: diaryVarchar("create_payload_hash", { length: 64 }).notNull(),
  sessionDate: date("session_date"),
  sessionTimezone: diaryVarchar("session_timezone", { length: 100 }).notNull(),
  sessionType: text("session_type", { enum: ["training", "racing", "recreational"] }),
  durationMinutes: integer("duration_minutes"),
  classKey: diaryVarchar("class_key", { length: 64 }),
  locationLabel: diaryVarchar("location_label", { length: 160 }),
  windBand: text("wind_band", { enum: ["light", "medium", "strong"] }),
  seaState: text("sea_state", { enum: ["flat", "choppy", "rough"] }),
  currentStrength: text("current_strength", { enum: ["none", "weak", "moderate", "strong"] }),
  whatHappened: diaryVarchar("what_happened", { length: 4000 }),
  whatWentWell: diaryVarchar("what_went_well", { length: 4000 }),
  whatToImprove: diaryVarchar("what_to_improve", { length: 4000 }),
  nextAction: diaryVarchar("next_action", { length: 500 }),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}, (t) => [
  unique("sailing_sessions_create_request_unq").on(t.logbookId, t.createRequestId),
  unique("sailing_sessions_id_logbook_unq").on(t.id, t.logbookId),
  index("sailing_sessions_logbook_date_idx").on(t.logbookId, t.sessionDate.desc(), t.createdAt.desc(), t.id.desc()).where(sql`${t.status} = 'saved'`),
  index("sailing_sessions_logbook_drafts_idx").on(t.logbookId, t.updatedAt.desc(), t.id.desc()).where(sql`${t.status} = 'draft'`),
  index("sailing_sessions_logbook_class_date_idx").on(t.logbookId, t.classKey, t.sessionDate.desc()).where(sql`${t.status} = 'saved' and ${t.classKey} is not null`),
  diaryCheck("sailing_sessions_status_check", sql`${t.status} in ('draft','saved')`),
  diaryCheck("sailing_sessions_revision_check", sql`${t.revision} >= 1`),
  diaryCheck("sailing_sessions_create_payload_hash_check", sql`${t.createPayloadHash} ~ '^[0-9a-f]{64}$'`),
  diaryCheck("sailing_sessions_session_timezone_check", sql`${t.sessionTimezone} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_session_type_check", sql`${t.sessionType} in ('training','racing','recreational')`),
  diaryCheck("sailing_sessions_duration_minutes_check", sql`${t.durationMinutes} is null or ${t.durationMinutes} between 1 and 1440`),
  diaryCheck("sailing_sessions_class_key_check", sql`${t.classKey} is null or ${t.classKey} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_location_label_check", sql`${t.locationLabel} is null or ${t.locationLabel} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_wind_band_check", sql`${t.windBand} in ('light','medium','strong')`),
  diaryCheck("sailing_sessions_sea_state_check", sql`${t.seaState} in ('flat','choppy','rough')`),
  diaryCheck("sailing_sessions_current_strength_check", sql`${t.currentStrength} in ('none','weak','moderate','strong')`),
  diaryCheck("sailing_sessions_what_happened_check", sql`${t.whatHappened} is null or ${t.whatHappened} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_what_went_well_check", sql`${t.whatWentWell} is null or ${t.whatWentWell} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_what_to_improve_check", sql`${t.whatToImprove} is null or ${t.whatToImprove} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_next_action_check", sql`${t.nextAction} is null or ${t.nextAction} ~ '[^[:space:]]'`),
  diaryCheck("sailing_sessions_saved_minimum", sql`${t.status} = 'draft' or (${t.sessionDate} is not null and ${t.sessionType} is not null and ${t.whatHappened} is not null)`),
]).enableRLS();
export const sailingSessionFocusTags = pgTable("sailing_session_focus_tags", {
  sessionId: uuid("session_id").notNull(), logbookId: uuid("logbook_id").notNull(),
  slot: diarySmallint("slot").notNull(),
  focusTag: text("focus_tag", { enum: ["starts", "upwind", "downwind", "handling", "tactics", "rules", "setup", "other"] }).notNull(),
}, (t) => [
  diaryPK({ columns: [t.sessionId, t.focusTag] }), unique().on(t.sessionId, t.slot),
  diaryFK({ columns: [t.sessionId, t.logbookId], foreignColumns: [sailingSessions.id, sailingSessions.logbookId] }).onDelete("cascade"),
  index("sailing_session_focus_tags_filter_idx").on(t.logbookId, t.focusTag, t.sessionId),
  diaryCheck("sailing_session_focus_tags_slot_check", sql`${t.slot} between 1 and 3`),
  diaryCheck("sailing_session_focus_tags_focus_tag_check", sql`${t.focusTag} in ('starts','upwind','downwind','handling','tactics','rules','setup','other')`),
]).enableRLS();
export const sailingSessionResultLinks = pgTable("sailing_session_result_links", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  sessionId: uuid("session_id").notNull(), logbookId: uuid("logbook_id").notNull(),
  linkKind: text("link_kind", { enum: ["sheet_context", "personal_result"] }).notNull(),
  regattaId: uuid("regatta_id").references(() => regattas.id, { onDelete: "set null" }),
  regattaResultId: uuid("regatta_result_id").references(() => regattaResults.id, { onDelete: "set null" }),
  linkedSailorId: uuid("linked_sailor_id").references(() => sailors.id, { onDelete: "set null" }),
  participantId: uuid("participant_id").references(() => regattaResultParticipants.id, { onDelete: "set null" }),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
}, (t) => [
  diaryFK({ columns: [t.sessionId, t.logbookId], foreignColumns: [sailingSessions.id, sailingSessions.logbookId] }).onDelete("cascade"),
  diaryUniqueIndex("sailing_session_result_links_sheet_unq").on(t.sessionId, t.regattaId).where(sql`${t.linkKind} = 'sheet_context' and ${t.regattaId} is not null`),
  diaryUniqueIndex("sailing_session_result_links_result_unq").on(t.sessionId, t.regattaResultId).where(sql`${t.linkKind} = 'personal_result' and ${t.regattaResultId} is not null`),
  index("sailing_session_result_links_session_idx").on(t.sessionId, t.logbookId, t.createdAt, t.id),
  index("sailing_session_result_links_regatta_idx").on(t.regattaId).where(sql`${t.regattaId} is not null`),
  index("sailing_session_result_links_result_idx").on(t.regattaResultId).where(sql`${t.regattaResultId} is not null`),
  index("sailing_session_result_links_sailor_idx").on(t.linkedSailorId).where(sql`${t.linkedSailorId} is not null`),
  index("sailing_session_result_links_participant_idx").on(t.participantId).where(sql`${t.participantId} is not null`),
  diaryCheck("sailing_session_result_links_link_kind_check", sql`${t.linkKind} in ('sheet_context','personal_result')`),
  diaryCheck("sailing_session_result_links_context_check", sql`${t.linkKind} <> 'sheet_context' or (${t.regattaResultId} is null and ${t.linkedSailorId} is null and ${t.participantId} is null)`),
]).enableRLS();
export const sailingSessionPersonalResults = pgTable("sailing_session_personal_results", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  sessionId: uuid("session_id").unique().notNull(), logbookId: uuid("logbook_id").notNull(),
  provenance: text("provenance", { enum: ["self_reported"] }).default("self_reported").notNull(),
  label: diaryVarchar("label", { length: 120 }), finishPosition: integer("finish_position").notNull(), fleetSize: integer("fleet_size"),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}, (t) => [
  diaryFK({ columns: [t.sessionId, t.logbookId], foreignColumns: [sailingSessions.id, sailingSessions.logbookId] }).onDelete("cascade"),
  diaryCheck("sailing_session_personal_results_provenance_check", sql`${t.provenance} = 'self_reported'`),
  diaryCheck("sailing_session_personal_results_label_check", sql`${t.label} is null or ${t.label} ~ '[^[:space:]]'`),
  diaryCheck("sailing_session_personal_results_finish_position_check", sql`${t.finishPosition} >= 1`),
  diaryCheck("sailing_session_personal_results_fleet_size_check", sql`${t.fleetSize} is null or ${t.fleetSize} >= 1`),
  diaryCheck("sailing_session_personal_results_finish_fleet_check", sql`${t.fleetSize} is null or ${t.finishPosition} <= ${t.fleetSize}`),
]).enableRLS();

/** Private superadmin athlete pathway planner (Optimist -> Olympics). */
export const adminPathwayPlans = pgTable("admin_pathway_plans", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  ownerUserId: uuid("owner_user_id").references(() => profiles.id, { onDelete: "cascade" }).notNull(),
  sailorId: uuid("sailor_id").references(() => sailors.id, { onDelete: "set null" }),
  title: text("title").default("Sailing Pathway Plan").notNull(),
  nearTermGoal: text("near_term_goal").default("Represent Singapore in Optimist").notNull(),
  longTermGoal: text("long_term_goal").default("Olympic Sailing Campaign").notNull(),
  currentStage: text("current_stage", {
    enum: ["optimist_sgp", "ilca4_transition", "ilca6_youth", "ilca6_senior_olympic", "other"],
  }).default("optimist_sgp").notNull(),
  notes: text("notes"),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}, (t) => [
  unique("admin_pathway_plans_owner_unq").on(t.ownerUserId),
]).enableRLS();

export const adminPathwayItems = pgTable("admin_pathway_items", {
  id: uuid("id").primaryKey().defaultRandom().notNull(),
  planId: uuid("plan_id").references(() => adminPathwayPlans.id, { onDelete: "cascade" }).notNull(),
  stage: text("stage", {
    enum: ["optimist_sgp", "ilca4_transition", "ilca6_youth", "ilca6_senior_olympic", "other"],
  }).notNull(),
  kind: text("kind", {
    enum: ["milestone", "regatta", "training_block", "checkpoint"],
  }).notNull(),
  title: text("title").notNull(),
  targetDate: date("target_date"),
  status: text("status", {
    enum: ["planned", "in_progress", "completed", "paused"],
  }).default("planned").notNull(),
  priority: text("priority", {
    enum: ["primary", "secondary", "stretch"],
  }).default("primary").notNull(),
  regattaEventId: uuid("regatta_event_id").references(() => regattaEvents.id, { onDelete: "set null" }),
  metricTarget: text("metric_target"),
  notes: text("notes"),
  sortOrder: integer("sort_order").default(0).notNull(),
  createdAt: timestamp("created_at", { withTimezone: true }).defaultNow().notNull(),
  updatedAt: timestamp("updated_at", { withTimezone: true }).defaultNow().notNull(),
}, (t) => [
  index("admin_pathway_items_plan_stage_idx").on(t.planId, t.stage, t.sortOrder, t.targetDate),
]).enableRLS();

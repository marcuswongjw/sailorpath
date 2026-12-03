// Shared, browser-safe API contract. Never import database/auth code here.
export type SessionType = "training" | "racing" | "recreational";
export type SessionStatus = "draft" | "saved";
export const FOCUS_TAGS = ["starts", "upwind", "downwind", "handling", "tactics", "rules", "setup", "other"] as const;
export type FocusTag = (typeof FOCUS_TAGS)[number];
export type Logbook = {
  id: string;
  title: string;
  connected_sailor_id: string | null;
  created_at: string;
  updated_at: string;
};
export type PersonalResultInput = { label?: string | null; finish_position: number; fleet_size?: number | null };
export type ResultLinkInput = {
  link_kind: "sheet_context" | "personal_result";
  regatta_id: string;
  regatta_result_id?: string | null;
};
export type ResultLink = {
  id: string;
  link_kind: "sheet_context" | "personal_result";
  regatta_id: string | null;
  regatta_result_id: string | null;
  available: boolean;
  label: string | null;
  rank: number | null;
  score: number | null;
};
export type SessionInput = {
  status: SessionStatus;
  session_date: string | null;
  session_timezone: string;
  session_type: SessionType | null;
  what_happened: string | null;
  next_action?: string | null;
  duration_minutes?: number | null;
  class_key?: string | null;
  location_label?: string | null;
  wind_band?: "light" | "medium" | "strong" | null;
  sea_state?: "flat" | "choppy" | "rough" | null;
  current_strength?: "none" | "weak" | "moderate" | "strong" | null;
  what_went_well?: string | null;
  what_to_improve?: string | null;
  focus_tags?: FocusTag[];
  personal_result?: PersonalResultInput | null;
  result_links?: ResultLinkInput[];
};
export type SailingSession = Omit<SessionInput, "result_links" | "personal_result"> & {
  id: string;
  logbook_id: string;
  revision: number;
  created_at: string;
  updated_at: string;
  focus_tags: FocusTag[];
  result_links: ResultLink[];
  personal_result: (PersonalResultInput & { provenance: "self_reported" }) | null;
};
export type ResultOptions = {
  identities: { id: string; name: string }[];
  sheets: { id: string; name: string; start_date: string | null; class_key: string | null }[];
  results: { id: string; regatta_id: string; label: string; rank: number | null; score: number | null }[];
};
export type LogbookApiError = { error: string; code?: string; fields?: Record<string, string> };
// GET /api/account/logbooks -> { logbooks: Logbook[] }
// POST /api/account/logbooks { title? } -> { logbook: Logbook }
// PATCH /api/account/logbooks/:id { title?, connected_sailor_id? } -> { logbook: Logbook }
// GET .../:id/sessions?status=saved|draft&limit=30&offset=0 -> { sessions: SailingSession[], has_more: boolean }
// POST .../:id/sessions SessionInput, Idempotency-Key UUID -> { session: SailingSession, replayed?: boolean }
// GET .../:id/sessions/:sessionId -> { session: SailingSession }
// PATCH .../:id/sessions/:sessionId Partial<SessionInput> & { expected_revision: number } -> { session: SailingSession }
// DELETE .../:id/sessions/:sessionId { expected_revision: number } -> { deleted: true }
// GET .../:id/result-options?q=... -> ResultOptions (fail closed for ambiguous official provenance)
// GET .../:id/export -> JSON download, owner scoped, no create hashes.

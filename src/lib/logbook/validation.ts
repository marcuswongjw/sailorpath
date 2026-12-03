import { z } from "zod";
import { SAILING_CLASS_REGISTRY } from "@/lib/classRegistry";
import { FOCUS_TAGS, type SessionInput } from "./types";

/** Only deliberate, body-free public errors may cross the private HTTP boundary. */
export class LogbookError extends Error {
  constructor(public status: number, public code: string, message: string, public fields?: Record<string, string>) {
    super(message);
  }
}
export const uuid = z.uuid();
const nullableText = (max: number) => z.string().max(max).transform((s) => s.trim() || null).nullable();
const positiveInteger = z.number().int().min(1).max(2147483647);
const personalResult = z.object({
  label: nullableText(120).optional(),
  finish_position: positiveInteger,
  fleet_size: positiveInteger.nullable().optional(),
}).strict().refine((v) => v.fleet_size == null || v.finish_position <= v.fleet_size, { message: "Finish must not exceed fleet size" });
const resultLink = z.object({
  link_kind: z.enum(["sheet_context", "personal_result"]),
  regatta_id: uuid,
  regatta_result_id: uuid.nullable().optional(),
}).strict().refine((v) => v.link_kind === "personal_result" ? !!v.regatta_result_id : !v.regatta_result_id, { message: "Choose a valid link target" });
const timezone = z.string().min(1).max(100).refine((v) => {
  // Disallow numeric offsets: the date must retain an actual IANA context.
  if (!/^[A-Za-z_]+(?:\/[A-Za-z0-9_+\-]+)*$/.test(v)) return false;
  try { new Intl.DateTimeFormat("en-US", { timeZone: v }).format(); return true; } catch { return false; }
}, "Choose a valid IANA timezone");
const calendarDate = z.string().regex(/^\d{4}-\d{2}-\d{2}$/).refine((v) => {
  const d = new Date(`${v}T00:00:00Z`);
  return v.slice(0, 4) !== "0000" && !Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === v;
}, "Choose a real date");
const sessionShape = z.object({
  status: z.enum(["draft", "saved"]),
  session_date: calendarDate.nullable(),
  session_timezone: timezone,
  session_type: z.enum(["training", "racing", "recreational"]).nullable(),
  what_happened: nullableText(4000),
  next_action: nullableText(500).optional(),
  duration_minutes: z.number().int().min(1).max(1440).nullable().optional(),
  class_key: z.string().refine((v) => v === "other" || SAILING_CLASS_REGISTRY.some((c) => c.key === v), "Choose a supported class").nullable().optional(),
  location_label: nullableText(160).optional(),
  wind_band: z.enum(["light", "medium", "strong"]).nullable().optional(),
  sea_state: z.enum(["flat", "choppy", "rough"]).nullable().optional(),
  current_strength: z.enum(["none", "weak", "moderate", "strong"]).nullable().optional(),
  what_went_well: nullableText(4000).optional(),
  what_to_improve: nullableText(4000).optional(),
  focus_tags: z.array(z.enum(FOCUS_TAGS)).max(3).refine((v) => new Set(v).size === v.length, "Choose distinct focus areas").optional(),
  personal_result: personalResult.nullable().optional(),
  result_links: z.array(resultLink).max(20).refine((v) => new Set(v.map((l) => `${l.link_kind}:${l.regatta_result_id || l.regatta_id}`)).size === v.length, "Choose distinct result links").optional(),
}).strict();
export const createLogbookSchema = z.object({ title: z.string().trim().min(1).max(120).optional() }).strict();
export const patchLogbookSchema = createLogbookSchema.extend({ connected_sailor_id: uuid.nullable().optional() }).strict();
export const patchSessionSchema = sessionShape.partial().extend({ expected_revision: positiveInteger }).strict();
export const deleteSessionSchema = z.object({ expected_revision: positiveInteger }).strict();
export function parse<T>(schema: z.ZodType<T>, input: unknown): T {
  const result = schema.safeParse(input);
  if (!result.success) {
    const fields: Record<string, string> = {};
    // Never reflect untrusted values, unknown property names, or Zod's raw messages.
    for (const issue of result.error.issues) {
      const key = typeof issue.path[0] === "string" && Object.hasOwn(sessionShape.shape, issue.path[0]) ? issue.path[0] : "form";
      fields[key] = "Check this field's value and limits.";
    }
    throw new LogbookError(422, "VALIDATION", "Check the highlighted fields.", fields);
  }
  return result.data;
}
export function localToday(timeZone: string, now = new Date()): string {
  const parts = new Intl.DateTimeFormat("en-US", { timeZone, year: "numeric", month: "2-digit", day: "2-digit" }).formatToParts(now);
  const value = (type: string) => parts.find((p) => p.type === type)!.value;
  return `${value("year")}-${value("month")}-${value("day")}`;
}
export function normalizeSession(input: unknown, now = new Date()): Required<SessionInput> {
  const v = parse(sessionShape, input);
  const fields: Record<string, string> = {};
  if (v.session_date && v.session_date > localToday(v.session_timezone, now)) fields.session_date = "Choose today or an earlier date in this timezone.";
  if (v.status === "saved") {
    if (!v.session_date) fields.session_date = "Choose a date.";
    if (!v.session_type) fields.session_type = "Choose a session type.";
    if (!v.what_happened) fields.what_happened = "Write a short reflection before saving.";
  }
  if (Object.keys(fields).length) throw new LogbookError(422, "VALIDATION", "Check the highlighted fields.", fields);
  return {
    status: v.status, session_date: v.session_date, session_timezone: v.session_timezone,
    session_type: v.session_type, what_happened: v.what_happened,
    next_action: v.next_action ?? null, duration_minutes: v.duration_minutes ?? null,
    class_key: v.class_key ?? null, location_label: v.location_label ?? null,
    wind_band: v.wind_band ?? null, sea_state: v.sea_state ?? null,
    current_strength: v.current_strength ?? null, what_went_well: v.what_went_well ?? null,
    what_to_improve: v.what_to_improve ?? null, focus_tags: v.focus_tags ?? [],
    personal_result: v.personal_result ? { label: v.personal_result.label ?? null, finish_position: v.personal_result.finish_position, fleet_size: v.personal_result.fleet_size ?? null } : null,
    result_links: (v.result_links ?? []).map((l) => ({ link_kind: l.link_kind, regatta_id: l.regatta_id, regatta_result_id: l.regatta_result_id ?? null })),
  };
}
export function parseId(value: string): string { return parse(uuid, value); }
export function pagination(params: URLSearchParams) {
  const status = params.get("status") ?? "saved";
  const limit = Number(params.get("limit") ?? "30");
  const offset = Number(params.get("offset") ?? "0");
  if (!["saved", "draft"].includes(status) || !Number.isInteger(limit) || limit < 1 || limit > 30 || !Number.isInteger(offset) || offset < 0 || offset > 100000) {
    throw new LogbookError(422, "VALIDATION", "Choose valid pagination and status values.");
  }
  return { status: status as "saved" | "draft", limit, offset };
}

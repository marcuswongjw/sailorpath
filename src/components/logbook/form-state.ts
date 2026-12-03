import { SAILING_CLASS_REGISTRY } from "@/lib/classRegistry";
import type { FocusTag, SailingSession, SessionInput, SessionType } from "@/lib/logbook/types";
import { sessionInput, type QueueRecovery } from "./client";

export type FormValues = {
  session_date: string; session_timezone: string; session_type: SessionType | "";
  what_happened: string; next_action: string; duration_minutes: string;
  class_key: string; location_label: string; wind_band: NonNullable<SessionInput["wind_band"]> | "";
  sea_state: NonNullable<SessionInput["sea_state"]> | "";
  current_strength: NonNullable<SessionInput["current_strength"]> | "";
  what_went_well: string; what_to_improve: string; focus_tags: FocusTag[];
  personal_label: string; finish_position: string; fleet_size: string;
};

export function localToday(timezone: string): string {
  try {
    const parts = new Intl.DateTimeFormat("en-US", { timeZone: timezone, year: "numeric", month: "2-digit", day: "2-digit" }).formatToParts(new Date());
    return ["year", "month", "day"].map((name) => parts.find((part) => part.type === name)?.value).join("-");
  } catch { return ""; }
}
export function emptyForm(): FormValues {
  let timezone = "";
  try { timezone = Intl.DateTimeFormat().resolvedOptions().timeZone || ""; } catch { /* Ask explicitly when unavailable. */ }
  return {
    session_date: localToday(timezone), session_timezone: timezone, session_type: "", what_happened: "", next_action: "",
    duration_minutes: "", class_key: "", location_label: "", wind_band: "", sea_state: "", current_strength: "",
    what_went_well: "", what_to_improve: "", focus_tags: [], personal_label: "", finish_position: "", fleet_size: "",
  };
}
export function formFromSession(session: SailingSession): FormValues {
  const input = sessionInput(session);
  return {
    session_date: input.session_date ?? "", session_timezone: input.session_timezone,
    session_type: input.session_type ?? "", what_happened: input.what_happened ?? "", next_action: input.next_action ?? "",
    duration_minutes: input.duration_minutes?.toString() ?? "", class_key: input.class_key ?? "", location_label: input.location_label ?? "",
    wind_band: input.wind_band ?? "", sea_state: input.sea_state ?? "", current_strength: input.current_strength ?? "",
    what_went_well: input.what_went_well ?? "", what_to_improve: input.what_to_improve ?? "", focus_tags: input.focus_tags ?? [],
    personal_label: input.personal_result?.label ?? "", finish_position: input.personal_result?.finish_position.toString() ?? "",
    fleet_size: input.personal_result?.fleet_size?.toString() ?? "",
  };
}
const nullable = (value: string) => value.trim() || null;
export function formInput(form: FormValues, status: SessionInput["status"]): SessionInput {
  return {
    status, session_date: nullable(form.session_date), session_timezone: form.session_timezone.trim(),
    session_type: form.session_type || null, what_happened: nullable(form.what_happened), next_action: nullable(form.next_action),
    duration_minutes: form.duration_minutes === "" ? null : Number(form.duration_minutes), class_key: nullable(form.class_key),
    location_label: nullable(form.location_label), wind_band: form.wind_band || null, sea_state: form.sea_state || null,
    current_strength: form.current_strength || null, what_went_well: nullable(form.what_went_well),
    what_to_improve: nullable(form.what_to_improve), focus_tags: [...form.focus_tags],
    personal_result: form.finish_position === "" ? null : { label: nullable(form.personal_label), finish_position: Number(form.finish_position), fleet_size: form.fleet_size === "" ? null : Number(form.fleet_size) },
  };
}
export function validateForm(form: FormValues, final: boolean): Record<string, string> {
  const errors: Record<string, string> = {};
  const timezoneToday = localToday(form.session_timezone);
  if (!form.session_timezone || !timezoneToday) errors.session_timezone = "Enter a valid IANA timezone, for example Asia/Singapore.";
  if (!form.session_date) { if (final) errors.session_date = "Choose the date you sailed."; }
  else {
    const date = new Date(`${form.session_date}T12:00:00Z`);
    if (!/^\d{4}-\d{2}-\d{2}$/.test(form.session_date) || Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== form.session_date) errors.session_date = "Choose a real calendar date.";
    else if (timezoneToday && form.session_date > timezoneToday) errors.session_date = "Choose today or a past date, not a planned sail.";
  }
  if (final && !form.session_type) errors.session_type = "Choose Training, Racing or Recreational.";
  if (final && !form.what_happened.trim()) errors.what_happened = "Write a short reflection before saving.";
  for (const field of ["what_happened", "what_went_well", "what_to_improve"] as const) if (form[field].trim().length > 4000) errors[field] = "Use 4,000 characters or fewer.";
  if (form.next_action.trim().length > 500) errors.next_action = "Use 500 characters or fewer.";
  if (form.location_label.trim().length > 160) errors.location_label = "Use 160 characters or fewer.";
  if (form.duration_minutes && (!/^\d+$/.test(form.duration_minutes) || Number(form.duration_minutes) < 1 || Number(form.duration_minutes) > 1440)) errors.duration_minutes = "Enter a whole number from 1 to 1,440 minutes, or clear this field.";
  if (form.class_key && form.class_key !== "other" && !SAILING_CLASS_REGISTRY.some((item) => item.key === form.class_key)) errors.class_key = "Choose a class from the list, or Other.";
  if (form.focus_tags.length > 3) errors.focus_tags = "Choose up to 3 focus areas.";
  if (form.finish_position && (!/^\d+$/.test(form.finish_position) || Number(form.finish_position) < 1)) errors.finish_position = "Enter a positive whole-number finish, or clear it.";
  if (form.fleet_size && (!/^\d+$/.test(form.fleet_size) || Number(form.fleet_size) < 1 || Number(form.fleet_size) < Number(form.finish_position))) errors.fleet_size = "Fleet size must be a whole number at least as large as your finish.";
  if (!form.finish_position && (form.fleet_size || form.personal_label.trim())) errors.finish_position = "Enter a finish to keep this private result, or clear the other result fields.";
  if (form.personal_label.trim().length > 120) errors.personal_label = "Use 120 characters or fewer.";
  return errors;
}
export function meaningful(form: FormValues): boolean {
  return Boolean(form.session_type || form.what_happened.trim() || form.next_action.trim() || form.location_label.trim() || form.duration_minutes || form.class_key || form.wind_band || form.sea_state || form.current_strength || form.what_went_well.trim() || form.what_to_improve.trim() || form.focus_tags.length || form.finish_position);
}
export type DeviceDraft = { version: 1; accountId: string; bookId: string | null; form: FormValues; recovery: QueueRecovery; updatedAt: string; ownerId?: string };
export type DeviceDraftOwner = { ownerId?: string; recovery: { createKey: string } };
export const DEVICE_PREFIX = "sailorpath:private-logbook:v1:";
export const DEVICE_DRAFT_EVENT = "sailorpath:logbook-device-draft";
export function deviceKey(accountId: string, entryId: string) { return `${DEVICE_PREFIX}${encodeURIComponent(accountId)}:${encodeURIComponent(entryId)}`; }
export function sameDeviceDraftOwner(actual: DeviceDraftOwner, expected: DeviceDraftOwner): boolean {
  return actual.recovery?.createKey === expected.recovery.createKey && actual.ownerId === expected.ownerId;
}
function notifyDeviceDraft(key: string) {
  // Native storage events reach other tabs, but not other editors in this tab.
  window.dispatchEvent(new CustomEvent(DEVICE_DRAFT_EVENT, { detail: { key } }));
}
export function saveDeviceDraft(key: string, draft: DeviceDraft, expected: DeviceDraftOwner = draft): boolean {
  try {
    const raw = localStorage.getItem(key);
    if (raw && !sameDeviceDraftOwner(JSON.parse(raw) as DeviceDraftOwner, expected)) return false;
    localStorage.setItem(key, JSON.stringify(draft));
    notifyDeviceDraft(key);
    return true;
  } catch { return false; }
}
export function readDeviceDraft(key: string, accountId: string): DeviceDraft | null {
  try {
    const raw: unknown = JSON.parse(localStorage.getItem(key) || "null");
    if (!raw || typeof raw !== "object") return null;
    const value = raw as Partial<DeviceDraft>;
    if (value.version !== 1 || value.accountId !== accountId || !value.form || !value.recovery || typeof value.recovery.createKey !== "string") return null;
    if (value.ownerId !== undefined && typeof value.ownerId !== "string") return null;
    if (value.recovery.conflict !== undefined && typeof value.recovery.conflict !== "boolean") return null;
    // Local storage is untrusted input. Reject missing/mistyped fields rather
    // than silently uploading a partially decoded recovery record.
    const template = emptyForm();
    for (const key of Object.keys(template) as (keyof FormValues)[]) {
      if (key === "focus_tags") {
        if (!Array.isArray(value.form.focus_tags) || !value.form.focus_tags.every((tag) => typeof tag === "string")) return null;
      } else if (typeof value.form[key] !== "string") return null;
    }
    return value as DeviceDraft;
  } catch { return null; }
}
export function clearDeviceDraft(key: string, expected?: DeviceDraftOwner): boolean {
  try {
    const raw = localStorage.getItem(key);
    // Another editor's record is not ours to retire. A no-op is successful.
    if (raw && expected && !sameDeviceDraftOwner(JSON.parse(raw) as DeviceDraftOwner, expected)) return true;
    localStorage.removeItem(key);
    notifyDeviceDraft(key);
    return true;
  } catch { return false; }
}
export function clearAllDeviceDrafts(): void {
  try {
    for (let i = localStorage.length - 1; i >= 0; i--) {
      const key = localStorage.key(i);
      if (key?.startsWith(DEVICE_PREFIX)) localStorage.removeItem(key);
    }
  } catch { /* Storage may be unavailable; logout must still finish. */ }
}

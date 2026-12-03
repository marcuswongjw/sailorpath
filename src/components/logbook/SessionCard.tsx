import Link from "next/link";
import { Clock3, LockKeyhole, MapPin } from "lucide-react";
import { sailingClassLabel } from "@/lib/classRegistry";
import type { SailingSession } from "@/lib/logbook/types";
import styles from "./logbook.module.css";

export function durationLabel(minutes: number) {
  const hours = Math.floor(minutes / 60);
  const remaining = minutes % 60;
  return [hours ? `${hours}h` : "", remaining ? `${remaining}m` : ""].filter(Boolean).join(" ");
}
export function dateLabel(date: string | null) {
  if (!date) return "Undated draft";
  const parsed = new Date(`${date}T12:00:00Z`);
  return Number.isNaN(parsed.getTime()) ? date : new Intl.DateTimeFormat("en", { timeZone: "UTC", day: "numeric", month: "short", year: "numeric" }).format(parsed);
}
const upper = (value: string) => value.charAt(0).toUpperCase() + value.slice(1);

export function SessionCard({ session, highlighted = false, full = false, actions = true }: { session: SailingSession; highlighted?: boolean; full?: boolean; actions?: boolean }) {
  return <article className={`${styles.card} ${highlighted ? styles.highlight : ""}`} id={`entry-${session.id}`}>
    <div className={styles.cardTop}><h3>{dateLabel(session.session_date)}</h3><span className={styles.badge}>{session.status === "draft" ? "Draft" : session.session_type ? upper(session.session_type) : "Sail"}</span></div>
    <div className={styles.meta}>{session.duration_minutes != null && <span className="inline-flex items-center gap-1"><Clock3 size={14} aria-hidden="true" />{durationLabel(session.duration_minutes)}</span>}{session.class_key && <span>{sailingClassLabel(session.class_key)}</span>}{session.location_label && <span className="inline-flex items-center gap-1"><MapPin size={14} aria-hidden="true" />{session.location_label}</span>}{session.wind_band && <span>{upper(session.wind_band)} wind · your estimate</span>}</div>
    {session.what_happened ? <p className={styles.reflection}>{full || session.what_happened.length <= 500 ? session.what_happened : `${session.what_happened.slice(0, 500)}…`}</p> : <p className={styles.muted}>An unfinished private entry.</p>}
    {session.next_action && <div className={styles.nextAction}><strong>Next time I will…</strong><p className={styles.reflection}>{session.next_action}</p></div>}
    {full && <>
      {session.focus_tags.length > 0 && <p className={styles.meta}>Focus: {session.focus_tags.map(upper).join(" · ")}</p>}
      {(session.sea_state || session.current_strength) && <p className={styles.meta}>{session.sea_state && `Sea: ${upper(session.sea_state)}`}{session.sea_state && session.current_strength ? " · " : ""}{session.current_strength && `Current: ${upper(session.current_strength)}`}</p>}
      {session.what_went_well && <section className={styles.section}><h3>What went well</h3><p className={styles.reflection}>{session.what_went_well}</p></section>}
      {session.what_to_improve && <section className={styles.section}><h3>What to improve</h3><p className={styles.reflection}>{session.what_to_improve}</p></section>}
      {session.personal_result && <section className={styles.notice}><h3>Private · Self-reported</h3><p>{session.personal_result.label || "Remembered finish"}: {session.personal_result.finish_position}{session.personal_result.fleet_size ? ` of ${session.personal_result.fleet_size}` : ""}</p><p className={styles.muted}>Your recollection, not an official result. Never included in public rankings.</p></section>}
      {session.result_links.length > 0 && <section className={styles.section}><h3>Linked results · published facts are read-only</h3><ul className={styles.linkList}>{session.result_links.map((link) => <li className={styles.linkItem} key={link.id}>{!link.available ? <><strong>Linked result unavailable</strong><p className={styles.muted}>The result cannot currently be shown or verified. Your private reflection is unchanged.</p></> : <><span className={styles.badge}>{link.link_kind === "personal_result" ? "My official result" : "Official event / sheet context"}</span><p><strong>{link.label || "Linked published sheet"}</strong></p>{link.rank != null && <p>Published rank: {link.rank}</p>}{link.score != null && <p>Published score: {link.score}</p>}<p className={styles.muted}>{link.link_kind === "sheet_context" ? "Context only — this does not claim participation." : "Current verified identity and participation checked by SailorPath."} Published facts are read-only and may be corrected by their source.</p></>}</li>)}</ul></section>}
      <p className={styles.muted}>Sailing timezone: {session.session_timezone} · Revision {session.revision}</p>
    </>}
    {actions && <div className={styles.cardActions}><Link className={styles.secondary} href={`/logbook/${encodeURIComponent(session.id)}`}>{session.status === "draft" ? "Resume draft" : "View / edit entry"}</Link><span className={styles.privacy}><LockKeyhole size={13} aria-hidden="true" />Only you</span></div>}
  </article>;
}

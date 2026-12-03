import type { Logbook, LogbookApiError, SailingSession, SessionInput } from "@/lib/logbook/types";

export class LogbookError extends Error {
  constructor(message: string, public status = 0, public fields?: Record<string, string>, public code?: string) {
    super(message);
    this.name = "LogbookError";
  }
}

export async function privateRequest<T>(path: string, init: RequestInit = {}): Promise<T> {
  const controller = new AbortController();
  const abort = () => controller.abort(init.signal?.reason);
  if (init.signal?.aborted) abort();
  else init.signal?.addEventListener("abort", abort, { once: true });
  const timer = setTimeout(() => controller.abort(), 15_000);
  try {
    const response = await fetch(path, {
      ...init, credentials: "same-origin", cache: "no-store", signal: controller.signal,
      headers: { "Content-Type": "application/json", ...init.headers },
    });
    if (!response.ok) {
      const body = await response.json().catch(() => ({})) as Partial<LogbookApiError>;
      throw new LogbookError(body.error || "The request could not be completed.", response.status, body.fields, body.code);
    }
    return await response.json() as T;
  } catch (error) {
    if (error instanceof LogbookError) throw error;
    throw new LogbookError("Not saved online. We could not reach the server. Your text is still here. Keep this page open and try again.");
  } finally {
    clearTimeout(timer);
    init.signal?.removeEventListener("abort", abort);
  }
}

export const bookPath = (id: string) => `/api/account/logbooks/${encodeURIComponent(id)}`;
export const sessionPath = (bookId: string, id: string) => `${bookPath(bookId)}/sessions/${encodeURIComponent(id)}`;

/** Only writable fields. Existing result references are intentionally omitted: a
 * reflection-only edit must preserve even unavailable links without re-linking. */
export function sessionInput(session: SailingSession): SessionInput {
  return {
    status: session.status, session_date: session.session_date, session_timezone: session.session_timezone,
    session_type: session.session_type, what_happened: session.what_happened,
    next_action: session.next_action ?? null, duration_minutes: session.duration_minutes ?? null,
    class_key: session.class_key ?? null, location_label: session.location_label ?? null,
    wind_band: session.wind_band ?? null, sea_state: session.sea_state ?? null,
    current_strength: session.current_strength ?? null, what_went_well: session.what_went_well ?? null,
    what_to_improve: session.what_to_improve ?? null, focus_tags: [...session.focus_tags],
    personal_result: session.personal_result ? {
      label: session.personal_result.label ?? null, finish_position: session.personal_result.finish_position,
      fleet_size: session.personal_result.fleet_size ?? null,
    } : null,
  };
}

function canonical(value: unknown): string {
  if (value == null || value === "") return "null";
  if (Array.isArray(value)) return `[${value.map(canonical).join(",")}]`;
  if (typeof value === "object") return JSON.stringify(Object.entries(value).filter(([key]) => key !== "provenance")
    .sort(([a], [b]) => a.localeCompare(b)).map(([key, val]) => [key, canonical(val)]));
  return JSON.stringify(typeof value === "string" ? value.trim() : value);
}

export function matchesInput(session: SailingSession, input: Partial<SessionInput>): boolean {
  return (Object.keys(input) as (keyof SessionInput)[]).every((key) => {
    if (key === "result_links") {
      const actual = session.result_links.map((link) => ({ link_kind: link.link_kind, regatta_id: link.regatta_id, regatta_result_id: link.regatta_result_id ?? null }));
      const intended = input.result_links?.map((link) => ({ ...link, regatta_result_id: link.regatta_result_id ?? null }));
      return canonical(actual.map(canonical).sort()) === canonical(intended?.map(canonical).sort());
    }
    return canonical(session[key]) === canonical(input[key]);
  });
}

export type QueueRecovery = {
  createKey: string;
  original: SessionInput | null;
  session: SailingSession | null;
  uncertainPatch: { input: Partial<SessionInput>; revision: number } | null;
  /** Optional only for pre-existing v1 device records. */
  conflict?: boolean;
};

/** One queue per entry. Never replaces the form with an older acknowledgement. */
export class SessionWriter {
  private tail: Promise<unknown> = Promise.resolve();
  private stopped = false;
  private recovery: QueueRecovery;
  private book: Logbook | null;
  private pending = 0;
  private recoveryListener?: (recovery: QueueRecovery) => void;
  constructor(private ensureBook: () => Promise<Logbook>, initial: SailingSession | null = null, recovery?: QueueRecovery, book?: Logbook) {
    this.book = book ?? null;
    this.recovery = recovery ? structuredClone(recovery) : { createKey: crypto.randomUUID(), original: null, session: initial, uncertainPatch: null, conflict: false };
    // Old snapshots cannot distinguish an accepted replay from a lost conflict.
    // Fail closed for that ambiguous case instead of upgrading its CAS baseline.
    this.recovery.conflict ??= Boolean(this.recovery.original && this.recovery.session && this.recovery.session.revision > 1 && !matchesInput(this.recovery.session, this.recovery.original));
  }
  snapshot(): QueueRecovery { return structuredClone(this.recovery); }
  subscribeRecovery(listener: (recovery: QueueRecovery) => void) {
    this.recoveryListener = listener;
    return () => { if (this.recoveryListener === listener) this.recoveryListener = undefined; };
  }
  private changed() { this.recoveryListener?.(this.snapshot()); }
  get current() { return this.recovery.session; }
  get isRetired() { return this.stopped; }
  get hasPendingChanges() { return !this.stopped && (this.pending > 0 || Boolean(this.recovery.uncertainPatch || this.recovery.conflict || (this.recovery.original && !this.recovery.session))); }
  retire() { this.stopped = true; }
  private active() { if (this.stopped) throw new LogbookError("This entry is no longer active."); }
  private conflictError() {
    this.recovery.conflict = true;
    this.changed();
    return new LogbookError("This entry changed elsewhere. Your text has been kept. Review the online version or save your text as a new entry.", 409, undefined, "REVISION_CONFLICT");
  }
  write(input: SessionInput | Partial<SessionInput>): Promise<SailingSession> {
    // Snapshot before enqueueing: typing during an operation must never mutate it.
    const intended = structuredClone(input);
    return this.enqueue(() => this.perform(intended));
  }
  private enqueue<T>(perform: () => Promise<T>): Promise<T> {
    this.pending++;
    this.changed();
    const operation = this.tail.catch(() => undefined).then(perform).finally(() => {
      this.pending--;
      this.changed();
    });
    this.tail = operation;
    return operation;
  }
  /** Wait for prior operations, recovering only their immutable payloads. Never
   * upload the local fields the user has chosen to discard. DELETE must still
   * use this revision: an unresolved PATCH winning later will cause a safe 409. */
  settleForDiscard(): Promise<SailingSession | null> {
    return this.enqueue(async () => {
      this.active();
      if (this.recovery.conflict) throw this.conflictError();
      if (!this.recovery.session && !this.recovery.original) return null;
      this.book ??= await this.ensureBook();
      this.active();
      if (!this.recovery.session) await this.create(this.recovery.original!);
      if (this.recovery.uncertainPatch) await this.reconcilePatch(false);
      this.active();
      if (this.recovery.session?.status !== "draft") throw this.conflictError();
      return this.recovery.session;
    });
  }
  private async create(input: Partial<SessionInput>): Promise<void> {
    this.active();
    this.recovery.original ??= structuredClone(input as SessionInput);
    this.changed();
    let created: SailingSession;
    try {
      ({ session: created } = await privateRequest<{ session: SailingSession }>(`${bookPath(this.book!.id)}/sessions`, {
        method: "POST", headers: { "Idempotency-Key": this.recovery.createKey }, body: JSON.stringify(this.recovery.original),
      }));
    } catch (error) {
      // A rejected validation request cannot have committed. Unknown outcomes
      // retain both the UUID and the immutable original payload for every retry.
      if (error instanceof LogbookError && [400, 422].includes(error.status)) {
        this.recovery.original = null;
        this.changed();
      }
      throw error;
    }
    this.active();
    this.recovery.session = created;
    // Publish the conflict latch atomically with the conflicting online version.
    if (created.revision > 1 && !matchesInput(created, this.recovery.original) && !matchesInput(created, input)) throw this.conflictError();
    this.changed();
  }
  private async reconcilePatch(retry: boolean): Promise<void> {
    const pending = this.recovery.uncertainPatch!;
    const { session: online } = await privateRequest<{ session: SailingSession }>(sessionPath(this.book!.id, this.recovery.session!.id));
    this.active();
    if (matchesInput(online, pending.input)) {
      this.recovery.session = online;
      this.recovery.uncertainPatch = null;
      this.changed();
    } else if (online.revision !== pending.revision) {
      throw this.conflictError();
    } else if (retry) {
      // Retry the exact uncertain PATCH with its original CAS token. Never
      // upgrade a stale token to silently overwrite another device's text.
      await this.patch(pending.input, pending.revision);
    }
  }
  private async perform(input: Partial<SessionInput>): Promise<SailingSession> {
    this.active();
    if (this.recovery.conflict) throw this.conflictError();
    this.book ??= await this.ensureBook();
    this.active();
    if (!this.recovery.session) await this.create(input);
    if (this.recovery.uncertainPatch) await this.reconcilePatch(true);
    if (this.recovery.session!.status === "saved" && input.status === "draft") throw this.conflictError();
    if (!matchesInput(this.recovery.session!, input)) await this.patch(input, this.recovery.session!.revision);
    this.active();
    return this.recovery.session!;
  }
  private async patch(input: Partial<SessionInput>, revision: number): Promise<void> {
    this.active();
    const path = sessionPath(this.book!.id, this.recovery.session!.id);
    this.recovery.uncertainPatch = { input: structuredClone(input), revision };
    this.changed();
    try {
      const { session } = await privateRequest<{ session: SailingSession }>(path, {
        method: "PATCH", body: JSON.stringify({ ...input, expected_revision: revision }),
      });
      this.active();
      this.recovery.session = session;
      this.recovery.uncertainPatch = null;
      this.changed();
    } catch (error) {
      this.active();
      if (error instanceof LogbookError && error.status === 409) throw this.conflictError();
      if (error instanceof LogbookError && error.status >= 400 && error.status < 500) {
        this.recovery.uncertainPatch = null;
        this.changed();
        throw error;
      }
      try {
        const { session } = await privateRequest<{ session: SailingSession }>(path);
        this.active();
        if (matchesInput(session, input)) {
          this.recovery.session = session;
          this.recovery.uncertainPatch = null;
          this.changed();
          return;
        }
        if (session.revision !== revision) throw this.conflictError();
      } catch (reconcileError) {
        if (reconcileError instanceof LogbookError && reconcileError.status === 409) throw reconcileError;
      }
      throw error;
    }
  }
}

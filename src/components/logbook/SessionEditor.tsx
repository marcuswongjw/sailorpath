"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useRef, useState } from "react";
import { ArrowLeft, ChevronDown, LockKeyhole, NotebookPen, Plus, Sailboat } from "lucide-react";
import { SAILING_CLASS_REGISTRY } from "@/lib/classRegistry";
import { FOCUS_TAGS, type SailingSession } from "@/lib/logbook/types";
import type { LogbookContext } from "./LogbookBoundary";
import { LogbookError, SessionWriter, matchesInput, privateRequest, sessionPath } from "./client";
import { clearDeviceDraft, DEVICE_DRAFT_EVENT, deviceKey, emptyForm, formFromSession, formInput, meaningful, readDeviceDraft, sameDeviceDraftOwner, saveDeviceDraft, validateForm, type DeviceDraft, type FormValues } from "./form-state";
import { SessionCard } from "./SessionCard";
import styles from "./logbook.module.css";

const titleCase = (value: string) => value.charAt(0).toUpperCase() + value.slice(1);
const detailFields = new Set(["duration_minutes", "class_key", "location_label", "wind_band", "focus_tags", "sea_state", "current_strength", "what_went_well", "what_to_improve", "personal_label", "finish_position", "fleet_size"]);

export function SessionEditor({ context, initial = null, onCancel }: { context: LogbookContext; initial?: SailingSession | null; onCancel?: () => void }) {
  const router = useRouter();
  const [form, setForm] = useState<FormValues>(() => initial ? formFromSession(initial) : emptyForm());
  const [writer, setWriter] = useState(() => new SessionWriter(context.ensureBook, initial, undefined, context.book ?? undefined));
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [failure, setFailure] = useState<LogbookError | null>(null);
  const [failureAction, setFailureAction] = useState<"save" | "discard">("save");
  const [status, setStatus] = useState(initial?.status === "draft" ? "Draft saved online" : "");
  const [busy, setBusy] = useState(false);
  const [details, setDetails] = useState(false);
  const [more, setMore] = useState(false);
  const [deviceOptIn, setDeviceOptIn] = useState(false);
  const [deviceStatus, setDeviceStatus] = useState("");
  const [restore, setRestore] = useState<DeviceDraft | null>(null);
  const [restoreChecked, setRestoreChecked] = useState(false);
  const [acknowledged, setAcknowledged] = useState(() => JSON.stringify(form));
  const [pendingChanges, setPendingChanges] = useState(false);
  const [draftAcknowledgements, setDraftAcknowledgements] = useState(0);
  const [deviceOwnerId] = useState(() => crypto.randomUUID());
  const deviceOptInRef = useRef(deviceOptIn);
  deviceOptInRef.current = deviceOptIn;
  const latest = useRef(form);
  latest.current = form;
  const mounted = useRef(true);
  const finalizing = useRef(false);
  const discarding = useRef(false);
  const submitted = useRef(false);
  const debounce = useRef<ReturnType<typeof setTimeout> | null>(null);
  const detailsButton = useRef<HTMLButtonElement>(null);
  const formRef = useRef<HTMLFormElement>(null);
  const localKey = deviceKey(context.accountId, initial?.id ?? "new");
  const dirty = JSON.stringify(form) !== acknowledged;
  const needsLeaveGuard = dirty || pendingChanges;
  const dirtyRef = useRef(needsLeaveGuard);
  dirtyRef.current = needsLeaveGuard;
  const activeWriter = useRef(writer);
  activeWriter.current = writer;
  const historyGuarded = useRef(false);
  const detailsOpen = useRef(details);
  detailsOpen.current = details;
  const returnPath = initial ? `/logbook/${initial.id}` : "/logbook/new";

  useEffect(() => {
    if (needsLeaveGuard && !details && !historyGuarded.current) {
      window.history.pushState({ ...window.history.state, logbookEditorGuard: true }, "", window.location.href);
      historyGuarded.current = true;
    }
  }, [needsLeaveGuard, details]);

  useEffect(() => {
    mounted.current = true;
    const recoverable = readDeviceDraft(localKey, context.accountId);
    queueMicrotask(() => {
      if (mounted.current) { setRestore(recoverable); setRestoreChecked(true); }
    });
    const currentDeviceOwner = () => ({ ownerId: deviceOwnerId, recovery: { createKey: activeWriter.current.snapshot().createKey } });
    const guarded = () => dirtyRef.current || activeWriter.current.hasPendingChanges || finalizing.current;
    const beforeUnload = (event: BeforeUnloadEvent) => {
      if (guarded()) { event.preventDefault(); event.returnValue = ""; }
    };
    const linkClick = (event: MouseEvent) => {
      if (event.defaultPrevented || event.button !== 0 || !(event.target instanceof Element)) return;
      const anchor = event.target.closest("a");
      if (!anchor || anchor.target === "_blank" || anchor.hasAttribute("download") || anchor.getAttribute("href")?.startsWith("#")) return;
      if (guarded() && !window.confirm("Your latest changes may not be saved online. Leave this page? Choose Cancel to stay and keep your text.")) event.preventDefault();
    };
    const beforeLogout = (event: Event) => {
      if (guarded() && !window.confirm("Log out and discard unsaved text? Device drafts will be cleared. Choose Cancel to stay.")) event.preventDefault();
    };
    const logout = () => {
      deviceOptInRef.current = false;
      if (debounce.current) clearTimeout(debounce.current);
      activeWriter.current.retire();
      latest.current = emptyForm();
      clearDeviceDraft(localKey, currentDeviceOwner());
    };
    const storageChanged = (event: Event) => {
      const key = event instanceof StorageEvent ? event.key : (event as CustomEvent<{ key: string }>).detail.key;
      if ((key !== null && key !== localKey) || !deviceOptInRef.current) return;
      const stored = readDeviceDraft(localKey, context.accountId);
      if (!stored || !sameDeviceDraftOwner(stored, currentDeviceOwner())) {
        deviceOptInRef.current = false;
        setDeviceOptIn(false);
        setDeviceStatus("This editor's device draft was replaced or removed elsewhere. Your current text is not saved on this device.");
      }
    };
    const popstate = (event: PopStateEvent) => {
      const expanded = window.location.hash === "#details";
      const returningFromDetails = detailsOpen.current;
      setDetails(expanded);
      if (!expanded) detailsButton.current?.focus();
      if (expanded || returningFromDetails || !historyGuarded.current || event.state?.logbookEditorGuard) return;
      if (guarded() && !window.confirm("Your latest changes may not be saved online. Leave this entry? Choose Cancel to stay and keep your text.")) {
        window.history.pushState({ ...window.history.state, logbookEditorGuard: true }, "", window.location.href);
      } else {
        historyGuarded.current = false;
        dirtyRef.current = false;
        window.history.back();
      }
    };
    window.addEventListener("beforeunload", beforeUnload);
    document.addEventListener("click", linkClick, true);
    window.addEventListener("sailorpath:logbook-before-logout", beforeLogout);
    window.addEventListener("sailorpath:logbook-logout", logout);
    window.addEventListener("popstate", popstate);
    window.addEventListener("storage", storageChanged);
    window.addEventListener(DEVICE_DRAFT_EVENT, storageChanged);
    return () => {
      mounted.current = false;
      if (debounce.current) clearTimeout(debounce.current);
      // Strict Mode can replay effects. Retire only after a real unmount.
      queueMicrotask(() => { if (!mounted.current) activeWriter.current.retire(); });
      window.removeEventListener("beforeunload", beforeUnload);
      document.removeEventListener("click", linkClick, true);
      window.removeEventListener("sailorpath:logbook-before-logout", beforeLogout);
      window.removeEventListener("sailorpath:logbook-logout", logout);
      window.removeEventListener("popstate", popstate);
      window.removeEventListener("storage", storageChanged);
      window.removeEventListener(DEVICE_DRAFT_EVENT, storageChanged);
    };
  }, [localKey, context.accountId, deviceOwnerId]);

  function deviceOwner() { return { ownerId: deviceOwnerId, recovery: { createKey: activeWriter.current.snapshot().createKey } }; }
  function persistDevice(values: FormValues) {
    if (!deviceOptInRef.current || activeWriter.current.isRetired) return;
    const saved = saveDeviceDraft(localKey, { version: 1, accountId: context.accountId, ownerId: deviceOwnerId, bookId: activeWriter.current.current?.logbook_id ?? context.book?.id ?? null, form: values, recovery: activeWriter.current.snapshot(), updatedAt: new Date().toISOString() });
    const existing = readDeviceDraft(localKey, context.accountId);
    if (!saved && existing && !sameDeviceDraftOwner(existing, deviceOwner())) {
      deviceOptInRef.current = false;
      setDeviceOptIn(false);
      setDeviceStatus("Another editor has a draft on this device. It was not replaced. Your current text is not saved on this device.");
      return;
    }
    setDeviceStatus(saved ? "Device draft saved. This is not an online save." : "Device storage is unavailable or full. Your draft has not been saved on this device.");
  }
  useEffect(() => {
    const changed = () => {
      if (!mounted.current || writer.isRetired || writer !== activeWriter.current) return;
      setPendingChanges(writer.hasPendingChanges);
      // Every confirmed acknowledgement changes the online baseline, even when
      // the form was edited (or reverted) while that request was pending.
      const recovery = writer.snapshot();
      if (recovery.session && !recovery.uncertainPatch && !recovery.conflict) {
        setAcknowledged(JSON.stringify(matchesInput(recovery.session, formInput(latest.current, recovery.session.status)) ? latest.current : formFromSession(recovery.session)));
      }
      if (deviceOptInRef.current && !restore) persistDevice(latest.current);
    };
    changed();
    return writer.subscribeRecovery(changed);
    // The callback reads current form/recovery refs, never an earlier render.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [writer, restore]);
  useEffect(() => {
    if (!deviceOptIn || !restoreChecked || restore) return;
    persistDevice(form);
    // Device storage is explicitly opted into, never an implicit fallback.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [form, deviceOptIn, restoreChecked, restore]);

  function showFailure(error: unknown, action: "save" | "discard" = "save") {
    if (!mounted.current) return;
    const problem = error instanceof LogbookError ? error : new LogbookError("Not saved online. Your text is still here. Keep this page open and try again.");
    setFailure(problem);
    setFailureAction(action);
    setStatus("Not saved online. Your latest changes are still on this page.");
    if (problem.fields) { setErrors(problem.fields); focusError(problem.fields); }
    if (deviceOptIn) persistDevice(latest.current);
  }

  useEffect(() => {
    if (debounce.current) clearTimeout(debounce.current);
    const recovery = writer.snapshot();
    if (initial?.status === "saved" || writer.current?.status === "saved" || recovery.original?.status === "saved" || recovery.uncertainPatch?.input.status === "saved" || recovery.conflict || finalizing.current || discarding.current || restore || !restoreChecked || !dirty || (!meaningful(form) && !writer.current) || Object.keys(validateForm(form, false)).length) return;
    const snapshot = form;
    debounce.current = setTimeout(() => {
      setStatus("Saving draft…");
      void writer.write(formInput(snapshot, "draft")).then((session) => {
        if (!mounted.current || finalizing.current) return;
        if (matchesInput(session, formInput(latest.current, "draft"))) {
          setAcknowledged(JSON.stringify(latest.current));
          setStatus("Draft saved online");
          setFailure(null);
        } else setStatus("Earlier draft saved online. Your latest changes are not saved yet.");
        if (deviceOptIn) persistDevice(latest.current);
      }).catch(showFailure);
    }, 800);
    return () => { if (debounce.current) clearTimeout(debounce.current); };
    // A failure is deliberately not a retry trigger. Only typing or explicit
    // retry queues another write; no uncontrolled retry loop uploads text.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [form, writer, dirty, acknowledged, draftAcknowledgements, restore, restoreChecked, initial?.status]);

  function update<K extends keyof FormValues>(key: K, value: FormValues[K]) {
    const next = { ...latest.current, [key]: value };
    latest.current = next;
    setForm(next);
    setStatus("Unsaved changes");
    if (submitted.current) setErrors(validateForm(next, true));
  }
  function focusError(nextErrors: Record<string, string>) {
    const first = Object.keys(nextErrors)[0];
    if (detailFields.has(first)) { openDetails(); setMore(true); }
    requestAnimationFrame(() => {
      const control = formRef.current?.querySelector<HTMLElement>(`[name="${first}"]`);
      control?.focus();
    });
  }
  async function save(final: boolean) {
    if (finalizing.current) return;
    const values = latest.current;
    const nextErrors = validateForm(values, final);
    submitted.current = final;
    setErrors(nextErrors);
    if (Object.keys(nextErrors).length) { focusError(nextErrors); return; }
    if (debounce.current) clearTimeout(debounce.current);
    discarding.current = false;
    finalizing.current = true;
    setBusy(true);
    setFailure(null);
    setStatus(final ? "Saving entry…" : "Saving draft…");
    let savedDraft = false;
    try {
      const desiredStatus = final || writer.current?.status === "saved" ? "saved" : "draft";
      const session = await writer.write(formInput(values, desiredStatus));
      savedDraft = desiredStatus === "draft";
      if (!mounted.current) return;
      if (!matchesInput(session, formInput(latest.current, desiredStatus))) {
        setStatus("An earlier version was saved online. Your latest changes are not saved yet. Save again to keep them.");
        if (deviceOptIn) persistDevice(latest.current);
        return;
      }
      setAcknowledged(JSON.stringify(latest.current));
      dirtyRef.current = false;
      setFailure(null);
      setErrors({});
      setStatus(final ? "Entry saved — Saved to your private logbook" : "Draft saved online");
      if (final) {
        deviceOptInRef.current = false;
        setDeviceOptIn(false);
        if (!clearDeviceDraft(localKey, deviceOwner())) setDeviceStatus("Entry saved online, but this device draft could not be cleared. Remove it in your browser storage settings.");
        router.push(`/logbook?saved=${encodeURIComponent(session.id)}`);
      } else if (deviceOptIn) persistDevice(latest.current);
    } catch (error) { showFailure(error); }
    finally {
      finalizing.current = false;
      if (mounted.current) {
        setBusy(false);
        // The acknowledgement may have arrived while finalization suppressed
        // the effect. Only success resumes it; failures must not cause retries.
        if (savedDraft) setDraftAcknowledgements((count) => count + 1);
      }
    }
  }
  function openDetails() {
    setDetails(true);
    if (window.matchMedia?.("(max-width: 800px)").matches && window.location.hash !== "#details") {
      window.history.pushState({ ...window.history.state, logbookDetails: true }, "", "#details");
      requestAnimationFrame(() => formRef.current?.querySelector<HTMLElement>("#sail-details h2")?.focus());
    }
  }
  function closeDetails() {
    if (window.history.state?.logbookDetails) window.history.back();
    else { setDetails(false); detailsButton.current?.focus(); }
  }
  async function discard() {
    if (finalizing.current) return;
    const needsConfirmation = initial?.status === "saved" ? needsLeaveGuard : meaningful(form) || writer.hasPendingChanges || writer.current || restore;
    if (needsConfirmation && !window.confirm(initial?.status === "saved" ? "Discard your unsaved edits? Your saved entry will not change." : "Discard this draft? This removes its private text, not any official results.")) return;
    if (debounce.current) clearTimeout(debounce.current);
    discarding.current = true;
    finalizing.current = true;
    setBusy(true);
    try {
      // Settle truly unresolved prior operations without saving discarded edits.
      const session = initial?.status === "saved" ? null : await writer.settleForDiscard();
      if (!mounted.current) return;
      if (session && initial?.status !== "saved") await privateRequest<{ deleted: true }>(sessionPath(session.logbook_id, session.id), { method: "DELETE", body: JSON.stringify({ expected_revision: session.revision }) });
      if (!mounted.current) return;
      writer.retire();
      deviceOptInRef.current = false;
      setDeviceOptIn(false);
      clearDeviceDraft(localKey, deviceOwner());
      dirtyRef.current = false;
      setPendingChanges(false);
      setAcknowledged(JSON.stringify(latest.current));
      if (onCancel) onCancel(); else router.push("/logbook");
    } catch (error) { showFailure(error, "discard"); }
    finally { finalizing.current = false; if (mounted.current) setBusy(false); }
  }
  async function copyAsNew() {
    if (busy) return;
    if (!window.confirm("Save your text as a separate private entry? The online version will not be overwritten.")) return;
    writer.retire();
    deviceOptInRef.current = false;
    clearDeviceDraft(localKey, deviceOwner());
    const copy = new SessionWriter(context.ensureBook, null, undefined, context.book ?? undefined);
    setWriter(copy);
    activeWriter.current = copy;
    deviceOptInRef.current = deviceOptIn;
    discarding.current = false;
    setFailure(null);
    setStatus("Your text is ready as a new entry. Select Save entry to save the copy.");
    setAcknowledged("");
  }
  async function reviewOnline() {
    if (!writer.current) return;
    try {
      const { session } = await privateRequest<{ session: SailingSession }>(sessionPath(writer.current.logbook_id, writer.current.id));
      // Never replace local text merely to review the newer version.
      setOnlineReview(session);
    } catch (error) { showFailure(error); }
  }
  const [onlineReview, setOnlineReview] = useState<SailingSession | null>(null);
  const errorFor = (key: string) => errors[key] ? <p className={styles.error} id={`${key}-error`}>{errors[key]}</p> : null;
  const fieldProps = (key: keyof FormValues) => ({ id: key, name: key, "aria-invalid": Boolean(errors[key]), "aria-describedby": errors[key] ? `${key}-error` : undefined });
  const textField = (key: "what_happened" | "next_action" | "what_went_well" | "what_to_improve", label: string, required = false) => <div className={styles.field}>
    <label htmlFor={key}>{label} <span>({required ? "required" : "optional"})</span></label>
    <textarea {...fieldProps(key)} className={styles.input} rows={key === "what_happened" ? 5 : 3} value={form[key]} onChange={(event) => update(key, event.target.value)} aria-required={required} aria-describedby={[key === "what_happened" ? "reflection-hint" : "", errors[key] ? `${key}-error` : ""].filter(Boolean).join(" ") || undefined} />
    {key === "what_happened" && <p id="reflection-hint" className={styles.muted}>One sentence is enough. Up to 4,000 characters.</p>}{errorFor(key)}
  </div>;
  const selectField = <K extends "class_key" | "wind_band" | "sea_state" | "current_strength">(key: K, label: string, options: readonly { key: string; label: string }[]) => <div className={styles.field}>
    <label htmlFor={key}>{label} <span>(optional)</span></label>
    <select {...fieldProps(key)} className={styles.input} value={form[key]} onChange={(event) => update(key, event.target.value as FormValues[K])}>
      <option value="">Not recorded</option>{options.map((item) => <option key={item.key} value={item.key}>{item.label}</option>)}
    </select>{errorFor(key)}
  </div>;

  return <div className={styles.root}>
    <Link href="/logbook" className={styles.back}><ArrowLeft size={17} aria-hidden="true" />My logbook</Link>
    <header className={styles.header}><div><span className={styles.eyebrow}><NotebookPen size={15} aria-hidden="true" />A little reflection. A better next sail.</span><h1>{initial?.status === "saved" && writer.current?.id === initial.id ? "Edit your sail" : "Log a sail"}</h1><p className={`${styles.subtitle} ${styles.privacy}`}><LockKeyhole size={15} aria-hidden="true" />Only you can see this entry</p></div></header>
    {restore && <section className={styles.notice} aria-labelledby="restore-title"><h2 id="restore-title">A draft is kept on this device</h2><p>This belongs to your signed-in account. Restore it only if you trust this device. Device drafts are not encrypted or an online save.</p><div className={styles.actions}><button className={styles.secondary} onClick={() => {
      const current = readDeviceDraft(localKey, context.accountId);
      if (JSON.stringify(current) !== JSON.stringify(restore)) {
        setRestore(current);
        setDeviceStatus("The device draft changed elsewhere. Choose whether to restore the current draft.");
        return;
      }
      const claimed = { ...restore, ownerId: deviceOwnerId };
      if (!saveDeviceDraft(localKey, claimed, restore)) {
        setDeviceStatus("The device draft could not be claimed. It has not been restored or saved online.");
        return;
      }
      writer.retire();
      const recovered = new SessionWriter(context.ensureBook, restore.recovery.session, restore.recovery, context.book ?? undefined);
      setWriter(recovered); activeWriter.current = recovered; latest.current = restore.form; setForm(restore.form); setAcknowledged(""); setDeviceOptIn(true); setRestore(null); setStatus("Device draft restored. Not yet saved online.");
      if (recovered.snapshot().conflict) showFailure(new LogbookError("This entry changed elsewhere. Your text has been kept. Review the online version or save your text as a new entry.", 409));
    }}>Restore device draft</button><button className={styles.danger} onClick={() => { if (clearDeviceDraft(localKey, restore)) setRestore(readDeviceDraft(localKey, context.accountId)); else setDeviceStatus("Device storage is unavailable. The stored draft could not be removed."); }}>Discard device draft</button></div></section>}
    <div className={styles.grid}><section className={styles.panel}>
      <form ref={formRef} className={styles.form} noValidate onSubmit={(event) => { event.preventDefault(); void save(true); }}>
        <p className={styles.muted}>Required: date, timezone, session type and What happened. Everything else is optional.</p>
        {Object.keys(errors).length > 0 && <div role="alert" className={styles.alert}><p>Please check these fields. Your text has been kept.</p><ul>{Object.entries(errors).map(([key, message]) => <li key={key}><a href={`#${key}`} onClick={(event) => { event.preventDefault(); focusError({ [key]: message }); }}>{message}</a></li>)}</ul></div>}
        <div className={styles.field}><label htmlFor="session_date">Date <span>(required)</span></label><input {...fieldProps("session_date")} className={styles.input} type="date" value={form.session_date} onChange={(event) => update("session_date", event.target.value)} aria-required="true" />{errorFor("session_date")}
          <label htmlFor="session_timezone" className={styles.muted}>Sailing timezone (required)</label><input {...fieldProps("session_timezone")} className={styles.input} value={form.session_timezone} onChange={(event) => update("session_timezone", event.target.value)} placeholder="e.g. Asia/Singapore" autoComplete="off" aria-required="true" /><p className={styles.muted}>Today follows this timezone. Travelling later won’t shift this date.</p>{errorFor("session_timezone")}</div>
        <fieldset className={styles.types} aria-describedby={errors.session_type ? "session_type-error" : undefined}><legend>Session type (required)</legend><div className={styles.typeChoices}>{(["training", "racing", "recreational"] as const).map((type) => <label className={styles.typeChoice} key={type}><input id={type === "training" ? "session_type" : `type-${type}`} type="radio" name="session_type" value={type} checked={form.session_type === type} onChange={() => update("session_type", type)} required />{titleCase(type)}</label>)}</div>{errorFor("session_type")}</fieldset>
        {textField("what_happened", "What happened?", true)}
        {textField("next_action", "Next time I will…")}
        <div><button type="button" ref={detailsButton} className={styles.detailsToggle} aria-expanded={details} aria-controls="sail-details" onClick={() => details ? closeDetails() : openDetails()}><span><strong><Plus size={16} className="inline" aria-hidden="true" /> Add details (optional)</strong><span className={styles.muted}>Duration, conditions, boat and focus</span></span><ChevronDown size={19} aria-hidden="true" /></button>
          {details && <section id="sail-details" className={styles.detailsMobile} aria-label="Optional sail details"><div className={styles.details}><h2 tabIndex={-1}>A little more context</h2><p className={styles.muted}>Only add what is useful. No equipment is required.</p>
            <div className={styles.row}><div className={styles.field}><label htmlFor="duration_minutes">Duration <span>(optional, minutes)</span></label><input {...fieldProps("duration_minutes")} type="number" inputMode="numeric" min={1} max={1440} step={1} className={styles.input} value={form.duration_minutes} onChange={(event) => update("duration_minutes", event.target.value)} placeholder="Unknown" />{errorFor("duration_minutes")}</div>{selectField("class_key", "Boat / class", [...SAILING_CLASS_REGISTRY, { key: "other", label: "Other" }])}</div>
            <div className={styles.field}><label htmlFor="location_label">Location <span>(optional)</span></label><input {...fieldProps("location_label")} className={styles.input} value={form.location_label} onChange={(event) => update("location_label", event.target.value)} placeholder="A place you’ll remember" />{errorFor("location_label")}</div>
            {selectField("wind_band", "Wind", ["light", "medium", "strong"].map((key) => ({ key, label: titleCase(key) })))}<p className={styles.muted}>Your estimate, not a forecast. Choose Not recorded to clear.</p>
            <fieldset className={styles.types}><legend>Focus areas (optional, up to 3)</legend><div className={styles.tags}>{FOCUS_TAGS.map((tag) => <button type="button" name={tag === "starts" ? "focus_tags" : undefined} className={styles.tag} key={tag} aria-pressed={form.focus_tags.includes(tag)} onClick={() => {
              if (form.focus_tags.includes(tag)) update("focus_tags", form.focus_tags.filter((item) => item !== tag));
              else if (form.focus_tags.length < 3) update("focus_tags", [...form.focus_tags, tag]);
              else setErrors((current) => ({ ...current, focus_tags: "Choose up to 3 focus areas." }));
            }}>{form.focus_tags.includes(tag) ? "✓ " : ""}{titleCase(tag)}</button>)}</div>{errorFor("focus_tags")}</fieldset>
            <button type="button" className={styles.secondary} aria-expanded={more} onClick={() => setMore(!more)}>More conditions & reflection {more ? "−" : "+"}</button>
            {more && <><div className={styles.row}>{selectField("sea_state", "Sea state", ["flat", "choppy", "rough"].map((key) => ({ key, label: titleCase(key) })))}{selectField("current_strength", "Current strength", ["none", "weak", "moderate", "strong"].map((key) => ({ key, label: titleCase(key) })))}</div>{textField("what_went_well", "What went well?")}{textField("what_to_improve", "What to improve?")}
              <h3>Private · Self-reported finish (optional)</h3><p className={styles.muted}>One remembered finish. Never official, published or used in rankings. Leave blank if not useful.</p><div className={styles.field}><label htmlFor="personal_label">Result label (optional)</label><input {...fieldProps("personal_label")} className={styles.input} value={form.personal_label} onChange={(event) => update("personal_label", event.target.value)} />{errorFor("personal_label")}</div><div className={styles.row}>{(["finish_position", "fleet_size"] as const).map((key) => <div className={styles.field} key={key}><label htmlFor={key}>{key === "finish_position" ? "Finish position" : "Fleet size"} (optional)</label><input {...fieldProps(key)} className={styles.input} type="number" min={1} step={1} inputMode="numeric" value={form[key]} onChange={(event) => update(key, event.target.value)} />{errorFor(key)}</div>)}</div></>}
            <button type="button" className={styles.secondary} onClick={closeDetails}>Done — back to entry</button>
          </div></section>}
        </div>
        <div className={styles.footer}>
          <p role="status" aria-live="polite" className={styles.status}>{status}</p>
          {failure && <div role="alert" className={styles.alert}><p>{failure.status === 401 ? "Your sign-in needs attention. Your text is still here; sign in as the same account before retrying." : failure.status === 409 ? failure.message : failureAction === "discard" ? "Discard was not confirmed online. Your text is still here. Keep this page open and retry discard." : "Not saved online. We could not save your latest changes. Your text is still here. Keep this page open and try again."}</p>{failure.status === 401 && <Link className={styles.secondary} href={`/login?next=${encodeURIComponent(returnPath)}`} target="_blank" rel="noopener noreferrer">Sign in in a new tab</Link>}<div className={styles.actions}>{failure.status !== 409 && <button type="button" className={styles.secondary} disabled={busy} onClick={() => failureAction === "discard" ? void discard() : void save(submitted.current)}>{failureAction === "discard" ? "Retry discard" : "Retry save"}</button>}{failure.status === 409 && <><button type="button" className={styles.secondary} onClick={() => void reviewOnline()}>Review newer version</button><button type="button" className={styles.secondary} onClick={() => void copyAsNew()}>Save my text as a new entry</button></>}</div></div>}
          {onlineReview && <section className={styles.notice}><h2>Online version — your text above is unchanged</h2><SessionCard session={onlineReview} full actions={false} /><button type="button" className={styles.secondary} onClick={() => setOnlineReview(null)}>Close comparison</button></section>}
          <div className={styles.actions}><button type="submit" className={styles.primary} disabled={busy || Boolean(restore)}>{busy ? "Saving…" : initial?.status === "saved" && writer.current?.id === initial.id ? "Save changes" : "Save entry"}</button><button type="button" className={styles.danger} disabled={busy} onClick={() => void discard()}>{initial?.status === "saved" ? "Cancel edits" : "Discard draft"}</button></div>
          <div><label className={styles.check}><input type="checkbox" checked={deviceOptIn} onChange={(event) => { deviceOptInRef.current = event.target.checked; setDeviceOptIn(event.target.checked); if (!event.target.checked) { const cleared = clearDeviceDraft(localKey, deviceOwner()); setDeviceStatus(cleared ? "Device recovery turned off for this editor." : "The device draft could not be removed. Clear your browser storage."); } }} />Keep draft on this device</label><p className={styles.muted}>Use only on a device you trust. This is not an online save. Browser storage is not encrypted.</p>{deviceStatus && <p className={styles.muted} role="status">{deviceStatus}</p>}</div>
        </div>
      </form>
    </section><aside className={styles.aside}><Sailboat size={30} aria-hidden="true" /><h2>Make the next sail count.</h2><p>One sentence is enough. Remember what you noticed, and choose one thing to try next time.</p><hr className={styles.divider} /><p>No claimed profile, official result or equipment is needed.</p><p className={styles.muted}>Your reflection stays private. Self-reported finishes never change official scores. Official result linking is not available in this release.</p></aside></div>
  </div>;
}

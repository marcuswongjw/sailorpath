"use client";

import { adminJson } from "./adminFetch";

import { useState, useEffect } from "react";
import Link from "next/link";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { invalidateAdminSummaries } from "./invalidateAdminSummaries";
import {
  UserCheck,
  CheckCircle,
  XCircle,
  Mail,
  ShieldQuestion,
  Save,
  Unlink,
  UserPlus,
  X,
  Search,
  ExternalLink,
} from "lucide-react";
import {
  relationLabel,
  type ClaimRelation,
} from "@/lib/claimRelation";
import { useFeedback } from "@/components/ui/FeedbackProvider";
import { AdminEmptyState } from "@/components/admin/AdminEmptyState";
import { Inbox } from "lucide-react";
import { adminQueryKeys } from "@/components/admin/adminQueryKeys";
import { AdminQueueStatus } from "@/components/admin/AdminQueueStatus";

type ClaimRow = {
  id: string;
  sailorId: string;
  status: string;
  relation?: string | null;
  effectiveRelation?: ClaimRelation | null;
  note: string | null;
  sailorName: string;
  sailorHandle: string;
  sailorSailNumber?: string | null;
  sailorClub?: string | null;
  sailorOwnerRelation?: string | null;
  requesterEmail: string;
  requesterName: string;
  requesterRole?: string | null;
  source?: string | null;
  heardAbout?: string | null;
  createdAt: string;
};

type ChangedField = { from: unknown; to: unknown };

type ClaimedProfileUpdateDetails = {
  changedFields?: Record<string, ChangedField>;
  fieldDescriptions?: string[];
  actorRelation?: string;
  sailorHandle?: string;
};

const PROFILE_FIELD_LABELS: Record<string, string> = {
  avatarUrl: "Profile photo URL",
  bio: "Biography",
  club: "Club",
  dob: "Date of birth",
  equipmentNotes: "Optimist equipment notes",
  equipmentNotesIlca4: "ILCA 4 equipment notes",
  foilBrand: "Optimist foil brand",
  foilBrandIlca4: "ILCA 4 foil brand",
  handle: "Profile address",
  hullBrand: "Optimist hull brand",
  hullBrandIlca4: "ILCA 4 hull brand",
  instagram: "Instagram",
  isPublicDob: "Show date of birth",
  isPublicWeight: "Show weight",
  mast: "Optimist mast",
  mastIlca4: "ILCA 4 mast",
  sailMake: "Optimist sail make",
  sailMakeIlca4: "ILCA 4 sail make",
  sailNumber: "Optimist sail number",
  sailNumberIlca4: "ILCA 4 sail number",
  boardNumber: "Board number",
  sailingJourney: "Sailing journey",
  school: "School",
  weight: "Weight",
};

function parseClaimedProfileUpdateDetails(
  details: unknown
): ClaimedProfileUpdateDetails | null {
  if (!details) return null;
  try {
    const parsed = typeof details === "string" ? JSON.parse(details) : details;
    return parsed && typeof parsed === "object"
      ? (parsed as ClaimedProfileUpdateDetails)
      : null;
  } catch {
    return null;
  }
}

function auditValue(value: unknown): string {
  if (value === null || value === undefined || value === "") return "Not set";
  if (typeof value === "boolean") return value ? "Yes" : "No";
  if (typeof value === "object") {
    try {
      return JSON.stringify(value);
    } catch {
      return String(value);
    }
  }
  return String(value);
}

function isHttpUrl(value: unknown): value is string {
  return typeof value === "string" && /^https?:\/\//i.test(value);
}

function AuditValue({ value }: { value: unknown }) {
  const formatted = auditValue(value);
  if (isHttpUrl(value)) {
    return (
      <a
        href={value}
        target="_blank"
        rel="noreferrer"
        className="inline-flex max-w-full items-center gap-1 break-all text-orange-300 underline decoration-orange-300/40 underline-offset-2 hover:text-orange-200"
      >
        <span>{formatted}</span>
        <ExternalLink className="h-3 w-3 shrink-0" aria-hidden={true} />
      </a>
    );
  }
  return <span className={formatted === "Not set" ? "italic text-slate-500" : ""}>{formatted}</span>;
}

const RELATIONS: ClaimRelation[] = ["parent", "sailor", "other"];

export function ClaimsAdminPanel({ isSuperadmin }: { isSuperadmin: boolean }) {
  const { toast, confirm } = useFeedback();
  const queryClient = useQueryClient();
  const [filter, setFilter] = useState<
    "all" | "pending" | "approved" | "rejected" | "updates"
  >("pending");
  /** Per-claim relation selection before approve / update */
  const [relationDraft, setRelationDraft] = useState<
    Record<string, ClaimRelation>
  >({});
  const [busyId, setBusyId] = useState<string | null>(null);

  const updatesQuery = useQuery({
    queryKey: ["admin", "claimed-profile-updates"],
    enabled: isSuperadmin && filter === "updates",
    queryFn: async ({ signal }) => {
      const data = await adminJson<{ changes?: unknown[] }>(
        "/api/admin/change-log?days=30&limit=100", { signal });
      const allChanges = (data.changes || []) as Array<{
        id: string;
        createdAt: string;
        actorEmail: string | null;
        action: string;
        entityType: string;
        entityId: string | null;
        entityLabel: string | null;
        summary: string;
        details: unknown;
      }>;
      return allChanges.filter((c) => c.action === "claimed_profile.updated");
    },
  });
  const claimedUpdates = updatesQuery.data || [];

  // Assign user to sailor state
  const [isAssignOpen, setIsAssignOpen] = useState(false);
  const [assignUserId, setAssignUserId] = useState("");
  const [assignUserQuery, setAssignUserQuery] = useState("");
  const [assignUsers, setAssignUsers] = useState<
    Array<{ id: string; email: string; fullName: string; role: string }>
  >([]);
  const [assignUserLoading, setAssignUserLoading] = useState(false);
  const [selectedUser, setSelectedUser] = useState<{
    id: string;
    email: string;
    fullName: string;
  } | null>(null);

  const [assignSailorId, setAssignSailorId] = useState("");
  const [assignSailorQuery, setAssignSailorQuery] = useState("");
  const [assignSailors, setAssignSailors] = useState<
    Array<{ id: string; name: string; sailNumber: string | null; club: string | null }>
  >([]);
  const [assignSailorLoading, setAssignSailorLoading] = useState(false);
  const [selectedSailor, setSelectedSailor] = useState<{
    id: string;
    name: string;
    sailNumber: string | null;
    club: string | null;
  } | null>(null);

  const [assignRelation, setAssignRelation] = useState<ClaimRelation>("parent");
  const [assignNote, setAssignNote] = useState("");
  const [isSubmittingAssign, setIsSubmittingAssign] = useState(false);

  useEffect(() => {
    const trimmed = assignUserQuery.trim();
    if (trimmed.length < 2) {
      const timer = window.setTimeout(() => setAssignUsers([]), 0);
      return () => window.clearTimeout(timer);
    }
    const timer = window.setTimeout(async () => {
      setAssignUserLoading(true);
      try {
        const res = await fetch(`/api/admin/users?q=${encodeURIComponent(trimmed)}`);
        const data = await res.json();
        setAssignUsers(data.users || []);
      } catch {
        setAssignUsers([]);
      } finally {
        setAssignUserLoading(false);
      }
    }, 250);
    return () => window.clearTimeout(timer);
  }, [assignUserQuery]);

  useEffect(() => {
    const trimmed = assignSailorQuery.trim();
    if (trimmed.length < 2) {
      const timer = window.setTimeout(() => setAssignSailors([]), 0);
      return () => window.clearTimeout(timer);
    }
    const timer = window.setTimeout(async () => {
      setAssignSailorLoading(true);
      try {
        const res = await fetch(`/api/admin/sailors?q=${encodeURIComponent(trimmed)}&limit=15`);
        const data = await res.json();
        setAssignSailors(data.sailors || []);
      } catch {
        setAssignSailors([]);
      } finally {
        setAssignSailorLoading(false);
      }
    }, 250);
    return () => window.clearTimeout(timer);
  }, [assignSailorQuery]);

  const resetAssignForm = () => {
    setSelectedUser(null);
    setSelectedSailor(null);
    setAssignUserId("");
    setAssignSailorId("");
    setAssignUserQuery("");
    setAssignSailorQuery("");
    setAssignUsers([]);
    setAssignSailors([]);
    setAssignNote("");
    setAssignRelation("parent");
  };

  const handleAssignSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!assignUserId || !assignSailorId) {
      toast.error("Please select both a user account and a sailor profile.");
      return;
    }
    setIsSubmittingAssign(true);
    try {
      const res = await fetch("/api/admin/claims", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          userId: assignUserId,
          sailorId: assignSailorId,
          relation: assignRelation,
          note: assignNote || "Assigned directly by admin",
        }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Failed to assign user to sailor");
      toast.success(
        data.alreadyLinked
          ? `${selectedUser?.email || "This user"} is already linked to ${selectedSailor?.name || "this sailor"}.`
          : `Invitation sent to ${selectedUser?.email || "the user"}. They need to accept the link to ${selectedSailor?.name || "the sailor"}.`
      );
      setIsAssignOpen(false);
      resetAssignForm();
      await claimsQuery.refetch();
      invalidateAdminSummaries(queryClient);
    } catch (err: unknown) {
      toast.error(err instanceof Error ? err.message : "Assignment failed");
    } finally {
      setIsSubmittingAssign(false);
    }
  };

  const claimsQuery = useQuery({
    queryKey: adminQueryKeys.claims(),
    enabled: isSuperadmin,
    queryFn: async ({ signal }) => {
      const data = await adminJson<{ claims?: ClaimRow[] }>("/api/admin/claims", { signal });
      return (data.claims || []) as ClaimRow[];
    },
  });
  const claims = claimsQuery.data ?? [];
  const loading = claimsQuery.isFetching;
  const error =
    claimsQuery.error instanceof Error ? claimsQuery.error.message : null;

  const patch = async (
    id: string,
    body: Record<string, unknown>
  ): Promise<void> => {
    if (!isSuperadmin) {
      toast.error("Superadmin only");
      return;
    }
    setBusyId(id);
    try {
      const res = await fetch("/api/admin/claims", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ id, ...body }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Update failed");
      await claimsQuery.refetch();
      invalidateAdminSummaries(queryClient);
    } catch (e: unknown) {
      toast.error(e instanceof Error ? e.message : "Failed");
    } finally {
      setBusyId(null);
    }
  };

  const visible = claims.filter((c) =>
    filter === "all" ? true : c.status === filter
  );

  return (
    <div className="w-full min-w-0 space-y-4">
      <div className="glass-panel rounded-2xl border border-white/5 p-5 w-full">
        <h3 className="text-sm font-bold text-white flex items-center gap-2 uppercase tracking-wider">
          <UserCheck className="h-4 w-4 text-orange-500" />
          Profile claim requests
        </h3>
        <p className="text-xs text-slate-500 mt-1 leading-relaxed">
          Set <strong className="text-slate-300">Parent</strong> or{" "}
          <strong className="text-slate-300">Sailor</strong> when approving.
          That updates account role (except superadmin) and how the owner
          dashboard is labelled. You can change the role later on approved
          claims.
        </p>
      </div>

      <div className="glass-panel rounded-2xl border border-sky-500/20 bg-sky-500/[0.04] p-5 w-full">
        <h4 className="text-xs font-black text-sky-300 uppercase tracking-wider flex items-center gap-2">
          <ShieldQuestion className="h-4 w-4" />
          How to verify a claim
        </h4>
        <ul className="mt-3 space-y-2 text-[13px] text-slate-400 leading-relaxed">
          <li>
            <strong className="text-slate-200">1. Email identity</strong> —
            match signup email to a known parent/sailor contact.
          </li>
          <li>
            <strong className="text-slate-200">2. Relation</strong> — use the
            dropdown (Parent / Sailor / Other). Pre-filled from their claim
            form when present.
          </li>
          <li>
            <strong className="text-slate-200">3. Note</strong> — sail number +
            club should match the profile.
          </li>
          <li>
            <strong className="text-slate-200">4. Unclaim</strong> — if the wrong
            person was approved, Unlink owner clears ownership so they can
            re-claim.
          </li>
        </ul>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap gap-2">
          {(["pending", "approved", "rejected", "updates", "all"] as const).map((f) => (
            <button
              key={f}
              type="button"
              onClick={() => setFilter(f)}
              className={`rounded-full px-3 py-1.5 text-[13px] font-bold capitalize ${
                filter === f
                  ? "bg-[var(--sp-harbour-teal)] text-white"
                  : "bg-white/5 text-slate-400 border border-white/10"
              }`}
            >
              {f === "updates" ? "Profile Updates" : f}
              {f === "pending" && (
                <span className="ml-1 opacity-70">
                  ({claims.filter((c) => c.status === "pending").length})
                </span>
              )}
              {f === "approved" && (
                <span className="ml-1 opacity-70">
                  ({claims.filter((c) => c.status === "approved").length})
                </span>
              )}
              {f === "rejected" && (
                <span className="ml-1 opacity-70">
                  ({claims.filter((c) => c.status === "rejected").length})
                </span>
              )}
              {f === "updates" && (
                <span className="ml-1 opacity-70">
                  ({claimedUpdates.length})
                </span>
              )}
            </button>
          ))}
        </div>

        {isSuperadmin && (
          <button
            type="button"
            onClick={() => setIsAssignOpen(true)}
            className="sp-btn-primary px-3.5 py-1.5 text-xs font-bold flex items-center gap-1.5 shadow-xs"
          >
            <UserPlus className="h-3.5 w-3.5" />
            <span>Assign User to Sailor</span>
          </button>
        )}
      </div>

      <AdminQueueStatus
        loading={claimsQuery.isPending}
        error={error}
        onRetry={() => void claimsQuery.refetch()}
        label="claims"
      />

      {filter === "updates" ? (
        <div className="w-full space-y-3">
          {updatesQuery.isPending ? (
            <p role="status" className="text-sm text-slate-600">Loading profile updates…</p>
          ) : updatesQuery.isError ? (
            <div role="alert" className="text-sm text-rose-700">
              Profile updates could not load.
              <button type="button" className="ml-3 min-h-11 font-bold underline"
                onClick={() => void updatesQuery.refetch()}>Retry updates</button>
            </div>
          ) : claimedUpdates.length === 0 ? (
            <AdminEmptyState
              icon={Inbox}
              title="No claimed profile updates yet"
              description="When parents or sailors edit their claimed profile details (age, sail number, equipment, etc.), changes are recorded here as recognised and final."
            />
          ) : (
            claimedUpdates.map((item) => {
              const parsedDetails = parseClaimedProfileUpdateDetails(item.details);
              const changedFields = Object.entries(
                parsedDetails?.changedFields || {}
              );
              const sailorUrl = parsedDetails?.sailorHandle
                ? `/${parsedDetails.sailorHandle}`
                : item.entityId
                ? `/sailors/${item.entityId}`
                : null;

              return (
                <div
                  key={item.id}
                  className="glass-card rounded-xl border border-white/5 p-4 sm:p-5 space-y-3 text-left"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div>
                      <div className="flex items-center gap-2">
                        <h4 className="font-bold text-white text-sm">
                          {item.entityLabel || "Claimed Sailor"}
                        </h4>
                        <span className="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase bg-emerald-500/20 text-emerald-300 border border-emerald-500/40">
                          Recognised & Final
                        </span>
                      </div>
                      <p className="text-xs text-slate-400 mt-0.5">
                        Updated by {item.actorEmail || "parent/sailor"}{" "}
                        {parsedDetails?.actorRelation ? `(${parsedDetails.actorRelation})` : ""} ·{" "}
                        {item.createdAt ? new Date(item.createdAt).toLocaleString() : "Recently"}
                      </p>
                    </div>
                    {sailorUrl && (
                      <Link
                        href={sailorUrl}
                        target="_blank"
                        className="text-xs font-bold text-orange-400 hover:text-orange-300 flex items-center gap-1.5 transition-colors"
                      >
                        <span>View Profile</span>
                        <ExternalLink className="h-3 w-3" />
                      </Link>
                    )}
                  </div>

                  {changedFields.length > 0 ? (
                    <div className="overflow-hidden rounded-xl border border-white/10 bg-white/5">
                      <div className="border-b border-white/10 px-3 py-2 text-[11px] font-bold uppercase tracking-wider text-slate-400">
                        Changes
                      </div>
                      <dl className="divide-y divide-white/10">
                        {changedFields.map(([field, change]) => (
                          <div
                            key={field}
                            className="grid gap-2 px-3 py-3 text-xs sm:grid-cols-[minmax(9rem,0.7fr)_minmax(0,1fr)_auto_minmax(0,1fr)] sm:items-start"
                          >
                            <dt className="font-bold text-slate-200">
                              {PROFILE_FIELD_LABELS[field] || field}
                            </dt>
                            <dd className="min-w-0 rounded-lg bg-black/20 px-2.5 py-2 text-slate-300">
                              <span className="mb-1 block text-[10px] font-bold uppercase tracking-wide text-slate-500">
                                Previous
                              </span>
                              <AuditValue value={change.from} />
                            </dd>
                            <span className="hidden pt-2 text-slate-600 sm:block" aria-hidden={true}>
                              →
                            </span>
                            <dd className="min-w-0 rounded-lg bg-emerald-500/[0.07] px-2.5 py-2 text-emerald-100">
                              <span className="mb-1 block text-[10px] font-bold uppercase tracking-wide text-emerald-400/70">
                                New
                              </span>
                              <AuditValue value={change.to} />
                            </dd>
                          </div>
                        ))}
                      </dl>
                    </div>
                  ) : parsedDetails?.fieldDescriptions && parsedDetails.fieldDescriptions.length > 0 ? (
                    <div className="rounded-xl border border-white/10 bg-white/5 p-3">
                      <p className="mb-1 text-[11px] font-bold uppercase tracking-wider text-slate-400">
                        Changes
                      </p>
                      <ul className="list-inside list-disc space-y-1 text-xs text-slate-200">
                        {parsedDetails.fieldDescriptions.map((desc, idx) => (
                          <li key={idx} className="break-words text-[11px]">
                            {desc}
                          </li>
                        ))}
                      </ul>
                    </div>
                  ) : (
                    <p className="text-xs text-slate-300 bg-white/5 rounded-xl p-3 border border-white/10">
                      {item.summary}
                    </p>
                  )}
                </div>
              );
            })
          )}
        </div>
      ) : (
        <div className="w-full space-y-3">
          {visible.map((c) => {
          const effectiveRelation = (c.effectiveRelation || "parent") as ClaimRelation;
          const draft = relationDraft[c.id] ||
            (RELATIONS.includes(effectiveRelation) ? effectiveRelation : "parent");
          const busy = busyId === c.id;
          return (
            <div
              key={c.id}
              className="glass-card rounded-xl border border-white/5 px-4 py-4 w-full grid grid-cols-1 lg:grid-cols-12 gap-4"
            >
              <div className="lg:col-span-4 min-w-0">
                <p className="text-[12px] font-bold text-slate-500 uppercase">
                  Sailor profile
                </p>
                <Link
                  href={`/sailors/${c.sailorHandle}`}
                  className="font-bold text-white hover:text-orange-400"
                >
                  {c.sailorName}
                </Link>
                <p className="text-[13px] text-slate-500 mt-0.5 font-mono">
                  /{c.sailorHandle}
                  {c.sailorSailNumber ? ` · ${c.sailorSailNumber}` : ""}
                  {c.sailorClub ? ` · ${c.sailorClub}` : ""}
                </p>
                <span
                  className={`inline-block mt-2 rounded-full px-2 py-0.5 text-[12px] font-black uppercase ${
                    c.status === "pending"
                      ? "bg-amber-500/15 text-amber-300 border border-amber-500/25"
                      : c.status === "approved"
                        ? "bg-emerald-500/15 text-emerald-300 border border-emerald-500/25"
                        : "bg-slate-500/15 text-slate-400 border border-white/10"
                  }`}
                >
                  {c.status}
                </span>
                {c.status === "approved" && c.effectiveRelation && (
                  <p className="text-[13px] text-slate-500 mt-1.5">
                    Linked as:{" "}
                    <span className="text-slate-300 font-semibold">
                      {relationLabel(
                        c.effectiveRelation as ClaimRelation
                      )}
                    </span>
                  </p>
                )}
              </div>

              <div className="lg:col-span-4 min-w-0">
                <p className="text-[12px] font-bold text-slate-500 uppercase flex items-center gap-1">
                  <Mail className="h-3 w-3" />
                  Signup email (account)
                </p>
                <a
                  href={`mailto:${c.requesterEmail}`}
                  className="text-sm font-bold text-orange-300 hover:text-orange-200 break-all"
                >
                  {c.requesterEmail || "—"}
                </a>
                {c.requesterName && (
                  <p className="text-[13px] text-slate-500 mt-1">
                    Display name: {c.requesterName}
                  </p>
                )}
                {c.requesterRole && (
                  <p className="text-[13px] text-slate-600 mt-0.5">
                    Account role:{" "}
                    <span className="font-mono text-slate-400">
                      {c.requesterRole}
                    </span>
                  </p>
                )}
                {c.heardAbout && (
                  <div className="mt-2 rounded-lg bg-orange-500/10 border border-orange-500/20 px-2.5 py-1.5 text-xs">
                    <span className="text-slate-400 font-medium">Heard about via: </span>
                    <strong className="text-orange-300 font-semibold">{c.heardAbout}</strong>
                  </div>
                )}
                {c.note && (
                  <div className="mt-2 rounded-lg bg-white/5 border border-white/5 px-2.5 py-2">
                    <p className="text-[12px] font-bold text-slate-500 uppercase">
                      Verification note
                    </p>
                    <p className="text-[13px] text-slate-300 mt-0.5 whitespace-pre-wrap">
                      {c.note}
                    </p>
                  </div>
                )}
              </div>

              <div className="lg:col-span-4 flex flex-col gap-2 justify-center">
                <label className="block">
                  <span className="text-[12px] font-bold text-slate-500 uppercase">
                    Role for this profile
                  </span>
                  <select
                    value={draft}
                    disabled={busy || !isSuperadmin}
                    onChange={(e) =>
                      setRelationDraft((prev) => ({
                        ...prev,
                        [c.id]: e.target.value as ClaimRelation,
                      }))
                    }
                    className="mt-1 w-full rounded-lg bg-slate-950 border border-white/10 px-2.5 py-2 text-[13px] text-white font-semibold"
                  >
                    {RELATIONS.map((r) => (
                      <option key={r} value={r}>
                        {relationLabel(r)}
                      </option>
                    ))}
                  </select>
                </label>

                {c.status === "pending" && c.source === "admin" && (
                  <div className="space-y-2">
                    <p className="text-[13px] font-semibold text-amber-200">
                      Waiting for {c.requesterEmail} to accept this request.
                    </p>
                    <button
                      type="button"
                      disabled={busy}
                      onClick={() => void patch(c.id, { status: "rejected" })}
                      className="inline-flex items-center justify-center gap-1 rounded-full bg-white px-3 py-2 text-[15px] font-bold text-[var(--sp-charcoal)] border border-[var(--sp-cool-veil)] disabled:opacity-50"
                    >
                      <XCircle className="h-3.5 w-3.5" />
                      Cancel invitation
                    </button>
                  </div>
                )}

                {c.status === "pending" && c.source !== "admin" && (
                  <div className="flex flex-col sm:flex-row gap-2">
                    <button
                      type="button"
                      disabled={busy}
                      onClick={() => {
                        void (async () => {
                          const ok = await confirm({
                            title: `Approve ${c.sailorName} as ${relationLabel(draft)}?`,
                            message:
                              `Sailor: ${c.sailorName}\n` +
                              `Sail number: ${c.sailorSailNumber || "not set"}\n` +
                              `Requester: ${c.requesterEmail || "not set"}\n` +
                              `Relation: ${relationLabel(draft)}`,
                            confirmLabel: `Approve as ${relationLabel(draft)}`,
                          });
                          if (!ok) return;
                          await patch(c.id, {
                            status: "approved",
                            relation: draft,
                            setAccountRole: true,
                          });
                        })();
                      }}
                      className="inline-flex items-center justify-center gap-1 rounded-full bg-emerald-600 px-3 py-2 text-[15px] font-bold text-white flex-1 disabled:opacity-50"
                    >
                      <CheckCircle className="h-3.5 w-3.5" />
                      Approve as {relationLabel(draft)}
                    </button>
                    <button
                      type="button"
                      disabled={busy}
                      onClick={() => {
                        void (async () => {
                          const ok = await confirm({
                            title: `Reject claim for ${c.sailorName}?`,
                            message:
                              `Sailor: ${c.sailorName}\n` +
                              `Sail number: ${c.sailorSailNumber || "not set"}\n` +
                              `Requester: ${c.requesterEmail || "not set"}\n` +
                              `Relation: ${relationLabel(draft)}`,
                            confirmLabel: "Reject claim",
                            tone: "danger",
                          });
                          if (!ok) return;
                          await patch(c.id, { status: "rejected" });
                        })();
                      }}
                      className="inline-flex items-center justify-center gap-1 rounded-full bg-white px-3 py-2 text-[15px] font-bold text-[var(--sp-charcoal)] border border-[var(--sp-cool-veil)] disabled:opacity-50"
                    >
                      <XCircle className="h-3.5 w-3.5" />
                      Reject
                    </button>
                  </div>
                )}

                {c.status === "approved" && (
                  <div className="flex flex-col sm:flex-row gap-2">
                    <button
                      type="button"
                      disabled={busy}
                      onClick={() =>
                        void patch(c.id, {
                          relation: draft,
                          setAccountRole: true,
                        })
                      }
                      className="inline-flex items-center justify-center gap-1 rounded-full bg-sky-600 px-3 py-2 text-[15px] font-bold text-white flex-1 disabled:opacity-50"
                    >
                      <Save className="h-3.5 w-3.5" />
                      Update role
                    </button>
                    <button
                      type="button"
                      disabled={busy}
                      onClick={() => {
                        void (async () => {
                          const ok = await confirm({
                            title: `Unlink owner from ${c.sailorName}?`,
                            message:
                              `Sailor: ${c.sailorName}\n` +
                              `Requester claim will stay in history as unlinked.\n\n` +
                              `This claimant's approved link is removed; other approved accounts keep their access.\n\n` +
                              `If this claimant is the primary owner, the earliest-created remaining approved claim becomes primary. If none remain, primary ownership is cleared. Account roles are unchanged.`,
                            confirmLabel: "Unlink owner",
                            tone: "danger",
                          });
                          if (!ok) return;
                          await patch(c.id, { unclaim: true });
                        })();
                      }}
                      className="inline-flex items-center justify-center gap-1 rounded-full border border-rose-500/30 bg-rose-500/10 px-3 py-2 text-[15px] font-bold text-[var(--sp-color-error)] disabled:opacity-50"
                    >
                      <Unlink className="h-3.5 w-3.5" />
                      Unlink
                    </button>
                  </div>
                )}

                <p className="text-[13px] text-slate-600 font-mono">
                  {c.createdAt
                    ? new Date(c.createdAt).toLocaleString()
                    : ""}
                </p>
              </div>
            </div>
          );
        })}
        {!loading && visible.length === 0 && (
          <div className="w-full">
            <AdminEmptyState
              icon={Inbox}
              title={
                filter === "all"
                  ? "No claims yet"
                  : `No ${filter} claims`
              }
              description="When parents or sailors submit a profile claim, they show up here for review."
            />
          </div>
        )}
      </div>
      )}
      {/* Assign User to Sailor Modal */}
      {isAssignOpen && (
        <div className="fixed inset-0 z-50 bg-black/60 backdrop-blur-xs flex items-center justify-center p-4">
          <div className="bg-[var(--sp-warm-white)] border border-[var(--sp-cool-veil)] rounded-3xl p-6 max-w-lg w-full space-y-4 shadow-2xl text-[var(--sp-harbour-shadow)]">
            <div className="flex items-center justify-between border-b border-[var(--sp-cool-veil)] pb-3">
              <div className="flex items-center gap-2">
                <div className="h-8 w-8 rounded-xl bg-[var(--sp-racing-mist)]/40 flex items-center justify-center text-[var(--sp-racing-deep)]">
                  <UserPlus className="h-4 w-4" />
                </div>
                <div>
                  <h3 className="text-base font-black font-display text-[var(--sp-harbour-shadow)]">
                    Assign User to Sailor
                  </h3>
                  <p className="text-[13px] text-[var(--sp-slate-soft)]">
                    Email a registered account and ask them to accept the sailor link.
                  </p>
                </div>
              </div>
              <button
                type="button"
                onClick={() => {
                  setIsAssignOpen(false);
                  resetAssignForm();
                }}
                className="p-1 rounded-lg text-[var(--sp-slate-soft)] hover:text-[var(--sp-harbour-shadow)]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <form onSubmit={handleAssignSubmit} className="space-y-3.5 text-xs">
              {/* User Selection */}
              <div>
                <label className="block font-semibold text-[var(--sp-charcoal-slate)] mb-1">
                  1. Select User Account <span className="text-rose-500">*</span>
                </label>
                {selectedUser ? (
                  <div className="flex items-center justify-between p-2.5 rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)]">
                    <div>
                      <p className="font-bold text-[var(--sp-harbour-shadow)]">{selectedUser.fullName || "User"}</p>
                      <p className="text-[13px] text-[var(--sp-slate-soft)] font-mono">{selectedUser.email}</p>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setSelectedUser(null);
                        setAssignUserId("");
                      }}
                      className="text-xs text-[var(--sp-racing-orange)] hover:underline font-bold"
                    >
                      Change
                    </button>
                  </div>
                ) : (
                  <div className="relative">
                    <input
                      type="text"
                      placeholder="Search user by email or name…"
                      value={assignUserQuery}
                      onChange={(e) => setAssignUserQuery(e.target.value)}
                      className="w-full sp-input py-2 pl-8"
                    />
                    <Search className="absolute left-2.5 top-2.5 h-3.5 w-3.5 text-[var(--sp-slate-soft)]" />
                    {assignUserLoading && (
                      <span className="absolute right-3 top-2.5 text-[13px] text-[var(--sp-slate-soft)]">Searching…</span>
                    )}
                    {assignUsers.length > 0 && (
                      <div className="absolute z-10 top-full left-0 right-0 mt-1 max-h-48 overflow-y-auto rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-lg divide-y divide-[var(--sp-cool-veil)]">
                        {assignUsers.map((u) => (
                          <div
                            key={u.id}
                            onClick={() => {
                              setSelectedUser(u);
                              setAssignUserId(u.id);
                              setAssignUsers([]);
                              setAssignUserQuery("");
                            }}
                            className="p-2.5 hover:bg-[var(--sp-sailcloth)] cursor-pointer text-left transition-colors"
                          >
                            <p className="font-bold text-[var(--sp-harbour-shadow)]">{u.fullName || "Unnamed User"}</p>
                            <p className="text-[13px] text-[var(--sp-slate-soft)] font-mono">{u.email} ({u.role})</p>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                )}
              </div>

              {/* Sailor Selection */}
              <div>
                <label className="block font-semibold text-[var(--sp-charcoal-slate)] mb-1">
                  2. Select Sailor Profile <span className="text-rose-500">*</span>
                </label>
                {selectedSailor ? (
                  <div className="flex items-center justify-between p-2.5 rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)]">
                    <div>
                      <p className="font-bold text-[var(--sp-harbour-shadow)]">{selectedSailor.name}</p>
                      <p className="text-[13px] text-[var(--sp-slate-soft)]">
                        {selectedSailor.sailNumber ? `Sail #${selectedSailor.sailNumber}` : "No sail #"} {selectedSailor.club ? `· ${selectedSailor.club}` : ""}
                      </p>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setSelectedSailor(null);
                        setAssignSailorId("");
                      }}
                      className="text-xs text-[var(--sp-racing-orange)] hover:underline font-bold"
                    >
                      Change
                    </button>
                  </div>
                ) : (
                  <div className="relative">
                    <input
                      type="text"
                      placeholder="Search sailor by name or sail number…"
                      value={assignSailorQuery}
                      onChange={(e) => setAssignSailorQuery(e.target.value)}
                      className="w-full sp-input py-2 pl-8"
                    />
                    <Search className="absolute left-2.5 top-2.5 h-3.5 w-3.5 text-[var(--sp-slate-soft)]" />
                    {assignSailorLoading && (
                      <span className="absolute right-3 top-2.5 text-[13px] text-[var(--sp-slate-soft)]">Searching…</span>
                    )}
                    {assignSailors.length > 0 && (
                      <div className="absolute z-10 top-full left-0 right-0 mt-1 max-h-48 overflow-y-auto rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-lg divide-y divide-[var(--sp-cool-veil)]">
                        {assignSailors.map((s) => (
                          <div
                            key={s.id}
                            onClick={() => {
                              setSelectedSailor(s);
                              setAssignSailorId(s.id);
                              setAssignSailors([]);
                              setAssignSailorQuery("");
                            }}
                            className="p-2.5 hover:bg-[var(--sp-sailcloth)] cursor-pointer text-left transition-colors"
                          >
                            <p className="font-bold text-[var(--sp-harbour-shadow)]">{s.name}</p>
                            <p className="text-[13px] text-[var(--sp-slate-soft)]">
                              {s.sailNumber ? `Sail #${s.sailNumber}` : "No sail #"} {s.club ? `· ${s.club}` : ""}
                            </p>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                )}
              </div>

              {/* Relation */}
              <div>
                <label className="block font-semibold text-[var(--sp-charcoal-slate)] mb-1">
                  3. Account Relationship
                </label>
                <select
                  value={assignRelation}
                  onChange={(e) => setAssignRelation(e.target.value as ClaimRelation)}
                  className="w-full sp-select py-2"
                >
                  <option value="parent">Parent / Guardian</option>
                  <option value="sailor">Sailor (Athlete Direct)</option>
                  <option value="other">Other / Support</option>
                </select>
              </div>

              {/* Note */}
              <div>
                <label className="block font-semibold text-[var(--sp-charcoal-slate)] mb-1">
                  Note (optional)
                </label>
                <input
                  type="text"
                  placeholder="e.g. Assigned by admin via support request"
                  value={assignNote}
                  onChange={(e) => setAssignNote(e.target.value)}
                  className="w-full sp-input py-2"
                />
              </div>

              <div className="flex items-center justify-end gap-2 pt-3 border-t border-[var(--sp-cool-veil)]">
                <button
                  type="button"
                  onClick={() => {
                    setIsAssignOpen(false);
                    resetAssignForm();
                  }}
                  className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] px-4 py-2 text-xs font-bold text-[var(--sp-charcoal-slate)] hover:bg-[var(--sp-cool-veil)]/50"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={!assignUserId || !assignSailorId || isSubmittingAssign}
                  className="sp-btn-primary px-4 py-2 text-xs font-bold flex items-center gap-1.5 shadow-xs disabled:opacity-50"
                >
                  <UserPlus className="h-3.5 w-3.5" />
                  <span>{isSubmittingAssign ? "Sending…" : "Send invitation"}</span>
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}

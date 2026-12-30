"use client";

import { useCallback, useEffect, useMemo, useState } from "react";
import Link from "next/link";
import {
  CheckCircle2,
  Circle,
  Clock,
  Compass,
  ExternalLink,
  Flag,
  Link2,
  PauseCircle,
  Plus,
  Search,
  Sparkles,
  Trash2,
  Trophy,
  Unlink,
} from "lucide-react";
import { AdminWorkspaceLayout } from "@/components/admin/AdminWorkspaceLayout";
import { setAdminLeaveGuard } from "@/components/admin/adminLeaveGuard";
import {
  PATHWAY_STAGES,
  type PathwayItemKind,
  type PathwayItemPriority,
  type PathwayItemStatus,
  type PathwayStageKey,
} from "@/lib/admin/pathway";

type PathwayPlan = {
  id: string;
  sailorId: string | null;
  title: string;
  nearTermGoal: string;
  longTermGoal: string;
  currentStage: PathwayStageKey;
  notes: string | null;
};

type PathwayItem = {
  id: string;
  planId: string;
  stage: PathwayStageKey;
  kind: PathwayItemKind;
  title: string;
  targetDate: string | null;
  status: PathwayItemStatus;
  priority: PathwayItemPriority;
  regattaEventId: string | null;
  metricTarget: string | null;
  notes: string | null;
  sortOrder: number;
  eventName: string | null;
  eventSlug: string | null;
  eventStartDate: string | null;
  eventVenue: string | null;
};

type SailorSearchHit = {
  id: string;
  name: string;
  handle: string;
  club: string | null;
  nationality: string | null;
  gender: string | null;
  sailNumber: string | null;
  sailNumberIlca4: string | null;
  nationalSquadStatus: string | null;
  ilca4NationalList: boolean | null;
};

type RegattaResultRow = {
  id: string;
  rank: number;
  totalScore: number | null;
  nettScore: number | null;
  regattaSlug: string;
  regattaName: string;
  date: string;
  boatClass: string;
  division: string | null;
  totalFleetSize: number | null;
  countsForRanking: boolean;
};

type SailorSnapshot = {
  sailor: SailorSearchHit & { ilca6NationalList: boolean | null };
  stats: {
    totalPublishedRegattas: number;
    podiums: number;
    top10s: number;
    classesRaced: string[];
  };
  recentResults: RegattaResultRow[];
  selectionResults: RegattaResultRow[];
};

type UpcomingEvent = {
  id: string;
  name: string;
  slug: string;
  startDate: string;
  endDate: string | null;
  venue: string | null;
  classes: unknown;
  isSelectionTrial: boolean;
};

const KIND_LABELS: Record<PathwayItemKind, string> = {
  milestone: "Milestone",
  regatta: "Target Regatta",
  training_block: "Training Block",
  checkpoint: "Checkpoint",
};

const STATUS_LABELS: Record<PathwayItemStatus, string> = {
  planned: "Planned",
  in_progress: "In Progress",
  completed: "Completed",
  paused: "Paused",
};

const NEXT_STATUS: Record<PathwayItemStatus, PathwayItemStatus> = {
  planned: "in_progress",
  in_progress: "completed",
  completed: "planned",
  paused: "in_progress",
};

function StatusIcon({ status }: { status: PathwayItemStatus }) {
  if (status === "completed") {
    return <CheckCircle2 className="h-4 w-4 text-emerald-600" aria-hidden="true" />;
  }
  if (status === "in_progress") {
    return <Clock className="h-4 w-4 text-amber-600" aria-hidden="true" />;
  }
  if (status === "paused") {
    return <PauseCircle className="h-4 w-4 text-slate-400" aria-hidden="true" />;
  }
  return <Circle className="h-4 w-4 text-slate-400" aria-hidden="true" />;
}

export function AdminPathwayPlanner() {
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [plan, setPlan] = useState<PathwayPlan | null>(null);
  const [items, setItems] = useState<PathwayItem[]>([]);
  const [snapshot, setSnapshot] = useState<SailorSnapshot | null>(null);
  const [upcomingEvents, setUpcomingEvents] = useState<UpcomingEvent[]>([]);

  // Filters
  const [stageFilter, setStageFilter] = useState<PathwayStageKey | "all">("all");
  const [kindFilter, setKindFilter] = useState<PathwayItemKind | "all">("all");

  // Plan goal editor
  const [editingPlan, setEditingPlan] = useState(false);
  const [planTitle, setPlanTitle] = useState("");
  const [nearTermGoal, setNearTermGoal] = useState("");
  const [longTermGoal, setLongTermGoal] = useState("");
  const [currentStage, setCurrentStage] = useState<PathwayStageKey>("optimist_sgp");
  const [planNotes, setPlanNotes] = useState("");

  // Sailor search
  const [searchQuery, setSearchQuery] = useState("");
  const [searchResults, setSearchResults] = useState<SailorSearchHit[]>([]);
  const [searching, setSearching] = useState(false);

  // New item form
  const [showAddForm, setShowAddForm] = useState(false);
  const [newStage, setNewStage] = useState<PathwayStageKey>("optimist_sgp");
  const [newKind, setNewKind] = useState<PathwayItemKind>("milestone");
  const [newTitle, setNewTitle] = useState("");
  const [newTargetDate, setNewTargetDate] = useState("");
  const [newPriority, setNewPriority] = useState<PathwayItemPriority>("primary");
  const [newMetricTarget, setNewMetricTarget] = useState("");
  const [newRegattaEventId, setNewRegattaEventId] = useState("");
  const [newNotes, setNewNotes] = useState("");

  const applyPathwayPayload = useCallback((data: {
    plan: PathwayPlan | null;
    items?: PathwayItem[];
    snapshot?: SailorSnapshot | null;
    upcomingEvents?: UpcomingEvent[];
  }) => {
    setPlan(data.plan);
    setItems(data.items ?? []);
    setSnapshot(data.snapshot ?? null);
    setUpcomingEvents(data.upcomingEvents ?? []);
    if (data.plan) {
      setPlanTitle(data.plan.title);
      setNearTermGoal(data.plan.nearTermGoal);
      setLongTermGoal(data.plan.longTermGoal);
      setCurrentStage(data.plan.currentStage);
      setPlanNotes(data.plan.notes ?? "");
    }
  }, []);

  const loadData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const res = await fetch("/api/admin/pathway", { cache: "no-store" });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Failed to load pathway");
      applyPathwayPayload(data);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to load pathway");
    } finally {
      setLoading(false);
    }
  }, [applyPathwayPayload]);

  useEffect(() => {
    let cancelled = false;
    (async () => {
      try {
        const res = await fetch("/api/admin/pathway", { cache: "no-store" });
        const data = await res.json();
        if (!res.ok) throw new Error(data.error || "Failed to load pathway");
        if (!cancelled) applyPathwayPayload(data);
      } catch (err) {
        if (!cancelled) {
          setError(err instanceof Error ? err.message : "Failed to load pathway");
        }
      } finally {
        if (!cancelled) setLoading(false);
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [applyPathwayPayload]);

  const handleSailorSearch = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!searchQuery.trim()) return;
    setSearching(true);
    try {
      const res = await fetch(
        `/api/admin/pathway?q=${encodeURIComponent(searchQuery.trim())}`,
        { cache: "no-store" }
      );
      const data = await res.json();
      if (res.ok) setSearchResults(data.sailors ?? []);
    } finally {
      setSearching(false);
    }
  };

  const linkSailor = async (sailorId: string | null) => {
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ action: "update_plan", sailorId }),
      });
      if (!res.ok) throw new Error("Failed to update linked sailor");
      setSearchResults([]);
      setSearchQuery("");
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to link sailor");
    } finally {
      setSaving(false);
    }
  };

  const savePlanDetails = async (e: React.FormEvent) => {
    e.preventDefault();
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          action: "update_plan",
          title: planTitle,
          nearTermGoal,
          longTermGoal,
          currentStage,
          notes: planNotes,
        }),
      });
      if (!res.ok) throw new Error("Failed to save plan");
      setEditingPlan(false);
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to save plan");
    } finally {
      setSaving(false);
    }
  };

  const saveNotesOnly = async () => {
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ action: "update_plan", notes: planNotes }),
      });
      if (!res.ok) throw new Error("Failed to save notes");
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to save notes");
    } finally {
      setSaving(false);
    }
  };

  const addItem = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!newTitle.trim()) return;
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          action: "upsert_item",
          stage: newStage,
          kind: newKind,
          title: newTitle.trim(),
          targetDate: newTargetDate || null,
          priority: newPriority,
          metricTarget: newMetricTarget.trim() || null,
          regattaEventId: newRegattaEventId || null,
          notes: newNotes.trim() || null,
        }),
      });
      if (!res.ok) throw new Error("Failed to add item");
      setNewTitle("");
      setNewTargetDate("");
      setNewMetricTarget("");
      setNewRegattaEventId("");
      setNewNotes("");
      setShowAddForm(false);
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to add item");
    } finally {
      setSaving(false);
    }
  };

  const cycleStatus = async (item: PathwayItem) => {
    const next = NEXT_STATUS[item.status];
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          action: "upsert_item",
          id: item.id,
          stage: item.stage,
          kind: item.kind,
          title: item.title,
          targetDate: item.targetDate,
          status: next,
          priority: item.priority,
          regattaEventId: item.regattaEventId,
          metricTarget: item.metricTarget,
          notes: item.notes,
          sortOrder: item.sortOrder,
        }),
      });
      if (!res.ok) throw new Error("Failed to update status");
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to update status");
    } finally {
      setSaving(false);
    }
  };

  const deleteItem = async (id: string) => {
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ action: "delete_item", id }),
      });
      if (!res.ok) throw new Error("Failed to delete item");
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to delete item");
    } finally {
      setSaving(false);
    }
  };

  const addUpcomingEventToPathway = async (ev: UpcomingEvent) => {
    const classesStr = Array.isArray(ev.classes) ? ev.classes.join(" ") : "";
    let stage: PathwayStageKey = "optimist_sgp";
    if (/ilca\s*6/i.test(classesStr) && !/optimist/i.test(classesStr)) {
      stage = "ilca6_youth";
    } else if (/ilca\s*4/i.test(classesStr) && !/optimist/i.test(classesStr)) {
      stage = "ilca4_transition";
    }
    setSaving(true);
    try {
      const res = await fetch("/api/admin/pathway", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          action: "upsert_item",
          stage,
          kind: "regatta",
          title: ev.name,
          targetDate: ev.startDate,
          priority: ev.isSelectionTrial ? "primary" : "secondary",
          regattaEventId: ev.id,
          metricTarget: ev.isSelectionTrial ? "Key SGP Selection Regatta" : null,
          notes: ev.venue ? `Venue: ${ev.venue}` : null,
        }),
      });
      if (!res.ok) throw new Error("Failed to add event");
      await loadData();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Failed to add event");
    } finally {
      setSaving(false);
    }
  };

  const filteredItems = useMemo(() => {
    return items.filter((item) => {
      if (stageFilter !== "all" && item.stage !== stageFilter) return false;
      if (kindFilter !== "all" && item.kind !== kindFilter) return false;
      return true;
    });
  }, [items, stageFilter, kindFilter]);

  const stageCounts = useMemo(() => {
    const map = new Map<PathwayStageKey, { total: number; done: number }>();
    for (const s of PATHWAY_STAGES) {
      map.set(s.key, { total: 0, done: 0 });
    }
    for (const item of items) {
      const cur = map.get(item.stage) ?? { total: 0, done: 0 };
      cur.total += 1;
      if (item.status === "completed") cur.done += 1;
      map.set(item.stage, cur);
    }
    return map;
  }, [items]);

  const linkedEventIds = useMemo(
    () => new Set(items.map((i) => i.regattaEventId).filter(Boolean)),
    [items]
  );
  const unsavedPathway =
    editingPlan ||
    (showAddForm &&
      Boolean(newTitle.trim() || newNotes.trim() || newTargetDate.trim()));

  useEffect(() => {
    if (!unsavedPathway) {
      setAdminLeaveGuard(null);
      return;
    }
    setAdminLeaveGuard(() =>
      window.confirm("Discard your unsaved pathway changes?"),
    );
    const onBeforeUnload = (event: BeforeUnloadEvent) => {
      event.preventDefault();
    };
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => {
      setAdminLeaveGuard(null);
      window.removeEventListener("beforeunload", onBeforeUnload);
    };
  }, [unsavedPathway]);

  return (
    <AdminWorkspaceLayout title="Pathway" sidebar={{ activeArea: "pathway" }}>
      <div className="min-w-0 space-y-6">
        <header className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
          <div className="flex flex-wrap items-start justify-between gap-4">
            <div className="space-y-1">
              <div className="inline-flex items-center gap-2 rounded-full bg-teal-50 px-3 py-1 text-xs font-semibold text-teal-800">
                <Compass className="h-3.5 w-3.5" aria-hidden="true" />
                Private Superadmin Planner · Optimist → Olympics
              </div>
              <h2 className="text-2xl font-bold tracking-tight text-slate-900">
                {plan?.title ?? "Sailing Pathway"}
              </h2>
              <p className="text-sm text-slate-600">
                Near-term: <strong className="text-slate-900">{plan?.nearTermGoal ?? "Represent Singapore in Optimist"}</strong>
                {" · "}
                Long-term: <strong className="text-slate-900">{plan?.longTermGoal ?? "Olympic Sailing Campaign"}</strong>
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              <button
                type="button"
                onClick={() => setEditingPlan((v) => !v)}
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-semibold text-slate-800 hover:bg-slate-50"
              >
                {editingPlan ? "Close goal editor" : "Edit goals & stage"}
              </button>
              <button
                type="button"
                onClick={() => {
                  setNewStage(stageFilter === "all" ? (plan?.currentStage ?? "optimist_sgp") : stageFilter);
                  setShowAddForm((v) => !v);
                }}
                className="inline-flex items-center gap-1.5 rounded-lg bg-[var(--sp-harbour-teal)] px-3 py-2 text-xs font-semibold text-white hover:opacity-95"
              >
                <Plus className="h-3.5 w-3.5" aria-hidden="true" />
                Add milestone / regatta
              </button>
            </div>
          </div>

          {error && (
            <div className="mt-4 rounded-lg border border-rose-200 bg-rose-50 px-3 py-2 text-sm text-rose-800">
              {error}
            </div>
          )}

          {editingPlan && (
            <form onSubmit={savePlanDetails} className="mt-4 grid gap-3 rounded-xl border border-slate-200 bg-slate-50 p-4 sm:grid-cols-2">
              <label className="text-xs font-semibold text-slate-700">
                Plan title
                <input
                  type="text"
                  value={planTitle}
                  onChange={(e) => setPlanTitle(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Current active stage
                <select
                  value={currentStage}
                  onChange={(e) => setCurrentStage(e.target.value as PathwayStageKey)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  {PATHWAY_STAGES.map((s) => (
                    <option key={s.key} value={s.key}>
                      {s.label}
                    </option>
                  ))}
                </select>
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Near-term goal
                <input
                  type="text"
                  value={nearTermGoal}
                  onChange={(e) => setNearTermGoal(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Long-term Olympic goal
                <input
                  type="text"
                  value={longTermGoal}
                  onChange={(e) => setLongTermGoal(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
              <div className="sm:col-span-2 flex justify-end gap-2">
                <button
                  type="submit"
                  disabled={saving}
                  className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-semibold text-white hover:bg-slate-800 disabled:opacity-50"
                >
                  Save plan settings
                </button>
              </div>
            </form>
          )}
        </header>

        {/* Sailor Profile Linker & Auto-Populated Snapshot */}
        <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h2 className="text-base font-bold text-slate-900">
                Linked Sailor Profile & Live Performance
              </h2>
              <p className="text-xs text-slate-600">
                Link her SailorPath profile to auto-populate regatta results, SGP national list status, and selection standings.
              </p>
            </div>
            {snapshot && (
              <div className="flex items-center gap-2">
                <Link
                  href={`/sailors/${snapshot.sailor.handle}`}
                  target="_blank"
                  className="inline-flex items-center gap-1 rounded-lg border border-slate-300 px-3 py-1.5 text-xs font-semibold text-slate-800 hover:bg-slate-50"
                >
                  View public profile
                  <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
                </Link>
                <button
                  type="button"
                  onClick={() => void linkSailor(null)}
                  disabled={saving}
                  className="inline-flex items-center gap-1 rounded-lg border border-rose-200 px-3 py-1.5 text-xs font-semibold text-rose-700 hover:bg-rose-50"
                >
                  <Unlink className="h-3.5 w-3.5" aria-hidden="true" />
                  Unlink
                </button>
              </div>
            )}
          </div>

          {!snapshot ? (
            <div className="mt-4">
              <form onSubmit={handleSailorSearch} className="flex flex-wrap gap-2">
                <div className="relative flex-1 min-w-[220px]">
                  <Search className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-slate-400" aria-hidden="true" />
                  <input
                    type="text"
                    value={searchQuery}
                    onChange={(e) => setSearchQuery(e.target.value)}
                    placeholder="Search sailor name or sail number (e.g. SGP ...)"
                    className="w-full rounded-lg border border-slate-300 pl-9 pr-3 py-2 text-sm"
                  />
                </div>
                <button
                  type="submit"
                  disabled={searching}
                  className="rounded-lg bg-slate-900 px-4 py-2 text-sm font-semibold text-white hover:bg-slate-800 disabled:opacity-50"
                >
                  {searching ? "Searching..." : "Find sailor"}
                </button>
              </form>
              {searchResults.length > 0 && (
                <ul className="mt-3 divide-y divide-slate-200 rounded-xl border border-slate-200">
                  {searchResults.map((s) => (
                    <li key={s.id} className="flex flex-wrap items-center justify-between gap-2 px-3 py-2.5 text-sm">
                      <div>
                        <span className="font-semibold text-slate-900">{s.name}</span>
                        <span className="ml-2 text-xs text-slate-500">
                          {s.nationality ?? "—"} · {s.club ?? "No club"} · Sail {s.sailNumberIlca4 || s.sailNumber || "—"}
                        </span>
                      </div>
                      <button
                        type="button"
                        onClick={() => void linkSailor(s.id)}
                        disabled={saving}
                        className="inline-flex items-center gap-1 rounded-lg bg-[var(--sp-harbour-teal)] px-3 py-1.5 text-xs font-semibold text-white hover:opacity-95"
                      >
                        <Link2 className="h-3.5 w-3.5" aria-hidden="true" />
                        Link profile
                      </button>
                    </li>
                  ))}
                </ul>
              )}
            </div>
          ) : (
            <div className="mt-4 space-y-4">
              <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
                <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
                  <div className="text-xs font-medium text-slate-500">Athlete</div>
                  <div className="mt-0.5 text-sm font-bold text-slate-900">{snapshot.sailor.name}</div>
                  <div className="text-xs text-slate-600">
                    {snapshot.sailor.nationality ?? "SGP"} · {snapshot.sailor.club ?? "Club N/A"}
                  </div>
                </div>
                <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
                  <div className="text-xs font-medium text-slate-500">SGP Squad / Tiers</div>
                  <div className="mt-1 flex flex-wrap gap-1.5">
                    <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${snapshot.sailor.nationalSquadStatus ? "bg-amber-100 text-amber-800" : "bg-slate-200 text-slate-600"}`}>
                      Optimist Squad: {snapshot.sailor.nationalSquadStatus || "—"}
                    </span>
                    <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${snapshot.sailor.ilca4NationalList ? "bg-emerald-100 text-emerald-800" : "bg-slate-200 text-slate-600"}`}>
                      ILCA 4: {snapshot.sailor.ilca4NationalList ? "Active" : "No"}
                    </span>
                    <span className={`rounded-full px-2 py-0.5 text-xs font-semibold ${snapshot.sailor.ilca6NationalList ? "bg-emerald-100 text-emerald-800" : "bg-slate-200 text-slate-600"}`}>
                      ILCA 6: {snapshot.sailor.ilca6NationalList ? "Active" : "No"}
                    </span>
                  </div>
                </div>
                <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
                  <div className="text-xs font-medium text-slate-500">Published Regattas</div>
                  <div className="mt-0.5 text-lg font-bold text-slate-900">
                    {snapshot.stats.totalPublishedRegattas}
                  </div>
                  <div className="text-xs text-slate-600">
                    Classes: {snapshot.stats.classesRaced.join(", ") || "—"}
                  </div>
                </div>
                <div className="rounded-xl border border-slate-200 bg-slate-50 p-3">
                  <div className="text-xs font-medium text-slate-500">Finishes</div>
                  <div className="mt-0.5 flex items-center gap-2 text-lg font-bold text-slate-900">
                    <Trophy className="h-4 w-4 text-amber-500" aria-hidden="true" />
                    {snapshot.stats.podiums} podiums
                  </div>
                  <div className="text-xs text-slate-600">
                    {snapshot.stats.top10s} top-10 finishes
                  </div>
                </div>
              </div>

              {snapshot.recentResults.length > 0 && (
                <div className="overflow-x-auto rounded-xl border border-slate-200">
                  <table className="w-full text-left text-xs">
                    <thead className="bg-slate-50 text-slate-600">
                      <tr>
                        <th className="px-3 py-2 font-semibold">Date</th>
                        <th className="px-3 py-2 font-semibold">Regatta</th>
                        <th className="px-3 py-2 font-semibold">Class</th>
                        <th className="px-3 py-2 font-semibold">Rank</th>
                        <th className="px-3 py-2 font-semibold">Nett</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-200">
                      {snapshot.recentResults.slice(0, 8).map((r) => (
                        <tr key={r.id} className="hover:bg-slate-50">
                          <td className="whitespace-nowrap px-3 py-2 text-slate-600">{r.date}</td>
                          <td className="px-3 py-2 font-medium text-slate-900">
                            <Link href={`/regattas/${r.regattaSlug}`} className="hover:underline">
                              {r.regattaName}
                            </Link>
                            {r.countsForRanking && (
                              <span className="ml-1.5 rounded bg-teal-50 px-1.5 py-0.5 text-[10px] font-semibold text-teal-800">
                                Ranking
                              </span>
                            )}
                          </td>
                          <td className="whitespace-nowrap px-3 py-2 text-slate-700">{r.boatClass}</td>
                          <td className="whitespace-nowrap px-3 py-2 font-bold text-slate-900">
                            {r.rank}{r.totalFleetSize ? ` / ${r.totalFleetSize}` : ""}
                          </td>
                          <td className="whitespace-nowrap px-3 py-2 text-slate-600">{r.nettScore ?? "—"}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}
        </section>

        {/* 4-Stage Pathway Horizon */}
        <section className="grid gap-3 sm:grid-cols-2 xl:grid-cols-5">
          {PATHWAY_STAGES.map((stage) => {
            const counts = stageCounts.get(stage.key) ?? { total: 0, done: 0 };
            const isCurrent = plan?.currentStage === stage.key;
            const isSelected = stageFilter === stage.key;
            return (
              <button
                key={stage.key}
                type="button"
                onClick={() => setStageFilter(isSelected ? "all" : stage.key)}
                className={`rounded-xl border p-3.5 text-left transition ${
                  isSelected
                    ? "border-[var(--sp-harbour-teal)] bg-teal-50/70 ring-1 ring-[var(--sp-harbour-teal)]"
                    : "border-slate-200 bg-white hover:border-slate-300"
                }`}
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="text-[11px] font-bold uppercase tracking-wide text-slate-500">
                    {stage.boatClass} · {stage.horizon.split(" ")[0]}
                  </span>
                  {isCurrent && (
                    <span className="rounded-full bg-[var(--sp-harbour-teal)] px-2 py-0.5 text-[10px] font-bold text-white">
                      Active
                    </span>
                  )}
                </div>
                <div className="mt-1 text-sm font-bold text-slate-900">{stage.shortLabel}</div>
                <div className="mt-1 line-clamp-2 text-xs text-slate-600">{stage.summary}</div>
                <div className="mt-2 text-xs font-semibold text-slate-700">
                  {counts.done}/{counts.total} completed
                </div>
              </button>
            );
          })}
        </section>

        {/* Add Milestone / Regatta Form */}
        {showAddForm && (
          <form onSubmit={addItem} className="rounded-2xl border border-teal-200 bg-teal-50/40 p-5 space-y-3">
            <h3 className="text-sm font-bold text-slate-900">New Pathway Item</h3>
            <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
              <label className="text-xs font-semibold text-slate-700">
                Stage
                <select
                  value={newStage}
                  onChange={(e) => setNewStage(e.target.value as PathwayStageKey)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  {PATHWAY_STAGES.map((s) => (
                    <option key={s.key} value={s.key}>
                      {s.shortLabel}
                    </option>
                  ))}
                </select>
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Type
                <select
                  value={newKind}
                  onChange={(e) => setNewKind(e.target.value as PathwayItemKind)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  {Object.entries(KIND_LABELS).map(([k, label]) => (
                    <option key={k} value={k}>
                      {label}
                    </option>
                  ))}
                </select>
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Priority
                <select
                  value={newPriority}
                  onChange={(e) => setNewPriority(e.target.value as PathwayItemPriority)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  <option value="primary">Primary</option>
                  <option value="secondary">Secondary</option>
                  <option value="stretch">Stretch</option>
                </select>
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Target Date
                <input
                  type="date"
                  value={newTargetDate}
                  onChange={(e) => setNewTargetDate(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
            </div>
            <div className="grid gap-3 sm:grid-cols-2">
              <label className="text-xs font-semibold text-slate-700">
                Title *
                <input
                  type="text"
                  required
                  value={newTitle}
                  onChange={(e) => setNewTitle(e.target.value)}
                  placeholder="e.g. 2027 SGP Optimist Selection Trials"
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Target Metric / Benchmark
                <input
                  type="text"
                  value={newMetricTarget}
                  onChange={(e) => setNewMetricTarget(e.target.value)}
                  placeholder="e.g. Top 5 Girls / Gold Fleet"
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
            </div>
            <div className="grid gap-3 sm:grid-cols-2">
              <label className="text-xs font-semibold text-slate-700">
                Link Upcoming SailorPath Event (optional)
                <select
                  value={newRegattaEventId}
                  onChange={(e) => setNewRegattaEventId(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  <option value="">None</option>
                  {upcomingEvents.map((ev) => (
                    <option key={ev.id} value={ev.id}>
                      {ev.startDate} · {ev.name}
                    </option>
                  ))}
                </select>
              </label>
              <label className="text-xs font-semibold text-slate-700">
                Notes
                <input
                  type="text"
                  value={newNotes}
                  onChange={(e) => setNewNotes(e.target.value)}
                  placeholder="Key focus, logistics, or coach alignment notes"
                  className="mt-1 w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </label>
            </div>
            <div className="flex justify-end gap-2">
              <button
                type="button"
                onClick={() => setShowAddForm(false)}
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-semibold text-slate-700"
              >
                Cancel
              </button>
              <button
                type="submit"
                disabled={saving}
                className="rounded-lg bg-[var(--sp-harbour-teal)] px-4 py-2 text-xs font-semibold text-white"
              >
                Save item
              </button>
            </div>
          </form>
        )}

        {/* Roadmap Items List */}
        <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <h2 className="text-base font-bold text-slate-900">
              Pathway Milestones, Target Regattas & Training Blocks
            </h2>
            <div className="flex flex-wrap items-center gap-2">
              <select
                aria-label="Filter by stage"
                value={stageFilter}
                onChange={(e) => setStageFilter(e.target.value as PathwayStageKey | "all")}
                className="rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700"
              >
                <option value="all">All stages</option>
                {PATHWAY_STAGES.map((s) => (
                  <option key={s.key} value={s.key}>
                    {s.shortLabel}
                  </option>
                ))}
              </select>
              <select
                aria-label="Filter by type"
                value={kindFilter}
                onChange={(e) => setKindFilter(e.target.value as PathwayItemKind | "all")}
                className="rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold text-slate-700"
              >
                <option value="all">All types</option>
                {Object.entries(KIND_LABELS).map(([k, label]) => (
                  <option key={k} value={k}>
                    {label}
                  </option>
                ))}
              </select>
            </div>
          </div>

          {loading ? (
            <div className="py-8 text-center text-sm text-slate-500">Loading pathway...</div>
          ) : filteredItems.length === 0 ? (
            <div className="py-8 text-center text-sm text-slate-500">
              No pathway items match the current filter.
            </div>
          ) : (
            <ul className="mt-4 divide-y divide-slate-200">
              {filteredItems.map((item) => {
                const stageMeta = PATHWAY_STAGES.find((s) => s.key === item.stage);
                return (
                  <li key={item.id} className="flex flex-wrap items-start justify-between gap-3 py-3.5">
                    <div className="flex min-w-0 flex-1 items-start gap-3">
                      <button
                        type="button"
                        title={`Status: ${STATUS_LABELS[item.status]} (click to advance)`}
                        onClick={() => void cycleStatus(item)}
                        disabled={saving}
                        className="mt-0.5 rounded-full p-1 hover:bg-slate-100"
                      >
                        <StatusIcon status={item.status} />
                      </button>
                      <div className="min-w-0 space-y-1">
                        <div className="flex flex-wrap items-center gap-2">
                          <span className={`text-sm font-semibold ${item.status === "completed" ? "line-through text-slate-400" : "text-slate-900"}`}>
                            {item.title}
                          </span>
                          <span className="rounded bg-slate-100 px-2 py-0.5 text-[11px] font-semibold text-slate-700">
                            {stageMeta?.shortLabel ?? item.stage}
                          </span>
                          <span className="rounded bg-teal-50 px-2 py-0.5 text-[11px] font-semibold text-teal-800">
                            {KIND_LABELS[item.kind]}
                          </span>
                          {item.targetDate && (
                            <span className="text-xs font-medium text-slate-500">
                              Target: {item.targetDate}
                            </span>
                          )}
                        </div>
                        {item.metricTarget && (
                          <div className="text-xs font-medium text-slate-700">
                            <Flag className="mr-1 inline h-3 w-3 text-amber-600" aria-hidden="true" />
                            Benchmark: {item.metricTarget}
                          </div>
                        )}
                        {item.eventName && (
                          <div className="text-xs text-teal-700">
                            Linked event: {item.eventName} ({item.eventStartDate})
                          </div>
                        )}
                        {item.notes && <p className="text-xs text-slate-600">{item.notes}</p>}
                      </div>
                    </div>
                    <button
                      type="button"
                      aria-label={`Delete ${item.title}`}
                      onClick={() => void deleteItem(item.id)}
                      disabled={saving}
                      className="rounded-lg p-1.5 text-slate-400 hover:bg-rose-50 hover:text-rose-600"
                    >
                      <Trash2 className="h-4 w-4" aria-hidden="true" />
                    </button>
                  </li>
                );
              })}
            </ul>
          )}
        </section>

        {/* Upcoming Events Quick-Add & Private Notes */}
        <div className="grid gap-5 lg:grid-cols-2">
          <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
            <h2 className="flex items-center gap-2 text-base font-bold text-slate-900">
              <Sparkles className="h-4 w-4 text-teal-700" aria-hidden="true" />
              Upcoming Calendar Events (Quick-Add)
            </h2>
            <p className="mt-0.5 text-xs text-slate-600">
              Add upcoming Optimist, ILCA 4, or ILCA 6 events directly to her target regatta list.
            </p>
            <ul className="mt-3 max-h-72 divide-y divide-slate-200 overflow-y-auto">
              {upcomingEvents.slice(0, 15).map((ev) => {
                const alreadyAdded = linkedEventIds.has(ev.id);
                return (
                  <li key={ev.id} className="flex items-center justify-between gap-2 py-2.5 text-xs">
                    <div className="min-w-0">
                      <div className="truncate font-semibold text-slate-900">{ev.name}</div>
                      <div className="text-slate-500">
                        {ev.startDate} {ev.venue ? `· ${ev.venue}` : ""}
                      </div>
                    </div>
                    <button
                      type="button"
                      disabled={alreadyAdded || saving}
                      onClick={() => void addUpcomingEventToPathway(ev)}
                      className="shrink-0 rounded-lg border border-slate-300 px-2.5 py-1 font-semibold text-slate-800 hover:bg-slate-50 disabled:opacity-40"
                    >
                      {alreadyAdded ? "Added" : "+ Add"}
                    </button>
                  </li>
                );
              })}
            </ul>
          </section>

          <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
            <h2 className="text-base font-bold text-slate-900">Private Strategy & Coaching Notes</h2>
            <p className="mt-0.5 text-xs text-slate-600">
              Stored privately in your superadmin account — never shown on public sailor pages.
            </p>
            <textarea
              rows={9}
              value={planNotes}
              onChange={(e) => setPlanNotes(e.target.value)}
              placeholder="Long-term coaching notes, physical growth milestones, equipment plans, school balance..."
              className="mt-3 w-full rounded-xl border border-slate-300 p-3 text-sm"
            />
            <div className="mt-3 flex justify-end">
              <button
                type="button"
                onClick={() => void saveNotesOnly()}
                disabled={saving}
                className="rounded-lg bg-slate-900 px-4 py-2 text-xs font-semibold text-white hover:bg-slate-800 disabled:opacity-50"
              >
                Save notes
              </button>
            </div>
          </section>
        </div>
      </div>
    </AdminWorkspaceLayout>
  );
}

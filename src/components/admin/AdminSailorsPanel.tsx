"use client";

import { useState, useEffect, useMemo, type Dispatch, type SetStateAction } from "react";
import { setAdminLeaveGuard } from "@/components/admin/adminLeaveGuard";
import Link from "next/link";
import {
  Columns3,
  ArrowUpDown,
  ArrowUp,
  ArrowDown,
  Plus,
  Trash2,
  Edit3,
  Edit2,
  Check,
  X,
  Medal,
  CheckCircle,
  Users,
} from "lucide-react";
import {
  parseSailingJourney,
  serializeSailingJourney,
  newJourneyId,
  type JourneyHighlight,
} from "@/lib/sailingJourney";
import { birthYear } from "@/lib/age";
import {
  halfBoundaryOptions,
} from "@/lib/datesSg";
import {
  DB_SAILOR_COLUMNS,
  defaultDbColVisible,
} from "@/components/admin/adminConstants";
import { NationalitySelect } from "@/components/CountrySelect";
import {
  emptySailorForm,
  type SailorFormState,
} from "@/components/admin/adminForms";
import { FleetMembershipFields } from "@/components/admin/FleetMembershipFields";
import { isSailorOnIlca6NationalList } from "@/lib/ilca6NationalList";
import type { SailorAdmin } from "@/types/sailor";
import { AdminEmptyState } from "@/components/admin/AdminEmptyState";
import { SailorFilterBar } from "@/components/admin/SailorFilterBar";
import { SailorBulkEditToolbar } from "@/components/admin/SailorBulkEditToolbar";
import { SailorDuplicateDecisionButton } from "./SailorDuplicateDecisionButton";
import { formatGenderLabel } from "@/lib/gender";

const HALF_BOUNDARY_OPTS = halfBoundaryOptions();

export type DuplicatePair = {
  a: { id: string; name: string; sailNumber?: string | null };
  b: { id: string; name: string; sailNumber?: string | null };
  similarity: number;
  band?: string;
  how?: string;
};

export type { SailorFormState };

export type AdminSailorsPanelProps = {
  isSuperadmin: boolean;
  sailorList: SailorAdmin[];
  filteredDbSailors: SailorAdmin[];
  sortedDbSailors: SailorAdmin[];
  selectedSailors: string[];
  setSelectedSailors: Dispatch<SetStateAction<string[]>>;
  dbSearch: string;
  setDbSearch: (v: string) => void;
  dbFleetFilter: string;
  setDbFleetFilter: (v: string) => void;
  dbSquadFilter: string;
  setDbSquadFilter: (v: string) => void;
  setDbColVisible: Dispatch<SetStateAction<Record<string, boolean>>>;
  dbColPickerOpen: boolean;
  setDbColPickerOpen: Dispatch<SetStateAction<boolean>>;
  dbSortKey: string;
  dbSortDir: "asc" | "desc";
  toggleDbSort: (key: string) => void;
  colOn: (key: string) => boolean;
  seriesLabelOf: (s: SailorAdmin) => string;
  best3BySailor: Record<string, number>;
  duplicatePairs: DuplicatePair[];
  bulkField: string;
  setBulkField: (v: string) => void;
  bulkValue: string;
  setBulkValue: (v: string) => void;
  /** True while a mutating action (save / bulk / merge / delete) is in flight. */
  saving: boolean;
  handleApplyBulk: () => void | Promise<void>;
  handleBulkDelete: () => void | Promise<void>;
  handleMergeSailors: () => void | Promise<void>;
  toggleSelectSailor: (id: string) => void;
  toggleSelectAllVisible: () => void;
  editingSailorId: string | null;
  setEditingSailorId: (id: string | null) => void;
  sailorForm: SailorFormState;
  setSailorForm: Dispatch<SetStateAction<SailorFormState>>;
  handleSaveSailor: () => void | Promise<void>;
  handleDeleteSailor: (id: string) => void | Promise<void>;
  showDuplicateFinder: boolean;
  setShowDuplicateFinder: Dispatch<SetStateAction<boolean>>;
  bulkStatus: string | null;
  openSailorResults: (id: string) => void | Promise<void>;
  openSailor: (id: string) => boolean;
  competitionsSailorId: string | null;
  setCompetitionsSailorId: (id: string | null) => void;
  /** Fix Series members with no gold/silver entry */
  onCleanupEmptySeries?: () => void | Promise<void>;
  emptySeriesCount?: number;
};

function AdminMilestonesEditor({
  journeyRaw,
  onChange,
}: {
  journeyRaw: string;
  onChange: (nextRaw: string) => void;
}) {
  const items = parseSailingJourney(journeyRaw);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [editWhen, setEditWhen] = useState("");
  const [editTitle, setEditTitle] = useState("");
  const [editDetail, setEditDetail] = useState("");

  const [newWhen, setNewWhen] = useState("");
  const [newTitle, setNewTitle] = useState("");
  const [newDetail, setNewDetail] = useState("");

  const handleSaveEdit = (id: string) => {
    if (!editTitle.trim()) return;
    const next = items.map((it) =>
      it.id === id
        ? {
            ...it,
            when: editWhen.trim(),
            title: editTitle.trim(),
            detail: editDetail.trim(),
          }
        : it
    );
    onChange(serializeSailingJourney(next) || "");
    setEditingId(null);
  };

  const handleDelete = (id: string) => {
    const next = items.filter((it) => it.id !== id);
    onChange(serializeSailingJourney(next) || "");
  };

  const handleAdd = () => {
    if (!newTitle.trim()) return;
    const item: JourneyHighlight = {
      id: newJourneyId(),
      when: newWhen.trim(),
      title: newTitle.trim(),
      detail: newDetail.trim(),
    };
    const next = [item, ...items];
    onChange(serializeSailingJourney(next) || "");
    setNewWhen("");
    setNewTitle("");
    setNewDetail("");
  };

  return (
    <div className="space-y-3 rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)]/50 p-3.5">
      {items.length === 0 ? (
        <p className="text-xs text-[var(--sp-slate-soft)] italic">
          No custom milestones recorded yet. Add one below.
        </p>
      ) : (
        <ul className="space-y-2 max-h-56 overflow-y-auto">
          {items.map((it) => (
            <li
              key={it.id}
              className="rounded-lg border border-[var(--sp-cool-veil)] bg-white p-2.5 text-xs space-y-1.5 shadow-2xs"
            >
              {editingId === it.id ? (
                <div className="space-y-2">
                  <div className="grid grid-cols-1 sm:grid-cols-3 gap-2">
                    <div>
                      <label className="text-[9px] font-bold text-[var(--sp-charcoal)] uppercase">When</label>
                      <input
                        value={editWhen}
                        onChange={(e) => setEditWhen(e.target.value)}
                        placeholder="e.g. Oct 2025"
                        className="mt-0.5 w-full rounded border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] px-2 py-1 text-xs text-[var(--sp-charcoal)]"
                      />
                    </div>
                    <div className="sm:col-span-2">
                      <label className="text-[9px] font-bold text-[var(--sp-charcoal)] uppercase">Title</label>
                      <input
                        value={editTitle}
                        onChange={(e) => setEditTitle(e.target.value)}
                        placeholder="Milestone title"
                        className="mt-0.5 w-full rounded border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] px-2 py-1 text-xs text-[var(--sp-charcoal)]"
                      />
                    </div>
                  </div>
                  <div>
                    <label className="text-[9px] font-bold text-[var(--sp-charcoal)] uppercase">Details</label>
                    <textarea
                      value={editDetail}
                      onChange={(e) => setEditDetail(e.target.value)}
                      placeholder="Details, boat class, takeaways"
                      rows={2}
                      className="mt-0.5 w-full rounded border border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] px-2 py-1 text-xs text-[var(--sp-charcoal)]"
                    />
                  </div>
                  <div className="flex items-center gap-2 pt-1">
                    <button
                      type="button"
                      onClick={() => handleSaveEdit(it.id)}
                      className="inline-flex items-center gap-1 rounded bg-[var(--sp-racing-orange)] px-2.5 py-1 text-[11px] font-bold text-white shadow-2xs"
                    >
                      <Check className="h-3 w-3" />
                      Save
                    </button>
                    <button
                      type="button"
                      onClick={() => setEditingId(null)}
                      className="inline-flex items-center gap-1 rounded border border-[var(--sp-cool-veil)] bg-white px-2.5 py-1 text-[11px] font-bold text-[var(--sp-charcoal)] hover:bg-[var(--sp-sailcloth)]"
                    >
                      <X className="h-3 w-3" />
                      Cancel
                    </button>
                  </div>
                </div>
              ) : (
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <div className="flex items-center gap-1.5">
                      {it.when && (
                        <span className="font-bold text-[var(--sp-harbour-teal)] text-[10px] uppercase tracking-wide">
                          {it.when} ·
                        </span>
                      )}
                      <span className="font-bold text-[var(--sp-charcoal)]">{it.title}</span>
                    </div>
                    {it.detail && (
                      <p className="text-[11px] text-[var(--sp-slate-soft)] mt-0.5 leading-snug">
                        {it.detail}
                      </p>
                    )}
                  </div>
                  <div className="flex items-center gap-1 shrink-0">
                    <button
                      type="button"
                      onClick={() => {
                        setEditingId(it.id);
                        setEditWhen(it.when || "");
                        setEditTitle(it.title || "");
                        setEditDetail(it.detail || "");
                      }}
                      className="inline-flex items-center gap-1 text-[10px] font-bold text-[var(--sp-harbour-teal)] hover:underline"
                    >
                      <Edit2 className="h-3 w-3" />
                      Edit
                    </button>
                    <button
                      type="button"
                      onClick={() => handleDelete(it.id)}
                      className="text-[10px] font-bold text-rose-600 hover:underline ml-1.5"
                    >
                      Delete
                    </button>
                  </div>
                </div>
              )}
            </li>
          ))}
        </ul>
      )}

      {/* Add new milestone inline */}
      <div className="border-t border-[var(--sp-cool-veil)] pt-2.5 space-y-2">
        <p className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
          Add New Milestone
        </p>
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-2">
          <input
            value={newWhen}
            onChange={(e) => setNewWhen(e.target.value)}
            placeholder="When (e.g. Oct 2025)"
            className="rounded-lg border border-[var(--sp-cool-veil)] bg-white px-2.5 py-1 text-xs text-[var(--sp-charcoal)]"
          />
          <input
            value={newTitle}
            onChange={(e) => setNewTitle(e.target.value)}
            placeholder="Milestone title"
            className="sm:col-span-2 rounded-lg border border-[var(--sp-cool-veil)] bg-white px-2.5 py-1 text-xs text-[var(--sp-charcoal)]"
          />
        </div>
        <textarea
          value={newDetail}
          onChange={(e) => setNewDetail(e.target.value)}
          placeholder="Details, boat class, takeaways"
          rows={2}
          className="w-full rounded-lg border border-[var(--sp-cool-veil)] bg-white px-2.5 py-1 text-xs text-[var(--sp-charcoal)]"
        />
        <button
          type="button"
          disabled={!newTitle.trim()}
          onClick={handleAdd}
          className="inline-flex items-center gap-1 rounded-lg bg-[var(--sp-harbour-teal)] px-3 py-1 text-xs font-bold text-white shadow-2xs disabled:opacity-50"
        >
          <Plus className="h-3.5 w-3.5" />
          Add Milestone
        </button>
      </div>
    </div>
  );
}

export function AdminSailorsPanel(p: AdminSailorsPanelProps) {
  const {
    isSuperadmin,
    sailorList,
    filteredDbSailors,
    sortedDbSailors,
    selectedSailors,
    dbSearch,
    setDbSearch,
    dbFleetFilter,
    setDbFleetFilter,
    dbSquadFilter,
    setDbSquadFilter,
    setDbColVisible,
    dbColPickerOpen,
    setDbColPickerOpen,
    dbSortKey,
    dbSortDir,
    toggleDbSort,
    colOn,
    seriesLabelOf,
    best3BySailor,
    bulkField,
    setBulkField,
    bulkValue,
    setBulkValue,
    saving,
    handleApplyBulk,
    handleBulkDelete,
    handleMergeSailors,
    toggleSelectSailor,
    toggleSelectAllVisible,
    editingSailorId,
    setEditingSailorId,
    sailorForm,
    setSailorForm,
    handleSaveSailor,
    handleDeleteSailor,
    bulkStatus,
    openSailorResults,
    openSailor,
    competitionsSailorId,
    setCompetitionsSailorId,
  } = p;

  const [currentPage, setCurrentPage] = useState(1);
  const [pageSize, setPageSize] = useState(50);
  const [prevFilters, setPrevFilters] = useState({ dbSearch, dbFleetFilter, dbSquadFilter });

  useEffect(() => {
    if (!editingSailorId) {
      setAdminLeaveGuard(null);
      return;
    }
    setAdminLeaveGuard(() =>
      window.confirm("Discard unsaved changes to this sailor?"),
    );
    const onBeforeUnload = (event: BeforeUnloadEvent) => {
      event.preventDefault();
    };
    window.addEventListener("beforeunload", onBeforeUnload);
    return () => {
      setAdminLeaveGuard(null);
      window.removeEventListener("beforeunload", onBeforeUnload);
    };
  }, [editingSailorId]);

  if (
    prevFilters.dbSearch !== dbSearch ||
    prevFilters.dbFleetFilter !== dbFleetFilter ||
    prevFilters.dbSquadFilter !== dbSquadFilter
  ) {
    setPrevFilters({ dbSearch, dbFleetFilter, dbSquadFilter });
    setCurrentPage(1);
  }

  const totalSailors = sortedDbSailors.length;
  const totalPages = Math.max(1, Math.ceil(totalSailors / pageSize));
  const page = Math.min(Math.max(1, currentPage), totalPages);
  const startIndex = (page - 1) * pageSize;
  const endIndex = Math.min(startIndex + pageSize, totalSailors);
  const paginatedSailors = useMemo(
    () => sortedDbSailors.slice(startIndex, endIndex),
    [sortedDbSailors, startIndex, endIndex]
  );

  return (
              <div className="w-full min-w-0 space-y-4 sm:space-y-6 overflow-x-clip">

                <SailorFilterBar
                  dbSearch={dbSearch}
                  onDbSearchChange={setDbSearch}
                  dbFleetFilter={dbFleetFilter}
                  onDbFleetFilterChange={setDbFleetFilter}
                  dbSquadFilter={dbSquadFilter}
                  onDbSquadFilterChange={setDbSquadFilter}
                  filteredCount={filteredDbSailors.length}
                  totalCount={sailorList.length}
                  selectedCount={selectedSailors.length}
                />

                <div className="flex flex-wrap items-center justify-between gap-2">
                  <p className="text-[11px] text-slate-700">
                    {selectedSailors.length === 0
                      ? "Tick rows to open bulk edit, merge, or delete."
                      : "Bulk toolbar is open above the table."}
                  </p>
                  {isSuperadmin && selectedSailors.length === 2 && (
                    <SailorDuplicateDecisionButton
                      a={{ id: selectedSailors[0], name: sailorList.find(s => s.id === selectedSailors[0])?.name ?? "Selected sailor A" }}
                      b={{ id: selectedSailors[1], name: sailorList.find(s => s.id === selectedSailors[1])?.name ?? "Selected sailor B" }}
                      disabled={saving}
                    />
                  )}
                    <Link
                      href="/admin?area=sailors&view=duplicates"
                      className="text-[11px] font-bold text-orange-800 hover:text-orange-900"
                    >
                      Review duplicates · manage different sailors
                    </Link>
                </div>

                {/* Bulk edit toolbar — only when at least one row is selected */}
                {selectedSailors.length > 0 && (
                                <SailorBulkEditToolbar
                  selectedCount={selectedSailors.length}
                  isSuperadmin={isSuperadmin}
                  saving={saving}
                  bulkField={bulkField}
                  onBulkFieldChange={setBulkField}
                  bulkValue={bulkValue}
                  onBulkValueChange={setBulkValue}
                  onApplyBulk={handleApplyBulk}
                  onBulkDelete={handleBulkDelete}
                  onMergeSailors={handleMergeSailors}
                />
                )}

                  {bulkStatus && (
                    <div className="flex items-center gap-2 text-xs font-bold text-emerald-700">
                      <CheckCircle className="h-4 w-4" />
                      {bulkStatus}
                    </div>
                  )}

                {/* Sailor Form — fixed modal so Edit is always visible */}
                {editingSailorId && (
                  <div className="fixed inset-0 z-[100] flex items-end sm:items-center justify-center p-0 sm:p-4">
                    <button
                      type="button"
                      aria-label="Close edit form"
                      className="absolute inset-0 bg-black/70 backdrop-blur-sm"
                      onClick={() => setEditingSailorId(null)}
                    />
                    <div
                      id="sailor-edit-form"
                      className="relative z-10 w-full sm:max-w-3xl max-h-[92vh] overflow-y-auto rounded-t-3xl sm:rounded-3xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] shadow-2xl p-5 sm:p-6 space-y-4"
                    >
                    <div className="flex flex-wrap items-center justify-between gap-3 sticky top-0 bg-[var(--sp-warm-white)] pb-3 z-10 border-b border-[var(--sp-cool-veil)]">
                      <div>
                        <h3 className="text-sm font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          {editingSailorId === "new" ? "Add New Sailor Profile" : "Edit Sailor Profile"}
                        </h3>
                        <span className="block text-[11px] font-semibold text-[var(--sp-slate-soft)] normal-case tracking-normal mt-0.5">
                          {editingSailorId !== "new" ? sailorForm.name || "" : "Fill in details and save"}
                        </span>
                      </div>
                      {editingSailorId !== "new" && (
                        <button
                          type="button"
                          onClick={() => {
                            setEditingSailorId(null);
                            void openSailorResults(editingSailorId);
                          }}
                          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-orange-50 hover:bg-orange-100 text-orange-900 border border-orange-300 text-xs font-semibold shadow-2xs transition-colors"
                        >
                          <Medal className="w-3.5 h-3.5" />
                          <span>View Regatta History & Results</span>
                        </button>
                      )}
                    </div>
                    <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
                      <div className="md:col-span-2">
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Full Name</label>
                        <input
                          type="text"
                          value={sailorForm.name}
                          onChange={(e) => setSailorForm({ ...sailorForm, name: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          Optimist sail #
                        </label>
                        <input
                          type="text"
                          value={sailorForm.sailNumber}
                          onChange={(e) => setSailorForm({ ...sailorForm, sailNumber: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          ILCA 4 sail #
                        </label>
                        <input
                          type="text"
                          value={sailorForm.sailNumberIlca4 || ""}
                          onChange={(e) =>
                            setSailorForm({
                              ...sailorForm,
                              sailNumberIlca4: e.target.value,
                            })
                          }
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                          placeholder="e.g. SGP 2115"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          Board #
                        </label>
                        <input
                          type="text"
                          value={sailorForm.boardNumber || ""}
                          onChange={(e) =>
                            setSailorForm({
                              ...sailorForm,
                              boardNumber: e.target.value,
                            })
                          }
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                          placeholder="Techno 293, iQFOiL, WingFoil"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Club</label>
                        <input
                          type="text"
                          value={sailorForm.club}
                          onChange={(e) => setSailorForm({ ...sailorForm, club: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">School</label>
                        <input
                          type="text"
                          value={sailorForm.school || ""}
                          onChange={(e) =>
                            setSailorForm({ ...sailorForm, school: e.target.value })
                          }
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                          placeholder="e.g. Raffles Institution"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Nationality</label>
                        <NationalitySelect
                          value={sailorForm.nationality || ""}
                          onChange={(v) =>
                            setSailorForm({ ...sailorForm, nationality: v })
                          }
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Gender (M/F)</label>
                        <select
                          value={sailorForm.gender || ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, gender: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        >
                          <option value="">Unknown</option>
                          <option value="M">Male (M)</option>
                          <option value="F">Female (F)</option>
                        </select>
                      </div>
                      <div className="md:col-span-3 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 border-t border-[var(--sp-cool-veil)] pt-4">
                        <p className="sm:col-span-2 lg:col-span-4 text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          Nat squad by period (fixed for the whole half-year)
                        </p>
                        {(
                          [
                            ["natSquadStatusJan25", "Jan – Jun 2025"],
                            ["natSquadStatusJul25", "Jul – Dec 2025"],
                            ["natSquadStatusJan26", "Jan – Jun 2026"],
                            ["natSquadStatusJul26", "Jul – Dec 2026"],
                            ["natSquadStatusJan27", "Jan – Jun 2027 (next)"],
                            ["natSquadStatusJul27", "Jul – Dec 2027"],
                          ] as const
                        ).map(([key, label]) => (
                          <div key={key}>
                            <label className="text-[10px] font-bold text-[var(--sp-slate-soft)] uppercase tracking-wider">
                              {label}
                            </label>
                            <select
                              value={((sailorForm as Record<string, unknown>)[key] as string) || ""}
                              onChange={(e) => {
                                const v = e.target.value;
                                setSailorForm({
                                  ...sailorForm,
                                  [key]: v,
                                  // Keep legacy “current squad” in sync with latest half fields
                                  ...(key === "natSquadStatusJan27" ||
                                  key === "natSquadStatusJul27" ||
                                  key === "natSquadStatusJul26"
                                    ? { nationalSquadStatus: v }
                                    : {}),
                                });
                              }}
                              className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                            >
                              <option value="">None</option>
                              <option value="Nat A">National A (Nat A)</option>
                              <option value="Nat B">National B (Nat B)</option>
                              <option value="DS">Development Squad (DS)</option>
                            </select>
                          </div>
                        ))}
                        <p className="sm:col-span-2 lg:col-span-4 text-[10px] text-[var(--sp-slate-soft)] leading-relaxed">
                          Rankings boards show the squad for the period selected.
                          Jul–Dec 2026 also updates the live “current squad” field.
                          History is visible on Gold register and each sailor profile.
                        </p>
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">DOB (YYYY-MM-DD)</label>
                        <input
                          type="date"
                          value={sailorForm.dob || ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, dob: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Weight (kg)</label>
                        <input
                          type="number"
                          value={sailorForm.weight ?? ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, weight: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Handle (URL Parameter)</label>
                        <input
                          type="text"
                          value={sailorForm.handle}
                          onChange={(e) => setSailorForm({ ...sailorForm, handle: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                          placeholder="e.g. ashlyn-t"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Instagram Handle</label>
                        <input
                          type="text"
                          value={sailorForm.instagram || ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, instagram: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                          placeholder="e.g. @username"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Avatar URL</label>
                        <input
                          type="url"
                          value={sailorForm.avatarUrl || ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, avatarUrl: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                          placeholder="https://… (public image URL)"
                        />
                      </div>
                      <div className="md:col-span-3 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 border-t border-[var(--sp-cool-veil)] pt-4">
                        <p className="sm:col-span-2 lg:col-span-4 text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          Overseas Representation — multiple years allowed (e.g. 2023, 2025)
                        </p>
                        <div>
                          <label className="text-[10px] font-bold text-[var(--sp-slate-soft)] uppercase tracking-wider">Worlds years</label>
                          <input
                            type="text"
                            value={sailorForm.worlds || ""}
                            onChange={(e) => setSailorForm({ ...sailorForm, worlds: e.target.value })}
                            className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                            placeholder="2023, 2025"
                          />
                        </div>
                        <div>
                          <label className="text-[10px] font-bold text-[var(--sp-slate-soft)] uppercase tracking-wider">European years</label>
                          <input
                            type="text"
                            value={sailorForm.european || ""}
                            onChange={(e) => setSailorForm({ ...sailorForm, european: e.target.value })}
                            className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                            placeholder="2024"
                          />
                        </div>
                        <div>
                          <label className="text-[10px] font-bold text-[var(--sp-slate-soft)] uppercase tracking-wider">Asian years</label>
                          <input
                            type="text"
                            value={sailorForm.asian || ""}
                            onChange={(e) => setSailorForm({ ...sailorForm, asian: e.target.value })}
                            className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                            placeholder="2022, 2024"
                          />
                        </div>
                        <div>
                          <label className="text-[10px] font-bold text-[var(--sp-slate-soft)] uppercase tracking-wider">SEA Games years</label>
                          <input
                            type="text"
                            value={sailorForm.seaGames || ""}
                            onChange={(e) => setSailorForm({ ...sailorForm, seaGames: e.target.value })}
                            className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                            placeholder="2023"
                          />
                        </div>
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Biography</label>
                        <textarea
                          value={sailorForm.bio || ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, bio: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs h-10 focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <FleetMembershipFields
                        form={sailorForm}
                        onChange={setSailorForm}
                      />
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Gold Fleet Entry Date</label>
                        <select
                          value={sailorForm.goldEntryDate || ""}
                          onChange={(e) =>
                            setSailorForm({
                              ...sailorForm,
                              goldEntryDate: e.target.value,
                            })
                          }
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        >
                          <option value="">— none —</option>
                          {/* Preserve legacy non-boundary values so admin can fix them */}
                          {sailorForm.goldEntryDate &&
                            !HALF_BOUNDARY_OPTS.some(
                              (o) => o.value === sailorForm.goldEntryDate
                            ) && (
                              <option value={sailorForm.goldEntryDate}>
                                {sailorForm.goldEntryDate} (not 1 Jan/1 Jul —
                                pick a boundary)
                              </option>
                            )}
                          {HALF_BOUNDARY_OPTS.map((o) => (
                            <option key={o.value} value={o.value}>
                              {o.label}
                            </option>
                          ))}
                        </select>
                        <p className="mt-1 text-[10px] text-[var(--sp-slate-soft)]">
                          Only 1 Jan or 1 Jul — applies for the whole half-year.
                        </p>
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Silver Fleet Entry Date</label>
                        <input
                          type="date"
                          value={sailorForm.silverEntryDate || ""}
                          onChange={(e) => setSailorForm({ ...sailorForm, silverEntryDate: e.target.value })}
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        />
                      </div>
                      <div>
                        <label className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">Optimist Drop Date</label>
                        <select
                          value={sailorForm.dropDate || ""}
                          onChange={(e) =>
                            setSailorForm({
                              ...sailorForm,
                              dropDate: e.target.value,
                            })
                          }
                          className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                        >
                          <option value="">— none —</option>
                          {sailorForm.dropDate &&
                            !HALF_BOUNDARY_OPTS.some(
                              (o) => o.value === sailorForm.dropDate
                            ) && (
                              <option value={sailorForm.dropDate}>
                                {sailorForm.dropDate} (not 1 Jan/1 Jul — pick a
                                boundary)
                              </option>
                            )}
                          {HALF_BOUNDARY_OPTS.map((o) => (
                            <option key={`d-${o.value}`} value={o.value}>
                              {o.label}
                            </option>
                          ))}
                        </select>
                        <p className="mt-1 text-[10px] text-[var(--sp-slate-soft)]">
                          Only 1 Jan or 1 Jul. Drop on that day removes the
                          sailor from that half and later.
                        </p>
                      </div>
                      <div className="md:col-span-3 grid grid-cols-2 sm:grid-cols-3 lg:grid-cols-5 gap-3 border-t border-[var(--sp-cool-veil)] pt-4">
                        <p className="col-span-2 sm:col-span-3 lg:col-span-5 text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          Historical rankings (shown on All Gold Fleet Sailors)
                        </p>
                        {(
                          [
                            ["histRankingJun24", "Jun 24"],
                            ["histRankingDec24", "Dec 24"],
                            ["histRankingJun25", "Jun 25"],
                            ["histRankingDec25", "Dec 25"],
                            ["histRankingJun26", "Jun 26"],
                            ["histRankingDec26", "Dec 26"],
                          ] as const
                        ).map(([key, label]) => (
                          <div key={key}>
                            <label className="text-[10px] font-bold text-[var(--sp-slate-soft)] uppercase tracking-wider">
                              {label}
                            </label>
                            <input
                              type="number"
                              min={1}
                              value={((sailorForm as Record<string, unknown>)[key] as string) ?? ""}
                              onChange={(e) =>
                                setSailorForm({
                                  ...sailorForm,
                                  [key]: e.target.value,
                                })
                              }
                              className="mt-1 w-full rounded-xl border border-[var(--sp-cool-veil)] bg-white px-3 py-2 text-[var(--sp-charcoal)] text-xs font-mono focus:border-[var(--sp-harbour-teal)] focus:ring-1 focus:ring-[var(--sp-harbour-teal)] shadow-2xs"
                              placeholder="—"
                            />
                          </div>
                        ))}
                      </div>

                      {/* Milestones & Sailing Journey Highlights */}
                      <div className="md:col-span-3 border-t border-[var(--sp-cool-veil)] pt-4 space-y-2">
                        <p className="text-[10px] font-bold text-[var(--sp-charcoal)] uppercase tracking-wider">
                          Career Milestones &amp; Sailing Journey Highlights
                        </p>
                        <p className="text-[11px] text-[var(--sp-slate-soft)]">
                          Key moments, breakthroughs, and campaigns displayed on the sailor profile timeline.
                        </p>
                        <AdminMilestonesEditor
                          journeyRaw={sailorForm.sailingJourney}
                          onChange={(nextRaw) =>
                            setSailorForm({ ...sailorForm, sailingJourney: nextRaw })
                          }
                        />
                      </div>
                    </div>

                    <div className="flex justify-end gap-2 border-t border-[var(--sp-cool-veil)] pt-4 sticky bottom-0 bg-[var(--sp-warm-white)] pb-1">
                      <button
                        type="button"
                        onClick={() => setEditingSailorId(null)}
                        className="rounded-full border border-[var(--sp-cool-veil)] bg-white px-4 py-2 text-xs font-bold text-[var(--sp-charcoal)] hover:bg-[var(--sp-sailcloth)] shadow-xs"
                      >
                        Cancel
                      </button>
                      <button
                        type="button"
                        disabled={saving}
                        onClick={handleSaveSailor}
                        className="rounded-full bg-[var(--sp-racing-orange)] px-5 py-2 text-xs font-bold text-white hover:brightness-105 shadow-sm disabled:opacity-40"
                      >
                        {saving ? "Saving…" : "Save Sailor"}
                      </button>
                    </div>
                    </div>
                  </div>
                )}

                {/* Sailors List */}
                <div className="glass-panel rounded-2xl sm:rounded-3xl border border-white/5 overflow-hidden">
                  <div className="p-4 sm:p-6 border-b border-white/5 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    <div>
                      <h3 className="text-base font-bold text-white">Sailors List</h3>
                      <p className="text-xs text-slate-500">
                        Click headers to sort. Choose columns to show. Edit profile or competitions per sailor.
                      </p>
                    </div>
                    <div className="flex flex-wrap items-center gap-2">
                      <div className="relative">
                        <button
                          type="button"
                          onClick={() => setDbColPickerOpen((o) => !o)}
                          className="rounded-full bg-white border border-[var(--sp-cool-veil)] px-4 py-2 text-xs font-bold text-[var(--sp-charcoal)] hover:bg-[var(--sp-sailcloth)] flex items-center gap-1.5 shadow-sm"
                        >
                          <Columns3 className="h-4 w-4 text-[var(--sp-racing-orange)]" />
                          Columns
                        </button>
                        {dbColPickerOpen && (
                          <div className="absolute right-0 top-full mt-2 z-30 w-56 rounded-xl border border-[var(--sp-cool-veil)] bg-white shadow-xl p-3 space-y-1.5">
                            <p className="text-[10px] font-bold text-[var(--sp-slate)] uppercase mb-2">
                              Visible columns
                            </p>
                            {DB_SAILOR_COLUMNS.map((c) => (
                              <label
                                key={c.key}
                                className="flex items-center gap-2 text-xs text-[var(--sp-charcoal)] cursor-pointer hover:text-[var(--sp-racing-orange)]"
                              >
                                <input
                                  type="checkbox"
                                  checked={colOn(c.key)}
                                  disabled={c.key === "name"}
                                  onChange={() =>
                                    setDbColVisible((prev) => ({
                                      ...prev,
                                      [c.key]: !colOn(c.key),
                                    }))
                                  }
                                  className="rounded border-[var(--sp-cool-veil)] text-orange-600 h-3.5 w-3.5"
                                />
                                {c.label}
                                {!c.defaultOn && (
                                  <span className="text-[9px] text-[var(--sp-muted)]">optional</span>
                                )}
                              </label>
                            ))}
                            <button
                              type="button"
                              onClick={() => setDbColVisible(defaultDbColVisible())}
                              className="mt-2 w-full text-[10px] font-bold text-orange-600 hover:text-orange-700"
                            >
                              Reset defaults
                            </button>
                          </div>
                        )}
                      </div>
                      <button
                        onClick={() => {
                          setCompetitionsSailorId(null);
                          setEditingSailorId("new");
                          setSailorForm({
                            ...emptySailorForm(),
                            sailNumber: "SGP ",
                          });
                        }}
                        className="rounded-full bg-orange-600 hover:bg-orange-500 px-4 py-2 text-xs font-bold text-white flex items-center gap-1"
                      >
                        <Plus className="h-4 w-4" />
                        Add Sailor
                      </button>
                    </div>
                  </div>

                  <div className="overflow-x-auto">
                    <table className="w-full text-left border-collapse text-xs min-w-[720px]">
                      <thead>
                        <tr className="border-b border-[var(--sp-cool-veil)] bg-[var(--sp-sailcloth)] text-[10px] font-bold text-[var(--sp-slate)] uppercase tracking-wider">
                          <th className="py-3 px-3 w-10 text-center">
                            <input
                              type="checkbox"
                              checked={
                                sortedDbSailors.length > 0 &&
                                sortedDbSailors.every((s) =>
                                  selectedSailors.includes(s.id)
                                )
                              }
                              onChange={toggleSelectAllVisible}
                              className="rounded border-[var(--sp-cool-veil)] text-orange-600 h-3.5 w-3.5"
                              title="Select all visible"
                            />
                          </th>
                          {DB_SAILOR_COLUMNS.filter((c) => colOn(c.key)).map((c) => (
                            <th
                              key={c.key}
                              className={`py-3 px-4 whitespace-nowrap ${
                                c.key === "best3" ||
                                c.key === "goldEntry" ||
                                c.key === "silverEntry" ||
                                c.key === "dropDate" ||
                                c.key.startsWith("hist") ||
                                ["worlds", "european", "asian", "seaGames"].includes(
                                  c.key
                                )
                                  ? "text-center"
                                  : ""
                              }`}
                            >
                              <button
                                type="button"
                                onClick={() => toggleDbSort(c.key)}
                                className="inline-flex items-center gap-1 hover:text-white"
                              >
                                {c.label}
                                {dbSortKey === c.key ? (
                                  dbSortDir === "asc" ? (
                                    <ArrowUp className="h-3 w-3 text-orange-400" />
                                  ) : (
                                    <ArrowDown className="h-3 w-3 text-orange-400" />
                                  )
                                ) : (
                                  <ArrowUpDown className="h-3 w-3 opacity-40" />
                                )}
                              </button>
                            </th>
                          ))}
                          <th className="py-3 px-4 text-right">Actions</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-white/5 font-semibold text-slate-300">
                        {sortedDbSailors.length === 0 && (
                          <tr>
                            <td colSpan={20} className="p-0">
                              <AdminEmptyState
                                icon={Users}
                                title={
                                  sailorList.length === 0
                                    ? "No sailors loaded"
                                    : "No sailors match filters"
                                }
                                description={
                                  sailorList.length === 0
                                    ? "Import a regatta or add a sailor to start the roster."
                                    : "Clear search or widen fleet/class/squad filters."
                                }
                                action={
                                  isSuperadmin
                                    ? {
                                        label: "Add sailor",
                                        onClick: () => {
                                          setSailorForm({
                                            ...emptySailorForm(),
                                          });
                                          setEditingSailorId("new");
                                        },
                                      }
                                    : undefined
                                }
                              />
                            </td>
                          </tr>
                        )}
                        {paginatedSailors.map((s) => {
                          const seriesLabel = seriesLabelOf(s);
                          const isChecked = selectedSailors.includes(s.id);
                          const cells: Record<string, React.ReactNode> = {
                            name: (
                              <span className="font-bold text-white">
                                {s.name}
                                {s.nationality && !colOn("nationality") ? (
                                  <span className="block text-[10px] font-semibold text-slate-500 mt-0.5">
                                    {s.nationality}
                                  </span>
                                ) : null}
                              </span>
                            ),
                            sailNumber: (
                              <span className="font-mono text-slate-400">
                                {s.sailNumber}
                              </span>
                            ),
                            sailNumberIlca4: (
                              <span className="font-mono text-sky-300/90">
                                {s.sailNumberIlca4 || "—"}
                              </span>
                            ),
                            boardNumber: (
                              <span className="font-mono text-teal-300/90">
                                {s.boardNumber || "—"}
                              </span>
                            ),
                            nationality: (
                              <span className="text-slate-300">
                                {s.nationality || "—"}
                                {s.nationalityFromSail ? (
                                  <span
                                    className="ml-1.5 inline-flex rounded-full bg-[var(--sp-racing-mist)] border border-[var(--sp-racing-deep)] px-1.5 py-px text-[11px] font-bold text-[var(--sp-charcoal)]"
                                    title="Nationality was auto-set from sail number — verify"
                                  >
                                    from sail
                                  </span>
                                ) : null}
                              </span>
                            ),
                            ilca4List: (
                              <span className="flex flex-wrap gap-1">
                                {s.ilca4NationalList ? (
                                  <span className="text-[10px] font-bold text-sky-300">
                                    ILCA 4
                                  </span>
                                ) : null}
                                {isSailorOnIlca6NationalList(s) ? (
                                  <span className="text-[10px] font-bold text-sky-300">
                                    ILCA 6
                                  </span>
                                ) : null}
                                {!s.ilca4NationalList &&
                                !isSailorOnIlca6NationalList(s) ? (
                                  <span className="text-slate-600">—</span>
                                ) : null}
                              </span>
                            ),
                            series: (
                              <span
                                className={`text-[10px] font-bold px-2 py-0.5 rounded border ${
                                  seriesLabel.startsWith("SG Optimist")
                                    ? "bg-sky-500/10 text-sky-300 border-sky-500/25"
                                    : seriesLabel === "Dropped"
                                      ? "bg-amber-500/10 text-amber-300 border-amber-500/20"
                                      : "bg-white/5 text-slate-500 border-white/10"
                                }`}
                              >
                                {seriesLabel}
                              </span>
                            ),
                            best3: (
                              <span className="font-mono font-black text-white">
                                {best3BySailor[s.id] != null
                                  ? best3BySailor[s.id]
                                  : "—"}
                              </span>
                            ),
                            gender: formatGenderLabel(s.gender),
                            birthYear: (() => {
                              const y = birthYear(s.dob as string | null);
                              return y != null ? (
                                <span className="font-mono text-white">{y}</span>
                              ) : (
                                <span className="text-slate-600">—</span>
                              );
                            })(),
                            // legacy localStorage column key
                            age: (() => {
                              const y = birthYear(s.dob as string | null);
                              return y != null ? (
                                <span className="font-mono text-white">{y}</span>
                              ) : (
                                <span className="text-slate-600">—</span>
                              );
                            })(),
                            club: s.club || "—",
                            school: s.school || "—",
                            goldEntry: (
                              <span className="font-mono">
                                {s.goldEntryDate
                                  ? String(s.goldEntryDate).slice(0, 10)
                                  : "-"}
                              </span>
                            ),
                            silverEntry: (
                              <span className="font-mono">
                                {s.silverEntryDate
                                  ? String(s.silverEntryDate).slice(0, 10)
                                  : "-"}
                              </span>
                            ),
                            dropDate: (
                              <span className="font-mono">
                                {s.dropDate ? String(s.dropDate).slice(0, 10) : "-"}
                              </span>
                            ),
                            squadJan25: s.natSquadStatusJan25 || "—",
                            squadJul25: s.natSquadStatusJul25 || "—",
                            squadJan26: s.natSquadStatusJan26 || "—",
                            squadJul26: s.natSquadStatusJul26 || "—",
                            squadJan27: s.natSquadStatusJan27 || "—",
                            squadJul27: s.natSquadStatusJul27 || "—",
                            histJun24: s.histRankingJun24 ?? "—",
                            histDec24: s.histRankingDec24 ?? "—",
                            histJun25: s.histRankingJun25 ?? "—",
                            histDec25: s.histRankingDec25 ?? "—",
                            histJun26: s.histRankingJun26 ?? "—",
                            histDec26: s.histRankingDec26 ?? "—",
                            worlds: s.worlds != null && s.worlds !== "" ? String(s.worlds) : "—",
                            european: s.european != null && s.european !== "" ? String(s.european) : "—",
                            asian: s.asian != null && s.asian !== "" ? String(s.asian) : "—",
                            seaGames: s.seaGames != null && s.seaGames !== "" ? String(s.seaGames) : "—",
                          };
                          return (
                            <tr
                              key={s.id}
                              className={`hover:bg-[var(--sp-sailcloth)]/50 transition-colors ${
                                isChecked
                                  ? "bg-orange-500/10"
                                  : competitionsSailorId === s.id
                                    ? "bg-orange-500/5"
                                    : ""
                              }`}
                            >
                              <td className="py-3 px-3 text-center">
                                <input
                                  type="checkbox"
                                  checked={isChecked}
                                  onChange={() => toggleSelectSailor(s.id)}
                                  className="rounded border-[var(--sp-cool-veil)] text-orange-600 h-3.5 w-3.5"
                                />
                              </td>
                              {DB_SAILOR_COLUMNS.filter((c) => colOn(c.key)).map(
                                (c) => (
                                  <td
                                    key={c.key}
                                    className={`py-3 px-4 ${
                                      c.key === "best3" ||
                                      c.key === "goldEntry" ||
                                      c.key === "silverEntry" ||
                                      c.key === "dropDate" ||
                                      c.key.startsWith("hist") ||
                                      [
                                        "worlds",
                                        "european",
                                        "asian",
                                        "seaGames",
                                      ].includes(c.key)
                                        ? "text-center font-mono"
                                        : ""
                                    }`}
                                  >
                                    {cells[c.key]}
                                  </td>
                                )
                              )}
                              <td className="py-3 px-4 text-right">
                                <div className="flex justify-end items-center gap-2">
                                  <button
                                    type="button"
                                    title="View & edit all regatta results for this sailor"
                                    onClick={(e) => {
                                      e.preventDefault();
                                      e.stopPropagation();
                                      void openSailorResults(s.id);
                                    }}
                                    className="inline-flex items-center gap-1 rounded-full border border-[var(--sp-cool-veil)] bg-white px-2.5 py-1 text-[10px] font-bold text-[var(--sp-charcoal)] hover:border-orange-300 hover:text-orange-600 shadow-sm"
                                  >
                                    <Medal className="h-3.5 w-3.5 text-orange-500" />
                                    Results
                                  </button>
                                  <button
                                    type="button"
                                    title="Edit profile"
                                    onClick={(e) => {
                                      e.preventDefault();
                                      e.stopPropagation();
                                      openSailor(s.id);
                                    }}
                                    className="inline-flex items-center gap-1 rounded-full border border-[var(--sp-cool-veil)] bg-white px-2.5 py-1 text-[10px] font-bold text-[var(--sp-charcoal)] hover:bg-[var(--sp-sailcloth)] shadow-2xs"
                                  >
                                    <Edit3 className="h-3.5 w-3.5 text-[var(--sp-slate-soft)]" />
                                    Edit
                                  </button>
                                  <button
                                    type="button"
                                    aria-label={`Delete sailor ${s.name}`}
                                    title="Delete sailor"
                                    onClick={() => handleDeleteSailor(s.id)}
                                    className="text-[var(--sp-slate-soft)] hover:text-rose-600 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-rose-500 rounded"
                                  >
                                    <Trash2 className="h-4 w-4" />
                                  </button>
                                </div>
                              </td>
                            </tr>
                          );
                        })}
                      </tbody>
                    </table>
                  </div>

                  {/* Pagination controls */}
                  <div className="flex flex-wrap items-center justify-between gap-3 px-4 py-3 border-t border-[var(--sp-cool-veil)] text-xs text-slate-400">
                    <div className="flex items-center gap-2">
                      <span>
                        Showing{" "}
                        <span className="font-bold text-white">
                          {totalSailors > 0 ? startIndex + 1 : 0}–{endIndex}
                        </span>{" "}
                        of{" "}
                        <span className="font-bold text-white">
                          {totalSailors}
                        </span>{" "}
                        sailors
                      </span>
                      {selectedSailors.length > 0 && (
                        <span className="text-orange-400 font-semibold ml-2">
                          ({selectedSailors.length} selected)
                        </span>
                      )}
                    </div>
                    <div className="flex items-center gap-3">
                      <label className="flex items-center gap-1.5 text-[11px] text-slate-400">
                        <span>Per page:</span>
                        <select
                          value={pageSize}
                          onChange={(e) => {
                            setPageSize(Number(e.target.value));
                            setCurrentPage(1);
                          }}
                          className="rounded-lg border border-[var(--sp-cool-veil)] bg-slate-900 px-2 py-1 text-xs text-white"
                        >
                          <option value={25}>25</option>
                          <option value={50}>50</option>
                          <option value={100}>100</option>
                          <option value={250}>250</option>
                        </select>
                      </label>
                      <div className="inline-flex items-center gap-1">
                        <button
                          type="button"
                          disabled={page <= 1}
                          onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                          className="px-2.5 py-1 rounded-lg border border-white/10 hover:bg-white/5 disabled:opacity-40 disabled:cursor-not-allowed font-medium text-xs text-slate-200 cursor-pointer"
                        >
                          Previous
                        </button>
                        <span className="px-2 text-xs text-slate-300">
                          {page} / {totalPages}
                        </span>
                        <button
                          type="button"
                          disabled={page >= totalPages}
                          onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                          className="px-2.5 py-1 rounded-lg border border-white/10 hover:bg-white/5 disabled:opacity-40 disabled:cursor-not-allowed font-medium text-xs text-slate-200 cursor-pointer"
                        >
                          Next
                        </button>
                      </div>
                    </div>
                  </div>

                  <p className="px-4 py-2 text-[10px] text-slate-600 border-t border-white/5">
                    Tick rows for bulk edit · Filter by ILCA 4 or dual-class · Best 3 of 5 =
                    Optimist SG half score · ILCA sail # / national list via bulk or Columns ·
                    Ranking tools also under the ILCA 4 admin tab.
                  </p>
                </div>
              </div>

  );
}

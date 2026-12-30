"use client";

import { useState, useEffect, useMemo, type Dispatch, type SetStateAction } from "react";
import { natSquadFieldForPeriod } from "@/lib/ranking";
import { useSailorDuplicateDecisions } from "./useSailorDuplicateDecisions";
import { findDuplicateSailorPairs } from "@/lib/nameMatch";
import {
  DB_COLS_STORAGE,
  defaultDbColVisible,
} from "@/components/admin/adminConstants";
import { parseApi, apiErr, apiStr, apiNum } from "@/components/admin/parseApi";
import {
  emptySailorForm,
  sailorFormFromAdmin,
} from "@/components/admin/adminForms";
import { mergeSailorsClient, fetchSailorMergePlan } from "@/components/admin/mergeSailorsClient";
import { useFeedback } from "@/components/ui/FeedbackProvider";
import { birthYear } from "@/lib/age";
import { currentPeriodFromSgToday, isHalfBoundaryYmd } from "@/lib/datesSg";
import { errorMessage } from "@/lib/errors";
import { cascadeLine, summarizeNames } from "@/lib/confirmCopy";
import {
  isInSgSeries,
  seriesMembershipLabel,
} from "@/lib/seriesMembership";
import { fleetTagSaveValues } from "@/lib/fleetTags";
import { isSailorOnIlca6NationalList } from "@/lib/ilca6NationalList";
import type { SailorAdmin } from "@/types/sailor";
import type { ResultAdmin } from "@/types/result";

type UseAdminSailorsArgs = {
  isSuperadmin: boolean;
  sailorList: SailorAdmin[];
  setSailorList: Dispatch<SetStateAction<SailorAdmin[]>>;
  resultsList: ResultAdmin[];
  setResultsList: Dispatch<SetStateAction<ResultAdmin[]>>;
  /** Included so best3 refreshes when regatta set changes. */
  regattaListLength: number;
  refreshResultsList: (opts?: { regattaId?: string }) => Promise<void>;
  /** Competitions modal open — sailors clears editingSailorId then delegates. */
  openSailorResultsBase: (sailorId: string) => void | Promise<void>;
  competitionsSailorId: string | null;
  setCompetitionsSailorId: Dispatch<SetStateAction<string | null>>;
  /** Refetch sailors (and results when deletes cascade) from the server. */
  invalidateSailors?: () => void;
  invalidateResults?: () => void;
  loadRankingSummary?: boolean;
  /** Expensive fuzzy matching belongs only to the duplicate-review view. */
  loadDuplicateReview?: boolean;
};

/**
 * Sailors Database sub-tab: filters, sort, columns, selection, duplicates,
 * bulk ops, form CRUD, best3, empty-series cleanup, nationality backfill.
 */
export function useAdminSailors({
  isSuperadmin,
  sailorList,
  setSailorList,
  resultsList,
  setResultsList,
  regattaListLength,
  refreshResultsList,
  openSailorResultsBase,
  competitionsSailorId,
  setCompetitionsSailorId,
  invalidateSailors,
  invalidateResults,
  loadRankingSummary = true,
  loadDuplicateReview = false,
}: UseAdminSailorsArgs) {
  const { toast, confirm, prompt } = useFeedback();
  const duplicateReview = useSailorDuplicateDecisions(isSuperadmin && loadDuplicateReview);
  const ignoredDuplicateKeys = duplicateReview.keys;

  const [selectedSailors, setSelectedSailors] = useState<string[]>([]);
  const [bulkField, setBulkField] = useState<string>("");
  const [bulkValue, setBulkValue] = useState<string>("");
  const [bulkStatus, setBulkStatus] = useState<string | null>(null);

  const [dbSearch, setDbSearch] = useState("");
  const [dbFleetFilter, setDbFleetFilter] = useState<string>("all");
  const [dbSquadFilter, setDbSquadFilter] = useState<string>("all");
  const [dbColVisible, setDbColVisible] = useState<Record<string, boolean>>(
    defaultDbColVisible
  );
  const [dbColPickerOpen, setDbColPickerOpen] = useState(false);
  const [dbSortKey, setDbSortKey] = useState<string>("name");
  const [dbSortDir, setDbSortDir] = useState<"asc" | "desc">("asc");
  const [best3BySailor, setBest3BySailor] = useState<Record<string, number>>(
    {}
  );
  const [editingSailorId, setEditingSailorId] = useState<string | null>(null);
  const [sailorForm, setSailorForm] = useState(emptySailorForm);
  const [showDuplicateFinder, setShowDuplicateFinder] = useState(false);
  /** Double-submit guard for mutating actions (save / bulk / merge / delete). */
  const [saving, setSaving] = useState(false);

  const openSailorResults = (sailorId: string) => {
    setEditingSailorId(null);
    return openSailorResultsBase(sailorId);
  };

  const openSailor = (sailorId: string) => {
    const sailor = sailorList.find((row) => row.id === sailorId);
    if (!sailor) return false;
    setCompetitionsSailorId(null);
    setSailorForm(sailorFormFromAdmin(sailor));
    setEditingSailorId(sailor.id);
    return true;
  };

  // Column prefs
  useEffect(() => {
    try {
      const raw = localStorage.getItem(DB_COLS_STORAGE);
      if (raw) {
        const parsed = JSON.parse(raw) as Record<string, boolean>;
        // Hydrate browser-only preferences after SSR to avoid a mismatch.
        // eslint-disable-next-line react-hooks/set-state-in-effect
        setDbColVisible({ ...defaultDbColVisible(), ...parsed });
      }
    } catch {
      /* ignore */
    }
  }, []);

  useEffect(() => {
    try {
      localStorage.setItem(DB_COLS_STORAGE, JSON.stringify(dbColVisible));
    } catch {
      /* ignore */
    }
  }, [dbColVisible]);

  // Best 3 of 5 for current SG half (Gold + Silver)
  useEffect(() => {
    if (!loadRankingSummary || sailorList.length === 0) return;
    let cancelled = false;
    (async () => {
      try {
        const cur = currentPeriodFromSgToday();
        const halfQ = encodeURIComponent(cur.half);
        const [g, s] = await Promise.all([
          fetch(
            `/api/rankings?fleet=Gold&year=${cur.year}&half=${halfQ}`
          ).then((r) => r.json()),
          fetch(
            `/api/rankings?fleet=Silver&year=${cur.year}&half=${halfQ}`
          ).then((r) => r.json()),
        ]);
        if (cancelled) return;
        const m: Record<string, number> = {};
        for (const row of [...(g.ranked || []), ...(s.ranked || [])]) {
          if (row?.id != null && row.overallScore != null) {
            m[row.id] = row.overallScore;
          }
        }
        setBest3BySailor(m);
      } catch {
        if (!cancelled) setBest3BySailor({});
      }
    })();
    return () => {
      cancelled = true;
    };
  }, [loadRankingSummary, sailorList, resultsList, regattaListLength]);

  const filteredDbSailors = useMemo(() => {
    const q = dbSearch.trim().toLowerCase();
    return sailorList.filter((s) => {
      if (q) {
        const hay =
          `${s.name} ${s.sailNumber || ""} ${s.sailNumberIlca4 || ""} ${s.boardNumber || ""} ${s.club || ""} ${s.school || ""} ${s.handle || ""}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }
      if (dbFleetFilter !== "all") {
        const inSeries = isInSgSeries(s);
        const hasIlca =
          Boolean(String(s.sailNumberIlca4 || "").trim()) ||
          Boolean((s as { ilca4NationalList?: boolean }).ilca4NationalList);
        if (dbFleetFilter === "series" && !inSeries) return false;
        if (dbFleetFilter === "guest" && inSeries) return false;
        if (dbFleetFilter === "gold") {
          if (!inSeries || !s.goldEntryDate) return false;
        }
        if (dbFleetFilter === "silver") {
          if (!inSeries || s.goldEntryDate) return false;
        }
        if (dbFleetFilter === "ilca4" && !hasIlca) return false;
        if (dbFleetFilter === "ilca4list" && s.ilca4NationalList !== true) {
          return false;
        }
        if (dbFleetFilter === "ilca6" && !isSailorOnIlca6NationalList(s)) {
          return false;
        }
        if (dbFleetFilter === "dual") {
          const hasOpti =
            inSeries ||
            Boolean(s.goldEntryDate) ||
            Boolean(s.silverEntryDate) ||
            (Boolean(String(s.sailNumber || "").trim()) &&
              !/^SGP\s*0+$/i.test(String(s.sailNumber)));
          if (!hasIlca || !hasOpti) return false;
        }
      }
      if (dbSquadFilter !== "all") {
        const field = natSquadFieldForPeriod(currentPeriodFromSgToday());
        const periodVal = field
          ? (s as Record<string, unknown>)[field]
          : null;
        const sq =
          periodVal || s.natSquadStatusJul26 || s.nationalSquadStatus || "";
        if (String(sq) !== dbSquadFilter) return false;
      }
      return true;
    });
  }, [sailorList, dbSearch, dbFleetFilter, dbSquadFilter]);

  const seriesLabelOf = (s: Parameters<typeof seriesMembershipLabel>[0]) =>
    seriesMembershipLabel(s);

  /** In SG Fleet with no gold/silver entry — cannot rank until stamped */
  const emptySeriesCount = useMemo(
    () =>
      sailorList.filter((s) => {
        const cf = String(s.currentFleet || "")
          .trim()
          .toLowerCase();
        const isSeriesTag =
          cf === "series" ||
          cf === "gold" ||
          cf === "silver" ||
          cf === "in sg fleet" ||
          cf === "member";
        if (!isSeriesTag) return false;
        return !s.goldEntryDate && !s.silverEntryDate;
      }).length,
    [sailorList]
  );

  const handleCleanupEmptySeries = async () => {
    if (!isSuperadmin) {
      toast.error("Only Superadmins can run this.");
      return;
    }
    const ok = await confirm({
      title: "Stamp empty Series sailors?",
      message: `Stamp silver entry (Singapore today) on ${emptySeriesCount} Series sailor(s) with no entry dates?`,
      confirmLabel: "Continue",
    });
    if (!ok) return;
    try {
      const res = await fetch("/api/admin/sailors", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ action: "stampEmptySeriesSilver" }),
      });
      const data = await parseApi(res);
      if (!res.ok) throw new Error(apiErr(data, "Cleanup failed"));
      invalidateSailors?.();
      toast.success(
        apiStr(data, "message") ||
          `Updated ${apiNum(data, "updated") ?? 0} sailors`
      );
    } catch (e: unknown) {
      toast.error(errorMessage(e, "Cleanup failed"));
    }
  };

  const duplicatePairs = useMemo(() => {
    if (!isSuperadmin || !loadDuplicateReview) return [];
    const pairKey = (a: string, b: string) => [a, b].sort().join("|");
    return findDuplicateSailorPairs(
      sailorList.map((s) => ({
        id: s.id,
        name: s.name,
        sailNumber: s.sailNumber,
      })),
      0.6
    ).filter((p) => !ignoredDuplicateKeys.has(pairKey(p.a.id, p.b.id)));
  }, [isSuperadmin, loadDuplicateReview, sailorList, ignoredDuplicateKeys]);

  const sortedDbSailors = useMemo(() => {
    const rows = [...filteredDbSailors];
    const dir = dbSortDir === "asc" ? 1 : -1;
    const val = (s: SailorAdmin): string | number => {
      switch (dbSortKey) {
        case "name":
          return s.name || "";
        case "sailNumber":
          return s.sailNumber || "";
        case "series":
          return seriesLabelOf(s);
        case "best3":
          return best3BySailor[s.id] ?? 99999;
        case "gender":
          return s.gender || "";
        case "birthYear":
        case "age": {
          const y = birthYear(s.dob as string | null);
          return y == null ? 99999 : y;
        }
        case "club":
          return s.club || "";
        case "nationality":
          return s.nationality || "";
        case "school":
          return s.school || "";
        case "goldEntry":
          return s.goldEntryDate ? String(s.goldEntryDate) : "";
        case "silverEntry":
          return s.silverEntryDate ? String(s.silverEntryDate) : "";
        case "dropDate":
          return s.dropDate ? String(s.dropDate) : "";
        case "squadJan25":
          return s.natSquadStatusJan25 || "";
        case "squadJul25":
          return s.natSquadStatusJul25 || "";
        case "squadJan26":
          return s.natSquadStatusJan26 || "";
        case "squadJul26":
          return s.natSquadStatusJul26 || "";
        case "histJun24":
          return s.histRankingJun24 ?? 99999;
        case "histDec24":
          return s.histRankingDec24 ?? 99999;
        case "histJun25":
          return s.histRankingJun25 ?? 99999;
        case "histDec25":
          return s.histRankingDec25 ?? 99999;
        case "histJun26":
          return s.histRankingJun26 ?? 99999;
        case "histDec26":
          return s.histRankingDec26 ?? 99999;
        case "worlds":
          return s.worlds != null ? String(s.worlds) : "";
        case "european":
          return s.european != null ? String(s.european) : "";
        case "asian":
          return s.asian != null ? String(s.asian) : "";
        case "seaGames":
          return s.seaGames != null ? String(s.seaGames) : "";
        default:
          return s.name || "";
      }
    };
    rows.sort((a, b) => {
      const av = val(a);
      const bv = val(b);
      if (typeof av === "number" && typeof bv === "number") {
        if (av !== bv) return (av - bv) * dir;
      } else {
        const c = String(av).localeCompare(String(bv), undefined, {
          numeric: true,
          sensitivity: "base",
        });
        if (c !== 0) return c * dir;
      }
      return String(a.name).localeCompare(String(b.name));
    });
    return rows;
  }, [filteredDbSailors, dbSortKey, dbSortDir, best3BySailor]);

  const toggleDbSort = (key: string) => {
    if (dbSortKey === key) setDbSortDir((d) => (d === "asc" ? "desc" : "asc"));
    else {
      setDbSortKey(key);
      setDbSortDir(key === "best3" ? "asc" : "asc");
    }
  };

  const colOn = (key: string) => dbColVisible[key] !== false;

  const toggleSelectSailor = (id: string) => {
    setSelectedSailors((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]
    );
  };

  const toggleSelectAllVisible = () => {
    const ids = sortedDbSailors.map((s) => s.id);
    const allOn =
      ids.length > 0 && ids.every((id) => selectedSailors.includes(id));
    if (allOn) {
      setSelectedSailors((prev) => prev.filter((id) => !ids.includes(id)));
    } else {
      setSelectedSailors((prev) => Array.from(new Set([...prev, ...ids])));
    }
  };

  const handleApplyBulk = async () => {
    if (saving) return;
    if (!isSuperadmin) {
      toast.error(
        "Error: 403 Forbidden. Only Superadmins can update fleet properties."
      );
      return;
    }
    if (selectedSailors.length === 0) {
      toast.error("Please select at least one sailor to bulk edit.");
      return;
    }
    if (!bulkField) {
      toast.error("Please select a field to update.");
      return;
    }
    setSaving(true);
    try {
      const res = await fetch("/api/admin/bulk", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          sailorIds: selectedSailors,
          field: bulkField,
          value: bulkValue,
        }),
      });
      const data = await parseApi(res);
      if (!res.ok) throw new Error(apiErr(data, "Bulk update failed"));

      setSailorList((prev) =>
        prev.map((s) => {
          if (!selectedSailors.includes(s.id)) return s;
          let typedValue: string | number | null = bulkValue;
          const isNumeric = [
            "histRankingJun24",
            "histRankingDec24",
            "histRankingJun25",
            "histRankingDec25",
            "histRankingJun26",
            "histRankingDec26",
            "weight",
          ].includes(bulkField);
          if (isNumeric)
            typedValue = bulkValue === "" ? null : parseInt(bulkValue) || null;
          else if (
            [
              "natSquadStatusJan25",
              "natSquadStatusJul25",
              "natSquadStatusJan26",
              "natSquadStatusJul26",
              "natSquadStatusJan27",
              "natSquadStatusJul27",
            ].includes(bulkField) &&
            bulkValue === "CLEAR"
          ) {
            typedValue = null;
          } else if (bulkValue === "") typedValue = null;
          const next = { ...s, [bulkField]: typedValue };
          if (
            bulkField === "natSquadStatusJul26" ||
            bulkField === "natSquadStatusJan27" ||
            bulkField === "natSquadStatusJul27"
          ) {
            next.nationalSquadStatus =
              typedValue == null ? null : String(typedValue);
          }
          return next;
        })
      );
      setBulkStatus(
        apiStr(data, "message") ||
          `Updated ${selectedSailors.length} sailors.`
      );
      setSelectedSailors([]);
      setBulkValue("");
      setTimeout(() => setBulkStatus(null), 3000);
      invalidateSailors?.();
    } catch (e: unknown) {
      toast.error(errorMessage(e));
    } finally {
      setSaving(false);
    }
  };

  const reviewMergePair = async (keepId: string, mergeId: string) => {
    const plan = await fetchSailorMergePlan(keepId, mergeId);
    if (!plan.canMerge) throw new Error(plan.conflicts.join("\n"));
    const evidence = await prompt({
      title: `Identity check for ${plan.keep.name} and ${plan.source.name}`,
      message:
        "Enter the official source and matching name/sail or board details that establish they are the same person.",
      label: "Source evidence or reason (10–2000 characters)",
      minLength: 10,
      maxLength: 2000,
      confirmLabel: "Continue",
      tone: "danger",
    });
    if (evidence === null) return null;
    const identity = (p: typeof plan.keep) => `${p.name} · ${p.sailNumber || p.sailNumberIlca4 || p.boardNumber || "no number"} · ${p.nationality || "country unknown"}${p.claimed ? " · claimed profile" : ""}`;
    const ok = await confirm({
      title: "Review sailor merge plan",
      message: `KEEP: ${identity(plan.keep)}\nSOURCE removed after transfer: ${identity(plan.source)}\n\n${plan.resultsToMove} scored entries and ${plan.participantLinksToMove} participant links move. ${plan.raceScoresPreserved} individual race scores and ${plan.evidenceLinksPreserved} evidence links stay intact. Other linked family, coach and equipment records are reconciled.\n\nIdentity evidence: ${evidence.trim()}\n\nConflicting entries are blocked; no finishing places are selected or replaced.`,
      confirmLabel: "Confirm this pair",
      tone: "danger",
    });
    return ok ? { reviewToken: plan.reviewToken, identityEvidence: evidence.trim() } : null;
  };

  const handleMergeSailors = async () => {
    if (saving) return;
    if (!isSuperadmin) {
      toast.error("Error: 403 Forbidden. Only Superadmins can merge sailors.");
      return;
    }
    if (selectedSailors.length !== 2) {
      toast.error("Select exactly two sailors (tick two checkboxes), then Merge.");
      return;
    }
    const [aId, bId] = selectedSailors;
    const a = sailorList.find((s) => s.id === aId);
    const b = sailorList.find((s) => s.id === bId);
    if (!a || !b) {
      toast.error("Could not find both sailors — refresh and try again.");
      return;
    }

    // Selection order is explicit: the first chosen sailor is retained.
    const keep = a;
    const merge = b;
    let review;
    try { review = await reviewMergePair(keep.id, merge.id); }
    catch (error) { toast.error(errorMessage(error, "Could not review this pair")); return; }
    if (!review) return;

    setSaving(true);
    try {
      const data = await mergeSailorsClient({
        keepId: keep.id,
        mergeId: merge.id,
        ...review,
        setSailorList,
        setResultsList,
        refreshResultsList: () => refreshResultsList(),
      });
      setSelectedSailors([]);
      setBulkStatus(
        data.message ||
          `Merged ${merge.name} → ${keep.name} (${data.resultsMoved ?? 0} results moved).`
      );
      setTimeout(() => setBulkStatus(null), 6000);
      toast.success(
        `${data.message || "Merged"}\n\nResults moved: ${data.resultsMoved ?? 0}\n` +
          `Existing race scores and evidence preserved.`
      );
      invalidateSailors?.();
      invalidateResults?.();
    } catch (e: unknown) {
      toast.error(errorMessage(e, "Merge failed"));
    } finally {
      setSaving(false);
    }
  };

  /** ILCA ranking panel: merge a known keep/merge pair via shared client. */
  const handleMergePair = async (keepId: string, mergeId: string) => {
    const keep = sailorList.find((s) => s.id === keepId);
    const merge = sailorList.find((s) => s.id === mergeId);
    if (!keep || !merge) {
      toast.error("Sailors not found");
      return;
    }
    if (!isSuperadmin || saving) return;
    try {
      const review = await reviewMergePair(keepId, mergeId);
      if (!review) return;
      const data = await mergeSailorsClient({
        keepId,
        mergeId,
        ...review,
        setSailorList,
        setResultsList,
      });
      toast.success(data.message || `Merged ${merge.name} → ${keep.name}`);
      invalidateSailors?.();
      invalidateResults?.();
    } catch (e: unknown) {
      toast.error(errorMessage(e, "Merge failed"));
    }
  };

  const handleBulkDelete = async () => {
    if (saving) return;
    if (!isSuperadmin) {
      toast.error("Superadmin only");
      return;
    }
    if (selectedSailors.length === 0) {
      toast.error("Select at least one sailor to delete.");
      return;
    }
    const selectedRows = sailorList.filter((s) =>
      selectedSailors.includes(s.id)
    );
    const resultCount = resultsList.filter((r) =>
      selectedSailors.includes(r.sailorId)
    ).length;
    const { listed, extra } = summarizeNames(
      selectedRows.map((s) => `${s.name} · ${s.sailNumber || "—"}`)
    );
    const ok = await confirm({
      title: `Delete ${selectedSailors.length} sailor(s)?`,
      message:
        `This permanently removes:\n${listed}` +
        (extra ? `\n• +${extra} more` : "") +
        `\n\nCascade:\n${cascadeLine("Regatta results", resultCount)}\n` +
        `• Aliases / claim links for these athletes\n\n` +
        `This cannot be undone.`,
      confirmLabel: "Delete permanently",
      tone: "danger",
      requireTypedConfirm: "DELETE",
    });
    if (!ok) return;
    setSaving(true);
    try {
      const res = await fetch("/api/admin/bulk", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          action: "delete",
          sailorIds: selectedSailors,
        }),
      });
      const data = await parseApi(res);
      if (!res.ok) throw new Error(apiErr(data, "Bulk delete failed"));
      setSailorList((prev) =>
        prev.filter((s) => !selectedSailors.includes(s.id))
      );
      setResultsList((prev) =>
        prev.filter((r) => !selectedSailors.includes(r.sailorId))
      );
      setSelectedSailors([]);
      setBulkStatus(apiStr(data, "message") || "Deleted.");
      setTimeout(() => setBulkStatus(null), 4000);
      invalidateSailors?.();
      invalidateResults?.();
    } catch (e: unknown) {
      toast.error(errorMessage(e));
    } finally {
      setSaving(false);
    }
  };

  const handleSaveSailor = async () => {
    if (saving) return;
    if (!isSuperadmin) {
      toast.error(
        "Error: 403 Forbidden. Only Superadmins can write to the database."
      );
      return;
    }
    if (!String(sailorForm.name || "").trim()) {
      toast.error("Name is required.");
      return;
    }
    const existing = sailorList.find((s) => s.id === editingSailorId);
    const wantsGold = Boolean(sailorForm.goldEntryDate);
    const hasSilverPath =
      Boolean(sailorForm.silverEntryDate) ||
      Boolean(existing?.silverEntryDate) ||
      Boolean(existing?.goldEntryDate);
    if (wantsGold && !hasSilverPath) {
      toast.error(
        "Gold entry requires Silver history first. Set Silver entry date, save, then set Gold entry."
      );
      return;
    }
    if (
      sailorForm.goldEntryDate &&
      !isHalfBoundaryYmd(String(sailorForm.goldEntryDate))
    ) {
      toast.error(
        "Gold entry date must be 1 Jan or 1 Jul (half-year boundary), e.g. 2026-01-01 or 2026-07-01."
      );
      return;
    }
    if (
      sailorForm.dropDate &&
      !isHalfBoundaryYmd(String(sailorForm.dropDate))
    ) {
      toast.error(
        "Drop date must be 1 Jan or 1 Jul (half-year boundary), e.g. 2026-07-01."
      );
      return;
    }
    const dateOnly = (v: unknown) => {
      if (v == null || v === "") return null;
      const s = String(v);
      return /^\d{4}-\d{2}-\d{2}/.test(s) ? s.slice(0, 10) : s;
    };
    const fleetTags = fleetTagSaveValues(sailorForm);
    const payload = {
      name: sailorForm.name,
      handle: sailorForm.handle,
      sailNumber: sailorForm.sailNumber,
      sailNumberIlca4: sailorForm.sailNumberIlca4
        ? String(sailorForm.sailNumberIlca4).trim() || null
        : null,
      boardNumber: sailorForm.boardNumber
        ? String(sailorForm.boardNumber).trim() || null
        : null,
      club: sailorForm.club,
      school: sailorForm.school ?? null,
      nationality: sailorForm.nationality || null,
      gender: sailorForm.gender,
      bio: sailorForm.bio || null,
      nationalSquadStatus:
        sailorForm.natSquadStatusJul27 ||
        sailorForm.natSquadStatusJan27 ||
        sailorForm.natSquadStatusJul26 ||
        sailorForm.nationalSquadStatus ||
        null,
      currentFleet: fleetTags.currentFleet,
      ilca4NationalList: fleetTags.ilca4NationalList,
      ilca6NationalList: fleetTags.ilca6NationalList,
      goldEntryDate: dateOnly(sailorForm.goldEntryDate),
      silverEntryDate: dateOnly(sailorForm.silverEntryDate),
      dropDate: dateOnly(sailorForm.dropDate),
      dob: dateOnly(sailorForm.dob),
      weight:
        sailorForm.weight === "" || sailorForm.weight == null
          ? null
          : sailorForm.weight,
      instagram: sailorForm.instagram || null,
      avatarUrl: sailorForm.avatarUrl || null,
      natSquadStatusJan25: sailorForm.natSquadStatusJan25 || null,
      natSquadStatusJul25: sailorForm.natSquadStatusJul25 || null,
      natSquadStatusJan26: sailorForm.natSquadStatusJan26 || null,
      natSquadStatusJul26: sailorForm.natSquadStatusJul26 || null,
      natSquadStatusJan27: sailorForm.natSquadStatusJan27 || null,
      natSquadStatusJul27: sailorForm.natSquadStatusJul27 || null,
      histRankingJun24: sailorForm.histRankingJun24 || null,
      histRankingDec24: sailorForm.histRankingDec24 || null,
      histRankingJun25: sailorForm.histRankingJun25 || null,
      histRankingDec25: sailorForm.histRankingDec25 || null,
      histRankingJun26: sailorForm.histRankingJun26 || null,
      histRankingDec26: sailorForm.histRankingDec26 || null,
      worlds: sailorForm.worlds || null,
      european: sailorForm.european || null,
      asian: sailorForm.asian || null,
      seaGames: sailorForm.seaGames || null,
      sailingJourney: sailorForm.sailingJourney || null,
    };
    setSaving(true);
    try {
      if (editingSailorId === "new") {
        const res = await fetch("/api/admin/sailors", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify(payload),
        });
        const data = await parseApi(res);
        if (!res.ok) throw new Error(apiErr(data, "Create failed"));
        const sailor = data.sailor as SailorAdmin;
        setSailorList((prev) => [...prev, sailor]);
        const warning = apiStr(data, "warning");
        toast.success(
          warning
            ? `Sailor created. Note: ${warning}`
            : "Sailor created successfully!"
        );
      } else {
        const res = await fetch("/api/admin/sailors", {
          method: "PATCH",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ ...payload, id: editingSailorId }),
        });
        const data = await parseApi(res);
        if (!res.ok) throw new Error(apiErr(data, "Update failed"));
        const sailor = data.sailor as SailorAdmin;
        setSailorList((prev) =>
          prev.map((s) => (s.id === editingSailorId ? sailor : s))
        );
        const warning = apiStr(data, "warning");
        toast.success(
          warning
            ? `Sailor updated. Note: ${warning}`
            : "Sailor updated successfully!"
        );
      }
      invalidateSailors?.();
      setEditingSailorId(null);
    } catch (e: unknown) {
      toast.error(errorMessage(e, "Update failed"));
    } finally {
      setSaving(false);
    }
  };

  const handleDeleteSailor = async (id: string) => {
    if (!isSuperadmin) {
      toast.error(
        "Error: 403 Forbidden. Only Superadmins can write to the database."
      );
      return;
    }
    if (!id) {
      toast.error("Missing sailor id — refresh the page and try again.");
      return;
    }
    const sailor = sailorList.find((s) => s.id === id);
    const resultCount = resultsList.filter((r) => r.sailorId === id).length;
    const label = sailor
      ? `${sailor.name} · ${sailor.sailNumber || "—"}`
      : id;
    const ok = await confirm({
      title: `Delete ${sailor?.name || "this sailor"}?`,
      message:
        `${label}\n\nCascade:\n${cascadeLine("Regatta results", resultCount)}\n` +
        `• Aliases linked to this athlete\n\nThis cannot be undone.`,
      confirmLabel: "Delete sailor",
      tone: "danger",
    });
    if (!ok) return;
    try {
      const res = await fetch(
        `/api/admin/sailors?id=${encodeURIComponent(id)}`,
        { method: "DELETE" }
      );
      const data = await parseApi(res);
      if (!res.ok) throw new Error(apiErr(data, "Delete failed"));
      setSailorList((prev) => prev.filter((s) => s.id !== id));
      setResultsList((prev) => prev.filter((r) => r.sailorId !== id));
      invalidateSailors?.();
      invalidateResults?.();
      toast.success("Sailor deleted.");
    } catch (e: unknown) {
      toast.error(errorMessage(e));
    }
  };

  const panelProps = {
    filteredDbSailors,
    sortedDbSailors,
    selectedSailors,
    setSelectedSailors,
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
    duplicatePairs,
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
    showDuplicateFinder,
    setShowDuplicateFinder,
    bulkStatus,
    openSailorResults,
    openSailor,
    competitionsSailorId,
    setCompetitionsSailorId,
    emptySeriesCount,
    onCleanupEmptySeries: handleCleanupEmptySeries,
  };

  return {
    panelProps,
    editingSailorId,
    setEditingSailorId,
    handleMergePair,
    openSailor,
  };
}

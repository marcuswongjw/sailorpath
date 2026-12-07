"use client";

import { useRef, useState } from "react";
import { resultRowIssues } from "@/lib/resultsWorkflow/validation";
import Link from "next/link";
import {
  Upload,
  AlertTriangle,
  CheckCircle,
  Trophy,
  ExternalLink,
} from "lucide-react";
import {
  type RegattaImportRow,
} from "@/lib/excel/parseRegattaResultsSheet";
import { parseRegattaTitle, resolvedImportDate } from "@/lib/excel/parseRegattaTitle";
import { parseApi, apiErr, apiStr, type AdminApiJson } from "@/components/admin/parseApi";
import type {
  ImportPossibleDuplicate,
  RegattaImportReview,
} from "@/types/import";
import type { RegattaAdmin } from "@/types/regatta";
import type { ResultAdmin } from "@/types/result";
import type { SailorAdmin } from "@/types/sailor";
import {
  BOAT_CLASSES,
  DEFAULT_BOAT_CLASS,
  DEFAULT_GEOGRAPHY,
  classImportNote,
  geographySelectOptions,
  isSingleFleetClass,
} from "@/lib/countries";
import {
  canonicalBoatClass,
  requiresExplicitImportMetadata,
} from "@/lib/classRegistry";
import { useFeedback } from "@/components/ui/FeedbackProvider";
import { errorMessage } from "@/lib/errors";
import { MAX_IMPORT_ROWS } from "@/lib/importLimits";
import { parseCsv } from "@/lib/excel/parseTabularFile";
import { readNdjsonStream } from "@/lib/readNdjsonStream";
import { readResultsWorkbook, type ResultsSheet } from "@/lib/excel/readResultsWorkbook";
import { NEW_IMPORT_TARGET } from "@/lib/importTarget";
import {
  externalRegattaImportPolicy,
  normalizeOfficialResultsSourceName,
  normalizeOfficialResultsUrl,
} from "@/lib/externalRegattaImport";

type Props = {
  remotePdfUrl?: string;
  remotePdfSha256?: string | null;
  initialExtraction?: {
    rows: RegattaImportRow[];
    meta: Partial<RegattaImportMeta>;
    evidenceNotes?: string;
  };
  isSuperadmin: boolean;
  onSailorsUpdated?: (sailors: SailorAdmin[]) => void;
  onRegattaUpserted?: (regatta: RegattaAdmin) => void;
  onResultsUpdated?: (results: ResultAdmin[]) => void;
  /** Refetch all admin lists after a successful import. */
  onImportComplete?: () => void;
  onOpenResults?: (regattaId: string) => void;
  onOpenCheck?: (regattaId: string) => void;
  onSwitchToWingfoil?: () => void;
  /** When set, the server may write only this class. */
  targetSheetId?: string | null;
  targetEventSlug?: string | null;
  targetEvents?: Array<{
    slug: string;
    name: string;
    sheets: Array<{ id: string; label: string; date?: string }>;
  }>;
};

const MAX_IMPORT_FILE_BYTES = 15 * 1024 * 1024;

type RegattaImportMeta = {
  name: string;
  date: string;
  division: string;
  fleetSize: number;
  boatClass: string;
  geography: string;
  countsForRanking: boolean;
  /** Required for classes without an approved national-ranking policy. */
  sourceMetadataConfirmed: boolean;
  publicationStatus: "draft" | "in_review" | "published";
  /** Required when a class has no approved national-ranking policy. */
  lifecycleConfirmed: boolean;
  officialResultsUrl: string;
  officialResultsSourceName: string;
  raceCount: string | number;
};

function emptyImportMeta(): RegattaImportMeta {
  return {
    name: "",
    date: "",
    division: "Gold",
    fleetSize: 50,
    boatClass: DEFAULT_BOAT_CLASS,
    geography: DEFAULT_GEOGRAPHY,
    countsForRanking: true,
    sourceMetadataConfirmed: true,
    publicationStatus: "published",
    lifecycleConfirmed: true,
    officialResultsUrl: "",
    officialResultsSourceName: "",
    raceCount: "",
  };
}

function importDefaultsForClass(
  boatClass: string,
  fallbackDivision = "",
  geography = DEFAULT_GEOGRAPHY
): Pick<
  RegattaImportMeta,
  | "boatClass"
  | "division"
  | "countsForRanking"
  | "sourceMetadataConfirmed"
  | "publicationStatus"
  | "lifecycleConfirmed"
> {
  const canonical = canonicalBoatClass(boatClass) || DEFAULT_BOAT_CLASS;
  const requiresExplicit = requiresExplicitImportMetadata(canonical);
  const external = externalRegattaImportPolicy(geography).isExternal;
  return {
    boatClass: canonical,
    division: isSingleFleetClass(canonical)
      ? "Open"
      : requiresExplicit
        ? fallbackDivision
        : fallbackDivision || "Gold",
    countsForRanking: external ? false : !requiresExplicit,
    sourceMetadataConfirmed: external ? false : !requiresExplicit,
    publicationStatus: external || requiresExplicit ? "in_review" : "published",
    lifecycleConfirmed: external ? false : !requiresExplicit,
  };
}

type PendingRegattaReview = {
  review: RegattaImportReview;
  rows: RegattaImportRow[];
  meta: RegattaImportMeta;
};

type ImportTargetCandidate = {
  id: string;
  name: string;
  slug: string;
  date: string;
  division: string;
  boatClass: string;
};

type PendingImportTargetSelection = {
  candidates: ImportTargetCandidate[];
  rows: RegattaImportRow[];
  meta: RegattaImportMeta;
};

/**
 * Regatta Excel import tab (self-contained state + handlers).
 */
export function AdminRegattaImport({
  remotePdfUrl,
  remotePdfSha256,
  initialExtraction,
  isSuperadmin,
  onRegattaUpserted,
  onResultsUpdated,
  onImportComplete,
  onOpenResults,
  onOpenCheck,
  onSwitchToWingfoil,
  targetSheetId,
  targetEventSlug,
  targetEvents = [],
}: Props) {
  const { toast } = useFeedback();
  const fileBusy = useRef(false);
  const [pdfSourceReviewed, setPdfSourceReviewed] = useState(false);
  const [sheetOptions, setSheetOptions] = useState<ReturnType<typeof readResultsWorkbook>>([]);
  const [sourceFilename, setSourceFilename] = useState("");
  const [selectedSheet, setSelectedSheet] = useState("");
  const [dragActive, setDragActive] = useState(false);
  const [importStatus, setImportStatus] = useState<string | null>(null);
  const [lastImportedRegatta, setLastImportedRegatta] = useState<{
    id?: string;
    name: string;
    slug?: string;
    boatClass?: string;
  } | null>(null);
  /** 0–100; shown while reading / importing */
  const [importProgress, setImportProgress] = useState(0);
  const [importBusy, setImportBusy] = useState(false);
  const [importPossibleDuplicates, setImportPossibleDuplicates] = useState<
    ImportPossibleDuplicate[]
  >([]);
  const [nationalityFlags, setNationalityFlags] = useState<
    {
      sailorId: string;
      name: string;
      previous: string | null;
      imported: string | null;
      raw: string | null;
      action: string;
      detail: string;
    }[]
  >([]);
  const [pendingReview, setPendingReview] = useState<PendingRegattaReview | null>(null);
  const [pendingTargetSelection, setPendingTargetSelection] =
    useState<PendingImportTargetSelection | null>(null);
  const [fullImportRows, setFullImportRows] = useState<RegattaImportRow[]>(initialExtraction?.rows || []);
  const [pdfScreenshots, setPdfScreenshots] = useState<
    { pageNumber: number; dataUrl: string }[]
  >([]);
  const [importMeta, setImportMeta] =
    useState<RegattaImportMeta>(() => ({ ...emptyImportMeta(), ...initialExtraction?.meta }));
  const [selectedEventSlug, setSelectedEventSlug] = useState(
    targetEventSlug || ""
  );
  const [selectedTarget, setSelectedTarget] = useState(
    targetSheetId || ""
  );

  const selectedTargetEvent = targetEvents.find(
    (event) => event.slug === selectedEventSlug
  );
  const selectedClassDate =
    targetEvents
      .flatMap((event) => event.sheets)
      .find((sheet) => sheet.id === selectedTarget)?.date || "";
  const externalImport = externalRegattaImportPolicy(importMeta.geography).isExternal;
  const requiresReviewMetadata =
    externalImport || requiresExplicitImportMetadata(importMeta.boatClass);

  const selectResultsSheet = (candidate: ReturnType<typeof readResultsWorkbook>[number], filename: string) => {
    const fromFile = parseRegattaTitle(filename);
    const fromSheet = parseRegattaTitle(candidate.sheetName);
    const boatClass = canonicalBoatClass(
      fromSheet.boatClass || fromFile.boatClass || DEFAULT_BOAT_CLASS
    );
    const date = resolvedImportDate(fromFile.date, fromSheet.date, selectedClassDate);
    setSelectedSheet(candidate.sheetName);
    setFullImportRows(candidate.rows);
    setPendingReview(null);
    setPendingTargetSelection(null);
    setImportMeta({
      name: fromFile.name || fromSheet.name || candidate.sheetName,
      date,
      ...importDefaultsForClass(boatClass, fromSheet.division || fromFile.division || ""),
      fleetSize: candidate.rows.length,
      raceCount: candidate.raceCount || "",
      geography: DEFAULT_GEOGRAPHY,
      officialResultsUrl: "",
      officialResultsSourceName: filename,
    });
    setImportStatus(`Parsed ${candidate.rows.length} competitors from “${candidate.sheetName}”. Review the date, class, and scores before importing.`);
  };

  const handleDrag = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    if (e.type === "dragenter" || e.type === "dragover") {
      setDragActive(true);
    } else if (e.type === "dragleave") {
      setDragActive(false);
    }
  };

  const readRemotePdf = async () => {
    if (!remotePdfUrl || fileBusy.current) return;
    fileBusy.current = true;
    setImportBusy(true);
    try {
      const res = await fetch(`/api/admin/result-imports/document?url=${encodeURIComponent(remotePdfUrl)}`);
      if (!res.ok) { const data = await res.json(); throw new Error(data.error || "PDF download failed."); }
      const bytes = await res.arrayBuffer();
      if (remotePdfSha256) {
        const digest = await crypto.subtle.digest("SHA-256", bytes);
        const hash = Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
        if (hash !== remotePdfSha256) throw new Error("The official PDF changed since discovery. Check for results again and review the new revision.");
      }
      await handlePdf(new File([bytes], "official-results.pdf", { type: "application/pdf" }));
    } catch (error) { setImportStatus(error instanceof Error ? error.message : "PDF download failed."); }
    finally { fileBusy.current = false; setImportBusy(false); }
  };

  const handlePdf = async (file: File) => {
    setPdfSourceReviewed(false);
    setImportBusy(true);
    setImportProgress(10);
    setImportStatus(`Rendering and reading “${file.name}”…`);
    setImportPossibleDuplicates([]);
    setNationalityFlags([]);
    setPendingReview(null);
    setPendingTargetSelection(null);
    try {
      const { readRegattaPdf } = await import("@/lib/pdf/readRegattaPdf");
      setImportProgress(30);
      const parsed = await readRegattaPdf(file, (progress) => {
        if (progress.phase === "rendering") {
          setImportProgress(
            10 + Math.round(((progress.pageNumber - 1) / progress.pageCount) * 20)
          );
          return;
        }
        setImportStatus(
          `This PDF contains images rather than selectable text. Running OCR on page ${progress.pageNumber} of ${progress.pageCount}…`
        );
        const completedPages = progress.pageNumber - 1 + progress.progress;
        setImportProgress(30 + Math.round((completedPages / progress.pageCount) * 50));
      });
      if (!parsed.rows.length) {
        throw new Error(
          "No result rows were found. This PDF must use a Sailwave-style results table with Rank, Name, race, Total, and Nett columns."
        );
      }
      setImportProgress(85);
      const title = parseRegattaTitle(file.name);
      const datedTitle = {
        ...title,
        date: resolvedImportDate(title.date, null, selectedClassDate || initialExtraction?.meta.date) || null,
      };
      const unnamedNote = parsed.unnamedEntries
        ? ` ${parsed.unnamedEntries} published entr${parsed.unnamedEntries === 1 ? "y has" : "ies have"} no sailor name and will count toward fleet size but will not create a profile.`
        : "";
      const boatClass = canonicalBoatClass(title.boatClass || DEFAULT_BOAT_CLASS);
      const nextMeta = {
        ...emptyImportMeta(),
        name: title.name || title.stem,
        date: datedTitle.date || "",
        ...importDefaultsForClass(boatClass, title.division || ""),
        fleetSize: parsed.entries || parsed.rows.length,
        raceCount: parsed.raceCount || "",
        officialResultsSourceName: file.name,
        ...(remotePdfUrl ? initialExtraction?.meta : {}),
      };
      setFullImportRows(parsed.rows);
      setPdfScreenshots(parsed.screenshots);
      setImportMeta(nextMeta);
      if (!datedTitle.date) {
        setImportProgress(100);
        setImportStatus(
          `${parsed.usedOcr ? "OCR extracted" : "Extracted"} ${parsed.rows.length} named competitors and ${parsed.raceCount} races.${unnamedNote} Add the event date below, then select Import.`
        );
        toast.info(
          "Results were extracted, but the filename has no valid date. Add the event date before importing."
        );
        return;
      }
      const likelyDnsCount = parsed.rows.filter((row) => row.isDns).length;
      if (parsed.usedOcr) {
        setImportProgress(100);
        setImportStatus(
          `OCR extracted ${parsed.rows.length} named competitors and ${parsed.raceCount} races.${unnamedNote} Review names, sail numbers, race scores, and DNS suggestions below, then select Import.`
        );
        toast.info(
          "OCR extraction is ready for review. Confirm the names and scores before importing."
        );
        return;
      }
      if (likelyDnsCount > 0) {
        setImportProgress(100);
        setImportStatus(
          `${parsed.usedOcr ? "OCR extracted" : "Extracted"} ${parsed.rows.length} named competitors and ${parsed.raceCount} races.${unnamedNote} Review ${likelyDnsCount} likely DNS row${likelyDnsCount === 1 ? "" : "s"} and the ranking scores below, then select Import.`
        );
        toast.info(
          "Likely non-starters were detected. Confirm or edit their DNS status and ranking score before importing."
        );
        return;
      }
      setImportProgress(100);
      setImportStatus(
        `${parsed.usedOcr ? "OCR extracted" : "Extracted"} ${parsed.rows.length} named competitors and ${parsed.raceCount} races.${unnamedNote} Review the source, host country, and scores below before importing.`
      );
    } catch (error) {
      setImportProgress(0);
      setImportStatus(null);
      setFullImportRows([]);
      setPdfScreenshots([]);
      toast.error(errorMessage(error, "Failed to read PDF"));
    } finally {
      setImportBusy(false);
      window.setTimeout(() => setImportProgress(0), 800);
    }
  };

  const handleFile = (file: File) => {
    if (fileBusy.current || importBusy) return;
    setFullImportRows([]);
    setPendingReview(null);
    setPendingTargetSelection(null);
    setSheetOptions([]);
    setSelectedSheet("");
    setImportStatus(null);
    setImportMeta(emptyImportMeta());
    if (file.size > MAX_IMPORT_FILE_BYTES) {
      toast.error("File is too large. The upload limit is 15 MB.");
      return;
    }
    if (file.type === "application/pdf" || /\.pdf$/i.test(file.name)) {
      fileBusy.current = true;
      void handlePdf(file).finally(() => { fileBusy.current = false; });
      return;
    }
    const isImage =
      file.type.startsWith("image/") ||
      /\.(png|jpe?g|webp)$/i.test(file.name);
    if (isImage) {
      if (onSwitchToWingfoil) {
        toast.info(
          `Results scorecard image selected. Switching to the WingFoil Manager to analyze with OCR…`
        );
        onSwitchToWingfoil();
      } else {
        toast.info(
          `Results scorecard image selected. Use the "WingFoil" tab in the admin navigation to run OCR on scorecard screenshots.`
        );
      }
      return;
    }
    const isCsv = /\.csv$/i.test(file.name);
    const isXlsx = /\.xlsx$/i.test(file.name);
    if (!isCsv && !isXlsx) {
      toast.error(
        "Unsupported file type. Select a .pdf, .xlsx, or .csv file, or use the WingFoil tab for scorecard images."
      );
      return;
    }
    fileBusy.current = true;
    setImportBusy(true);
    setImportProgress(5);
    setImportStatus(`Reading “${file.name}”…`);
    setImportPossibleDuplicates([]);
    setNationalityFlags([]);
    setPendingReview(null);
    setPendingTargetSelection(null);
    setFullImportRows([]);
    setPdfScreenshots([]);
    const reader = new FileReader();
    reader.onprogress = (ev) => {
      if (ev.lengthComputable && ev.total > 0) {
        setImportProgress(Math.min(40, Math.round((ev.loaded / ev.total) * 40)));
      }
    };
    reader.onload = async (ev) => {
      try {
        setImportProgress(45);
        setImportStatus("Parsing spreadsheet…");
        const data = ev.target?.result;
        if (!(data instanceof ArrayBuffer)) {
          throw new Error("Failed to read spreadsheet data.");
        }

        let sheets: ResultsSheet[];
        if (isCsv) {
          sheets = [{ sheet: file.name.replace(/\.csv$/i, "") || "CSV", data: parseCsv(new TextDecoder().decode(data)) }];
        } else {
          const { readExcelInWorker } = await import(
            "@/lib/excel/readExcelInWorker"
          );
          sheets = await readExcelInWorker(data);
        }
        const candidates = readResultsWorkbook(sheets);
        setSheetOptions(candidates);
        setSourceFilename(file.name);
        if (candidates.length === 1) selectResultsSheet(candidates[0], file.name);
        else setImportStatus("Several results sheets found. Choose the fleet to import below.");
        setImportProgress(100);
      } catch (err) {
        setImportProgress(0);
        setImportStatus(null);
        toast.error(
          err instanceof Error ? err.message : "Failed to parse spreadsheet"
        );
      } finally {
        fileBusy.current = false;
        setImportBusy(false);
        setTimeout(() => setImportProgress(0), 800);
      }
    };
    reader.onerror = () => {
      fileBusy.current = false;
      setImportBusy(false);
      setImportProgress(0);
      setImportStatus(null);
      toast.error("Failed to read file");
    };
    reader.readAsArrayBuffer(file);
  };

  const handleDrop = (e: React.DragEvent) => {
    e.preventDefault();
    e.stopPropagation();
    setDragActive(false);
    if (e.dataTransfer.files?.[0]) handleFile(e.dataTransfer.files[0]);
  };

  const handleFileChange = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    // Allow selecting the same workbook again after correcting an error.
    e.target.value = "";
    if (file) handleFile(file);
  };

  const updateImportRow = (
    index: number,
    patch: Partial<Pick<RegattaImportRow, "name" | "rank" | "isDns">>
  ) => {
    setFullImportRows((rows) =>
      rows.map((row, rowIndex) =>
        rowIndex === index ? { ...row, ...patch } : row
      )
    );
    setPendingReview(null);
    setImportStatus(
      "Result edits are ready. Select Import to validate and save them."
    );
  };

  const refreshListsAfterImport = async (regatta?: RegattaAdmin | null) => {
    if (regatta) onRegattaUpserted?.(regatta);
    try {
      // Prefer the imported event only — avoids pulling every result row or full sailor list.
      if (regatta?.id) {
        const resultsUrl = `/api/admin/results?regattaId=${encodeURIComponent(regatta.id)}`;
        const rRes = await fetch(resultsUrl, { credentials: "include" });
        if (rRes.ok) {
          const rData = await rRes.json();
          if (rData.results) onResultsUpdated?.(rData.results);
        }
      }
    } catch {
      /* optional */
    }
    onImportComplete?.();
  };

  /**
   * When the import POST times out / drops, the browser reports "Failed to fetch"
   * even though rows may already be committed. Check whether the regatta landed.
   */
  const recoverAfterNetworkError = async (
    meta = importMeta
  ): Promise<{
    ok: boolean;
    message: string;
    regatta?: RegattaAdmin;
  }> => {
    try {
      const res = await fetch("/api/admin/regattas?all=1", {
        credentials: "include",
      });
      if (!res.ok) return { ok: false, message: "" };
      const data = await res.json();
      const list: RegattaAdmin[] = data.regattas || [];
      const name = meta.name.trim().toLowerCase();
      const date = meta.date.slice(0, 10);
      const reg = list.find((r) => {
        const rn = String(r.name || "")
          .trim()
          .toLowerCase();
        const rd = String(r.date || "").slice(0, 10);
        return rn === name && rd === date;
      });
      if (!reg) return { ok: false, message: "" };

      let resultCount = 0;
      try {
        const rRes = await fetch(
          `/api/admin/results?regattaId=${encodeURIComponent(reg.id)}`,
          { credentials: "include" }
        );
        if (rRes.ok) {
          const rData = await rRes.json();
          const results: ResultAdmin[] = rData.results || [];
          resultCount = results.length;
          if (rData.results) onResultsUpdated?.(rData.results);
        }
      } catch {
        /* ignore count */
      }

      await refreshListsAfterImport(reg);
      return {
        ok: true,
        regatta: reg,
        message: `The connection dropped. “${reg.name}” currently has ${resultCount} stored result row(s), but they may be from an earlier import. Re-import the complete file and review the comparison to verify the saved state.`,
      };
    } catch {
      return { ok: false, message: "" };
    }
  };

  async function handleImportToDb(
    rowsOverride?: RegattaImportRow[],
    metaOverride?: RegattaImportMeta,
    confirmedRegattaId?: string
  ) {
    const rowsToImport = rowsOverride || fullImportRows;
    const meta = metaOverride || importMeta;
    if (remotePdfUrl && !pdfSourceReviewed) {
      toast.error("Visually verify every relevant PDF page, event identity, fleet, final revision, score, and discard before importing.");
      return;
    }
    if (initialExtraction) {
      const issues = resultRowIssues(rowsToImport, Number(meta.raceCount));
      if (issues.length) { toast.error(`Source validation failed: ${issues[0]}`); return; }
    }
    if (!isSuperadmin) {
      toast.error("Error: 403 Forbidden. Only Superadmins can import.");
      return;
    }
    if (!selectedEventSlug || !selectedTarget) {
      toast.error("Choose the main regatta event and class this file will update.");
      return;
    }
    if (!rowsToImport.length || !meta.name || !meta.date) {
      toast.error("Parse a file and set regatta name + date first.");
      return;
    }
    const externalPolicy = externalRegattaImportPolicy(meta.geography);
    const requiresReview =
      externalPolicy.isExternal || requiresExplicitImportMetadata(meta.boatClass);
    if (requiresReview) {
      if (requiresExplicitImportMetadata(meta.boatClass) && !meta.division.trim()) {
        toast.error("Enter the official iQFOiL/board fleet or division before importing.");
        return;
      }
      if (meta.raceCount === "" || meta.raceCount == null) {
        toast.error("Enter the official race count before importing this class.");
        return;
      }
      if (externalPolicy.forcesNonRanking && meta.countsForRanking) {
        toast.error("Non-Singapore results are always non-ranking for Singapore leaderboards.");
        return;
      }
      if (externalPolicy.requiresOfficialResultsSource && !normalizeOfficialResultsUrl(meta.officialResultsUrl)) {
        toast.error("Add a valid official results URL before importing a non-Singapore result.");
        return;
      }
      if (externalPolicy.requiresOfficialResultsSource && !normalizeOfficialResultsSourceName(meta.officialResultsSourceName)) {
        toast.error("Add the official result filename or source label before importing a non-Singapore result.");
        return;
      }
      if (!meta.sourceMetadataConfirmed || !meta.lifecycleConfirmed) {
        toast.error(
          "Confirm the official source, class metadata, non-ranking status, and publication lifecycle before importing."
        );
        return;
      }
      if (externalPolicy.isExternal && meta.publicationStatus === "published") {
        toast.error("Non-Singapore results must start as draft or in review.");
        return;
      }
    }
    if (rowsToImport.length > MAX_IMPORT_ROWS) {
      toast.error(
        `Too many rows (${rowsToImport.length}). The maximum is ${MAX_IMPORT_ROWS}; do not split an existing event into replacement uploads.`
      );
      return;
    }
    setImportBusy(true);
    setImportProgress(8);
    setImportStatus(
      `Importing ${rowsToImport.length} rows to database…`
    );
    setImportPossibleDuplicates([]);
    if (!confirmedRegattaId) {
      setPendingReview(null);
      setPendingTargetSelection(null);
    }
    try {
      setImportProgress(10);
      const res = await fetch("/api/admin/import", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/x-ndjson, application/json",
        },
        credentials: "include",
        body: JSON.stringify({
          regattaName: meta.name,
          eventDate: meta.date,
          division: meta.division,
          totalFleetSize: meta.fleetSize || rowsToImport.length,
          boatClass: meta.boatClass,
          geography: meta.geography,
          countsForRanking: meta.countsForRanking,
          sourceMetadataConfirmed: meta.sourceMetadataConfirmed,
          publicationStatus: meta.publicationStatus,
          lifecycleConfirmed: meta.lifecycleConfirmed,
          officialResultsUrl: meta.officialResultsUrl,
          officialResultsSourceName: meta.officialResultsSourceName,
          sourceEvidenceNotes: initialExtraction?.evidenceNotes,
          sourceWorkflow: Boolean(initialExtraction),
          raceCount:
            meta.raceCount === "" || meta.raceCount == null
              ? null
              : Number(meta.raceCount),
          rows: rowsToImport,
          createMissing: true,
          confirmedRegattaId:
            confirmedRegattaId ||
            (selectedTarget === NEW_IMPORT_TARGET ? null : selectedTarget),
          sheetId:
            selectedTarget === NEW_IMPORT_TARGET ? null : selectedTarget,
          eventSlug: selectedEventSlug,
          createInEvent: selectedTarget === NEW_IMPORT_TARGET,
          confirmedReviewToken:
            confirmedRegattaId && pendingReview?.review.regattaId === confirmedRegattaId
              ? pendingReview.review.reviewToken
              : null,
        }),
      });

      let data: AdminApiJson;
      const contentType = res.headers.get("content-type") || "";

      if (contentType.includes("application/x-ndjson") && res.body) {
        let finalData: AdminApiJson | null = null;

        await readNdjsonStream(res.body, (message) => {
          const msg = message as {
            type?: string;
            progress?: number;
            message?: string;
            error?: string;
          } & AdminApiJson;
          if (msg.type === "progress") {
            if (typeof msg.progress === "number") setImportProgress(msg.progress);
            if (typeof msg.message === "string") setImportStatus(msg.message);
          } else if (msg.type === "result") {
            finalData = msg;
          } else if (msg.type === "error") {
            throw new Error(msg.error || "Import failed");
          }
        });
        if (!finalData) {
          throw new Error("No response payload received from server.");
        }
        data = finalData;
      } else {
        setImportProgress(78);
        setImportStatus("Processing server response…");
        data = await parseApi(res);
      }
      if (
        data.requiresTargetSelection === true &&
        Array.isArray(data.candidates)
      ) {
        setPendingTargetSelection({
          candidates: data.candidates as ImportTargetCandidate[],
          rows: rowsToImport.map((row) => ({
            ...row,
            races: row.races.map((race) => ({ ...race })),
          })),
          meta: { ...meta },
        });
        setImportProgress(100);
        setImportStatus(
          "A same-day event matches this import. Select one to update or create a separate event."
        );
        return;
      }
      if (!res.ok) throw new Error(apiErr(data, "Import failed"));

      if (data.requiresConfirmation === true && data.review && typeof data.review === "object") {
        const review = data.review as RegattaImportReview;
        setPendingReview({
          review,
          rows: rowsToImport.map((row) => ({
            ...row,
            races: row.races.map((race) => ({ ...race })),
          })),
          meta: { ...meta },
        });
        setPendingTargetSelection(null);
        setImportProgress(100);
        setImportStatus(
          `Review required before updating “${review.regattaName}”. No database changes have been made.`
        );
        return;
      }

      setImportProgress(88);
      setImportStatus("Refreshing sailors & results…");
      const importedRegatta =
        data.regatta && typeof data.regatta === "object"
          ? (data.regatta as RegattaAdmin)
          : null;
      await refreshListsAfterImport(importedRegatta);
      const openedSheet =
        typeof data.sheetId === "string" && data.sheetId
          ? data.sheetId
          : importedRegatta?.id;
      if (openedSheet) onOpenResults?.(openedSheet);
      setImportProgress(100);

      {
        const hint = apiStr(data, "hint");
        const samples = Array.isArray(data.errorSamples)
          ? data.errorSamples.slice(0, 3)
          : [];
        const extra = [hint, ...samples]
          .filter(Boolean)
          .map(String)
          .join("\n");
        const message = apiStr(data, "message");
        if (extra) {
          toast.info(
            `${message || "Import finished with issues"}\n\n${extra}`
          );
        } else {
          toast.success(message || "Import complete");
        }
      }
      const unmatchedCount = Array.isArray(data.unmatched)
        ? data.unmatched.length
        : 0;
      const dupes = Array.isArray(data.possibleDuplicates)
        ? (data.possibleDuplicates as ImportPossibleDuplicate[])
        : [];
      setImportPossibleDuplicates(dupes);
      const natFlags = Array.isArray(data.nationalityFlags)
        ? (data.nationalityFlags as Array<{
            sailorId: string;
            name: string;
            previous: string | null;
            imported: string | null;
            raw: string | null;
            action: string;
            detail: string;
          }>)
        : [];
      const message = apiStr(data, "message") || "Import complete";
      const reg = data.regatta as
        | { id?: string; name?: string; slug?: string; boatClass?: string }
        | undefined;
      setLastImportedRegatta({
        id: reg?.id,
        name: reg?.name || meta.name || "Imported Regatta",
        slug: reg?.slug,
        boatClass: reg?.boatClass || meta.boatClass,
      });
      setImportStatus(
        message +
          (unmatchedCount
            ? ` · ${unmatchedCount} unmatched name(s) skipped — add/fix sailor names and re-import.`
            : "") +
          (natFlags.length
            ? ` · ${natFlags.length} nationality flag(s) — review below.`
            : "")
      );
      setPendingReview(null);
      setPendingTargetSelection(null);
    } catch (e: unknown) {
      const msg = errorMessage(e, "Import failed");
      const isNetworkDrop =
        /failed to fetch|networkerror|load failed|network request failed|aborted|timeout/i.test(
          msg
        );

      if (isNetworkDrop) {
        setImportProgress(85);
        setImportStatus("Connection dropped — checking if import saved…");
        const recovered = await recoverAfterNetworkError(meta);
        if (recovered.ok) {
          setImportProgress(100);
          setImportStatus(recovered.message);
          toast.info(recovered.message);
          return;
        }
        setImportProgress(0);
        setImportStatus(null);
        setImportPossibleDuplicates([]);
        setNationalityFlags([]);
        toast.error(
          "Failed to fetch — the server may have timed out after saving. " +
            "Check Database → Regattas / Results, then re-import the complete file and review the comparison."
        );
        return;
      }

      setImportProgress(0);
      setImportStatus(null);
      setImportPossibleDuplicates([]);
      setNationalityFlags([]);
      toast.error(msg);
    } finally {
      setImportBusy(false);
      setTimeout(() => setImportProgress(0), 1200);
    }
  }

  return (
    <div className="w-full min-w-0 space-y-4 sm:space-y-6 overflow-x-clip">
      {remotePdfUrl && <button type="button" disabled={importBusy} onClick={readRemotePdf} className="min-h-11 rounded bg-orange-600 px-4 py-2 font-semibold text-white disabled:opacity-40">Read official PDF and show pages for review</button>}
      <div className="glass-panel rounded-2xl sm:rounded-3xl p-4 sm:p-6 lg:p-8 border border-white/5 w-full">
        <div className="mb-5 grid grid-cols-1 gap-3 rounded-2xl border border-white/10 bg-white/[0.03] p-4 sm:grid-cols-2">
          <label className="text-xs font-bold text-slate-300">
            Main Regatta Event
            <select
              value={selectedEventSlug}
              disabled={importBusy}
              onChange={(event) => {
                setSelectedEventSlug(event.target.value);
                setSelectedTarget("");
              }}
              className="mt-1 w-full rounded-lg border border-white/10 bg-slate-900 px-3 py-2 text-sm text-white disabled:opacity-60"
            >
              <option value="">Choose a main regatta event…</option>
              {targetEvents.map((event) => (
                <option key={event.slug} value={event.slug}>
                  {event.name}
                </option>
              ))}
            </select>
          </label>
          <label className="text-xs font-bold text-slate-300">
            Class sheet
            <select
              value={selectedTarget}
              disabled={importBusy || !selectedEventSlug}
              onChange={(event) => setSelectedTarget(event.target.value)}
              className="mt-1 w-full rounded-lg border border-white/10 bg-slate-900 px-3 py-2 text-sm text-white disabled:opacity-60"
            >
              <option value="">Choose a class…</option>
              {selectedTargetEvent?.sheets.map((sheet) => (
                <option key={sheet.id} value={sheet.id}>
                  {sheet.label}
                </option>
              ))}
              <option value={NEW_IMPORT_TARGET}>Create a new class sheet</option>
            </select>
          </label>
          <p className="text-[13px] text-slate-500 sm:col-span-2">
            The server writes only to this target. A new class is linked to the
            selected main regatta event.
          </p>
        </div>
        <div
          onDragEnter={handleDrag}
          onDragOver={handleDrag}
          onDragLeave={handleDrag}
          onDrop={handleDrop}
          className={`w-full border-2 border-dashed rounded-2xl p-8 flex flex-col items-center justify-center cursor-pointer transition-all text-center ${
            dragActive
              ? "border-orange-500 bg-orange-500/5"
              : "border-white/10 hover:border-white/20"
          }`}
        >
          <Upload className="h-10 w-10 text-orange-500 mb-4" />
          <p className="text-sm font-bold text-white mb-2">
            Drop a regatta results PDF, Excel, or CSV file here
          </p>
          <div className="mb-4 max-w-3xl space-y-2 text-[13px] leading-relaxed text-slate-500">
            <p>
              Supports .pdf, .xlsx, and .csv. SailorPath reads PDFs and
              imports them directly when the filename contains the event date.
              Existing regattas always pause for discrepancy review before any
              result is replaced.
            </p>
            <p>
              Tied ranks are allowed. Repeated bottom ranks are flagged as
              likely DNS so you can confirm the status and edit the ranking
              score before import. Required: sailor name, plus rank or nett when
              available. Optional: race scores, total score, club, school,
              nationality, sail number, and birth year / DOB.
            </p>
            <p>
              Profile details follow the most recent regatta date. Sail numbers
              remain class-specific, and Optimist rankings exclude other boat
              classes. Unmatched sailors are added as{" "}
              <strong className="text-slate-300">guests</strong> and stay off the
              SG series until admitted in Database.
            </p>
          </div>
          <label className="rounded-full border border-[var(--sp-harbour-teal)] bg-[var(--sp-warm-white)] px-4 py-2 text-[15px] font-semibold text-[var(--sp-harbour-teal)] hover:bg-[var(--sp-aqua-mist)] transition-all cursor-pointer">
            Select File
            <input
              type="file"
              onChange={handleFileChange}
              className="hidden"
              accept=".pdf,.xlsx,.csv,.png,.jpg,.jpeg,.webp,application/pdf,application/vnd.openxmlformats-officedocument.spreadsheetml.sheet,text/csv,image/*"
            />
          </label>
        </div>

        {(importBusy || importProgress > 0 || importStatus) && (
          <div className="mt-6 max-w-xl mx-auto space-y-2">
            {(importBusy || importProgress > 0) && (
              <div className="space-y-1.5">
                <div className="flex items-center justify-between text-[12px] font-bold uppercase tracking-wide text-slate-500">
                  <span>{importBusy ? "In progress" : "Done"}</span>
                  <span className="tabular-nums text-orange-400">
                    {Math.round(importProgress)}%
                  </span>
                </div>
                <div className="h-2.5 w-full rounded-full bg-slate-900 border border-white/10 overflow-hidden">
                  <div
                    className={`h-full rounded-full transition-all duration-300 ease-out ${
                      importBusy
                        ? "bg-gradient-to-r from-orange-600 to-orange-400"
                        : "bg-emerald-500"
                    }`}
                    style={{ width: `${Math.min(100, Math.max(0, importProgress))}%` }}
                  />
                </div>
              </div>
            )}
            {importStatus && (
              <div
                className={`flex items-start gap-2 text-xs font-bold justify-center text-center ${
                  importBusy ? "text-orange-300" : "text-emerald-400"
                }`}
              >
                <CheckCircle
                  className={`h-4 w-4 shrink-0 mt-0.5 ${
                    importBusy ? "text-orange-400 animate-pulse" : "text-emerald-500"
                  }`}
                />
                <span>{importStatus}</span>
              </div>
            )}

            {!importBusy && lastImportedRegatta && (
              <div className="pt-3 flex flex-wrap items-center justify-center gap-2">
                {onOpenCheck && lastImportedRegatta.id && (
                  <button
                    type="button"
                    onClick={() => onOpenCheck(lastImportedRegatta.id!)}
                    className="inline-flex items-center gap-1.5 rounded-full bg-[var(--sp-harbour-teal)] hover:bg-[var(--sp-harbour-shadow)] px-4 py-2 text-[15px] font-semibold text-white shadow-sm transition-all"
                  >
                    <CheckCircle className="h-3.5 w-3.5" />
                    Review readiness &amp; publish
                  </button>
                )}
                {onOpenResults && lastImportedRegatta.id && (
                  <button
                    type="button"
                    onClick={() => onOpenResults(lastImportedRegatta.id!)}
                    className="inline-flex items-center gap-1.5 rounded-full bg-orange-600 hover:bg-orange-500 px-4 py-2 text-[15px] font-semibold text-white shadow-lg shadow-orange-950/40 transition-all"
                  >
                    <Trophy className="h-3.5 w-3.5" />
                    Review &amp; Edit Results
                  </button>
                )}
                {lastImportedRegatta.slug && (
                  <Link
                    href={
                      (lastImportedRegatta.boatClass || "").toLowerCase().includes("ilca")
                        ? `/sg/ilca4/regattas/${lastImportedRegatta.slug}`
                        : `/sg/optimist/regattas/${lastImportedRegatta.slug}`
                    }
                    target="_blank"
                    className="inline-flex items-center gap-1.5 rounded-full border border-[var(--sp-cool-mist)] bg-white/5 hover:bg-white/10 px-3.5 py-2 text-[13px] font-semibold text-slate-300 transition-all"
                  >
                    <ExternalLink className="h-3.5 w-3.5 text-orange-400" />
                    View Public Standings
                  </Link>
                )}
                <button
                  type="button"
                  onClick={() => {
                    setImportStatus(null);
                    setLastImportedRegatta(null);
                  }}
                  className="rounded-full border border-[var(--sp-cool-mist)] px-3 py-2 text-[13px] font-semibold text-slate-400 hover:text-white"
                >
                  Import another
                </button>
              </div>
            )}
          </div>
        )}

        {sheetOptions.length > 1 && (
          <label className="mt-4 block text-sm text-slate-300">
            Results worksheet
            <select value={selectedSheet} disabled={importBusy} className="ml-3 rounded bg-slate-900 p-2" onChange={(event) => {
              const candidate = sheetOptions.find((sheet) => sheet.sheetName === event.target.value);
              if (candidate) selectResultsSheet(candidate, sourceFilename);
            }}>
              <option value="" disabled>Choose a worksheet</option>
              {sheetOptions.map((sheet) => <option key={sheet.sheetName} value={sheet.sheetName}>{sheet.sheetName} ({sheet.rows.length} competitors)</option>)}
            </select>
          </label>
        )}

        {pendingTargetSelection && (
          <div className="mt-5 rounded-2xl border border-amber-400/35 bg-amber-500/8 p-4 space-y-4">
            <div className="flex items-start gap-2">
              <AlertTriangle className="h-5 w-5 shrink-0 text-amber-300 mt-0.5" />
              <div className="min-w-0">
                <p className="text-sm font-bold text-amber-900">
                  Select the event to update
                </p>
                <p className="text-[13px] text-amber-900/80 mt-1">
                  Existing regattas share this date, class, and division. Select one to update, or create a separate event.
                </p>
              </div>
            </div>
            <div className="grid gap-2 sm:grid-cols-2">
              <button type="button" disabled={importBusy} className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-3 text-left text-white disabled:opacity-50" onClick={() => {
                const pending = pendingTargetSelection;
                void handleImportToDb(pending.rows, pending.meta, NEW_IMPORT_TARGET);
              }}>Create a separate event</button>
              {pendingTargetSelection.candidates.map((candidate) => (
                <button
                  key={candidate.id}
                  type="button"
                  disabled={importBusy}
                  onClick={() => {
                    const pending = pendingTargetSelection;
                    void handleImportToDb(
                      pending.rows,
                      pending.meta,
                      candidate.id
                    );
                  }}
                  className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] p-3 text-left hover:border-amber-400/60 disabled:opacity-50"
                >
                  <span className="block text-xs font-bold text-white">{candidate.name}</span>
                  <span className="mt-1 block text-[13px] text-slate-400">
                    {candidate.date} · {candidate.boatClass} · {candidate.division}
                  </span>
                </button>
              ))}
            </div>
            <button
              type="button"
              disabled={importBusy}
              onClick={() => setPendingTargetSelection(null)}
              className="rounded-full border border-[var(--sp-cool-mist)] px-4 py-2 text-[13px] font-semibold text-slate-300 hover:border-[var(--sp-harbour-teal)] hover:text-white disabled:opacity-50"
            >
              Cancel selection
            </button>
          </div>
        )}

        {pendingReview && (
          <div className="mt-5 rounded-2xl border border-amber-400/35 bg-amber-500/8 p-4 space-y-4">
            <div className="flex items-start gap-2">
              <AlertTriangle className="h-5 w-5 shrink-0 text-amber-300 mt-0.5" />
              <div className="min-w-0">
                <p className="text-sm font-bold text-amber-900">
                  Review discrepancies before replacing current results
                </p>
                <p className="text-[13px] text-amber-900/80 mt-1">
                  The upload matched “{pendingReview.review.regattaName}”. No database
                  changes have been made. Confirming makes this document authoritative:
                  changed values are updated and competitors or races missing from the
                  upload are removed from this regatta.
                </p>
              </div>
            </div>

            <div className="grid grid-cols-2 sm:grid-cols-4 lg:grid-cols-7 gap-2">
              {[
                ["Sailors added", pendingReview.review.summary.addedSailors],
                ["Sailors removed", pendingReview.review.summary.removedSailors],
                ["Results changed", pendingReview.review.summary.changedResults],
                ["Races added", pendingReview.review.summary.addedRaces],
                ["Races removed", pendingReview.review.summary.removedRaces],
                ["Races changed", pendingReview.review.summary.changedRaces],
                ["Event fields", pendingReview.review.summary.metadataChanges],
              ].map(([label, count]) => (
                <div key={String(label)} className="rounded-lg border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] px-2.5 py-2">
                  <p className="text-lg font-black tabular-nums text-white">{count}</p>
                  <p className="text-[12px] uppercase tracking-wide text-slate-500">{label}</p>
                </div>
              ))}
            </div>

            <div className="max-h-72 overflow-auto rounded-xl border border-white/10">
              <table className="min-w-[680px] w-full text-left text-[13px]">
                <thead className="sticky top-0 bg-slate-950 text-slate-500 uppercase tracking-wide text-[12px]">
                  <tr>
                    <th className="px-3 py-2">Type</th>
                    <th className="px-3 py-2">Sailor</th>
                    <th className="px-3 py-2">Field</th>
                    <th className="px-3 py-2">Current</th>
                    <th className="px-3 py-2">Uploaded</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] text-slate-200">
                  {pendingReview.review.discrepancies.map((item, index) => (
                    <tr key={`${item.kind}-${item.sailorName || "event"}-${item.field}-${index}`}>
                      <td className="px-3 py-2 whitespace-nowrap text-amber-300">{item.kind.replaceAll("-", " ")}</td>
                      <td className="px-3 py-2 font-semibold text-white">{item.sailorName || "Regatta"}</td>
                      <td className="px-3 py-2">{item.field}</td>
                      <td className="px-3 py-2 font-mono text-rose-700">{item.before ?? "—"}</td>
                      <td className="px-3 py-2 font-mono text-emerald-700">{item.after ?? "—"}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            {pendingReview.review.truncated && (
              <p className="text-[13px] text-amber-900/80">
                Showing the first 500 differences. The totals above include all detected differences.
              </p>
            )}

            <div className="flex flex-wrap justify-end gap-2">
              <button
                type="button"
                disabled={importBusy}
                onClick={() => {
                  setPendingReview(null);
                  setImportStatus("Update cancelled. Current regatta results were not changed.");
                }}
                className="rounded-full border border-[var(--sp-cool-mist)] px-4 py-2 text-[13px] font-semibold text-slate-300 hover:bg-white/5 disabled:opacity-50"
              >
                Cancel update
              </button>
              <button
                type="button"
                disabled={importBusy}
                onClick={() => {
                  const pending = pendingReview;
                  void handleImportToDb(pending.rows, pending.meta, pending.review.regattaId);
                }}
                className="rounded-full bg-amber-500 px-4 py-2 text-[15px] font-semibold text-white hover:bg-amber-400 disabled:opacity-50"
              >
                Confirm and replace results
              </button>
            </div>
          </div>
        )}

        {nationalityFlags.length > 0 && (
          <div className="mt-4 rounded-2xl border border-sky-500/30 bg-sky-500/5 p-4 space-y-3">
            <div className="flex items-start gap-2">
              <AlertTriangle className="h-4 w-4 text-sky-400 shrink-0 mt-0.5" />
              <div>
                <p className="text-[13px] font-bold text-sky-700">
                  Nationality flags ({nationalityFlags.length})
                </p>
                <p className="text-[13px] text-slate-400 mt-0.5">
                  Latest regatta updates nationality when present on the sheet.
                  Review mismatches or unrecognized values and correct in
                  Database → Sailors if needed.
                </p>
              </div>
            </div>
            <ul className="space-y-2 max-h-64 overflow-y-auto">
              {nationalityFlags.slice(0, 50).map((f, i) => (
                <li
                  key={`${f.sailorId}-${f.action}-${i}`}
                  className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] px-3 py-2 text-[13px]"
                >
                  <div className="flex flex-wrap items-center gap-2">
                    <span
                      className={`rounded-full px-1.5 py-0.5 text-[12px] font-black uppercase ${
                        f.action === "updated"
                          ? "bg-emerald-500/15 text-emerald-300 border border-emerald-500/30"
                          : f.action === "unrecognized"
                            ? "bg-rose-500/15 text-rose-300 border border-rose-500/30"
                            : "bg-amber-500/15 text-amber-900 border border-amber-500/30"
                      }`}
                    >
                      {f.action}
                    </span>
                    <span className="font-semibold text-white">{f.name}</span>
                  </div>
                  <p className="text-slate-400 mt-1">{f.detail}</p>
                  {(f.previous || f.imported || f.raw) && (
                    <p className="text-slate-500 mt-0.5 font-mono text-[13px]">
                      was {f.previous || "—"} · sheet {f.imported || f.raw || "—"}
                    </p>
                  )}
                </li>
              ))}
            </ul>
          </div>
        )}

        {importPossibleDuplicates.length > 0 && (
          <div className="mt-4 rounded-2xl border border-amber-500/30 bg-amber-500/5 p-4 space-y-3">
            <div className="flex items-start gap-2">
              <AlertTriangle className="h-4 w-4 text-amber-400 shrink-0 mt-0.5" />
              <div>
                <p className="text-[13px] font-bold text-amber-900">
                  Possible duplicate names ({importPossibleDuplicates.length})
                </p>
                <p className="text-[13px] text-slate-400 mt-0.5">
                  Names ≥60% similar within this file or vs existing sailors.
                  Import still completed — review and merge in Database → Sailors
                  if they are the same person.
                </p>
              </div>
            </div>
            <ul className="space-y-2 max-h-64 overflow-y-auto">
              {importPossibleDuplicates.slice(0, 40).map((d, i) => (
                <li
                  key={`${d.importName}-${d.otherName}-${i}`}
                  className="rounded-xl border border-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] px-3 py-2 text-[13px]"
                >
                  <div className="flex flex-wrap items-center gap-2">
                    <span
                      className={`rounded-full px-1.5 py-0.5 text-[12px] font-black uppercase ${
                        d.band === "high"
                          ? "bg-rose-500/15 text-rose-300 border border-rose-500/30"
                          : "bg-amber-500/15 text-amber-900 border border-amber-500/30"
                      }`}
                    >
                      {Math.round(d.similarity * 100)}% · {d.band}
                    </span>
                    <span className="rounded-full bg-white/5 px-1.5 py-0.5 text-[12px] font-bold text-slate-400 uppercase">
                      {d.kind === "within-file" ? "In file" : "vs DB"}
                    </span>
                  </div>
                  <p className="text-slate-200 mt-1 font-semibold">
                    {d.importName}
                    <span className="text-slate-500 font-normal"> ↔ </span>
                    {d.otherName}
                  </p>
                  <p className="text-slate-500 mt-0.5">{d.note}</p>
                </li>
              ))}
            </ul>
            {importPossibleDuplicates.length > 40 && (
              <p className="text-[13px] text-slate-500">
                Showing first 40 of {importPossibleDuplicates.length}.
              </p>
            )}
          </div>
        )}

        {fullImportRows.length > 0 && (
          <div className="mt-6 w-full space-y-5 text-left">
            {pdfScreenshots.length > 0 && (
              <div className="space-y-3">
                <div>
                  <p className="text-[13px] font-bold text-white">PDF page review</p>
                  <p className="text-[13px] text-slate-500">
                    Source pages remain on this screen so you can verify the
                    extracted results and any proposed update.
                  </p>
                </div>
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-3">
                  {pdfScreenshots.map((page) => (
                    <figure key={page.pageNumber} className="overflow-hidden rounded-xl border border-white/10 bg-white">
                      {/* The image is generated locally from the admin-selected PDF. */}
                      {/* eslint-disable-next-line @next/next/no-img-element */}
                      <img src={page.dataUrl} alt={`PDF page ${page.pageNumber}`} className="h-auto w-full" />
                      <figcaption className="bg-slate-950 px-3 py-1.5 text-[13px] text-slate-400">
                        Page {page.pageNumber}
                      </figcaption>
                    </figure>
                  ))}
                </div>
              </div>
            )}
            {remotePdfUrl && <label className="flex items-start gap-2 text-sm"><input type="checkbox" checked={pdfSourceReviewed} onChange={(e) => setPdfSourceReviewed(e.target.checked)} /> I visually compared the rendered PDF pages with every extracted row, sail number, race score, scoring code, discard, gross and net total, and confirmed the event dates, fleet size and final revision.</label>}

            <div>
              <p className="mb-2 text-[13px] text-slate-500">
                Review extracted ranks below. DNS suggestions are highlighted;
                the ranking score remains editable and does not have to equal
                fleet size + 1.
              </p>
            </div>
            <div className="max-h-[32rem] overflow-auto rounded-xl border border-white/10">
              <table className="min-w-full text-[13px]">
                <thead className="sticky top-0 z-10 bg-slate-950 text-slate-400">
                  <tr>
                    <th className="px-3 py-2 text-left">Rank / ranking score</th>
                    <th className="px-3 py-2 text-center">DNS</th>
                    <th className="px-3 py-2 text-left">Sail</th>
                    <th className="px-3 py-2 text-left">Name</th>
                    {Array.from(
                      { length: Number(importMeta.raceCount) || 0 },
                      (_, index) => (
                        <th key={index} className="px-3 py-2 text-right">R{index + 1}</th>
                      )
                    )}
                    <th className="px-3 py-2 text-right">Nett</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-[var(--sp-cool-veil)] bg-[var(--sp-warm-white)] text-slate-200">
                  {fullImportRows.map((row, index) => (
                    <tr
                      key={`${row.name}-${row.sailNumber || "no-sail"}-${index}`}
                      className={row.isDns ? "bg-amber-500/[0.07]" : undefined}
                    >
                      <td className="px-3 py-2">
                        <input
                          type="number"
                          min={1}
                          value={row.rank ?? ""}
                          disabled={importBusy}
                          onChange={(event) => {
                            const value = event.target.value;
                            updateImportRow(index, {
                              rank: value === "" ? null : Number(value),
                            });
                          }}
                          aria-label={`Ranking score for ${row.name}`}
                          className="w-20 rounded-md border border-white/10 bg-slate-950 px-2 py-1 font-mono text-white disabled:opacity-50"
                        />
                      </td>
                      <td className="px-3 py-2 text-center">
                        <input
                          type="checkbox"
                          checked={row.isDns}
                          disabled={importBusy}
                          onChange={(event) => {
                            const isDns = event.target.checked;
                            updateImportRow(index, {
                              isDns,
                              ...(isDns && row.rank == null
                                ? {
                                    // Group 1: started + 1 among other non-DNS rows on this sheet
                                    rank:
                                      fullImportRows.filter(
                                        (r, i) =>
                                          i !== index && !r.isDns
                                      ).length + 1,
                                  }
                                : {}),
                            });
                          }}
                          aria-label={`${row.name} did not start`}
                          className="h-4 w-4 rounded border-slate-700 bg-slate-900 text-amber-500 focus:ring-amber-500"
                        />
                      </td>
                      <td className="px-3 py-2 whitespace-nowrap">{row.sailNumber || "—"}</td>
                      <td className="px-3 py-2 whitespace-nowrap font-medium">
                        <input
                          type="text"
                          value={row.name}
                          disabled={importBusy}
                          onChange={(event) => {
                            updateImportRow(index, { name: event.target.value });
                          }}
                          aria-label={`Sailor name for row ${index + 1}`}
                          className="min-w-44 rounded-md border border-white/10 bg-slate-950 px-2 py-1 text-white disabled:opacity-50"
                        />
                      </td>
                      {Array.from(
                        { length: Number(importMeta.raceCount) || 0 },
                        (_, raceIndex) => {
                          const race = row.races.find((item) => item.raceNumber === raceIndex + 1);
                          return <td key={raceIndex} className="px-3 py-2 text-right whitespace-nowrap">{race?.rawValue || "—"}</td>;
                        }
                      )}
                      <td className="px-3 py-2 text-right">{row.nett ?? "—"}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

          <div className="w-full grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3">
            <label className="text-xs text-slate-400 sm:col-span-2">
              Regatta name
              <input
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.name}
                onChange={(e) =>
                  setImportMeta((m) => ({ ...m, name: e.target.value }))
                }
              />
            </label>
            <label className="text-xs text-slate-400">
              Event date
              <input
                type="date"
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.date}
                onChange={(e) =>
                  setImportMeta((m) => ({ ...m, date: e.target.value }))
                }
              />
            </label>
            <label className="text-xs text-slate-400">
              Registered fleet size (auto from sheet rows; not used for Optimist DNS points)
              <input
                type="number"
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.fleetSize}
                onChange={(e) =>
                  setImportMeta((m) => ({
                    ...m,
                    fleetSize: Number(e.target.value) || fullImportRows.length || 1,
                  }))
                }
              />
            </label>
            <label className="text-xs text-slate-400">
              Class
              <select
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.boatClass}
                onChange={(e) => {
                  const boatClass = canonicalBoatClass(e.target.value);
                  const requiresExplicit = requiresExplicitImportMetadata(boatClass);
                  setImportMeta((m) => ({
                    ...m,
                    ...importDefaultsForClass(
                      boatClass,
                      requiresExplicit
                        ? ""
                        : m.division === "Open"
                          ? ""
                          : m.division,
                      m.geography
                    ),
                  }));
                }}
              >
                {BOAT_CLASSES.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            </label>
            <label className="text-xs text-slate-400">
              Geography
              <select
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.geography}
                onChange={(e) =>
                  setImportMeta((m) => {
                    const geography = e.target.value;
                    const external = externalRegattaImportPolicy(geography).isExternal;
                    return {
                      ...m,
                      geography,
                      ...(external
                        ? {
                            countsForRanking: false,
                            sourceMetadataConfirmed: false,
                            publicationStatus:
                              m.publicationStatus === "published"
                                ? "in_review"
                                : m.publicationStatus,
                            lifecycleConfirmed: false,
                          }
                        : {}),
                    };
                  })
                }
              >
                {geographySelectOptions().map((c) => (
                  <option key={c.code} value={c.code}>
                    {c.code} — {c.name}
                  </option>
                ))}
                </select>
            </label>
            <label className="text-xs text-slate-400 sm:col-span-2">
              Official result source label
              <input
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.officialResultsSourceName}
                onChange={(e) =>
                  setImportMeta((m) => ({
                    ...m,
                    officialResultsSourceName: e.target.value,
                    sourceMetadataConfirmed: requiresReviewMetadata ? false : m.sourceMetadataConfirmed,
                  }))
                }
                placeholder="e.g. THE 5TH LYSC 2026 _ Optimist.pdf"
              />
            </label>
            <label className="text-xs text-slate-400 sm:col-span-2 lg:col-span-2">
              Official result source URL {externalImport ? "(required)" : "(optional)"}
              <input
                type="url"
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.officialResultsUrl}
                onChange={(e) =>
                  setImportMeta((m) => ({
                    ...m,
                    officialResultsUrl: e.target.value,
                    sourceMetadataConfirmed: requiresReviewMetadata ? false : m.sourceMetadataConfirmed,
                  }))
                }
                placeholder="https://drive.google.com/..."
              />
            </label>
            <label className="text-xs text-slate-400">
              Races completed
              <input
                type="number"
                min={0}
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.raceCount}
                onChange={(e) => {
                  const raceCount = e.target.value;
                  const n = Number(raceCount);
                  const isIlca = isSingleFleetClass(importMeta.boatClass);
                  setImportMeta((m) => ({
                    ...m,
                    raceCount,
                    ...(externalRegattaImportPolicy(m.geography).isExternal ||
                    requiresExplicitImportMetadata(m.boatClass)
                      ? { sourceMetadataConfirmed: false }
                      : {}),
                    ...(isIlca &&
                    raceCount !== "" &&
                    Number.isFinite(n) &&
                    n < 3
                      ? {
                          countsForRanking: false,
                          division:
                            m.division === "Gold" || m.division === "Open"
                              ? "Open"
                              : m.division,
                        }
                      : {}),
                  }));
                }}
                placeholder="e.g. 6 (ILCA: &lt;3 = non-ranking)"
              />
            </label>
            <label className="text-xs text-slate-400">
              Ranking
              <select
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.countsForRanking ? "ranking" : "non-ranking"}
                disabled={requiresReviewMetadata}
                onChange={(e) =>
                  setImportMeta((m) => ({
                    ...m,
                    countsForRanking: e.target.value === "ranking",
                    sourceMetadataConfirmed: externalRegattaImportPolicy(m.geography).isExternal ||
                    requiresExplicitImportMetadata(m.boatClass)
                      ? false
                      : m.sourceMetadataConfirmed,
                    // Keep division sensible when toggling non-ranking
                    division:
                      e.target.value === "non-ranking" &&
                      (m.division === "Gold" || m.division === "Open")
                        ? isSingleFleetClass(m.boatClass)
                          ? "Open"
                          : "NonRanking"
                        : e.target.value === "ranking" &&
                            m.division === "NonRanking"
                          ? "Gold"
                          : m.division,
                  }))
                }
              >
                {requiresExplicitImportMetadata(importMeta.boatClass) ? (
                  <option value="non-ranking">Non-ranking (policy not configured)</option>
                ) : externalImport ? (
                  <option value="non-ranking">Non-ranking (outside Singapore)</option>
                ) : (
                  <>
                    <option value="ranking">
                      Ranking (series / Best 3 of 5)
                    </option>
                    <option value="non-ranking">
                      Non-ranking (logbook only / too few races)
                    </option>
                  </>
                )}
              </select>
            </label>
            <label className="text-xs text-slate-400">
              Publication lifecycle
              <select
                className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                value={importMeta.publicationStatus}
                onChange={(e) =>
                  setImportMeta((m) => ({
                    ...m,
                    publicationStatus: e.target.value as RegattaImportMeta["publicationStatus"],
                    lifecycleConfirmed: externalRegattaImportPolicy(m.geography).isExternal ||
                    requiresExplicitImportMetadata(m.boatClass)
                      ? false
                      : true,
                  }))
                }
              >
                <option value="draft">Draft — admin only</option>
                <option value="in_review">In review — admin only</option>
                <option value="published" disabled={externalImport}>Published — visible publicly</option>
              </select>
            </label>
            <label className="text-xs text-slate-400">
              Division
              {requiresExplicitImportMetadata(importMeta.boatClass) ? (
                <input
                  className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px]"
                  value={importMeta.division}
                  onChange={(e) =>
                    setImportMeta((m) => ({
                      ...m,
                      division: e.target.value,
                      sourceMetadataConfirmed: false,
                    }))
                  }
                  placeholder="Official fleet, e.g. Open or Youth"
                />
              ) : (
                <select
                  className="mt-1 w-full rounded-lg bg-slate-900 border border-white/10 text-white px-3 py-2 text-[13px] disabled:opacity-60"
                  value={
                    isSingleFleetClass(importMeta.boatClass)
                      ? "Open"
                      : importMeta.division
                  }
                  disabled={isSingleFleetClass(importMeta.boatClass)}
                  onChange={(e) =>
                    setImportMeta((m) => ({ ...m, division: e.target.value }))
                  }
                >
                  {isSingleFleetClass(importMeta.boatClass) ? (
                    <option value="Open">Open (single fleet)</option>
                  ) : (
                    <>
                      <option value="Gold">Gold</option>
                      <option value="Silver">Silver</option>
                      <option value="Both">Both</option>
                      <option value="NonRanking">Non-ranking</option>
                    </>
                  )}
                </select>
              )}
            </label>
            {requiresReviewMetadata && (
              <label className="sm:col-span-2 lg:col-span-4 flex items-start gap-2 rounded-lg border border-amber-500/30 bg-amber-500/10 px-3 py-2 text-xs text-amber-100">
                <input
                  type="checkbox"
                  checked={importMeta.sourceMetadataConfirmed}
                  onChange={(e) =>
                    setImportMeta((m) => ({
                      ...m,
                      sourceMetadataConfirmed: e.target.checked,
                      lifecycleConfirmed: e.target.checked,
                    }))
                  }
                  className="mt-0.5 h-3.5 w-3.5 accent-orange-500"
                />
                <span>
                  {externalImport ? (
                    <>
                      I confirm that this official source identifies a result hosted outside
                      Singapore in <strong>{importMeta.geography}</strong>, for{" "}
                      <strong>{importMeta.boatClass}</strong>, with{" "}
                      <strong>{String(importMeta.raceCount || "0")}</strong> completed races.
                      This result remains non-ranking for Singapore leaderboards and enters{" "}
                      <strong>{importMeta.publicationStatus.replace("_", " ")}</strong> for review.
                    </>
                  ) : (
                    <>
                      I confirm that the official source identifies this class as{" "}
                      <strong>{importMeta.boatClass}</strong>, the fleet/division above,
                      and <strong>{String(importMeta.raceCount || "0")}</strong> completed
                      races. I also confirm the selected <strong>{importMeta.publicationStatus.replace("_", " ")}</strong>{" "}
                      lifecycle. This result is non-ranking until a federation policy is configured.
                    </>
                  )}
                </span>
              </label>
            )}
            <p className="sm:col-span-2 lg:col-span-4 text-[13px] text-slate-500 space-y-1">
              <span className="block">
                Defaults: <strong className="text-slate-400">Optimist</strong>,{" "}
                <strong className="text-slate-400">SG</strong>,{" "}
                <strong className="text-slate-400">Ranking</strong>. Non-ranking
                events do not affect Best 3 of 5 series scores.
              </span>
              {externalImport && (
                <span className="block text-amber-900/90">
                  Outside-Singapore results require an official source and cannot affect Singapore rankings.
                </span>
              )}
              {classImportNote(importMeta.boatClass) && (
                <span className="block text-amber-900/90">
                  {classImportNote(importMeta.boatClass)}
                </span>
              )}
            </p>
            <button
              type="button"
              onClick={() => void handleImportToDb()}
              disabled={
                !isSuperadmin ||
                importBusy ||
                !selectedEventSlug ||
                !selectedTarget ||
                (requiresReviewMetadata &&
                  (!importMeta.sourceMetadataConfirmed ||
                    !importMeta.lifecycleConfirmed ||
                    importMeta.raceCount === "" ||
                    (requiresExplicitImportMetadata(importMeta.boatClass) &&
                      !importMeta.division.trim()) ||
                    (externalImport &&
                      (!normalizeOfficialResultsUrl(importMeta.officialResultsUrl) ||
                        !normalizeOfficialResultsSourceName(importMeta.officialResultsSourceName) ||
                        importMeta.publicationStatus === "published"))))
              }
              className="sm:col-span-2 lg:col-span-4 rounded-full bg-orange-600 hover:bg-orange-500 disabled:opacity-40 px-4 py-2.5 text-[15px] font-semibold text-white"
            >
              {importBusy
                ? `Importing… ${Math.round(importProgress)}%`
                : `Import ${fullImportRows.length} rows to database`}
            </button>
          </div>
          </div>
        )}
      </div>
    </div>
  );
}

"use client";

import React, { useState, useEffect, useRef, useId } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Search, X, Trophy, User, ChevronRight, Loader2, ArrowRight } from "lucide-react";
import type { SailorSearchResult, RegattaSearchResult } from "@/lib/search";
import { formatSailNumber } from "@/lib/countries";
import { useModalDialog } from "@/components/ui/useModalDialog";

export type QuickSearchModalProps = {
  isOpen: boolean;
  onClose: () => void;
};

type SearchState = {
  query: string;
  attempt: number;
  status: "idle" | "loading" | "success" | "error";
  sailors: SailorSearchResult[];
  regattas: RegattaSearchResult[];
};

function searchClubLabel(club: string | null | undefined): string | null {
  const value = String(club || "").trim();
  if (!value) return null;
  if (/^(n\/?a|none|null|unknown|club not listed|—|-)$/i.test(value)) return null;
  return value;
}

export function QuickSearchModal({ isOpen, onClose }: QuickSearchModalProps) {
  const router = useRouter();
  const [query, setQuery] = useState("");
  const [attempt, setAttempt] = useState(0);
  const [search, setSearch] = useState<SearchState>({
    query: "", attempt: 0, status: "idle", sailors: [], regattas: [],
  });
  const inputRef = useRef<HTMLInputElement>(null);
  const containerRef = useRef<HTMLDivElement>(null);
  const abortControllerRef = useRef<AbortController | null>(null);
  const returnFocusRef = useRef<HTMLElement | null>(null);
  const instructionsId = useId();
  const trimmed = query.trim();

  // Capture before showModal() moves focus. Also restore on parent-driven
  // unmount (the header conditionally mounts this component).
  useEffect(() => {
    if (!isOpen) return;
    const trigger = document.activeElement;
    if (trigger instanceof HTMLElement && !containerRef.current?.contains(trigger)) {
      returnFocusRef.current = trigger;
    }
    const input = inputRef.current;
    return () => {
      // External isOpen changes close the dialog in the hook's next effect.
      // Wait until then, so the trigger is no longer inert when we focus it.
      queueMicrotask(() => {
        if (!input?.closest<HTMLDialogElement>("dialog")?.open && returnFocusRef.current?.isConnected) {
          returnFocusRef.current.focus();
        }
      });
    };
  }, [isOpen]);

  const handleClosed = () => {
    abortControllerRef.current?.abort();
    setQuery("");
    setSearch({ query: "", attempt, status: "idle", sailors: [], regattas: [] });
    if (returnFocusRef.current?.isConnected) returnFocusRef.current.focus();
    onClose();
  };
  const dialogRef = useModalDialog(isOpen, handleClosed);

  useEffect(() => {
    if (isOpen) inputRef.current?.focus();
  }, [isOpen]);

  const dismiss = () => {
    const dialog = dialogRef.current;
    if (dialog?.open && typeof dialog.close === "function") {
      dialog.close();
    } else {
      dialog?.removeAttribute("open");
      handleClosed();
    }
  };

  useEffect(() => {
    if (!isOpen || !trimmed) return;
    const controller = new AbortController();
    abortControllerRef.current = controller;
    const timer = setTimeout(async () => {
      if (controller.signal.aborted) return;
      try {
        const res = await fetch(`/api/search?q=${encodeURIComponent(trimmed)}&limit=8`, {
          signal: controller.signal,
        });
        if (!res.ok) throw new Error("Search unavailable");
        const data = await res.json();
        if (data.error || !Array.isArray(data.sailors) || !Array.isArray(data.regattas)) {
          throw new Error("Invalid search response");
        }
        // Fetch implementations may still resolve after abort, including while
        // decoding JSON. Never let a superseded or closed request update state.
        if (controller.signal.aborted) return;
        setSearch({ query: trimmed, attempt, status: "success", sailors: data.sailors, regattas: data.regattas });
      } catch {
        if (!controller.signal.aborted) {
          setSearch({ query: trimmed, attempt, status: "error", sailors: [], regattas: [] });
        }
      }
    }, 180);
    return () => {
      clearTimeout(timer);
      controller.abort();
    };
  }, [trimmed, isOpen, attempt]);

  const changeQuery = (value: string) => {
    setQuery(value);
    if (value.trim() === trimmed) return;
    abortControllerRef.current?.abort();
    setSearch({ query: value.trim(), attempt, status: value.trim() ? "loading" : "idle", sailors: [], regattas: [] });
  };

  const retry = () => {
    abortControllerRef.current?.abort();
    setAttempt((value) => value + 1);
    inputRef.current?.focus();
  };

  // Key results to the request, so neither old matches nor old failure/empty
  // messages can be presented as answers for a new query or retry.
  const status = !trimmed ? "idle" : search.query === trimmed && search.attempt === attempt ? search.status : "loading";
  const sailors = status === "success" ? search.sailors : [];
  const regattas = status === "success" ? search.regattas : [];
  const total = sailors.length + regattas.length;
  const fullSearchHref = `/search?q=${encodeURIComponent(trimmed)}`;

  const handleKeyDown = (event: React.KeyboardEvent<HTMLDivElement>) => {
    if (event.key === "Escape") {
      event.preventDefault();
      dismiss();
      return;
    }
    const links = Array.from(containerRef.current?.querySelectorAll<HTMLAnchorElement>("a[data-search-result]") ?? []);
    const target = event.target;
    const isInput = target === inputRef.current;
    const index = links.findIndex((link) => link === target);
    if ((event.key === "ArrowDown" || event.key === "ArrowUp") && (isInput || index >= 0)) {
      event.preventDefault();
      if (!links.length) return;
      const nextIndex = isInput
        ? event.key === "ArrowDown" ? 0 : links.length - 1
        : (index + (event.key === "ArrowDown" ? 1 : -1) + links.length) % links.length;
      links[nextIndex].focus();
    } else if (event.key === "Enter" && isInput && trimmed && !event.nativeEvent.isComposing) {
      event.preventDefault();
      // Preserve the existing Enter-to-first-result shortcut. With no current
      // quick match (including loading/error), Enter opens the unified search.
      router.push(links[0]?.getAttribute("href") || fullSearchHref);
      dismiss();
    }
  };

  return (
    <dialog
      ref={dialogRef}
      {...{ closedby: "any" }}
      aria-modal="true"
      aria-label="Quick search modal"
      aria-describedby={instructionsId}
      onCancel={(event) => {
        event.preventDefault();
        dismiss();
      }}
      className="fixed top-3 sm:top-20 m-0 mx-auto w-[calc(100%_-_1.5rem)] max-w-xl max-h-[min(85vh,640px)] rounded-3xl border border-slate-200 bg-white p-0 shadow-2xl backdrop:bg-slate-950/70 backdrop:backdrop-blur-xs"
    >
      <div ref={containerRef} onKeyDown={handleKeyDown} className="flex max-h-[min(85vh,640px)] flex-col overflow-hidden">
        <div className="flex items-center gap-3 px-4 py-3.5 border-b border-slate-100 bg-slate-50/50">
          {status === "loading" ? (
            <Loader2 aria-hidden="true" className="h-5 w-5 text-orange-500 animate-spin shrink-0" />
          ) : (
            <Search aria-hidden="true" className="h-5 w-5 text-slate-400 shrink-0" />
          )}
          <input
            ref={inputRef}
            type="search"
            value={query}
            onChange={(event) => changeQuery(event.target.value)}
            placeholder="Sailor, sail number, or club"
            enterKeyHint="search"
            aria-label="Search"
            aria-describedby={instructionsId}
            className="w-full bg-transparent text-base sm:text-sm text-slate-900 placeholder:text-slate-400 focus:outline-none [&::-webkit-search-cancel-button]:hidden [&::-webkit-search-decoration]:hidden"
            autoComplete="off"
            autoCorrect="off"
            spellCheck="false"
          />
          {query && (
            <button type="button" onClick={() => { changeQuery(""); inputRef.current?.focus(); }} className="p-1 rounded-full text-slate-400 hover:text-slate-700 hover:bg-slate-200/60 transition-colors shrink-0" aria-label="Clear query">
              <X aria-hidden="true" className="h-4 w-4" />
            </button>
          )}
          <button type="button" onClick={dismiss} aria-label="Close search" className="text-xs font-semibold text-slate-400 hover:text-slate-600 px-2 py-1 rounded-md bg-slate-100 hover:bg-slate-200 transition-colors shrink-0">Close</button>
        </div>

        <p id={instructionsId} className="px-4 pt-3 text-[11px] text-slate-500">
          <span className="md:hidden">Tap a result to open it, or Close to dismiss.</span>
          <span className="hidden md:inline">Use ↑ and ↓ to focus results, Enter to open, or Esc to close. Enter in the search box opens the first match or the full search page.</span>
        </p>
        <p role="status" aria-live="polite" aria-atomic="true" className="px-4 py-2 text-xs text-slate-500">
          {status === "idle" && "Search by sailor name, sail number (e.g. 4652), club (e.g. CSC), or regatta title."}
          {status === "loading" && "Searching sailors and regattas…"}
          {status === "success" && (total ? `${total} quick ${total === 1 ? "result" : "results"} for “${trimmed}”.` : `No quick results for “${trimmed}”.`)}
        </p>
        <div className="overflow-y-auto p-2 space-y-3" aria-busy={status === "loading"}>
          {status === "error" && (
            <div role="alert" className="px-3 py-3 text-sm text-slate-700 space-y-2">
              <p>Search is temporarily unavailable. We couldn’t check for matching sailors or regattas.</p>
              <button type="button" onClick={retry} className="font-bold text-orange-600 underline underline-offset-4">Try again</button>
            </div>
          )}
          {regattas.length > 0 && (
            <section aria-label="Regattas and events" className="space-y-1">
              <h2 className="px-3 py-1 text-[11px] font-bold uppercase tracking-wider text-slate-400 flex items-center gap-1.5">
                <Trophy aria-hidden="true" className="h-3 w-3 text-amber-500" /> Regattas &amp; Events
              </h2>
              {regattas.map((regatta) => (
                <Link key={regatta.id} data-search-result href={regatta.href} onClick={dismiss} className="flex items-center justify-between gap-3 px-3 py-2.5 rounded-2xl transition-colors hover:bg-slate-100 text-slate-900 focus-visible:bg-orange-50 focus-visible:outline-2 focus-visible:outline-orange-500">
                  <div className="min-w-0">
                    <p className="text-xs font-bold truncate">{regatta.name}</p>
                    <p className="text-[11px] truncate text-slate-500">{regatta.date} {regatta.venue ? `· ${regatta.venue}` : ""}</p>
                    {regatta.sourceStatus && <p className="text-[11px]">{regatta.sourceStatus}</p>}
                    {regatta.coverageLabel && <p className="text-[11px]">{regatta.coverageLabel}</p>}
                  </div>
                  <ChevronRight aria-hidden="true" className="h-4 w-4 shrink-0 text-slate-300" />
                </Link>
              ))}
            </section>
          )}
          {sailors.length > 0 && (
            <section aria-label="Sailors" className="space-y-1">
              <h2 className="px-3 py-1 text-[11px] font-bold uppercase tracking-wider text-slate-400 flex items-center gap-1.5">
                <User aria-hidden="true" className="h-3 w-3" /> Sailors
              </h2>
              {sailors.map((sailor) => (
                <Link key={sailor.id} data-search-result href={`/sailors/${encodeURIComponent(sailor.handle)}`} onClick={dismiss} className="flex items-center justify-between gap-3 px-3 py-2.5 rounded-2xl transition-colors hover:bg-slate-100 text-slate-900 focus-visible:bg-slate-100 focus-visible:outline-2 focus-visible:outline-slate-900">
                  <div className="flex items-center gap-2.5 min-w-0">
                    <span aria-hidden="true" className="h-8 w-8 rounded-full flex items-center justify-center text-xs font-black shrink-0 bg-slate-100 text-slate-700">{sailor.name.charAt(0).toUpperCase()}</span>
                    <div className="min-w-0">
                      <div className="flex items-center gap-1.5">
                        <span className="text-xs font-bold truncate">{sailor.name}</span>
                        {formatSailNumber(sailor.sailNumber, sailor.nationality) && <span className="px-1.5 py-0.5 rounded text-[10px] font-mono font-bold shrink-0 bg-slate-100 text-slate-700">{formatSailNumber(sailor.sailNumber, sailor.nationality)}</span>}
                        {sailor.boardNumber && sailor.boardNumber !== "0" && <span className="px-1.5 py-0.5 rounded text-[10px] font-mono font-bold shrink-0 bg-sky-50 text-sky-900">Board {sailor.boardNumber}</span>}
                      </div>
                      {searchClubLabel(sailor.club) ? (
                        <p className="text-[11px] truncate text-slate-500">{searchClubLabel(sailor.club)}</p>
                      ) : null}
                    </div>
                  </div>
                  <div className="flex items-center gap-1.5 shrink-0">
                    {sailor.activeFleet === "Gold" && <span className="text-xs" title="Gold Fleet">🥇</span>}
                    {sailor.activeFleet === "Silver" && <span className="text-xs" title="Silver Fleet">🥈</span>}
                    <ChevronRight aria-hidden="true" className="h-4 w-4 text-slate-300" />
                  </div>
                </Link>
              ))}
            </section>
          )}
          {status === "success" && total === 0 && <p className="px-3 pb-2 text-xs text-slate-500">Press Enter or use the full search page with all filters.</p>}
          {trimmed && (
            <div className="pt-2 border-t border-slate-100 px-2 pb-1">
              <Link href={fullSearchHref} onClick={dismiss} className="flex items-center justify-between px-3 py-2 rounded-xl text-xs font-bold text-orange-600 hover:bg-orange-50 transition-colors">
                <span>See all sailors and regattas</span><ArrowRight aria-hidden="true" className="h-3.5 w-3.5" />
              </Link>
            </div>
          )}
        </div>
      </div>
    </dialog>
  );
}

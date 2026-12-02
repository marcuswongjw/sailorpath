"use client";

import { useEffect, useId, useRef, useState } from "react";
import Link from "next/link";
import { Search, Trophy, UserRound } from "lucide-react";

type SearchSailorHit = {
  id: string;
  name: string;
  handle: string;
  sailNumber: string;
  sailNumberIlca4: string | null;
  boardNumber: string | null;
  club: string;
  nationality: string | null;
};

type SearchRegattaHit = {
  id: string;
  name: string;
  slug: string;
  date: string;
  boatClass: string;
  href: string;
};

export function HomeSailorSearch() {
  const [query, setQuery] = useState("");
  const [open, setOpen] = useState(false);
  const [loading, setLoading] = useState(false);
  const [sailors, setSailors] = useState<SearchSailorHit[]>([]);
  const [regattas, setRegattas] = useState<SearchRegattaHit[]>([]);
  const containerRef = useRef<HTMLDivElement | null>(null);
  const listboxId = useId();

  useEffect(() => {
    const onPointerDown = (event: MouseEvent) => {
      if (containerRef.current && !containerRef.current.contains(event.target as Node)) {
        setOpen(false);
      }
    };
    window.addEventListener("mousedown", onPointerDown);
    return () => window.removeEventListener("mousedown", onPointerDown);
  }, []);

  useEffect(() => {
    const trimmed = query.trim();
    if (trimmed.length < 2) {
      return;
    }

    const controller = new AbortController();
    const timer = window.setTimeout(async () => {
      setLoading(true);
      try {
        const res = await fetch(
          `/api/search?q=${encodeURIComponent(trimmed)}&type=all&limit=5`,
          { signal: controller.signal }
        );
        if (!res.ok) return;
        const data = await res.json();
        setSailors(Array.isArray(data.sailors) ? data.sailors.slice(0, 5) : []);
        setRegattas(Array.isArray(data.regattas) ? data.regattas.slice(0, 3) : []);
        setOpen(true);
      } catch {
        // Ignore aborted or transient fetch errors; normal form submit still works.
      } finally {
        setLoading(false);
      }
    }, 180);

    return () => {
      controller.abort();
      window.clearTimeout(timer);
    };
  }, [query]);

  const hasResults = sailors.length > 0 || regattas.length > 0;
  const showDropdown = open && query.trim().length >= 2 && (hasResults || loading);

  return (
    <div ref={containerRef} className="relative">
      <form action="/sailors" method="GET">
        <label htmlFor="home-sailor-search" className="block text-sm font-semibold text-harbour-shadow">
          Find a sailor profile
        </label>
        <p id="home-sailor-search-hint" className="mt-1 mb-2.5 text-xs leading-5 text-slate-soft">
          Browse results and public profiles for free. No account needed.
        </p>
        <div className="flex flex-col gap-2.5 sm:flex-row">
          <input
            id="home-sailor-search"
            type="search"
            name="q"
            value={query}
            onChange={(e) => {
              const next = e.target.value;
              setQuery(next);
              if (next.trim().length >= 2) {
                setOpen(true);
              } else {
                setSailors([]);
                setRegattas([]);
                setLoading(false);
                setOpen(false);
              }
            }}
            onFocus={() => {
              if (query.trim().length >= 2 && hasResults) setOpen(true);
            }}
            onKeyDown={(e) => {
              if (e.key === "Escape") setOpen(false);
            }}
            enterKeyHint="search"
            autoComplete="off"
            autoCorrect="off"
            autoCapitalize="off"
            spellCheck={false}
            role="combobox"
            aria-expanded={showDropdown}
            aria-controls={listboxId}
            aria-autocomplete="list"
            aria-label="Search sailors"
            aria-describedby="home-sailor-search-hint"
            placeholder="Sailor name, sail number, or club"
            className="min-h-12 w-full min-w-0 rounded-xl border border-cool-mist bg-sailcloth/50 px-4 py-3 text-base text-charcoal shadow-2xs transition-colors placeholder:text-slate-soft hover:border-harbour/50 focus:bg-warm-white focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-harbour"
          />
          <button
            type="submit"
            className="sp-primary inline-flex min-h-12 shrink-0 items-center justify-center gap-2 px-5 text-sm font-semibold"
          >
            <Search className="h-4 w-4" aria-hidden="true" />
            Find a sailor
          </button>
        </div>
      </form>

      {showDropdown && (
        <div
          id={listboxId}
          role="listbox"
          aria-label="Quick search suggestions"
          className="absolute left-0 right-0 top-full z-40 mt-2 max-h-80 overflow-y-auto rounded-2xl border border-cool-veil bg-warm-white p-2 shadow-lg"
        >
          {loading && !hasResults ? (
            <p className="px-3 py-3 text-xs font-medium text-slate-soft">Searching sailors and regattas…</p>
          ) : null}

          {sailors.length > 0 && (
            <div>
              <p className="px-3 py-1 text-[10px] font-bold uppercase tracking-wider text-slate-soft">
                Sailors
              </p>
              {sailors.map((s) => {
                const number = s.sailNumber || s.sailNumberIlca4 || s.boardNumber;
                const meta = [number, s.nationality, s.club && s.club !== "N/A" ? s.club : null]
                  .filter(Boolean)
                  .join(" · ");
                return (
                  <Link
                    key={s.id}
                    href={`/sailors/${s.handle}`}
                    onClick={() => setOpen(false)}
                    role="option"
                    aria-selected={false}
                    className="flex min-h-11 items-center gap-3 rounded-xl px-3 py-2 text-left transition-colors hover:bg-aqua-mist focus-visible:bg-aqua-mist focus-visible:outline-none"
                  >
                    <UserRound className="h-4 w-4 shrink-0 text-harbour" aria-hidden="true" />
                    <div className="min-w-0 flex-1">
                      <p className="truncate text-sm font-semibold text-harbour-shadow">{s.name}</p>
                      {meta ? <p className="truncate text-xs text-slate-soft">{meta}</p> : null}
                    </div>
                  </Link>
                );
              })}
            </div>
          )}

          {regattas.length > 0 && (
            <div className={sailors.length > 0 ? "mt-1 border-t border-cool-veil pt-1" : ""}>
              <p className="px-3 py-1 text-[10px] font-bold uppercase tracking-wider text-slate-soft">
                Regattas
              </p>
              {regattas.map((r) => (
                <Link
                  key={r.id}
                  href={r.href}
                  onClick={() => setOpen(false)}
                  role="option"
                  aria-selected={false}
                  className="flex min-h-11 items-center gap-3 rounded-xl px-3 py-2 text-left transition-colors hover:bg-aqua-mist focus-visible:bg-aqua-mist focus-visible:outline-none"
                >
                  <Trophy className="h-4 w-4 shrink-0 text-racing-orange" aria-hidden="true" />
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm font-semibold text-harbour-shadow">{r.name}</p>
                    <p className="truncate text-xs text-slate-soft">
                      {r.boatClass} · {r.date}
                    </p>
                  </div>
                </Link>
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
}

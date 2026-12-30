"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import dynamic from "next/dynamic";
import { Menu, Search, X, ChevronDown, LogOut } from "lucide-react";
import { useEffect, useRef, useState, useSyncExternalStore } from "react";
import { useAccount } from "@/components/AccountProvider";
import { BrandLogoLink } from "@/components/BrandMark";

const QuickSearchModal = dynamic(() =>
  import("@/components/search/QuickSearchModal").then(
    (mod) => mod.QuickSearchModal,
  ),
);

const publicLinks = [
  ["Results", "/results"],
  ["Rankings", "/rankings"],
  ["Classes", "/classes"],
  ["Sailors", "/sailors"],
  ["Calendar", "/calendar"],
] as const;

function isPublicNavActive(href: string, pathname: string | null) {
  if (!pathname) return false;
  if (pathname === href || pathname.startsWith(`${href}/`)) return true;
  if (href === "/results") {
    return pathname === "/regattas" || pathname.startsWith("/regattas/") || pathname.includes("/regattas");
  }
  if (href === "/rankings") {
    if (pathname === "/how-rankings-work" || pathname.startsWith("/how-rankings-work/")) return true;
    return pathname.startsWith("/sg/") && !pathname.includes("/regattas");
  }
  return false;
}
const subscribeToHost = () => () => {};
const browserHost = () => window.location.hostname;
const serverHost = () => "";

/** The public navigation is intentionally identical before and after sign-in. */
export function SiteHeader() {
  const { email, owned, role, ready, signOut } = useAccount();
  const pathname = usePathname();
  const host = useSyncExternalStore(subscribeToHost, browserHost, serverHost);
  const adminPage =
    pathname === "/admin" ||
    pathname?.startsWith("/admin/") ||
    (pathname === "/" && host === "admin.sailorpath.com");
  const [mobileOpen, setMobileOpen] = useState(false);
  const [accountOpen, setAccountOpen] = useState(false);
  const [quickSearchOpen, setQuickSearchOpen] = useState(false);
  const accountMenuRef = useRef<HTMLDivElement | null>(null);

  useEffect(() => {
    const onKeyDown = (event: KeyboardEvent) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
        event.preventDefault();
        if (adminPage) return;
        setQuickSearchOpen((open) => !open);
      }
      if (event.key === "Escape") {
        setMobileOpen(false);
        setAccountOpen(false);
      }
    };
    const onPointerDown = (event: MouseEvent) => {
      if (
        accountMenuRef.current &&
        !accountMenuRef.current.contains(event.target as Node)
      ) {
        setAccountOpen(false);
      }
    };
    window.addEventListener("keydown", onKeyDown);
    window.addEventListener("mousedown", onPointerDown);
    return () => {
      window.removeEventListener("keydown", onKeyDown);
      window.removeEventListener("mousedown", onPointerDown);
    };
  }, [adminPage]);

  const closeMobile = () => setMobileOpen(false);
  const primaryProfile = owned.find((sailor) => sailor.ownerRelation === "sailor");
  const showParentWorkspace = role === "parent" || owned.some((sailor) => sailor.ownerRelation === "parent");
  const showCoachWorkspace = role === "coach";

  return (
    <header className="sticky top-0 z-[60] w-full border-b border-harbour-shadow bg-harbour text-sailcloth">
      <div className="mx-auto flex h-14 max-w-7xl items-center justify-between gap-3 px-3 sm:h-16 sm:px-6 lg:px-8">
        <div className="flex min-w-0 items-center gap-6">
          <BrandLogoLink variant="reversed" href={adminPage ? "/admin" : "/"} />
          {adminPage ? (
            <Link
              href="https://sailorpath.com/"
              target="_blank"
              rel="noreferrer"
              className="text-sm font-semibold text-sailcloth"
            >
              View public site ↗
            </Link>
          ) : (
            <nav
              aria-label="Public"
              className="hidden items-center gap-5 lg:flex"
            >
              {publicLinks.map(([label, href]) => {
                const active = isPublicNavActive(href, pathname);
                return (
                  <Link
                    key={href}
                    href={href}
                    prefetch={false}
                    aria-current={active ? "page" : undefined}
                    className={`text-sm font-semibold underline-offset-4 transition-colors ${
                      active
                        ? "text-white underline decoration-2"
                        : "text-sailcloth/90 hover:text-white hover:underline"
                    }`}
                  >
                    {label}
                  </Link>
                );
              })}
            </nav>
          )}
        </div>

        <div className="hidden items-center gap-3 lg:flex">
          {!adminPage && (
            <button
              type="button"
              aria-label="Search SailorPath"
              onClick={() => setQuickSearchOpen(true)}
              className="inline-flex h-9 w-9 items-center justify-center rounded-lg text-sailcloth hover:bg-harbour-mid hover:text-white"
              title="Search (⌘K)"
            >
              <Search className="h-5 w-5" />
            </button>
          )}
          {!ready ? (
            <span className="text-sm text-soft-aqua">…</span>
          ) : email ? (
            <div className="flex items-center gap-3">
              <div className="relative" ref={accountMenuRef}>
                <button
                  type="button"
                  onClick={() => setAccountOpen((open) => !open)}
                  aria-expanded={accountOpen}
                  className="inline-flex items-center gap-1 text-sm font-semibold text-sailcloth hover:text-white"
                >
                  Account{" "}
                  <ChevronDown
                    className={`h-4 w-4 transition-transform ${accountOpen ? "rotate-180" : ""}`}
                  />
                </button>
                {accountOpen && (
                  <div className="absolute right-0 top-9 w-56 rounded-xl border border-cool-veil bg-warm-white p-2 text-charcoal shadow-xl">
                    <p className="truncate px-3 py-2 text-xs text-slate-soft">
                      {email}
                    </p>
                    <Link
                      href="/account"
                      prefetch={false}
                      onClick={() => setAccountOpen(false)}
                      className="block rounded-lg px-3 py-2 text-sm font-semibold hover:bg-sailcloth"
                    >
                      My account
                    </Link>
                    <Link
                      href="/logbook"
                      prefetch={false}
                      onClick={() => setAccountOpen(false)}
                      className="block min-h-11 rounded-lg px-3 py-2 text-sm font-semibold hover:bg-sailcloth"
                    >
                      My logbook
                    </Link>
                    {primaryProfile && (
                      <Link
                        href={`/sailors/${primaryProfile.handle}`}
                        prefetch={false}
                        onClick={() => setAccountOpen(false)}
                        className="block rounded-lg px-3 py-2 text-sm font-semibold hover:bg-sailcloth"
                      >
                        My profile
                      </Link>
                    )}
                    {showParentWorkspace && <Link
                      href="/account/parent"
                      prefetch={false}
                      onClick={() => setAccountOpen(false)}
                      className="block rounded-lg px-3 py-2 text-sm font-semibold hover:bg-sailcloth"
                    >
                      Parent workspace
                    </Link>}
                    {showCoachWorkspace && <Link
                      href="/account/coach"
                      prefetch={false}
                      onClick={() => setAccountOpen(false)}
                      className="block rounded-lg px-3 py-2 text-sm font-semibold hover:bg-sailcloth"
                    >
                      Coach workspace
                    </Link>}
                  </div>
                )}
              </div>
              <button
                type="button"
                onClick={() => {
                  setAccountOpen(false);
                  void signOut();
                }}
                className="inline-flex items-center gap-1.5 rounded-lg border border-soft-aqua/50 px-3 py-1.5 text-sm font-semibold text-sailcloth transition-colors hover:bg-harbour-mid hover:text-white"
              >
                <LogOut className="h-4 w-4" aria-hidden="true" />
                Log out
              </button>
            </div>
          ) : (
            <Link
              href="/login"
              prefetch={false}
              className="rounded-lg border border-soft-aqua/50 px-3 py-1.5 text-sm font-semibold text-sailcloth hover:bg-harbour-mid hover:text-white"
            >
              Log in or sign up
            </Link>
          )}
        </div>

        <div className="flex items-center gap-1.5 lg:hidden">
          {!adminPage && (
            <button
              type="button"
              aria-label="Search SailorPath"
              onClick={() => setQuickSearchOpen(true)}
              className="inline-flex h-11 w-11 items-center justify-center rounded-lg text-sailcloth hover:bg-harbour-mid"
            >
              <Search className="h-5 w-5" />
            </button>
          )}
          <button
            type="button"
            aria-label={mobileOpen ? "Close menu" : "Open menu"}
            aria-expanded={mobileOpen}
            onClick={() => setMobileOpen((open) => !open)}
            className="inline-flex h-11 w-11 items-center justify-center rounded-lg text-sailcloth hover:bg-harbour-mid"
          >
            {mobileOpen ? (
              <X className="h-5 w-5" />
            ) : (
              <Menu className="h-5 w-5" />
            )}
          </button>
        </div>
      </div>

      {mobileOpen && (
        <div className="border-t border-harbour-shadow bg-harbour px-3 py-3 lg:hidden">
          <nav aria-label="Mobile public" className="grid gap-1">
            {(adminPage
              ? [["View public site ↗", "https://sailorpath.com/"]]
              : publicLinks
            ).map(([label, href]) => {
              const active = !adminPage && isPublicNavActive(href, pathname);
              return (
                <Link
                  key={href}
                  href={href}
                  prefetch={false}
                  onClick={closeMobile}
                  aria-current={active ? "page" : undefined}
                  className={`rounded-lg px-3 py-2.5 text-sm font-semibold transition-colors ${
                    active
                      ? "bg-harbour-mid text-white"
                      : "text-sailcloth hover:bg-harbour-mid"
                  }`}
                >
                  {label}
                </Link>
              );
            })}
          </nav>
          <div className="mt-3 border-t border-harbour-shadow pt-3">
            {email ? (
              <div className="grid gap-1">
                <Link
                  href="/account"
                  prefetch={false}
                  onClick={closeMobile}
                  className="rounded-lg px-3 py-2.5 text-sm font-semibold hover:bg-harbour-mid"
                >
                  Account
                </Link>
                <Link
                  href="/logbook"
                  prefetch={false}
                  onClick={closeMobile}
                  className="min-h-11 rounded-lg px-3 py-2.5 text-sm font-semibold hover:bg-harbour-mid"
                >
                  My logbook
                </Link>
                {primaryProfile && <Link
                  href={`/sailors/${primaryProfile.handle}`}
                  prefetch={false}
                  onClick={closeMobile}
                  className="rounded-lg px-3 py-2.5 text-sm font-semibold hover:bg-harbour-mid"
                >
                  My profile
                </Link>}
                {showParentWorkspace && <Link
                  href="/account/parent"
                  prefetch={false}
                  onClick={closeMobile}
                  className="rounded-lg px-3 py-2.5 text-sm font-semibold hover:bg-harbour-mid"
                >
                  Parent workspace
                </Link>}
                {showCoachWorkspace && <Link
                  href="/account/coach"
                  prefetch={false}
                  onClick={closeMobile}
                  className="rounded-lg px-3 py-2.5 text-sm font-semibold hover:bg-harbour-mid"
                >
                  Coach workspace
                </Link>}
                <button
                  type="button"
                  onClick={() => {
                    closeMobile();
                    void signOut();
                  }}
                  className="mt-1 inline-flex w-full items-center gap-2 rounded-lg border border-soft-aqua/40 px-3 py-2.5 text-left text-sm font-semibold text-sailcloth hover:bg-harbour-mid hover:text-white"
                >
                  <LogOut className="h-4 w-4" aria-hidden="true" />
                  Log out
                </button>
              </div>
            ) : (
              <Link
                href="/login"
                prefetch={false}
                onClick={closeMobile}
                className="block rounded-lg bg-racing-orange px-3 py-2.5 text-center text-sm font-semibold text-white"
              >
                Log in or sign up
              </Link>
            )}
          </div>
        </div>
      )}
      {quickSearchOpen && (
        <QuickSearchModal isOpen onClose={() => setQuickSearchOpen(false)} />
      )}
    </header>
  );
}

"use client";

import { useEffect, type ComponentProps, type ReactNode } from "react";
import { AdminSidebar } from "./AdminSidebar";
import { confirmAdminLeave } from "./adminLeaveGuard";

type SidebarProps = ComponentProps<typeof AdminSidebar>;

export function AdminWorkspaceLayout({
  title,
  sidebar,
  children,
  onNavigate,
}: {
  title: string;
  sidebar: SidebarProps;
  children: ReactNode;
  onNavigate?: SidebarProps["onNavigate"];
}) {
  useEffect(() => {
    document.title = `${title} | SailorPath Admin`;
  }, [title]);

  return (
    <div className="admin-canvas mx-auto grid w-full min-w-0 max-w-[100rem] flex-1 gap-5 px-3 py-5 lg:grid-cols-[13rem_minmax(0,1fr)] lg:px-6">
      <a
        href="#admin-main"
        className="sr-only focus:not-sr-only focus:absolute focus:left-4 focus:top-4 focus:z-50 focus:rounded-lg focus:bg-white focus:px-3 focus:py-2 focus:text-sm focus:font-bold focus:text-slate-900"
      >
        Skip to content
      </a>
      <nav
        id="admin-nav"
        aria-label="Admin"
        className="z-30 self-start rounded-xl border border-slate-200 bg-white lg:sticky lg:top-20"
      >
        <AdminSidebar
          {...sidebar}
          onNavigate={
            onNavigate ??
            (() => {
              return confirmAdminLeave();
            })
          }
        />
      </nav>
      <main id="admin-main" className="min-w-0 flex flex-col gap-4 sm:gap-6">
        <h1
          id="admin-page-title"
          tabIndex={-1}
          className="text-2xl font-black text-slate-900 outline-none"
        >
          {title}
        </h1>
        {children}
      </main>
    </div>
  );
}

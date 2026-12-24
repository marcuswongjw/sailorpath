"use client";

import { adminJson } from "./adminFetch";

import { useState } from "react";
import { useQuery } from "@tanstack/react-query";
import { formatAdminAuditDetails, type JsonValue } from "@/lib/adminAuditDetails";

type Change = {
  id: string;
  createdAt: string;
  actorUserId: string | null;
  actorEmail: string | null;
  summary: string;
  action: string;
  source: string | null;
  details: JsonValue | null;
};

export function AdminUserChangesPanel({ isSuperadmin }: { isSuperadmin: boolean }) {
  const [days, setDays] = useState(30);
  const [emailInput, setEmailInput] = useState("");
  const [email, setEmail] = useState("");
  const [offset, setOffset] = useState(0);
  const query = useQuery({
    queryKey: ["admin", "user-changes", days, email, offset],
    enabled: isSuperadmin,
    queryFn: async ({ signal }) => {
      const params = new URLSearchParams({ days: String(days), email, offset: String(offset) });
      return adminJson<{ changes: Change[]; hasMore: boolean }>(
        `/api/admin/user-changes?${params}`, { signal });
    },
  });

  if (!isSuperadmin) return <p className="text-sm text-slate-700">User changes require superadmin access.</p>;

  return (
    <section className="space-y-4" aria-label="Registered user changes">
      <div className="rounded-xl border border-slate-200 bg-white p-5">
        <h2 className="text-lg font-bold text-slate-900">User changes</h2>
        <p className="mt-2 text-sm text-slate-600">Successful changes submitted by registered users, including account settings, sailor profiles, results, equipment and coaching records.</p>
        <p className="mt-2 text-xs text-slate-500">New tracking starts with this release. Previously logged profile edits and role acceptances are included. Activity details identify submitted fields and records; private note contents and credentials are omitted from new entries.</p>
      </div>

      <form className="flex flex-wrap items-end gap-3 rounded-xl border border-slate-200 bg-white p-4" onSubmit={(event) => {
        event.preventDefault();
        setEmail(emailInput.trim());
        setOffset(0);
      }}>
        <label className="text-sm font-medium text-slate-700">Period
          <select className="mt-1 block min-h-10 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-sm text-slate-900" value={days} onChange={(event) => { setDays(Number(event.target.value)); setOffset(0); }}>
            {[7, 30, 90].map((value) => <option key={value} value={value}>Last {value} days</option>)}
          </select>
        </label>
        <label className="text-sm font-medium text-slate-700">User email
          <input className="mt-1 block min-h-10 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-sm text-slate-900 placeholder:text-slate-400" type="search" maxLength={200} placeholder="All users" value={emailInput} onChange={(event) => setEmailInput(event.target.value)} />
        </label>
        <button type="submit" className="min-h-10 rounded-lg bg-harbour px-4 py-2 text-sm font-semibold text-white hover:bg-harbour-shadow">Filter</button>
        <button type="button" className="min-h-10 rounded-lg border border-slate-300 bg-white px-4 py-2 text-sm font-semibold text-slate-800 hover:bg-slate-50 disabled:opacity-50" disabled={query.isFetching} onClick={() => void query.refetch()}>Refresh</button>
      </form>

      <div aria-live="polite">
        {query.isFetching && <p className="text-sm text-slate-600">Loading changes…</p>}
        {query.error && <p role="alert" className="rounded-lg bg-rose-50 p-3 text-sm text-rose-800">{query.error.message}</p>}
        {!query.isFetching && !query.error && query.data?.changes.length === 0 && <p className="rounded-xl border border-slate-200 bg-white p-4 text-sm text-slate-600">No user changes in this period matching the filter.</p>}
      </div>
      <ul className="space-y-2">
        {(query.data?.changes ?? []).map((change) => (
          <li key={change.id} className="rounded-xl border border-slate-200 bg-white p-4">
            <p className="font-semibold text-slate-900">{change.summary}</p>
            <p className="mt-1 break-all text-sm text-slate-600">{change.actorEmail || change.actorUserId || "Unknown user"} · <time dateTime={change.createdAt}>{new Date(change.createdAt).toLocaleString()}</time></p>
            <details className="mt-2 text-xs text-slate-600">
              <summary className="cursor-pointer font-medium text-slate-700 hover:text-slate-900">Change details</summary>
              <p className="mt-2 break-all text-slate-500">{change.action} · {change.source}</p>
              <pre className="mt-2 max-h-80 overflow-auto rounded-lg bg-slate-50 p-3 font-mono text-slate-800 whitespace-pre-wrap break-all">{formatAdminAuditDetails(change.details) || "No additional details"}</pre>
            </details>
          </li>
        ))}
      </ul>
      <div className="flex items-center gap-3">
        <button type="button" className="min-h-10 rounded-lg border border-slate-300 bg-white px-4 py-2 text-sm font-semibold text-slate-800 hover:bg-slate-50 disabled:opacity-50" disabled={offset === 0 || query.isFetching} onClick={() => setOffset(Math.max(0, offset - 100))}>Previous</button>
        <span className="text-xs font-medium text-slate-600">Page {offset / 100 + 1}</span>
        <button type="button" className="min-h-10 rounded-lg border border-slate-300 bg-white px-4 py-2 text-sm font-semibold text-slate-800 hover:bg-slate-50 disabled:opacity-50" disabled={!query.data?.hasMore || query.isFetching} onClick={() => setOffset(offset + 100)}>Next</button>
      </div>
    </section>
  );
}

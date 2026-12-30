"use client";

import { SupportReplyComposer, type SupportDelivery } from "./SupportReplyComposer";
import { adminJson } from "./adminFetch";

import { useState } from "react";
import { useQuery, useQueryClient } from "@tanstack/react-query";
import { invalidateAdminSummaries } from "./invalidateAdminSummaries";
import { LifeBuoy, CheckCircle, Mail, Inbox } from "lucide-react";
import { useFeedback } from "@/components/ui/FeedbackProvider";
import { errorMessage } from "@/lib/errors";
import { AdminEmptyState } from "@/components/admin/AdminEmptyState";
import { adminQueryKeys } from "@/components/admin/adminQueryKeys";
import { AdminQueueStatus } from "@/components/admin/AdminQueueStatus";

type Msg = {
  id: string;
  email: string;
  name: string | null;
  topic: string | null;
  body: string;
  pageUrl: string | null;
  status: string;
  createdAt: string;
  deliveries?: SupportDelivery[];
};

export function SupportInboxPanel({ isSuperadmin }: { isSuperadmin: boolean }) {
  const { toast } = useFeedback();
  const queryClient = useQueryClient();
  const [filter, setFilter] = useState<"new" | "read" | "all" | "resolved">("new");

  const messagesQuery = useQuery({
    queryKey: adminQueryKeys.support(filter),
    enabled: isSuperadmin,
    queryFn: async ({ signal }) => {
      const q =
        filter === "all" ? "" : `?status=${filter}`;
      const data = await adminJson<{ messages?: Msg[] }>(`/api/support${q}`, { signal });
      return data.messages || [];
    },
  });
  const messages = messagesQuery.data ?? [];
  const loading = messagesQuery.isFetching;
  const error =
    messagesQuery.error instanceof Error ? messagesQuery.error.message : null;

  const setStatus = async (id: string, status: string) => {
    if (!isSuperadmin) return;
    try {
      const res = await fetch("/api/support", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ id, status }),
      });
      const data = await res.json();
      if (!res.ok) throw new Error(data.error || "Update failed");
      void queryClient.invalidateQueries({ queryKey: ["admin", "support"] });
      invalidateAdminSummaries(queryClient);
    } catch (e: unknown) {
      toast.error(errorMessage(e, "Failed"));
    }
  };

  const markOpened = (message: Msg) => {
    if (message.status === "new") void setStatus(message.id, "read");
  };

  return (
    <div className="w-full min-w-0 space-y-4">
      <div className="glass-panel rounded-2xl border border-white/5 p-5 w-full">
        <h3 className="text-sm font-bold text-white flex items-center gap-2 uppercase tracking-wider">
          <LifeBuoy className="h-4 w-4 text-orange-500" />
          Support inbox
        </h3>
        <p className="text-xs text-slate-500 mt-1">
          Review requests, send replies and check email history, then mark resolved.
        </p>
      </div>

      <div className="flex flex-wrap gap-2">
        {(["new", "read", "resolved", "all"] as const).map((f) => (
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
            {f}
          </button>
        ))}
      </div>

      <AdminQueueStatus
        loading={messagesQuery.isPending}
        error={error}
        onRetry={() => void messagesQuery.refetch()}
        label="support messages"
      />

      <div className="space-y-3 w-full">
        {messages.map((m) => (
          <div
            key={m.id}
            className="glass-card rounded-xl border border-white/5 p-4 w-full space-y-2"
            onClick={() => markOpened(m)}
          >
            <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-2">
              <div className="min-w-0">
                <a
                  href={`mailto:${m.email}`}
                  className="inline-flex items-center gap-1.5 text-sm font-bold text-orange-300 hover:text-orange-200 break-all"
                >
                  <Mail className="h-3.5 w-3.5 shrink-0" />
                  {m.email}
                </a>
                {m.name && (
                  <p className="text-[13px] text-slate-500 mt-0.5">{m.name}</p>
                )}
                <p className="text-[13px] text-slate-600 font-mono mt-1">
                  {m.topic || "other"} ·{" "}
                  {m.createdAt ? new Date(m.createdAt).toLocaleString("en-SG", { timeZone: "Asia/Singapore" }) : ""}
                </p>
              </div>
              <span
                className={`self-start rounded-full px-2 py-0.5 text-[12px] font-black uppercase ${
                  m.status === "new"
                    ? "bg-amber-500/15 text-amber-800 border border-amber-500/25"
                    : m.status === "resolved"
                      ? "bg-emerald-500/15 text-emerald-300 border border-emerald-500/25"
                      : "bg-white/5 text-slate-400"
                }`}
              >
                {m.status}
              </span>
            </div>
            <p className="text-xs text-slate-300 whitespace-pre-wrap leading-relaxed">
              {m.body}
            </p>
            {m.pageUrl && (
              <p className="text-[13px] text-slate-600 truncate">
                From: {m.pageUrl}
              </p>
            )}
            {isSuperadmin && <SupportReplyComposer messageId={m.id} email={m.email} deliveries={m.deliveries} onStart={() => markOpened(m)} onUpdate={(sent) => {
              if (sent) {
                toast.success("Reply accepted by the email service.");
                markOpened(m);
              }
              void queryClient.invalidateQueries({ queryKey: ["admin", "support"] });
              invalidateAdminSummaries(queryClient);
            }} />}
            {m.status === "new" && isSuperadmin && (
              <button
                type="button"
                onClick={(event) => {
                  event.stopPropagation();
                  void setStatus(m.id, "read");
                }}
                className="inline-flex items-center gap-1 rounded-full border border-slate-300 bg-white px-3 py-1.5 text-[15px] font-bold text-slate-800"
              >
                Mark read
              </button>
            )}
            {m.status !== "resolved" && isSuperadmin && (
              <button
                type="button"
                onClick={(event) => {
                  event.stopPropagation();
                  void setStatus(m.id, "resolved");
                }}
                className="inline-flex items-center gap-1 rounded-full bg-emerald-600/90 px-3 py-1.5 text-[15px] font-bold text-white"
              >
                <CheckCircle className="h-3.5 w-3.5" />
                Mark resolved
              </button>
            )}
          </div>
        ))}
        {!loading && messages.length === 0 && (
          <AdminEmptyState
            icon={Inbox}
            title={
              filter === "new"
                ? "Inbox zero"
                : filter === "resolved"
                  ? "No resolved messages"
                  : "No support messages"
            }
            description="New help requests from the site land here for triage."
          />
        )}
      </div>
    </div>
  );
}

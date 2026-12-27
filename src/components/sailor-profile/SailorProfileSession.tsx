"use client";

import { useEffect, useState } from "react";
import { useSearchParams } from "next/navigation";
import { SailorProfileView } from "@/components/SailorProfileView";
import { useAccount } from "@/components/AccountProvider";
import type { SailorProfileViewProps } from "@/components/sailor-profile/types";

export function SailorProfileSession({
  handle,
  publicView,
}: {
  handle: string;
  publicView: SailorProfileViewProps;
}) {
  const { email, ready } = useAccount();
  const searchParams = useSearchParams();
  const queryKey = searchParams.toString();
  const [sessionView, setSessionView] = useState<SailorProfileViewProps | null>(null);

  useEffect(() => {
    if (!ready || !email) return;
    const params = new URLSearchParams();
    if (searchParams.get("edit") === "1") params.set("edit", "1");
    if (searchParams.get("claim") === "1") params.set("claim", "1");
    const ref = searchParams.get("ref");
    if (ref) params.set("ref", ref);
    const query = params.size ? `?${params.toString()}` : "";
    let cancelled = false;
    fetch(`/api/sailors/${encodeURIComponent(handle)}/profile-session${query}`, {
      cache: "no-store",
      credentials: "include",
    })
      .then(async (response) => {
        if (!response.ok) return null;
        return response.json() as Promise<{ view?: SailorProfileViewProps }>;
      })
      .then((payload) => {
        if (!cancelled && payload?.view) setSessionView(payload.view);
      })
      .catch(() => {
        // Stay on the public projection if the private session cannot be verified.
      });
    return () => {
      cancelled = true;
    };
  }, [email, handle, queryKey, ready, searchParams]);

  return <SailorProfileView {...(sessionView || publicView)} />;
}

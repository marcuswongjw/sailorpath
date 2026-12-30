import { headers } from "next/headers";
import { notFound, redirect } from "next/navigation";
import { AdminMetricsGuide } from "@/components/admin/AdminMetricsGuide";
import { AdminSignInGate } from "@/components/admin/AdminSignInGate";
import { getAuthContext } from "@/lib/auth";
import {
  adminLoginOrigin,
  adminReturnUrl,
  isAdminHost,
} from "@/lib/adminHost";

export const dynamic = "force-dynamic";

export const metadata = {
  title: "Metric definitions",
  description:
    "Playbook of KPIs SailorPath should track — definitions and why they matter.",
};

export default async function AdminMetricsPage() {
  const host = (await headers()).get("host") || "";

  if (
    host.includes("sailorpath.com") &&
    !host.includes("admin.sailorpath.com")
  ) {
    redirect("https://admin.sailorpath.com/admin/metrics");
  }

  if (!isAdminHost(host)) notFound();

  let ctx: Awaited<ReturnType<typeof getAuthContext>>;
  try {
    ctx = await getAuthContext();
  } catch (error) {
    console.error("[admin/metrics] Temporary error verifying admin session", error);
    return (
      <AdminSignInGate
        reason="unavailable"
        nextUrl={adminReturnUrl(host, "/admin/metrics")}
        siteOrigin={adminLoginOrigin(host)}
      />
    );
  }
  if (!ctx) {
    return (
      <AdminSignInGate
        reason="unsigned"
        nextUrl={adminReturnUrl(host, "/admin/metrics")}
        siteOrigin={adminLoginOrigin(host)}
      />
    );
  }
  if (ctx.role !== "superadmin") {
    return (
      <AdminSignInGate
        reason="forbidden"
        nextUrl={adminReturnUrl(host, "/admin/metrics")}
        siteOrigin={adminLoginOrigin(host)}
      />
    );
  }

  return <AdminMetricsGuide />;
}

import { headers } from "next/headers";
import { notFound, redirect } from "next/navigation";
import { AdminBroadcastClient } from "@/components/admin/AdminBroadcastClient";
import { AdminSignInGate } from "@/components/admin/AdminSignInGate";
import { getAuthContext } from "@/lib/auth";
import { adminLoginOrigin, adminReturnUrl, isAdminHost } from "@/lib/adminHost";

export const dynamic = "force-dynamic";

export const metadata = {
  title: "Broadcast",
};

export default async function AdminBroadcastPage() {
  const host = (await headers()).get("host") || "";
  if (host.includes("sailorpath.com") && !host.includes("admin.sailorpath.com")) {
    redirect("https://admin.sailorpath.com/admin/messages/broadcast");
  }
  if (!isAdminHost(host)) notFound();

  const gate = (reason: "unavailable" | "unsigned" | "forbidden") => (
    <AdminSignInGate
      reason={reason}
      nextUrl={adminReturnUrl(host, "/admin/messages/broadcast")}
      siteOrigin={adminLoginOrigin(host)}
    />
  );

  let auth: Awaited<ReturnType<typeof getAuthContext>>;
  try {
    auth = await getAuthContext();
  } catch (error) {
    console.error("[admin/messages/broadcast] Temporary error verifying admin session", error);
    return gate("unavailable");
  }
  if (!auth) return gate("unsigned");
  if (auth.role !== "superadmin") return gate("forbidden");

  return <AdminBroadcastClient />;
}

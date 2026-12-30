import { headers } from "next/headers";
import { notFound, redirect } from "next/navigation";
import { AdminMessagesClient } from "@/components/admin/AdminMessagesClient";
import { AdminSignInGate } from "@/components/admin/AdminSignInGate";
import { getAuthContext } from "@/lib/auth";
import { adminLoginOrigin, adminReturnUrl, isAdminHost } from "@/lib/adminHost";

export const dynamic = "force-dynamic";

export const metadata = {
  title: "Messages",
};

export default async function AdminMessagesPage() {
  const host = (await headers()).get("host") || "";
  if (host.includes("sailorpath.com") && !host.includes("admin.sailorpath.com")) {
    redirect("https://admin.sailorpath.com/admin/messages");
  }
  if (!isAdminHost(host)) notFound();

  const gate = (reason: "unavailable" | "unsigned" | "forbidden") => (
    <AdminSignInGate
      reason={reason}
      nextUrl={adminReturnUrl(host, "/admin/messages")}
      siteOrigin={adminLoginOrigin(host)}
    />
  );

  let auth: Awaited<ReturnType<typeof getAuthContext>>;
  try {
    auth = await getAuthContext();
  } catch (error) {
    console.error("[admin/messages] Temporary error verifying admin session", error);
    return gate("unavailable");
  }
  if (!auth) return gate("unsigned");
  if (auth.role !== "superadmin") return gate("forbidden");

  return <AdminMessagesClient />;
}

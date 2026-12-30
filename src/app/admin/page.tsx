import { headers } from "next/headers";
import { notFound, redirect } from "next/navigation";
import { AdminDashboard } from "@/components/AdminDashboard";
import { AdminSignInGate } from "@/components/admin/AdminSignInGate";
import { ErrorBoundary } from "@/components/ErrorBoundary";
import { getAuthContext } from "@/lib/auth";
import {
  adminLoginOrigin,
  adminReturnUrl,
  isAdminHost,
} from "@/lib/adminHost";
import { searchParamsToQuery } from "@/lib/adminReturnPath";

export const dynamic = "force-dynamic";

export const metadata = {
  title: "Today",
};

export default async function AdminPage({
  searchParams,
}: {
  searchParams: Promise<{ [key: string]: string | string[] | undefined }>;
}) {
  const host = (await headers()).get("host") || "";
  const returnPath = `/${searchParamsToQuery(await searchParams)}`;

  // If accessed directly on public sailorpath.com domain, redirect to canonical admin subdomain
  if (
    host.includes("sailorpath.com") &&
    !host.includes("admin.sailorpath.com")
  ) {
    redirect(`https://admin.sailorpath.com${returnPath}`);
  }

  if (!isAdminHost(host)) notFound();

  // Don't serialize admin data before auth — client dashboard fetches after gate.
  let ctx: Awaited<ReturnType<typeof getAuthContext>>;
  try {
    ctx = await getAuthContext();
  } catch (error) {
    console.error("[admin/page] Temporary error verifying admin session", error);
    return (
      <AdminSignInGate
        reason="unavailable"
        nextUrl={adminReturnUrl(host, returnPath)}
        siteOrigin={adminLoginOrigin(host)}
      />
    );
  }
  if (!ctx) {
    return (
      <AdminSignInGate
        reason="unsigned"
        nextUrl={adminReturnUrl(host, returnPath)}
        siteOrigin={adminLoginOrigin(host)}
      />
    );
  }
  if (ctx.role !== "superadmin") {
    return (
      <AdminSignInGate
        reason="forbidden"
        nextUrl={adminReturnUrl(host, returnPath)}
        siteOrigin={adminLoginOrigin(host)}
      />
    );
  }

  return (
    <ErrorBoundary>
      <AdminDashboard
        initialAuth={{ id: ctx.userId, email: ctx.email, role: ctx.role }}
      />
    </ErrorBoundary>
  );
}

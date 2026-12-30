import { desc } from "drizzle-orm";
import { headers } from "next/headers";
import { notFound, redirect } from "next/navigation";
import { AdminNewsWorkflow, type AdminNewsWorkflowArticle } from "@/components/admin/AdminNewsWorkflow";
import { AdminSignInGate } from "@/components/admin/AdminSignInGate";
import { db, withDatabaseRetry } from "@/db";
import { newsArticles } from "@/db/schema";
import { getAuthContext } from "@/lib/auth";
import { adminLoginOrigin, adminReturnUrl, isAdminHost } from "@/lib/adminHost";

export const dynamic = "force-dynamic";

export const metadata = {
  title: "Editorial",
};

export default async function AdminNewsPage({
  searchParams,
}: {
  searchParams: Promise<{ article?: string; error?: string; saved?: string }>;
}) {
  const host = (await headers()).get("host") || "";
  const params = await searchParams;
  const articleQuery = params.article
    ? `?article=${encodeURIComponent(params.article)}`
    : "";
  const returnPath = `/admin/news${articleQuery}`;
  if (host.includes("sailorpath.com") && !host.includes("admin.sailorpath.com")) redirect(`https://admin.sailorpath.com${returnPath}`);
  if (!isAdminHost(host)) notFound();
  let auth: Awaited<ReturnType<typeof getAuthContext>>;
  try {
    auth = await getAuthContext();
  } catch (error) {
    console.error("[admin/news] Temporary error verifying admin session", error);
    return <AdminSignInGate reason="unavailable" nextUrl={adminReturnUrl(host, returnPath)} siteOrigin={adminLoginOrigin(host)} />;
  }
  if (!auth) return <AdminSignInGate reason="unsigned" nextUrl={adminReturnUrl(host, returnPath)} siteOrigin={adminLoginOrigin(host)} />;
  if (auth.role !== "superadmin") return <AdminSignInGate reason="forbidden" nextUrl={adminReturnUrl(host, returnPath)} siteOrigin={adminLoginOrigin(host)} />;

  const { article: selectedId, error: queryError, saved: querySaved } = params;

  let articles: AdminNewsWorkflowArticle[] = [];
  let loadError: string | null = null;
  try {
    const rows = await withDatabaseRetry(
      () =>
        db
          .select({
            id: newsArticles.id,
            slug: newsArticles.slug,
            status: newsArticles.status,
            kind: newsArticles.kind,
            title: newsArticles.title,
            summary: newsArticles.summary,
            body: newsArticles.body,
            authorDisplayName: newsArticles.authorDisplayName,
            relatedClass: newsArticles.relatedClass,
            relatedRegion: newsArticles.relatedRegion,
            sourceUrl: newsArticles.sourceUrl,
            sourceLabel: newsArticles.sourceLabel,
            tags: newsArticles.tags,
            updatedAt: newsArticles.updatedAt,
            publishedAt: newsArticles.publishedAt,
          })
          .from(newsArticles)
          .orderBy(desc(newsArticles.updatedAt))
          .limit(100),
      { label: "admin.news.page" }
    );
    articles = rows.map((row) => ({
        ...row,
        tags: Array.isArray(row.tags) ? row.tags.filter((tag): tag is string => typeof tag === "string") : [],
      }));
  } catch (error) {
    console.error("[admin/news] Failed to load editorial articles from database", error);
    loadError = "Database connection was temporarily unavailable. Please try again.";
  }

  const selected =
    selectedId === "new"
      ? null
      : selectedId
        ? (articles.find((article) => article.id === selectedId) ?? null)
        : (articles.find((article) => article.status === "draft") ?? null);

  return (
    <AdminNewsWorkflow
      articles={articles}
      selected={selected}
      errorMessage={queryError ?? loadError}
      savedMessage={querySaved ?? null}
    />
  );
}

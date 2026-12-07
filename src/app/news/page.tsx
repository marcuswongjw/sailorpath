import type { Metadata } from "next";
import Link from "next/link";
import { formatNewsDate, listPublishedNews } from "@/lib/news";
import { NewsFeedClient } from "@/components/NewsFeedClient";

export const metadata: Metadata = {
  title: "SailorPath updates | SailorPath",
  description: "Release notes, result coverage and public-data updates from SailorPath.",
};

export default async function NewsPage() {
  const updates = await listPublishedNews();
  const feedItems = updates.map((u) => ({
    ...u,
    formattedDate: formatNewsDate(u.publishedAt),
  }));

  return (
    <main className="mx-auto max-w-6xl space-y-8 px-4 py-10 sm:px-6 sm:py-14">
      <header className="max-w-2xl space-y-3">
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">SailorPath updates</p>
        <h1 className="text-3xl font-black tracking-tight text-harbour-shadow sm:text-4xl">What&apos;s new</h1>
        <p className="text-base leading-7 text-slate-soft">The latest sailing results, class news and updates from SailorPath.</p>
      </header>

      <NewsFeedClient updates={feedItems} />

      <p className="border-t border-cool-veil pt-6 text-sm text-slate-soft">
        Browse <Link href="/results" className="font-semibold text-harbour hover:underline">published scorecards</Link> or visit the <Link href="/calendar" className="font-semibold text-harbour hover:underline">regatta calendar</Link>.
      </p>
    </main>
  );
}

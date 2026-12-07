"use client";

import { useMemo, useState } from "react";
import Image from "next/image";
import Link from "next/link";
import type { PublishedNewsArticle } from "@/lib/news";

export type NewsFeedItem = PublishedNewsArticle & {
  formattedDate: string;
};

const KIND_LABELS: Record<PublishedNewsArticle["kind"], string> = {
  result_report: "Results",
  correction: "Correction",
  class_announcement: "Class news",
  product_update: "SailorPath news",
  partner_update: "Partners",
};

const KIND_ORDER: PublishedNewsArticle["kind"][] = [
  "result_report",
  "class_announcement",
  "product_update",
  "correction",
  "partner_update",
];

function UpdateCard({
  update,
  featured = false,
}: {
  update: NewsFeedItem;
  featured?: boolean;
}) {
  return (
    <article
      className={`overflow-hidden rounded-2xl border border-cool-veil bg-warm-white shadow-xs ${
        featured && update.imageUrl ? "sm:grid sm:grid-cols-2" : "flex h-full flex-col"
      }`}
    >
      {update.imageUrl ? (
        <figure className={`min-w-0 bg-sailcloth ${featured ? "sm:flex sm:flex-col" : ""}`}>
          <Link
            href={`/news/${update.slug}`}
            aria-label={`Read ${update.title}`}
            className={`block overflow-hidden ${featured ? "sm:flex-1" : ""}`}
          >
            <Image
              src={update.imageUrl}
              alt={update.imageAlt || update.title}
              width={800}
              height={534}
              unoptimized
              className={`aspect-[16/9] w-full ${
                update.imageUrl.startsWith("/news/ui-") ? "object-contain" : "object-cover"
              } ${featured ? "sm:h-full sm:min-h-64" : ""}`}
            />
          </Link>
          {update.imageCaption || update.imageCredit ? (
            <figcaption className="border-t border-cool-veil px-4 py-2 text-[11px] leading-4 text-slate-soft">
              {update.imageCaption ? <span>{update.imageCaption} </span> : null}
              {update.imageCreditUrl ? (
                <a
                  href={update.imageCreditUrl}
                  target="_blank"
                  rel="noreferrer"
                  className="hover:text-harbour hover:underline"
                >
                  {update.imageCredit}
                </a>
              ) : (
                update.imageCredit
              )}
            </figcaption>
          ) : null}
        </figure>
      ) : null}
      <div
        className={`flex min-w-0 flex-1 flex-col p-5 ${
          featured ? "sm:justify-center sm:p-8" : "sm:p-6"
        }`}
      >
        <div className="flex flex-wrap items-center gap-x-2 gap-y-1 text-xs font-semibold text-slate-soft">
          {featured && (
            <span className="rounded-full bg-aqua-mist px-2.5 py-1 font-bold text-harbour">
              Latest update
            </span>
          )}
          <time dateTime={update.publishedAt}>{update.formattedDate}</time>
          <span aria-hidden="true">·</span>
          <span>{KIND_LABELS[update.kind]}</span>
          {update.relatedRegion ? (
            <>
              <span aria-hidden="true">·</span>
              <span>{update.relatedRegion}</span>
            </>
          ) : null}
          {update.relatedClass ? (
            <>
              <span aria-hidden="true">·</span>
              <span>{update.relatedClass}</span>
            </>
          ) : null}
        </div>
        <h2
          className={`mt-3 font-bold tracking-tight text-harbour-shadow ${
            featured ? "text-2xl sm:text-3xl" : "text-xl"
          }`}
        >
          <Link
            href={`/news/${update.slug}`}
            className="hover:text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-harbour"
          >
            {update.title}
          </Link>
        </h2>
        <p className="mt-3 text-sm leading-6 text-charcoal">{update.summary}</p>
        <Link
          href={`/news/${update.slug}`}
          aria-label={`Read ${update.title}`}
          className="mt-4 inline-flex self-start text-sm font-bold text-harbour hover:underline focus-visible:outline-2 focus-visible:outline-harbour"
        >
          Read update{" "}
          <span aria-hidden="true" className="ml-1">
            →
          </span>
        </Link>
      </div>
    </article>
  );
}

export function NewsFeedClient({ updates }: { updates: NewsFeedItem[] }) {
  const [selectedKind, setSelectedKind] = useState<
    "all" | PublishedNewsArticle["kind"]
  >("all");

  const kindCounts = useMemo(() => {
    const counts = new Map<PublishedNewsArticle["kind"], number>();
    for (const u of updates) {
      counts.set(u.kind, (counts.get(u.kind) ?? 0) + 1);
    }
    return counts;
  }, [updates]);

  const availableKinds = useMemo(
    () => KIND_ORDER.filter((k) => (kindCounts.get(k) ?? 0) > 0),
    [kindCounts]
  );

  const filtered = useMemo(
    () =>
      selectedKind === "all"
        ? updates
        : updates.filter((u) => u.kind === selectedKind),
    [updates, selectedKind]
  );

  const [latest, ...earlier] = filtered;

  return (
    <div className="space-y-6">
      {availableKinds.length > 1 && (
        <div
          className="flex flex-wrap items-center gap-2"
          role="group"
          aria-label="Filter updates by category"
        >
          <button
            type="button"
            onClick={() => setSelectedKind("all")}
            className={`min-h-10 rounded-full border px-3.5 py-1.5 text-xs font-bold transition-colors cursor-pointer touch-manipulation ${
              selectedKind === "all"
                ? "border-harbour bg-harbour text-white"
                : "border-cool-veil bg-warm-white text-harbour-shadow hover:bg-aqua-mist"
            }`}
          >
            All ({updates.length})
          </button>
          {availableKinds.map((kind) => (
            <button
              key={kind}
              type="button"
              onClick={() => setSelectedKind(kind)}
              className={`min-h-10 rounded-full border px-3.5 py-1.5 text-xs font-bold transition-colors cursor-pointer touch-manipulation ${
                selectedKind === kind
                  ? "border-harbour bg-harbour text-white"
                  : "border-cool-veil bg-warm-white text-harbour-shadow hover:bg-aqua-mist"
              }`}
            >
              {KIND_LABELS[kind]} ({kindCounts.get(kind) ?? 0})
            </button>
          ))}
        </div>
      )}

      {latest ? (
        <section aria-label="Updates" className="space-y-8">
          <UpdateCard update={latest} featured />
          {earlier.length > 0 && (
            <div className="space-y-4">
              <h2 className="text-xl font-bold text-harbour-shadow">More updates</h2>
              <div className="grid gap-4 sm:grid-cols-2">
                {earlier.map((update) => (
                  <UpdateCard key={update.slug} update={update} />
                ))}
              </div>
            </div>
          )}
        </section>
      ) : (
        <section className="rounded-2xl border border-cool-veil bg-warm-white p-6 text-sm leading-6 text-slate-soft">
          Published SailorPath updates will appear here.
        </section>
      )}
    </div>
  );
}

import Link from "next/link";
import { Search, UserPlus, Link2 } from "lucide-react";
import type { Metadata } from "next";
import { ClaimProfileSearch } from "@/components/ClaimProfileSearch";
import { normalizeClaimRef } from "@/lib/claimJourney";
import { CLAIM_GUIDE_FAQS, CLAIM_GUIDE_SLUG } from "@/lib/claimGuide";

export const metadata: Metadata = {
  title: "Claim a sailor profile | SailorPath",
  description: "Find an existing public sailor profile and submit a claim for review. An approved claim enables verified profile management and privacy controls.",
};

export const dynamic = "force-dynamic";

export default async function ClaimProfilePage({ searchParams }: {
  searchParams: Promise<{ ref?: string | string[] }>;
}) {
  // Repeated refs are ambiguous; only a single campaign string is preserved.
  const claimRef = normalizeClaimRef((await searchParams).ref);
  const returnPath = claimRef ? `/claim-profile?ref=${encodeURIComponent(claimRef)}` : "/claim-profile";
  const loginPath = `/login?next=${encodeURIComponent(returnPath)}`;

  return (
    <div className="mx-auto max-w-lg px-4 py-12 sm:py-16 space-y-8 text-charcoal">
      <div className="text-center space-y-3">
        <p className="text-xs font-bold uppercase tracking-[0.16em] text-harbour">
          Profile verification
        </p>
        <h1 className="text-2xl sm:text-3xl font-black text-harbour-shadow tracking-tight">
          Claim your sailor profile
        </h1>
        <p className="text-sm text-slate-soft leading-relaxed">
          Find your public competition profile and submit a claim as the sailor
          or parent/guardian. An approved claim enables verified management of
          the matched public sailor profile and its privacy controls.
        </p>
      </div>

      <ol className="space-y-4">
        <li className="rounded-2xl border border-cool-veil bg-warm-white p-5 shadow-xs flex gap-3.5">
          <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-aqua-mist text-harbour text-xs font-black">
            1
          </span>
          <div className="w-full min-w-0">
            <p className="text-sm font-bold text-harbour-shadow flex items-center gap-2">
              <Search className="h-4 w-4 text-harbour" aria-hidden="true" />
              Find your profile
            </p>
            <p className="text-xs text-slate-soft mt-1 leading-relaxed">
              Search by sailor name or sail number right here, or browse the
              public directory. Check that the results belong to the sailor
              you’re eligible to claim before submitting a request.
            </p>
            <ClaimProfileSearch claimRef={claimRef} />
            <Link
              href="/sailors"
              className="mt-3 inline-flex text-xs font-semibold text-harbour hover:underline"
            >
              Browse full sailor directory →
            </Link>
          </div>
        </li>
        <li className="rounded-2xl border border-cool-veil bg-warm-white p-5 shadow-xs flex gap-3.5">
          <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-aqua-mist text-harbour text-xs font-black">
            2
          </span>
          <div>
            <p className="text-sm font-bold text-harbour-shadow flex items-center gap-2">
              <UserPlus className="h-4 w-4 text-harbour" aria-hidden="true" />
              Sign in or create an account
            </p>
            <p className="text-xs text-slate-soft mt-1 leading-relaxed">
              Sign in to submit a claim for review. Creating an account does
              not create or claim a public sailor profile.
            </p>
            <div className="mt-3 flex flex-wrap gap-2">
              <Link
                href={loginPath}
                className="sp-btn-primary inline-flex px-4 py-2 text-sm font-semibold"
              >
                Log in or sign up
              </Link>
            </div>
          </div>
        </li>
        <li className="rounded-2xl border border-cool-veil bg-warm-white p-5 shadow-xs flex gap-3.5">
          <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-aqua-mist text-harbour text-xs font-black">
            3
          </span>
          <div>
            <p className="text-sm font-bold text-harbour-shadow flex items-center gap-2">
              <Link2 className="h-4 w-4 text-harbour" aria-hidden="true" />
              Submit your claim for review
            </p>
            <p className="text-xs text-slate-soft mt-1 leading-relaxed">
              On the sailor profile page, select{" "}
              <strong className="text-charcoal">Claim this profile</strong> and
              choose <strong className="text-charcoal">Parent</strong> or{" "}
              <strong className="text-charcoal">Sailor</strong>. Once reviewed
              and approved, you can manage the matched public profile and its
              privacy controls in your{" "}
              <Link
                href="/account/parent"
                className="text-harbour font-semibold hover:underline"
              >
                Sailing workspace
              </Link>
              .
            </p>
          </div>
        </li>
      </ol>

      <aside className="rounded-2xl border border-cool-veil bg-sailcloth/40 p-5 space-y-2">
        <h2 className="text-sm font-bold text-harbour-shadow">Looking for your private logbook?</h2>
        <p className="text-xs text-slate-soft leading-relaxed">
          Your private logbook is owned by your account. Sign in to use it;
          no profile claim is needed. Claiming a public profile does not grant
          access to another account’s private logbook.
        </p>
        <Link href="/logbook" className="inline-flex text-xs font-semibold text-harbour hover:underline">
          Open my private logbook →
        </Link>
      </aside>

      <section aria-labelledby="claim-faq-heading" className="rounded-2xl border border-cool-veil bg-warm-white p-5 space-y-4">
        <h2 id="claim-faq-heading" className="text-base font-bold text-harbour-shadow">Profile claim questions</h2>
        <dl className="space-y-4 text-sm">
          {CLAIM_GUIDE_FAQS.map(({ question, answer }) => (
            <div key={question}>
              <dt className="font-semibold text-harbour-shadow">{question}</dt>
              <dd className="mt-1 text-xs leading-relaxed text-slate-soft">{answer}</dd>
            </div>
          ))}
        </dl>
        <Link href={`/news/${CLAIM_GUIDE_SLUG}`} className="inline-flex text-xs font-semibold text-harbour hover:underline">
          Read the step-by-step claim guide →
        </Link>
      </section>

      <p className="text-center text-[13px] text-slate-soft">
        <Link href="/" className="font-semibold text-harbour hover:underline">
          ← Home
        </Link>
        {" · "}
        <Link href="/sample" className="font-semibold text-harbour hover:underline">
          Explore sample profile
        </Link>
        {" · "}
        <Link href="/demo/parent" className="font-semibold text-harbour hover:underline">
          Try parent demo
        </Link>
      </p>
    </div>
  );
}

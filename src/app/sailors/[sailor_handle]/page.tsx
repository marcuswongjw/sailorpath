import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { DbOffline } from "@/components/DbOffline";
import { ErrorBoundary } from "@/components/ErrorBoundary";
import { JsonLd } from "@/components/JsonLd";
import { SailorProfileSession } from "@/components/sailor-profile/SailorProfileSession";
import { loadShareSailor, loadShareSailorResults } from "@/lib/publicShareData";
import { profilePageJsonLd, sailorShareModel, shareMetadata } from "@/lib/publicSeo";
import { DbUnavailableError } from "@/db";
import { toPublicSailorProps } from "@/lib/publicSailor";
import { formatSailNumber } from "@/lib/countries";
import { disciplineLabel, isBoardDiscipline, openingProfileClass } from "@/lib/boardProfile";
import { isProfileIlcaClass } from "@/lib/profileClasses";
import { buildSailorProfileView } from "@/lib/sailorProfileView";

export const revalidate = 3600;

export async function generateMetadata({
  params,
}: {
  params: Promise<{ sailor_handle: string }>;
}): Promise<Metadata> {
  const { sailor_handle } = await params;
  try {
    const sailor = await loadShareSailor(sailor_handle);
    if (!sailor) {
      return shareMetadata({
        title: "Sailor not found | SailorPath",
        description: "This SailorPath profile is not available.",
        canonicalPath: `/sailors/${encodeURIComponent(sailor_handle)}`,
        index: false,
      });
    }
    const results = await loadShareSailorResults(sailor.id).catch(() => []);
    const publicSailor = toPublicSailorProps(sailor, { canSeePrivate: false });
    const openingClass = openingProfileClass(results, sailor);
    const share = sailorShareModel({
      name: publicSailor.name,
      handle: publicSailor.handle,
      nationality: publicSailor.nationality,
      club: publicSailor.club,
      boatClass: disciplineLabel(openingClass),
      results: results.map((result) => ({
        regattaName: result.regattaName,
        regattaDate: result.regattaDate,
        boatClass: result.boatClass,
        rank: result.rank,
        isDns: result.isDns,
      })),
    });
    return shareMetadata({
      title: share.title,
      description: share.summary,
      canonicalPath: share.path,
    });
  } catch {
    return {
      title: "Sailor profile | SailorPath",
      description: "Sailor profiles and published sailing results on SailorPath.",
    };
  }
}

export default async function SailorProfilePage({
  params,
}: {
  params: Promise<{ sailor_handle: string }>;
}) {
  const { sailor_handle } = await params;
  let sailor;
  try {
    sailor = await loadShareSailor(sailor_handle);
  } catch (error) {
    return <DbOffline message={error instanceof DbUnavailableError ? error.message : "DB error"} />;
  }
  if (!sailor) notFound();

  const publicSailor = toPublicSailorProps(sailor, { canSeePrivate: false });
  const skeletonResults = await loadShareSailorResults(sailor.id).catch(() => []);
  const openingClass = openingProfileClass(skeletonResults, sailor);
  const skeletonSail = isProfileIlcaClass(openingClass)
    ? (publicSailor.sailNumberIlca4 ? `ILCA ${publicSailor.sailNumberIlca4}` : null)
    : isBoardDiscipline(openingClass)
      ? (publicSailor.boardNumber && publicSailor.boardNumber !== "0" ? `Board ${publicSailor.boardNumber}` : null)
      : (publicSailor.sailNumber
        ? `Sail ${formatSailNumber(publicSailor.sailNumber, publicSailor.nationality) || publicSailor.sailNumber}`
        : null);

  return (
    <Suspense key={sailor.id} fallback={
      <div className="mx-auto max-w-5xl px-3 sm:px-6 py-6 sm:py-10 w-full space-y-5 bg-sailcloth text-charcoal">
        <section aria-label="Sailor profile" className="rounded-2xl border border-harbour/15 bg-warm-white p-6 sm:p-8 shadow-sm">
          <p className="text-xs font-bold uppercase tracking-wider text-harbour">Sailor profile</p>
          <h1 className="mt-2 text-3xl font-black text-harbour-shadow">{publicSailor.name}</h1>
          <p className="mt-3 text-sm text-slate-soft">
            {[publicSailor.nationality, publicSailor.club, publicSailor.school].filter(Boolean).join(" · ")}
          </p>
          {skeletonSail && (
            <p className="mt-2 text-sm font-semibold">{skeletonSail}</p>
          )}
          {publicSailor.bio && <p className="mt-4 whitespace-pre-line text-sm">{publicSailor.bio}</p>}
        </section>
        <section aria-busy="true" aria-label="Results and rankings" className="rounded-2xl border border-harbour/15 bg-warm-white p-6">
          <p role="status" className="text-sm text-slate-soft">Loading results and rankings…</p>
          <div aria-hidden="true" className="mt-4 h-40 animate-pulse rounded-xl bg-harbour/5" />
        </section>
      </div>
    }>
      <SailorPublicProfileDetails sailor_handle={sailor_handle} initialSailor={sailor} />
    </Suspense>
  );
}

async function SailorPublicProfileDetails({
  sailor_handle,
  initialSailor,
}: {
  sailor_handle: string;
  initialSailor: NonNullable<Awaited<ReturnType<typeof loadShareSailor>>>;
}) {
  let view;
  let share;
  try {
    const results = await loadShareSailorResults(initialSailor.id);
    view = await buildSailorProfileView({
      sailor: initialSailor,
      results,
      canSeePrivate: false,
      canClaim: false,
      isOwner: false,
      isLoggedIn: false,
    });
    const seoSailor = toPublicSailorProps(initialSailor, { canSeePrivate: false });
    share = sailorShareModel({
      name: seoSailor.name,
      handle: seoSailor.handle,
      nationality: seoSailor.nationality,
      club: seoSailor.club,
      boatClass: disciplineLabel(openingProfileClass(results || [], initialSailor)),
      results: (results || []).map((result) => ({
        regattaName: result.regattaName,
        regattaDate: result.regattaDate,
        boatClass: result.boatClass,
        rank: result.rank,
        isDns: result.isDns,
      })),
    });
  } catch (error) {
    return <DbOffline message={error instanceof DbUnavailableError ? error.message : "DB error"} />;
  }

  return (
    <>
      <JsonLd data={profilePageJsonLd(share)} />
      <ErrorBoundary
        fallback={
          <div className="mx-auto max-w-xl px-4 py-16 text-center space-y-3">
            <h1 className="text-xl font-black text-white">
              Profile failed to load
            </h1>
            <p className="text-sm text-slate-400">
              Something broke while rendering this profile. Try again, or contact
              support if it persists.
            </p>
          </div>
        }
      >
        <Suspense fallback={null}>
          <SailorProfileSession handle={sailor_handle} publicView={view} />
        </Suspense>
      </ErrorBoundary>
    </>
  );
}

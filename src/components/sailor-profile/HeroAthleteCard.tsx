"use client";

import { profilePhotoUrl } from "@/lib/profilePhoto";

import { isProfileIlcaClass, profileIlcaClassOf, profileIlcaLabel } from "@/lib/profileClasses";
import type { ProfileBoatClass } from "./rankBasis";
import { useRef, useState, type ReactNode } from "react";
import Link from "next/link";
import {
  Share2,
  Check,
  UserPlus,
  Pencil,
  Camera,
  Eye,
  EyeOff,
  Anchor,
  Trophy,
  BadgeCheck,
  ShieldAlert,
  Medal,
  Loader2,
  Download,
  ArrowLeftRight,
} from "lucide-react";
import { generateSailorStoryCardBlob } from "@/lib/storyCard";
import {
  PROFILE_CARD_CLASS as cardClass,
  nationalityFlag,
  nationalityLabel,
  initials,
} from "./helpers";
import { describeProfileRank, shouldShowProfileRankSection } from "./rankBasis";
import { FollowSailorButton } from "@/components/FollowSailorButton";
import { knownBirthYearLabel } from "@/lib/age";
import { formatSailNumber } from "@/lib/countries";
import type { SailorRecordProps, SeriesStandingProps } from "./types";
import { claimLoginPath } from "@/lib/claimJourney";
import { trackClientUsage } from "@/lib/clientUsage";

export interface HeroAthleteCardProps {
  displaySailor: SailorRecordProps;
  activeStanding: SeriesStandingProps | null;
  standingIsIlca: boolean;
  dualClass?: boolean;
  selectedBoatClass?: ProfileBoatClass;
  onSelectBoatClass?: (cls: ProfileBoatClass) => void;
  /**
   * Classes that actually have results. When set, this replaces the
   * Optimist / ILCA selector, including board disciplines.
   */
  classChoices?: Array<{ id: string; label: string; count: number }>;
  selectedClassId?: string;
  onSelectClass?: (id: string) => void;
  /**
   * Board-class summary replaces dinghy ranking with event-based highlights.
   * Absent national rank is left off rather than invented.
   */
  boardSummary?: {
    label: string;
    seasonYear: number;
    seasonEventCount: number;
    bestFinishLabel: string | null;
    bestFinishEvent: string | null;
    sharedDivision?: string | null;
  } | null;
  optimistCount?: number;
  ilcaCount?: number;
  /** Put ILCA 4 first when that is the sailor’s primary class. */
  preferIlcaFirst?: boolean;
  onViewAwards?: () => void;
  medals?: { gold: number; silver: number; bronze: number; show: boolean };
  /** Total visible awards (matching the Awards tab badge). */
  awardsCount?: number;
  /** Regatta count for the active class (matching the Regattas tab badge). */
  activeResultsCount?: number;
  profileClaimed?: boolean;
  profileVerified?: boolean;
  showUnclaimedBanner?: boolean;
  canClaim?: boolean;
  claimStatus?: string | null;
  claimMsg?: string | null;
  claimRef?: string | null;
  claimPanelOpen?: boolean;
  onToggleClaimPanel?: () => void;
  onRequestAccess?: () => void;
  onDemoClaim?: () => void;
  demoMode?: boolean;
  isLoggedIn?: boolean;
  isOwner?: boolean;
  ownerView?: boolean;
  previewPublic?: boolean;
  onTogglePreviewPublic?: () => void;
  editing?: boolean;
  onToggleEditing?: () => void;
  avatarBusy?: boolean;
  avatarMsg?: string | null;
  avatarStatus?: "ok" | "error" | null;
  onUploadAvatar?: (file: File) => void;
  onRemoveAvatar?: () => void;
  onSaveBio?: (bio: string) => Promise<boolean> | boolean | void;
  showWeight?: boolean;
  bornYear?: string | null;
  fullDobLabel?: string | null;
  showFullDob?: boolean;
  leftOptimistYear?: number | null;
  sailDisplay?: string | null;
  sailIlca4?: string | null;
  boardNumber?: string | null;
  noc?: string;
  totalRegattasCount?: number;
  currentNatSquad?: string | null;
  followControl?: {
    sailorId: string;
    following: boolean;
    disabled: boolean;
    nextPath?: string;
  } | null;
}

function natSquadBadgeClass(label: string): string {
  const s = label.trim().toLowerCase();
  if (s === "nat a" || s === "national a" || s === "a") {
    return "bg-amber-50 border border-amber-200 text-amber-900";
  }
  if (s === "nat b" || s === "national b" || s === "b") {
    return "bg-sky-50 border border-sky-200 text-sky-900";
  }
  if (s.includes("dev") || s === "ds") {
    return "bg-violet-50 border border-violet-200 text-violet-900";
  }
  return "bg-blue-50 border border-blue-200 text-blue-900";
}

export function HeroAthleteCard({
  displaySailor,
  activeStanding,
  standingIsIlca,
  dualClass = false,
  selectedBoatClass = "optimist",
  onSelectBoatClass,
  classChoices,
  selectedClassId,
  onSelectClass,
  boardSummary = null,
  optimistCount,
  ilcaCount,
  preferIlcaFirst = false,
  onViewAwards,
  medals,
  awardsCount,
  activeResultsCount,
  profileClaimed = false,
  profileVerified = false,
  showUnclaimedBanner = false,
  canClaim = false,
  claimStatus = null,
  claimMsg = null,
  claimRef = null,
  claimPanelOpen = false,
  onToggleClaimPanel,
  onRequestAccess,
  onDemoClaim,
  demoMode = false,
  isLoggedIn = false,
  isOwner = false,
  ownerView = false,
  previewPublic = false,
  onTogglePreviewPublic,
  editing = false,
  onToggleEditing,
  avatarBusy = false,
  avatarMsg = null,
  avatarStatus = null,
  onUploadAvatar,
  onRemoveAvatar,
  onSaveBio,
  showWeight = false,
  bornYear,
  fullDobLabel,
  showFullDob = false,
  leftOptimistYear,
  sailDisplay,
  sailIlca4,
  boardNumber,
  noc = "SGP",
  totalRegattasCount = 0,
  currentNatSquad,
  followControl = null,
}: HeroAthleteCardProps) {
  const fileInputRef = useRef<HTMLInputElement>(null);
  const [copied, setCopied] = useState(false);
  const [failedPhotoUrl, setFailedPhotoUrl] = useState<string | null>(null);
  const [editingBio, setEditingBio] = useState(false);
  const [bioDraft, setBioDraft] = useState("");
  const [bioSaving, setBioSaving] = useState(false);

  const activeBoatClass: ProfileBoatClass = selectedBoatClass ||
    (standingIsIlca ? profileIlcaClassOf(activeStanding?.boatClass) || "ilca4" : "optimist");
  const activeIsIlca = isProfileIlcaClass(activeBoatClass);
  const activeClassLabel = activeIsIlca ? profileIlcaLabel(activeBoatClass) : "Optimist";
  const bioParagraph = String(displaySailor.bio || "").trim();
  const resolvedOptimistCount =
    optimistCount ??
    (activeBoatClass === "optimist" ? totalRegattasCount : 0);
  const resolvedIlcaCount =
    ilcaCount ?? (activeIsIlca ? totalRegattasCount : 0);
  const rank = describeProfileRank({
    standing: activeStanding,
    boatClass: activeBoatClass,
  });
  const showRankSection = shouldShowProfileRankSection({
    nationality: displaySailor.nationality,
    boatClass: activeBoatClass,
    standing: activeStanding,
  });
  const classOptions = (
    preferIlcaFirst
      ? [
          ["ilca4", "ILCA 4", resolvedIlcaCount],
          ["optimist", "Optimist", resolvedOptimistCount],
        ]
      : [
          ["optimist", "Optimist", resolvedOptimistCount],
          ["ilca4", "ILCA 4", resolvedIlcaCount],
        ]
  ) as Array<["optimist" | "ilca4", string, number]>;
  const rawChoices = classChoices?.length
    ? classChoices
    : classOptions.map(([id, label, count]) => ({ id, label, count }));
  const nonZeroChoices = rawChoices.filter((choice) => choice.count > 0);
  const displayChoices = nonZeroChoices.length > 0 ? nonZeroChoices : rawChoices;
  const selectedChoice =
    displayChoices.find((choice) =>
      choice.id === (classChoices?.length ? selectedClassId : activeBoatClass)
    );
  const showClassSelector = classChoices?.length
    ? displayChoices.length > 1 && Boolean(onSelectClass)
    : Boolean(dualClass && displayChoices.length > 1 && onSelectBoatClass);
  const fallbackCount =
    activeIsIlca ? resolvedIlcaCount : resolvedOptimistCount;
  const singleClass: [string, string, number] = [
    selectedChoice?.id ?? activeBoatClass,
    selectedChoice?.label ?? (activeClassLabel),
    selectedChoice?.count ?? fallbackCount,
  ];

  const podiumTotal = medals
    ? medals.gold + medals.silver + medals.bronze
    : 0;
  const awardTotal =
    awardsCount != null ? Math.max(awardsCount, podiumTotal) : podiumTotal;
  const extraHonours = awardTotal > podiumTotal ? awardTotal - podiumTotal : 0;
  const classRegattaCount =
    activeResultsCount ?? selectedChoice?.count ?? fallbackCount;

  const resolvedNatSquad =
    currentNatSquad ||
    (() => {
      const raw =
        displaySailor.natSquadStatusJul26 ||
        displaySailor.natSquadStatusJan26 ||
        displaySailor.nationalSquadStatus ||
        displaySailor.natSquadStatusJul25 ||
        displaySailor.natSquadStatusJan25;
      if (!raw || typeof raw !== "string") return null;
      const trimmed = raw.trim();
      return trimmed || null;
    })();

  const [storyBusy, setStoryBusy] = useState(false);

  const handleDownloadStoryCard = async () => {
    if (storyBusy) return;
    setStoryBusy(true);
    try {
      const highlightDetail =
        boardSummary?.bestFinishLabel ||
        (activeStanding?.overallRank ? `#${activeStanding.overallRank} National Standing` : null);
      const highlightLabel =
        boardSummary?.bestFinishEvent ||
        (activeStanding ? "Singapore Standing" : "Verified Sailing Record");
      const blob = await generateSailorStoryCardBlob({
        name: displaySailor.name,
        handle: displaySailor.handle || "",
        sailNumber: sailDisplay || sailIlca4 || boardNumber || displaySailor.sailNumber,
        club: displaySailor.club,
        nationality: noc || displaySailor.nationality,
        highlightLabel,
        highlightDetail,
        medals: medals?.show ? medals : undefined,
      });
      if (!blob) return;
      const filename = `${displaySailor.handle || "sailorpath"}-story.png`;
      const file = new File([blob], filename, { type: "image/png" });
      if (
        typeof navigator !== "undefined" &&
        typeof navigator.canShare === "function" &&
        navigator.canShare({ files: [file] }) &&
        typeof navigator.share === "function"
      ) {
        try {
          await navigator.share({
            files: [file],
            title: `${displaySailor.name} | SailorPath`,
          });
          return;
        } catch {
          // Fall back to direct PNG download if user dismissed share sheet.
        }
      }
      const objectUrl = URL.createObjectURL(blob);
      const a = document.createElement("a");
      a.href = objectUrl;
      a.download = filename;
      document.body.appendChild(a);
      a.click();
      a.remove();
      URL.revokeObjectURL(objectUrl);
    } finally {
      setStoryBusy(false);
    }
  };

  const handleShare = async () => {
    const url = typeof window !== "undefined" ? window.location.href : "";
    const title = `${displaySailor.name} · Sailor Profile | SailorPath`;
    const text = `Check out ${displaySailor.name}'s sailing profile on SailorPath!`;

    if (typeof navigator !== "undefined" && navigator.share) {
      try {
        await navigator.share({ title, text, url });
        return;
      } catch {
        // Fallback to clipboard if user dismissed or share aborted
      }
    }

    try {
      await navigator.clipboard.writeText(url);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    } catch {
      // ignore clipboard error
    }
  };

  const hasMedals = Boolean(
    medals && medals.show && (medals.gold > 0 || medals.silver > 0 || medals.bronze > 0)
  );

  return (
    <header className={`${cardClass} p-4 sm:p-5 overflow-hidden relative shadow-xs`}>
      <div className="relative z-10 flex flex-col gap-3">
        {/* Compact Instagram-inspired header: larger circular avatar + identity/class beside it */}
        <div className="flex flex-col sm:flex-row sm:items-start justify-between gap-4">
          <div className="flex items-start gap-4 sm:gap-5 min-w-0 flex-1">
            <div className="flex flex-col items-center gap-1.5 shrink-0">
              <div className="relative">
                <div className="h-20 w-20 sm:h-24 sm:w-24 rounded-full bg-harbour border-2 border-cool-veil text-sailcloth flex items-center justify-center overflow-hidden shadow-xs">
                  {(() => {
                    const photoSrc = profilePhotoUrl(displaySailor.id, displaySailor.avatarUrl);
                    return displaySailor.avatarUrl && (!photoSrc || failedPhotoUrl !== photoSrc) ? (
                      // eslint-disable-next-line @next/next/no-img-element
                      <img
                        src={photoSrc || undefined}
                        alt={displaySailor.name}
                        onError={() => {
                          if (photoSrc) setFailedPhotoUrl(photoSrc);
                        }}
                        className="h-full w-full object-cover object-top"
                      />
                    ) : (
                      <span className="flex flex-col items-center justify-center leading-none">
                        <Anchor
                          className="h-5 w-5 sm:h-6 sm:w-6 opacity-90 mb-0.5 text-soft-aqua"
                          aria-hidden
                        />
                        <span className="text-xs sm:text-sm font-black tracking-wide text-sailcloth">
                          {initials(displaySailor.name)}
                        </span>
                      </span>
                    );
                  })()}
                  {avatarBusy && (
                    <span
                      aria-label="Updating photo"
                      className="absolute inset-0 bg-charcoal/60 flex items-center justify-center text-sailcloth"
                    >
                      <Loader2 className="h-5 w-5 animate-spin" />
                    </span>
                  )}
                </div>

                {ownerView && !demoMode && onUploadAvatar && (
                  <>
                    <button
                      type="button"
                      disabled={avatarBusy}
                      onClick={() => fileInputRef.current?.click()}
                      className="group absolute inset-0 rounded-full transition-colors hover:bg-charcoal/45 focus-visible:bg-charcoal/45 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-harbour flex items-center justify-center text-sailcloth cursor-pointer"
                      aria-label="Upload athlete photo"
                    >
                      <Camera className="h-5 w-5 opacity-0 group-hover:opacity-100 group-focus-visible:opacity-100 transition-opacity" aria-hidden />
                      <span
                        aria-hidden
                        className="absolute bottom-0 right-0 rounded-full bg-warm-white border border-cool-veil p-1.5 text-harbour shadow-sm group-hover:bg-sailcloth transition flex items-center justify-center"
                      >
                        <Camera className="h-3.5 w-3.5" />
                      </span>
                    </button>
                    <input
                      ref={fileInputRef}
                      type="file"
                      accept="image/jpeg,image/png,image/webp"
                      className="hidden"
                      onChange={(e) => {
                        const f = e.target.files?.[0];
                        if (f) onUploadAvatar(f);
                        e.target.value = "";
                      }}
                    />
                  </>
                )}
              </div>
              {ownerView && !demoMode && displaySailor.avatarUrl && onRemoveAvatar && (
                <button
                  type="button"
                  disabled={avatarBusy}
                  onClick={onRemoveAvatar}
                  className="text-[11px] font-semibold text-slate-soft hover:text-rose-600 transition-colors cursor-pointer disabled:opacity-50"
                >
                  Remove photo
                </button>
              )}
            </div>

            <div className="min-w-0 flex-1 space-y-1.5 pt-0.5">
              <div className="flex flex-wrap items-center gap-2">
                <h1 className="text-xl sm:text-2xl font-black text-harbour-shadow tracking-tight">
                  {displaySailor.name}
                </h1>

                {!boardSummary && resolvedNatSquad && (
                  <span
                    className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-[11px] font-bold ${natSquadBadgeClass(
                      resolvedNatSquad
                    )}`}
                  >
                    {resolvedNatSquad}
                  </span>
                )}

                {profileClaimed || profileVerified ? (
                  <span className="inline-flex items-center gap-1 rounded-full bg-emerald-50 border border-emerald-200 px-2.5 py-0.5 text-[11px] font-bold text-emerald-800">
                    <BadgeCheck className="h-3 w-3 text-emerald-600" />
                    Claimed
                  </span>
                ) : (
                  <span className="inline-flex items-center gap-1 rounded-full bg-sailcloth border border-cool-veil px-2.5 py-0.5 text-[11px] font-semibold text-slate-soft">
                    <ShieldAlert className="h-3 w-3 text-slate-soft" />
                    Unclaimed
                  </span>
                )}
              </div>

          {(() => {
            const headlineParts: ReactNode[] = [];
            const pushHeadline = (node: ReactNode, key: string) => {
              if (headlineParts.length > 0) {
                headlineParts.push(
                  <span key={`hsep-${key}`} className="text-slate-soft" aria-hidden>
                    ·
                  </span>
                );
              }
              headlineParts.push(<span key={key}>{node}</span>);
            };

            const formattedOptSail =
              !boardSummary &&
              !leftOptimistYear &&
              sailDisplay &&
              sailDisplay !== "—" &&
              !/^SGP\s*0+$/i.test(sailDisplay)
                ? formatSailNumber(sailDisplay, displaySailor.nationality) ||
                  (sailDisplay.includes(" ") ? sailDisplay : `${noc} ${sailDisplay}`)
                : null;
            const formattedIlcaSail =
              !boardSummary && sailIlca4
                ? sailIlca4.includes(" ") ? sailIlca4 : `${noc} ${sailIlca4}`
                : null;
            const sameSailNumber =
              Boolean(formattedOptSail && formattedIlcaSail) &&
              formattedOptSail!.replace(/\s+/g, "").toUpperCase() ===
                formattedIlcaSail!.replace(/\s+/g, "").toUpperCase();

            if (formattedOptSail && !sameSailNumber) {
              pushHeadline(
                <span className="tabular-nums font-bold text-harbour-shadow">
                  {formattedOptSail}
                </span>,
                "opt-sail"
              );
            }

            if (formattedIlcaSail) {
              const sharedOptimistSail =
                sameSailNumber && (optimistCount ?? 0) > 0;
              pushHeadline(
                <span className="tabular-nums font-bold text-harbour">
                  {sharedOptimistSail ? "Opti / ILCA" : "ILCA"} {formattedIlcaSail}
                </span>,
                "ilca-sail"
              );
            }

            if (boardNumber && boardNumber !== "0") {
              pushHeadline(
                <span className="tabular-nums font-bold text-harbour-shadow">
                  Board {boardNumber}
                </span>,
                "board-number"
              );
            }

            const cleanClub = String(displaySailor.club || "").trim();
            if (cleanClub && !/^(n\/a|none|-|—)$/i.test(cleanClub)) {
              pushHeadline(
                <span className="font-semibold text-charcoal">
                  {cleanClub}
                </span>,
                "club"
              );
            }

            if (
              displaySailor.school &&
              (!previewPublic || displaySailor.showSchoolOnPublicProfile)
            ) {
              pushHeadline(
                <span className="text-slate-soft font-medium">
                  {String(displaySailor.school)}
                </span>,
                "school"
              );
            }

            const metaParts: ReactNode[] = [];
            const pushMeta = (node: ReactNode, key: string) => {
              if (metaParts.length > 0) {
                metaParts.push(
                  <span key={`msep-${key}`} className="text-slate-soft" aria-hidden>
                    ·
                  </span>
                );
              }
              metaParts.push(<span key={key}>{node}</span>);
            };

            pushMeta(
              <span className="inline-flex items-center gap-1 text-charcoal">
                <span aria-hidden>{nationalityFlag(displaySailor.nationality)}</span>
                {nationalityLabel(displaySailor.nationality)}
              </span>,
              "nat"
            );

            const yearLabel = knownBirthYearLabel(bornYear);
            const dobText = String(fullDobLabel || "").trim();
            const dobLabel =
              showFullDob && dobText && dobText !== "—" && dobText !== "-"
                ? dobText
                : null;
            if (yearLabel || dobLabel) {
              pushMeta(
                dobLabel ? (
                  <>
                    Born <span className="text-charcoal font-semibold">{dobLabel}</span>
                  </>
                ) : (
                  <>
                    Born <span className="text-charcoal font-semibold">{yearLabel}</span>
                  </>
                ),
                "born"
              );
            }

            if (showWeight && displaySailor.weight != null) {
              pushMeta(
                <span className="text-charcoal font-semibold">
                  {displaySailor.weight} kg
                </span>,
                "weight"
              );
            }

            const dropYmd = boardSummary
              ? ""
              : displaySailor.dropDate
              ? String(displaySailor.dropDate).slice(0, 10)
              : "";
            if (/^\d{4}-\d{2}-\d{2}$/.test(dropYmd)) {
              const dropLabel = (() => {
                try {
                  return new Date(`${dropYmd}T12:00:00+08:00`).toLocaleDateString(
                    "en-SG",
                    {
                      month: "short",
                      year: "numeric",
                      timeZone: "Asia/Singapore",
                    }
                  );
                } catch {
                  return dropYmd.slice(0, 7);
                }
              })();
              pushMeta(
                <span className="text-racing-orange font-semibold">
                  Left series {dropLabel}
                </span>,
                "drop"
              );
            }

            return (
              <div className="space-y-1">
                {headlineParts.length > 0 && (
                  <p className="flex flex-wrap items-center gap-x-2 gap-y-0.5 text-sm text-charcoal">
                    {headlineParts}
                  </p>
                )}
                <p className="flex flex-wrap items-center gap-x-2 gap-y-0.5 text-xs sm:text-[13px] text-slate-soft">
                  {metaParts}
                </p>
              </div>
            );
          })()}
            </div>
          </div>

          {/* Right: Class switcher / pill */}
          <div className="shrink-0 flex flex-col sm:items-end">
            {showClassSelector ? (
              <div
                className="inline-flex w-fit rounded-full bg-sailcloth border border-cool-veil p-0.5 max-w-full overflow-x-auto sp-tabs-scroll"
                role="tablist"
                aria-label="Sailing class"
              >
                {displayChoices.map((choice, idx) => {
                  const selected = choice.id === singleClass[0];
                  const activateChoice = (target: typeof choice) => {
                    if (classChoices?.length) onSelectClass?.(target.id);
                    else if (target.id === "optimist" || isProfileIlcaClass(target.id)) {
                      onSelectBoatClass?.(target.id);
                    }
                  };
                  return (
                    <button
                      key={choice.id}
                      id={`hero-class-tab-${choice.id}`}
                      type="button"
                      role="tab"
                      aria-selected={selected}
                      tabIndex={selected ? 0 : -1}
                      onClick={() => activateChoice(choice)}
                      onKeyDown={(e) => {
                        const len = displayChoices.length;
                        if (len < 2) return;
                        let nextIdx: number | null = null;
                        if (e.key === "ArrowRight") nextIdx = (idx + 1) % len;
                        else if (e.key === "ArrowLeft") nextIdx = (idx - 1 + len) % len;
                        else if (e.key === "Home") nextIdx = 0;
                        else if (e.key === "End") nextIdx = len - 1;
                        if (nextIdx == null) return;
                        e.preventDefault();
                        const nextChoice = displayChoices[nextIdx];
                        activateChoice(nextChoice);
                        if (typeof document !== "undefined") {
                          document.getElementById(`hero-class-tab-${nextChoice.id}`)?.focus();
                        }
                      }}
                      aria-label={choice.label}
                      className={`rounded-full px-3.5 py-1.5 text-xs font-bold transition whitespace-nowrap cursor-pointer ${
                        selected
                          ? "bg-harbour text-sailcloth shadow-xs"
                          : "text-slate-soft hover:text-charcoal"
                      }`}
                    >
                      {choice.label}
                    </button>
                  );
                })}
              </div>
            ) : (
              <p
                aria-label={singleClass[1]}
                className="inline-flex items-center rounded-full bg-harbour px-3.5 py-1.5 text-xs font-bold text-sailcloth"
              >
                {singleClass[1]}
              </p>
            )}
            {boardSummary?.sharedDivision && (
              <p className="mt-1 text-[12px] font-semibold text-slate-soft sm:text-right">
                {boardSummary.sharedDivision}
              </p>
            )}
          </div>
        </div>

        {/* Action Pill Row */}
        <div className="flex flex-wrap items-center justify-between gap-2.5 pt-1">
          <div className="flex flex-wrap items-center gap-2">
            {followControl ? (
              <FollowSailorButton
                sailorId={followControl.sailorId}
                initiallyFollowing={followControl.following}
                disabled={followControl.disabled}
                disabledReason="You already manage this sailor"
                nextPath={
                  followControl.nextPath ||
                  (displaySailor.handle ? `/sailors/${displaySailor.handle}` : "/following")
                }
              />
            ) : null}

            <button
              type="button"
              onClick={handleShare}
              className="inline-flex min-h-10 items-center gap-1.5 rounded-full border border-cool-veil bg-warm-white px-3 py-1.5 text-xs font-semibold text-charcoal hover:bg-sailcloth transition touch-manipulation cursor-pointer shadow-2xs"
            >
              {copied ? (
                <>
                  <Check className="h-3.5 w-3.5 text-emerald-600" />
                  <span className="text-emerald-700">Copied link</span>
                </>
              ) : (
                <>
                  <Share2 className="h-3.5 w-3.5 text-harbour" />
                  <span>Share profile</span>
                </>
              )}
            </button>

            <button
              type="button"
              onClick={() => void handleDownloadStoryCard()}
              disabled={storyBusy}
              className="inline-flex min-h-10 items-center gap-1.5 rounded-full border border-cool-veil bg-warm-white px-3 py-1.5 text-xs font-semibold text-charcoal hover:bg-sailcloth transition touch-manipulation cursor-pointer shadow-2xs disabled:opacity-60"
            >
              {storyBusy ? (
                <Loader2 className="h-3.5 w-3.5 animate-spin text-harbour" aria-hidden="true" />
              ) : (
                <Download className="h-3.5 w-3.5 text-harbour" aria-hidden="true" />
              )}
              <span>Story card</span>
            </button>

            {!boardSummary &&
              !activeIsIlca &&
              (!selectedClassId || selectedClassId === "optimist") &&
              (displaySailor.id || displaySailor.handle) && (
              <Link
                href={`/sg/optimist/compare?a=${encodeURIComponent(displaySailor.id || displaySailor.handle || "")}`}
                prefetch={false}
                className="inline-flex min-h-10 items-center gap-1.5 rounded-full border border-cool-veil bg-warm-white px-3 py-1.5 text-xs font-semibold text-charcoal hover:bg-sailcloth transition touch-manipulation shadow-2xs"
              >
                <ArrowLeftRight className="h-3.5 w-3.5 text-harbour" aria-hidden="true" />
                <span>Compare</span>
              </Link>
            )}

            {showUnclaimedBanner && onRequestAccess && (
              <button
                type="button"
                onClick={onRequestAccess}
                className="inline-flex min-h-10 items-center gap-1.5 rounded-full border border-cool-veil bg-warm-white hover:bg-sailcloth px-4 py-1.5 text-[13px] font-bold text-harbour transition touch-manipulation cursor-pointer shadow-2xs"
              >
                <UserPlus className="h-3.5 w-3.5" aria-hidden />
                Request profile access
              </button>
            )}

            {!showUnclaimedBanner && !demoMode && !isLoggedIn && !profileClaimed && (
              <Link
                href={claimLoginPath(displaySailor.handle || "", claimRef)}
                prefetch={false}
                onClick={() => trackClientUsage("claim_cta_click", "/claim-flow", { ref: claimRef || null })}
                className="inline-flex min-h-10 items-center gap-1.5 rounded-full bg-harbour hover:bg-harbour-shadow px-4 py-1.5 text-[13px] font-bold text-white shadow-xs transition"
              >
                <UserPlus className="h-3.5 w-3.5" aria-hidden />
                Claim this profile
              </Link>
            )}

            {!showUnclaimedBanner &&
              canClaim &&
              claimStatus !== "pending" &&
              onToggleClaimPanel && (
                <button
                  type="button"
                  disabled={demoMode && !onDemoClaim}
                  onClick={() => {
                    if (demoMode) {
                      onDemoClaim?.();
                      return;
                    }
                    onToggleClaimPanel();
                  }}
                  className={
                    profileClaimed && !demoMode
                      ? "inline-flex min-h-10 items-center gap-1.5 rounded-full border border-cool-veil bg-warm-white hover:bg-sailcloth px-4 py-1.5 text-[13px] font-bold text-charcoal transition touch-manipulation disabled:opacity-50 cursor-pointer shadow-2xs"
                      : "inline-flex min-h-10 items-center gap-1.5 rounded-full bg-harbour hover:bg-harbour-shadow px-4 py-1.5 text-[13px] font-bold text-white shadow-xs transition touch-manipulation disabled:opacity-50 cursor-pointer"
                  }
                >
                  <UserPlus className="h-3.5 w-3.5" aria-hidden />
                  {demoMode
                    ? "Claim profile (demo)"
                    : claimPanelOpen
                      ? "Cancel"
                      : profileClaimed
                        ? "Request access"
                        : "Claim this profile"}
                </button>
              )}

            {canClaim && claimStatus === "pending" && (
              <span className="text-[12px] font-semibold text-amber-800 px-3 py-1.5 bg-amber-50 rounded-full border border-amber-200">
                Claim pending review
              </span>
            )}
          </div>

          {isOwner && (
            <div className="flex items-center gap-2">
              {onTogglePreviewPublic && (
                <button
                  type="button"
                  onClick={onTogglePreviewPublic}
                  className={`inline-flex min-h-10 items-center gap-1.5 rounded-full border px-3.5 py-1.5 text-[13px] font-bold transition touch-manipulation cursor-pointer ${
                    previewPublic
                      ? "border-harbour/40 bg-aqua-mist text-harbour"
                      : "border-cool-veil bg-warm-white text-charcoal hover:bg-sailcloth"
                  }`}
                >
                  {previewPublic ? (
                    <EyeOff className="h-3.5 w-3.5 text-harbour" />
                  ) : (
                    <Eye className="h-3.5 w-3.5 text-slate-soft" />
                  )}
                  {previewPublic ? "Exit preview" : "Preview public"}
                </button>
              )}

              {!previewPublic && onToggleEditing && (
                <button
                  type="button"
                  onClick={onToggleEditing}
                  className={`inline-flex min-h-10 items-center gap-1.5 rounded-full border px-3.5 py-1.5 text-[13px] font-bold transition touch-manipulation cursor-pointer ${
                    editing
                      ? "border-harbour/40 bg-aqua-mist text-harbour"
                      : "border-cool-veil bg-warm-white text-charcoal hover:bg-sailcloth"
                  }`}
                >
                  <Pencil className="h-3.5 w-3.5 text-harbour" />
                  {editing ? "Close editor" : "Edit profile"}
                </button>
              )}
            </div>
          )}
        </div>

        {((followControl && !followControl.disabled) || showUnclaimedBanner) && (
          <div className="space-y-1 text-xs leading-5 text-slate-soft">
            {followControl && !followControl.disabled && (
              <p>
                Follow to keep this sailor’s results in your Following feed.
                {isLoggedIn ? "" : " Sign in to save your follows."}
              </p>
            )}
            {showUnclaimedBanner && (
              <p>
                <span className="font-semibold text-charcoal">
                  Your profile or your child’s?
                </span>{" "}
                We review requests before granting access.
              </p>
            )}
          </div>
        )}

        {/* Feedback messages */}
        {avatarMsg && (
          <p
            role={avatarStatus === "error" ? "alert" : "status"}
            className={`text-[13px] font-medium ${
              avatarStatus === "error" ? "text-rose-600" : "text-emerald-600"
            }`}
          >
            {avatarMsg}
          </p>
        )}
        {claimMsg && (
          <p
            role={claimStatus === "error" ? "alert" : "status"}
            className={`text-[13px] font-medium ${
              claimStatus === "error" ? "text-rose-600" : "text-emerald-600"
            }`}
          >
            {claimMsg}{" "}
            {claimStatus === "pending" && !demoMode && (
              <Link href="/account" className="underline font-bold text-harbour">
                My account
              </Link>
            )}
          </p>
        )}
        {claimStatus === "pending" && !demoMode && isLoggedIn && (
          <p className="text-xs leading-5 text-slate-soft">
            While your claim is reviewed, you can use{" "}
            <Link href="/logbook" className="underline font-bold text-harbour">
              your private logbook
            </Link>
            . It belongs to your account and does not require a profile claim.
          </p>
        )}

        {(bioParagraph || ownerView) && (
        <section
          aria-label="Bio"
          className="border-t border-cool-veil pt-3"
        >
          <div className="flex items-center justify-between gap-3">
            <p className="text-[11px] font-bold uppercase tracking-wider text-slate-soft">
              Bio
            </p>
            {ownerView && !editingBio && (onSaveBio || (!demoMode && onToggleEditing)) && (
              <button
                type="button"
                onClick={() => {
                  if (onSaveBio) {
                    setBioDraft(bioParagraph);
                    setEditingBio(true);
                  } else {
                    onToggleEditing?.();
                  }
                }}
                className="inline-flex items-center gap-1 text-[12px] font-bold text-harbour hover:underline cursor-pointer"
              >
                <Pencil className="h-3 w-3" aria-hidden />
                {bioParagraph ? "Edit bio" : "Add bio"}
              </button>
            )}
          </div>
          {editingBio && ownerView && onSaveBio ? (
            <div className="mt-2 space-y-2">
              <textarea
                aria-label="Edit bio"
                value={bioDraft}
                onChange={(e) => setBioDraft(e.target.value)}
                maxLength={500}
                rows={3}
                placeholder="Share a short public bio about this sailor (max 500 characters)..."
                className="w-full rounded-lg border border-cool-veil bg-warm-white px-3 py-2 text-base sm:text-sm text-charcoal focus:border-harbour focus:outline-none"
              />
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="text-[11px] text-slate-soft tabular-nums">
                  {bioDraft.trim().length}/500
                </span>
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    disabled={bioSaving}
                    onClick={() => setEditingBio(false)}
                    className="rounded-lg border border-cool-veil bg-warm-white px-3 py-1.5 text-[12px] font-semibold text-charcoal hover:bg-sailcloth cursor-pointer disabled:opacity-50"
                  >
                    Cancel
                  </button>
                  <button
                    type="button"
                    disabled={bioSaving}
                    onClick={async () => {
                      setBioSaving(true);
                      try {
                        const result = await onSaveBio(bioDraft);
                        if (result !== false) setEditingBio(false);
                      } finally {
                        setBioSaving(false);
                      }
                    }}
                    className="rounded-lg bg-harbour px-3.5 py-1.5 text-[12px] font-bold text-sailcloth hover:bg-harbour-shadow cursor-pointer disabled:opacity-50"
                  >
                    {bioSaving ? "Saving…" : "Save bio"}
                  </button>
                </div>
              </div>
            </div>
          ) : bioParagraph ? (
            <p className="mt-1 text-[13px] sm:text-sm leading-relaxed text-charcoal max-w-3xl">
              {bioParagraph}
            </p>
          ) : (
            <p className="mt-1 text-[13px] text-slate-soft">
              No bio added yet.
            </p>
          )}
        </section>
        )}

        <div className="space-y-2.5 pt-0.5">
          {boardSummary ? (
            <BoardSummaryCards
              summary={boardSummary}
              awardTotal={awardTotal}
              medals={medals}
              extraHonours={extraHonours}
              onViewAwards={onViewAwards}
            />
          ) : (
          <div className={showRankSection ? "grid gap-2.5 lg:grid-cols-[1.15fr_1fr] lg:items-stretch" : ""}>
          {showRankSection && (
          <div className="rounded-2xl border border-cool-veil bg-sailcloth/70 p-3.5 sm:p-4 flex flex-col justify-between">
            <div className="flex items-center justify-between gap-3 text-slate-soft text-[11px] font-bold uppercase tracking-wider">
              <span>
                {`${activeClassLabel} rank`}
              </span>
              <Trophy
                className={`h-4 w-4 ${
                  activeIsIlca
                    ? "text-harbour"
                    : "text-racing-orange"
                }`}
              />
            </div>
            {rank.hasRank ? (
              <p
                className="mt-1.5 text-harbour-shadow"
                aria-label={rank.rankLabel}
              >
                <span className="text-3xl sm:text-4xl font-black tabular-nums tracking-tight">
                  {rank.rank}
                </span>
                <span className="mx-1.5 text-xl font-bold text-slate-soft">
                  of
                </span>
                <span className="text-3xl sm:text-4xl font-black tabular-nums tracking-tight">
                  {rank.fleetSize}
                </span>
              </p>
            ) : (
              <p className="mt-2 text-[14px] font-semibold text-charcoal leading-snug">
                {rank.emptyMessage}
              </p>
            )}
            <div className="mt-1.5 flex flex-wrap items-center gap-x-2 gap-y-1">
              {rank.hasRank && (
              <p className="text-[12px] text-slate-soft font-medium">
                <span className="font-bold text-charcoal">
                  {rank.basisLabel}
                </span>
                <span aria-hidden> · </span>
                <span>{rank.cycleLabel}</span>
              </p>
              )}
            </div>
            {rank.hasRank && rank.basisDetail && (
              <p className="mt-1.5 text-[12px] leading-relaxed text-charcoal">{rank.basisDetail}</p>
            )}
          </div>
          )}

          <div
            className={`grid gap-2.5 ${
              hasMedals && medals && awardTotal > 0 ? "grid-cols-2" : "grid-cols-1"
            }`}
          >
            <div
              role="group"
              aria-label={`${classRegattaCount} ${
                activeClassLabel
              } regattas`}
              className="rounded-xl border border-cool-veil bg-warm-white p-3.5 flex flex-col justify-start"
            >
              <div className="flex items-center justify-between text-slate-soft text-[11px] font-bold uppercase tracking-wider">
                <span>Regattas</span>
                <Trophy className="h-3.5 w-3.5 text-slate-soft" />
              </div>
              <div>
                <p className="mt-1.5 text-2xl font-black text-harbour-shadow tabular-nums leading-tight">
                  {classRegattaCount}
                </p>
                <p className="mt-1 text-[12px] font-medium text-slate-soft truncate">
                  {activeClassLabel} {activeIsIlca ? "logged" : "regattas logged"}
                </p>
              </div>
            </div>

            {hasMedals && medals && awardTotal > 0 && (
              <button
                type="button"
                onClick={() => onViewAwards?.()}
                className="rounded-xl border border-cool-veil bg-warm-white p-3.5 text-left hover:border-harbour/30 hover:bg-aqua-mist/40 transition-colors flex flex-col justify-between cursor-pointer"
              >
                <div className="flex items-center justify-between text-slate-soft text-[11px] font-bold uppercase tracking-wider">
                  <span>Career awards</span>
                  <Medal className="h-3.5 w-3.5 text-racing-orange" />
                </div>
                <div>
                  <p className="mt-1.5 text-2xl font-black text-harbour-shadow tabular-nums leading-tight">
                    {awardTotal} {awardTotal === 1 ? "award" : "awards"}
                  </p>
                  <MedalBreakdown
                    medals={medals}
                    extraHonours={extraHonours}
                    className="mt-1"
                  />
                  <p className="mt-1 text-[12px] font-bold text-racing-orange">
                    View awards
                  </p>
                </div>
              </button>
            )}
          </div>
          </div>
          )}
        </div>
      </div>
    </header>
  );
}

/** Medal colours shared with RankMedalBadge and RegattaPrizeWinners. */
const MEDAL_DOTS = [
  { label: "gold", color: "#FFD700" },
  { label: "silver", color: "#C0C0C0" },
  { label: "bronze", color: "#CD7F32" },
] as const;

/**
 * Compact medal breakdown ("●6 ●7 ●5 +1 honour"). Dots plus counts fit a
 * narrow stat card on 390px phones, where "6 gold · 7 silver · 5 bronze ·
 * 1 honour" used to clip before the honour that explains the total.
 */
function MedalBreakdown({
  medals,
  extraHonours = 0,
  className = "",
}: {
  medals?: { gold: number; silver: number; bronze: number } | null;
  extraHonours?: number;
  className?: string;
}) {
  const counts = medals ? [medals.gold, medals.silver, medals.bronze] : [0, 0, 0];
  const items = MEDAL_DOTS.map((dot, index) => ({ ...dot, count: counts[index] })).filter(
    (item) => item.count > 0
  );
  if (!items.length && extraHonours <= 0) return null;
  return (
    <p
      className={`flex flex-wrap items-center gap-x-2.5 gap-y-1 text-[12px] font-semibold text-slate-soft ${className}`}
    >
      {items.map((item) => (
        <span
          key={item.label}
          role="img"
          aria-label={`${item.count} ${item.label} ${item.count === 1 ? "medal" : "medals"}`}
          className="inline-flex items-center gap-1 tabular-nums"
        >
          <span
            aria-hidden="true"
            className="h-2 w-2 rounded-full ring-1 ring-black/10"
            style={{ backgroundColor: item.color }}
          />
          <span aria-hidden="true">{item.count}</span>
        </span>
      ))}
      {extraHonours > 0 && (
        <span className="tabular-nums">
          +{extraHonours} {extraHonours === 1 ? "honour" : "honours"}
        </span>
      )}
    </p>
  );
}

function BoardSummaryCards({
  summary,
  awardTotal,
  medals,
  extraHonours,
  onViewAwards,
}: {
  summary: NonNullable<HeroAthleteCardProps["boardSummary"]>;
  awardTotal: number;
  medals?: { gold: number; silver: number; bronze: number } | null;
  extraHonours: number;
  onViewAwards?: () => void;
}) {
  return (
    <div className="flex flex-col gap-2.5">
      <div className="rounded-2xl border border-cool-veil bg-sailcloth/70 p-4 sm:p-5">
        <div className="flex items-center justify-between gap-3 text-slate-soft text-[12px] font-bold uppercase tracking-wider">
          <span>Best finish</span>
          <Trophy className="h-4 w-4 text-harbour" />
        </div>
        {summary.bestFinishLabel ? (
          <>
            <p className="mt-2 text-4xl sm:text-5xl font-black tabular-nums tracking-tight text-harbour-shadow">
              {summary.bestFinishLabel}
            </p>
            {summary.bestFinishEvent && (
              <p className="mt-2 text-[13px] font-medium text-slate-soft">
                {summary.bestFinishEvent}
              </p>
            )}
          </>
        ) : (
          <p className="mt-3 text-[15px] font-semibold text-charcoal leading-snug">
            No recorded finish yet.
          </p>
        )}
      </div>

      <div
        className={`grid gap-2.5 ${
          awardTotal > 0 ? "grid-cols-2" : "grid-cols-1"
        }`}
      >
        <div className="rounded-xl border border-cool-veil bg-warm-white p-3.5">
          <p className="text-slate-soft text-[11px] font-bold uppercase tracking-wider">
            Season events
          </p>
          <p className="mt-1.5 text-2xl font-black text-harbour-shadow tabular-nums leading-tight">
            {summary.seasonEventCount}
          </p>
          <p className="mt-1 text-[13px] font-medium text-slate-soft">
            {summary.seasonYear} {summary.label}
          </p>
        </div>

        {awardTotal > 0 && (
          <button
            type="button"
            onClick={() => onViewAwards?.()}
            className="rounded-xl border border-cool-veil bg-warm-white p-3.5 text-left hover:border-harbour/30 hover:bg-aqua-mist/40 transition-colors"
          >
            <div className="flex items-center justify-between text-slate-soft text-[11px] font-bold uppercase tracking-wider">
              <span>Career awards</span>
              <Medal className="h-3.5 w-3.5 text-racing-orange" />
            </div>
            <p className="mt-1.5 text-2xl font-black text-harbour-shadow tabular-nums leading-tight">
              {awardTotal}
            </p>
            <MedalBreakdown medals={medals} extraHonours={extraHonours} className="mt-1" />
          </button>
        )}
      </div>
    </div>
  );
}

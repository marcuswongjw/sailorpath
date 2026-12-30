"use client";

import { isProfileIlcaClass, profileIlcaLabel } from "@/lib/profileClasses";

import Link from "next/link";
import {
  ChevronDown,
  ChevronRight,
  StickyNote,
  Trophy,
  FileText,
  ImageIcon,
  CheckCircle2,
  ExternalLink,
  BookOpen,
} from "lucide-react";
import { qualifyingParticipation } from "@/lib/qualifyingParticipation";
import { formatEventWhen } from "@/lib/profileUi";
import {
  buildResultTags,
  fleetLabelForResult,
  ilcaHighPointsForResult,
  profileBoatClassGroup,
  type ProfileResult,
} from "@/lib/profileAnalytics";
import { fleetPillClass } from "./helpers";
import type { RaceObservationForm as RaceObservationFormType } from "./RaceObservationForm";
import type { ObservationItem } from "./types";

export type ProfileRegattaRowProps = {
  res: ProfileResult;
  currentSailorId?: string;
  idx: number;
  expandedRegattaId: string | null;
  primaryIsIlca: boolean;
  ownerView: boolean;
  awards: unknown[];
  showEquipment: boolean;
  gearByRegatta: Record<string, { category: string; brand: string | null; label: string | null }[]>;
  goldEntryDate: string | null;
  demoMode: boolean;
  personalBusy: boolean;
  personalMsg: string | null;
  hasPrivateAccess: boolean;
  observations: ObservationItem[];
  obsForm: RaceObservationFormType;
  editingObsId: string | null;
  obsBusy: boolean;
  obsMsg: string | null;
  onToggle: (regattaId: string) => void;
  onDeleteResult: (res: ProfileResult) => void;
  setExpandedRegattaId: (id: string | null) => void;
  onObsFormChange: (form: RaceObservationFormType) => void;
  onObsSave: (regattaId: string) => void;
  onObsCancel: () => void;
  onObsDelete: (o: ObservationItem) => void;
  onObsEdit: (o: ObservationItem, regattaId: string) => void;
  onObsDemoDelete: (regattaId: string, raceNumber: number) => void;
};

/**
 * A single regatta result row in the profile results table, with expandable
 * evidence, published race scores, and race observation sections.
 */
export function ProfileRegattaRow({
  res,
  currentSailorId,
  idx,
  expandedRegattaId,
  primaryIsIlca,
  ownerView,
  awards,
  showEquipment,
  gearByRegatta,
  goldEntryDate,
  demoMode,
  personalBusy,
  hasPrivateAccess,
  observations,
  onToggle,
  onDeleteResult,
}: ProfileRegattaRowProps) {
  const regattaId = String(res.regattaId || res.id || idx);
  const rank = res.rank != null ? Number(res.rank) : null;
  const dns = Boolean(res.isDns || res.isDNS);
  const boatGroup = profileBoatClassGroup(
    (res as ProfileResult).boatClass
  );
  const isIlcaRow = isProfileIlcaClass(boatGroup);
  const fleet = isIlcaRow
    ? profileIlcaLabel(boatGroup as "ilca4" | "ilca6" | "ilca7")
    : fleetLabelForResult(res, goldEntryDate);
  const showRightClassColumn = primaryIsIlca;
  const slug = res.regattaSlug || res.id;
  const expanded = expandedRegattaId === regattaId;
  const raceNotes: ObservationItem[] = observations
    .filter((o) => {
      if (o.regattaId !== regattaId) return false;
      if (!ownerView && !hasPrivateAccess && o.isPrivate !== false) return false;
      return true;
    })
    .sort((a, b) => Number(a.raceNumber ?? 0) - Number(b.raceNumber ?? 0));
  const officialRaces = (res.raceResults || []).slice().sort(
    (a, b) => a.raceNumber - b.raceNumber
  );
  const fleetSize = res.totalFleetSize ?? res.fleetSize;
  const qualifyingCount = qualifyingParticipation(res.regattaSlug);
  const canExpand =
    officialRaces.length > 0 ||
    raceNotes.length > 0 ||
    Boolean(res.evidenceUrl || res.officialUrl || res.evidenceNotes);
  const canLink =
    slug &&
    String(slug).length > 2 &&
    !String(slug).startsWith("log-");
  const regattaHref = isIlcaRow
    ? `/sg/ilca/regattas/${slug}`
    : `/sg/optimist/regattas/${slug}`;
  const nett =
    res.nettScore != null &&
    Number.isFinite(Number(res.nettScore))
      ? Number(res.nettScore)
      : null;
  const ilcaPts = isIlcaRow
    ? ilcaHighPointsForResult(res as ProfileResult)
    : null;
  const leftValue = dns ? "DNS" : rank != null ? String(rank) : "—";
  const midValue = isIlcaRow
    ? dns
      ? "0"
      : ilcaPts != null
        ? String(ilcaPts)
        : "—"
    : nett != null
      ? String(nett)
      : "—";
  const tags = buildResultTags(res, goldEntryDate);
  const showFleetSizeUnderPlace =
    fleetSize != null &&
    Number(fleetSize) > 0 &&
    leftValue !== "—";
  const crewMembers = (res.participants || [])
    .slice()
    .sort((a, b) => a.displayOrder - b.displayOrder);
  const crewLabel =
    crewMembers.length > 1
      ? crewMembers
          .map((member) => {
            const name = member.sailorName || member.sourceName;
            return member.role === "unknown" ? name : `${name} (${member.role})`;
          })
          .join(" / ")
      : null;

  return (
    <div
      key={regattaId + String(idx)}
      id={`profile-result-${regattaId}`}
      role="group"
      aria-label={`Result: ${res.regattaName || "Regatta"}`}
      tabIndex={-1}
      className="scroll-mt-28 focus-visible:outline-2 focus-visible:outline-harbour"
    >
      <div
        role={canExpand ? "button" : undefined}
        aria-expanded={canExpand ? expanded : undefined}
        tabIndex={canExpand ? 0 : undefined}
        onClick={
          canExpand
            ? () => onToggle(regattaId)
            : undefined
        }
        onKeyDown={
          canExpand
            ? (e) => {
                if (e.key === "Enter" || e.key === " ") {
                  e.preventDefault();
                  onToggle(regattaId);
                }
              }
            : undefined
        }
        className={`grid gap-3 items-start px-4 sm:px-5 py-3.5 ${
          showRightClassColumn
            ? "grid-cols-[1.25rem_3.25rem_1fr_auto]"
            : "grid-cols-[1.25rem_3.25rem_1fr]"
        } ${
          canExpand
            ? "cursor-pointer hover:bg-sailcloth/60 transition-colors"
            : "cursor-default"
        } ${
          showRightClassColumn
            ? "sm:grid-cols-[1.25rem_3.25rem_1fr_3.5rem_4.25rem]"
            : "sm:grid-cols-[1.25rem_3.25rem_1fr_4.5rem]"
        }`}
      >
        <span
          className={`pt-1 ${
            canExpand ? "text-slate-soft" : "text-transparent"
          }`}
          aria-hidden
        >
          {canExpand ? (
            expanded ? (
              <ChevronDown className="h-3.5 w-3.5" />
            ) : (
              <ChevronRight className="h-3.5 w-3.5" />
            )
          ) : (
            <span className="inline-block h-3.5 w-3.5" />
          )}
        </span>
        <span
          className={`tabular-nums pt-0.5 flex flex-col items-start leading-tight ${
            dns
              ? "text-racing-orange font-black"
              : "text-harbour-shadow font-black"
          }`}
          title={
            fleetSize
              ? `Place ${leftValue} of ${fleetSize} sailors in the final fleet`
              : "Finishing place"
          }
        >
          <span className="text-[15px] font-black">
            {leftValue === "DNS" ? "DNS" : leftValue === "—" ? "—" : `#${leftValue}`}
          </span>
          {showFleetSizeUnderPlace && (
              <span className="text-[13px] font-medium text-slate-soft mt-0.5">
                /{fleetSize}
              </span>
            )}
        </span>
        <div className="min-w-0">
          {canLink ? (
            <Link prefetch={false}
              href={regattaHref}
              onClick={(e) => e.stopPropagation()}
              className="text-[13px] font-bold text-harbour-shadow line-clamp-2 sm:truncate block hover:text-harbour"
            >
              {res.regattaName}
            </Link>
          ) : (
            <p className="text-[13px] font-bold text-harbour-shadow line-clamp-2 sm:truncate">
              {res.regattaName}
            </p>
          )}
          <p className="text-[13px] text-slate-soft truncate mt-0.5 font-medium">
            {[
              res.geography,
              formatEventWhen(res.regattaDate as string),
              !showFleetSizeUnderPlace && fleetSize
                ? `${fleetSize} boats`
                : null,
            ]
              .filter(Boolean)
              .join(" · ")}
          </p>
          {qualifyingCount != null && (
            <p className="mt-0.5 text-[13px] text-slate-soft">{qualifyingCount} sailors in qualifying</p>
          )}
          {crewLabel && (
            <div className="mt-1 flex flex-wrap items-center gap-x-1.5 gap-y-0.5 text-[11px] font-semibold text-harbour">
              <span>Crew entry ·</span>
              {crewMembers.map((member, i) => {
                const name = member.sailorName || member.sourceName;
                const roleSuffix = member.role !== "unknown" ? ` (${member.role})` : "";
                const isCurrentSailor = Boolean(currentSailorId && member.sailorId === currentSailorId);
                return (
                  <span key={member.sailorId || member.handle || i} className="inline-flex items-center">
                    {i > 0 && <span className="mr-1 text-slate-soft">/</span>}
                    {member.handle && !isCurrentSailor ? (
                      <Link prefetch={false}
                        href={`/sailors/${member.handle}`}
                        onClick={(e) => e.stopPropagation()}
                        className="hover:underline font-bold text-harbour-shadow hover:text-harbour transition-colors"
                      >
                        {name}{roleSuffix}
                      </Link>
                    ) : (
                      <span className={isCurrentSailor ? "font-bold text-harbour" : ""}>
                        {name}{roleSuffix}
                      </span>
                    )}
                  </span>
                );
              })}
              {res.entrySailNumber ? <span className="text-slate-soft font-normal">· Sail {res.entrySailNumber}</span> : null}
            </div>
          )}
          {/* Mobile: complementary score only */}
          {(() => {
            const mobileSecondary = isIlcaRow
              ? !dns && midValue !== "—"
                ? `${midValue} pts`
                : null
              : !dns && midValue !== "—"
                ? `Nett ${midValue}`
                : null;
            return mobileSecondary ? (
              <p className="sm:hidden text-[13px] text-slate-soft mt-1 tabular-nums font-semibold">
                {mobileSecondary}
              </p>
            ) : null;
          })()}
          {tags.length > 0 && (
            <div className="mt-1.5 flex flex-wrap gap-1">
              {tags.map((t) => (
                <span
                  key={t.label}
                  className={`rounded-md px-1.5 py-px text-[11px] font-bold border ${t.className}`}
                >
                  {t.label}
                </span>
              ))}
            </div>
          )}
          {(() => {
            const regAwards = (awards as Record<string, unknown>[]).filter(
              (a) =>
                a.regattaSlug === res.regattaSlug ||
                (res.regattaName &&
                  String(a.regattaName || "").toLowerCase().trim() ===
                    String(res.regattaName).toLowerCase().trim())
            );
            if (!regAwards.length) return null;
            return (
              <div className="mt-1.5 flex flex-wrap gap-1.5">
                {regAwards.map((a) => (
                  <span
                    key={String(a.id)}
                    className="inline-flex items-center gap-1 rounded-md border border-amber-300 bg-amber-50 px-2 py-0.5 text-[11px] font-bold text-amber-900 shadow-2xs"
                    title={`Official Prize: ${String(a.prizeTitle)} (${String(a.categoryName)})`}
                  >
                    <Trophy className="h-3 w-3 text-amber-600" />
                    <span>{String(a.prizeTitle)}</span>
                    <span className="text-amber-700">· {String(a.categoryName)}</span>
                  </span>
                ))}
              </div>
            );
          })()}
          {(() => {
            if (!showEquipment) return null;
            const gear = gearByRegatta[regattaId] || [];
            const compact = gear
              .filter(
                (g) =>
                  g.category === "hull" || g.category === "sail"
              )
              .slice(0, 3);
            if (!compact.length) return null;
            return (
              <p
                className="mt-1.5 text-[13px] text-slate-soft flex flex-wrap items-center gap-x-2 gap-y-0.5 font-medium"
                title="Equipment used at this regatta"
              >
                {compact.map((g, i) => {
                  const icon =
                    g.category === "hull" ? "🛶" : "⛵";
                  const name =
                    g.category === "sail"
                      ? [
                          g.brand || "Sail",
                          g.label ? `#${g.label}` : null,
                        ]
                          .filter(Boolean)
                          .join(" ")
                      : [g.brand, g.label]
                          .filter(Boolean)
                          .join(" · ") || "Hull";
                  return (
                    <span key={`${g.category}-${i}`}>
                      {icon} {name}
                    </span>
                  );
                })}
              </p>
            );
          })()}
          {raceNotes.length > 0 && (
            <span className="mt-1.5 inline-flex items-center gap-1 rounded-md border border-harbour/30 bg-aqua-mist px-2 py-0.5 text-[11px] font-bold text-harbour">
              <StickyNote className="h-3 w-3" />
              {raceNotes.length} reflection
              {raceNotes.length === 1 ? "" : "s"}
            </span>
          )}
        </div>
        <span
          className={`hidden sm:flex flex-col items-end text-right tabular-nums pt-0.5 leading-tight ${
            isIlcaRow ? "text-charcoal font-bold" : "text-slate-soft font-semibold"
          }`}
        >
          <span className="text-[13px]">
            {isIlcaRow && midValue !== "—" && midValue !== "DNS"
              ? `#${midValue}`
              : midValue}
          </span>
          {isIlcaRow &&
            fleetSize != null &&
            Number(fleetSize) > 0 &&
            midValue !== "—" && (
              <span className="text-[13px] font-medium text-slate-soft mt-0.5">
                /{fleetSize}
              </span>
            )}
        </span>
        {showRightClassColumn && (
          <span className="flex items-center justify-end pt-0.5">
            {isIlcaRow ? (
              <span
                className={`rounded-full px-2 py-0.5 text-[13px] font-bold ${fleetPillClass(fleet)}`}
              >
                {fleet === "—" ? "—" : fleet}
              </span>
            ) : null}
          </span>
        )}
      </div>

      {ownerView && !demoMode && res.canEditPersonalResult === true && res.resultId && (
          <button
            type="button"
            disabled={personalBusy}
            onClick={() => onDeleteResult(res)}
            className="ml-14 mb-2 text-[10px] font-medium text-rose-600"
          >
            Remove
          </button>
        )}
      {ownerView &&
        !demoMode &&
        currentSailorId &&
        res.resultId &&
        res.canEditPersonalResult !== true && (
          <Link
            href={`/athlete?id=${encodeURIComponent(currentSailorId)}&tab=results&result=${encodeURIComponent(res.resultId)}`}
            className="ml-14 mb-2 inline-flex text-[10px] font-medium text-harbour"
          >
            Attach evidence
          </Link>
        )}

      {expanded && canExpand && (
        <div className="px-4 sm:px-5 pb-4 space-y-3 border-t border-cool-veil bg-sailcloth/50">
          {/* Official Evidence & Results Document Block */}
          {(res.evidenceUrl || res.officialUrl || res.evidenceNotes) && (
            <div className="mt-3 rounded-xl border border-cool-veil bg-warm-white p-3.5 space-y-2 shadow-2xs">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="text-[12px] font-bold text-slate-soft uppercase tracking-wider flex items-center gap-1.5">
                  <FileText className="h-3.5 w-3.5 text-harbour" />
                  Official Evidence & Score Verification
                </span>
                {res.verificationStatus === "verified" ? (
                  <span className="inline-flex items-center gap-1 text-[11px] font-bold text-emerald-700 bg-emerald-50 border border-emerald-200 rounded-full px-2 py-0.5">
                    <CheckCircle2 className="h-3 w-3" />
                    Verified Score
                  </span>
                ) : res.verificationStatus === "pending_review" ? (
                  <span className="inline-flex items-center gap-1 text-[11px] font-bold text-sky-700 bg-sky-50 border border-sky-200 rounded-full px-2 py-0.5">
                    <FileText className="h-3 w-3" />
                    Evidence Attached · Awaiting Review
                  </span>
                ) : (
                  <span className="text-[11px] font-bold text-amber-700 bg-amber-50 border border-amber-200 rounded-full px-2 py-0.5">
                    Self-Reported Score
                  </span>
                )}
              </div>

              <div className="flex flex-wrap items-center gap-3 text-xs pt-1">
                {res.evidenceUrl && (
                  <a
                    href={res.evidenceUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1.5 text-harbour hover:underline font-bold text-[11px]"
                  >
                    {res.evidenceType === "image" ? (
                      <ImageIcon className="h-3.5 w-3.5" />
                    ) : (
                      <FileText className="h-3.5 w-3.5" />
                    )}
                    <span>{res.evidenceName || "View Uploaded Evidence"}</span>
                  </a>
                )}
                {res.officialUrl && (
                  <a
                    href={res.officialUrl}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1.5 text-indigo-600 hover:underline font-bold text-[11px]"
                  >
                    <ExternalLink className="h-3.5 w-3.5" />
                    <span>Official Results Webpage</span>
                  </a>
                )}
              </div>

              {res.evidenceNotes && (
                <p className="text-xs text-charcoal italic border-t border-cool-veil pt-1.5 mt-1">
                  &ldquo;{res.evidenceNotes}&rdquo;
                </p>
              )}
            </div>
          )}

          {officialRaces.length > 0 && (
            <div className="pt-3 space-y-2">
              <div className="flex items-center gap-2 text-[12px] font-bold text-slate-soft uppercase tracking-wider">
                <Trophy className="h-3.5 w-3.5 text-harbour" />
                Published race scores
              </div>
              <div className="grid grid-cols-2 sm:grid-cols-4 gap-2">
                {officialRaces.map((race) => (
                  <div
                    key={race.raceNumber}
                    className="rounded-lg border border-cool-veil bg-warm-white px-3 py-2 shadow-2xs"
                  >
                    <p className="text-[13px] text-slate-soft font-medium">Race {race.raceNumber}</p>
                    <p className="text-sm font-black text-harbour-shadow tabular-nums">
                      {race.rawValue || race.score}
                    </p>
                    {race.scoringCode && (
                      <p className="text-[13px] font-bold text-racing-orange">
                        {race.scoringCode}
                      </p>
                    )}
                  </div>
                ))}
              </div>
            </div>
          )}
          {raceNotes.length > 0 && (
            <div className="pt-3 space-y-2">
              <div className="flex items-center justify-between gap-2">
                <div className="flex items-center gap-2 text-[12px] font-bold text-slate-soft uppercase tracking-wider">
                  <BookOpen className="h-3.5 w-3.5 text-racing-orange" />
                  Reflections
                </div>
                {ownerView && !demoMode && currentSailorId && (
                  <Link
                    href={`/athlete?id=${encodeURIComponent(currentSailorId)}`}
                    className="text-xs font-semibold text-harbour hover:underline"
                  >
                    Manage in Logbook →
                  </Link>
                )}
              </div>
              <ul className="space-y-2">
                {raceNotes.map((o) => (
                  <li
                    key={String(
                      o.id || `${o.regattaId}-${o.raceNumber}`
                    )}
                    className="rounded-lg border border-cool-veil bg-warm-white px-3 py-2 shadow-2xs"
                  >
                    <div className="flex items-center justify-between gap-2">
                      <span className="text-xs font-bold text-harbour-shadow">
                        Race {String(o.raceNumber)}
                      </span>
                      <span className="text-[13px] font-mono text-slate-soft">
                        {o.position != null
                          ? `Score ${o.position}`
                          : "—"}
                        {o.wind ? ` · ${o.wind}` : ""}
                        {o.isPrivate ? " · private" : ""}
                      </span>
                    </div>
                    {o.note ? (
                      <p className="text-xs text-charcoal mt-1 leading-relaxed">
                        {String(o.note)}
                      </p>
                    ) : null}
                  </li>
                ))}
              </ul>
            </div>
          )}
          {raceNotes.length === 0 && ownerView && !demoMode && currentSailorId && (
            <div className="pt-2 flex items-center justify-end">
              <Link
                href={`/athlete?id=${encodeURIComponent(currentSailorId)}`}
                className="text-xs font-semibold text-harbour hover:underline"
              >
                Add reflection in Logbook →
              </Link>
            </div>
          )}
        </div>
      )}
    </div>
  );
}

"use client";

import { useEffect, useRef } from "react";
import { ClaimPanel } from "@/components/sailor-profile/ClaimPanel";
import { trackClientUsage } from "@/lib/clientUsage";
import { claimLoginPath, normalizeClaimRef } from "@/lib/claimJourney";
import { takeClaimAuthReturn } from "@/lib/claimTelemetry";
import dynamic from "next/dynamic";
import {
  type SailorRecordProps,
  type RegattaResultItem,
  type ObservationItem,
  type SailorProfileViewProps,
  HeroAthleteCard,
  ProfileClassNavigation,
  ProfileAwardsCabinet,
  ProfileOverviewTab,
  ProfileResultsTab,
  type ProfileSectionTab,
} from "@/components/sailor-profile";
import { useSailorProfileState } from "@/components/sailor-profile/useSailorProfileState";
import { publicCountryName, sailorProfileTitle } from "@/lib/publicSeo";

const EquipmentInventory = dynamic(
  () =>
    import("@/components/EquipmentInventory").then((m) => m.EquipmentInventory),
  {
    ssr: false,
    loading: () => (
      <div className="h-40 w-full animate-pulse rounded-2xl bg-sailcloth border border-cool-veil" />
    ),
  }
);

const ProfileOwnerEditor = dynamic(
  () =>
    import("@/components/sailor-profile/ProfileOwnerEditor").then(
      (m) => m.ProfileOwnerEditor
    ),
  { ssr: false }
);

const ProfileJourneyPanel = dynamic(
  () =>
    import("@/components/sailor-profile/ProfileJourneyPanel").then(
      (m) => m.ProfileJourneyPanel
    )
);

export type {
  SailorRecordProps,
  RegattaResultItem,
  ObservationItem,
  SailorProfileViewProps,
};

export function SailorProfileView(props: SailorProfileViewProps) {
  const {
    cardClass,
    router,
    initialSailor,
    canClaim,
    isOwner,
    isLoggedIn,
    profileClaimed,
    demoMode,
    demoRole,
    onDemoClaim,
    profileVerified,
    publicVisibility,
    setPublicVisibility,
    claimStatus,
    setClaimStatus,
    claimMsg,
    setClaimMsg,
    claimPanelOpen,
    setClaimPanelOpen,
    editing,
    setEditing,
    previewPublic,
    setPreviewPublic,
    saveBusy,
    saveMsg,
    expandedRegattaId,
    setExpandedRegattaId,
    observations,
    setObservations,
    obsForm,
    setObsForm,
    editingObsId,
    obsBusy,
    obsMsg,
    form,
    setForm,
    displaySailor,
    results,
    personalBusy,
    personalMsg,
    avatarBusy,
    avatarMsg,
    avatarStatus,
    journeyDraft,
    setJourneyDraft,
    journeyBusy,
    journeyMsg,
    showAllResults,
    setShowAllResults,
    optimistScope,
    setOptimistScope,
    resultsTab,
    setResultsTab,
    sectionTab,
    setSectionTab,
    dismissSailorTip,
    setDismissSailorTip,
    gearByRegatta,
    setGearByRegatta,
    ownerView,
    hasPrivateAccess,
    showWeight,
    showEquipment,
    saveProfile,
    saveBio,
    uploadAvatar,
    removeAvatar,
    resetObsForm,
    startEditObservation,
    saveObservation,
    addJourneyItem,
    removeJourneyItem,
    updateJourneyItem,
    deletePersonalResult,
    deleteObservation,
    leftOptimistYear,
    preferIlcaFirst,
    analytics,
    bornYear,
    showFullDob,
    fullDobLabel,
    optimistResults,
    activeIlcaResults,
    hasIlcaResults,
    dualClass,
    showOptimistScopeFilter,
    ilcaTenure,
    activeResultsList,
    visibleResults,
    hasMoreResults,
    seriesDnsCount,
    primaryIsIlca,
    sailDisplay,
    sailIlca4,
    boardNumber,
    noc,
    activeStanding,
    standingIsIlca,
    showRankSection,
    activeBoatClass,
    onBoardClass,
    boardSummary,
    classChoices,
    selectedClassLabel,
    visibleAwards,
    displayMedals,
    showEquipmentSection,
    trendPoints,
    trendMode,
    trendGoldEntry,
    trendCaption,
    trendCountry,
    setTrendCountry,
    trendCountryOptions,
    displayJourney,
    showUnclaimedBanner,
  } = useSailorProfileState(props);

  const pendingResultFocus = useRef<string | null>(null);
  const trackedClaimOpen = useRef(false);

  useEffect(() => {
    if (resultsTab === "journey") return;
    document.title = sailorProfileTitle(
      displaySailor.name,
      selectedClassLabel,
      publicCountryName(displaySailor.nationality),
    );
  }, [displaySailor.name, displaySailor.nationality, resultsTab, selectedClassLabel]);

  useEffect(() => {
    if (!isLoggedIn || demoMode || (!props.initialClaimOpen && !claimPanelOpen)) return;
    const journeyId = takeClaimAuthReturn();
    if (journeyId) trackClientUsage("claim_auth_return", "/claim-flow", { journeyId });
  }, [isLoggedIn, demoMode, props.initialClaimOpen, claimPanelOpen]);

  useEffect(() => {
    const isOpen = claimPanelOpen && canClaim && !demoMode && claimStatus !== "pending";
    if (isOpen && !trackedClaimOpen.current) {
      trackedClaimOpen.current = true;
      trackClientUsage("claim_form_open", null, {
        ref: props.claimRef || null,
      });
      trackClientUsage("claim_form_view", "/claim-flow", { ref: props.claimRef || null });
    } else if (!isOpen) {
      trackedClaimOpen.current = false;
    }
  }, [claimPanelOpen, canClaim, demoMode, claimStatus, props.claimRef]);

  useEffect(() => {
    if (sectionTab !== "results" || !pendingResultFocus.current) return;
    const row = document.getElementById(`profile-result-${pendingResultFocus.current}`);
    if (!row) return;
    pendingResultFocus.current = null;
    row.focus({ preventScroll: true });
    row.scrollIntoView?.({
      behavior: window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ? "instant" : "smooth",
      block: "start",
    });
  }, [sectionTab, expandedRegattaId]);

  useEffect(() => {
    if (claimPanelOpen && canClaim && claimStatus !== "pending") {
      document.getElementById("profile-claim-form")?.scrollIntoView?.({
        behavior: window.matchMedia?.("(prefers-reduced-motion: reduce)").matches ? "instant" : "smooth",
        block: "start",
      });
    }
  }, [claimPanelOpen, canClaim, claimStatus]);

  return (
    <div
      id="profile-hero"
      className="mx-auto max-w-5xl px-3 sm:px-6 py-6 sm:py-10 flex-1 w-full min-w-0 space-y-4 sm:space-y-5 bg-sailcloth text-charcoal overflow-x-clip"
    >
      {previewPublic && (
        <div role="status" className="rounded-xl border border-harbour bg-aqua-mist px-4 py-3 text-sm font-semibold text-harbour-shadow">
          You are viewing the public profile. Private notes and equipment are hidden.
        </div>
      )}
      {/* Coach squad context strip (demo) */}
      {demoMode && demoRole === "coach" && (
        <div className="rounded-2xl border border-harbour/25 bg-aqua-mist/50 px-4 py-3 flex flex-wrap items-center gap-x-4 gap-y-1.5 text-xs text-charcoal shadow-xs">
          <span className="font-bold text-harbour">Squad context</span>
          <span className="text-slate-soft">
            Avg. finish:{" "}
            <span className="font-semibold text-charcoal">3.6</span>
            <span className="text-slate-soft"> · Squad avg: 5.2</span>
          </span>
          <span className="text-slate-soft">
            <span className="font-semibold text-charcoal">#3</span> of 100 nationally
            <span className="text-slate-soft"> · </span>
            <span className="font-semibold text-harbour">#1 of 12</span> in squad
          </span>
        </div>
      )}

      {/* ── Hero Athlete Card ─────────────────────────────────── */}
      <HeroAthleteCard
        displaySailor={displaySailor}
        activeStanding={activeStanding}
        standingIsIlca={standingIsIlca}
        dualClass={dualClass}
        selectedBoatClass={activeBoatClass}
        preferIlcaFirst={preferIlcaFirst}
        optimistCount={optimistResults.length}
        ilcaCount={activeIlcaResults.length}
        onSelectBoatClass={(cls) => {
          setResultsTab(cls);
          setShowAllResults(false);
        }}
        onViewAwards={() => setSectionTab("awards")}
        medals={displayMedals}
        awardsCount={visibleAwards.length}
        activeResultsCount={activeResultsList.length}
        classChoices={classChoices.length ? classChoices : undefined}
        selectedClassId={resultsTab}
        onSelectClass={(cls) => {
          setResultsTab(cls as typeof resultsTab);
          setShowAllResults(false);
        }}
        boardSummary={boardSummary}
        profileClaimed={profileClaimed}
        profileVerified={profileVerified}
        showUnclaimedBanner={showUnclaimedBanner}
        canClaim={canClaim}
        claimStatus={claimStatus}
        claimMsg={claimMsg}
        claimRef={props.claimRef}
        claimPanelOpen={claimPanelOpen}
        onToggleClaimPanel={() => {
          if (!claimPanelOpen && !demoMode) {
            trackClientUsage("claim_cta_click", null, {
              ref: normalizeClaimRef(props.claimRef),
            });
          }
          setClaimPanelOpen(!claimPanelOpen);
        }}
        onRequestAccess={() => {
          if (demoMode) {
            onDemoClaim?.();
            return;
          }
          trackClientUsage("claim_cta_click", null, {
            ref: normalizeClaimRef(props.claimRef),
          });
          if (!isLoggedIn) {
            router.push(claimLoginPath(displaySailor.handle || "", props.claimRef));
            return;
          }
          setClaimPanelOpen(true);
        }}
        onDemoClaim={onDemoClaim}
        demoMode={demoMode}
        isLoggedIn={isLoggedIn}
        isOwner={isOwner}
        ownerView={ownerView}
        previewPublic={previewPublic}
        onTogglePreviewPublic={() => {
          setPreviewPublic((p) => {
            const next = !p;
            if (next) {
              setEditing(false);
              setExpandedRegattaId(null);
            }
            return next;
          });
        }}
        editing={editing}
        onToggleEditing={() => setEditing((e) => !e)}
        avatarBusy={avatarBusy}
        avatarMsg={avatarMsg}
        avatarStatus={avatarStatus}
        onUploadAvatar={(f) => void uploadAvatar(f)}
        onRemoveAvatar={() => void removeAvatar()}
        onSaveBio={saveBio}
        showWeight={showWeight}
        bornYear={bornYear}
        fullDobLabel={fullDobLabel}
        showFullDob={showFullDob}
        leftOptimistYear={leftOptimistYear}
        sailDisplay={sailDisplay}
        sailIlca4={sailIlca4}
        boardNumber={boardNumber}
        noc={noc}
        totalRegattasCount={results.length}
        followControl={props.followControl}
      />

      {/* Claim panel */}
      {claimPanelOpen && canClaim && !demoMode && claimStatus !== "pending" && (
        <section id="profile-claim-form" aria-label="Claim sailor profile" className="scroll-mt-28">
          <ClaimPanel
            sailorId={initialSailor.id}
            sailorName={displaySailor.name}
            sailNumber={displaySailor.sailNumber}
            claimRef={props.claimRef}
            onClose={() => setClaimPanelOpen(false)}
            onResult={(status, msg) => {
              setClaimStatus(status);
              setClaimMsg(msg);
            }}
          />
        </section>
      )}

      {/* Unified Edit Profile Modal (lazy-loaded only while editing) */}
      {ownerView && editing && (
        <ProfileOwnerEditor
          isOpen
          onClose={() => setEditing(false)}
          form={form}
          setForm={setForm}
          publicVisibility={publicVisibility}
          setPublicVisibility={setPublicVisibility}
          saveBusy={saveBusy}
          saveMsg={saveMsg}
          onSave={() => void saveProfile()}
        />
      )}

      <ProfileClassNavigation
        dualClass={dualClass}
        preferIlcaFirst={preferIlcaFirst}
        activeTab={resultsTab}
        sectionTab={sectionTab}
        optimistCount={optimistResults.length}
        ilcaCount={activeIlcaResults.length}
        journeyCount={displayJourney.length}
        awardsCount={visibleAwards.length}
        resultsCount={activeResultsList.length}
        showStanding={showRankSection}
        showEquipment={showEquipmentSection}
        showMilestones={displayJourney.length > 0 || ownerView}
        classLabel={selectedClassLabel}
        onTabChange={(tab) => {
          setResultsTab(tab);
          if (tab === "journey") {
            setSectionTab("journey");
          }
          setShowAllResults(false);
        }}
        onSectionTabChange={(tab) => {
          setSectionTab(tab);
        }}
      />

      {/* ── OVERVIEW TAB ────────────────────────────────────────── */}
      {sectionTab === "overview" && (
        <div
          role="tabpanel"
          id="profile-panel-overview"
          aria-labelledby="profile-tab-overview"
        >
          <ProfileOverviewTab
            activeStanding={activeStanding ?? null}
            standingIsIlca={standingIsIlca}
            seriesDnsCount={seriesDnsCount}
            cardClass={cardClass}
            resultsTab={resultsTab}
            trendPoints={trendPoints}
            trendMode={trendMode}
            trendGoldEntry={trendGoldEntry}
            trendCaption={trendCaption}
            trendCountry={trendCountry}
            setTrendCountry={setTrendCountry}
            trendCountryOptions={trendCountryOptions}
            activeResultsList={activeResultsList}
            primaryIsIlca={primaryIsIlca}
            classLabel={selectedClassLabel}
            hideStanding={onBoardClass || !showRankSection}
            onNavigateTab={(tab) => setSectionTab(tab as ProfileSectionTab)}
            onOpenResult={(regattaId) => {
              pendingResultFocus.current = regattaId;
              setExpandedRegattaId(regattaId);
              setSectionTab("results");
            }}
          />
        </div>
      )}

      {/* ── REGATTAS TAB ────────────────────────────────────────── */}
      {sectionTab === "results" && (
        <div
          role="tabpanel"
          id="profile-panel-results"
          aria-labelledby="profile-tab-results"
        >
          <ProfileResultsTab
          cardClass={cardClass}
          resultsTab={resultsTab}
          classLabel={selectedClassLabel}
          resultsTitle={
            `Regatta results · ${selectedClassLabel}`
          }
          dualClass={dualClass}
          activeResultsList={activeResultsList}
          visibleResults={visibleResults}
          hasMoreResults={hasMoreResults}
          showAllResults={showAllResults}
          onShowAllToggle={() => setShowAllResults((v) => !v)}
          optimistScope={optimistScope}
          showOptimistScopeFilter={showOptimistScopeFilter}
          onOptimistScopeChange={(scope) => {
            setOptimistScope(scope);
            setShowAllResults(false);
          }}
          ilcaTenure={ilcaTenure}
          primaryIsIlca={primaryIsIlca}
          ownerView={ownerView}
          dismissSailorTip={dismissSailorTip}
          onDismissSailorTip={() => setDismissSailorTip(true)}
          demoMode={demoMode}
          demoRole={demoRole}
          sailorId={initialSailor.id}
          awards={visibleAwards}
          showEquipment={showEquipment}
          gearByRegatta={gearByRegatta}
          goldEntryDate={analytics.goldEntryDate}
          personalBusy={personalBusy}
          personalMsg={personalMsg}
          hasPrivateAccess={hasPrivateAccess}
          observations={observations}
          obsForm={obsForm}
          editingObsId={editingObsId}
          obsBusy={obsBusy}
          obsMsg={obsMsg}
          expandedRegattaId={expandedRegattaId}
          onToggleExpand={(id) => setExpandedRegattaId(expandedRegattaId === id ? null : id)}
          onDeleteResult={(r) => void deletePersonalResult(r)}
          setExpandedRegattaId={setExpandedRegattaId}
          onObsFormChange={(f) => setObsForm(f)}
          onObsSave={(id) => void saveObservation(id)}
          onObsCancel={resetObsForm}
          onObsDelete={(o) => void deleteObservation(o)}
          onObsEdit={(o, id) => startEditObservation(o, id)}
          onObsDemoDelete={(regattaId, raceNumber) =>
            setObservations((prev) =>
              prev.filter(
                (x) =>
                  !(
                    x.regattaId === regattaId &&
                    Number(x.raceNumber) === raceNumber
                  )
              )
            )
          }
          displayJourney={displayJourney}
          journeyDraft={journeyDraft}
          setJourneyDraft={setJourneyDraft}
          journeyBusy={journeyBusy}
          journeyMsg={journeyMsg}
          onAddJourney={() => void addJourneyItem()}
          onUpdateJourney={(id, updated, isSystem) =>
            void updateJourneyItem(id, updated, isSystem)
          }
            onRemoveJourney={(id, isSystem) => void removeJourneyItem(id, isSystem)}
          />
        </div>
      )}

      {/* ── AWARDS TAB ─────────────────────────────────────────── */}
      {sectionTab === "awards" && (
        <div
          role="tabpanel"
          id="profile-panel-awards"
          aria-labelledby="profile-tab-awards"
        >
          <div id="profile-awards-tab" className="scroll-mt-28">
            <ProfileAwardsCabinet
              awards={visibleAwards}
              sailorName={displaySailor.name}
              isOwner={ownerView}
            />
          </div>
        </div>
      )}

      {/* ── MILESTONES TAB ──────────────────────────────────────── */}
      {sectionTab === "journey" && (
        <div
          role="tabpanel"
          id="profile-panel-journey"
          aria-labelledby="profile-tab-journey"
        >
          <div id="profile-journey" className="scroll-mt-28">
            <ProfileJourneyPanel
              variant="tab"
              items={displayJourney}
              isOwner={ownerView}
              draft={journeyDraft}
              setDraft={setJourneyDraft}
              busy={journeyBusy}
              message={journeyMsg}
              onAdd={() => void addJourneyItem()}
              onUpdate={(id, updated, isSystem) =>
                void updateJourneyItem(id, updated, isSystem)
              }
              onRemove={(id, isSystem) => void removeJourneyItem(id, isSystem)}
            />
          </div>
        </div>
      )}

      {/* ── EQUIPMENT TAB ───────────────────────────────────────── */}
      {sectionTab === "equipment" && (
        <div
          role="tabpanel"
          id="profile-panel-equipment"
          aria-labelledby="profile-tab-equipment"
        >
          <div id="profile-equipment" className="scroll-mt-28">
          {showEquipmentSection ? (
            <EquipmentInventory
              sailorId={initialSailor.id}
              isOwner={ownerView}
              canSeeEquipment={showEquipment}
              mayHaveIlca={Boolean(
                hasIlcaResults ||
                  displaySailor.sailNumberIlca4 ||
                  displaySailor.ilca4NationalList
              )}
              preferredBoatClass={
                resultsTab === "ilca4"
                  ? "ilca4"
                  : resultsTab === "optimist"
                    ? "optimist"
                    : null
              }
              regattaOptions={(results || [])
                .filter((r) => r.regattaId)
                .map((r) => ({
                  id: String(r.regattaId),
                  name: String(r.regattaName || "Regatta"),
                  date: String(r.regattaDate || "").slice(0, 10),
                }))
                .filter(
                  (r, i, arr) => arr.findIndex((x) => x.id === r.id) === i
                )
                .slice(0, 40)}
              cardClass={cardClass}
              onGearByRegatta={setGearByRegatta}
            />
          ) : (
            <section
              id="profile-equipment-private"
              className={`${cardClass} p-4 sm:p-5`}
            >
              <h2 className="text-[12px] font-bold uppercase tracking-[0.14em] text-slate-soft">
                Equipment
              </h2>
              <p className="mt-2 text-[13px] text-charcoal leading-relaxed">
                Gear is private to the sailor and their linked family — not shown
                on public profiles.
                {showUnclaimedBanner
                  ? " Claim profile to add hull, sail, and foils."
                  : ""}
              </p>
            </section>
          )}
          </div>
        </div>
      )}

      {/* Privacy controls live under Edit profile only (not on Optimist/ILCA/Journey tabs). */}
    </div>
  );
}

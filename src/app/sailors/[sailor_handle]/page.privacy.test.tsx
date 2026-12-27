import { isValidElement, type ReactElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { beforeEach, describe, expect, it, vi } from "vitest";

const m = vi.hoisted(() => ({
  cookies: vi.fn(),
  cached: vi.fn(),
  fresh: vi.fn(),
  auth: vi.fn(),
  claim: vi.fn(),
  results: vi.fn(),
  observations: vi.fn(),
  equipment: vi.fn(),
  follow: vi.fn(),
}));

vi.mock("next/headers", () => ({ cookies: m.cookies }));
vi.mock("next/navigation", () => ({
  notFound: () => { throw new Error("NOT_FOUND"); },
}));
vi.mock("@/db", () => ({ DbUnavailableError: class extends Error {} }));
vi.mock("@/lib/auth", () => ({ getAuthContext: m.auth }));
vi.mock("@/lib/claimAccess", () => ({ canManageSailor: m.claim }));
vi.mock("@/lib/publicShareData", () => ({
  loadShareSailor: m.cached,
  loadShareSailorResults: m.results,
}));
vi.mock("@/lib/queries", () => ({
  getSailorByHandle: m.fresh,
  getSailorSeriesStanding: async () => null,
  getSailorIlcaStanding: async () => null,
  getRaceObservationsForSailor: m.observations,
  getEquipmentLogsForSailor: m.equipment,
}));
vi.mock("@/lib/loadSailorPrizeAwards", () => ({
  loadSailorPrizeAwards: async () => [],
}));
vi.mock("@/lib/sailorPrizes", () => ({
  getSailorPrizes: () => [],
  mergeSailorPrizes: () => [],
}));
vi.mock("@/lib/followedSailorsQuery", () => ({
  getProfileFollowState: m.follow,
}));
vi.mock("@/lib/publicSeo", () => ({
  profilePageJsonLd: () => ({}),
  sailorShareModel: () => ({}),
  shareMetadata: () => ({}),
}));
vi.mock("@/components/sailor-profile/SailorProfileSession", () => ({
  SailorProfileSession: function TestProfileSession() { return null; },
}));
vi.mock("@/components/DbOffline", () => ({
  DbOffline: function TestOffline() { return null; },
}));
vi.mock("@/components/ErrorBoundary", () => ({
  ErrorBoundary: function TestErrorBoundary() { return null; },
}));
vi.mock("@/components/JsonLd", () => ({
  JsonLd: function TestJsonLd() { return null; },
}));

import Page from "./page";
import { SailorProfileSession } from "@/components/sailor-profile/SailorProfileSession";
import { loadSailorProfileSession } from "@/lib/sailorProfileSession";

const handle = "fixture-sailor";
const cachedSailor = {
  id: "fixture-sailor-id",
  name: "Cached public name",
  handle,
  parentId: "account-a",
  nationality: "AUS",
  club: "Public Club",
  sailNumber: "1",
  dob: "2009-01-01",
  weight: 42,
  ownerRelation: "parent",
  school: "PRIVATE_CACHED_SCHOOL",
  instagram: "PRIVATE_CACHED_SOCIAL",
  sailingJourney: '[{"title":"PRIVATE_CACHED_JOURNEY"}]',
  hullBrand: "PRIVATE_CACHED_HULL",
  equipmentNotes: "PRIVATE_CACHED_EQUIPMENT",
  equipmentNotesIlca4: "PRIVATE_CACHED_ILCA_EQUIPMENT",
  showSchoolOnPublicProfile: false,
  showEquipmentOnPublicProfile: false,
  showSocialLinksOnPublicProfile: false,
  showSailingMilestonesOnPublicProfile: false,
};
const freshSailor = {
  ...cachedSailor,
  name: "Fresh public name",
  parentId: "account-b",
  dob: "2009-02-02",
  school: "PRIVATE_FRESH_SCHOOL",
  equipmentNotes: "PRIVATE_FRESH_EQUIPMENT",
};
const privateObservations = [{ note: "PRIVATE_OBSERVATION" }];
const privateEquipmentHistory = [{ notes: "PRIVATE_EQUIPMENT_HISTORY" }];

type Element = ReactElement<Record<string, unknown>>;

function findSession(element: unknown): Element | null {
  if (!isValidElement<Record<string, unknown>>(element)) return null;
  if (element.type === SailorProfileSession) return element;
  const children = element.props.children;
  for (const child of Array.isArray(children) ? children : [children]) {
    const found = findSession(child);
    if (found) return found;
  }
  return null;
}

async function loadPublicPage() {
  const shell = await Page({
    params: Promise.resolve({ sailor_handle: handle }),
  }) as unknown as Element;
  const child = shell.props.children as Element;
  const details = await (child.type as (
    props: Record<string, unknown>
  ) => Promise<unknown>)(child.props);
  const session = findSession(details);
  expect(session, "the public profile remains available").not.toBeNull();
  return { shell, props: session!.props.publicView as Record<string, unknown> };
}

function expectPublicOnly(props: Record<string, unknown>) {
  expect(props.canSeePrivate).toBe(false);
  expect(props.isOwner).toBe(false);
  expect(props.initialEdit).toBe(false);
  expect(props.initialSailor).toMatchObject({
    name: cachedSailor.name,
    dob: null,
    school: null,
    instagram: null,
    sailingJourney: null,
  });
  for (const key of ["weight", "ownerRelation", "equipmentNotes", "equipmentNotesIlca4"]) {
    expect(props.initialSailor).not.toHaveProperty(key);
  }
  expect(props.initialEquipment).toMatchObject({
    hullBrand: null,
    notes: null,
    notesIlca4: null,
  });
  expect(props.initialObservations).toEqual([]);
  expect(props.initialEquipmentHistory).toEqual([]);
  expect(JSON.stringify(props)).not.toContain("PRIVATE_");
  expect(JSON.stringify(props)).not.toContain(cachedSailor.dob);
  expect(JSON.stringify(props)).not.toContain(freshSailor.dob);
  expect(m.observations).not.toHaveBeenCalled();
  expect(m.equipment).not.toHaveBeenCalled();
}

function expectFreshPrivate(props: Record<string, unknown>, isOwner: boolean) {
  expect(props.canSeePrivate).toBe(true);
  expect(props.isOwner).toBe(isOwner);
  expect(props.canClaim).toBe(false);
  expect(props.initialEdit).toBe(isOwner);
  expect(props.initialClaimOpen).toBe(false);
  expect(props.initialSailor).toMatchObject({
    name: freshSailor.name,
    dob: freshSailor.dob,
    school: freshSailor.school,
    equipmentNotes: freshSailor.equipmentNotes,
    weight: 42,
  });
  expect(props.initialEquipment).toMatchObject({ notes: freshSailor.equipmentNotes });
  expect(props.initialObservations).toEqual(privateObservations);
  expect(props.initialEquipmentHistory).toEqual(privateEquipmentHistory);
  expect(m.fresh).toHaveBeenCalledTimes(1);
  expect(m.fresh).toHaveBeenCalledWith(handle);
  expect(m.observations).toHaveBeenCalledWith(freshSailor.id, { includePrivate: true });
  expect(m.equipment).toHaveBeenCalledWith(freshSailor.id);
}

beforeEach(() => {
  vi.resetAllMocks();
  m.cookies.mockResolvedValue({
    getAll: () => [{ name: "sb-profile-test-auth", value: "fixture" }],
  });
  m.cached.mockResolvedValue({ ...cachedSailor });
  m.fresh.mockResolvedValue({ ...freshSailor });
  m.auth.mockResolvedValue({ userId: "account-a", role: "sailor" });
  m.claim.mockResolvedValue(false);
  m.results.mockResolvedValue([]);
  m.observations.mockResolvedValue(privateObservations);
  m.equipment.mockResolvedValue(privateEquipmentHistory);
  m.follow.mockImplementation(async (_userId, _sailorId, isOwner) => ({
    following: false,
    disabled: isOwner,
  }));
});

describe("canonical public profile HTML", () => {
  it("never reads cookies, auth, or a fresh owner row while rendering public HTML", async () => {
    const { props } = await loadPublicPage();
    expectPublicOnly(props);
    expect(m.cached).toHaveBeenCalledWith(handle);
    expect(m.cookies).not.toHaveBeenCalled();
    expect(m.auth).not.toHaveBeenCalled();
    expect(m.fresh).not.toHaveBeenCalled();
    expect(m.claim).not.toHaveBeenCalled();
  });

  it("keeps the streamed shell public-safe before any authority resolves", async () => {
    const shell = await Page({
      params: Promise.resolve({ sailor_handle: handle }),
    }) as unknown as Element;
    const markup = renderToStaticMarkup(shell.props.fallback as ReactElement);
    expect(markup).toContain(cachedSailor.name);
    expect(markup).not.toContain("PRIVATE_");
    expect(markup).not.toContain(cachedSailor.dob);
    expect(m.auth).not.toHaveBeenCalled();
    expect(m.fresh).not.toHaveBeenCalled();
    expect(m.claim).not.toHaveBeenCalled();
    expect(m.observations).not.toHaveBeenCalled();
    expect(m.equipment).not.toHaveBeenCalled();
  });
});

describe("private profile session current-authority boundary", () => {
  async function loadProfile() {
    const props = await loadSailorProfileSession(handle, { edit: "1", claim: "1" });
    expect(props, "the public profile remains available").not.toBeNull();
    return props as unknown as Record<string, unknown>;
  }

  it("denies revoked A private fields and extras when cached A is now owned by B", async () => {
    const props = await loadProfile();
    expectPublicOnly(props);
    expect(m.fresh).toHaveBeenCalledWith(handle);
    expect(m.claim).toHaveBeenCalledWith(freshSailor.id, "account-a", false, "account-b");
    expect(props.canClaim).toBe(true);
    expect(props.initialClaimOpen).toBe(true);
    expect(m.follow).toHaveBeenCalledWith("account-a", cachedSailor.id, false);
  });

  it("denies revoked A after unlinking leaves the sailor unclaimed", async () => {
    m.fresh.mockResolvedValue({ ...freshSailor, parentId: null });
    const props = await loadProfile();
    expectPublicOnly(props);
    expect(m.claim).toHaveBeenCalledWith(freshSailor.id, "account-a", false, null);
    expect(props.canClaim).toBe(true);
  });

  it("allows new current owner B despite cached ownership belonging to A", async () => {
    m.auth.mockResolvedValue({ userId: "account-b", role: "parent" });
    expectFreshPrivate(await loadProfile(), true);
    expect(m.claim).not.toHaveBeenCalled();
    expect(m.follow).toHaveBeenCalledWith("account-b", freshSailor.id, true);
  });

  it("preserves access for A when the fresh row still identifies A as owner", async () => {
    m.fresh.mockResolvedValue({ ...freshSailor, parentId: "account-a" });
    expectFreshPrivate(await loadProfile(), true);
    expect(m.claim).not.toHaveBeenCalled();
  });

  it("allows a current superadmin without incorrectly enabling owner controls", async () => {
    m.auth.mockResolvedValue({ userId: "support-admin", role: "superadmin" });
    expectFreshPrivate(await loadProfile(), false);
  });

  it("removes revoked A's owner controls even when A retains superadmin support access", async () => {
    m.auth.mockResolvedValue({ userId: "account-a", role: "superadmin" });
    expectFreshPrivate(await loadProfile(), false);
    expect(m.claim).toHaveBeenCalledWith(freshSailor.id, "account-a", false, "account-b");
    expect(m.follow).toHaveBeenCalledWith("account-a", freshSailor.id, false);
  });

  it("allows A with a current approved secondary claim after reassignment to B", async () => {
    m.claim.mockResolvedValue(true);
    expectFreshPrivate(await loadProfile(), true);
    expect(m.claim).toHaveBeenCalledWith(freshSailor.id, "account-a", false, "account-b");
  });

  it("does not start private loads while the fresh authority read is pending", async () => {
    let resolveFresh!: (value: typeof freshSailor) => void;
    m.fresh.mockReturnValue(new Promise<typeof freshSailor>((resolve) => {
      resolveFresh = resolve;
    }));
    const pending = loadProfile();
    await vi.waitFor(() => expect(m.fresh).toHaveBeenCalledWith(handle));
    expect(m.claim).not.toHaveBeenCalled();
    expect(m.observations).not.toHaveBeenCalled();
    expect(m.equipment).not.toHaveBeenCalled();
    resolveFresh(freshSailor);
    expectPublicOnly(await pending);
  });

  it("does not start private loads while the current claim check is pending", async () => {
    let resolveClaim!: (value: boolean) => void;
    m.claim.mockReturnValue(new Promise<boolean>((resolve) => {
      resolveClaim = resolve;
    }));
    const pending = loadProfile();
    await vi.waitFor(() => expect(m.claim).toHaveBeenCalled());
    expect(m.observations).not.toHaveBeenCalled();
    expect(m.equipment).not.toHaveBeenCalled();
    resolveClaim(true);
    expectFreshPrivate(await pending, true);
  });

  it.each([
    ["cached owner", "account-a", "sailor"],
    ["current owner", "account-b", "parent"],
    ["superadmin", "support-admin", "superadmin"],
    ["approved claimant", "secondary-parent", "parent"],
  ])("fails closed for %s when fresh authority throws", async (_label, userId, role) => {
    m.auth.mockResolvedValue({ userId, role });
    m.fresh.mockRejectedValue(new Error("authority unavailable"));
    m.claim.mockResolvedValue(true);
    expectPublicOnly(await loadProfile());
    expect(m.claim).not.toHaveBeenCalled();
  });

  it.each(["account-a", "support-admin"])(
    "fails closed for %s when the fresh sailor no longer exists",
    async (userId) => {
      m.auth.mockResolvedValue({
        userId,
        role: userId === "support-admin" ? "superadmin" : "sailor",
      });
      m.fresh.mockResolvedValue(null);
      m.claim.mockResolvedValue(true);
      expectPublicOnly(await loadProfile());
      expect(m.claim).not.toHaveBeenCalled();
    },
  );

  it("fails closed when the current approved-claim lookup throws", async () => {
    m.claim.mockRejectedValue(new Error("claim authority unavailable"));
    expectPublicOnly(await loadProfile());
    expect(m.claim).toHaveBeenCalledWith(freshSailor.id, "account-a", false, "account-b");
  });

  it("fails closed if authentication cannot be verified", async () => {
    m.auth.mockRejectedValue(new Error("auth unavailable"));
    expectPublicOnly(await loadProfile());
    expect(m.fresh).not.toHaveBeenCalled();
    expect(m.claim).not.toHaveBeenCalled();
  });

  it("keeps anonymous public rendering on the shared cached path", async () => {
    m.cookies.mockResolvedValue({ getAll: () => [] });
    expectPublicOnly(await loadProfile());
    expect(m.cached).toHaveBeenCalledWith(handle);
    expect(m.auth).not.toHaveBeenCalled();
    expect(m.fresh).not.toHaveBeenCalled();
    expect(m.claim).not.toHaveBeenCalled();
  });
});

import { beforeEach, describe, expect, it, vi } from "vitest";

const mocks = vi.hoisted(() => ({
  requireSuperadmin: vi.fn(),
  updateSet: vi.fn(),
  notifyAccountRoleChange: vi.fn(),
  notifySailorAssignmentInvite: vi.fn(),
  profileRole: "coach",
}));

vi.mock("@/lib/auth", () => ({
  requireSuperadmin: mocks.requireSuperadmin,
  jsonError: (error: unknown) => {
    const message = error instanceof Error ? error.message : "Error";
    return Response.json({ error: message }, { status: 400 });
  },
}));

vi.mock("@/db", () => {
  const rows = () => Promise.resolve([
    {
      id: "claim-1",
      requesterId: "user-coach",
      sailorId: "s-1",
      status: "pending",
      relation: "parent",
      role: mocks.profileRole,
      email: "sailor@example.com",
      fullName: "May Tan",
      name: "Ava Tan",
    },
  ]);
  const database = {
    select: () => ({
      from: () => ({
        where: () => ({
          limit: vi.fn().mockImplementation(rows),
          for: vi.fn().mockImplementation(rows),
          orderBy: () => ({ for: vi.fn().mockImplementation(rows) }),
        }),
      }),
    }),
    update: () => ({
      set: (vals: unknown) => {
        mocks.updateSet(vals);
        return {
          where: () => ({
            returning: vi.fn().mockResolvedValue([
              {
                id: "claim-1",
                requesterId: "user-coach",
                sailorId: "s-1",
                status: "approved",
                relation: "parent",
              },
            ]),
            then: (resolve: (v: unknown) => unknown) =>
              Promise.resolve([]).then(resolve),
          }),
        };
      },
    }),
  };
  return {
    db: {
      ...database,
      transaction: (work: (tx: typeof database) => Promise<unknown>) => work(database),
    },
  };
});

vi.mock("@/lib/adminChangeLog", () => ({
  logAdminChange: vi.fn().mockResolvedValue(undefined),
}));

vi.mock("@/lib/roleChangeNotify", () => ({
  notifyAccountRoleChange: mocks.notifyAccountRoleChange,
}));

vi.mock("@/lib/sailorInviteNotify", () => ({
  notifySailorAssignmentInvite: mocks.notifySailorAssignmentInvite,
}));

vi.mock("next/cache", () => ({
  revalidatePath: vi.fn(),
}));
vi.mock("@/lib/usage", () => ({ trackUsage: vi.fn().mockResolvedValue(undefined) }));
vi.mock("@/lib/revalidatePublic", () => ({ revalidatePublicRankings: vi.fn() }));

import { PATCH, POST } from "./route";

describe("PATCH /api/admin/claims (mocked contracts)", () => {
  beforeEach(() => {
    mocks.requireSuperadmin.mockReset();
    mocks.updateSet.mockReset();
    mocks.notifyAccountRoleChange.mockReset();
    mocks.notifyAccountRoleChange.mockResolvedValue("sent");
    mocks.notifySailorAssignmentInvite.mockReset();
    mocks.notifySailorAssignmentInvite.mockResolvedValue("sent");
    mocks.profileRole = "coach";
    mocks.requireSuperadmin.mockResolvedValue({
      userId: "admin-1",
      email: "admin@example.com",
      role: "superadmin",
    });
  });

  it("does not demote coach profile when claim is approved", async () => {
    const req = new Request("https://sailorpath.com/api/admin/claims", {
      method: "PATCH",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        id: "claim-1",
        status: "approved",
        relation: "parent",
        setAccountRole: true,
      }),
    });

    const res = await PATCH(req);
    expect(res.status).toBe(200);

    // Verify update was never called on profiles with { role: "parent" }
    const roleUpdates = mocks.updateSet.mock.calls.filter(
      (args) => (args[0] as Record<string, unknown>)?.role === "parent"
    );
    expect(roleUpdates).toHaveLength(0);
    expect(mocks.notifyAccountRoleChange).not.toHaveBeenCalled();
  });

  it("updates role when requester is a standard sailor", async () => {
    mocks.profileRole = "sailor";

    const req = new Request("https://sailorpath.com/api/admin/claims", {
      method: "PATCH",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        id: "claim-1",
        status: "approved",
        relation: "parent",
        setAccountRole: true,
      }),
    });

    const res = await PATCH(req);
    expect(res.status).toBe(200);

    const roleUpdates = mocks.updateSet.mock.calls.filter(
      (args) => (args[0] as Record<string, unknown>)?.role === "parent"
    );
    expect(roleUpdates).toHaveLength(1);
    expect(mocks.notifyAccountRoleChange).toHaveBeenCalledWith(
      expect.objectContaining({
        to: "sailor@example.com",
        name: "May Tan",
        previousRole: "sailor",
        nextRole: "parent",
        relation: "parent",
        sailorName: "Ava Tan",
      })
    );
  });

  it("emails a parent approval when the account is already a parent", async () => {
    mocks.profileRole = "parent";

    const req = new Request("https://sailorpath.com/api/admin/claims", {
      method: "PATCH",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        id: "claim-1",
        status: "approved",
        relation: "parent",
        setAccountRole: true,
      }),
    });

    const res = await PATCH(req);
    expect(res.status).toBe(200);

    const roleUpdates = mocks.updateSet.mock.calls.filter(
      (args) => (args[0] as Record<string, unknown>)?.role === "parent"
    );
    expect(roleUpdates).toHaveLength(0);
    expect(mocks.notifyAccountRoleChange).toHaveBeenCalledWith(
      expect.objectContaining({
        previousRole: "parent",
        nextRole: "parent",
        relation: "parent",
      })
    );
  });

  it("emails an invitation when an admin assigns a sailor", async () => {
    const req = new Request("https://sailorpath.com/api/admin/claims", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        userId: "user-coach",
        sailorId: "s-1",
        relation: "parent",
      }),
    });

    const res = await POST(req);
    expect(res.status).toBe(200);
    const data = await res.json();
    expect(data.invited).toBe(true);

    const roleUpdates = mocks.updateSet.mock.calls.filter(
      (args) => (args[0] as Record<string, unknown>)?.role === "parent"
    );
    expect(roleUpdates).toHaveLength(0);
    expect(mocks.updateSet).toHaveBeenCalledWith(
      expect.objectContaining({ status: "pending", source: "admin" })
    );
    expect(mocks.notifySailorAssignmentInvite).toHaveBeenCalledWith(
      expect.objectContaining({
        to: "sailor@example.com",
        name: "May Tan",
        sailorName: "Ava Tan",
        relation: "parent",
        claimId: "claim-1",
      })
    );
    expect(mocks.notifyAccountRoleChange).not.toHaveBeenCalled();
  });
});

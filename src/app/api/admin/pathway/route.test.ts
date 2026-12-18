import { beforeEach, describe, expect, it, vi } from "vitest";
import { NextRequest } from "next/server";

const { mockGetAuthContext } = vi.hoisted(() => ({
  mockGetAuthContext: vi.fn(),
}));

vi.mock("@/lib/auth", () => ({
  getAuthContext: mockGetAuthContext,
  jsonError: (err: unknown) =>
    new Response(JSON.stringify({ error: String(err) }), { status: 500 }),
}));

vi.mock("@/db", () => ({
  db: {},
}));

import { GET, POST } from "./route";
import { DEFAULT_PATHWAY_TEMPLATE, PATHWAY_STAGES } from "@/lib/admin/pathway";

describe("/api/admin/pathway auth & template", () => {
  beforeEach(() => {
    vi.clearAllMocks();
  });

  it("returns 401 on GET when unauthenticated", async () => {
    mockGetAuthContext.mockResolvedValue(null);
    const res = await GET(new NextRequest("http://localhost/api/admin/pathway"));
    expect(res.status).toBe(401);
  });

  it("returns 403 on GET when caller is not superadmin", async () => {
    mockGetAuthContext.mockResolvedValue({
      userId: "u1",
      email: "parent@example.com",
      role: "parent",
    });
    const res = await GET(new NextRequest("http://localhost/api/admin/pathway"));
    expect(res.status).toBe(403);
  });

  it("returns 403 on POST when caller is not superadmin", async () => {
    mockGetAuthContext.mockResolvedValue({
      userId: "u2",
      email: "coach@example.com",
      role: "coach",
    });
    const res = await POST(
      new NextRequest("http://localhost/api/admin/pathway", {
        method: "POST",
        body: JSON.stringify({ action: "update_plan", title: "X" }),
      })
    );
    expect(res.status).toBe(403);
  });

  it("covers all 5 pathway stages in DEFAULT_PATHWAY_TEMPLATE", () => {
    const stages = new Set(DEFAULT_PATHWAY_TEMPLATE.map((t) => t.stage));
    for (const stage of PATHWAY_STAGES) {
      expect(stages.has(stage.key)).toBe(true);
    }
  });
});

import { renderToStaticMarkup } from "react-dom/server";
import { describe, expect, it, vi } from "vitest";

const mockUsePathname = vi.fn(() => "/");
vi.mock("next/navigation", () => ({ usePathname: () => mockUsePathname() }));

vi.mock("@/components/AccountProvider", () => ({
  useAccount: () => ({
    email: null,
    owned: [],
    ready: true,
    signOut: () => undefined,
  }),
}));

import { SiteHeader } from "./SiteHeader";

describe("SiteHeader", () => {
  it("keeps X-15 out of the public menu bar", () => {
    const html = renderToStaticMarkup(<SiteHeader />);

    expect(html).toContain('href="/results"');
    expect(html).toContain('href="/rankings"');
    expect(html).toContain('href="/classes"');
    expect(html).toContain('href="/sailors"');
    expect(html).toContain('href="/calendar"');
    expect(html).not.toContain("/classes/x15");
    expect(html).not.toContain("X-15");
  });

  it("marks the active public route with aria-current=page", () => {
    mockUsePathname.mockReturnValue("/results");
    const html = renderToStaticMarkup(<SiteHeader />);
    expect(html).toContain('href="/results"');
    expect(html).toContain('aria-current="page"');
    mockUsePathname.mockReturnValue("/");
  });

  it("treats ranking and regatta URLs as children of Rankings and Results", () => {
    mockUsePathname.mockReturnValue("/sg/optimist/gold");
    const rankings = renderToStaticMarkup(<SiteHeader />);
    expect(rankings).toMatch(/aria-current="page"[^>]*href="\/rankings"/);
    expect(rankings).not.toMatch(/aria-current="page"[^>]*href="\/results"/);

    mockUsePathname.mockReturnValue("/regattas/euromed-2026");
    const results = renderToStaticMarkup(<SiteHeader />);
    expect(results).toMatch(/aria-current="page"[^>]*href="\/results"/);
    expect(results).not.toMatch(/aria-current="page"[^>]*href="\/rankings"/);

    mockUsePathname.mockReturnValue("/sg/optimist/regattas/sysc-2026");
    const classResults = renderToStaticMarkup(<SiteHeader />);
    expect(classResults).toMatch(/aria-current="page"[^>]*href="\/results"/);
    mockUsePathname.mockReturnValue("/");
  });

  it("hides public search on admin pages", () => {
    mockUsePathname.mockReturnValue("/admin");
    const html = renderToStaticMarkup(<SiteHeader />);
    expect(html).not.toContain("Search SailorPath");
    mockUsePathname.mockReturnValue("/");
  });
});

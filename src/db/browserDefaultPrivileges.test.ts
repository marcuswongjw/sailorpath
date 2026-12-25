import { readFileSync } from "node:fs";
import { describe, expect, it } from "vitest";

const migration = readFileSync(
  new URL(
    "./migrations/20261225163000_revoke_browser_grants_and_default_privileges.sql",
    import.meta.url
  ),
  "utf8"
);

describe("browser default privilege hardening migration", () => {
  it("revokes pathway table access from browser roles", () => {
    expect(migration).toContain("public.admin_pathway_plans");
    expect(migration).toContain("public.admin_pathway_items");
    expect(migration).toContain("FROM PUBLIC, anon, authenticated");
  });

  it("stops postgres from granting future public objects to browser roles", () => {
    expect(migration).toContain(
      "ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public"
    );
    expect(migration).toContain("REVOKE ALL ON TABLES FROM anon, authenticated");
    expect(migration).toContain(
      "REVOKE ALL ON SEQUENCES FROM anon, authenticated"
    );
    expect(migration).toContain(
      "REVOKE ALL ON FUNCTIONS FROM anon, authenticated"
    );
  });

  it("does not revoke the published public SELECT allow-list", () => {
    expect(migration).not.toContain("public.regattas");
    expect(migration).not.toContain("public.news_articles");
    expect(migration).not.toContain("public.published_regattas");
  });
});

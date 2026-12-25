-- Revoke accidental browser-role access created by Supabase default privileges.
--
-- New tables in public currently inherit ALL from anon/authenticated. The
-- admin pathway tables were created after the 122 browser-role hardening and
-- therefore received those grants. RLS with no policies still denies rows, but
-- grants remain a second exposure path if RLS is later disabled or a policy is
-- added by mistake.
--
-- This migration:
--   1. revokes browser-role access to the admin pathway tables;
--   2. stops postgres from granting anon/authenticated access to future
--      public tables, sequences, and functions.
--
-- Existing public SELECT allow-list grants on published collections are left
-- unchanged. Application queries continue through the privileged DATABASE_URL
-- role. supabase_admin default privileges are platform-owned and cannot be
-- altered by postgres.

BEGIN;

REVOKE ALL ON TABLE
  public.admin_pathway_plans,
  public.admin_pathway_items
FROM PUBLIC, anon, authenticated;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON TABLES FROM anon, authenticated;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON SEQUENCES FROM anon, authenticated;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE ALL ON FUNCTIONS FROM anon, authenticated;

COMMIT;

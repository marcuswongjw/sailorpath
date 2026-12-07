# Alternative sign-in setup

The login and registration pages support Google OAuth through the existing `/auth/callback` PKCE flow. Google is hidden by default; set `NEXT_PUBLIC_AUTH_GOOGLE_ENABLED=true` at build time only after provider setup and testing. The live project reports Google enabled and redirects to Google, but the OAuth client ownership, consent configuration and full sign-in have not been verified. Create or identify SailorPath’s Google Cloud OAuth client, configure it in Supabase, and include the application callback URL in Supabase’s allowed redirect URLs. Test a complete sign-in and an existing account with the same verified email before release. Coach access still requires a separate request and approval.

SMS login is hidden by default. To enable it:

1. Configure and enable the Supabase phone provider with an SMS provider and suitable rate limits. Confirm the provider's costs and delivery coverage.
2. In a test environment, set `NEXT_PUBLIC_AUTH_PHONE_ENABLED=true` at build time. These are public client feature switches, not credentials. Add provider credentials directly in Supabase, not in this repository.
3. Sign in with an existing account, open Account settings, and verify a phone number. Sign out and verify that the SMS code returns to the same account and existing sailor profile. Test invalid and expired codes, number changes, and recovery of an existing account before enabling production.
4. Set the feature switch for production and rebuild/deploy. The phone login form deliberately uses `shouldCreateUser: false`; it is available only to existing accounts that have verified their phone number. It does not create a phone-only account or infer links between phone numbers and existing accounts.

Supabase reference: [Google sign-in](https://supabase.com/docs/guides/auth/social-login/auth-google), [phone sign-in](https://supabase.com/docs/guides/auth/phone-login), and [identity linking](https://supabase.com/docs/guides/auth/auth-identity-linking).

# Supabase project setup

This directory contains reviewed database migrations and database tests.

## Phase 2 schema

The initial migration creates:
- `profiles`: public profile fields keyed to Supabase Auth users.
- `launch_projects`: owner-scoped launch drafts, with public visibility only after a trusted workflow changes status to `published`.
- Updated-at triggers and a minimal profile bootstrap trigger for new Auth users.

The Auth trigger deliberately ignores user-editable metadata. Trigger functions use an empty search path, fully qualified object names, and have direct EXECUTE privileges revoked from client roles.

## Development workflow

1. Start a disposable local stack with the Supabase CLI.
2. Apply migrations with `supabase db reset`.
3. Run database tests with `supabase test db`.
4. Inspect policies and grants, then run Supabase security advisors.
5. Test allowed and denied paths as anon and authenticated users.
6. Only then prepare a reviewed migration for a separately configured staging project.

## Security rules

- Enable RLS on every table in exposed schemas.
- Treat browser input, wallet addresses, and token metadata as untrusted.
- Never use user-editable `user_metadata` for authorization.
- Never expose service-role or secret keys to browser code.
- Avoid SECURITY DEFINER functions unless required; pin `search_path`, qualify names, and revoke direct execution.
- No client delete policy or client-controlled publishing transition is included.
- No live Supabase project has been modified by this repository.

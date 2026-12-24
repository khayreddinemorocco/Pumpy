# Supabase project setup

This directory is reserved for reviewed database migrations and Edge Functions.

## Rules before schema changes

- Create migrations using the Supabase CLI in a configured development workspace; commit the generated migration file.
- Apply changes only to a disposable development project first.
- Enable RLS on every table in exposed schemas and design policies around actual ownership and access needs.
- Grant Data API privileges separately from RLS policies when the project requires explicit grants.
- Never use user-editable user_metadata for authorization. Use trusted app_metadata only when claims are provisioned by trusted infrastructure, and account for JWT refresh delays.
- Never expose service-role or secret keys to browser code.
- Avoid SECURITY DEFINER functions unless a reviewed design requires them; keep privileged functions out of exposed schemas and restrict EXECUTE.
- Treat views as privileged unless security_invoker behavior is explicitly configured and tested.

## Required verification

Before merging a migration, apply it to a clean development database, inspect policies and grants, run Supabase security advisors, and test both permitted and denied access paths with anon and authenticated roles.

No live Supabase project has been modified by this repository scaffold.

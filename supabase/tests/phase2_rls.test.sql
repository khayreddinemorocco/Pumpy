-- MintOS Phase 2 structural security checks.
-- Run with: supabase test db (after applying migrations to a local Supabase stack).
begin;
select plan(8);

select has_table('public', 'profiles', 'profiles table exists');
select has_table('public', 'launch_projects', 'launch_projects table exists');
select ok((select relrowsecurity from pg_class where oid = 'public.profiles'::regclass), 'profiles has RLS enabled');
select ok((select relrowsecurity from pg_class where oid = 'public.launch_projects'::regclass), 'launch_projects has RLS enabled');
select ok(exists (select 1 from pg_policies where schemaname='public' and tablename='launch_projects' and policyname='Owners create projects' and cmd='INSERT'), 'project insert policy exists');
select ok(exists (select 1 from pg_policies where schemaname='public' and tablename='launch_projects' and policyname='Owners update projects' and cmd='UPDATE'), 'project update policy exists');
select ok(not has_function_privilege('anon', 'public.handle_new_auth_user()', 'EXECUTE'), 'anon cannot execute auth trigger function');
select ok(not has_function_privilege('authenticated', 'public.handle_new_auth_user()', 'EXECUTE'), 'authenticated cannot execute auth trigger function');

select * from finish();
rollback;

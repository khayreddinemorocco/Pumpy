-- MintOS Phase 2 structural security checks.
-- Run with: supabase test db after applying migrations to a local Supabase stack.
begin;
select plan(14);

select has_table('public', 'profiles', 'profiles table exists');
select has_table('public', 'launch_projects', 'launch_projects table exists');
select ok((select relrowsecurity from pg_class where oid = 'public.profiles'::regclass), 'profiles has RLS enabled');
select ok((select relrowsecurity from pg_class where oid = 'public.launch_projects'::regclass), 'launch_projects has RLS enabled');
select ok(exists (select 1 from pg_policies where schemaname='public' and tablename='launch_projects' and policyname='Owners create projects' and cmd='INSERT'), 'project insert policy exists');
select ok(exists (select 1 from pg_policies where schemaname='public' and tablename='launch_projects' and policyname='Owners update projects' and cmd='UPDATE'), 'project update policy exists');
select ok(not has_function_privilege('anon', 'private.handle_new_auth_user()', 'EXECUTE'), 'anon cannot execute private auth trigger function');
select ok(not has_function_privilege('authenticated', 'private.handle_new_auth_user()', 'EXECUTE'), 'authenticated cannot execute private auth trigger function');
select ok(not has_schema_privilege('anon', 'private', 'USAGE'), 'anon cannot access private schema');
select ok(not has_schema_privilege('authenticated', 'private', 'USAGE'), 'authenticated cannot access private schema');
select ok(not has_table_privilege('anon', 'public.profiles', 'DELETE'), 'anon cannot delete profiles');
select ok(not has_table_privilege('authenticated', 'public.profiles', 'DELETE'), 'authenticated cannot delete profiles');
select ok(not has_table_privilege('anon', 'public.launch_projects', 'DELETE'), 'anon cannot delete launch projects');
select ok(not has_table_privilege('authenticated', 'public.launch_projects', 'DELETE'), 'authenticated cannot delete launch projects');

select * from finish();
rollback;

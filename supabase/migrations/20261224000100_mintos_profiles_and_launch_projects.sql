-- MintOS Phase 2: user profiles and draft-first launch projects.
-- Apply to a disposable Supabase development project first; never directly to production.

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_username_format check (
    username is null or username ~ '^[a-zA-Z0-9_]{3,24}$'
  )
);

create table if not exists public.launch_projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  name text not null,
  ticker text not null,
  description text,
  image_url text,
  status text not null default 'draft'
    check (status in ('draft', 'published', 'archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint launch_projects_name_length check (char_length(name) between 1 and 64),
  constraint launch_projects_ticker_format check (ticker ~ '^[A-Z0-9]{2,10}$'),
  constraint launch_projects_description_length check (
    description is null or char_length(description) <= 2000
  )
);

create index if not exists launch_projects_owner_created_idx
  on public.launch_projects (owner_id, created_at desc);
create index if not exists launch_projects_published_created_idx
  on public.launch_projects (created_at desc)
  where status = 'published';

-- Timestamp trigger is invoker-only and is not an RPC endpoint.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists profiles_set_updated_at on public.profiles;
create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists launch_projects_set_updated_at on public.launch_projects;
create trigger launch_projects_set_updated_at
  before update on public.launch_projects
  for each row execute function public.set_updated_at();

-- Keep privileged trigger code in a non-exposed schema.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create or replace function private.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (user_id)
  values (new.id)
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created_mintos on auth.users;
create trigger on_auth_user_created_mintos
  after insert on auth.users
  for each row execute function private.handle_new_auth_user();

-- Trigger functions are not callable as RPC functions.
revoke all on function public.set_updated_at() from public, anon, authenticated;
revoke all on function private.handle_new_auth_user() from public, anon, authenticated;

alter table public.profiles enable row level security;
alter table public.launch_projects enable row level security;

-- Remove any project-level default grants, then grant only required client operations.
revoke all on table public.profiles from anon, authenticated;
revoke all on table public.launch_projects from anon, authenticated;

-- Profiles expose only public profile fields; never add email or private auth data here.
drop policy if exists "Profiles are readable" on public.profiles;
create policy "Profiles are readable"
  on public.profiles for select
  to anon, authenticated
  using (true);

drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Published projects are public; drafts and archived records are owner-only.
-- Owner updates are draft-only. Publishing/archiving must be a trusted server workflow.
drop policy if exists "Published projects or owner can read" on public.launch_projects;
create policy "Published projects or owner can read"
  on public.launch_projects for select
  to anon, authenticated
  using (status = 'published' or (select auth.uid()) = owner_id);

drop policy if exists "Owners create projects" on public.launch_projects;
create policy "Owners create projects"
  on public.launch_projects for insert
  to authenticated
  with check ((select auth.uid()) = owner_id and status = 'draft');

drop policy if exists "Owners update projects" on public.launch_projects;
create policy "Owners update projects"
  on public.launch_projects for update
  to authenticated
  using ((select auth.uid()) = owner_id and status = 'draft')
  with check ((select auth.uid()) = owner_id and status = 'draft');

-- No client delete policy or delete grant is provided.
grant select on public.profiles to anon, authenticated;
grant insert, update on public.profiles to authenticated;
grant select on public.launch_projects to anon, authenticated;
grant insert, update on public.launch_projects to authenticated;

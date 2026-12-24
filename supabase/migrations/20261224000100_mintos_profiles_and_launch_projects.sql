-- MintOS Phase 2: minimal user profile and launch-project data model.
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

alter table public.profiles enable row level security;
alter table public.launch_projects enable row level security;

-- Profiles are publicly readable; users may only create/update their own row.
drop policy if exists "Profiles are readable" on public.profiles;
create policy "Profiles are readable"
  on public.profiles for select
  to anon, authenticated
  using (true);

drop policy if exists "Users insert own profile" on public.profiles;
create policy "Users insert own profile"
  on public.profiles for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile"
  on public.profiles for update
  to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- Published projects are public; drafts and archived records are owner-only.
drop policy if exists "Published projects or owner can read" on public.launch_projects;
create policy "Published projects or owner can read"
  on public.launch_projects for select
  to anon, authenticated
  using (status = 'published' or auth.uid() = owner_id);

drop policy if exists "Owners create projects" on public.launch_projects;
create policy "Owners create projects"
  on public.launch_projects for insert
  to authenticated
  with check (auth.uid() = owner_id and status = 'draft');

drop policy if exists "Owners update projects" on public.launch_projects;
create policy "Owners update projects"
  on public.launch_projects for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id and status = 'draft');

-- Explicit grants complement RLS; no delete or privileged service-role grant is added here.
grant select on public.profiles to anon, authenticated;
grant insert, update on public.profiles to authenticated;
grant select on public.launch_projects to anon, authenticated;
grant insert, update on public.launch_projects to authenticated;

-- Haley Logistics Co. Personnel Access V1
-- Apply in the Supabase SQL Editor for the dedicated V2 project.
-- Access is granted to authenticated participants by default. Explicit rows in
-- access_overrides can restrict a user later without changing the default model.

create extension if not exists pgcrypto;

create table if not exists public.projects (
  id uuid primary key default gen_random_uuid(),
  project_number integer unique,
  name text not null,
  slug text not null unique,
  summary text not null default '',
  is_published boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.project_sections (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects(id) on delete cascade,
  section_key text not null check (section_key in ('overview', 'itinerary', 'documents', 'gallery')),
  title text not null,
  body text not null default '',
  is_published boolean not null default true,
  sort_order integer not null default 0,
  updated_at timestamptz not null default now(),
  unique (project_id, section_key)
);

-- Only create an override when access needs to differ from the default.
-- Missing rows mean access is granted to authenticated participants.
create table if not exists public.project_access_overrides (
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete cascade,
  can_view boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, project_id)
);

create table if not exists public.section_access_overrides (
  user_id uuid not null references auth.users(id) on delete cascade,
  project_id uuid not null references public.projects(id) on delete cascade,
  section_key text not null check (section_key in ('overview', 'itinerary', 'documents', 'gallery')),
  can_view boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, project_id, section_key)
);

create or replace function public.is_founder_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'founder_admin', false);
$$;

create or replace function public.can_view_project(target_project_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    auth.uid() is not null
    and (
      public.is_founder_admin()
      or coalesce(
        (select p.can_view
         from public.project_access_overrides p
         where p.user_id = auth.uid()
           and p.project_id = target_project_id),
        true
      )
    );
$$;

create or replace function public.can_view_project_section(
  target_project_id uuid,
  target_section_key text
)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    auth.uid() is not null
    and public.can_view_project(target_project_id)
    and (
      public.is_founder_admin()
      or coalesce(
        (select s.can_view
         from public.section_access_overrides s
         where s.user_id = auth.uid()
           and s.project_id = target_project_id
           and s.section_key = target_section_key),
        true
      )
    );
$$;

alter table public.projects enable row level security;
alter table public.project_sections enable row level security;
alter table public.project_access_overrides enable row level security;
alter table public.section_access_overrides enable row level security;

drop policy if exists "Participants view permitted projects" on public.projects;
create policy "Participants view permitted projects"
on public.projects for select to authenticated
using (is_published and public.can_view_project(id));

drop policy if exists "Founder manages projects" on public.projects;
create policy "Founder manages projects"
on public.projects for all to authenticated
using (public.is_founder_admin())
with check (public.is_founder_admin());

drop policy if exists "Participants view permitted sections" on public.project_sections;
create policy "Participants view permitted sections"
on public.project_sections for select to authenticated
using (
  is_published
  and public.can_view_project_section(project_id, section_key)
);

drop policy if exists "Founder manages sections" on public.project_sections;
create policy "Founder manages sections"
on public.project_sections for all to authenticated
using (public.is_founder_admin())
with check (public.is_founder_admin());

drop policy if exists "Founder manages project access overrides" on public.project_access_overrides;
create policy "Founder manages project access overrides"
on public.project_access_overrides for all to authenticated
using (public.is_founder_admin())
with check (public.is_founder_admin());

drop policy if exists "Founder manages section access overrides" on public.section_access_overrides;
create policy "Founder manages section access overrides"
on public.section_access_overrides for all to authenticated
using (public.is_founder_admin())
with check (public.is_founder_admin());

-- Participants can inspect their own effective override rows only; the absence
-- of a row means the default is full access. Admins can inspect all rows.
drop policy if exists "Users read own project access overrides" on public.project_access_overrides;
create policy "Users read own project access overrides"
on public.project_access_overrides for select to authenticated
using (user_id = auth.uid() or public.is_founder_admin());

drop policy if exists "Users read own section access overrides" on public.section_access_overrides;
create policy "Users read own section access overrides"
on public.section_access_overrides for select to authenticated
using (user_id = auth.uid() or public.is_founder_admin());

grant select on public.projects, public.project_sections to authenticated;
grant select on public.project_access_overrides, public.section_access_overrides to authenticated;
grant insert, update, delete on public.projects, public.project_sections to authenticated;
grant insert, update, delete on public.project_access_overrides, public.section_access_overrides to authenticated;

create table if not exists public.project_editor_drafts (
  project_id uuid primary key references public.projects(id) on delete cascade,
  draft_content jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.project_editor_drafts enable row level security;
drop policy if exists "Founder manages project editor drafts" on public.project_editor_drafts;
create policy "Founder manages project editor drafts"
on public.project_editor_drafts for all to authenticated
using (public.is_founder_admin())
with check (public.is_founder_admin());
grant select, insert, update, delete on public.project_editor_drafts to authenticated;
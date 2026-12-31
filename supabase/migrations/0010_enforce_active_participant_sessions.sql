-- Enforce participant suspension against already-issued access tokens.
-- Founder administrators retain their existing access path.
create or replace function public.is_portal_user_active()
returns boolean language sql stable security definer set search_path = ''
as $$
  select auth.uid() is not null and (
    public.is_founder_admin()
    or not exists (
      select 1 from auth.users u
      where u.id = auth.uid() and u.banned_until is not null and u.banned_until > now()
    )
  );
$$;
revoke all on function public.is_portal_user_active() from public;
grant execute on function public.is_portal_user_active() to authenticated;

drop policy if exists "Participants view permitted projects" on public.projects;
create policy "Participants view permitted projects" on public.projects for select to authenticated
using (public.is_portal_user_active() and is_published and public.can_view_project(id));

drop policy if exists "Participants view permitted sections" on public.project_sections;
create policy "Participants view permitted sections" on public.project_sections for select to authenticated
using (public.is_portal_user_active() and is_published
and exists (select 1 from public.projects p where p.id=project_sections.project_id and p.is_published)
and public.can_view_project_section(project_id,section_key));

drop policy if exists "Users read own project access overrides" on public.project_access_overrides;
create policy "Users read own project access overrides" on public.project_access_overrides for select to authenticated
using (public.is_portal_user_active() and (user_id=auth.uid() or public.is_founder_admin()));

drop policy if exists "Users read own section access overrides" on public.section_access_overrides;
create policy "Users read own section access overrides" on public.section_access_overrides for select to authenticated
using (public.is_portal_user_active() and (user_id=auth.uid() or public.is_founder_admin()));

drop policy if exists "Participants view issued corporate documents" on public.corporate_documents;
create policy "Participants view issued corporate documents" on public.corporate_documents for select to authenticated
using (public.is_portal_user_active() and is_published and status='Issued');

drop policy if exists "Founder and permitted participants read project files" on storage.objects;
create policy "Founder and permitted participants read project files" on storage.objects for select to authenticated
using (bucket_id='project-files' and (public.is_founder_admin() or (
 public.is_portal_user_active() and exists (
  select 1 from public.project_sections s
  where s.project_id::text=(storage.foldername(name))[1] and s.section_key=(storage.foldername(name))[2]
    and s.is_published and exists(select 1 from public.projects p where p.id=s.project_id and p.is_published)
    and public.can_view_project_section(s.project_id,s.section_key)
 ))));

drop policy if exists "Founder and permitted participants read corporate files" on storage.objects;
create policy "Founder and permitted participants read corporate files" on storage.objects for select to authenticated
using (bucket_id='corporate-documents' and (public.is_founder_admin() or (
 public.is_portal_user_active() and exists (
  select 1 from public.corporate_documents d where d.file_path=storage.objects.name
   and d.is_published and d.status='Issued'
 ))));
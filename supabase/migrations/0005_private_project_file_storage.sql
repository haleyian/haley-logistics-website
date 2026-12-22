-- Haley Logistics Co. Personnel Access V1 — private project file storage.
-- Apply after migrations 0001–0004 in the dedicated V2 Supabase project.
-- Files are private; only the Founder may upload or delete. Participants can
-- read files only when the matching project section is published and permitted.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'project-files',
  'project-files',
  false,
  26214400,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'application/vnd.ms-powerpoint',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'text/plain',
    'text/csv',
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/gif'
  ]::text[]
)
on conflict (id) do update
set name = excluded.name,
    public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Founder and permitted participants read project files" on storage.objects;
create policy "Founder and permitted participants read project files"
on storage.objects for select to authenticated
using (
  bucket_id = 'project-files'
  and (
    public.is_founder_admin()
    or exists (
      select 1
      from public.project_sections s
      where s.project_id::text = (storage.foldername(name))[1]
        and s.section_key = (storage.foldername(name))[2]
        and s.is_published
        and exists (
          select 1 from public.projects p
          where p.id = s.project_id and p.is_published
        )
        and public.can_view_project_section(s.project_id, s.section_key)
    )
  )
);

drop policy if exists "Founder uploads project files" on storage.objects;
create policy "Founder uploads project files"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'project-files'
  and public.is_founder_admin()
  and (storage.foldername(name))[1] is not null
  and (storage.foldername(name))[2] in ('documents', 'gallery')
);

drop policy if exists "Founder updates project files" on storage.objects;
create policy "Founder updates project files"
on storage.objects for update to authenticated
using (bucket_id = 'project-files' and public.is_founder_admin())
with check (bucket_id = 'project-files' and public.is_founder_admin());

drop policy if exists "Founder deletes project files" on storage.objects;
create policy "Founder deletes project files"
on storage.objects for delete to authenticated
using (bucket_id = 'project-files' and public.is_founder_admin());

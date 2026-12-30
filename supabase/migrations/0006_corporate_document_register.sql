-- Haley Logistics Co. V2 — controlled corporate document register and private files.
create table if not exists public.corporate_documents (
  id uuid primary key default gen_random_uuid(),
  document_id text not null unique,
  title text not null,
  revision text not null default '1.0',
  status text not null default 'Under Review' check (status in ('Issued','Under Review','Superseded','Withdrawn')),
  description text not null default '',
  file_path text,
  is_published boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint corporate_documents_id_format check (document_id ~ '^HL-CORP-[0-9]{3}$')
);
alter table public.corporate_documents enable row level security;
drop policy if exists "Participants view published corporate documents" on public.corporate_documents;
create policy "Participants view published corporate documents"
on public.corporate_documents for select to authenticated using (is_published);
drop policy if exists "Founder manages corporate documents" on public.corporate_documents;
create policy "Founder manages corporate documents" on public.corporate_documents for all to authenticated
using (public.is_founder_admin()) with check (public.is_founder_admin());
grant select, insert, update, delete on public.corporate_documents to authenticated;
insert into public.corporate_documents(document_id,title,revision,status,description,is_published,sort_order)
values
 ('HL-CORP-001','Corporate Operations Manual','1.0','Issued','',false,1),
 ('HL-CORP-002','Master Corporate Document Register','1.0','Issued','',false,2),
 ('HL-CORP-003','Expense Classification Policy','1.0','Under Review','',false,3),
 ('HL-CORP-004','Participant Guidelines','1.0','Under Review','',false,4),
 ('HL-CORP-005','Corporate Disclosures','1.0','Under Review','',false,5)
on conflict (document_id) do nothing;
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('corporate-documents','corporate-documents',false,26214400,
 array['application/pdf','application/msword','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.ms-excel','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet','application/vnd.openxmlformats-officedocument.presentationml.presentation','text/plain','text/csv']::text[])
on conflict (id) do update set name=excluded.name,public=false,file_size_limit=excluded.file_size_limit,allowed_mime_types=excluded.allowed_mime_types;
drop policy if exists "Founder and permitted participants read corporate files" on storage.objects;
create policy "Founder and permitted participants read corporate files" on storage.objects for select to authenticated
using (bucket_id='corporate-documents' and (public.is_founder_admin() or exists (
 select 1 from public.corporate_documents d where d.file_path=storage.objects.name and d.is_published
)));
drop policy if exists "Founder uploads corporate files" on storage.objects;
create policy "Founder uploads corporate files" on storage.objects for insert to authenticated
with check (bucket_id='corporate-documents' and public.is_founder_admin());
drop policy if exists "Founder updates corporate files" on storage.objects;
create policy "Founder updates corporate files" on storage.objects for update to authenticated
using (bucket_id='corporate-documents' and public.is_founder_admin())
with check (bucket_id='corporate-documents' and public.is_founder_admin());
drop policy if exists "Founder deletes corporate files" on storage.objects;
create policy "Founder deletes corporate files" on storage.objects for delete to authenticated
using (bucket_id='corporate-documents' and public.is_founder_admin());
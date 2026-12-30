-- Haley Logistics Co. V2 — only issued corporate documents are participant-readable.
drop policy if exists "Participants view published corporate documents" on public.corporate_documents;
create policy "Participants view issued corporate documents"
on public.corporate_documents for select to authenticated
using (is_published and status = 'Issued');

drop policy if exists "Founder and permitted participants read corporate files" on storage.objects;
create policy "Founder and permitted participants read corporate files"
on storage.objects for select to authenticated
using (
  bucket_id = 'corporate-documents'
  and (
    public.is_founder_admin()
    or exists (
      select 1 from public.corporate_documents d
      where d.file_path = storage.objects.name
        and d.is_published
        and d.status = 'Issued'
    )
  )
);

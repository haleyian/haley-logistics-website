-- Haley Logistics Co. V2 — prevent direct reads of published sections
-- belonging to unpublished projects. The project register and its sections
-- must both be published for participant access. Founder policy remains intact.

drop policy if exists "Participants view permitted sections" on public.project_sections;

create policy "Participants view permitted sections"
on public.project_sections for select to authenticated
using (
  is_published
  and exists (
    select 1
    from public.projects p
    where p.id = project_sections.project_id
      and p.is_published
  )
  and public.can_view_project_section(project_id, section_key)
);

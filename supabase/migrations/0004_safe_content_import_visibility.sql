-- Haley Logistics Co. Personnel Access V1 — preserve section visibility on import.
-- Apply after 0003_draft_by_default.sql.
-- New imported sections remain Draft. Existing section visibility is preserved
-- when content is refreshed, so importing cannot publish material accidentally.

create or replace function public.import_project_content(
  target_project_id uuid,
  target_summary text,
  section_content jsonb
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if not public.is_founder_admin() then
    raise exception 'Founder administrator access required.';
  end if;

  if target_project_id is null or section_content is null or jsonb_typeof(section_content) <> 'object' then
    raise exception 'A project and a sections object are required.';
  end if;

  if not (
    jsonb_typeof(section_content -> 'overview') = 'string'
    and jsonb_typeof(section_content -> 'itinerary') = 'string'
    and jsonb_typeof(section_content -> 'documents') = 'string'
    and jsonb_typeof(section_content -> 'gallery') = 'string'
  ) then
    raise exception 'The package must contain text for all four project sections.';
  end if;

  update public.projects
  set summary = coalesce(target_summary, summary), updated_at = now()
  where id = target_project_id;

  if not found then
    raise exception 'Project not found.';
  end if;

  insert into public.project_sections(project_id, section_key, title, body, is_published, sort_order, updated_at)
  values
    (target_project_id, 'overview', 'Project Information', section_content ->> 'overview', false, 0, now()),
    (target_project_id, 'itinerary', 'Itinerary', section_content ->> 'itinerary', false, 1, now()),
    (target_project_id, 'documents', 'Documents', section_content ->> 'documents', false, 2, now()),
    (target_project_id, 'gallery', 'Gallery', section_content ->> 'gallery', false, 3, now())
  on conflict (project_id, section_key) do update
  set title = excluded.title,
      body = excluded.body,
      sort_order = excluded.sort_order,
      updated_at = excluded.updated_at;
end;
$$;

revoke all on function public.import_project_content(uuid, text, jsonb) from public, anon;
grant execute on function public.import_project_content(uuid, text, jsonb) to authenticated;

-- Haley Logistics Co. Personnel Access V1 — safer publication defaults.
-- Apply after 0002_content_import_and_function_grants.sql.
-- The dashboard explicitly sets visibility when creating/importing content;
-- omitted visibility must never publish material by accident.

alter table public.projects
  alter column is_published set default false;

alter table public.project_sections
  alter column is_published set default false;

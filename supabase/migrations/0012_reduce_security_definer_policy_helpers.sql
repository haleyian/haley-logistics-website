-- Reduce SECURITY DEFINER exposure in the public API schema.
-- These three helpers read only caller claims or rows already available under
-- the caller's RLS policies. They do not require elevated table privileges.
-- is_portal_user_active remains SECURITY DEFINER because it must check
-- auth.users.banned_until, which ordinary authenticated users cannot query.

create or replace function public.is_founder_admin()
returns boolean
language sql
stable
security invoker
set search_path = ''
as $$
  select coalesce((auth.jwt() -> 'app_metadata' ->> 'role') = 'founder_admin', false);
$$;

create or replace function public.can_view_project(target_project_id uuid)
returns boolean
language sql
stable
security invoker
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
security invoker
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

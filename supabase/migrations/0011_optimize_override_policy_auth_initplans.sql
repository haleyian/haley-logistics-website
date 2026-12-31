-- Optimize per-row auth.uid() evaluation in participant override SELECT policies.
-- This preserves the same row visibility while allowing PostgreSQL to evaluate
-- auth.uid() as an initPlan rather than once per candidate row.

drop policy if exists "Users read own project access overrides" on public.project_access_overrides;
create policy "Users read own project access overrides"
on public.project_access_overrides for select to authenticated
using (
  public.is_portal_user_active()
  and (user_id = (select auth.uid()) or public.is_founder_admin())
);

drop policy if exists "Users read own section access overrides" on public.section_access_overrides;
create policy "Users read own section access overrides"
on public.section_access_overrides for select to authenticated
using (
  public.is_portal_user_active()
  and (user_id = (select auth.uid()) or public.is_founder_admin())
);

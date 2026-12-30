-- Seed the known project register without inventing project content.
-- All five records remain unpublished until the Founder completes and approves them.
insert into public.projects (project_number,name,slug,summary,is_published,sort_order)
values
 (1,'Project Inception','project-inception','',false,1),
 (2,'Project Jelly Roll','project-jelly-roll','',false,2),
 (3,'Project Offshore Assets','project-offshore-assets','',false,3),
 (4,'Project Tauntaun','project-tauntaun','',false,4),
 (5,'Tidal Arbitrage','tidal-arbitrage-mxwax11o','',false,5)
on conflict (project_number) do update
set sort_order=excluded.sort_order
where public.projects.name=excluded.name and public.projects.slug=excluded.slug;

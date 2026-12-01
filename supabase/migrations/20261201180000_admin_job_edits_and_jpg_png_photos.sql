alter table public.jobs
  add column cost numeric(12, 0) check (cost is null or cost >= 0),
  add column mechanic_name text not null default '';

drop policy jobs_update_by_role on public.jobs;

create policy jobs_update_admin
on public.jobs
for update
to authenticated
using ((select private.current_app_role()) = 'ADMIN'::public.app_role)
with check ((select private.current_app_role()) = 'ADMIN'::public.app_role);

revoke update on table public.jobs from public, anon, authenticated;
revoke update (
  plate,
  work_date,
  customer_name,
  contact_phone,
  contact_email,
  vehicle,
  chassis,
  mileage,
  work_description,
  supplies,
  notes
) on public.jobs from public, anon, authenticated;
grant update (
  plate,
  work_date,
  customer_name,
  contact_phone,
  contact_email,
  vehicle,
  chassis,
  mileage,
  work_description,
  supplies,
  notes,
  cost,
  mechanic_name
) on public.jobs to authenticated;

grant insert (cost, mechanic_name) on public.jobs to authenticated;

alter table public.job_photos
  drop constraint job_photos_mime_type_check,
  add constraint job_photos_mime_type_check
    check (mime_type in ('image/jpeg', 'image/png')) not valid;

update storage.buckets
set allowed_mime_types = array['image/jpeg', 'image/png']::text[]
where id = 'work-photos';

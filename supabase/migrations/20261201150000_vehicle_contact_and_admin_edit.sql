create policy vehicles_update_by_role
on public.vehicles
for update
to authenticated
using (
  (select private.current_app_role()) in (
    'ADMIN'::public.app_role,
    'MECHANIC'::public.app_role
  )
)
with check (
  (select private.current_app_role()) in (
    'ADMIN'::public.app_role,
    'MECHANIC'::public.app_role
  )
);

create function private.enforce_vehicle_edit_permissions()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if private.current_app_role() is distinct from 'ADMIN'::public.app_role
    and (
      new.make is distinct from old.make
      or new.model is distinct from old.model
    )
  then
    raise insufficient_privilege
      using message = 'Only ADMIN can change a vehicle make or model.';
  end if;

  return new;
end;
$$;

revoke all on function private.enforce_vehicle_edit_permissions()
from public, anon, authenticated;

create trigger enforce_vehicle_edit_permissions
before update on public.vehicles
for each row execute function private.enforce_vehicle_edit_permissions();

revoke update on table public.vehicles from public, anon, authenticated;
grant update (
  customer_name,
  contact_phone,
  contact_email,
  chassis,
  make,
  model
) on public.vehicles to authenticated;

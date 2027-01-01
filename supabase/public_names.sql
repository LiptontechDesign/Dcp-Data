alter table public.registrations
  add column public_name text,
  add column public_consent boolean not null default false,
  add constraint public_name_opt_in check (
    (not public_consent and public_name is null) or
    (public_consent and public_name is not null and public_name ~ '^[[:alpha:]][[:alpha:]''’-]{0,38}$')
  );
grant insert(public_name,public_consent) on public.registrations to anon;
create function public.shared_names(page_number int default 0)
returns jsonb language sql stable security definer set search_path='' as $$
  select coalesce(jsonb_agg(n.public_name),'[]'::jsonb)
  from (
    select public_name from public.registrations
    where public_consent and public_name is not null and desk.allowed() is true
    order by registered_at desc,entry_id
    limit 25 offset (least(greatest(page_number,0),1000000)*24)
  ) n
$$;
revoke all on function public.shared_names(int) from public,authenticated,anon;
grant execute on function public.shared_names(int) to anon;

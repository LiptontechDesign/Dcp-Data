-- Return aggregates and explicitly shared names only. Keep the demo out of public results.
create function public.community_summary(page_number int default 0)
returns jsonb language sql stable security definer set search_path='' as $$
 with entries as (
   select public_name, public_consent, registered_at, entry_id
   from public.registrations
   where desk.allowed() is true and full_name <> 'TestBloom QAonlyXZ'
 ), names as (
   select public_name from entries
   where public_consent and public_name is not null
   order by registered_at desc,entry_id
   limit 25 offset (least(greatest(page_number,0),1000000)*24)
 )
 select jsonb_build_object(
   'total',(select count(*) from entries),
   'privateCount',(select count(*) from entries where not public_consent),
   'names',coalesce((select jsonb_agg(public_name) from names),'[]'::jsonb)
 )
$$;
revoke all on function public.community_summary(int) from public,authenticated,anon;
grant execute on function public.community_summary(int) to anon;

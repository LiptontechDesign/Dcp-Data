alter table public.registrations add column first_name text, add column middle_name text, add column last_name text;
grant insert(first_name,middle_name,last_name) on public.registrations to anon;

create table public.staff_devices (
  device_id uuid primary key default gen_random_uuid(),
  label text not null default 'Staff device',
  invite_link text unique default ('https://dcp-data.vercel.app/#invite=' || gen_random_uuid()::text),
  created_at timestamptz not null default now(),
  activated_at timestamptz,
  device_hash bytea unique,
  revoked boolean not null default false
);
alter table public.staff_devices enable row level security;
revoke all on public.staff_devices from public,anon,authenticated;
create function public.staff_directory(token text, invitation text default '', term text default '', page_number int default 0, action text default 'list')
returns jsonb language plpgsql security definer set search_path='' as $$
declare
  fingerprint bytea := sha256(convert_to(token,'UTF8'));
  result jsonb;
begin
  if desk.allowed() is not true or token is null or token !~ '^[a-f0-9]{64}$' then return null; end if;
  if action='activate' then
    update public.staff_devices set device_hash=fingerprint, activated_at=now(),invite_link=null
    where invite_link='https://dcp-data.vercel.app/#invite='||invitation and not revoked and activated_at is null and created_at>now()-interval '7 days';
    if not found then return null; end if;
  end if;
  if not exists(select 1 from public.staff_devices where device_hash=fingerprint and not revoked and activated_at>now()-interval '30 days') then return null; end if;
  if action='forget' then
    update public.staff_devices set revoked=true where device_hash=fingerprint;
    return '{"closed":true}'::jsonb;
  end if;
  with matches as (
    select full_name,phone,id_number,id_status,registered_at,entry_id from public.registrations
    where strpos(lower(full_name),lower(trim(term)))>0 or strpos(id_number,trim(term))>0
      or (term ~ '^[+0-9 ()-]+$' and (strpos(phone,regexp_replace(term,'[^0-9]','','g'))>0
      or strpos('0'||substr(phone,5),regexp_replace(term,'[^0-9]','','g'))>0))
  ), batch as (
    select full_name,phone,id_number,id_status,registered_at from matches order by registered_at desc,entry_id limit 20 offset (greatest(0,least(page_number,1000000))*20)
  ) select jsonb_build_object('total',(select count(*) from matches),'rows',coalesce((select jsonb_agg(batch) from batch),'[]'::jsonb)) into result;
  return result;
end $$;
revoke all on function public.staff_directory(text,text,text,int,text) from public,authenticated,anon;
grant execute on function public.staff_directory(text,text,text,int,text) to anon;

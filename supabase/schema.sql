begin;
create schema desk;
revoke all on schema desk from public;
create function desk.allowed() returns boolean language sql stable set search_path='' as $$
select sha256(convert_to(current_setting('request.headers',true)::jsonb->>'x-register-secret','UTF8'))=decode('REPLACE_WITH_SHA256_HEX','hex')
$$;
revoke all on function desk.allowed() from public;
grant execute on function desk.allowed() to anon;
create table public.registrations(
 entry_id uuid primary key default gen_random_uuid(),
 registered_at timestamptz not null default now(),
 full_name text not null check(char_length(trim(full_name)) between 2 and 120),
 id_number text unique check(id_number ~ '^[0-9]{5,12}$'),
 phone text not null check(phone ~ '^[+]254[17][0-9]{8}$'),
 consent_confirmed boolean not null check(consent_confirmed),
 recorded_by text not null check(length(recorded_by)>0),
 id_status text not null,
 adult_confirmed boolean not null check(adult_confirmed),
 contact_consent boolean not null,
 follow_up_complete boolean not null default false,
 constraint id_consistency check ((id_status='Has ID' and id_number is not null and not contact_consent) or (id_status='No ID yet' and id_number is null and contact_consent))
);
create unique index prevent_repeat_follow_up on public.registrations(lower(trim(full_name)),phone) where id_number is null;
alter table public.registrations enable row level security;
revoke all on public.registrations from public,anon,authenticated;
grant insert(full_name,id_number,phone,consent_confirmed,recorded_by,id_status,adult_confirmed,contact_consent) on public.registrations to anon;
create policy desk_insert on public.registrations for insert to anon with check ((select desk.allowed()));
commit;

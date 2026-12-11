create table if not exists public.security_flags (key text primary key, value boolean not null default false);
insert into public.security_flags(key, value) values ('enforce_user_auth', false) on conflict (key) do nothing;
alter table public.security_flags enable row level security;
create table if not exists public.security_legacy_calls (id bigserial primary key, at timestamptz not null default now(), fn text not null, target text);
alter table public.security_legacy_calls enable row level security;

create or replace function public._su_caller(payload jsonb, out caller text, out is_admin boolean)
language plpgsql security definer set search_path to 'public' as $$
declare a jsonb := payload->'auth';
begin
  caller := null; is_admin := false;
  if a is null or jsonb_typeof(a) <> 'object' then return; end if;
  select u.username into caller from users u
   where u.username = lower(trim(coalesce(a->>'username',''))) and u.password_encoded = a->>'password' and not coalesce(u.disabled,false) limit 1;
  if caller is not null then is_admin := _user_has_perm(caller, a->>'password', 'manageUsers', 'visible'); end if;
end $$;
revoke all on function public._su_caller(jsonb) from public, anon, authenticated;

create or replace function public._su_enforced() returns boolean
language sql stable security definer set search_path to 'public' as $$
  select coalesce((select value from security_flags where key = 'enforce_user_auth'), false)
$$;
revoke all on function public._su_enforced() from public, anon, authenticated;

-- save_user, change_user_password and delete_user now read payload.auth = {username, password(hash)}.
-- While security_flags.enforce_user_auth is false, calls without auth still work and are recorded in security_legacy_calls.
-- Once the app sends auth everywhere: update public.security_flags set value = true where key = 'enforce_user_auth';

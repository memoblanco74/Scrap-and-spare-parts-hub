
alter table public.dl_vendor_esc add column if not exists ret_date date, add column if not exists result text;

create or replace function public.dl_vendor_upload(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_in int := 0; v_add int := 0; v_upd int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  with src0 as (
    select lower(trim(r->>0)) sn, left(regexp_replace(trim(coalesce(r->>1,'')), '\s+', ' ', 'g'), 200) iss, (r->>2)::date d,
           case when coalesce(r->>3,'') ~ '^\d{4}-\d{2}-\d{2}$' then (r->>3)::date end ret,
           nullif(left(trim(coalesce(r->>4,'')), 40), '') res
    from jsonb_array_elements(coalesce(payload->'rows','[]'::jsonb)) r
    where length(trim(coalesce(r->>0,''))) >= 3 and coalesce(r->>2,'') ~ '^\d{4}-\d{2}-\d{2}$'
  ), src as (
    select distinct on (sn, lower(iss), d) sn, iss, d, ret, res from src0 order by sn, lower(iss), d, (ret is null), ret desc, (res is null)
  ), up as (
    insert into dl_vendor_esc(serial_lc, issue, esc_date, ret_date, result)
    select sn, iss, d, ret, res from src
    on conflict (serial_lc, esc_date, (lower(issue))) do update
      set ret_date = coalesce(excluded.ret_date, dl_vendor_esc.ret_date), result = coalesce(excluded.result, dl_vendor_esc.result)
      where (dl_vendor_esc.ret_date, dl_vendor_esc.result) is distinct from (coalesce(excluded.ret_date, dl_vendor_esc.ret_date), coalesce(excluded.result, dl_vendor_esc.result))
    returning (xmax = 0) as ins
  )
  select (select count(*) from src), count(*) filter (where ins), count(*) filter (where not ins) into v_in, v_add, v_upd from up;
  return jsonb_build_object('ok', true, 'received', v_in, 'added', v_add, 'updated', v_upd, 'ignored', v_in - v_add - v_upd);
end $f$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_device_history(jsonb)'::regprocedure);
  if position('vendor_ret' in d) = 0 then
    d2 := replace(d, $a$select 'vendor', v.esc_date::timestamp, 'Vendor', nullif(v.issue,''), null, null, null, null, false, null$a$,
                     $b$select 'vendor', v.esc_date::timestamp, 'Vendor', nullif(v.issue,''), null, null, null, case when v.ret_date is null then v.result end, false, null$b$);
    d := d2;
    d2 := replace(d, $a$from dl_vendor_esc v where v.serial_lc = sl$a$,
                     $b$from dl_vendor_esc v where v.serial_lc = sl
      union all
      select 'vendor_ret', v.ret_date::timestamp, 'Vendor', nullif(v.issue,''), null, null, null, v.result, false, null
      from dl_vendor_esc v where v.serial_lc = sl and v.ret_date is not null$b$);
    execute d2;
  end if;
end $m$;


-- Device Lookup: Naming Check (permission deviceLookup.canViewNaming)
create or replace function public.dl_naming_check(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v jsonb; tot int; chk int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewNaming') then
    raise exception 'Permission denied';
  end if;
  select count(*) into tot from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active;
  select count(*) into chk from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active
    where dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'xceed';
  select coalesce(jsonb_agg(to_jsonb(x) order by x.name), '[]'::jsonb) into v from (
    select dm.name, dm.usr, dm.display_name, dm.serial, dm.ou, dm.scan_date,
      upper(split_part(dm.name,'-',1)) || '-' || upper(trim(dm.usr)) || '-' || split_part(dm.name,'-',3) as expected
    from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active
    where dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'xceed'
      and upper(split_part(dm.name,'-',2)) <> upper(trim(dm.usr))
  ) x;
  return jsonb_build_object('total', tot, 'checked', chk, 'rows', v);
end $f$;


-- Bell: sync clear/seen state across devices
alter table public.ar_seen add column if not exists clr_id bigint not null default 0, add column if not exists clr_cards bigint[] not null default '{}', add column if not exists seen_cards bigint[] not null default '{}';

create or replace function public._bell_ok(u text, p text) returns boolean language sql security definer set search_path to 'public' as $$
  select public._user_has_perm(u, p, 'deviceLookup', 'canViewAutoReports') or public._user_has_perm(u, p, 'spareParts', 'followUpAlerts')
$$;

create or replace function public.bell_state_get(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare r record;
begin
  if not public._bell_ok(payload->>'username', payload->>'password') then return jsonb_build_object('ok', false, 'error', 'denied'); end if;
  select * into r from ar_seen where username = payload->>'username';
  return jsonb_build_object('ok', true, 'clr_id', coalesce(r.clr_id,0), 'clr_cards', to_jsonb(coalesce(r.clr_cards,'{}'::bigint[])), 'seen_cards', to_jsonb(coalesce(r.seen_cards,'{}'::bigint[])));
end $f$;

create or replace function public.bell_state_set(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare u text := payload->>'username'; v_clr bigint := coalesce((payload->>'clr_id')::bigint, 0);
  a_clr bigint[] := coalesce(array(select jsonb_array_elements_text(coalesce(payload->'add_clr','[]'::jsonb))::bigint), '{}');
  a_seen bigint[] := coalesce(array(select jsonb_array_elements_text(coalesce(payload->'add_seen','[]'::jsonb))::bigint), '{}');
begin
  if not public._bell_ok(u, payload->>'password') then raise exception 'Permission denied'; end if;
  insert into ar_seen(username, last_id, updated_at) values (u, 0, now()) on conflict (username) do nothing;
  update ar_seen set
    clr_id = greatest(clr_id, v_clr),
    clr_cards = coalesce((select array_agg(x order by x desc) from (select distinct x from unnest(clr_cards || a_clr) x order by x desc limit 3000) q), '{}'),
    seen_cards = coalesce((select array_agg(x order by x desc) from (select distinct x from unnest(seen_cards || a_seen) x order by x desc limit 3000) q), '{}'),
    updated_at = now()
  where username = u;
  return jsonb_build_object('ok', true);
end $f$;


-- Naming Check v2: device type (Laptop/CPU) from warranty report, ignore admin users
create or replace function public.dl_naming_check(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v jsonb; tot int; chk int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewNaming') then
    raise exception 'Permission denied';
  end if;
  select count(*) into tot from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active;
  create temporary table if not exists _nm_ty (sl text primary key, item text) on commit drop;
  truncate _nm_ty;
  insert into _nm_ty
    select lower(trim(s)), min(w.item) from data w, unnest(string_to_array(w.serial_number,'/')) s
    where w.item in ('Laptop','CPU') and trim(s) <> '' group by 1 having count(distinct w.item) = 1;
  insert into _nm_ty
    select lower(trim(l.serial_number)), 'Laptop' from laptops l
    where coalesce(trim(l.serial_number),'') <> '' on conflict (sl) do nothing;
  select count(*) into chk from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active
    where dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'admin|xceed';
  select coalesce(jsonb_agg(to_jsonb(x) order by x.name), '[]'::jsonb) into v from (
    select q.name, q.usr, q.display_name, q.serial, q.ou, q.scan_date, q.dtype,
      case q.dtype when 'Laptop' then 'L' when 'CPU' then 'D' else upper(split_part(q.name,'-',1)) end || '-' || upper(trim(q.usr)) || '-' || split_part(q.name,'-',3) as expected,
      case when q.user_bad and q.type_bad then 'User + Type' when q.user_bad then 'User' else 'Type' end as issue
    from (
      select dm.name, dm.usr, dm.display_name, dm.serial, dm.ou, dm.scan_date, t.item as dtype,
        upper(split_part(dm.name,'-',2)) <> upper(trim(dm.usr)) as user_bad,
        (t.item = 'Laptop' and upper(split_part(dm.name,'-',1)) <> 'L') or (t.item = 'CPU' and upper(split_part(dm.name,'-',1)) <> 'D') as type_bad
      from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active
      left join _nm_ty t on t.sl = dm.serial_lc
      where dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'admin|xceed'
    ) q
    where q.user_bad or q.type_bad
  ) x;
  return jsonb_build_object('total', tot, 'checked', chk, 'rows', v);
end $f$;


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

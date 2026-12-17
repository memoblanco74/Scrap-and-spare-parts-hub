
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


-- Odigeo auto reports: dl_main.client_id, second send time, 4 new auto datasets (disabled until enabled in Auto Reports settings)
alter table public.dl_main add column if not exists client_id text;
alter table public.dl_auto_settings add column if not exists send_time2 text;
alter table public.dl_auto_settings drop constraint if exists dl_auto_settings_dataset_check;
alter table public.dl_auto_settings add constraint dl_auto_settings_dataset_check check (dataset = any (array['main','keys','disks','health','bitlocker','apps','odi_main','odi_apps','odi_disks','odi_health']));

create or replace function pg_temp._rep(d text, o text, n text) returns text language plpgsql as $r$
begin
  if position(o in d) = 0 then raise exception 'pattern not found: %', left(o, 60); end if;
  if position(o in substring(d from position(o in d) + 1)) > 0 then raise exception 'pattern not unique: %', left(o, 60); end if;
  return replace(d, o, n);
end $r$;

do $mig$
declare d text;
begin
  d := pg_get_functiondef('public.dl_merge_chunk(jsonb)'::regprocedure);
  d := pg_temp._rep(d, $s$nullif(e->>12,'') as tpm_version$s$, $s$nullif(e->>12,'') as tpm_version, nullif(e->>13,'') as client_id$s$);
  d := pg_temp._rep(d, $s$tpm_state = r.tpm_state, tpm_version = r.tpm_version
          where batch_id = v_batch and name_lc = v_old;$s$, $s$tpm_state = r.tpm_state, tpm_version = r.tpm_version, client_id = coalesce(r.client_id, client_id)
          where batch_id = v_batch and name_lc = v_old;$s$);
  d := pg_temp._rep(d, $s$display_name, tpm_state, tpm_version)
        values (v_batch, r.name, lower(r.name), r.serial, lower(r.serial), r.ou, r.usr, r.os_name, r.os_release, r.mac, r.ip, r.scan_date, r.memory, r.display_name, r.tpm_state, r.tpm_version)$s$, $s$display_name, tpm_state, tpm_version, client_id)
        values (v_batch, r.name, lower(r.name), r.serial, lower(r.serial), r.ou, r.usr, r.os_name, r.os_release, r.mac, r.ip, r.scan_date, r.memory, r.display_name, r.tpm_state, r.tpm_version, r.client_id)$s$);
  d := pg_temp._rep(d, $s$tpm_state = excluded.tpm_state, tpm_version = excluded.tpm_version
        where dl_main.scan_date$s$, $s$tpm_state = excluded.tpm_state, tpm_version = excluded.tpm_version, client_id = coalesce(excluded.client_id, dl_main.client_id)
        where dl_main.scan_date$s$);
  d := pg_temp._rep(d, $s$v_old text; v_old_scan timestamp; v_good boolean;$s$, $s$v_old text; v_old_scan timestamp; v_good boolean; v_mb uuid; v_rows jsonb;$s$);
  d := pg_temp._rep(d, $s$  else
    select coalesce(jsonb_agg(jsonb_build_array(x.name_lc,$s$, $s$  else
    select id into v_mb from dl_batches where dataset = 'main' and active limit 1;
    select coalesce(jsonb_agg(jsonb_build_array(coalesce((select dm.name_lc from dl_main dm where dm.batch_id = v_mb and coalesce(public._dl_good_serial(nullif(e->>6,'')), false) and dm.serial_lc = lower(trim(e->>6)) order by dm.scan_date desc nulls last limit 1), lower(e->>0)), e->1, e->2, e->3, e->4, e->5)), '[]'::jsonb) into v_rows from jsonb_array_elements(payload->'rows') e;
    select coalesce(jsonb_agg(jsonb_build_array(x.name_lc,$s$);
  d := pg_temp._rep(d, $s$x.name_lc in (select lower(e->>0) from jsonb_array_elements(payload->'rows') e);$s$, $s$x.name_lc in (select lower(e->>0) from jsonb_array_elements(v_rows) e);$s$);
  d := pg_temp._rep(d, $s$delete from dl_disks where batch_id = v_batch and name_lc in (select lower(e->>0) from jsonb_array_elements(payload->'rows') e);$s$, $s$delete from dl_disks where batch_id = v_batch and name_lc in (select lower(e->>0) from jsonb_array_elements(v_rows) e);$s$);
  d := pg_temp._rep(d, $s$nullif(e->>4,'')::numeric, nullif(e->>5,'')
    from jsonb_array_elements(payload->'rows') e;$s$, $s$nullif(e->>4,'')::numeric, nullif(e->>5,'')
    from jsonb_array_elements(v_rows) e;$s$);
  execute d;

  d := pg_get_functiondef('public.dl_device(jsonb)'::regprocedure);
  d := pg_temp._rep(d, $s$'tpm_version', m.tpm_version)$s$, $s$'tpm_version', m.tpm_version, 'client_id', m.client_id)$s$);
  execute d;

  d := pg_get_functiondef('public.dl_auto_save(jsonb)'::regprocedure);
  d := pg_temp._rep(d, $s$      send_time = coalesce(nullif(s->>'send_time',''), '08:00'),$s$, $s$      send_time = coalesce(nullif(s->>'send_time',''), '08:00'),
      send_time2 = nullif(s->>'send_time2',''),$s$);
  d := pg_temp._rep(d, $s$    update dl_auto_settings set$s$, $s$    if coalesce(s->>'send_time2','') <> '' and s->>'send_time2' !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' then raise exception 'Invalid second time for %', s->>'dataset'; end if;
    update dl_auto_settings set$s$);
  execute d;

  d := pg_get_functiondef('public.dl_auto_get(jsonb)'::regprocedure);
  d := pg_temp._rep(d, $s$when 'bitlocker' then 5 else 6 end$s$, $s$when 'bitlocker' then 5 when 'apps' then 6 when 'odi_main' then 7 when 'odi_apps' then 8 when 'odi_disks' then 9 when 'odi_health' then 10 else 11 end$s$);
  execute d;

  d := pg_get_functiondef('public.dl_auto_agent_config(jsonb)'::regprocedure);
  d := pg_temp._rep(d, $s$v_flags jsonb;
begin$s$, $s$v_flags jsonb; t text;
begin$s$);
  d := pg_temp._rep(d, $s$    for r in select * from dl_auto_settings where enabled and sender is not null loop
      slot_ts := (case when r.freq = 'daily' then now_l::date else now_l::date - ((extract(dow from now_l)::int - r.weekday + 7) % 7) end) + r.send_time::time;
      if now_l >= slot_ts + make_interval(mins => r.grace_min)
         and (r.updated_at at time zone 'Africa/Cairo') <= slot_ts + make_interval(mins => r.grace_min)
         and not exists (select 1 from dl_auto_log l where l.dataset = r.dataset and l.status = 'success' and (l.created_at at time zone 'Africa/Cairo') >= slot_ts)
         and not exists (select 1 from dl_auto_log l where l.ukey = 'missing:' || r.dataset || ':' || slot_ts::text) then
        v_over := v_over || jsonb_build_object('dataset', r.dataset, 'ukey', 'missing:' || r.dataset || ':' || slot_ts::text, 'expected', to_char(slot_ts, 'YYYY-MM-DD HH24:MI'));
      end if;
    end loop;$s$, $s$    for r in select * from dl_auto_settings where enabled and sender is not null loop
      foreach t in array array_remove(array[r.send_time, nullif(r.send_time2,'')], null) loop
        slot_ts := (case when r.freq = 'daily' then now_l::date else now_l::date - ((extract(dow from now_l)::int - r.weekday + 7) % 7) end) + t::time;
        if now_l >= slot_ts + make_interval(mins => r.grace_min)
           and (r.updated_at at time zone 'Africa/Cairo') <= slot_ts + make_interval(mins => r.grace_min)
           and not exists (select 1 from dl_auto_log l where l.dataset = r.dataset and l.status = 'success' and (l.created_at at time zone 'Africa/Cairo') >= slot_ts)
           and not exists (select 1 from dl_auto_log l where l.ukey = 'missing:' || r.dataset || ':' || slot_ts::text) then
          v_over := v_over || jsonb_build_object('dataset', r.dataset, 'ukey', 'missing:' || r.dataset || ':' || slot_ts::text, 'expected', to_char(slot_ts, 'YYYY-MM-DD HH24:MI'));
        end if;
      end loop;
    end loop;$s$);
  d := pg_temp._rep(d, $s$  if c.enabled and c.notify_missing then$s$, $s$  v_counts := v_counts || jsonb_build_object('odi_main', (select count(*) from dl_main m join dl_batches b on b.id = m.batch_id and b.active where m.client_id is not null));
  if c.enabled and c.notify_missing then$s$);
  execute d;
end $mig$;

insert into public.dl_auto_settings(dataset, enabled, sender, subject_contains, filename_contains, freq, weekday, send_time, send_time2, grace_min)
select v.ds, false, 'ahmed.khalifa@xceedcc.com', 'Odigeo Account Inventory', v.fn, 'daily', 0, '08:00', '20:00', 120
from (values ('odi_main','All Odigeo Computers main report'), ('odi_apps','All Installed Applications Auto reports'), ('odi_disks','Hard Disk serial number reports not short by Group'), ('odi_health','Disk Health Percentage by CrystalDiskInfo')) v(ds, fn)
on conflict (dataset) do nothing;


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

-- Spare part request flow
alter table public.users add column if not exists email text;

create table if not exists public.sp_requests (
  id bigserial primary key,
  created_at timestamptz not null default now(),
  requester text not null,
  part_type text not null,
  part_brand text not null default '',
  part_model text not null default '',
  qty_req int not null check (qty_req > 0),
  qty_appr int,
  site text not null,
  location text not null,
  reserved_for text not null,
  incident text not null,
  device_serial text not null,
  device_model text not null default '',
  status text not null default 'pending' check (status in ('pending','approved','rejected')),
  approver text,
  move_ticket text,
  card_id bigint,
  new_card_id bigint,
  reject_reason text,
  decided_at timestamptz
);
create index if not exists sp_requests_status_idx on public.sp_requests (status, id desc);
create index if not exists sp_requests_requester_idx on public.sp_requests (requester, id desc);
alter table public.sp_requests enable row level security;

create table if not exists public.sp_mail_outbox (
  id bigserial primary key,
  created_at timestamptz not null default now(),
  to_email text not null,
  subject text not null,
  body text not null,
  sent_at timestamptz,
  tries int not null default 0,
  last_err text
);
create index if not exists sp_mail_outbox_pending_idx on public.sp_mail_outbox (id) where sent_at is null;
alter table public.sp_mail_outbox enable row level security;

create or replace function public._sp_perm_json(u public.users) returns jsonb language sql immutable as $$
  select case when jsonb_typeof(u.permissions_json)='string' then (u.permissions_json #>> '{}')::jsonb else u.permissions_json end
$$;

create or replace function public._sp_approver_mails() returns setof text language sql security definer set search_path to 'public' as $$
  select distinct trim(u.email) from public.users u
  where coalesce(trim(u.email),'') <> '' and not coalesce(u.disabled,false)
    and coalesce((public._sp_perm_json(u))->'spApprover'->>'visible','false') = 'true'
$$;

create or replace function public._sp_mail(p_to text, p_subject text, p_body text) returns void language plpgsql security definer set search_path to 'public' as $$
begin
  if coalesce(trim(p_to),'') = '' then return; end if;
  insert into public.sp_mail_outbox (to_email, subject, body) values (trim(p_to), p_subject, p_body);
end $$;

create or replace function public._sp_name(p_user text) returns text language sql stable security definer set search_path to 'public' as $$
  select coalesce(nullif(trim((select comment from public.users where username = p_user)),''), p_user)
$$;

create or replace function public.sp_req_model(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if not (public._user_has_perm(payload->>'username', payload->>'password', 'spRequester', 'visible')
       or public._user_has_perm(payload->>'username', payload->>'password', 'spApprover', 'visible')) then
    raise exception 'Permission denied';
  end if;
  return jsonb_build_object('model', coalesce(public._dl_model_of(trim(coalesce(payload->>'serial',''))), ''));
end $$;

create or replace function public.sp_req_parts(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spRequester', 'visible') then
    raise exception 'Permission denied';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('type', t, 'brand', b, 'model', m, 'qty', q) order by t, b, m)
    from (
      select type t, coalesce(brand,'') b, coalesce(model,'') m, sum(quantity)::int q
      from public.spareparts where location = 'Smart Village Store' and quantity > 0
      group by 1,2,3
    ) x
  ), '[]'::jsonb);
end $$;

create or replace function public.sp_req_create(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  v_u text := payload->>'username';
  v_qty int := nullif(payload->>'qty','')::int;
  v_type text := trim(coalesce(payload->>'type',''));
  v_brand text := trim(coalesce(payload->>'brand',''));
  v_model text := trim(coalesce(payload->>'model',''));
  v_site text := trim(coalesce(payload->>'site',''));
  v_loc text := trim(coalesce(payload->>'location',''));
  v_res text := trim(coalesce(payload->>'reservedFor',''));
  v_inc text := trim(coalesce(payload->>'incident',''));
  v_sn text := upper(trim(coalesce(payload->>'serial','')));
  v_dm text;
  v_stock int;
  v_id bigint;
  m text;
  v_subj text;
  v_body text;
begin
  if not public._user_has_perm(v_u, payload->>'password', 'spRequester', 'visible') then raise exception 'Permission denied'; end if;
  if v_qty is null or v_qty < 1 then raise exception 'Quantity must be at least 1.'; end if;
  if v_type = '' or v_site = '' or v_loc = '' or v_res = '' or v_inc = '' or v_sn = '' then raise exception 'Please fill all fields.'; end if;
  select coalesce(sum(quantity),0) into v_stock from public.spareparts
   where location = 'Smart Village Store' and type = v_type and coalesce(brand,'') = v_brand and coalesce(model,'') = v_model;
  if v_stock <= 0 then raise exception 'This part is not available in the store.'; end if;
  v_dm := coalesce(public._dl_model_of(v_sn), nullif(trim(coalesce(payload->>'deviceModel','')),''), '');
  insert into public.sp_requests (requester, part_type, part_brand, part_model, qty_req, site, location, reserved_for, incident, device_serial, device_model)
  values (v_u, v_type, v_brand, v_model, v_qty, v_site, v_loc, v_res, v_inc, v_sn, v_dm) returning id into v_id;
  v_subj := '[Spare Parts] New request #' || v_id || ' - ' || v_qty || 'x ' || trim(v_type || ' ' || v_brand || ' ' || v_model);
  v_body := 'A new spare part request is waiting for your approval.' || E'\n\n'
    || 'Request #: ' || v_id || E'\n'
    || 'Requested by: ' || public._sp_name(v_u) || ' (' || v_u || ')' || E'\n'
    || 'Part: ' || trim(v_type || ' ' || v_brand || ' ' || v_model) || E'\n'
    || 'Quantity: ' || v_qty || E'\n'
    || 'Site: ' || v_site || E'\n'
    || 'Location: ' || v_loc || E'\n'
    || 'Account: ' || v_res || E'\n'
    || 'Incident: ' || v_inc || E'\n'
    || 'Device serial: ' || v_sn || E'\n'
    || 'Device model: ' || coalesce(nullif(v_dm,''),'-') || E'\n';
  for m in select * from public._sp_approver_mails() loop
    perform public._sp_mail(m, v_subj, v_body);
  end loop;
  return jsonb_build_object('ok', true, 'id', v_id, 'model', v_dm, 'approvers', (select count(*) from public._sp_approver_mails()));
end $$;

create or replace function public.sp_req_list(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v_u text := payload->>'username'; v_mode text := coalesce(payload->>'mode','mine');
begin
  if v_mode = 'all' then
    if not public._user_has_perm(v_u, payload->>'password', 'spApprover', 'visible') then raise exception 'Permission denied'; end if;
  else
    if not public._user_has_perm(v_u, payload->>'password', 'spRequester', 'visible') then raise exception 'Permission denied'; end if;
  end if;
  return coalesce((
    select jsonb_agg(to_jsonb(r) || jsonb_build_object('requester_name', public._sp_name(r.requester)) order by r.id desc)
    from (select * from public.sp_requests where (v_mode = 'all' or requester = v_u) order by id desc limit 500) r
  ), '[]'::jsonb);
end $$;

create or replace function public.sp_req_cards(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare r public.sp_requests;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spApprover', 'visible') then raise exception 'Permission denied'; end if;
  select * into r from public.sp_requests where id = nullif(payload->>'id','')::bigint;
  if not found then raise exception 'Request not found.'; end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', s.id, 'quantity', s.quantity, 'date', s.date, 'purchaseOrder', coalesce(s.purchase_order,''), 'comment', coalesce(s.comment,''), 'locked', coalesce(s.use_locked,false)) order by s.date, s.id)
    from public.spareparts s
    where s.location = 'Smart Village Store' and s.quantity > 0 and s.type = r.part_type and coalesce(s.brand,'') = r.part_brand and coalesce(s.model,'') = r.part_model
  ), '[]'::jsonb);
end $$;

create or replace function public.sp_req_decide(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  v_u text := payload->>'username';
  v_act text := payload->>'action';
  r public.sp_requests;
  c public.spareparts;
  v_qty int := nullif(payload->>'qty','')::int;
  v_card bigint := nullif(payload->>'cardId','')::bigint;
  v_mv text := trim(coalesce(payload->>'moveTicket',''));
  v_reason text := trim(coalesce(payload->>'reason',''));
  v_res jsonb;
  v_to text;
  v_part text;
begin
  if not public._user_has_perm(v_u, payload->>'password', 'spApprover', 'canApprove') then raise exception 'Permission denied'; end if;
  select * into r from public.sp_requests where id = nullif(payload->>'id','')::bigint for update;
  if not found then raise exception 'Request not found.'; end if;
  if r.status <> 'pending' then raise exception 'This request was already %.', r.status; end if;
  v_part := trim(r.part_type || ' ' || r.part_brand || ' ' || r.part_model);
  select email into v_to from public.users where username = r.requester;

  if v_act = 'reject' then
    if v_reason = '' then raise exception 'Please write the rejection reason.'; end if;
    update public.sp_requests set status = 'rejected', approver = v_u, reject_reason = v_reason, decided_at = now() where id = r.id;
    perform public._sp_mail(v_to, '[Spare Parts] Request #' || r.id || ' rejected',
      'Your spare part request was rejected.' || E'\n\n' || 'Request #: ' || r.id || E'\n' || 'Part: ' || v_part || E'\n' || 'Quantity: ' || r.qty_req || E'\n'
      || 'Rejected by: ' || public._sp_name(v_u) || E'\n' || 'Reason: ' || v_reason || E'\n');
    return jsonb_build_object('ok', true, 'status', 'rejected', 'mailed', coalesce(trim(v_to),'') <> '');
  elsif v_act = 'approve' then
    if v_qty is null or v_qty < 1 then raise exception 'Approved quantity must be at least 1.'; end if;
    if v_qty > r.qty_req then raise exception 'Approved quantity cannot exceed the requested quantity (%).', r.qty_req; end if;
    if v_card is null then raise exception 'Choose the store card to deduct from.'; end if;
    if v_mv = '' then raise exception 'Move ticket number is required.'; end if;
    select * into c from public.spareparts where id = v_card for update;
    if not found or c.location <> 'Smart Village Store' then raise exception 'The chosen card is not a Smart Village Store card.'; end if;
    if c.type <> r.part_type or coalesce(c.brand,'') <> r.part_brand or coalesce(c.model,'') <> r.part_model then raise exception 'The chosen card does not match the requested part.'; end if;
    perform public._part_lock_guard('single', jsonb_build_object('partId', v_card, 'username', v_u, 'password', payload->>'password'));
    v_res := public.deduct_part_transaction_core(jsonb_build_object(
      'mode','storeTransfer','partId',v_card,'quantity',v_qty,'type',c.type,'brand',c.brand,'model',c.model,'category',c.category,
      'site',r.site,'location',r.location,'reservedFor',r.reserved_for,'incident',v_mv,'purchaseOrder',coalesce(c.purchase_order,''),
      'date',to_char((now() at time zone 'Africa/Cairo')::date,'YYYY-MM-DD'),'account',v_u));
    update public.sp_requests set status = 'approved', approver = v_u, qty_appr = v_qty, move_ticket = v_mv, card_id = v_card,
      new_card_id = nullif(v_res->>'newCardId','')::bigint, decided_at = now() where id = r.id;
    perform public._sp_mail(v_to, '[Spare Parts] Request #' || r.id || ' approved',
      'Your spare part request was approved.' || E'\n\n' || 'Request #: ' || r.id || E'\n' || 'Part: ' || v_part || E'\n'
      || 'Requested quantity: ' || r.qty_req || E'\n' || 'Approved quantity: ' || v_qty || E'\n'
      || 'New card number: ' || coalesce(v_res->>'newCardId','-') || E'\n' || 'Move ticket: ' || v_mv || E'\n'
      || 'Site / Location: ' || r.site || ' / ' || r.location || E'\n' || 'Approved by: ' || public._sp_name(v_u) || E'\n');
    return jsonb_build_object('ok', true, 'status', 'approved', 'newCardId', v_res->>'newCardId', 'mailed', coalesce(trim(v_to),'') <> '');
  end if;
  raise exception 'Unknown action.';
end $$;

create or replace function public.sp_mail_pull(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._dl_auto_agent_ok(payload) then raise exception 'Permission denied'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('id', id, 'to', to_email, 'subject', subject, 'body', body) order by id)
    from (select * from public.sp_mail_outbox where sent_at is null and tries < 5 order by id limit 20) q), '[]'::jsonb);
end $$;

create or replace function public.sp_mail_done(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare e jsonb;
begin
  if not public._dl_auto_agent_ok(payload) then raise exception 'Permission denied'; end if;
  update public.sp_mail_outbox set sent_at = now(), tries = tries + 1, last_err = null
    where id in (select (x)::bigint from jsonb_array_elements_text(coalesce(payload->'ok','[]'::jsonb)) x);
  for e in select * from jsonb_array_elements(coalesce(payload->'fail','[]'::jsonb)) loop
    update public.sp_mail_outbox set tries = tries + 1, last_err = left(coalesce(e->>'err',''),300) where id = (e->>'id')::bigint;
  end loop;
  delete from public.sp_mail_outbox where sent_at < now() - interval '14 days';
  return jsonb_build_object('ok', true);
end $$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.save_user(jsonb)'::regprocedure);
  d2 := replace(d, 'disabled = coalesce((payload->>''disabled'')::boolean, disabled)', 'disabled = coalesce((payload->>''disabled'')::boolean, disabled),
          email = case when payload ? ''email'' then nullif(trim(payload->>''email''),'''') else email end');
  if d2 = d then raise exception 'save_user pattern not found'; end if;
  execute d2;
  d := pg_get_functiondef('public.admin_list_users(jsonb)'::regprocedure);
  d2 := replace(d, '''disabled'', disabled)', '''disabled'', disabled, ''mail'', coalesce(email,''''))');
  if d2 = d then raise exception 'admin_list_users pattern not found'; end if;
  execute d2;
end $m$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.sp_req_parts(jsonb)'::regprocedure);
  d2 := replace(replace(d, 'select type t, coalesce(brand,'''') b, coalesce(model,'''') m, sum(quantity)::int q', 'select type t, ''''::text b, ''''::text m, sum(quantity)::int q'), 'group by 1,2,3', 'group by 1');
  if d2 = d then raise exception 'parts pattern'; end if;
  execute d2;
  d := pg_get_functiondef('public.sp_req_create(jsonb)'::regprocedure);
  d2 := replace(d, 'and coalesce(brand,'''') = v_brand and coalesce(model,'''') = v_model;', 'and (v_brand = '''' or coalesce(brand,'''') = v_brand) and (v_model = '''' or coalesce(model,'''') = v_model);');
  if d2 = d then raise exception 'create pattern'; end if;
  execute d2;
  d := pg_get_functiondef('public.sp_req_cards(jsonb)'::regprocedure);
  d2 := replace(replace(d, 'and s.type = r.part_type and coalesce(s.brand,'''') = r.part_brand and coalesce(s.model,'''') = r.part_model', 'and s.type = r.part_type and (r.part_brand = '''' or coalesce(s.brand,'''') = r.part_brand) and (r.part_model = '''' or coalesce(s.model,'''') = r.part_model)'), '''id'', s.id,', '''id'', s.id, ''brand'', coalesce(s.brand,''''), ''model'', coalesce(s.model,''''),');
  if d2 = d then raise exception 'cards pattern'; end if;
  execute d2;
  d := pg_get_functiondef('public.sp_req_decide(jsonb)'::regprocedure);
  d2 := replace(d, 'if c.type <> r.part_type or coalesce(c.brand,'''') <> r.part_brand or coalesce(c.model,'''') <> r.part_model then', 'if c.type <> r.part_type or (r.part_brand <> '''' and coalesce(c.brand,'''') <> r.part_brand) or (r.part_model <> '''' and coalesce(c.model,'''') <> r.part_model) then');
  if d2 = d then raise exception 'decide pattern'; end if;
  execute d2;
end $m$;

alter table public.sp_requests add column if not exists purpose text not null default 'device';
do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.sp_req_create(jsonb)'::regprocedure);
  d2 := d;
  d2 := replace(d2, 'v_dm text;', 'v_dm text;
  v_purpose text := coalesce(nullif(trim(payload->>''purpose''),''''),''device'');');
  d2 := replace(d2, 'if v_qty is null or v_qty < 1 then raise exception ''Quantity must be at least 1.''; end if;', 'if v_purpose not in (''device'',''upgrade'',''stock'') then raise exception ''Choose a device serial, Upgrade Plan or Stock.''; end if;
  if v_purpose <> ''device'' then v_sn := ''''; end if;
  if v_qty is null or v_qty < 1 then raise exception ''Quantity must be at least 1.''; end if;');
  d2 := replace(d2, 'or v_inc = '''' or v_sn = '''' then', 'or v_inc = '''' or (v_purpose = ''device'' and v_sn = '''') then');
  d2 := replace(d2, 'v_dm := coalesce(public._dl_model_of(v_sn), nullif(trim(coalesce(payload->>''deviceModel'','''')),''''), '''');', 'v_dm := case when v_purpose = ''device'' then coalesce(public._dl_model_of(v_sn), nullif(trim(coalesce(payload->>''deviceModel'','''')),''''), '''') else '''' end;');
  d2 := replace(d2, 'device_serial, device_model)', 'device_serial, device_model, purpose)');
  d2 := replace(d2, 'v_sn, v_dm) returning id', 'v_sn, v_dm, v_purpose) returning id');
  d2 := replace(d2, '|| ''Device serial: '' || v_sn || E''\n''', '|| case when v_purpose = ''device'' then ''Device serial: '' || v_sn else ''Purpose: '' || case v_purpose when ''upgrade'' then ''Upgrade Plan'' else ''Stock'' end end || E''\n''');
  d2 := replace(d2, '|| ''Device model: '' || coalesce(nullif(v_dm,''''),''-'') || E''\n'';', '|| case when v_purpose = ''device'' then ''Device model: '' || coalesce(nullif(v_dm,''''),''-'') || E''\n'' else '''' end;');
  if d2 not like '%v_purpose text%' or d2 not like '%v_purpose not in%' or d2 not like '%(v_purpose = ''device'' and v_sn%' or d2 not like '%then coalesce(public._dl_model_of%' or d2 not like '%device_model, purpose)%' or d2 not like '%v_dm, v_purpose) returning%' or d2 not like '%Purpose: %' or d2 not like '%else '''' end;%' then raise exception 'create pattern'; end if;
  execute d2;
end $m$;

create or replace function public.sp_req_cards(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  r public.sp_requests;
  v_free boolean;
  v_we boolean;
  v_n int;
  v_brand boolean;
  v_cards jsonb;
  v_note text;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spApprover', 'visible') then raise exception 'Permission denied'; end if;
  select * into r from public.sp_requests where id = nullif(payload->>'id','')::bigint;
  if not found then raise exception 'Request not found.'; end if;
  v_free := lower(r.part_type) ~ '(screen|keyboard|frame|touchpad|hing)';
  v_we := coalesce(r.reserved_for,'') ~* '\mwe\M';
  select count(*) into v_n from public.spareparts s
   where s.location = 'Smart Village Store' and s.quantity > 0 and s.type = r.part_type
     and (r.part_brand = '' or coalesce(s.brand,'') = r.part_brand) and (r.part_model = '' or coalesce(s.model,'') = r.part_model)
     and (v_free or ((coalesce(s.reserved_for,'') ~* '\mwe\M') = v_we))
     and length(trim(coalesce(s.brand,''))) >= 2 and position(lower(trim(s.brand)) in lower(coalesce(r.device_model,''))) > 0;
  v_brand := r.purpose = 'device' and coalesce(r.device_model,'') <> '' and v_n > 0;
  select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'brand', coalesce(s.brand,''), 'model', coalesce(s.model,''), 'reservedFor', coalesce(s.reserved_for,''), 'quantity', s.quantity, 'date', s.date, 'purchaseOrder', coalesce(s.purchase_order,''), 'comment', coalesce(s.comment,''), 'locked', coalesce(s.use_locked,false)) order by s.date, s.id), '[]'::jsonb)
    into v_cards
    from public.spareparts s
   where s.location = 'Smart Village Store' and s.quantity > 0 and s.type = r.part_type
     and (r.part_brand = '' or coalesce(s.brand,'') = r.part_brand) and (r.part_model = '' or coalesce(s.model,'') = r.part_model)
     and (v_free or ((coalesce(s.reserved_for,'') ~* '\mwe\M') = v_we))
     and (not v_brand or (length(trim(coalesce(s.brand,''))) >= 2 and position(lower(trim(s.brand)) in lower(coalesce(r.device_model,''))) > 0));
  v_note := case when v_free then 'All accounts (this type is not group-specific)' when v_we then 'WE cards only' else 'Non-group cards only (account is not WE)' end
    || case when v_brand then ' · brand matches device model' when r.purpose = 'device' and coalesce(r.device_model,'') <> '' then ' · no card matches the device brand, brand filter not applied' when r.purpose <> 'device' then ' · requested brand/model' else '' end;
  return jsonb_build_object('cards', v_cards, 'note', v_note);
end $$;

create or replace function public.sp_req_parts(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spRequester', 'visible') then
    raise exception 'Permission denied';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('type', t, 'brand', b, 'model', m, 'qty', q) order by t, b, m)
    from (
      select type t, coalesce(brand,'') b, coalesce(model,'') m, sum(quantity)::int q
      from public.spareparts where location = 'Smart Village Store' and quantity > 0
      group by 1,2,3
    ) x
  ), '[]'::jsonb);
end $$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.sp_req_create(jsonb)'::regprocedure);
  d2 := replace(d, 'if v_purpose <> ''device'' then v_sn := ''''; end if;', 'if v_purpose <> ''device'' then v_sn := ''''; if v_brand = '''' or v_model = '''' then raise exception ''Choose the brand and model.''; end if; end if;');
  if d2 = d then raise exception 'create pattern'; end if;
  execute d2;
end $m$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.sp_req_parts(jsonb)'::regprocedure);
  d2 := replace(d, 'where location = ''Smart Village Store'' and quantity > 0', 'where location = ''Smart Village Store'' and quantity > 0 and lower(type) !~ ''(screen|keyboard|frame|touchpad|hing)''');
  if d2 = d then raise exception 'parts pattern'; end if;
  execute d2;
  d := pg_get_functiondef('public.sp_req_create(jsonb)'::regprocedure);
  d2 := replace(d, 'if v_stock <= 0 then', 'if lower(v_type) ~ ''(screen|keyboard|frame|touchpad|hing)'' then raise exception ''This type cannot be requested.''; end if;
  if v_stock <= 0 then');
  if d2 = d then raise exception 'create pattern'; end if;
  execute d2;
end $m$;

alter table public.sp_mail_outbox add column if not exists claimed_at timestamptz;

create table if not exists public.sp_mail_config (
  id int primary key default 1 check (id = 1),
  webhook_url text
);
insert into public.sp_mail_config (id) values (1) on conflict do nothing;
alter table public.sp_mail_config enable row level security;

create or replace function public._sp_kick() returns void language plpgsql security definer set search_path to 'public' as $$
declare u text;
begin
  select webhook_url into u from public.sp_mail_config where id = 1;
  if coalesce(u,'') = '' then return; end if;
  perform net.http_post(url := u, headers := jsonb_build_object('Content-Type','application/json'), body := '{}'::jsonb);
exception when others then null;
end $$;

create or replace function public._sp_notify_approvers(p_subject text, p_body text, p_skip text) returns void language plpgsql security definer set search_path to 'public' as $$
declare m text;
begin
  for m in select * from public._sp_approver_mails() loop
    if lower(m) <> lower(coalesce(trim(p_skip),'')) then perform public._sp_mail(m, p_subject, p_body); end if;
  end loop;
end $$;

create or replace function public.sp_mail_pull(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare v jsonb;
begin
  if not public._dl_auto_agent_ok(payload) then raise exception 'Permission denied'; end if;
  with c as (
    select id from public.sp_mail_outbox
    where sent_at is null and tries < 5 and (claimed_at is null or claimed_at < now() - interval '2 minutes')
    order by id limit 20 for update skip locked
  ), u as (
    update public.sp_mail_outbox o set claimed_at = now() from c where o.id = c.id
    returning o.id, o.to_email, o.subject, o.body
  )
  select coalesce(jsonb_agg(jsonb_build_object('id', id, 'to', to_email, 'subject', subject, 'body', body) order by id), '[]'::jsonb) into v from u;
  return v;
end $$;

create or replace function public.sp_mail_done(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare e jsonb;
begin
  if not public._dl_auto_agent_ok(payload) then raise exception 'Permission denied'; end if;
  update public.sp_mail_outbox set sent_at = now(), tries = tries + 1, last_err = null
    where id in (select (x)::bigint from jsonb_array_elements_text(coalesce(payload->'ok','[]'::jsonb)) x);
  for e in select * from jsonb_array_elements(coalesce(payload->'fail','[]'::jsonb)) loop
    update public.sp_mail_outbox set tries = tries + 1, claimed_at = null, last_err = left(coalesce(e->>'err',''),300) where id = (e->>'id')::bigint;
  end loop;
  delete from public.sp_mail_outbox where sent_at < now() - interval '14 days';
  return jsonb_build_object('ok', true);
end $$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.sp_req_create(jsonb)'::regprocedure);
  d2 := replace(d, '  for m in select * from public._sp_approver_mails() loop
    perform public._sp_mail(m, v_subj, v_body);
  end loop;', '  perform public._sp_notify_approvers(v_subj, v_body, (select email from public.users where username = v_u));
  perform public._sp_mail((select email from public.users where username = v_u), ''[Spare Parts] Request #'' || v_id || '' submitted'', ''Your spare part request was submitted and is waiting for approval.'' || E''\n\n'' || substr(v_body, position(E''Request #:'' in v_body)));
  perform public._sp_kick();');
  if d2 = d then raise exception 'create pattern'; end if;
  execute d2;
end $m$;

create or replace function public.sp_req_decide(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  v_u text := payload->>'username';
  v_act text := payload->>'action';
  r public.sp_requests;
  c public.spareparts;
  v_qty int := nullif(payload->>'qty','')::int;
  v_card bigint := nullif(payload->>'cardId','')::bigint;
  v_mv text := trim(coalesce(payload->>'moveTicket',''));
  v_reason text := trim(coalesce(payload->>'reason',''));
  v_res jsonb;
  v_to text;
  v_part text;
  v_info text;
  v_subj text;
  v_body text;
begin
  if not public._user_has_perm(v_u, payload->>'password', 'spApprover', 'canApprove') then raise exception 'Permission denied'; end if;
  select * into r from public.sp_requests where id = nullif(payload->>'id','')::bigint for update;
  if not found then raise exception 'Request not found.'; end if;
  if r.status <> 'pending' then raise exception 'This request was already %.', r.status; end if;
  v_part := trim(r.part_type || ' ' || r.part_brand || ' ' || r.part_model);
  select email into v_to from public.users where username = r.requester;
  v_info := 'Request #: ' || r.id || E'\n'
    || 'Requested by: ' || public._sp_name(r.requester) || ' (' || r.requester || ')' || E'\n'
    || 'Part: ' || v_part || E'\n'
    || 'Site / Location: ' || r.site || ' / ' || r.location || E'\n'
    || 'Account: ' || r.reserved_for || E'\n'
    || 'Incident: ' || r.incident || E'\n'
    || case when r.purpose = 'device' then 'Device serial: ' || r.device_serial || E'\n' || 'Device model: ' || coalesce(nullif(r.device_model,''),'-') || E'\n' else 'Purpose: ' || case r.purpose when 'upgrade' then 'Upgrade Plan' else 'Stock' end || E'\n' end
    || 'Requested quantity: ' || r.qty_req || E'\n';

  if v_act = 'reject' then
    if v_reason = '' then raise exception 'Please write the rejection reason.'; end if;
    update public.sp_requests set status = 'rejected', approver = v_u, reject_reason = v_reason, decided_at = now() where id = r.id;
    v_subj := '[Spare Parts] Request #' || r.id || ' rejected';
    v_body := v_info || 'Rejected by: ' || public._sp_name(v_u) || E'\n' || 'Reason: ' || v_reason || E'\n';
    perform public._sp_mail(v_to, v_subj, 'Your spare part request was rejected.' || E'\n\n' || v_body);
    perform public._sp_notify_approvers(v_subj, 'A spare part request was rejected.' || E'\n\n' || v_body, v_to);
    perform public._sp_kick();
    return jsonb_build_object('ok', true, 'status', 'rejected', 'mailed', coalesce(trim(v_to),'') <> '');
  elsif v_act = 'approve' then
    if v_qty is null or v_qty < 1 then raise exception 'Approved quantity must be at least 1.'; end if;
    if v_qty > r.qty_req then raise exception 'Approved quantity cannot exceed the requested quantity (%).', r.qty_req; end if;
    if v_card is null then raise exception 'Choose the store card to deduct from.'; end if;
    if v_mv = '' then raise exception 'Move ticket number is required.'; end if;
    select * into c from public.spareparts where id = v_card for update;
    if not found or c.location <> 'Smart Village Store' then raise exception 'The chosen card is not a Smart Village Store card.'; end if;
    if c.type <> r.part_type or (r.part_brand <> '' and coalesce(c.brand,'') <> r.part_brand) or (r.part_model <> '' and coalesce(c.model,'') <> r.part_model) then raise exception 'The chosen card does not match the requested part.'; end if;
    perform public._part_lock_guard('single', jsonb_build_object('partId', v_card, 'username', v_u, 'password', payload->>'password'));
    v_res := public.deduct_part_transaction_core(jsonb_build_object(
      'mode','storeTransfer','partId',v_card,'quantity',v_qty,'type',c.type,'brand',c.brand,'model',c.model,'category',c.category,
      'site',r.site,'location',r.location,'reservedFor',r.reserved_for,'incident',v_mv,'purchaseOrder',coalesce(c.purchase_order,''),
      'date',to_char((now() at time zone 'Africa/Cairo')::date,'YYYY-MM-DD'),'account',v_u));
    update public.sp_requests set status = 'approved', approver = v_u, qty_appr = v_qty, move_ticket = v_mv, card_id = v_card,
      new_card_id = nullif(v_res->>'newCardId','')::bigint, decided_at = now() where id = r.id;
    v_subj := '[Spare Parts] Request #' || r.id || ' approved';
    v_body := v_info || 'Approved quantity: ' || v_qty || E'\n' || 'New card number: ' || coalesce(v_res->>'newCardId','-') || E'\n'
      || 'Deducted from store card: ' || v_card || E'\n' || 'Move ticket: ' || v_mv || E'\n' || 'Approved by: ' || public._sp_name(v_u) || E'\n';
    perform public._sp_mail(v_to, v_subj, 'Your spare part request was approved.' || E'\n\n' || v_body);
    perform public._sp_notify_approvers(v_subj, 'A spare part request was approved.' || E'\n\n' || v_body, v_to);
    perform public._sp_kick();
    return jsonb_build_object('ok', true, 'status', 'approved', 'newCardId', v_res->>'newCardId', 'mailed', coalesce(trim(v_to),'') <> '');
  end if;
  raise exception 'Unknown action.';
end $$;

do $m$
declare d text; d2 text; k text;
begin
  d := pg_get_functiondef('public.sp_req_cards(jsonb)'::regprocedure);
  k := '     and (v_free or ((coalesce(s.reserved_for,'''') ~* ''\mwe\M'') = v_we))
     and (not v_brand';
  if position(k in d) = 0 then raise exception 'main pattern'; end if;
  d2 := replace(d, k, '     and (not v_brand');
  d2 := replace(d2, '''locked'', coalesce(s.use_locked,false)) order by s.date, s.id)', '''locked'', coalesce(s.use_locked,false), ''other'', (not v_free and ((coalesce(s.reserved_for,'''') ~* ''\mwe\M'') <> v_we))) order by (not v_free and ((coalesce(s.reserved_for,'''') ~* ''\mwe\M'') <> v_we)), s.date, s.id)');
  d2 := replace(d2, 'return jsonb_build_object(''cards'', v_cards, ''note'', v_note);', 'return jsonb_build_object(''cards'', v_cards, ''note'', v_note, ''otherLabel'', case when v_free then '''' when v_we then ''Non-group'' else ''WE'' end);');
  if d2 = d or d2 not like '%''other'', (not v_free%' or d2 not like '%otherLabel%' then raise exception 'patch pattern'; end if;
  execute d2;
end $m$;

create or replace function public.sp_req_delete(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare r public.sp_requests; v_u text := payload->>'username';
begin
  if not public._user_has_perm(v_u, payload->>'password', 'spRequester', 'visible') then raise exception 'Permission denied'; end if;
  select * into r from public.sp_requests where id = nullif(payload->>'id','')::bigint for update;
  if not found then raise exception 'Request not found.'; end if;
  if r.requester <> v_u then raise exception 'You can delete only your own requests.'; end if;
  if r.status = 'approved' then raise exception 'An approved request cannot be deleted.'; end if;
  delete from public.sp_requests where id = r.id;
  return jsonb_build_object('ok', true, 'id', r.id, 'status', r.status);
end $$;


alter table public.sp_requests add column if not exists edited_by text;
alter table public.sp_requests add column if not exists edited_at timestamptz;

create or replace function public.sp_req_edit(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $$
declare
  r public.sp_requests;
  v_u text := payload->>'username';
  v_type text; v_brand text; v_model text; v_site text; v_loc text; v_res text; v_inc text; v_sn text; v_purpose text; v_dm text; v_qty int;
begin
  if not public._user_has_perm(v_u, payload->>'password', 'spApprover', 'canApprove') then raise exception 'Permission denied'; end if;
  select * into r from public.sp_requests where id = nullif(payload->>'id','')::bigint for update;
  if not found then raise exception 'Request not found.'; end if;
  if r.status <> 'pending' then raise exception 'Only pending requests can be edited.'; end if;
  v_type := trim(coalesce(payload->>'type', r.part_type));
  v_brand := trim(coalesce(payload->>'brand', r.part_brand));
  v_model := trim(coalesce(payload->>'model', r.part_model));
  v_site := trim(coalesce(payload->>'site', r.site));
  v_loc := trim(coalesce(payload->>'location', r.location));
  v_res := trim(coalesce(payload->>'reservedFor', r.reserved_for));
  v_inc := trim(coalesce(payload->>'incident', r.incident));
  v_purpose := coalesce(nullif(trim(payload->>'purpose'),''), r.purpose);
  v_sn := upper(trim(coalesce(payload->>'serial', r.device_serial)));
  v_qty := coalesce(nullif(payload->>'qty','')::int, r.qty_req);
  if v_purpose not in ('device','upgrade','stock') then raise exception 'Choose a device serial, Upgrade Plan or Stock.'; end if;
  if v_purpose <> 'device' then
    v_sn := '';
    if v_brand = '' or v_model = '' then raise exception 'Choose the brand and model.'; end if;
  else
    v_brand := ''; v_model := '';
  end if;
  if v_qty < 1 then raise exception 'Quantity must be at least 1.'; end if;
  if v_type = '' or v_site = '' or v_loc = '' or v_res = '' or v_inc = '' or (v_purpose = 'device' and v_sn = '') then raise exception 'Please fill all fields.'; end if;
  if lower(v_type) ~ '(screen|keyboard|frame|touchpad|hing)' then raise exception 'This type cannot be requested.'; end if;
  if not exists (select 1 from public.spareparts where location = 'Smart Village Store' and quantity > 0 and type = v_type and (v_brand = '' or coalesce(brand,'') = v_brand) and (v_model = '' or coalesce(model,'') = v_model)) then raise exception 'This part is not available in the store.'; end if;
  v_dm := case when v_purpose = 'device' then coalesce(public._dl_model_of(v_sn), '') else '' end;
  update public.sp_requests set part_type = v_type, part_brand = v_brand, part_model = v_model, qty_req = v_qty, site = v_site, location = v_loc,
    reserved_for = v_res, incident = v_inc, purpose = v_purpose, device_serial = v_sn, device_model = v_dm, edited_by = v_u, edited_at = now()
  where id = r.id;
  return jsonb_build_object('ok', true, 'model', v_dm);
end $$;


create table if not exists public.dl_naming_hidden (
  dev_key text not null,
  name_lc text not null,
  name text,
  usr text,
  hidden_by text,
  hidden_at timestamptz not null default now(),
  primary key (dev_key, name_lc)
);
alter table public.dl_naming_hidden enable row level security;

create or replace function public.dl_naming_check(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v jsonb; tot int; chk int; lb record; hid int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewNaming') then
    raise exception 'Permission denied';
  end if;
  select id, created_at, file_name into lb from dl_batches where dataset = 'main' and active order by created_at desc limit 1;
  if lb.id is null then
    return jsonb_build_object('total', 0, 'checked', 0, 'hiddenCount', 0, 'rows', '[]'::jsonb, 'hidden', '[]'::jsonb, 'lastScan', null);
  end if;
  select count(*) into tot from dl_main dm where dm.batch_id = lb.id;
  create temporary table if not exists _nm_ty (sl text primary key, item text) on commit drop;
  truncate _nm_ty;
  insert into _nm_ty
    select lower(trim(s)), min(w.item) from data w, unnest(string_to_array(w.serial_number,'/')) s
    where w.item in ('Laptop','CPU') and trim(s) <> '' group by 1 having count(distinct w.item) = 1;
  insert into _nm_ty
    select lower(trim(l.serial_number)), 'Laptop' from laptops l
    where coalesce(trim(l.serial_number),'') <> '' on conflict (sl) do nothing;
  select count(*) into chk from dl_main dm
    where dm.batch_id = lb.id and dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'admin|xceed';
  create temporary table if not exists _nm_bad (name text, usr text, display_name text, serial text, ou text, scan_date timestamp, dtype text, expected text, issue text, dev_key text, name_lc text) on commit drop;
  truncate _nm_bad;
  insert into _nm_bad
    select q.name, q.usr, q.display_name, q.serial, q.ou, q.scan_date, q.dtype,
      case q.dtype when 'Laptop' then 'L' when 'CPU' then 'D' else upper(split_part(q.name,'-',1)) end || '-' || upper(trim(q.usr)) || '-' || split_part(q.name,'-',3),
      case when q.user_bad and q.type_bad then 'User + Type' when q.user_bad then 'User' else 'Type' end,
      coalesce(nullif(q.serial_lc,''), q.name_lc), q.name_lc
    from (
      select dm.name, dm.name_lc, dm.serial_lc, dm.usr, dm.display_name, dm.serial, dm.ou, dm.scan_date, t.item as dtype,
        upper(split_part(dm.name,'-',2)) <> upper(trim(dm.usr)) as user_bad,
        (t.item = 'Laptop' and upper(split_part(dm.name,'-',1)) <> 'L') or (t.item = 'CPU' and upper(split_part(dm.name,'-',1)) <> 'D') as type_bad
      from dl_main dm
      left join _nm_ty t on t.sl = dm.serial_lc
      where dm.batch_id = lb.id and dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'admin|xceed'
    ) q
    where q.user_bad or q.type_bad;
  select count(*) into hid from _nm_bad b join dl_naming_hidden h on h.dev_key = b.dev_key and h.name_lc = b.name_lc;
  select coalesce(jsonb_agg(to_jsonb(b) - 'name_lc' order by b.name), '[]'::jsonb) into v
    from _nm_bad b where not exists (select 1 from dl_naming_hidden h where h.dev_key = b.dev_key and h.name_lc = b.name_lc);
  return jsonb_build_object('total', tot, 'checked', chk, 'hiddenCount', hid, 'rows', v,
    'hidden', (select coalesce(jsonb_agg(to_jsonb(b) - 'name_lc' || jsonb_build_object('hidden_by', h.hidden_by, 'hidden_at', h.hidden_at) order by b.name), '[]'::jsonb)
               from _nm_bad b join dl_naming_hidden h on h.dev_key = b.dev_key and h.name_lc = b.name_lc),
    'lastScan', jsonb_build_object('at', lb.created_at, 'file', lb.file_name, 'newestDevice', (select max(scan_date) from dl_main where batch_id = lb.id)));
end $f$;

create or replace function public.dl_naming_hide(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare it jsonb; n int := 0; v_hide boolean := coalesce((payload->>'hide')::boolean, true); k text; nl text;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewNaming') then
    raise exception 'Permission denied';
  end if;
  for it in select * from jsonb_array_elements(coalesce(payload->'items', '[]'::jsonb)) loop
    nl := lower(trim(coalesce(it->>'name','')));
    k := coalesce(nullif(lower(trim(coalesce(it->>'serial',''))), ''), nl);
    if nl = '' then continue; end if;
    if v_hide then
      insert into dl_naming_hidden(dev_key, name_lc, name, usr, hidden_by) values (k, nl, it->>'name', it->>'usr', payload->>'username')
      on conflict (dev_key, name_lc) do nothing;
    else
      delete from dl_naming_hidden where dev_key = k and name_lc = nl;
    end if;
    n := n + 1;
  end loop;
  return jsonb_build_object('ok', true, 'n', n);
end $f$;


-- Naming Check v4: device type fallback from model keywords when serial is not in the warranty/laptops tables
create or replace function public.dl_naming_check(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v jsonb; tot int; chk int; lb record; hid int; v_lap text := '(probook|elitebook|thinkpad|latitude|notebook|zbook|pavilion|inspiron|vostro|ideapad|spectre|envy|\m(240|245|246|250|255|256)\s*g[0-9])'; v_cpu text := '(prodesk|elitedesk|optiplex|thinkcentre|esprimo|compaq\s*(elite|pro|6|8)|\m(mt|sff|usff|tower|microtower|desktop)\M|\m290\s*g[0-9]|400\s*4g\s*3mt|\mm019\M)';
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewNaming') then
    raise exception 'Permission denied';
  end if;
  select id, created_at, file_name into lb from dl_batches where dataset = 'main' and active order by created_at desc limit 1;
  if lb.id is null then
    return jsonb_build_object('total', 0, 'checked', 0, 'hiddenCount', 0, 'rows', '[]'::jsonb, 'hidden', '[]'::jsonb, 'lastScan', null);
  end if;
  select count(*) into tot from dl_main dm where dm.batch_id = lb.id;
  create temporary table if not exists _nm_ty (sl text primary key, item text, src text) on commit drop;
  truncate _nm_ty;
  insert into _nm_ty
    select lower(trim(s)), min(w.item), 'serial' from data w, unnest(string_to_array(w.serial_number,'/')) s
    where w.item in ('Laptop','CPU') and trim(s) <> '' group by 1 having count(distinct w.item) = 1;
  insert into _nm_ty
    select lower(trim(l.serial_number)), 'Laptop', 'serial' from laptops l
    where coalesce(trim(l.serial_number),'') <> '' on conflict (sl) do nothing;
  create temporary table if not exists _nm_m (sl text primary key, model text) on commit drop;
  truncate _nm_m;
  insert into _nm_m
    select x.sl, coalesce(m1.model, m2.model) from (
      select distinct dm.serial_lc sl from dl_main dm left join _nm_ty t on t.sl = dm.serial_lc
      where dm.batch_id = lb.id and t.sl is null and coalesce(dm.serial_lc,'') <> ''
    ) x
    left join (select lower(trim(s)) sl, min(nullif(trim(w.asset_description),'')) model from data w, unnest(string_to_array(w.serial_number,'/')) s group by 1) m1 on m1.sl = x.sl
    left join (select lower(trim(a.serial_number)) sl, min(nullif(trim(coalesce(a.brand,'')||' '||coalesce(a.model,'')),'')) model from assets a group by 1) m2 on m2.sl = x.sl
    where coalesce(m1.model, m2.model) is not null;
  insert into _nm_ty
    select sl, case when model ~* v_lap and model !~* v_cpu then 'Laptop' when model ~* v_cpu and model !~* v_lap then 'CPU' end, 'model'
    from _nm_m where (model ~* v_lap) <> (model ~* v_cpu)
    on conflict (sl) do nothing;
  select count(*) into chk from dl_main dm
    where dm.batch_id = lb.id and dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'admin|xceed';
  create temporary table if not exists _nm_bad (name text, usr text, display_name text, serial text, ou text, scan_date timestamp, dtype text, dtype_src text, expected text, issue text, dev_key text, name_lc text) on commit drop;
  truncate _nm_bad;
  insert into _nm_bad
    select q.name, q.usr, q.display_name, q.serial, q.ou, q.scan_date, q.dtype, q.src,
      case q.dtype when 'Laptop' then 'L' when 'CPU' then 'D' else upper(split_part(q.name,'-',1)) end || '-' || upper(trim(q.usr)) || '-' || split_part(q.name,'-',3),
      case when q.user_bad and q.type_bad then 'User + Type' when q.user_bad then 'User' else 'Type' end,
      coalesce(nullif(q.serial_lc,''), q.name_lc), q.name_lc
    from (
      select dm.name, dm.name_lc, dm.serial_lc, dm.usr, dm.display_name, dm.serial, dm.ou, dm.scan_date, t.item as dtype, t.src,
        upper(split_part(dm.name,'-',2)) <> upper(trim(dm.usr)) as user_bad,
        (t.item = 'Laptop' and upper(split_part(dm.name,'-',1)) <> 'L') or (t.item = 'CPU' and upper(split_part(dm.name,'-',1)) <> 'D') as type_bad
      from dl_main dm
      left join _nm_ty t on t.sl = dm.serial_lc
      where dm.batch_id = lb.id and dm.name ~* '^[LD]-[^-]+-[^-]+$' and coalesce(trim(dm.usr),'') <> '' and dm.usr !~* 'admin|xceed'
    ) q
    where q.user_bad or q.type_bad;
  select count(*) into hid from _nm_bad b join dl_naming_hidden h on h.dev_key = b.dev_key and h.name_lc = b.name_lc;
  select coalesce(jsonb_agg(to_jsonb(b) - 'name_lc' order by b.name), '[]'::jsonb) into v
    from _nm_bad b where not exists (select 1 from dl_naming_hidden h where h.dev_key = b.dev_key and h.name_lc = b.name_lc);
  return jsonb_build_object('total', tot, 'checked', chk, 'hiddenCount', hid, 'rows', v,
    'hidden', (select coalesce(jsonb_agg(to_jsonb(b) - 'name_lc' || jsonb_build_object('hidden_by', h.hidden_by, 'hidden_at', h.hidden_at) order by b.name), '[]'::jsonb)
               from _nm_bad b join dl_naming_hidden h on h.dev_key = b.dev_key and h.name_lc = b.name_lc),
    'lastScan', jsonb_build_object('at', lb.created_at, 'file', lb.file_name, 'newestDevice', (select max(scan_date) from dl_main where batch_id = lb.id)),
    'byModel', (select count(*) from _nm_ty where src = 'model'));
end $f$;


do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_naming_check(jsonb)'::regprocedure);
  if position('''unknown''' in d) > 0 then return; end if;
  d2 := replace(d, '''byModel'', (select count(*) from _nm_ty where src = ''model''));',
    '''byModel'', (select count(*) from _nm_ty where src = ''model''),
    ''unknown'', (select coalesce(jsonb_agg(jsonb_build_object(''name'', dm.name, ''usr'', dm.usr, ''display_name'', dm.display_name, ''serial'', dm.serial, ''ou'', dm.ou, ''scan_date'', dm.scan_date, ''model'', m.model) order by dm.name), ''[]''::jsonb)
      from dl_main dm left join _nm_ty t on t.sl = dm.serial_lc left join _nm_m m on m.sl = dm.serial_lc
      where dm.batch_id = lb.id and t.sl is null and dm.name ~* ''^[LD]-[^-]+-[^-]+$'' and coalesce(trim(dm.usr),'''') <> '''' and dm.usr !~* ''admin|xceed''));');
  if d2 = d then raise exception 'pattern'; end if;
  execute d2;
end $m$;


create table if not exists public.dl_model_types (
  model_lc text primary key,
  model text not null,
  item text not null check (item in ('Laptop','CPU')),
  set_by text,
  set_at timestamptz not null default now()
);
alter table public.dl_model_types enable row level security;

create or replace function public.dl_naming_settype(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_model text := trim(coalesce(payload->>'model','')); v_item text := coalesce(payload->>'item','');
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewNaming') then
    raise exception 'Permission denied';
  end if;
  if v_model = '' then raise exception 'Model is required.'; end if;
  if v_item = '' then
    delete from dl_model_types where model_lc = lower(v_model);
  elsif v_item in ('Laptop','CPU') then
    insert into dl_model_types(model_lc, model, item, set_by) values (lower(v_model), v_model, v_item, payload->>'username')
    on conflict (model_lc) do update set item = excluded.item, model = excluded.model, set_by = excluded.set_by, set_at = now();
  else
    raise exception 'Invalid type.';
  end if;
  return jsonb_build_object('ok', true);
end $f$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_naming_check(jsonb)'::regprocedure);
  if position('manualModels' in d) > 0 then return; end if;
  d2 := replace(d, E'  insert into _nm_ty\n    select sl, case', E'  insert into _nm_ty\n    select m.sl, mt.item, ''manual'' from _nm_m m join dl_model_types mt on mt.model_lc = lower(trim(m.model)) on conflict (sl) do nothing;\n  insert into _nm_ty\n    select sl, case');
  if d2 = d then raise exception 'pattern1'; end if;
  d := d2;
  d2 := replace(d, '''byModel'', (select count(*) from _nm_ty where src = ''model''),', '''byModel'', (select count(*) from _nm_ty where src = ''model''),
    ''manualModels'', (select coalesce(jsonb_agg(jsonb_build_object(''model'', mt.model, ''item'', mt.item, ''n'', coalesce(c.n,0), ''set_by'', mt.set_by) order by mt.model), ''[]''::jsonb) from dl_model_types mt left join (select lower(trim(m.model)) k, count(*) n from _nm_m m join _nm_ty t on t.sl = m.sl and t.src = ''manual'' group by 1) c on c.k = mt.model_lc),');
  if d2 = d then raise exception 'pattern2'; end if;
  execute d2;
end $m$;


create or replace function public.dl_device_types(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_lap text := '(probook|elitebook|thinkpad|latitude|notebook|zbook|pavilion|inspiron|vostro|ideapad|spectre|envy|\m(240|245|246|250|255|256)\s*g[0-9])'; v_cpu text := '(prodesk|elitedesk|optiplex|thinkcentre|esprimo|compaq\s*(elite|pro|6|8)|\m(mt|sff|usff|tower|microtower|desktop)\M|\m290\s*g[0-9]|400\s*4g\s*3mt|\mm019\M)'; res jsonb;
begin
  if not exists (select 1 from public.users u where u.username = payload->>'username' and u.password_encoded = payload->>'password' and not coalesce(u.disabled,false)) then
    raise exception 'Permission denied';
  end if;
  create temporary table if not exists _dt_in (sl text primary key) on commit drop;
  truncate _dt_in;
  insert into _dt_in select distinct lower(trim(s)) from jsonb_array_elements_text(coalesce(payload->'serials','[]'::jsonb)) s where trim(s) <> '';
  create temporary table if not exists _dt_ty (sl text primary key, item text, src text, model text) on commit drop;
  truncate _dt_ty;
  insert into _dt_ty
    select lower(trim(s)), min(w.item), 'serial', null from public.data w, unnest(string_to_array(w.serial_number,'/')) s
    where w.item in ('Laptop','CPU') and lower(trim(s)) in (select sl from _dt_in) group by 1 having count(distinct w.item) = 1;
  insert into _dt_ty
    select lower(trim(l.serial_number)), 'Laptop', 'serial', null from public.laptops l
    where lower(trim(l.serial_number)) in (select sl from _dt_in) on conflict (sl) do nothing;
  create temporary table if not exists _dt_m (sl text primary key, model text) on commit drop;
  truncate _dt_m;
  insert into _dt_m
    select x.sl, coalesce(m1.model, m2.model) from (select i.sl from _dt_in i left join _dt_ty t on t.sl = i.sl where t.sl is null) x
    left join (select lower(trim(s)) sl, min(nullif(trim(w.asset_description),'')) model from public.data w, unnest(string_to_array(w.serial_number,'/')) s where lower(trim(s)) in (select sl from _dt_in) group by 1) m1 on m1.sl = x.sl
    left join (select lower(trim(a.serial_number)) sl, min(nullif(trim(coalesce(a.brand,'')||' '||coalesce(a.model,'')),'')) model from public.assets a where lower(trim(a.serial_number)) in (select sl from _dt_in) group by 1) m2 on m2.sl = x.sl
    where coalesce(m1.model, m2.model) is not null;
  insert into _dt_ty select m.sl, mt.item, 'manual', m.model from _dt_m m join public.dl_model_types mt on mt.model_lc = lower(trim(m.model)) on conflict (sl) do nothing;
  insert into _dt_ty
    select sl, case when model ~* v_lap and model !~* v_cpu then 'Laptop' else 'CPU' end, 'model', model
    from _dt_m where (model ~* v_lap) <> (model ~* v_cpu) on conflict (sl) do nothing;
  select coalesce(jsonb_object_agg(sl, jsonb_build_object('type', item, 'src', src)), '{}'::jsonb) into res from _dt_ty;
  return res;
end $f$;


drop function if exists public.log_presence_event(jsonb);
drop function if exists public.get_presence_events(jsonb);
drop function if exists public.clear_presence_events(jsonb);
drop table if exists public.presence_events;


do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_auto_results(jsonb)'::regprocedure);
  if position('interval ''7 days''' in d) > 0 then return; end if;
  d2 := replace(d, 'from (select * from dl_auto_log order by id desc limit 60) l', 'from (select * from dl_auto_log where created_at > now() - interval ''7 days'' order by id desc limit 200) l');
  if d2 = d then raise exception 'pattern'; end if;
  execute d2;
end $m$;

create or replace function public.dl_auto_log_prune() returns void language sql security definer set search_path to 'public' as $$
  delete from dl_auto_log
  where created_at < now() - interval '14 days'
     or (created_at < now() - interval '7 days' and status not in ('success','skipped'));
$$;

select cron.schedule('dl-auto-log-prune', '30 0 * * *', 'select public.dl_auto_log_prune()');

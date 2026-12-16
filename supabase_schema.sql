
alter table public.upg_projects add column if not exists man jsonb not null default '{}'::jsonb;

create or replace function public._upg_perm(p_user text, p_pass text, p_key text) returns boolean language sql stable security definer set search_path to 'public' as $f$
  select case p_key
    when 'visible' then public._user_has_perm(p_user, p_pass, 'upgradeTracker', 'visible') or public._user_has_perm(p_user, p_pass, 'upgTrack', 'visible')
    when 'import' then public._user_has_perm(p_user, p_pass, 'upgradeTracker', 'canEdit') or public._user_has_perm(p_user, p_pass, 'upgTrack', 'canImport')
    when 'delete' then public._user_has_perm(p_user, p_pass, 'upgradeTracker', 'canDelete') or public._user_has_perm(p_user, p_pass, 'upgTrack', 'canDelete')
    else false end
$f$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.upg_list(jsonb)'::regprocedure);
  d2 := replace(d, $a$public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'visible')$a$, $b$public._upg_perm(payload->>'username', payload->>'password', 'visible')$b$);
  if d2 <> d then execute d2; end if;
  d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure);
  d2 := replace(d, $a$public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit')$a$, $b$public._upg_perm(payload->>'username', payload->>'password', 'import')$b$);
  if d2 <> d then execute d2; end if;
  d := pg_get_functiondef('public.upg_delete(jsonb)'::regprocedure);
  d2 := replace(d, $a$public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canDelete')$a$, $b$public._upg_perm(payload->>'username', payload->>'password', 'delete')$b$);
  if d2 <> d then execute d2; end if;
end $m$;

create or replace function public.upg2_view(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_res jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgTrack', 'visible') then raise exception 'Permission denied'; end if;
  select jsonb_build_object('id', p.id, 'name', p.name, 'actions', to_jsonb(p.actions), 'problems', p.problems, 'last_import', p.last_import, 'created_by', p.created_by, 'created_at', p.created_at,
    'rows', coalesce((
      select jsonb_agg(jsonb_build_object('aid', x.aid, 'sn', x.sn, 'name', m.name, 'user', coalesce(m.usr, x.u0), 'display', m.display_name, 'mem', m.memory, 'os', m.os_name, 'scan', m.scan_date,
        'a', x.v->0, 'w', (x.v->>1)::int, 'ssd', dk.ssd, 'hdd', dk.hdd, 'man', coalesce(p.man->x.aid::text, '{}'::jsonb)) order by m.name nulls last, x.sn)
      from (select (e.key)::bigint aid, e.value v, a.serial_number sn, nullif(e.value->>5, '') u0, coalesce(nullif(e.value->>7, ''), lower(trim(a.serial_number))) sl from jsonb_each(p.devices) e left join assets a on a.id = (e.key)::bigint) x
      left join lateral (select dm.name, dm.usr, dm.display_name, dm.os_name, dm.memory, dm.scan_date, dm.name_lc from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active where dm.serial_lc = x.sl limit 1) m on true
      left join lateral (select bool_or(upper(dd.dtype) = 'SSD') ssd, bool_or(upper(dd.dtype) = 'HDD') hdd from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active where dd.name_lc = m.name_lc) dk on true
    ), '[]'::jsonb))
  into v_res from upg_projects p where p.id = v_id;
  if v_res is null then raise exception 'Project not found'; end if;
  return v_res;
end $f$;

create or replace function public.upg2_set(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_aid text := payload->>'aid'; v_p jsonb := coalesce(payload->'patch', '{}'::jsonb);
        v_man jsonb; v_dev jsonb; v_actions text[]; v_cur jsonb; v_req text; v_ix int; v_s int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgTrack', 'canEdit') then raise exception 'Permission denied'; end if;
  select man, devices, actions into v_man, v_dev, v_actions from upg_projects where id = v_id for update;
  if v_dev is null then raise exception 'Project not found'; end if;
  if not (v_dev ? v_aid) then raise exception 'Device not in project'; end if;
  v_cur := coalesce(v_man->v_aid, '{}'::jsonb);
  if v_p ? 's' then
    v_s := (v_p->>'s')::int;
    if v_s not in (0,1,2) then raise exception 'Invalid status'; end if;
    v_cur := case when v_s = 0 then v_cur - 's' else v_cur || jsonb_build_object('s', v_s) end;
  end if;
  if v_p ? 'r' then v_cur := case when jsonb_typeof(v_p->'r') = 'array' and jsonb_array_length(v_p->'r') > 0 then v_cur || jsonb_build_object('r', v_p->'r') else v_cur - 'r' end; end if;
  if v_p ? 'a' then v_cur := case when jsonb_typeof(v_p->'a') = 'array' and jsonb_array_length(v_p->'a') > 0 then v_cur || jsonb_build_object('a', v_p->'a') else v_cur - 'a' end; end if;
  if v_p ? 'n' then v_cur := case when coalesce(trim(v_p->>'n'), '') <> '' then v_cur || jsonb_build_object('n', left(trim(v_p->>'n'), 300)) else v_cur - 'n' end; end if;
  if (v_cur - 'by' - 't') = '{}'::jsonb then v_man := v_man - v_aid;
  else v_man := jsonb_set(v_man, array[v_aid], v_cur || jsonb_build_object('by', payload->>'username', 't', extract(epoch from now())::bigint)); end if;
  if v_p ? 'w' then
    v_dev := jsonb_set(v_dev, array[v_aid, '1'], to_jsonb(case when (v_p->>'w')::int in (1,2) then (v_p->>'w')::int else 0 end));
  end if;
  if v_p ? 'req' then
    v_req := trim(coalesce(v_p->>'req', ''));
    if v_req = '' then v_ix := -1;
    else
      if not (v_req = any(v_actions)) then v_actions := v_actions || v_req; end if;
      v_ix := array_position(v_actions, v_req) - 1;
    end if;
    v_dev := jsonb_set(v_dev, array[v_aid, '0'], to_jsonb(v_ix));
  end if;
  update upg_projects set man = v_man, devices = v_dev, actions = v_actions, updated_at = now() where id = v_id;
  return jsonb_build_object('ok', true, 'man', coalesce(v_man->v_aid, '{}'::jsonb), 'actions', to_jsonb(v_actions));
end $f$;

-- Scrap & Spare Parts Hub - Supabase schema (structure only, no data)
-- Project: auurmvfaqkxaxowxoqkl
-- Generated: 2026-11-28
-- Rebuild order: extensions, sequences, tables, foreign keys, indexes, RLS, policies, functions, triggers, realtime, cron.
-- Edge Function usage-stats is in supabase/functions/usage-stats/index.ts (secret SB_USAGE_TOKEN must be set manually).

create extension if not exists pgcrypto;
create extension if not exists "uuid-ossp";
create extension if not exists pg_net;
create extension if not exists pg_cron;
create extension if not exists pg_stat_statements;

create sequence if not exists public.presence_events_id_seq as bigint start 1 increment 1;
create sequence if not exists public.mc_prices_id_seq as bigint start 1 increment 1;
create sequence if not exists public.mc_manual_id_seq as bigint start 1 increment 1;
create sequence if not exists public.usage_readings_id_seq as bigint start 1 increment 1;
create sequence if not exists public.change_log_seq_seq as bigint start 1 increment 1;
create sequence if not exists public.delta_verify_id_seq as bigint start 1 increment 1;
create sequence if not exists public."KSlogs_id_seq" as bigint start 1 increment 1;
create sequence if not exists public.accountlogs_id_seq as bigint start 1 increment 1;
create sequence if not exists public.assets_id_seq as bigint start 1 increment 1;
create sequence if not exists public.data_id_seq as bigint start 1 increment 1;
create sequence if not exists public.deducthistory_id_seq as bigint start 1 increment 1;
create sequence if not exists public.downgrade_id_seq as bigint start 1 increment 1;
create sequence if not exists public.groups_id_seq as bigint start 1 increment 1;
create sequence if not exists public.laptops_id_seq as bigint start 1 increment 1;
create sequence if not exists public.logs_id_seq as bigint start 1 increment 1;
create sequence if not exists public.spareparts_id_seq as bigint start 1 increment 1;
create sequence if not exists public.usagehistory_id_seq as bigint start 1 increment 1;
create sequence if not exists public.users_id_seq as bigint start 1 increment 1;
create sequence if not exists public.printers_id_seq as bigint start 1 increment 1;
create sequence if not exists public.part_repairs_id_seq as bigint start 1 increment 1;
create sequence if not exists public.installed_computers_id_seq as bigint start 1 increment 1;
create sequence if not exists public.dl_main_id_seq as bigint start 1 increment 1;
create sequence if not exists public.dl_keys_id_seq as bigint start 1 increment 1;
create sequence if not exists public.dl_disks_id_seq as bigint start 1 increment 1;
create sequence if not exists public.dl_bitlocker_id_seq as bigint start 1 increment 1;
create sequence if not exists public.installed_app_defs_id_seq as integer start 1 increment 1;

create table if not exists public."KSlogs" (
  created_at timestamp with time zone not null,
  username text,
  action text,
  details text,
  file_id text,
  id bigint not null,
  constraint "KSlogs_pkey" PRIMARY KEY (id)
);
create table if not exists public.accountlogs (
  id bigint not null,
  created_at timestamp with time zone,
  username text,
  action text,
  details text,
  constraint accountlogs_pkey PRIMARY KEY (id)
);
create table if not exists public.accounts (
  id text not null,
  site text,
  name text,
  floor text,
  convention text,
  image text,
  image_type text,
  windows_activation text,
  domain text,
  software_apps text,
  wfh_apps text,
  knowledge_links text,
  floor_plan_urls text,
  constraint accounts_pkey PRIMARY KEY (id)
);
create table if not exists public.app_config (
  key text not null,
  value text,
  constraint app_config_pkey PRIMARY KEY (key)
);
create table if not exists public.app_settings (
  key text not null,
  value text not null,
  updated_at timestamp with time zone default now() not null,
  updated_by text,
  constraint app_settings_pkey PRIMARY KEY (key)
);
create table if not exists public.assets (
  brand text,
  model text,
  serial_number text,
  id bigint not null,
  "Comment" text,
  constraint assets_pkey PRIMARY KEY (id)
);
create table if not exists public.change_log (
  seq bigint default nextval('change_log_seq_seq'::regclass) not null,
  tbl text not null,
  row_id bigint not null,
  op character(1) not null,
  at timestamp with time zone default now() not null,
  constraint change_log_pkey PRIMARY KEY (seq)
);
create table if not exists public.cl_meta (
  id integer default 1 not null,
  pruned_upto bigint default 0 not null,
  constraint cl_meta_pkey PRIMARY KEY (id)
);
create table if not exists public.daily_work_entries (
  username text not null,
  entries jsonb default '[]'::jsonb not null,
  updated_at timestamp with time zone default now() not null,
  constraint daily_work_entries_pkey PRIMARY KEY (username)
);
create table if not exists public.data (
  item text,
  asset_description text,
  serial_number text,
  dis date,
  end_of_warranty date,
  warranty_status text,
  remaining_days bigint,
  provider text,
  warranty_years bigint,
  po text,
  comments text,
  column3 text,
  id bigint not null,
  constraint data_pkey PRIMARY KEY (id)
);
create table if not exists public.deducthistory (
  date timestamp without time zone,
  part_id bigint,
  type text,
  brand text,
  model text,
  quantity bigint,
  reason text,
  account text,
  id bigint not null,
  store_part_id bigint,
  part_sn text,
  constraint deducthistory_pkey PRIMARY KEY (id)
);
create table if not exists public.delta_verify (
  id bigint default nextval('delta_verify_id_seq'::regclass) not null,
  at timestamp with time zone default now() not null,
  username text,
  tbl text,
  full_rows integer,
  delta_rows integer,
  missing integer,
  extra integer,
  differ integer,
  constraint delta_verify_pkey PRIMARY KEY (id)
);
create table if not exists public.dl_batches (
  id uuid default gen_random_uuid() not null,
  dataset text not null,
  created_at timestamp with time zone default now() not null,
  uploaded_by text,
  file_name text,
  row_count integer default 0 not null,
  active boolean default false not null,
  constraint dl_batches_pkey PRIMARY KEY (id),
  constraint dl_batches_dataset_check CHECK ((dataset = ANY (ARRAY['main'::text, 'keys'::text, 'disks'::text, 'bitlocker'::text, 'health'::text])))
);
create table if not exists public.dl_bitlocker (
  id bigint default nextval('dl_bitlocker_id_seq'::regclass) not null,
  batch_id uuid not null,
  name_lc text not null,
  key_id text,
  recovery_pw text,
  usr text,
  serial text,
  constraint dl_bitlocker_pkey PRIMARY KEY (id)
);
create table if not exists public.dl_disks (
  id bigint default nextval('dl_disks_id_seq'::regclass) not null,
  batch_id uuid not null,
  name_lc text not null,
  dtype text,
  model text,
  serial text,
  size_gb numeric,
  smart text,
  health_pct integer,
  temp_c integer,
  letters text,
  serial_cdi text,
  health_status text,
  constraint dl_disks_pkey PRIMARY KEY (id)
);
create table if not exists public.dl_keys (
  id bigint default nextval('dl_keys_id_seq'::regclass) not null,
  batch_id uuid not null,
  name_lc text not null,
  arch text,
  win_key text,
  serial text,
  constraint dl_keys_pkey PRIMARY KEY (id)
);
create table if not exists public.dl_main (
  id bigint default nextval('dl_main_id_seq'::regclass) not null,
  batch_id uuid not null,
  name text not null,
  name_lc text not null,
  serial text,
  serial_lc text,
  ou text,
  usr text,
  os_name text,
  os_release text,
  mac text,
  ip text,
  scan_date timestamp without time zone,
  memory text,
  display_name text,
  tpm_state text,
  tpm_version text,
  constraint dl_main_batch_id_name_lc_key UNIQUE (batch_id, name_lc),
  constraint dl_main_pkey PRIMARY KEY (id)
);
create table if not exists public.downgrade (
  "timestamp" timestamp without time zone,
  type text,
  brand text,
  model text,
  part_sn text,
  part_model text,
  device_brand text,
  device_model text,
  device_sn text,
  qty text,
  reason text,
  "user" text,
  id bigint not null,
  constraint downgrade_pkey PRIMARY KEY (id)
);
create table if not exists public.email_template_settings (
  template_key text not null,
  to_addr text default ''::text not null,
  cc_addr text default ''::text not null,
  updated_at timestamp with time zone default now() not null,
  constraint email_template_settings_pkey PRIMARY KEY (template_key)
);
create table if not exists public.folder_counts (
  folder_id text not null,
  folder_name text,
  file_count bigint,
  primary_key numeric[],
  constraint folder_counts_pkey PRIMARY KEY (folder_id)
);
create table if not exists public.groups (
  group_name text,
  component_type text,
  compatible_models text,
  id bigint not null,
  constraint groups_pkey PRIMARY KEY (id)
);
create table if not exists public.installed_app_defs (
  id integer default nextval('installed_app_defs_id_seq'::regclass) not null,
  name text not null,
  version text default ''::text not null,
  constraint installed_app_defs_name_version_key UNIQUE (name, version),
  constraint installed_app_defs_pkey PRIMARY KEY (id)
);
create table if not exists public.installed_app_items (
  computer_id bigint not null,
  app_id integer not null
);
create table if not exists public.installed_batches (
  id uuid default gen_random_uuid() not null,
  created_at timestamp with time zone default now() not null,
  uploaded_by text,
  file_name text,
  computers integer default 0 not null,
  apps integer default 0 not null,
  active boolean default false not null,
  constraint installed_batches_pkey PRIMARY KEY (id)
);
create table if not exists public.installed_computers (
  id bigint default nextval('installed_computers_id_seq'::regclass) not null,
  batch_id uuid not null,
  name text not null,
  name_lc text not null,
  scan_date timestamp without time zone,
  app_count integer default 0 not null,
  constraint installed_computers_batch_id_name_lc_key UNIQUE (batch_id, name_lc),
  constraint installed_computers_pkey PRIMARY KEY (id)
);
create table if not exists public.laptops (
  brand text,
  laptop_model text,
  serial_number text,
  site text,
  id bigint not null,
  current_location text,
  move_incidents text,
  email_status text,
  custody_status text,
  screen boolean,
  keyboard boolean,
  touchpad boolean,
  m_b boolean,
  hing boolean,
  fan boolean,
  battery boolean,
  hdd boolean,
  ssd boolean,
  ssd_type text,
  rams_json jsonb,
  comment text,
  frame_a boolean,
  frame_b boolean,
  frame_c boolean,
  frame_d boolean,
  frame_e boolean,
  ssd_sn text,
  ssd_brand text,
  ssd_model text,
  ssd_size text,
  constraint laptops_pkey PRIMARY KEY (id)
);
create table if not exists public.laptops_id_backup (
  old_id bigint,
  serial_number text,
  backed_up_at timestamp with time zone
);
create table if not exists public.logs (
  "timestamp" timestamp without time zone,
  "user" text,
  action text,
  details text,
  id bigint not null,
  constraint logs_pkey PRIMARY KEY (id)
);
create table if not exists public.mc_costs (
  usage_id bigint not null,
  price_id bigint,
  vendor_price numeric default 0 not null,
  internal_cost numeric default 0 not null,
  priced_at timestamp with time zone default now() not null,
  priced_by text,
  source text default 'auto'::text not null,
  constraint mc_costs_pkey PRIMARY KEY (usage_id)
);
create table if not exists public.mc_included (
  usage_id bigint not null,
  added_by text,
  added_at timestamp with time zone default now() not null,
  constraint mc_included_pkey PRIMARY KEY (usage_id)
);
create table if not exists public.mc_manual (
  id bigint default nextval('mc_manual_id_seq'::regclass) not null,
  date timestamp without time zone default now() not null,
  incident text,
  device_type text,
  serial text,
  component text,
  details text,
  part_condition text,
  technician text,
  qty integer default 1 not null,
  vendor_price numeric default 0 not null,
  internal_cost numeric default 0 not null,
  created_by text,
  created_at timestamp with time zone default now() not null,
  constraint mc_manual_pkey PRIMARY KEY (id)
);
create table if not exists public.mc_prices (
  id bigint default nextval('mc_prices_id_seq'::regclass) not null,
  type text not null,
  brand text default ''::text not null,
  model text default ''::text not null,
  vendor_price numeric default 0 not null,
  internal_cost numeric default 0 not null,
  notes text,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null,
  updated_by text,
  action text default ''::text not null,
  constraint mc_prices_pkey PRIMARY KEY (id)
);
create table if not exists public.part_repairs (
  id bigint not null,
  date timestamp without time zone default (now() AT TIME ZONE 'Africa/Cairo'::text) not null,
  store_part_id bigint not null,
  damaged_id bigint not null,
  quantity integer not null,
  part_sn text,
  old_sn text,
  type text,
  brand text,
  model text,
  account text,
  constraint part_repairs_pkey PRIMARY KEY (id)
);
create table if not exists public.presence_events (
  id bigint default nextval('presence_events_id_seq'::regclass) not null,
  ts timestamp with time zone default now() not null,
  username text not null,
  event text not null,
  page text,
  device text,
  session_key text,
  constraint presence_events_pkey PRIMARY KEY (id),
  constraint presence_events_event_check CHECK ((event = ANY (ARRAY['connect'::text, 'disconnect'::text, 'navigate'::text])))
);
create table if not exists public.printers (
  printer_id text,
  printer_model text,
  printer_name_ad text,
  department text,
  printer_ip text,
  site text,
  current_location text,
  status text,
  password text,
  is_modified boolean,
  id bigint not null,
  constraint printers_pkey PRIMARY KEY (id)
);
create table if not exists public.providers (
  provider_name text not null,
  provider_email text,
  constraint providers_pkey PRIMARY KEY (provider_name)
);
create table if not exists public.push_subscriptions (
  endpoint text not null,
  username text not null,
  p256dh text not null,
  auth text not null,
  user_agent text,
  created_at timestamp with time zone default now() not null,
  constraint push_subscriptions_pkey PRIMARY KEY (endpoint)
);
create table if not exists public.site_locations (
  site text not null,
  lat double precision not null,
  lng double precision not null,
  radius_m integer default 1500 not null,
  constraint site_locations_pkey PRIMARY KEY (site)
);
create table if not exists public.spareparts (
  type text,
  brand text,
  model text,
  quantity bigint,
  category text,
  site text,
  location text,
  reserved_for text,
  incident text,
  purchase_order text,
  date timestamp without time zone,
  comment text,
  id bigint not null,
  initial_quantity bigint default '0'::bigint,
  use_locked boolean default false not null,
  locked_by text,
  constraint spareparts_pkey PRIMARY KEY (id)
);
create table if not exists public.usage_daily_ext (
  day date not null,
  rest integer default 0 not null,
  realtime integer default 0 not null,
  constraint usage_daily_ext_pkey PRIMARY KEY (day)
);
create table if not exists public.usage_hourly (
  ts timestamp with time zone not null,
  rest integer default 0 not null,
  realtime integer default 0 not null,
  auth integer default 0 not null,
  storage integer default 0 not null,
  edge integer default 0 not null,
  updated_at timestamp with time zone default now() not null,
  constraint usage_hourly_pkey PRIMARY KEY (ts)
);
create table if not exists public.usage_readings (
  id bigint default nextval('usage_readings_id_seq'::regclass) not null,
  metric text not null,
  value numeric not null,
  recorded_on date default CURRENT_DATE not null,
  recorded_by text,
  created_at timestamp with time zone default now() not null,
  recorded_at timestamp with time zone default now(),
  constraint usage_readings_pkey PRIMARY KEY (id)
);
create table if not exists public.usage_snapshots (
  day date not null,
  db_bytes bigint not null,
  storage_bytes bigint default 0 not null,
  tables jsonb default '[]'::jsonb not null,
  created_at timestamp with time zone default now() not null,
  constraint usage_snapshots_pkey PRIMARY KEY (day)
);
create table if not exists public.usagehistory (
  date timestamp without time zone,
  part_id bigint,
  part_sn text,
  type text,
  brand text,
  model text,
  quantity bigint,
  source_brand text,
  source_model text,
  source_sn text,
  dest_brand text,
  dest_model text,
  dest_sn text,
  account text,
  asset text,
  change text,
  incident text,
  upgrade_plan boolean,
  id bigint not null,
  site text,
  reserved_for text,
  constraint usagehistory_pkey PRIMARY KEY (id)
);
create table if not exists public.users (
  comment text,
  username text,
  password_encoded text,
  permissions_json jsonb,
  ks_permissions_json jsonb,
  a_permissions_json text,
  favorites_json text,
  disabled boolean not null default false,
  id bigint not null,
  constraint users_pkey PRIMARY KEY (id)
);
create table if not exists public.warranty_meta (
  id integer default 1 not null,
  row_count integer,
  uploaded_at timestamp with time zone,
  uploaded_by text,
  file_name text,
  mode text,
  constraint warranty_meta_pkey PRIMARY KEY (id)
);
create table if not exists public.warranty_stage (
  batch_id uuid not null,
  created_at timestamp with time zone default now() not null,
  item text,
  asset_description text,
  serial_number text,
  dis date,
  end_of_warranty date,
  warranty_status text,
  remaining_days bigint,
  provider text,
  warranty_years bigint,
  po text,
  comments text,
  column3 text
);

alter table public.dl_main add constraint dl_main_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES dl_batches(id) ON DELETE CASCADE;
alter table public.dl_disks add constraint dl_disks_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES dl_batches(id) ON DELETE CASCADE;
alter table public.dl_keys add constraint dl_keys_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES dl_batches(id) ON DELETE CASCADE;
alter table public.dl_bitlocker add constraint dl_bitlocker_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES dl_batches(id) ON DELETE CASCADE;
alter table public.installed_computers add constraint installed_computers_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES installed_batches(id) ON DELETE CASCADE;

CREATE INDEX IF NOT EXISTS change_log_tbl_seq_idx ON public.change_log USING btree (tbl, seq);
CREATE INDEX IF NOT EXISTS deducthistory_store_part_idx ON public.deducthistory USING btree (store_part_id);
CREATE INDEX IF NOT EXISTS dl_bitlocker_name_idx ON public.dl_bitlocker USING btree (batch_id, name_lc);
CREATE INDEX IF NOT EXISTS dl_disks_batch_name_idx ON public.dl_disks USING btree (batch_id, name_lc);
CREATE INDEX IF NOT EXISTS dl_disks_name_idx ON public.dl_disks USING btree (batch_id, name_lc);
CREATE INDEX IF NOT EXISTS dl_keys_name_idx ON public.dl_keys USING btree (batch_id, name_lc);
CREATE INDEX IF NOT EXISTS dl_main_serial_idx ON public.dl_main USING btree (batch_id, serial_lc);
CREATE INDEX IF NOT EXISTS installed_app_items_computer_idx ON public.installed_app_items USING btree (computer_id);
CREATE INDEX IF NOT EXISTS installed_computers_batch_idx ON public.installed_computers USING btree (batch_id, name_lc);
CREATE UNIQUE INDEX IF NOT EXISTS mc_prices_key ON public.mc_prices USING btree (lower(type), lower(brand), lower(model), lower(action));
CREATE UNIQUE INDEX IF NOT EXISTS presence_events_once ON public.presence_events USING btree (session_key, event) WHERE (event = ANY (ARRAY['connect'::text, 'disconnect'::text]));
CREATE INDEX IF NOT EXISTS presence_events_ts_idx ON public.presence_events USING btree (ts DESC);
CREATE INDEX IF NOT EXISTS usage_readings_metric_idx ON public.usage_readings USING btree (metric, recorded_on);
CREATE INDEX IF NOT EXISTS warranty_stage_batch_idx ON public.warranty_stage USING btree (batch_id);

alter table public."KSlogs" enable row level security;
alter table public.accountlogs enable row level security;
alter table public.accounts enable row level security;
alter table public.app_config enable row level security;
alter table public.app_settings enable row level security;
alter table public.assets enable row level security;
alter table public.change_log enable row level security;
alter table public.cl_meta enable row level security;
alter table public.daily_work_entries enable row level security;
alter table public.data enable row level security;
alter table public.deducthistory enable row level security;
alter table public.delta_verify enable row level security;
alter table public.dl_batches enable row level security;
alter table public.dl_bitlocker enable row level security;
alter table public.dl_disks enable row level security;
alter table public.dl_keys enable row level security;
alter table public.dl_main enable row level security;
alter table public.downgrade enable row level security;
alter table public.email_template_settings enable row level security;
alter table public.folder_counts enable row level security;
alter table public.groups enable row level security;
alter table public.installed_app_defs enable row level security;
alter table public.installed_app_items enable row level security;
alter table public.installed_batches enable row level security;
alter table public.installed_computers enable row level security;
alter table public.laptops enable row level security;
alter table public.laptops_id_backup enable row level security;
alter table public.logs enable row level security;
alter table public.mc_costs enable row level security;
alter table public.mc_included enable row level security;
alter table public.mc_manual enable row level security;
alter table public.mc_prices enable row level security;
alter table public.part_repairs enable row level security;
alter table public.presence_events enable row level security;
alter table public.printers enable row level security;
alter table public.providers enable row level security;
alter table public.push_subscriptions enable row level security;
alter table public.site_locations enable row level security;
alter table public.spareparts enable row level security;
alter table public.usage_daily_ext enable row level security;
alter table public.usage_hourly enable row level security;
alter table public.usage_readings enable row level security;
alter table public.usage_snapshots enable row level security;
alter table public.usagehistory enable row level security;
alter table public.users enable row level security;
alter table public.warranty_meta enable row level security;
alter table public.warranty_stage enable row level security;

create policy "Enable read access for all users" on public.assets as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.data as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.logs as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.deducthistory as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.downgrade as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.groups as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.laptops as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.spareparts as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.usagehistory as PERMISSIVE for SELECT to public using (true);
create policy "Enable read access for all users" on public.app_config as PERMISSIVE for SELECT to public using (true);
create policy "Allow public read access" on public.printers as PERMISSIVE for SELECT to anon using (true);
create policy "providers read" on public.providers as PERMISSIVE for SELECT to public using (true);
create policy "site_locations read" on public.site_locations as PERMISSIVE for SELECT to public using (true);
create policy "part_repairs read" on public.part_repairs as PERMISSIVE for SELECT to public using (true);
create policy change_log_read on public.change_log as PERMISSIVE for SELECT to anon,authenticated using (true);
create policy cl_meta_read on public.cl_meta as PERMISSIVE for SELECT to anon,authenticated using (true);

CREATE OR REPLACE FUNCTION public._part_lock_guard(kind text, payload jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ids text[];
begin
  if kind = 'multi' then
    select coalesce(array_agg(e->>'partId'), '{}') into ids from jsonb_array_elements(coalesce(payload->'decrements','[]'::jsonb)) e;
  else
    ids := array[payload->>'partId'];
  end if;
  if exists (select 1 from public.spareparts where id::text = any(ids) and use_locked) then
    if public._user_has_perm(payload->>'username', payload->>'password', 'spareParts', 'canUseLocked') then
      return;
    end if;
    raise exception 'This card is locked. Ask an authorized user to unlock it.';
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public._user_has_perm(p_username text, p_password text, p_section text, p_key text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  u record;
  perms jsonb;
begin
  if p_username = '__autoreports__' then
    return p_section = 'deviceLookup' and p_key in ('canUpload','visible') and exists (select 1 from public.dl_auto_config c where c.token_hash is not null and c.token_hash = encode(sha256(convert_to(coalesce(p_password,''),'utf8')),'hex'));
  end if;
  select * into u from public.users where username = p_username and password_encoded = p_password and not coalesce(disabled,false) limit 1;
  if not found then return false; end if;
  perms := case when jsonb_typeof(u.permissions_json)='string' then (u.permissions_json #>> '{}')::jsonb else u.permissions_json end;
  return coalesce(perms->p_section->>p_key, 'false') = 'true';
end;
$function$
;

CREATE OR REPLACE FUNCTION public.add_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_mode text := payload->>'mode';
  v_qty int := (payload->>'quantity')::int;
  v_part_id bigint := nullif(payload->>'partId','')::bigint;
  v_date timestamp := coalesce(nullif(payload->>'date','')::date::timestamp, (now() at time zone 'Africa/Cairo')::date::timestamp);
  v_po text := coalesce(payload->>'purchaseOrder','');
  v_new_comment text := nullif(payload->>'comment','');
  v_old_qty int;
  v_old_initial int;
  v_old_comment text;
  v_new_qty int;
  v_final_comment text;
  v_new_id bigint;
begin
  if v_qty is null or v_qty <= 0 then
    raise exception 'Quantity must be at least 1.';
  end if;

  if v_mode = 'merge' then
    select quantity, initial_quantity, coalesce(comment,'') into v_old_qty, v_old_initial, v_old_comment from spareparts where id = v_part_id for update;
    if not found then
      raise exception 'Part not found during stock update.';
    end if;

    if v_new_comment is not null and position(v_new_comment in v_old_comment) = 0 then
      if v_old_comment <> '' then
        v_final_comment := v_old_comment || ' | ' || v_new_comment;
      else
        v_final_comment := v_new_comment;
      end if;
    else
      v_final_comment := v_old_comment;
    end if;

    update spareparts
      set quantity = coalesce(quantity,0) + v_qty,
          initial_quantity = coalesce(nullif(v_old_initial,0), v_old_qty, 0) + v_qty,
          comment = v_final_comment,
          purchase_order = v_po,
          date = v_date
      where id = v_part_id
      returning quantity into v_new_qty;

    return jsonb_build_object('status','success','newQuantity', v_new_qty, 'partId', v_part_id);

  elsif v_mode = 'new' then
    insert into spareparts (type, brand, model, quantity, initial_quantity, category, site, location, reserved_for, incident, purchase_order, date, comment)
    values (
      payload->>'type', payload->>'brand', payload->>'model', v_qty, v_qty,
      payload->>'category', payload->>'site', payload->>'location', coalesce(payload->>'reservedFor',''),
      coalesce(payload->>'incident',''), v_po, v_date, coalesce(payload->>'comment','')
    ) returning id into v_new_id;

    return jsonb_build_object('status','success','newCardId', v_new_id);

  else
    raise exception 'Unknown add mode: %', v_mode;
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.add_scrapped_part(p_type text, p_brand text, p_model text, p_site text, p_location text, p_incident text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_id bigint;
begin
  select id into v_id from spareparts
  where type = case when coalesce(p_type,'') = '' then 'N/A' else trim(p_type) end
    and brand = case when coalesce(p_brand,'') = '' then 'N/A' else trim(p_brand) end
    and model = case when coalesce(p_model,'') = '' then 'N/A' else trim(p_model) end
    and category = 'Used (From scrapped laptops)'
    and site = case when coalesce(p_site,'') = '' then 'N/A' else trim(p_site) end
    and location = case when coalesce(p_location,'') = '' then 'N/A' else trim(p_location) end
    and reserved_for = 'Store'
  order by id limit 1 for update;

  if v_id is not null then
    update spareparts set quantity = coalesce(quantity,0) + 1 where id = v_id;
  else
    insert into spareparts (type, brand, model, quantity, initial_quantity, category, site, location, reserved_for, incident, purchase_order, date, comment)
    values (p_type, p_brand, p_model, 1, 1, 'Used (From scrapped laptops)', p_site, p_location, 'Store', p_incident, '', (now() at time zone 'Africa/Cairo')::date::timestamp, '');
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.admin_list_users(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'manageUsers', 'visible') then
    raise exception 'Permission denied';
  end if;
  return coalesce((select jsonb_agg(jsonb_build_object('username', username, 'permissions', permissions_json, 'comment', coalesce(comment,''), 'disabled', disabled)) from public.users), '[]'::jsonb);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.bulk_add_printers(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_n int;
begin
  insert into printers (printer_id,printer_model,printer_name_ad,department,printer_ip,site,current_location,status,password,is_modified)
  select r.printer_id, r.printer_model, r.printer_name_ad, r.department, r.printer_ip, r.site, r.current_location, r.status, r.password, coalesce(r.is_modified,false)
  from jsonb_to_recordset(coalesce(payload->'rows','[]'::jsonb)) as r(printer_id text, printer_model text, printer_name_ad text, department text, printer_ip text, site text, current_location text, status text, password text, is_modified boolean);
  get diagnostics v_n = row_count;
  return jsonb_build_object('status','success','added',v_n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.bulk_add_warranty_records(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_n int;
begin
  insert into data (item,asset_description,serial_number,dis,end_of_warranty,warranty_status,remaining_days,provider,warranty_years,po,comments,column3)
  select nullif(trim(r.item),''), nullif(trim(r.asset_description),''), nullif(trim(r.serial_number),''),
         nullif(trim(r.dis),'')::date, nullif(trim(r.end_of_warranty),'')::date, nullif(trim(r.warranty_status),''),
         nullif(trim(r.remaining_days),'')::bigint, nullif(trim(r.provider),''), nullif(trim(r.warranty_years),'')::bigint,
         nullif(trim(r.po),''), nullif(trim(r.comments),''), nullif(trim(r.column3),'')
  from jsonb_to_recordset(coalesce(payload->'rows','[]'::jsonb)) as r(item text, asset_description text, serial_number text, dis text, end_of_warranty text, warranty_status text, remaining_days text, provider text, warranty_years text, po text, comments text, column3 text);
  get diagnostics v_n = row_count;
  return jsonb_build_object('status','success','added',v_n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.bulk_edit_laptops(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_ids bigint[];
  v_field text := payload->>'field';
  v_val text := payload->>'value';
  v_n int;
begin
  if v_field not in ('site','current_location','custody_status','email_status','move_incidents','comment') then
    raise exception 'Field not allowed: %', v_field;
  end if;
  select coalesce(array_agg(x::bigint),'{}') into v_ids from jsonb_array_elements_text(coalesce(payload->'ids','[]'::jsonb)) x;
  if coalesce(array_length(v_ids,1),0)=0 then raise exception 'No laptops selected.'; end if;
  execute format('update laptops set %I = $1 where id = any($2)', v_field) using v_val, v_ids;
  get diagnostics v_n = row_count;
  return jsonb_build_object('status','success','message','Updated '||v_n||' laptops','count',v_n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.change_user_password(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_username text := lower(trim(coalesce(payload->>'username','')));
  v_password text := nullif(payload->>'password','');
begin
  if v_password is null then
    raise exception 'Password is required.';
  end if;
  update users set password_encoded = v_password where username = v_username;
  if not found then
    raise exception 'User not found.';
  end if;
  return jsonb_build_object('status','success','result','Password Updated Successfully');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.cl_track()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if TG_OP='DELETE' then
    insert into change_log(tbl,row_id,op) values (TG_TABLE_NAME, OLD.id, 'D');
    return OLD;
  elsif TG_OP='UPDATE' then
    insert into change_log(tbl,row_id,op) values (TG_TABLE_NAME, NEW.id, 'U');
    return NEW;
  else
    insert into change_log(tbl,row_id,op) values (TG_TABLE_NAME, NEW.id, 'I');
    return NEW;
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.clear_logs(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from logs where id is not null;
  insert into logs ("timestamp","user",action,details)
  values ((now() at time zone 'Africa/Cairo'), coalesce(nullif(payload->>'user',''),'System'), 'Clear Logs', 'All activity logs were permanently deleted.');
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.clear_presence_events(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','liveUsers','canTerminate') then raise exception 'Not authorized'; end if;
  delete from public.presence_events where true;
  get diagnostics n = row_count;
  return jsonb_build_object('ok',true,'deleted',n);
end $function$
;

CREATE OR REPLACE FUNCTION public.db_usage_get(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') then raise exception 'Permission denied'; end if;
  perform public.usage_take_snapshot();
  return jsonb_build_object(
    'now', now(),
    'snapshots', coalesce((select jsonb_agg(jsonb_build_object('day',day,'db',db_bytes,'storage',storage_bytes) order by day) from (select * from usage_snapshots order by day desc limit 400) s),'[]'::jsonb),
    'tables', coalesce((select tables from usage_snapshots where day=current_date),'[]'::jsonb),
    'readings', coalesce((select jsonb_agg(jsonb_build_object('id',id,'metric',metric,'value',value,'day',recorded_on,'at',recorded_at,'by',recorded_by) order by recorded_at, id) from (select * from usage_readings order by recorded_at desc, id desc limit 600) r),'[]'::jsonb),
    'hourly', coalesce((select jsonb_agg(jsonb_build_object('ts',ts,'rest',rest,'rt',realtime,'auth',auth,'st',storage,'edge',edge) order by ts) from usage_hourly where ts > now() - interval '40 days'),'[]'::jsonb),
    'ext', coalesce((select jsonb_agg(jsonb_build_object('day',day,'rest',rest,'rt',realtime) order by day) from usage_daily_ext where day > current_date - 40),'[]'::jsonb)
  );
end $function$
;

CREATE OR REPLACE FUNCTION public.decrement_part_quantity(p_id bigint, p_qty integer)
 RETURNS SETOF spareparts
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
update spareparts
set quantity = quantity - p_qty
where id = p_id
returning *;
$function$
;

CREATE OR REPLACE FUNCTION public.deduct_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin perform public._part_lock_guard('single', payload); return public.deduct_part_transaction_core(payload); end $function$
;

CREATE OR REPLACE FUNCTION public.deduct_part_transaction_core(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_mode text := payload->>'mode';
  v_part_id bigint := (payload->>'partId')::bigint;
  v_qty int := (payload->>'quantity')::int;
  v_new_qty int;
  v_new_card_id bigint;
  v_old_comment text;
  v_new_comment text;
  v_store_id bigint;
  v_m text[];
begin
  if v_mode = 'standard' then
    update spareparts set quantity = quantity - v_qty where id = v_part_id returning quantity, comment into v_new_qty, v_old_comment;
    if v_new_qty is null then raise exception 'Part not found during stock update.'; end if;
    if v_new_qty < 0 then raise exception 'Not enough quantity in stock. Available: %', v_new_qty + v_qty; end if;

    v_m := regexp_match(coalesce(v_old_comment,''), 'Transferred from SV Store \(Ref:\s*(\d+)\)');
    if v_m is not null then
      v_store_id := v_m[1]::bigint;
      if not exists (select 1 from spareparts where id = v_store_id) then
        raise exception 'The original Smart Village Store card (ID: %) no longer exists, so this part cannot be returned to it.', v_store_id;
      end if;
    end if;

    insert into deducthistory (date, part_id, type, brand, model, quantity, reason, account, store_part_id, part_sn)
    values ((now() at time zone 'Africa/Cairo'), v_part_id, payload->>'type', payload->>'brand', payload->>'model', v_qty, coalesce(payload->>'reason',''), coalesce(payload->>'account',''), v_store_id, nullif(payload->>'partSn',''));

    return jsonb_build_object('status','success','newQuantity', v_new_qty, 'storePartId', v_store_id);

  elsif v_mode = 'storeTransfer' then
    update spareparts set quantity = quantity - v_qty where id = v_part_id returning quantity, comment into v_new_qty, v_old_comment;
    if v_new_qty is null then raise exception 'Part not found during stock update.'; end if;
    if v_new_qty < 0 then raise exception 'Not enough quantity in stock. Available: %', v_new_qty + v_qty; end if;

    insert into spareparts (type, brand, model, quantity, initial_quantity, category, site, location, reserved_for, incident, purchase_order, date, comment)
    values (
      payload->>'type', payload->>'brand', payload->>'model', v_qty, v_qty,
      payload->>'category', payload->>'site', payload->>'location', coalesce(payload->>'reservedFor',''),
      coalesce(payload->>'incident',''), coalesce(payload->>'purchaseOrder',''), coalesce((payload->>'date')::date, current_date),
      'Transferred from SV Store (Ref: ' || v_part_id || ')'
    ) returning id into v_new_card_id;

    if v_old_comment like '%Transferred to Room%' then
      v_new_comment := v_old_comment || ' | (Ref: ' || v_new_card_id || ')';
    elsif v_old_comment is not null and v_old_comment <> '' then
      v_new_comment := v_old_comment || ' | Transferred to Room (Ref: ' || v_new_card_id || ')';
    else
      v_new_comment := 'Transferred to Room (Ref: ' || v_new_card_id || ')';
    end if;

    update spareparts set comment = v_new_comment where id = v_part_id;

    insert into deducthistory (date, part_id, type, brand, model, quantity, reason, account)
    values ((now() at time zone 'Africa/Cairo'), v_part_id, payload->>'type', payload->>'brand', payload->>'model', v_qty,
      'Transferred to Site: ' || (payload->>'site') || ', Room: ' || (payload->>'location') || ' (New Ref: ' || v_new_card_id || ')',
      coalesce(payload->>'account',''));

    return jsonb_build_object('status','success','newQuantity', v_new_qty, 'newCardId', v_new_card_id, 'newSourceComment', v_new_comment);

  else
    raise exception 'Unknown deduct mode: %', v_mode;
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_group(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from groups where group_name = payload->>'groupName';
  return jsonb_build_object('status','success','result','Deleted');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_laptops(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_ids bigint[];
  v_n int;
begin
  select coalesce(array_agg(x::bigint),'{}') into v_ids from jsonb_array_elements_text(coalesce(payload->'ids','[]'::jsonb)) x;
  if coalesce(array_length(v_ids,1),0)=0 then raise exception 'No laptops selected.'; end if;
  delete from laptops where id = any(v_ids);
  get diagnostics v_n = row_count;
  return jsonb_build_object('status','success','message','Deleted '||v_n||' laptops','count',v_n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_printer(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from printers where id = (payload->>'id')::bigint;
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_provider(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare nm text := trim(coalesce(payload->>'name',''));
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'warrantyCheck', 'canDeleteVendor') then raise exception 'Permission denied.'; end if;
  delete from public.providers where lower(trim(provider_name)) = lower(nm);
  if not found then raise exception 'Vendor not found.'; end if;
  return jsonb_build_object('ok', true);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_spare_part(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from spareparts where id = (payload->>'id')::bigint;
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_user(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_username text := lower(trim(coalesce(payload->>'username','')));
begin
  if v_username = 'maadminhe' then
    raise exception 'Security: Cannot delete main admin account!';
  end if;
  delete from users where username = v_username;
  return jsonb_build_object('status','success','result','Deleted');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delete_warranty_record(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from data where id = (payload->>'id')::bigint;
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.delta_head()
 RETURNS bigint
 LANGUAGE sql
 SET search_path TO 'public'
AS $function$ select coalesce(max(seq),0) from change_log $function$
;

CREATE OR REPLACE FUNCTION public.delta_prune()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_max bigint;
begin
  select max(seq) into v_max from change_log where at < now() - interval '30 days';
  if v_max is not null then
    delete from change_log where seq <= v_max;
    update cl_meta set pruned_upto = greatest(pruned_upto, v_max) where id=1;
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.delta_pull(p_tbl text, p_since bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare v_head bigint; v_pruned bigint; v_ids bigint[]; v_rows jsonb; v_del jsonb;
begin
  if p_tbl not in ('laptops','spareparts','groups','logs','usagehistory','deducthistory','downgrade','part_repairs','printers') then raise exception 'Unknown table'; end if;
  select coalesce(max(seq),0) into v_head from change_log;
  select pruned_upto into v_pruned from cl_meta where id=1;
  if p_since is null or p_since < coalesce(v_pruned,0) or p_since > v_head then
    return jsonb_build_object('head',v_head,'full',true);
  end if;
  select array_agg(distinct row_id) into v_ids from change_log where tbl=p_tbl and seq > greatest(p_since-50,0) and seq <= v_head;
  if v_ids is null then return jsonb_build_object('head',v_head,'full',false,'rows','[]'::jsonb,'deleted','[]'::jsonb); end if;
  if array_length(v_ids,1) > 3000 then return jsonb_build_object('head',v_head,'full',true); end if;
  execute format('select coalesce(jsonb_agg(to_jsonb(t)),''[]''::jsonb) from public.%I t where t.id = any($1)', p_tbl) using v_ids into v_rows;
  select coalesce(jsonb_agg(i),'[]'::jsonb) into v_del from unnest(v_ids) i where not exists (select 1 from jsonb_array_elements(v_rows) e where (e->>'id')::bigint = i);
  return jsonb_build_object('head',v_head,'full',false,'rows',v_rows,'deleted',v_del);
end $function$
;

CREATE OR REPLACE FUNCTION public.delta_verify_list(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') then raise exception 'Permission denied'; end if;
  return jsonb_build_object(
    'runs',(select count(*) from delta_verify),
    'bad',(select count(*) from delta_verify where missing>0 or extra>0 or differ>0),
    'last',coalesce((select jsonb_agg(to_jsonb(v) order by id desc) from (select * from delta_verify order by id desc limit 12) v),'[]'::jsonb),
    'log',(select count(*) from change_log)
  );
end $function$
;

CREATE OR REPLACE FUNCTION public.delta_verify_report(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') then raise exception 'Permission denied'; end if;
  insert into delta_verify(username,tbl,full_rows,delta_rows,missing,extra,differ) values (payload->>'username',payload->>'tbl',(payload->>'full')::int,(payload->>'delta')::int,(payload->>'missing')::int,(payload->>'extra')::int,(payload->>'differ')::int);
  delete from delta_verify where id < (select max(id)-500 from delta_verify);
  return jsonb_build_object('ok',true);
end $function$
;

CREATE OR REPLACE FUNCTION public.dl_apply_health(p_batch uuid, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_tot int; v_m int; v_nc int;
begin
  drop table if exists _hn; drop table if exists _ho; drop table if exists _hm;
  create temp table _hn on commit drop as
    select ord::int as nid, lower(trim(e->>0)) as nm,
           regexp_replace(upper(coalesce(e->>1,'')),'[^0-9A-Z]','','g') as mn,
           regexp_replace(upper(coalesce(e->>2,'')),'[^0-9A-Z]','','g') as sn,
           nullif(trim(e->>2),'') as raw_serial,
           nullif(e->>3,'')::int as pct, nullif(e->>4,'')::int as tmp, nullif(trim(e->>5),'') as ltr, nullif(trim(e->>6),'') as st
    from jsonb_array_elements(p_rows) with ordinality as t(e, ord);
  create temp table _ho on commit drop as
    select d.id as oid, d.name_lc as nm,
           regexp_replace(upper(coalesce(d.model,'')),'[^0-9A-Z]','','g') as mn,
           regexp_replace(upper(coalesce(d.serial,'')),'[^0-9A-Z]','','g') as sn
    from dl_disks d where d.batch_id = p_batch and d.name_lc in (select nm from _hn);
  create temp table _hm(nid int, oid bigint) on commit drop;
  insert into _hm
    select distinct on (n.nid) n.nid, o.oid from _hn n join _ho o on o.nm = n.nm and n.sn <> ''
      and (o.sn = n.sn or (length(n.sn) >= 8 and o.sn like n.sn || '%'))
    order by n.nid, (o.sn = n.sn) desc, o.oid;
  delete from _hm a using _hm b where a.oid = b.oid and a.nid > b.nid;
  with rn as (select * from _hn where nid not in (select nid from _hm)),
       ro as (select * from _ho where oid not in (select oid from _hm)),
       cn as (select nm, mn, count(*) c from rn group by 1,2),
       co as (select nm, mn, count(*) c from ro group by 1,2)
  insert into _hm select rn.nid, ro.oid from rn join ro on ro.nm = rn.nm and ro.mn = rn.mn and rn.mn <> ''
    join cn on cn.nm = rn.nm and cn.mn = rn.mn and cn.c = 1 join co on co.nm = ro.nm and co.mn = ro.mn and co.c = 1;
  with rn as (select * from _hn where nid not in (select nid from _hm)),
       ro as (select * from _ho where oid not in (select oid from _hm)),
       cn as (select nm, count(*) c from rn group by 1),
       co as (select nm, count(*) c from ro group by 1)
  insert into _hm select rn.nid, ro.oid from rn join ro on ro.nm = rn.nm
    join cn on cn.nm = rn.nm and cn.c = 1 join co on co.nm = rn.nm and co.c = 1;
  update dl_disks d set health_pct = n.pct, temp_c = n.tmp, letters = n.ltr, serial_cdi = n.raw_serial, health_status = n.st
    from _hm m join _hn n on n.nid = m.nid where d.id = m.oid;
  select count(*) into v_tot from _hn;
  select count(*) into v_m from _hm;
  select count(*) into v_nc from _hn where nm not in (select nm from _ho);
  return jsonb_build_object('total', v_tot, 'matched', v_m, 'no_computer', v_nc, 'unmatched', v_tot - v_m - v_nc);
end $function$
;

CREATE OR REPLACE FUNCTION public.dl_begin(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_ds text := payload->>'dataset'; v_id uuid;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  if v_ds not in ('main','keys','disks','bitlocker') then raise exception 'Invalid dataset'; end if;
  insert into dl_batches(dataset, uploaded_by, file_name) values (v_ds, payload->>'username', payload->>'fileName') returning id into v_id;
  return jsonb_build_object('batchId', v_id);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.dl_by_serials(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then return '[]'::jsonb; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('serial', dm.serial, 'name', dm.name, 'memory', dm.memory, 'scan', dm.scan_date))
    from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active
    where dm.serial_lc = any(select lower(trim(x)) from jsonb_array_elements_text(coalesce(payload->'serials','[]'::jsonb)) x)), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.dl_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid := (payload->>'batchId')::uuid; v_ds text; v_n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select dataset into v_ds from dl_batches where id = v_batch and active = false and uploaded_by = payload->>'username';
  if v_ds is null then raise exception 'Invalid batch'; end if;
  if v_ds = 'main' then
    insert into dl_main(batch_id, name, name_lc, serial, serial_lc, ou, usr, os_name, os_release, mac, ip, scan_date, memory, display_name, tpm_state, tpm_version)
    select v_batch, e->>0, lower(e->>0), nullif(e->>1,''), lower(nullif(e->>1,'')), nullif(e->>2,''), nullif(e->>3,''), nullif(e->>4,''), nullif(e->>5,''), nullif(e->>6,''), nullif(e->>7,''), nullif(e->>8,'')::timestamp, nullif(e->>9,''), nullif(e->>10,''), nullif(e->>11,''), nullif(e->>12,'')
    from jsonb_array_elements(payload->'rows') e
    on conflict (batch_id, name_lc) do nothing;
  elsif v_ds = 'keys' then
    insert into dl_keys(batch_id, name_lc, arch, win_key, serial)
    select v_batch, lower(e->>0), nullif(e->>1,''), nullif(e->>2,''), nullif(e->>3,'')
    from jsonb_array_elements(payload->'rows') e;
  elsif v_ds = 'bitlocker' then
    insert into dl_bitlocker(batch_id, name_lc, key_id, recovery_pw, usr, serial)
    select v_batch, lower(e->>0), nullif(e->>1,''), nullif(e->>2,''), nullif(e->>3,''), nullif(e->>4,'')
    from jsonb_array_elements(payload->'rows') e;
  else
    insert into dl_disks(batch_id, name_lc, dtype, model, serial, size_gb, smart)
    select v_batch, lower(e->>0), nullif(e->>1,''), nullif(e->>2,''), nullif(e->>3,''), nullif(e->>4,'')::numeric, nullif(e->>5,'')
    from jsonb_array_elements(payload->'rows') e;
  end if;
  get diagnostics v_n = row_count;
  return jsonb_build_object('rows', v_n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.dl_cleanup(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_left int := 0; v_x int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  delete from dl_main where id in (select m.id from dl_main m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes') limit 3000);
  delete from dl_keys where id in (select m.id from dl_keys m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes') limit 3000);
  delete from dl_disks where id in (select m.id from dl_disks m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes') limit 3000);
  delete from dl_bitlocker where id in (select m.id from dl_bitlocker m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes') limit 3000);
  select count(*) into v_x from dl_main m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes'); v_left := v_left + v_x;
  select count(*) into v_x from dl_keys m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes'); v_left := v_left + v_x;
  select count(*) into v_x from dl_disks m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes'); v_left := v_left + v_x;
  select count(*) into v_x from dl_bitlocker m join dl_batches b on b.id = m.batch_id where b.active = false and (b.row_count > 0 or b.created_at < now() - interval '30 minutes'); v_left := v_left + v_x;
  if v_left = 0 then
    delete from dl_batches where active = false and (row_count > 0 or created_at < now() - interval '30 minutes');
  end if;
  return jsonb_build_object('remaining', v_left);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.dl_device(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare m dl_main%rowtype; k record; ic record; nl text; v_disks jsonb; v_apps jsonb; v_bl jsonb := null;
        v_bu text; v_bs text; v_inmain boolean := false; v_hask boolean := false; v_hasic boolean := false;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  nl := lower(trim(coalesce(payload->>'name','')));
  if nl = '' then return jsonb_build_object('found', false); end if;
  select dm.* into m from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active where dm.name_lc = nl limit 1;
  v_inmain := found;
  select dk.arch, dk.win_key, dk.serial into k from dl_keys dk join dl_batches b on b.id = dk.batch_id and b.active where dk.name_lc = nl limit 1;
  v_hask := found;
  select bl0.usr, bl0.serial into v_bu, v_bs from dl_bitlocker bl0 join dl_batches b0 on b0.id = bl0.batch_id and b0.active where bl0.name_lc = nl limit 1;
  select coalesce(jsonb_agg(jsonb_build_object('type', dd.dtype, 'model', dd.model, 'serial', coalesce(dd.serial_cdi, dd.serial), 'size', dd.size_gb, 'smart', dd.smart, 'pct', dd.health_pct, 'temp', dd.temp_c, 'letters', dd.letters, 'status', dd.health_status) order by dd.id), '[]'::jsonb)
    into v_disks from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active where dd.name_lc = nl;
  if public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewBitlocker') then
    select coalesce(jsonb_agg(jsonb_build_object('id', bl.key_id, 'pw', bl.recovery_pw) order by bl.id), '[]'::jsonb)
      into v_bl from dl_bitlocker bl join dl_batches b on b.id = bl.batch_id and b.active where bl.name_lc = nl;
  end if;
  select ic2.id, ic2.name, ic2.scan_date into ic from installed_computers ic2 join installed_batches ib on ib.id = ic2.batch_id and ib.active where ic2.name_lc = nl limit 1;
  v_hasic := found;
  if v_hasic then
    select coalesce(jsonb_agg(jsonb_build_object('n', d.name, 'v', d.version) order by lower(d.name)), '[]'::jsonb) into v_apps from installed_app_items i join installed_app_defs d on d.id = i.app_id where i.computer_id = ic.id;
  end if;
  if not v_inmain and not v_hask and not v_hasic and jsonb_array_length(v_disks) = 0
     and (v_bl is null or jsonb_array_length(v_bl) = 0) and v_bu is null and v_bs is null then
    return jsonb_build_object('found', false);
  end if;
  return jsonb_build_object('found', true, 'in_main', v_inmain,
    'main', jsonb_build_object('name', coalesce(m.name, case when v_hasic then ic.name end, upper(nl)), 'serial', coalesce(m.serial, v_bs, case when v_hask then k.serial end), 'ou', m.ou, 'user', coalesce(m.usr, v_bu), 'os', m.os_name, 'release', m.os_release, 'mac', m.mac, 'ip', m.ip, 'scan', m.scan_date, 'memory', m.memory, 'display_name', m.display_name, 'tpm_state', m.tpm_state, 'tpm_version', m.tpm_version),
    'key', case when v_hask then jsonb_build_object('arch', k.arch, 'key', k.win_key) else null end,
    'disks', v_disks,
    'bitlocker', v_bl,
    'apps', case when v_apps is null then null else jsonb_build_object('scan', ic.scan_date, 'list', v_apps) end);
end;
$function$
;

-- Device Lookup: serial is the identity (latest scan wins)
create or replace function public._dl_good_serial(s text) returns boolean
language sql immutable as $$
  select s is not null and length(trim(s)) >= 4
    and lower(trim(s)) !~ '^(invalid|none|n/a|na|null|unknown|default string|to be filled by o\.?e\.?m\.?|system serial number|not applicable|not specified|oem|o\.e\.m\.?|0+|x+|-+|\.+)$'
    and lower(trim(s)) !~ '^(.)\1+$'
$$;

create table if not exists public.dl_dedup_backup (
  id bigserial primary key,
  created_at timestamptz default now(),
  tbl text,
  row_data jsonb
);
alter table public.dl_dedup_backup enable row level security;

create or replace function public._dl_repoint(p_old text, p_new text, p_new_name text) returns void
language plpgsql security definer set search_path to 'public' as $$
begin
  if p_old is null or p_new is null or p_old = p_new then return; end if;
  update dl_keys k set name_lc = p_new from dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old
    and not exists (select 1 from dl_keys k2 where k2.batch_id = k.batch_id and k2.name_lc = p_new);
  delete from dl_keys k using dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old;
  update dl_bitlocker k set name_lc = p_new from dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old
    and not exists (select 1 from dl_bitlocker k2 where k2.batch_id = k.batch_id and k2.name_lc = p_new);
  delete from dl_bitlocker k using dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old;
  update dl_disks k set name_lc = p_new from dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old
    and not exists (select 1 from dl_disks k2 where k2.batch_id = k.batch_id and k2.name_lc = p_new);
  delete from dl_disks k using dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old;
  update installed_computers c set name_lc = p_new, name = coalesce(p_new_name, c.name) from installed_batches ib where ib.id = c.batch_id and ib.active and c.name_lc = p_old
    and not exists (select 1 from installed_computers c2 where c2.batch_id = c.batch_id and c2.name_lc = p_new);
  delete from installed_app_items i using installed_computers c, installed_batches ib where i.computer_id = c.id and ib.id = c.batch_id and ib.active and c.name_lc = p_old;
  delete from installed_computers c using installed_batches ib where ib.id = c.batch_id and ib.active and c.name_lc = p_old;
end $$;

create or replace function public._dl_dedupe_main(p_batch uuid) returns int
language plpgsql security definer set search_path to 'public' as $$
declare r record; n int := 0;
begin
  for r in
    select l.name_lc as old_lc, w.name_lc as new_lc, w.name as new_name
    from (select name_lc, serial_lc, row_number() over (partition by serial_lc order by scan_date desc nulls last, name_lc) rn
          from dl_main where batch_id = p_batch and _dl_good_serial(serial)) l
    join (select name_lc, name, serial_lc, row_number() over (partition by serial_lc order by scan_date desc nulls last, name_lc) rn
          from dl_main where batch_id = p_batch and _dl_good_serial(serial)) w on w.serial_lc = l.serial_lc and w.rn = 1
    where l.rn > 1
  loop
    perform _dl_repoint(r.old_lc, r.new_lc, r.new_name);
    delete from dl_main where batch_id = p_batch and name_lc = r.old_lc;
    n := n + 1;
  end loop;
  return n;
end $$;


CREATE OR REPLACE FUNCTION public.dl_finish(payload jsonb)
 RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare v_batch uuid := (payload->>'batchId')::uuid; v_ds text; v_c int; v_d int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select dataset into v_ds from dl_batches where id = v_batch and active = false and uploaded_by = payload->>'username';
  if v_ds is null then raise exception 'Invalid batch'; end if;
  if v_ds = 'main' then v_d := public._dl_dedupe_main(v_batch); select count(*) into v_c from dl_main where batch_id = v_batch;
  elsif v_ds = 'keys' then select count(*) into v_c from dl_keys where batch_id = v_batch;
  elsif v_ds = 'bitlocker' then select count(*) into v_c from dl_bitlocker where batch_id = v_batch;
  else select count(*) into v_c from dl_disks where batch_id = v_batch; end if;
  if v_c = 0 then raise exception 'Empty report'; end if;
  if v_ds = 'disks' then update dl_batches set active = false where dataset = 'health' and active; end if;
  update dl_batches set active = false where dataset = v_ds and active;
  update dl_batches set active = true, row_count = v_c, created_at = now() where id = v_batch;
  return jsonb_build_object('rows', v_c, 'merged', v_d);
end;
$function$
;
;

CREATE OR REPLACE FUNCTION public.dl_health_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then raise exception 'Permission denied'; end if;
  select id into v_batch from dl_batches where dataset = 'disks' and active limit 1;
  if v_batch is null then raise exception 'Upload the Hard Disk serial number report first.'; end if;
  if coalesce((payload->>'first')::boolean, false) and payload->>'mode' = 'upload' then
    update dl_disks set health_pct = null, temp_c = null, letters = null, serial_cdi = null, health_status = null where batch_id = v_batch;
  end if;
  return dl_apply_health(v_batch, payload->'rows');
end $function$
;

CREATE OR REPLACE FUNCTION public.dl_health_finish(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_c int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then raise exception 'Permission denied'; end if;
  select count(*) into v_c from dl_disks d join dl_batches b on b.id = d.batch_id and b.active where d.serial_cdi is not null;
  update dl_batches set active = false where dataset = 'health' and active;
  insert into dl_batches(dataset, uploaded_by, file_name, row_count, active)
    values ('health', payload->>'username', coalesce(payload->>'fileName','') || case when payload->>'mode' = 'update' then ' (update)' else '' end, v_c, true);
  return jsonb_build_object('rows', v_c);
end $function$
;

CREATE OR REPLACE FUNCTION public.dl_info(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare r jsonb; a record; v_d int; v_b int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  select coalesce(jsonb_object_agg(dataset, jsonb_build_object('rows', row_count, 'at', created_at, 'by', uploaded_by, 'file', file_name)), '{}'::jsonb) into r from dl_batches where active;
  select count(distinct dd.name_lc) into v_d from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active;
  select count(distinct bl.name_lc) into v_b from dl_bitlocker bl join dl_batches b on b.id = bl.batch_id and b.active;
  if r ? 'disks' then r := jsonb_set(r, '{disks,computers}', to_jsonb(v_d)); end if;
  if r ? 'health' then r := jsonb_set(r, '{health,matched}', to_jsonb((select count(*) from dl_disks h join dl_batches hb on hb.id = h.batch_id and hb.active where h.serial_cdi is not null))); end if;
  if r ? 'bitlocker' then r := jsonb_set(r, '{bitlocker,computers}', to_jsonb(v_b)); end if;
  select * into a from installed_batches where active limit 1;
  if found then
    r := r || jsonb_build_object('apps', jsonb_build_object('rows', a.computers, 'apps', a.apps, 'at', a.created_at, 'by', a.uploaded_by, 'file', a.file_name));
  end if;
  return r;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.dl_merge_chunk(payload jsonb)
 RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path TO 'public'
AS $function$
declare v_ds text := payload->>'dataset'; v_batch uuid; v_n int := 0; v_carry jsonb := '[]'::jsonb;
  r record; v_old text; v_old_scan timestamp; v_good boolean;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  if v_ds not in ('main','keys','disks','bitlocker') then raise exception 'Invalid report'; end if;
  select id into v_batch from dl_batches where dataset = v_ds and active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  if v_ds = 'main' then
    for r in
      select distinct on (case when public._dl_good_serial(nullif(e->>1,'')) then 's:' || lower(trim(e->>1)) else 'n:' || lower(e->>0) end)
        e->>0 as name, nullif(e->>1,'') as serial, nullif(e->>2,'') as ou, nullif(e->>3,'') as usr, nullif(e->>4,'') as os_name,
        nullif(e->>5,'') as os_release, nullif(e->>6,'') as mac, nullif(e->>7,'') as ip, nullif(e->>8,'')::timestamp as scan_date,
        nullif(e->>9,'') as memory, nullif(e->>10,'') as display_name, nullif(e->>11,'') as tpm_state, nullif(e->>12,'') as tpm_version
      from jsonb_array_elements(payload->'rows') e
      order by case when public._dl_good_serial(nullif(e->>1,'')) then 's:' || lower(trim(e->>1)) else 'n:' || lower(e->>0) end,
               nullif(e->>8,'')::timestamp desc nulls last
    loop
      v_good := public._dl_good_serial(r.serial);
      v_old := null;
      if v_good then
        select name_lc, scan_date into v_old, v_old_scan from dl_main where batch_id = v_batch and serial_lc = lower(r.serial)
          order by scan_date desc nulls last, name_lc limit 1;
      end if;
      if v_old is not null then
        if v_old_scan is not null and r.scan_date is not null and r.scan_date < v_old_scan then continue; end if;
        if v_old <> lower(r.name) then
          delete from dl_main where batch_id = v_batch and name_lc = lower(r.name) and name_lc <> v_old;
        end if;
        update dl_main set name = r.name, name_lc = lower(r.name), serial = r.serial, serial_lc = lower(r.serial), ou = r.ou, usr = r.usr,
          os_name = r.os_name, os_release = r.os_release, mac = r.mac, ip = r.ip, scan_date = r.scan_date, memory = r.memory, display_name = r.display_name, tpm_state = r.tpm_state, tpm_version = r.tpm_version
          where batch_id = v_batch and name_lc = v_old;
        delete from dl_main where batch_id = v_batch and serial_lc = lower(r.serial) and name_lc <> lower(r.name);
        perform public._dl_repoint(v_old, lower(r.name), r.name);
      else
        insert into dl_main(batch_id, name, name_lc, serial, serial_lc, ou, usr, os_name, os_release, mac, ip, scan_date, memory, display_name, tpm_state, tpm_version)
        values (v_batch, r.name, lower(r.name), r.serial, lower(r.serial), r.ou, r.usr, r.os_name, r.os_release, r.mac, r.ip, r.scan_date, r.memory, r.display_name, r.tpm_state, r.tpm_version)
        on conflict (batch_id, name_lc) do update set
          serial = excluded.serial, serial_lc = excluded.serial_lc, ou = excluded.ou, usr = excluded.usr,
          os_name = excluded.os_name, os_release = excluded.os_release, mac = excluded.mac, ip = excluded.ip,
          scan_date = excluded.scan_date, memory = excluded.memory, display_name = excluded.display_name, tpm_state = excluded.tpm_state, tpm_version = excluded.tpm_version
        where dl_main.scan_date is null or excluded.scan_date is null or excluded.scan_date >= dl_main.scan_date;
      end if;
      v_n := v_n + 1;
    end loop;
  elsif v_ds = 'keys' then
    delete from dl_keys where batch_id = v_batch and name_lc in (select lower(e->>0) from jsonb_array_elements(payload->'rows') e);
    insert into dl_keys(batch_id, name_lc, arch, win_key, serial)
    select v_batch, lower(e->>0), nullif(e->>1,''), nullif(e->>2,''), nullif(e->>3,'')
    from jsonb_array_elements(payload->'rows') e;
    get diagnostics v_n = row_count;
  elsif v_ds = 'bitlocker' then
    delete from dl_bitlocker where batch_id = v_batch and name_lc in (select lower(e->>0) from jsonb_array_elements(payload->'rows') e);
    insert into dl_bitlocker(batch_id, name_lc, key_id, recovery_pw, usr, serial)
    select v_batch, lower(e->>0), nullif(e->>1,''), nullif(e->>2,''), nullif(e->>3,''), nullif(e->>4,'')
    from jsonb_array_elements(payload->'rows') e;
    get diagnostics v_n = row_count;
  else
    select coalesce(jsonb_agg(jsonb_build_array(x.name_lc, x.model, x.serial_cdi, x.health_pct, x.temp_c, x.letters, x.health_status)), '[]'::jsonb) into v_carry from dl_disks x where x.batch_id = v_batch and x.serial_cdi is not null and x.name_lc in (select lower(e->>0) from jsonb_array_elements(payload->'rows') e);
    delete from dl_disks where batch_id = v_batch and name_lc in (select lower(e->>0) from jsonb_array_elements(payload->'rows') e);
    insert into dl_disks(batch_id, name_lc, dtype, model, serial, size_gb, smart)
    select v_batch, lower(e->>0), nullif(e->>1,''), nullif(e->>2,''), nullif(e->>3,''), nullif(e->>4,'')::numeric, nullif(e->>5,'')
    from jsonb_array_elements(payload->'rows') e;
    get diagnostics v_n = row_count;
  end if;
  if v_ds = 'disks' and jsonb_array_length(v_carry) > 0 then perform public.dl_apply_health(v_batch, v_carry); end if;
  return jsonb_build_object('rows', v_n);
end;
$function$
;
;

CREATE OR REPLACE FUNCTION public.dl_merge_finish(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_ds text := payload->>'dataset'; v_batch uuid; v_c int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  if v_ds not in ('main','keys','disks','bitlocker') then raise exception 'Invalid report'; end if;
  select id into v_batch from dl_batches where dataset = v_ds and active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  if v_ds = 'main' then select count(*) into v_c from dl_main where batch_id = v_batch;
  elsif v_ds = 'keys' then select count(*) into v_c from dl_keys where batch_id = v_batch;
  elsif v_ds = 'bitlocker' then select count(*) into v_c from dl_bitlocker where batch_id = v_batch;
  else select count(*) into v_c from dl_disks where batch_id = v_batch; end if;
  update dl_batches set row_count = v_c, created_at = now(), uploaded_by = payload->>'username',
    file_name = coalesce(payload->>'fileName', file_name) || ' (update)' where id = v_batch;
  return jsonb_build_object('rows', v_c);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.dl_missing_disks_report(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v jsonb;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  with w as (select distinct upper(trim(serial_number)) s from data where serial_number is not null and trim(serial_number)<>''),
  dk as (select x.name_lc, x.dtype, x.model, coalesce(x.serial_cdi, x.serial) as serial, x.size_gb, x.smart from dl_disks x join dl_batches b on b.id=x.batch_id and b.active where coalesce(trim(coalesce(x.serial_cdi, x.serial)),'')<>''),
  mm as (select distinct on (y.name_lc) y.name_lc, y.name, y.serial, y.usr from dl_main y join dl_batches b on b.id=y.batch_id and b.active order by y.name_lc, y.scan_date desc nulls last)
  select coalesce(jsonb_agg(jsonb_build_array(coalesce(mm.name,dk.name_lc), mm.usr, mm.serial, dk.dtype, dk.model, dk.serial, dk.size_gb, dk.smart) order by dk.name_lc, dk.serial),'[]'::jsonb) into v
  from dk left join mm on mm.name_lc=dk.name_lc
  where not exists (select 1 from w where w.s=upper(trim(dk.serial)));
  return v;
end $function$
;

CREATE OR REPLACE FUNCTION public.dl_search(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ql text := lower(trim(coalesce(payload->>'q',''))); q text;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  if ql = '' then return '[]'::jsonb; end if;
  q := replace(replace(replace(ql, '\', '\\'), '%', '\%'), '_', '\_');
  return coalesce((
    select jsonb_agg(jsonb_build_object('name', t.name, 'serial', t.serial, 'user', t.usr, 'scan', t.scan_date, 'via', t.via, 'in_main', t.in_main, 'note', t.note))
    from (
      select coalesce(m.name, ic.name, upper(g.name_lc)) as name, coalesce(m.serial, xb.serial, xk.serial) as serial, coalesce(m.usr, xb.usr) as usr, m.scan_date,
             case when g.pri = 3 then 'disk' else null end as via,
             (m.name is not null) as in_main,
             g.note
      from (
        select h.name_lc, min(h.pri) as pri, max(h.note) as note
        from (
          select dm.name_lc, 1 as pri, null::text as note from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active
            where dm.name_lc like '%' || q || '%' or dm.serial_lc like '%' || q || '%' or lower(dm.usr) like '%' || q || '%'
          union all
          select dk.name_lc, 2, null from dl_keys dk join dl_batches b on b.id = dk.batch_id and b.active where dk.name_lc like '%' || q || '%' or lower(coalesce(dk.serial,'')) like '%' || q || '%'
          union all
          select bl.name_lc, 2, null from dl_bitlocker bl join dl_batches b on b.id = bl.batch_id and b.active where bl.name_lc like '%' || q || '%' or lower(coalesce(bl.usr,'')) like '%' || q || '%' or lower(coalesce(bl.serial,'')) like '%' || q || '%'
          union all
          select dd.name_lc, 2, null from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active where dd.name_lc like '%' || q || '%'
          union all
          select c.name_lc, 2, null from installed_computers c join installed_batches ib on ib.id = c.batch_id and ib.active where c.name_lc like '%' || q || '%'
          union all
          select dd.name_lc, 3, 'Disk serial ' || coalesce(dd.serial_cdi, dd.serial) from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active where lower(dd.serial) like '%' || q || '%' or lower(coalesce(dd.serial_cdi,'')) like '%' || q || '%'
        ) h
        group by h.name_lc
      ) g
      left join lateral (select dm.* from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active where dm.name_lc = g.name_lc limit 1) m on true
      left join lateral (select c.name from installed_computers c join installed_batches ib on ib.id = c.batch_id and ib.active where c.name_lc = g.name_lc limit 1) ic on true
      left join lateral (select bl.usr, bl.serial from dl_bitlocker bl join dl_batches b on b.id = bl.batch_id and b.active where bl.name_lc = g.name_lc limit 1) xb on true
      left join lateral (select dk.serial from dl_keys dk join dl_batches b on b.id = dk.batch_id and b.active where dk.name_lc = g.name_lc limit 1) xk on true
      order by (g.name_lc = ql or lower(coalesce(m.serial, xb.serial, xk.serial,'')) = ql or lower(coalesce(m.usr, xb.usr,'')) = ql) desc,
               (g.name_lc like q || '%' or lower(coalesce(m.serial, xb.serial, xk.serial,'')) like q || '%' or lower(coalesce(m.usr, xb.usr,'')) like q || '%') desc,
               g.name_lc
      limit 25
    ) t
  ), '[]'::jsonb);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.downgrade_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_model text := payload->>'model';
  v_reason text := payload->>'reason';
  v_type text := coalesce(nullif(payload->>'type',''),'SSD');
  v_brand text := upper(coalesce(nullif(payload->>'brand',''),'CRUCIAL'));
  v_card_id bigint; v_new_qty int; v_merged boolean := false;
begin
  select id into v_card_id from spareparts
    where type = v_type and upper(brand) = v_brand and model = v_model and category = 'Used (Downgrade)' and comment = v_reason
    order by id limit 1 for update;
  if v_card_id is not null then
    update spareparts set quantity = coalesce(quantity,0) + 1 where id = v_card_id returning quantity into v_new_qty;
    v_merged := true;
  else
    insert into spareparts (type, brand, model, quantity, initial_quantity, category, site, location, reserved_for, incident, purchase_order, date, comment)
    values (v_type, v_brand, v_model, 1, 1, 'Used (Downgrade)', 'Store', 'Store', 'None', '', '', (now() at time zone 'Africa/Cairo')::date::timestamp, coalesce(v_reason,''))
    returning id, quantity into v_card_id, v_new_qty;
  end if;
  insert into downgrade (timestamp, type, brand, model, part_sn, part_model, device_brand, device_model, device_sn, qty, reason, "user")
  values ((now() at time zone 'Africa/Cairo'), v_type, v_brand, v_model,
    coalesce(payload->>'partSN',''), coalesce(payload->>'partModel',''),
    coalesce(payload->>'deviceBrand',''), coalesce(payload->>'deviceModel',''), coalesce(payload->>'deviceSN',''),
    '1', v_reason, coalesce(payload->>'user',''));
  return jsonb_build_object('status','success','cardId', v_card_id, 'merged', v_merged, 'newQuantity', v_new_qty);
end $function$
;

CREATE OR REPLACE FUNCTION public.edit_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_id bigint := (payload->>'partId')::bigint;
  v_date timestamp := coalesce(nullif(payload->>'date','')::date::timestamp, (now() at time zone 'Africa/Cairo')::date::timestamp);
  v_new_qty int;
begin
  update spareparts set
    type = payload->>'type',
    brand = payload->>'brand',
    model = payload->>'model',
    quantity = (payload->>'quantity')::int,
    initial_quantity = coalesce(nullif(initial_quantity,0), quantity),
    category = payload->>'category',
    site = payload->>'site',
    location = payload->>'location',
    reserved_for = coalesce(payload->>'reservedFor',''),
    incident = coalesce(payload->>'incident',''),
    purchase_order = coalesce(payload->>'purchaseOrder',''),
    date = v_date,
    comment = coalesce(payload->>'comment','')
  where id = v_id
  returning quantity into v_new_qty;

  if not found then
    raise exception 'Part not found.';
  end if;

  return jsonb_build_object('status','success','newQuantity', v_new_qty);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.find_group_model(p_type text, p_laptop_model text)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  g record;
begin
  if p_laptop_model is null or p_laptop_model = '' then
    return 'Unknown';
  end if;
  for g in select group_name, component_type, compatible_models from groups order by id
  loop
    if lower(trim(coalesce(g.component_type,''))) = lower(trim(p_type))
       and p_laptop_model = any (array(select trim(x) from unnest(string_to_array(coalesce(g.compatible_models,''), ',')) x)) then
      return g.group_name;
    end if;
  end loop;
  return p_laptop_model;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_app_settings()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  return jsonb_build_object(
    'idleMinutes', coalesce((select nullif(value,'')::int from app_settings where key = 'idleMinutes'), 15),
    'syncMode', coalesce((select value from app_settings where key = 'syncMode' and value in ('normal','verify','delta')), 'normal')
  );
end $function$
;

CREATE OR REPLACE FUNCTION public.get_daily_work(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_entries jsonb;
begin
  select entries into v_entries from daily_work_entries where username = (payload->>'username');
  return coalesce(v_entries, '[]'::jsonb);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_display_names(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  return coalesce((
    select jsonb_object_agg(username, coalesce(comment,''))
    from public.users
    where username in (select jsonb_array_elements_text(coalesce(payload->'accounts','[]'::jsonb)))
  ), '{}'::jsonb);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_email_template_settings()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  return coalesce((select jsonb_object_agg(template_key, jsonb_build_object('to', to_addr, 'cc', cc_addr)) from email_template_settings), '{}'::jsonb);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_my_profile(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_user text := lower(trim(coalesce(payload->>'username','')));
  v_hash text := payload->>'password';
  u record;
begin
  select username, permissions_json, comment into u from public.users
  where username = v_user and password_encoded is not null and password_encoded = v_hash and not coalesce(disabled,false) limit 1;
  if not found then return jsonb_build_object('valid', false); end if;
  return jsonb_build_object('valid', true, 'email', u.username, 'permissions', u.permissions_json, 'comment', coalesce(u.comment,''));
end;
$function$
;

CREATE OR REPLACE FUNCTION public.get_presence_events(payload jsonb)
 RETURNS TABLE(id bigint, ts timestamp with time zone, username text, event text, page text, device text, session_key text)
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','liveUsers','visible') then raise exception 'Not authorized'; end if;
  return query select e.id,e.ts,e.username,e.event,e.page,e.device,e.session_key from public.presence_events e
    where (nullif(payload->>'user','') is null or e.username=payload->>'user')
    order by e.ts desc, e.id desc limit least(coalesce((payload->>'limit')::int,200),1000);
end $function$
;

CREATE OR REPLACE FUNCTION public.increment_part_quantity(p_id bigint, p_qty integer)
 RETURNS SETOF spareparts
 LANGUAGE sql
 SECURITY DEFINER
AS $function$
update spareparts
set quantity = quantity + p_qty
where id = p_id
returning *;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_begin(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id uuid;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  insert into installed_batches(uploaded_by, file_name) values (payload->>'username', payload->>'fileName') returning id into v_id;
  return jsonb_build_object('batchId', v_id);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid := (payload->>'batchId')::uuid; v_n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  if not exists (select 1 from installed_batches where id = v_batch and active = false and uploaded_by = payload->>'username') then
    raise exception 'Invalid batch';
  end if;
  insert into installed_computers(batch_id, name, name_lc, scan_date, app_count)
  select v_batch, e->>'c', lower(e->>'c'), nullif(e->>'d','')::timestamp, jsonb_array_length(coalesce(e->'a','[]'::jsonb))
  from jsonb_array_elements(payload->'computers') e
  on conflict (batch_id, name_lc) do nothing;
  insert into installed_app_defs(name, version)
  select distinct a->>0, coalesce(a->>1,'')
  from jsonb_array_elements(payload->'computers') e
  cross join lateral jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a
  where a->>0 is not null
  on conflict do nothing;
  insert into installed_app_items(computer_id, app_id)
  select c.id, d.id
  from jsonb_array_elements(payload->'computers') e
  join installed_computers c on c.batch_id = v_batch and c.name_lc = lower(e->>'c')
  cross join lateral jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a
  join installed_app_defs d on d.name = a->>0 and d.version = coalesce(a->>1,'');
  get diagnostics v_n = row_count;
  return jsonb_build_object('apps', v_n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_cleanup(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_ids bigint[]; v_left int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select array_agg(c.id) into v_ids from (
    select c.id from installed_computers c join installed_batches b on b.id = c.batch_id
    where b.active = false and b.created_at < now() - interval '30 minutes' or (b.active = false and b.computers > 0)
    limit 800) c;
  if v_ids is not null then
    delete from installed_app_items where computer_id = any(v_ids);
    delete from installed_computers where id = any(v_ids);
  end if;
  select count(*) into v_left from installed_computers c join installed_batches b on b.id = c.batch_id
    where b.active = false and (b.computers > 0 or b.created_at < now() - interval '30 minutes');
  if v_left = 0 then
    delete from installed_batches where active = false and (computers > 0 or created_at < now() - interval '30 minutes');
    delete from installed_app_defs d where not exists (select 1 from installed_app_items i where i.app_id = d.id);
  end if;
  return jsonb_build_object('remaining', v_left);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_finish(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid := (payload->>'batchId')::uuid; v_c int; v_a int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  if not exists (select 1 from installed_batches where id = v_batch and active = false and uploaded_by = payload->>'username') then
    raise exception 'Invalid batch';
  end if;
  select count(*), coalesce(sum(app_count),0) into v_c, v_a from installed_computers where batch_id = v_batch;
  if v_c = 0 then raise exception 'Empty report'; end if;
  update installed_batches set active = false where active;
  update installed_batches set active = true, computers = v_c, apps = v_a, created_at = now() where id = v_batch;
  return jsonb_build_object('computers', v_c, 'apps', v_a);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_info(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare b record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'installedApps', 'visible') then
    raise exception 'Permission denied';
  end if;
  select * into b from installed_batches where active limit 1;
  if not found then return jsonb_build_object('has', false); end if;
  return jsonb_build_object('has', true, 'uploadedAt', b.created_at, 'uploadedBy', b.uploaded_by, 'fileName', b.file_name, 'computers', b.computers, 'apps', b.apps);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_merge_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid; e jsonb; v_id bigint; v_scan timestamp; v_new timestamp; v_added int := 0; v_updated int := 0; v_skipped int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select id into v_batch from installed_batches where active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  insert into installed_app_defs(name, version)
  select distinct a->>0, coalesce(a->>1,'')
  from jsonb_array_elements(payload->'computers') c
  cross join lateral jsonb_array_elements(coalesce(c->'a','[]'::jsonb)) a
  where a->>0 is not null
  on conflict do nothing;
  for e in select * from jsonb_array_elements(payload->'computers') loop
    v_new := nullif(e->>'d','')::timestamp;
    select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.name_lc = lower(e->>'c');
    if v_id is null then
      insert into installed_computers(batch_id, name, name_lc, scan_date, app_count)
      values (v_batch, e->>'c', lower(e->>'c'), v_new, jsonb_array_length(coalesce(e->'a','[]'::jsonb)))
      returning id into v_id;
      v_added := v_added + 1;
    elsif v_scan is null or v_new is null or v_new >= v_scan then
      delete from installed_app_items where computer_id = v_id;
      update installed_computers set name = e->>'c', scan_date = v_new, app_count = jsonb_array_length(coalesce(e->'a','[]'::jsonb)) where id = v_id;
      v_updated := v_updated + 1;
    else
      v_skipped := v_skipped + 1;
      continue;
    end if;
    insert into installed_app_items(computer_id, app_id)
    select v_id, d.id
    from jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a
    join installed_app_defs d on d.name = a->>0 and d.version = coalesce(a->>1,'');
  end loop;
  return jsonb_build_object('added', v_added, 'updated', v_updated, 'skipped', v_skipped);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_merge_finish(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid; v_c int; v_a bigint;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select id into v_batch from installed_batches where active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  select count(*), coalesce(sum(app_count),0) into v_c, v_a from installed_computers where batch_id = v_batch;
  update installed_batches set computers = v_c, apps = v_a, created_at = now(), uploaded_by = payload->>'username',
    file_name = coalesce(payload->>'fileName', file_name) || ' (update)' where id = v_batch;
  delete from installed_app_defs d where not exists (select 1 from installed_app_items i where i.app_id = d.id);
  return jsonb_build_object('computers', v_c, 'apps', v_a);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_apps_of(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare c record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'installedApps', 'visible') then
    raise exception 'Permission denied';
  end if;
  select ic.* into c from installed_computers ic join installed_batches b on b.id = ic.batch_id and b.active where ic.id = (payload->>'computerId')::bigint;
  if not found then return jsonb_build_object('found', false); end if;
  return jsonb_build_object('found', true, 'name', c.name, 'scanDate', c.scan_date,
    'apps', coalesce((select jsonb_agg(jsonb_build_object('n', d.name, 'v', d.version) order by lower(d.name)) from installed_app_items i join installed_app_defs d on d.id = i.app_id where i.computer_id = c.id), '[]'::jsonb));
end;
$function$
;

CREATE OR REPLACE FUNCTION public.installed_computers_search(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare q text := lower(trim(coalesce(payload->>'q','')));
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'installedApps', 'visible') then
    raise exception 'Permission denied';
  end if;
  if q = '' then return '[]'::jsonb; end if;
  q := replace(replace(replace(q, '\', '\\'), '%', '\%'), '_', '\_');
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'scanDate', t.scan_date, 'apps', t.app_count))
    from (
      select c.id, c.name, c.scan_date, c.app_count
      from installed_computers c join installed_batches b on b.id = c.batch_id and b.active
      where c.name_lc like '%' || q || '%'
      order by (c.name_lc = lower(trim(payload->>'q'))) desc, (c.name_lc like q || '%') desc, c.name_lc
      limit 15
    ) t
  ), '[]'::jsonb);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.log_activity(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into logs ("timestamp","user",action,details)
  values ((now() at time zone 'Africa/Cairo'), coalesce(nullif(payload->>'user',''),'Unknown'), payload->>'action', coalesce(payload->>'details',''));
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.log_presence_event(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ev text := payload->>'event'; tgt text;
begin
  if ev not in ('connect','disconnect','navigate') then raise exception 'bad event'; end if;
  if not exists(select 1 from public.users where username=payload->>'username' and password_encoded = payload->>'password' and not coalesce(disabled,false)) then raise exception 'Not authorized'; end if;
  tgt := coalesce(nullif(payload->>'target',''), payload->>'username');
  if tgt <> payload->>'username' and not public._user_has_perm(payload->>'username',payload->>'password','liveUsers','visible') then raise exception 'Not authorized'; end if;
  insert into public.presence_events(username,event,page,device,session_key)
  values(tgt,ev,left(payload->>'page',120),left(payload->>'device',30),left(payload->>'session_key',120))
  on conflict do nothing;
  if ev='connect' and random()<0.02 then delete from public.presence_events where ts < now()-interval '90 days'; end if;
  return jsonb_build_object('ok',true);
end $function$
;

CREATE OR REPLACE FUNCTION public.login_user(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_email text := lower(trim(coalesce(payload->>'email','')));
  v_hash text := payload->>'password';
  u record;
  v_valid boolean := false;
begin
  select username, password_encoded, permissions_json, comment, disabled into u from users where username = v_email limit 1;

  if found and u.password_encoded is not null and u.password_encoded = v_hash and not coalesce(u.disabled,false) then
    v_valid := true;
  end if;

  insert into logs (timestamp, "user", action, details)
  values ((now() at time zone 'Africa/Cairo'), coalesce(nullif(v_email,''), 'unknown'), 'Login Attempt', case when v_valid then 'Success' when found and coalesce(u.disabled,false) then 'Blocked (account disabled)' else 'Failed' end);

  if v_valid then
    return jsonb_build_object('valid', true, 'permissions', u.permissions_json, 'email', u.username, 'comment', coalesce(u.comment, ''));
  end if;

  return jsonb_build_object('valid', false);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.lookup_disk_by_serial(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s text := lower(trim(coalesce(payload->>'serial','')));
        s2 text; r record;
begin
  if not exists (select 1 from public.users where username = payload->>'username' and password_encoded = payload->>'password' and not coalesce(disabled,false)) then
    raise exception 'Permission denied';
  end if;
  if s = '' then return jsonb_build_object('found', false); end if;
  s2 := regexp_replace(s, '[\s._-]+$', '');
  select dd.dtype, dd.model, coalesce(dd.serial_cdi, dd.serial) as serial, dd.size_gb, dd.smart into r
  from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active
  where lower(trim(dd.serial)) in (s, s2) or lower(trim(coalesce(dd.serial_cdi,''))) in (s, s2) or regexp_replace(lower(trim(dd.serial)), '[\s._-]+$', '') = s2
  order by dd.id desc limit 1;
  if not found then return jsonb_build_object('found', false); end if;
  return jsonb_build_object('found', true, 'type', r.dtype, 'model', r.model, 'serial', r.serial, 'size_gb', r.size_gb, 'smart', r.smart);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_cost_edit(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_u bigint := (payload->>'usage_id')::bigint; v_v numeric := coalesce(nullif(payload->>'vendor','')::numeric, 0); v_i numeric := coalesce(nullif(payload->>'internal','')::numeric, 0);
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canEditPrices') then raise exception 'Permission denied'; end if;
  if v_v < 0 or v_i < 0 then raise exception 'Prices cannot be negative'; end if;
  if not exists (select 1 from usagehistory where id = v_u) then raise exception 'Usage record not found'; end if;
  insert into mc_costs(usage_id, price_id, vendor_price, internal_cost, priced_by, source) values (v_u, null, v_v, v_i, payload->>'username', 'manual')
    on conflict (usage_id) do update set vendor_price = excluded.vendor_price, internal_cost = excluded.internal_cost, priced_at = now(), priced_by = excluded.priced_by, source = 'manual';
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_include_set(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ids bigint[]; n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  select coalesce(array_agg(x::bigint), '{}') into ids from jsonb_array_elements_text(coalesce(payload->'ids','[]'::jsonb)) x;
  if coalesce((payload->>'on')::boolean, true) then
    insert into mc_included(usage_id, added_by) select h.id, payload->>'username' from usagehistory h where h.id = any(ids) on conflict do nothing;
  else
    delete from mc_included where usage_id = any(ids);
  end if;
  get diagnostics n = row_count;
  return jsonb_build_object('count', n);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_manual_delete(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  delete from mc_manual where id = (payload->>'id')::bigint;
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_manual_list(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('id', id, 'date', to_char(date,'YYYY-MM-DD"T"HH24:MI'), 'incident', incident, 'device_type', device_type, 'serial', serial, 'component', component, 'details', details, 'condition', part_condition, 'technician', technician, 'qty', qty, 'vendor', vendor_price, 'internal', internal_cost) order by date desc) from mc_manual), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_manual_save(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id bigint := nullif(payload->>'id','')::bigint; v_d timestamp := coalesce(nullif(payload->>'date','')::timestamp, now()::timestamp); v_c text := trim(coalesce(payload->>'component','')); v_q int := greatest(coalesce(nullif(payload->>'qty','')::int, 1), 1);
        v_v numeric := coalesce(nullif(payload->>'vendor','')::numeric, 0); v_i numeric := coalesce(nullif(payload->>'internal','')::numeric, 0);
declare v_ac text := trim(coalesce(payload->>'condition','')); v_old mc_manual%rowtype; v_f boolean := false;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canEditPrices') then
    if v_id is not null then
      select * into v_old from mc_manual where id = v_id;
      if found and lower(trim(coalesce(v_old.component,''))) = lower(v_c) and lower(trim(coalesce(v_old.part_condition,''))) = lower(v_ac) then v_v := v_old.vendor_price; v_i := v_old.internal_cost; v_f := true; end if;
    end if;
    if not v_f then
      select p.vendor_price, p.internal_cost into v_v, v_i from mc_prices p
        where lower(trim(p.type)) = lower(v_c) and v_ac <> '' and lower(trim(p.action)) = lower(v_ac)
        order by (p.brand = '' and p.model = '') desc, p.id limit 1;
      if not found then
        select p.vendor_price, p.internal_cost into v_v, v_i from mc_prices p
          where lower(trim(p.type)) = lower(v_c) and p.action = '' and p.brand = '' and p.model = '' limit 1;
        if not found then raise exception 'No price found for this item in the Price List. Ask someone with price permission to add it.'; end if;
      end if;
    end if;
  end if;
  if v_c = '' then raise exception 'Component / issue is required'; end if;
  if v_v < 0 or v_i < 0 then raise exception 'Prices cannot be negative'; end if;
  if v_id is null then
    insert into mc_manual(date, incident, device_type, serial, component, details, part_condition, technician, qty, vendor_price, internal_cost, created_by)
      values (v_d, nullif(trim(coalesce(payload->>'incident','')),''), nullif(trim(coalesce(payload->>'device_type','')),''), nullif(trim(coalesce(payload->>'serial','')),''), v_c, nullif(trim(coalesce(payload->>'details','')),''),
              nullif(trim(coalesce(payload->>'condition','')),''), nullif(trim(coalesce(payload->>'technician','')),''), v_q, v_v, v_i, payload->>'username') returning id into v_id;
  else
    update mc_manual set date = v_d, incident = nullif(trim(coalesce(payload->>'incident','')),''), device_type = nullif(trim(coalesce(payload->>'device_type','')),''), serial = nullif(trim(coalesce(payload->>'serial','')),''),
      component = v_c, details = nullif(trim(coalesce(payload->>'details','')),''), part_condition = nullif(trim(coalesce(payload->>'condition','')),''), technician = nullif(trim(coalesce(payload->>'technician','')),''),
      qty = v_q, vendor_price = v_v, internal_cost = v_i where id = v_id;
    if not found then raise exception 'Record not found'; end if;
  end if;
  return jsonb_build_object('id', v_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_match(p_type text, p_brand text, p_model text, p_dbrand text, p_dmodel text)
 RETURNS bigint
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select x.id from (
    select p.id, length(p.model) as ml,
      case
        when p.model <> '' and mc_norm(p.model) <> '' and (p.brand = '' or lower(trim(p.brand)) in (lower(trim(coalesce(p_brand,''))), lower(trim(coalesce(p_dbrand,'')))))
             and mc_norm(p_model) like '%' || mc_norm(p.model) || '%' then 1
        when p.model <> '' and mc_norm(p.model) <> '' and (p.brand = '' or lower(trim(p.brand)) in (lower(trim(coalesce(p_brand,''))), lower(trim(coalesce(p_dbrand,'')))))
             and mc_norm(p_dmodel) like '%' || mc_norm(p.model) || '%' then 2
        when p.model = '' and p.brand <> '' and lower(trim(p.brand)) in (lower(trim(coalesce(p_brand,''))), lower(trim(coalesce(p_dbrand,'')))) then 3
        when p.model = '' and p.brand = '' then 4
      end as lvl
    from public.mc_prices p where p.action = '' and lower(trim(p.type)) = lower(trim(coalesce(p_type,'')))
  ) x where x.lvl is not null order by x.lvl, x.ml desc, x.id limit 1
$function$
;

CREATE OR REPLACE FUNCTION public.mc_norm(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$ select regexp_replace(lower(coalesce(t,'')),'[^a-z0-9]','','g') $function$
;

CREATE OR REPLACE FUNCTION public.mc_price_delete(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canEditPrices') then raise exception 'Permission denied'; end if;
  delete from mc_prices where id = (payload->>'id')::bigint;
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_price_save(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_act text := trim(coalesce(payload->>'action','')); v_id bigint := nullif(payload->>'id','')::bigint; v_type text := trim(coalesce(payload->>'type','')); v_vendor numeric := coalesce(nullif(payload->>'vendor','')::numeric, 0); v_int numeric := coalesce(nullif(payload->>'internal','')::numeric, 0);
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canEditPrices') then raise exception 'Permission denied'; end if;
  if v_type = '' then raise exception 'Item type is required'; end if;
  if v_vendor < 0 or v_int < 0 then raise exception 'Prices cannot be negative'; end if;
  begin
    if v_id is null then
      insert into mc_prices(type, brand, model, vendor_price, internal_cost, notes, updated_by, action)
        values (v_type, trim(coalesce(payload->>'brand','')), trim(coalesce(payload->>'model','')), v_vendor, v_int, nullif(trim(coalesce(payload->>'notes','')),''), payload->>'username', v_act) returning id into v_id;
    else
      update mc_prices set type = v_type, brand = trim(coalesce(payload->>'brand','')), model = trim(coalesce(payload->>'model','')), vendor_price = v_vendor, internal_cost = v_int,
        notes = nullif(trim(coalesce(payload->>'notes','')),''), updated_at = now(), updated_by = payload->>'username', action = v_act where id = v_id;
      if not found then raise exception 'Item not found'; end if;
    end if;
  exception when unique_violation then raise exception 'This item (type, brand and model) already exists';
  end;
  return jsonb_build_object('id', v_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_price_unpriced(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare d1 timestamp := coalesce(nullif(payload->>'from','')::timestamp, '1900-01-01'); n int; rem int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  with ins as (
    insert into mc_costs(usage_id, price_id, vendor_price, internal_cost, priced_by, source)
    select h.id, p.id, p.vendor_price, p.internal_cost, payload->>'username', 'backfill'
    from usagehistory h cross join lateral (select * from mc_prices where id = mc_match(h.type, h.brand, h.model, h.dest_brand, h.dest_model)) p
    where h.date >= d1 and trim(coalesce(h.incident,'')) <> '' and not exists (select 1 from mc_costs c where c.usage_id = h.id)
    returning 1)
  select count(*) into n from ins;
  select count(*) into rem from usagehistory h where trim(coalesce(h.incident,'')) <> '' and not exists (select 1 from mc_costs c where c.usage_id = h.id);
  return jsonb_build_object('priced', n, 'remaining', rem);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_prices_list(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  return jsonb_build_object(
    'prices', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'type', type, 'brand', brand, 'model', model, 'vendor', vendor_price, 'internal', internal_cost, 'notes', notes, 'at', updated_at, 'by', updated_by, 'action', action) order by lower(type), lower(brand), lower(model)) from mc_prices), '[]'::jsonb),
    'types', coalesce((select jsonb_agg(z.t order by z.t) from (select trim(type) as t from usagehistory where trim(coalesce(type,'')) <> '' union select trim(type) from spareparts where trim(coalesce(type,'')) <> '' union select trim(type) from mc_prices where action = '') z), '[]'::jsonb));
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_report(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare d1 timestamp := coalesce(nullif(payload->>'from','')::timestamp, '1900-01-01'); d2 timestamp := coalesce(nullif(payload->>'to','')::timestamp + interval '1 day', '2999-01-01'); v jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  with a as (
    select 'usage'::text as src, h.id::text as rid, h.date, trim(coalesce(h.type,'')) as type, coalesce(nullif(trim(h.brand),''),'') as brand, coalesce(nullif(trim(h.model),''),'') as model,
           concat_ws(' ', nullif(trim(h.dest_brand),''), nullif(trim(h.dest_model),'')) as device, h.dest_sn as serial, h.incident, h.account as who, greatest(coalesce(h.quantity,1),1) as q,
           c.vendor_price as vp, c.internal_cost as ic, (c.usage_id is not null) as priced, exists(select 1 from mc_included i where i.usage_id = h.id) as inc
    from usagehistory h left join mc_costs c on c.usage_id = h.id where h.date >= d1 and h.date < d2 and trim(coalesce(h.incident,'')) <> '' and (coalesce(payload->>'src','') <> 'manual' or exists(select 1 from mc_included i where i.usage_id = h.id))
    union all
    select 'manual', m.id::text, m.date, trim(coalesce(m.component,'')), coalesce(m.part_condition,''), coalesce(m.details,''), coalesce(m.device_type,''), m.serial, m.incident, m.technician, m.qty, m.vendor_price, m.internal_cost, true, false
    from mc_manual m where m.date >= d1 and m.date < d2
  ), t as (
    select count(*) n, count(*) filter (where priced) np, count(*) filter (where not priced) nu, coalesce(sum(vp*q) filter (where priced),0) vend, coalesce(sum(ic*q) filter (where priced),0) intl from a
  )
  select jsonb_build_object(
    'totals', (select jsonb_build_object('records', n, 'priced', np, 'unpriced', nu, 'vendor', vend, 'internal', intl, 'savings', vend - intl) from t),
    'by_type', coalesce((select jsonb_agg(jsonb_build_object('k', k, 'n', n, 'qty', qty, 'vendor', vend, 'internal', intl) order by vend - intl desc) from (select min(type) k, count(*) n, sum(q) qty, coalesce(sum(vp*q) filter (where priced),0) vend, coalesce(sum(ic*q) filter (where priced),0) intl from a group by lower(type)) z), '[]'::jsonb),
    'by_month', coalesce((select jsonb_agg(jsonb_build_object('k', k, 'n', n, 'qty', qty, 'vendor', vend, 'internal', intl) order by k) from (select to_char(date,'YYYY-MM') k, count(*) n, sum(q) qty, coalesce(sum(vp*q) filter (where priced),0) vend, coalesce(sum(ic*q) filter (where priced),0) intl from a group by 1) z), '[]'::jsonb),
    'by_user', coalesce((select jsonb_agg(jsonb_build_object('k', k, 'n', n, 'qty', qty, 'vendor', vend, 'internal', intl) order by vend - intl desc) from (select coalesce(nullif(trim(who),''),'-') k, count(*) n, sum(q) qty, coalesce(sum(vp*q) filter (where priced),0) vend, coalesce(sum(ic*q) filter (where priced),0) intl from a group by 1) z), '[]'::jsonb),
    'rows', coalesce((select jsonb_agg(jsonb_build_array(y.src, y.rid, to_char(y.date,'YYYY-MM-DD HH24:MI'), y.type, y.brand, y.model, y.device, y.serial, y.incident, y.who, y.q, y.vp, y.ic, y.priced, y.inc) order by y.date desc) from (select * from a order by date desc limit 5000) y), '[]'::jsonb)
  ) into v;
  return v;
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_unpriced(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('type', z.type, 'brand', z.b, 'model', z.m, 'uses', z.n, 'qty', z.q) order by z.n desc) from (
    select trim(h.type) as type, coalesce(nullif(trim(h.brand),''), nullif(trim(h.dest_brand),''), '') as b, coalesce(nullif(trim(h.model),''), nullif(trim(h.dest_model),''), '') as m,
           count(*) as n, sum(greatest(coalesce(h.quantity,1),1)) as q
    from usagehistory h where trim(coalesce(h.incident,'')) <> '' and not exists (select 1 from mc_costs c where c.usage_id = h.id) and trim(coalesce(h.type,'')) <> ''
    group by 1,2,3 order by count(*) desc limit 300) z), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_usage_ad()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  delete from public.mc_costs where usage_id = old.id;
  return old;
end $function$
;

CREATE OR REPLACE FUNCTION public.mc_usage_ai()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare pid bigint; pr record;
begin
  begin
    pid := public.mc_match(new.type, new.brand, new.model, new.dest_brand, new.dest_model);
    if pid is not null then
      select * into pr from public.mc_prices where id = pid;
      insert into public.mc_costs(usage_id, price_id, vendor_price, internal_cost, priced_by, source)
        values (new.id, pid, pr.vendor_price, pr.internal_cost, 'auto', 'auto') on conflict (usage_id) do nothing;
    end if;
  exception when others then null;
  end;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION public.missing_disks_set_filter(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  if jsonb_typeof(payload->'filter') <> 'array' then raise exception 'Invalid filter'; end if;
  insert into app_config(key,value) values('missing_disks_filter', (payload->'filter')::text)
  on conflict (key) do update set value = excluded.value;
  return jsonb_build_object('ok',true);
end $function$
;

CREATE OR REPLACE FUNCTION public.missing_disks_summary(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare g jsonb; f text;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  with w as (select distinct upper(trim(serial_number)) s from data where serial_number is not null and trim(serial_number)<>''),
  dk as (select x.dtype, x.model, x.size_gb, coalesce(x.serial_cdi, x.serial) as serial from dl_disks x join dl_batches b on b.id=x.batch_id and b.active where coalesce(trim(coalesce(x.serial_cdi, x.serial)),'')<>'')
  select coalesce(jsonb_agg(jsonb_build_array(coalesce(t.dtype,''), coalesce(t.model,''), t.size_gb, t.c) order by t.dtype, t.c desc, t.model),'[]'::jsonb) into g
  from (select dk.dtype, dk.model, dk.size_gb, count(*) c from dk where not exists (select 1 from w where w.s=upper(trim(dk.serial))) group by dk.dtype, dk.model, dk.size_gb) t;
  select value into f from app_config where key='missing_disks_filter';
  return jsonb_build_object('groups', g, 'filter', case when f is null or f='' then null else f::jsonb end);
end $function$
;

CREATE OR REPLACE FUNCTION public.multi_use_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin perform public._part_lock_guard('multi', payload); return public.multi_use_part_transaction_core(payload); end $function$
;

CREATE OR REPLACE FUNCTION public.multi_use_part_transaction_core(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  d jsonb;
  v_new int;
  v_type text;
  v_qty int;
  v_results jsonb := '[]'::jsonb;
begin
  for d in select * from jsonb_array_elements(coalesce(payload->'decrements', '[]'::jsonb))
  loop
    v_qty := (d->>'quantity')::int;
    update spareparts set quantity = quantity - v_qty where id = (d->>'partId')::bigint returning quantity, type into v_new, v_type;
    if v_new is null then
      raise exception 'Part not found during stock update.';
    end if;
    if v_new < 0 then
      raise exception 'Not enough quantity in stock for %. Available: %', v_type, v_new + v_qty;
    end if;
    v_results := v_results || jsonb_build_array(jsonb_build_object('partId', (d->>'partId')::bigint, 'newQuantity', v_new));
  end loop;

  perform use_part_transaction(jsonb_build_object(
    'partId', 0,
    'decrement', false,
    'quantity', 0,
    'logPayloads', coalesce(payload->'logPayloads', '[]'::jsonb),
    'componentStatusUpdates', coalesce(payload->'componentStatusUpdates', '[]'::jsonb)
  ));

  return jsonb_build_object('status', 'success', 'newQuantities', v_results);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.notify_push_on_log()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'extensions'
AS $function$
begin
  begin
    perform net.http_post(
      url := 'https://auurmvfaqkxaxowxoqkl.supabase.co/functions/v1/send-push',
      headers := jsonb_build_object('Content-Type', 'application/json', 'x-push-secret', '<PUSH_SECRET_REDACTED>'),
      body := jsonb_build_object('user', new."user", 'action', new.action, 'details', left(coalesce(new.details, ''), 400))
    );
  exception when others then
    null;
  end;
  return new;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.notify_user_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform realtime.send(jsonb_build_object('username', coalesce(new.username, old.username)), 'changed', 'user-changes', false);
  return coalesce(new, old);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.push_app_update(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  u record;
  newv text;
begin
  select * into u from public.users where username = payload->>'username' and password_encoded = payload->>'password' and not coalesce(disabled,false) limit 1;
  if not found then raise exception 'Not authorized'; end if;
  if coalesce((case when jsonb_typeof(u.permissions_json)='string' then (u.permissions_json #>> '{}')::jsonb else u.permissions_json end)->'manageUsers'->>'visible','false') <> 'true' then raise exception 'Admins only'; end if;
  update public.app_config
     set value = (coalesce(nullif(regexp_replace(value, '[^0-9]', '', 'g'), ''), '0')::int + 1)::text
   where key = 'app_version'
   returning value into newv;
  return jsonb_build_object('ok', true, 'version', newv);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.register_extracted_disk(p_type text, p_brand text, p_size text, p_model text, p_sn text, p_site text, p_location text, p_incident text, p_device_brand text, p_device_model text, p_device_sn text, p_user text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform add_scrapped_part(p_type, upper(p_brand), p_size, p_site, p_location, p_incident);
  insert into downgrade(timestamp,type,brand,model,part_sn,part_model,device_brand,device_model,device_sn,qty,reason,"user")
  values ((now() at time zone 'Africa/Cairo'), p_type, upper(p_brand), p_size, p_sn,
          coalesce(nullif(p_model,''), p_brand||' '||p_size),
          p_device_brand, p_device_model, p_device_sn, '1', 'Extracted from scrapped laptop', p_user);
end $function$
;

CREATE OR REPLACE FUNCTION public.remove_push_subscription(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare u record;
begin
  select * into u from public.users where username = payload->>'username' and password_encoded = payload->>'password' and not coalesce(disabled,false) limit 1;
  if not found then raise exception 'Not authorized'; end if;
  delete from public.push_subscriptions where endpoint = payload->>'endpoint' and username = u.username;
  return jsonb_build_object('ok', true);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.repair_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_dmg bigint := (payload->>'damagedId')::bigint;
  v_qty int := coalesce((payload->>'quantity')::int, 1);
  v_new_sn text := upper(trim(coalesce(payload->>'newSn','')));
  r deducthistory%rowtype;
  v_done int;
  v_old_sn text;
  v_store_qty int;
  v_changed boolean := false;
  v_new_exists boolean;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spareParts', 'canDeduct') then raise exception 'Permission denied.'; end if;
  if v_qty < 1 then raise exception 'Quantity must be at least 1.'; end if;
  select * into r from deducthistory where id = v_dmg and store_part_id is not null for update;
  if not found then raise exception 'Damaged record not found.'; end if;
  select coalesce(sum(quantity),0) into v_done from part_repairs where damaged_id = v_dmg;
  if v_qty > r.quantity - v_done then raise exception 'Only % damaged unit(s) left on this record.', r.quantity - v_done; end if;
  if not exists (select 1 from spareparts where id = r.store_part_id) then raise exception 'The Smart Village Store card no longer exists.'; end if;
  v_old_sn := upper(trim(coalesce(r.part_sn,'')));
  if v_old_sn <> '' then
    if v_new_sn = '' then raise exception 'Serial number is required for this part.'; end if;
    select exists (select 1 from data where upper(trim(serial_number)) = v_new_sn) into v_new_exists;
    if v_new_sn <> v_old_sn then
      if v_new_exists then raise exception 'The new serial already exists in the database.'; end if;
      update data set serial_number = v_new_sn,
        comments = trim(both ' | ' from coalesce(comments,'') || ' | Previous S/N: ' || v_old_sn || ' (replaced ' || to_char(now() at time zone 'Africa/Cairo','YYYY-MM-DD') || ')')
        where upper(trim(serial_number)) = v_old_sn;
      v_changed := true;
    elsif not v_new_exists then
      raise exception 'Serial number is not registered in the database!';
    end if;
  end if;
  update spareparts set quantity = quantity + v_qty where id = r.store_part_id returning quantity into v_store_qty;
  insert into part_repairs(store_part_id, damaged_id, quantity, part_sn, old_sn, type, brand, model, account)
  values (r.store_part_id, v_dmg, v_qty, nullif(v_new_sn,''), nullif(v_old_sn,''), r.type, r.brand, r.model, coalesce(payload->>'username',''));
  return jsonb_build_object('status','success','storeQuantity', v_store_qty, 'serialReplaced', v_changed);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        EXECUTE format('alter table if exists %s enable row level security', cmd.object_identity);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$
;

CREATE OR REPLACE FUNCTION public.rollback_transfer_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_child_id bigint := (payload->>'childId')::bigint;
  v_parent_id bigint := (payload->>'parentId')::bigint;
  v_deduct_record_id bigint := nullif(payload->>'deductRecordId','')::bigint;
  v_new_comment text := payload->>'newParentComment';
  v_qty int;
  v_init int;
  v_ret int;
  v_used int;
  v_parent_new_qty int;
  v_deleted boolean := false;
  v_child_new_qty int;
begin
  select coalesce(quantity,0), coalesce(initial_quantity,0) into v_qty, v_init from spareparts where id = v_child_id for update;
  if not found then raise exception 'Transferred card not found (already rolled back or deleted).'; end if;
  if v_qty <= 0 then raise exception 'Cannot rollback: this card has no units left (all were used). Rollback the usage first.'; end if;
  v_ret := coalesce(nullif(payload->>'quantity','')::int, v_qty);
  if v_ret < 1 or v_ret > v_qty then raise exception 'Invalid quantity: choose between 1 and %.', v_qty; end if;
  select count(*) into v_used from usagehistory where part_id = v_child_id;

  update spareparts set quantity = coalesce(quantity,0) + v_ret where id = v_parent_id returning quantity into v_parent_new_qty;
  if v_parent_new_qty is null then raise exception 'Original Store card no longer exists.'; end if;

  if v_ret = v_qty and v_used = 0 then
    update spareparts set comment = v_new_comment where id = v_parent_id;
    delete from spareparts where id = v_child_id;
    if v_deduct_record_id is not null then delete from deducthistory where id = v_deduct_record_id; end if;
    v_deleted := true;
    v_child_new_qty := 0;
  else
    update spareparts set quantity = quantity - v_ret, initial_quantity = greatest(coalesce(initial_quantity,0) - v_ret, 0) where id = v_child_id returning quantity into v_child_new_qty;
    if v_deduct_record_id is not null then
      update deducthistory set quantity = greatest(coalesce(quantity,0) - v_ret, 0) where id = v_deduct_record_id;
      delete from deducthistory where id = v_deduct_record_id and coalesce(quantity,0) = 0;
    end if;
  end if;

  return jsonb_build_object('status','success','parentNewQuantity', v_parent_new_qty, 'childNewQuantity', v_child_new_qty, 'returned', v_ret, 'cardDeleted', v_deleted);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.rollback_usage_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_usage_id bigint := (payload->>'usageId')::bigint;
  v_part_id bigint;
  v_qty int;
  v_new_qty int;
  v_type text;
  v_source_sn text;
  v_col text;
begin
  if v_usage_id is null then raise exception 'Usage ID not provided.'; end if;
  select part_id, coalesce(quantity,0), lower(trim(type)), source_sn into v_part_id, v_qty, v_type, v_source_sn from usagehistory where id = v_usage_id for update;
  if not found then raise exception 'This usage record was already rolled back or no longer exists.'; end if;
  delete from usagehistory where id = v_usage_id;
  update spareparts set quantity = coalesce(quantity,0) + v_qty where id = v_part_id returning quantity into v_new_qty;
  if v_new_qty is null then raise exception 'Original Part ID not found in Stock to return quantity.'; end if;
  if v_source_sn is not null and trim(v_source_sn) <> '' and v_type is not null then
    if v_type like '%screen%' then v_col := 'screen';
    elsif v_type like '%keyboard%' then v_col := 'keyboard';
    elsif v_type like '%touchpad%' then v_col := 'touchpad';
    elsif v_type like '%hing%' then v_col := 'hing';
    elsif v_type like '%frame a%' then v_col := 'frame_a';
    elsif v_type like '%frame b%' then v_col := 'frame_b';
    elsif v_type like '%frame c%' then v_col := 'frame_c';
    elsif v_type like '%frame d%' then v_col := 'frame_d';
    elsif v_type like '%frame e%' then v_col := 'frame_e';
    else v_col := null;
    end if;
    if v_col is not null then
      execute format('update laptops set %I = true where serial_number = $1', v_col) using v_source_sn;
    end if;
  end if;
  return jsonb_build_object('status','success','newQuantity', v_new_qty, 'restoredColumn', v_col);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_daily_work(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_username text := payload->>'username';
begin
  if v_username is null or trim(v_username) = '' then
    raise exception 'Username is required.';
  end if;
  insert into daily_work_entries (username, entries, updated_at)
  values (v_username, coalesce(payload->'entries', '[]'::jsonb), now())
  on conflict (username) do update set entries = excluded.entries, updated_at = now();
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_email_template_setting(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_key text := payload->>'templateKey';
begin
  if v_key is null or trim(v_key) = '' then
    raise exception 'templateKey is required.';
  end if;
  insert into email_template_settings (template_key, to_addr, cc_addr, updated_at)
  values (v_key, coalesce(payload->>'to',''), coalesce(payload->>'cc',''), now())
  on conflict (template_key) do update set to_addr = excluded.to_addr, cc_addr = excluded.cc_addr, updated_at = now();
  return public.get_email_template_settings();
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_group(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_name text := payload->>'groupName';
  v_type text := payload->>'componentType';
  v_models text := array_to_string(array(select jsonb_array_elements_text(coalesce(payload->'models','[]'::jsonb))), ',');
  v_id bigint;
begin
  if v_name is null or trim(v_name) = '' then
    raise exception 'Group name is required.';
  end if;
  select id into v_id from groups where group_name = v_name order by id limit 1;
  if v_id is not null then
    update groups set component_type = v_type, compatible_models = v_models where id = v_id;
  else
    insert into groups (group_name, component_type, compatible_models) values (v_name, v_type, v_models);
  end if;
  return jsonb_build_object('status','success','result','Group Saved');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_laptop(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v jsonb := coalesce(payload->'data', '{}'::jsonb);
  v_is_update boolean := coalesce((payload->>'isUpdate')::boolean, false);
  v_allowed text[] := array['brand','laptop_model','serial_number','site','current_location','move_incidents','email_status','custody_status','comment','screen','keyboard','touchpad','m_b','hing','fan','battery','hdd','ssd','ssd_type','ssd_sn','ssd_brand','ssd_model','ssd_size','rams_json','frame_a','frame_b','frame_c','frame_d','frame_e'];
  v_id bigint; v_set text; v_cols text; v_vals text;
  v_site text; v_loc text; v_inc text; v_type text; v_model text;
  v_parts text[]; v_ssd_type text; v_rams jsonb; v_ram jsonb; v_sn text;
begin
  if v ? 'rams' and jsonb_typeof(v->'rams') <> 'null' then
    v := (v - 'rams') || jsonb_build_object('rams_json', v->'rams');
  end if;
  if v ? 'mb' then
    v := (v - 'mb') || jsonb_build_object('m_b', v->'mb');
  end if;

  if v_is_update then
    v_id := nullif(v->>'id','')::bigint;
    if v_id is null then raise exception 'Laptop ID not provided.'; end if;
    select string_agg(format('%I = r.%I', k, k), ', ') into v_set from jsonb_object_keys(v) k where k = any (v_allowed);
    if v_set is null then return jsonb_build_object('status','success','result','Updated'); end if;
    execute format('update laptops l set %s from jsonb_populate_record(null::laptops, $1) r where l.id = $2', v_set) using v, v_id;
    if not found then raise exception 'Laptop not found.'; end if;
    return jsonb_build_object('status','success','result','Updated','id', v_id);
  end if;

  if exists (select 1 from laptops where serial_number = v->>'serial_number') then
    raise exception 'Serial Number "%" exists.', v->>'serial_number';
  end if;

  v_sn := nullif(trim(coalesce(v->>'ssd_sn','')), '');
  if lower(coalesce(v->>'ssd','')) = 'true' and v_sn is not null then
    if exists (select 1 from downgrade where upper(part_sn) = upper(v_sn))
       or exists (select 1 from laptops where upper(ssd_sn) = upper(v_sn)) then
      raise exception 'Disk serial "%" is already registered.', v_sn;
    end if;
  end if;

  select string_agg(format('%I', k), ', '), string_agg(format('r.%I', k), ', ') into v_cols, v_vals from jsonb_object_keys(v) k where k = any (v_allowed);
  execute format('insert into laptops (%s) select %s from jsonb_populate_record(null::laptops, $1) r returning id', v_cols, v_vals) using v into v_id;

  v_site := coalesce(nullif(v->>'site',''), 'N/A');
  v_loc := coalesce(nullif(v->>'current_location',''), 'N/A');
  v_inc := coalesce(nullif(v->>'move_incidents',''), 'N/A');

  if lower(coalesce(v->>'hdd','')) = 'true' then
    perform add_scrapped_part('HDD', 'All', 'All', v_site, v_loc, v_inc);
  end if;

  if lower(coalesce(v->>'ssd','')) = 'true' then
    if v_sn is not null and coalesce(v->>'ssd_brand','') <> '' and coalesce(v->>'ssd_size','') <> '' then
      perform register_extracted_disk(coalesce(nullif(v->>'ssd_type',''),'SSD'), v->>'ssd_brand', v->>'ssd_size', v->>'ssd_model', v_sn,
        v_site, v_loc, v_inc, v->>'brand', v->>'laptop_model', v->>'serial_number', coalesce(payload->>'user',''));
    else
      v_type := 'SSD'; v_model := 'Generic'; v_ssd_type := v->>'ssd_type';
      if v_ssd_type is not null and v_ssd_type <> 'Type' and v_ssd_type <> '' then
        v_parts := string_to_array(v_ssd_type, ' ');
        if array_length(v_parts, 1) >= 2 then
          v_type := v_parts[1]; v_model := array_to_string(v_parts[2:array_length(v_parts,1)], ' ');
        else v_model := v_ssd_type; end if;
      end if;
      perform add_scrapped_part(v_type, 'Generic', v_model, v_site, v_loc, v_inc);
    end if;
  end if;

  if lower(coalesce(v->>'fan','')) = 'true' then
    perform add_scrapped_part('Fan', coalesce(nullif(v->>'brand',''), 'Generic'), find_group_model('fan', v->>'laptop_model'), v_site, v_loc, v_inc);
  end if;
  if lower(coalesce(v->>'battery','')) = 'true' then
    perform add_scrapped_part('Battery', coalesce(nullif(v->>'brand',''), 'Generic'), find_group_model('battery', v->>'laptop_model'), v_site, v_loc, v_inc);
  end if;

  v_rams := v->'rams_json';
  if v_rams is not null and jsonb_typeof(v_rams) = 'array' then
    for v_ram in select * from jsonb_array_elements(v_rams) loop
      if coalesce(v_ram->>'size','') not in ('', '0') and coalesce(v_ram->>'path','') <> '' then
        perform add_scrapped_part('RAM', coalesce(nullif(v_ram->>'manufacturer',''), 'Generic'), (v_ram->>'size') || 'GB ' || (v_ram->>'path'), v_site, v_loc, v_inc);
      end if;
    end loop;
  end if;

  return jsonb_build_object('status','success','result','Added','id', v_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.save_printer(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  d jsonb := payload->'data';
  v_update boolean := coalesce((payload->>'isUpdate')::boolean,false);
  v_id bigint;
  v_mod boolean := coalesce((d->>'is_modified')::boolean,false);
begin
  if v_update then
    v_id := nullif(d->>'id','')::bigint;
    if v_id is null then raise exception 'Printer ID not provided.'; end if;
    update printers set
      printer_id = d->>'printer_id', printer_model = d->>'printer_model', printer_name_ad = d->>'printer_name_ad',
      department = d->>'department', printer_ip = d->>'printer_ip', site = d->>'site',
      current_location = d->>'current_location', status = d->>'status', password = d->>'password', is_modified = v_mod
    where id = v_id;
    if not found then raise exception 'Printer not found.'; end if;
    return jsonb_build_object('status','success','result','Updated','id',v_id);
  else
    insert into printers (printer_id,printer_model,printer_name_ad,department,printer_ip,site,current_location,status,password,is_modified)
    values (d->>'printer_id',d->>'printer_model',d->>'printer_name_ad',d->>'department',d->>'printer_ip',d->>'site',d->>'current_location',d->>'status',d->>'password',v_mod)
    returning id into v_id;
    return jsonb_build_object('status','success','result','Added','id',v_id);
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_provider(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  nm text := trim(coalesce(payload->>'name',''));
  em text := nullif(trim(coalesce(payload->>'email','')),'');
  orig text := trim(coalesce(payload->>'originalName',''));
  is_upd boolean := coalesce((payload->>'isUpdate')::boolean, false);
begin
  if nm = '' then raise exception 'Vendor name is required.'; end if;
  if is_upd then
    if not public._user_has_perm(payload->>'username', payload->>'password', 'warrantyCheck', 'canEditVendor') then raise exception 'Permission denied.'; end if;
    if lower(nm) <> lower(orig) and exists (select 1 from public.providers where lower(trim(provider_name)) = lower(nm)) then raise exception 'Vendor already exists.'; end if;
    update public.providers set provider_name = nm, provider_email = em where lower(trim(provider_name)) = lower(orig);
    if not found then raise exception 'Vendor not found.'; end if;
    update public.data set provider = nm where lower(trim(provider)) = lower(orig) and lower(orig) <> lower(nm);
  else
    if not public._user_has_perm(payload->>'username', payload->>'password', 'warrantyCheck', 'canAddVendor') then raise exception 'Permission denied.'; end if;
    if exists (select 1 from public.providers where lower(trim(provider_name)) = lower(nm)) then raise exception 'Vendor already exists.'; end if;
    insert into public.providers(provider_name, provider_email) values (nm, em);
  end if;
  return jsonb_build_object('ok', true);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_push_subscription(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  u record;
  sub jsonb := payload->'subscription';
begin
  select * into u from public.users where username = payload->>'username' and password_encoded = payload->>'password' and not coalesce(disabled,false) limit 1;
  if not found then raise exception 'Not authorized'; end if;
  if coalesce((case when jsonb_typeof(u.permissions_json)='string' then (u.permissions_json #>> '{}')::jsonb else u.permissions_json end)->'notifications'->>'receive','false') <> 'true' then raise exception 'Notification permission required'; end if;
  if sub is null or sub->>'endpoint' is null or sub->'keys'->>'p256dh' is null or sub->'keys'->>'auth' is null then raise exception 'Invalid subscription'; end if;
  insert into public.push_subscriptions(endpoint, username, p256dh, auth, user_agent)
  values (sub->>'endpoint', u.username, sub->'keys'->>'p256dh', sub->'keys'->>'auth', left(payload->>'userAgent', 300))
  on conflict (endpoint) do update set username = excluded.username, p256dh = excluded.p256dh, auth = excluded.auth, user_agent = excluded.user_agent;
  return jsonb_build_object('ok', true);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_site_location(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  st text := trim(coalesce(payload->>'site',''));
begin
  if st = '' then raise exception 'Site is required.'; end if;
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spareParts', 'canSetLocation') then raise exception 'Permission denied.'; end if;
  if coalesce((payload->>'remove')::boolean,false) then
    delete from public.site_locations where lower(site)=lower(st);
    return jsonb_build_object('ok', true);
  end if;
  insert into public.site_locations(site,lat,lng,radius_m)
  values (st,(payload->>'lat')::double precision,(payload->>'lng')::double precision,coalesce((payload->>'radius')::int,1500))
  on conflict (site) do update set lat=excluded.lat,lng=excluded.lng,radius_m=excluded.radius_m;
  return jsonb_build_object('ok', true);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_user(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_username text := lower(trim(coalesce(payload->>'username','')));
  v_password text := nullif(payload->>'password','');
  v_perms jsonb := to_jsonb(coalesce(payload->>'permissionsText','{}'));
  v_comment text := coalesce(payload->>'comment','');
  v_exists boolean;
begin
  if v_username = '' then
    raise exception 'Username is required.';
  end if;

  select exists(select 1 from users where username = v_username) into v_exists;

  if v_exists then
    update users
      set password_encoded = coalesce(v_password, password_encoded),
          permissions_json = v_perms,
          comment = v_comment,
          disabled = coalesce((payload->>'disabled')::boolean, disabled)
      where username = v_username;
    return jsonb_build_object('status','success','result','User Updated');
  else
    if v_password is null then
      raise exception 'Password is required for a new user.';
    end if;
    insert into users (username, password_encoded, permissions_json, comment)
    values (v_username, v_password, v_perms, v_comment);
    return jsonb_build_object('status','success','result','User Created');
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.save_warranty_record(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  d jsonb := payload->'data';
  v_update boolean := coalesce((payload->>'isUpdate')::boolean,false);
  v_id bigint;
begin
  if v_update then
    v_id := nullif(d->>'id','')::bigint;
    if v_id is null then raise exception 'Record ID not provided.'; end if;
    update data set
      serial_number = d->>'serial_number',
      item = d->>'item',
      asset_description = d->>'asset_description',
      provider = d->>'provider',
      dis = nullif(d->>'dis','')::date,
      warranty_years = nullif(d->>'warranty_years','')::bigint,
      comments = d->>'comments'
    where id = v_id;
    if not found then raise exception 'Warranty record not found.'; end if;
    return jsonb_build_object('status','success','result','Updated','id',v_id);
  else
    insert into data (serial_number,item,asset_description,provider,dis,warranty_years,comments)
    values (d->>'serial_number',d->>'item',d->>'asset_description',d->>'provider',nullif(d->>'dis','')::date,nullif(d->>'warranty_years','')::bigint,d->>'comments')
    returning id into v_id;
    return jsonb_build_object('status','success','result','Added','id',v_id);
  end if;
end;
$function$
;

CREATE OR REPLACE FUNCTION public.set_app_setting(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_val int; v_key text; v_txt text;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'manageUsers', 'visible') then
    raise exception 'Permission denied';
  end if;
  v_key := payload->>'key';
  if v_key = 'idleMinutes' then
    v_val := (payload->>'value')::int;
    if v_val is null or v_val < 1 or v_val > 1440 then raise exception 'Minutes must be between 1 and 1440'; end if;
    insert into app_settings(key, value, updated_by) values ('idleMinutes', v_val::text, payload->>'username')
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = excluded.updated_by;
  elsif v_key = 'syncMode' then
    v_txt := payload->>'value';
    if v_txt not in ('normal','verify','delta') then raise exception 'Invalid mode'; end if;
    insert into app_settings(key, value, updated_by) values ('syncMode', v_txt, payload->>'username')
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = excluded.updated_by;
  else
    raise exception 'Unknown setting';
  end if;
  return public.get_app_settings();
end $function$
;

CREATE OR REPLACE FUNCTION public.set_part_lock(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ids bigint[]; lk boolean := coalesce((payload->>'locked')::boolean,false); n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spareParts', 'canLock') then raise exception 'Permission denied.'; end if;
  select array_agg(x::bigint) into ids from jsonb_array_elements_text(coalesce(payload->'ids','[]'::jsonb)) x;
  if ids is null or array_length(ids,1) is null then raise exception 'No cards selected.'; end if;
  update public.spareparts set use_locked = lk, locked_by = case when lk then payload->>'username' else null end where id = any(ids);
  get diagnostics n = row_count;
  return jsonb_build_object('ok', true, 'updated', n);
end;
$function$
;

CREATE OR REPLACE FUNCTION public.update_usage_date(payload jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id text := payload->>'id'; v_date text := payload->>'date'; n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'spareParts', 'canEditUsage') then
    raise exception 'Permission denied';
  end if;
  if v_date is null or v_date !~ '^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2})?$' then
    raise exception 'Invalid date';
  end if;
  execute format('update public.usagehistory set date = %L where id::text = %L', replace(v_date,'T',' '), v_id);
  get diagnostics n = row_count;
  if n = 0 then raise exception 'Usage record not found'; end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.update_usage_record(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare d jsonb := payload->'data'; v_id bigint := nullif(d->>'id','')::bigint;
begin
  if v_id is null then raise exception 'Usage record ID not provided.'; end if;
  update usagehistory set
    part_sn = coalesce(d->>'partSN',''),
    quantity = (d->>'quantity')::int,
    source_brand = coalesce(d->>'sourceBrand',''),
    source_model = coalesce(d->>'sourceModel',''),
    source_sn = coalesce(d->>'sourceSN',''),
    dest_brand = coalesce(d->>'destBrand',''),
    dest_model = coalesce(d->>'destModel',''),
    dest_sn = coalesce(d->>'destSN',''),
    account = coalesce(d->>'account',''),
    asset = coalesce(d->>'asset',''),
    change = coalesce(d->>'change',''),
    incident = coalesce(d->>'incident',''),
    upgrade_plan = lower(coalesce(nullif(d->>'upgradePlan',''),'no')) in ('yes','true','y','t','1')
  where id = v_id;
  if not found then raise exception 'Usage record not found.'; end if;
  return jsonb_build_object('status','success');
end;
$function$
;

CREATE OR REPLACE FUNCTION public.usage_auth_check(payload jsonb)
 RETURNS boolean
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ select public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') $function$
;

CREATE OR REPLACE FUNCTION public.usage_collect()
 RETURNS bigint
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public', 'net'
AS $function$
select net.http_post(url:='https://auurmvfaqkxaxowxoqkl.supabase.co/functions/v1/usage-stats', headers:=jsonb_build_object('Content-Type','application/json','Authorization','Bearer <SUPABASE_ANON_KEY>'), body:=jsonb_build_object('username',u.username,'password',u.password_encoded), timeout_milliseconds:=45000)
from public.users u where public._user_has_perm(u.username,u.password_encoded,'manageUsers','visible') limit 1
$function$
;

CREATE OR REPLACE FUNCTION public.usage_hourly_store(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') then raise exception 'Permission denied'; end if;
  with src as (select (e->>'ts')::timestamptz ts, coalesce((e->>'rest')::int,0) rest, coalesce((e->>'realtime')::int,0) realtime, coalesce((e->>'auth')::int,0) auth, coalesce((e->>'storage')::int,0) storage, coalesce((e->>'edge')::int,0) edge from jsonb_array_elements(coalesce(payload->'rows','[]'::jsonb)) e),
  up as (insert into usage_hourly(ts,rest,realtime,auth,storage,edge) select ts,rest,realtime,auth,storage,edge from src
    on conflict (ts) do update set rest=greatest(usage_hourly.rest,excluded.rest), realtime=greatest(usage_hourly.realtime,excluded.realtime), auth=greatest(usage_hourly.auth,excluded.auth), storage=greatest(usage_hourly.storage,excluded.storage), edge=greatest(usage_hourly.edge,excluded.edge), updated_at=now() returning 1)
  select count(*) into n from up;
  return jsonb_build_object('stored',n);
end $function$
;

CREATE OR REPLACE FUNCTION public.usage_reading_delete(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') then raise exception 'Permission denied'; end if;
  delete from usage_readings where id=(payload->>'id')::bigint;
  return jsonb_build_object('ok',true);
end $function$
;

CREATE OR REPLACE FUNCTION public.usage_reading_save(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_m text; v_v numeric; v_d date; v_at timestamptz;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','manageUsers','visible') then raise exception 'Permission denied'; end if;
  v_m := payload->>'metric'; v_v := (payload->>'value')::numeric; v_d := coalesce(nullif(payload->>'day','')::date, (now() at time zone 'Africa/Cairo')::date);
  if v_m not in ('egress','realtime','edge','mau','storage','logs') then raise exception 'Unknown metric'; end if;
  if v_v is null or v_v < 0 then raise exception 'Invalid value'; end if;
  if v_d = (now() at time zone 'Africa/Cairo')::date then v_at := now(); else v_at := ((v_d::text||' 12:00:00')::timestamp at time zone 'Africa/Cairo'); end if;
  insert into usage_readings(metric,value,recorded_on,recorded_at,recorded_by) values (v_m,v_v,v_d,v_at,payload->>'username');
  return jsonb_build_object('ok',true);
end $function$
;

CREATE OR REPLACE FUNCTION public.usage_take_snapshot()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_tables jsonb; v_db bigint; v_st bigint;
begin
  select coalesce(sum(pg_database_size(datname)),0) into v_db from pg_database;
  select coalesce(jsonb_agg(jsonb_build_object('t',c.relname,'b',pg_total_relation_size(c.oid),'r',greatest(c.reltuples,0)::bigint) order by pg_total_relation_size(c.oid) desc),'[]'::jsonb) into v_tables
  from pg_class c join pg_namespace n on n.oid=c.relnamespace where n.nspname='public' and c.relkind='r';
  begin
    select coalesce(sum((metadata->>'size')::bigint),0) into v_st from storage.objects;
  exception when others then v_st:=0; end;
  insert into usage_snapshots(day,db_bytes,storage_bytes,tables) values (current_date,v_db,v_st,v_tables)
  on conflict (day) do update set db_bytes=excluded.db_bytes, storage_bytes=excluded.storage_bytes, tables=excluded.tables, created_at=now();
end $function$
;

CREATE OR REPLACE FUNCTION public.use_part_transaction(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$ begin perform public._part_lock_guard('single', payload); return public.use_part_transaction_core(payload); end $function$
;

CREATE OR REPLACE FUNCTION public.use_part_transaction_core(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare
  v_part_id bigint := (payload->>'partId')::bigint;
  v_decrement boolean := coalesce((payload->>'decrement')::boolean, false);
  v_qty int := coalesce((payload->>'quantity')::int, 0);
  v_new_qty int; log_item jsonb; comp_item jsonb; v_type text; v_sn text; v_col text;
begin
  for log_item in select * from jsonb_array_elements(coalesce(payload->'logPayloads', '[]'::jsonb))
  loop
    if lower(coalesce(log_item->>'type','')) ~ '(screen|keyboard|touchpad|frame|hing)'
       and (coalesce(trim(log_item->>'site'),'') = '' or coalesce(trim(log_item->>'reservedFor'),'') = '') then
      raise exception 'Site and Reserved For are required for %.', log_item->>'type';
    end if;
  end loop;

  if v_decrement then
    update spareparts set quantity = quantity - v_qty where id = v_part_id returning quantity into v_new_qty;
    if v_new_qty is null then raise exception 'Part not found during stock update.'; end if;
    if v_new_qty < 0 then raise exception 'Not enough quantity in stock. Available: %', v_new_qty + v_qty; end if;
  end if;

  for log_item in select * from jsonb_array_elements(coalesce(payload->'logPayloads', '[]'::jsonb))
  loop
    insert into usagehistory (
      date, part_id, part_sn, type, brand, model, quantity,
      source_brand, source_model, source_sn, dest_brand, dest_model, dest_sn,
      account, asset, change, incident, upgrade_plan, site, reserved_for
    ) values (
      (now() at time zone 'Africa/Cairo'), (log_item->>'partId')::bigint, coalesce(log_item->>'partSN',''),
      log_item->>'type', log_item->>'brand', log_item->>'model', (log_item->>'quantity')::int,
      coalesce(log_item->>'sourceBrand',''), coalesce(log_item->>'sourceModel',''), coalesce(log_item->>'sourceSN',''),
      coalesce(log_item->>'destBrand',''), coalesce(log_item->>'destModel',''), coalesce(log_item->>'destSN',''),
      log_item->>'account', coalesce(log_item->>'asset',''), coalesce(log_item->>'change',''), coalesce(log_item->>'incident',''),
      lower(coalesce(log_item->>'upgradePlan','no')) in ('yes','true','y','t','1'),
      nullif(trim(coalesce(log_item->>'site','')),''), nullif(trim(coalesce(log_item->>'reservedFor','')),'')
    );
  end loop;

  for comp_item in select * from jsonb_array_elements(coalesce(payload->'componentStatusUpdates', '[]'::jsonb))
  loop
    v_type := lower(trim(comp_item->>'type')); v_sn := comp_item->>'sn';
    if v_type like '%screen%' then v_col := 'screen';
    elsif v_type like '%keyboard%' then v_col := 'keyboard';
    elsif v_type like '%touchpad%' then v_col := 'touchpad';
    elsif v_type like '%hing%' then v_col := 'hing';
    elsif v_type like '%frame a%' then v_col := 'frame_a';
    elsif v_type like '%frame b%' then v_col := 'frame_b';
    elsif v_type like '%frame c%' then v_col := 'frame_c';
    elsif v_type like '%frame d%' then v_col := 'frame_d';
    elsif v_type like '%frame e%' then v_col := 'frame_e';
    else v_col := replace(v_type, ' ', '_');
    end if;
    execute format('update laptops set %I = false where serial_number = $1', v_col) using v_sn;
  end loop;

  return jsonb_build_object('status', 'success', 'newQuantity', v_new_qty);
end $function$
;

CREATE OR REPLACE FUNCTION public.warranty_info(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare m record;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  select * into m from warranty_meta where id=1;
  if not found then return null; end if;
  return jsonb_build_object('rows',m.row_count,'at',m.uploaded_at,'by',m.uploaded_by,'file',m.file_name,'mode',m.mode);
end $function$
;

CREATE OR REPLACE FUNCTION public.warranty_merge_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_u int; v_i int;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  with src as (
    select nullif(trim(r.item),'') item, nullif(trim(r.asset_description),'') asset_description, nullif(trim(r.serial_number),'') serial_number, nullif(trim(r.dis),'')::date dis, nullif(trim(r.end_of_warranty),'')::date end_of_warranty, nullif(trim(r.warranty_status),'') warranty_status, nullif(trim(r.remaining_days),'')::bigint remaining_days, nullif(trim(r.provider),'') provider, nullif(trim(r.warranty_years),'')::bigint warranty_years, nullif(trim(r.po),'') po, nullif(trim(r.comments),'') comments, nullif(trim(r.column3),'') column3, e.ord
    from jsonb_array_elements(coalesce(payload->'rows','[]'::jsonb)) with ordinality as e(j,ord), lateral jsonb_to_record(e.j) as r(item text, asset_description text, serial_number text, dis text, end_of_warranty text, warranty_status text, remaining_days text, provider text, warranty_years text, po text, comments text, column3 text)
  ), r as (
    select distinct on (lower(coalesce(item,'')), upper(serial_number)) *, lower(coalesce(item,'')) ik, upper(serial_number) sk from src where serial_number is not null order by lower(coalesce(item,'')), upper(serial_number), ord desc
  ), u as (
    update data d set asset_description=coalesce(r.asset_description,d.asset_description), dis=coalesce(r.dis,d.dis), end_of_warranty=coalesce(r.end_of_warranty,d.end_of_warranty), warranty_status=coalesce(r.warranty_status,d.warranty_status), remaining_days=coalesce(r.remaining_days,d.remaining_days), provider=coalesce(r.provider,d.provider), warranty_years=coalesce(r.warranty_years,d.warranty_years), po=coalesce(r.po,d.po), comments=coalesce(r.comments,d.comments), column3=coalesce(r.column3,d.column3)
    from r where lower(coalesce(d.item,''))=r.ik and upper(trim(d.serial_number))=r.sk returning r.ik, r.sk
  ), i as (
    insert into data(item,asset_description,serial_number,dis,end_of_warranty,warranty_status,remaining_days,provider,warranty_years,po,comments,column3)
    select item,asset_description,serial_number,dis,end_of_warranty,warranty_status,remaining_days,provider,warranty_years,po,comments,column3 from r where not exists (select 1 from u where u.ik=r.ik and u.sk=r.sk) returning 1
  )
  select (select count(distinct (ik,sk)) from u), (select count(*) from i) into v_u, v_i;
  return jsonb_build_object('updated',v_u,'added',v_i);
end $function$
;

CREATE OR REPLACE FUNCTION public.warranty_merge_finish(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_c int;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  select count(*) into v_c from data;
  insert into warranty_meta(id,row_count,uploaded_at,uploaded_by,file_name,mode) values(1,v_c,now(),payload->>'username',payload->>'fileName','update')
  on conflict (id) do update set row_count=excluded.row_count, uploaded_at=excluded.uploaded_at, uploaded_by=excluded.uploaded_by, file_name=excluded.file_name, mode=excluded.mode;
  return jsonb_build_object('rows',v_c);
end $function$
;

CREATE OR REPLACE FUNCTION public.warranty_replace_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_b uuid := (payload->>'batchId')::uuid; v_n int;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  delete from warranty_stage where created_at < now() - interval '1 day';
  insert into warranty_stage(batch_id,item,asset_description,serial_number,dis,end_of_warranty,warranty_status,remaining_days,provider,warranty_years,po,comments,column3)
  select v_b, nullif(trim(r.item),''), nullif(trim(r.asset_description),''), nullif(trim(r.serial_number),''), nullif(trim(r.dis),'')::date, nullif(trim(r.end_of_warranty),'')::date, nullif(trim(r.warranty_status),''), nullif(trim(r.remaining_days),'')::bigint, nullif(trim(r.provider),''), nullif(trim(r.warranty_years),'')::bigint, nullif(trim(r.po),''), nullif(trim(r.comments),''), nullif(trim(r.column3),'')
  from jsonb_to_recordset(coalesce(payload->'rows','[]'::jsonb)) as r(item text, asset_description text, serial_number text, dis text, end_of_warranty text, warranty_status text, remaining_days text, provider text, warranty_years text, po text, comments text, column3 text);
  get diagnostics v_n = row_count;
  return jsonb_build_object('rows',v_n);
end $function$
;

CREATE OR REPLACE FUNCTION public.warranty_replace_finish(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_b uuid := (payload->>'batchId')::uuid; v_c int; v_expected int := nullif(payload->>'expected','')::int;
begin
  if not public._user_has_perm(payload->>'username',payload->>'password','warrantySheet','canManage') then raise exception 'Permission denied'; end if;
  select count(*) into v_c from warranty_stage where batch_id=v_b;
  if v_c=0 then raise exception 'Nothing uploaded. Old data kept.'; end if;
  if v_expected is not null and v_expected<>v_c then raise exception 'Upload incomplete (% of % rows). Old data kept.', v_c, v_expected; end if;
  delete from data where true;
  insert into data(item,asset_description,serial_number,dis,end_of_warranty,warranty_status,remaining_days,provider,warranty_years,po,comments,column3)
  select item,asset_description,serial_number,dis,end_of_warranty,warranty_status,remaining_days,provider,warranty_years,po,comments,column3 from warranty_stage where batch_id=v_b;
  delete from warranty_stage where batch_id=v_b;
  insert into warranty_meta(id,row_count,uploaded_at,uploaded_by,file_name,mode) values(1,v_c,now(),payload->>'username',payload->>'fileName','replace')
  on conflict (id) do update set row_count=excluded.row_count, uploaded_at=excluded.uploaded_at, uploaded_by=excluded.uploaded_by, file_name=excluded.file_name, mode=excluded.mode;
  return jsonb_build_object('rows',v_c);
end $function$
;

-- ===== TRIGGERS =====
drop trigger if exists cl_track_trg on public.deducthistory;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.deducthistory FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.downgrade;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.downgrade FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.groups;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.groups FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.laptops;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.laptops FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.logs;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.logs FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.part_repairs;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.part_repairs FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.printers;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.printers FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.spareparts;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.spareparts FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists cl_track_trg on public.usagehistory;
CREATE TRIGGER cl_track_trg AFTER INSERT OR DELETE OR UPDATE ON public.usagehistory FOR EACH ROW EXECUTE FUNCTION cl_track();
drop trigger if exists mc_usage_ad on public.usagehistory;
CREATE TRIGGER mc_usage_ad AFTER DELETE ON public.usagehistory FOR EACH ROW EXECUTE FUNCTION mc_usage_ad();
drop trigger if exists mc_usage_ai on public.usagehistory;
CREATE TRIGGER mc_usage_ai AFTER INSERT ON public.usagehistory FOR EACH ROW EXECUTE FUNCTION mc_usage_ai();
drop trigger if exists trg_notify_push_on_log on public.logs;
CREATE TRIGGER trg_notify_push_on_log AFTER INSERT ON public.logs FOR EACH ROW EXECUTE FUNCTION notify_push_on_log();
drop trigger if exists trg_notify_user_change on public.users;
CREATE TRIGGER trg_notify_user_change AFTER INSERT OR DELETE OR UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION notify_user_change();

-- ===== EVENT TRIGGER =====
drop event trigger if exists ensure_rls;
create event trigger ensure_rls on ddl_command_end execute function rls_auto_enable();

-- ===== REALTIME PUBLICATION =====
alter publication supabase_realtime add table public."KSlogs";
alter publication supabase_realtime add table public.accountlogs;
alter publication supabase_realtime add table public.accounts;
alter publication supabase_realtime add table public.app_config;
alter publication supabase_realtime add table public.assets;
alter publication supabase_realtime add table public.data;
alter publication supabase_realtime add table public.deducthistory;
alter publication supabase_realtime add table public.downgrade;
alter publication supabase_realtime add table public.folder_counts;
alter publication supabase_realtime add table public.groups;
alter publication supabase_realtime add table public.laptops;
alter publication supabase_realtime add table public.logs;
alter publication supabase_realtime add table public.printers;
alter publication supabase_realtime add table public.providers;
alter publication supabase_realtime add table public.spareparts;
alter publication supabase_realtime add table public.usagehistory;

-- ===== PG_CRON JOBS =====
select cron.schedule('delta-prune','15 0 * * *','select public.delta_prune()');
select cron.schedule('usage-daily-snapshot','5 0 * * *','select public.usage_take_snapshot()');
select cron.schedule('usage-hourly-collect','55 * * * *','select public.usage_collect()');

-- ===== GRANTS =====
grant execute on all functions in schema public to anon, authenticated;

-- Auto Reports (Gmail -> Device Lookup)
create table if not exists public.dl_auto_config (
  id int primary key default 1 check (id = 1),
  token_hash text,
  token_created_at timestamptz,
  enabled boolean not null default true,
  check_every_min int not null default 15,
  notify_missing boolean not null default true,
  run_requested boolean not null default false,
  retry_requested boolean not null default false,
  last_seen timestamptz,
  updated_by text,
  updated_at timestamptz default now()
);
insert into public.dl_auto_config(id) values (1) on conflict do nothing;
create table if not exists public.dl_auto_settings (
  dataset text primary key check (dataset in ('main','keys','disks','health','bitlocker','apps')),
  enabled boolean not null default false,
  sender text,
  subject_contains text,
  filename_contains text,
  freq text not null default 'daily' check (freq in ('daily','weekly')),
  weekday int not null default 0 check (weekday between 0 and 6),
  send_time text not null default '08:00',
  grace_min int not null default 120,
  updated_at timestamptz default now()
);
insert into public.dl_auto_settings(dataset) values ('main'),('keys'),('disks'),('health'),('bitlocker'),('apps') on conflict do nothing;
create table if not exists public.dl_auto_log (
  id bigserial primary key,
  created_at timestamptz not null default now(),
  dataset text,
  status text,
  ukey text,
  subject text,
  file_name text,
  details text,
  rows int
);
create unique index if not exists dl_auto_log_ukey_idx on public.dl_auto_log(ukey) where ukey is not null;
alter table public.dl_auto_config enable row level security;
alter table public.dl_auto_settings enable row level security;
alter table public.dl_auto_log enable row level security;

create or replace function public._dl_auto_agent_ok(payload jsonb) returns boolean
language sql security definer set search_path to 'public' as $$
  select coalesce(payload->>'username','') = '__autoreports__' and exists (select 1 from public.dl_auto_config c where c.token_hash is not null and c.token_hash = encode(sha256(convert_to(coalesce(payload->>'password',''),'utf8')),'hex'))
$$;

create or replace function public.dl_auto_get(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare c record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canManageAuto') then raise exception 'Permission denied'; end if;
  select * into c from dl_auto_config where id = 1;
  return jsonb_build_object(
    'config', jsonb_build_object('enabled', c.enabled, 'check_every_min', c.check_every_min, 'notify_missing', c.notify_missing, 'has_token', c.token_hash is not null, 'token_created_at', c.token_created_at, 'last_seen', c.last_seen, 'run_requested', c.run_requested),
    'settings', coalesce((select jsonb_agg(to_jsonb(s) - 'updated_at' order by case s.dataset when 'main' then 1 when 'keys' then 2 when 'disks' then 3 when 'health' then 4 when 'bitlocker' then 5 else 6 end) from dl_auto_settings s), '[]'::jsonb),
    'log', coalesce((select jsonb_agg(to_jsonb(l) - 'ukey') from (select * from dl_auto_log order by id desc limit 60) l), '[]'::jsonb));
end $$;

create or replace function public.dl_auto_save(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare s jsonb; cfg jsonb := payload->'config';
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canManageAuto') then raise exception 'Permission denied'; end if;
  if cfg is not null then
    update dl_auto_config set
      enabled = coalesce((cfg->>'enabled')::boolean, enabled),
      check_every_min = greatest(5, least(240, coalesce(nullif(cfg->>'check_every_min','')::int, check_every_min))),
      notify_missing = coalesce((cfg->>'notify_missing')::boolean, notify_missing),
      updated_by = payload->>'username', updated_at = now()
    where id = 1;
  end if;
  for s in select * from jsonb_array_elements(coalesce(payload->'settings','[]'::jsonb)) loop
    if coalesce(s->>'send_time','08:00') !~ '^([01][0-9]|2[0-3]):[0-5][0-9]$' then raise exception 'Invalid time for %', s->>'dataset'; end if;
    update dl_auto_settings set
      enabled = coalesce((s->>'enabled')::boolean, false),
      sender = nullif(trim(coalesce(s->>'sender','')), ''),
      subject_contains = nullif(trim(coalesce(s->>'subject_contains','')), ''),
      filename_contains = nullif(trim(coalesce(s->>'filename_contains','')), ''),
      freq = case when s->>'freq' = 'weekly' then 'weekly' else 'daily' end,
      weekday = greatest(0, least(6, coalesce(nullif(s->>'weekday','')::int, 0))),
      send_time = coalesce(nullif(s->>'send_time',''), '08:00'),
      grace_min = greatest(0, least(1440, coalesce(nullif(s->>'grace_min','')::int, 120))),
      updated_at = now()
    where dataset = s->>'dataset';
  end loop;
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.dl_auto_token(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare t text := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canManageAuto') then raise exception 'Permission denied'; end if;
  update dl_auto_config set token_hash = encode(sha256(convert_to(t,'utf8')),'hex'), token_created_at = now(), updated_by = payload->>'username', updated_at = now() where id = 1;
  return jsonb_build_object('token', t);
end $$;

create or replace function public.dl_auto_request(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canManageAuto') then raise exception 'Permission denied'; end if;
  update dl_auto_config set run_requested = true, retry_requested = coalesce((payload->>'retry')::boolean, false), updated_at = now() where id = 1;
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.dl_auto_agent_config(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare c record; r record; now_l timestamp := (now() at time zone 'Africa/Cairo'); slot_ts timestamp; v_over jsonb := '[]'::jsonb; v_counts jsonb; v_flags jsonb;
begin
  if not public._dl_auto_agent_ok(payload) then raise exception 'Permission denied'; end if;
  select * into c from dl_auto_config where id = 1;
  v_flags := jsonb_build_object('run_requested', c.run_requested, 'retry_requested', c.retry_requested);
  update dl_auto_config set last_seen = now(), run_requested = false, retry_requested = false where id = 1;
  select coalesce(jsonb_object_agg(dataset, row_count), '{}'::jsonb) into v_counts from dl_batches where active;
  v_counts := v_counts || coalesce((select jsonb_build_object('apps', computers) from installed_batches where active limit 1), '{}'::jsonb);
  if c.enabled and c.notify_missing then
    for r in select * from dl_auto_settings where enabled and sender is not null loop
      slot_ts := (case when r.freq = 'daily' then now_l::date else now_l::date - ((extract(dow from now_l)::int - r.weekday + 7) % 7) end) + r.send_time::time;
      if now_l >= slot_ts + make_interval(mins => r.grace_min)
         and (r.updated_at at time zone 'Africa/Cairo') <= slot_ts + make_interval(mins => r.grace_min)
         and not exists (select 1 from dl_auto_log l where l.dataset = r.dataset and l.status = 'success' and (l.created_at at time zone 'Africa/Cairo') >= slot_ts)
         and not exists (select 1 from dl_auto_log l where l.ukey = 'missing:' || r.dataset || ':' || slot_ts::text) then
        v_over := v_over || jsonb_build_object('dataset', r.dataset, 'ukey', 'missing:' || r.dataset || ':' || slot_ts::text, 'expected', to_char(slot_ts, 'YYYY-MM-DD HH24:MI'));
      end if;
    end loop;
  end if;
  return jsonb_build_object('enabled', c.enabled, 'check_every_min', c.check_every_min, 'flags', v_flags, 'counts', v_counts, 'overdue', v_over,
    'settings', coalesce((select jsonb_agg(to_jsonb(s) - 'updated_at') from dl_auto_settings s where s.enabled and s.sender is not null), '[]'::jsonb),
    'done', coalesce((select jsonb_agg(ukey) from dl_auto_log where status in ('success','skipped') and created_at > now() - interval '45 days' and ukey is not null), '[]'::jsonb));
end $$;

create or replace function public.dl_auto_agent_log(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare v_title text; v_ds text := payload->>'dataset'; v_st text := payload->>'status';
begin
  if not public._dl_auto_agent_ok(payload) then raise exception 'Permission denied'; end if;
  insert into dl_auto_log(dataset, status, ukey, subject, file_name, details, rows)
  values (v_ds, v_st, nullif(payload->>'ukey',''), left(payload->>'subject', 300), left(payload->>'fileName', 300), left(payload->>'details', 4000), nullif(payload->>'rows','')::int)
  on conflict (ukey) where ukey is not null do nothing;
  if coalesce((payload->>'notify')::boolean, false) then
    v_title := case v_st when 'success' then 'Auto Report uploaded' when 'missing' then 'Auto Report not received' else 'Auto Report FAILED' end;
    insert into logs ("timestamp","user",action,details)
    values ((now() at time zone 'Africa/Cairo'), 'Auto Reports', v_title || ' - ' || v_ds, left(coalesce(payload->>'details',''), 1500));
  end if;
  return jsonb_build_object('ok', true);
end $$;

alter table public.users add column if not exists disabled boolean not null default false;

create or replace function public.delete_logs_by_ids(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
declare v_ids bigint[]; n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'logs', 'canClear') then raise exception 'Permission denied'; end if;
  select coalesce(array_agg(x::bigint), '{}') into v_ids from jsonb_array_elements_text(coalesce(payload->'ids','[]'::jsonb)) x;
  if coalesce(array_length(v_ids,1),0) = 0 then return jsonb_build_object('deleted', 0); end if;
  delete from logs where id = any(v_ids);
  get diagnostics n = row_count;
  insert into logs ("timestamp","user",action,details)
  values ((now() at time zone 'Africa/Cairo'), payload->>'username', 'Delete Logs', n || ' selected log entries were deleted.');
  return jsonb_build_object('deleted', n);
end $$;

alter table public.change_log add column if not exists xid xid8 not null default pg_current_xact_id();
create index if not exists change_log_tbl_xid_idx on public.change_log (tbl, xid);

create or replace function public.delta_head2() returns bigint
language sql stable set search_path to 'public' as $$
  select pg_snapshot_xmin(pg_current_snapshot())::text::bigint
$$;

create or replace function public.delta_pull2(p_tbl text, p_since bigint) returns jsonb
language plpgsql set search_path to 'public' as $$
declare v_x xid8 := pg_snapshot_xmin(pg_current_snapshot()); v_head bigint; v_pruned bigint; v_min xid8; v_ids bigint[]; v_rows jsonb; v_del jsonb;
begin
  v_head := v_x::text::bigint;
  if p_tbl not in ('laptops','spareparts','groups','logs','usagehistory','deducthistory','downgrade','part_repairs','printers') then raise exception 'Unknown table'; end if;
  select pruned_upto into v_pruned from cl_meta where id = 1;
  select min(xid) into v_min from change_log;
  if p_since is null or p_since > v_head or (coalesce(v_pruned,0) > 0 and v_min is not null and p_since < v_min::text::bigint) then
    return jsonb_build_object('head', v_head, 'full', true);
  end if;
  select array_agg(distinct row_id) into v_ids from change_log where tbl = p_tbl and xid >= p_since::text::xid8 and xid < v_x;
  if v_ids is null then return jsonb_build_object('head', v_head, 'full', false, 'rows', '[]'::jsonb, 'deleted', '[]'::jsonb); end if;
  if array_length(v_ids,1) > 3000 then return jsonb_build_object('head', v_head, 'full', true); end if;
  execute format('select coalesce(jsonb_agg(to_jsonb(t)),''[]''::jsonb) from public.%I t where t.id = any($1)', p_tbl) using v_ids into v_rows;
  select coalesce(jsonb_agg(i),'[]'::jsonb) into v_del from unnest(v_ids) i where not exists (select 1 from jsonb_array_elements(v_rows) e where (e->>'id')::bigint = i);
  return jsonb_build_object('head', v_head, 'full', false, 'rows', v_rows, 'deleted', v_del);
end $$;

create or replace function public.dl_auto_results(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewAutoReports') then raise exception 'Permission denied'; end if;
  return jsonb_build_object('log', coalesce((select jsonb_agg(to_jsonb(l) - 'ukey') from (select * from dl_auto_log order by id desc limit 60) l), '[]'::jsonb));
end $$;
grant execute on function public.dl_auto_results(jsonb) to anon, authenticated;

alter table public.mc_prices add column if not exists replace_cost numeric;
alter table public.mc_manual add column if not exists fix_type text;

CREATE OR REPLACE FUNCTION public.mc_price_save(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_act text := trim(coalesce(payload->>'action','')); v_id bigint := nullif(payload->>'id','')::bigint; v_type text := trim(coalesce(payload->>'type','')); v_vendor numeric := coalesce(nullif(payload->>'vendor','')::numeric, 0); v_int numeric := coalesce(nullif(payload->>'internal','')::numeric, 0); v_rep numeric := nullif(payload->>'replace','')::numeric;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canEditPrices') then raise exception 'Permission denied'; end if;
  if v_type = '' then raise exception 'Item type is required'; end if;
  if v_vendor < 0 or v_int < 0 or coalesce(v_rep,0) < 0 then raise exception 'Prices cannot be negative'; end if;
  begin
    if v_id is null then
      insert into mc_prices(type, brand, model, vendor_price, internal_cost, replace_cost, notes, updated_by, action)
        values (v_type, trim(coalesce(payload->>'brand','')), trim(coalesce(payload->>'model','')), v_vendor, v_int, v_rep, nullif(trim(coalesce(payload->>'notes','')),''), payload->>'username', v_act) returning id into v_id;
    else
      update mc_prices set type = v_type, brand = trim(coalesce(payload->>'brand','')), model = trim(coalesce(payload->>'model','')), vendor_price = v_vendor, internal_cost = v_int, replace_cost = v_rep,
        notes = nullif(trim(coalesce(payload->>'notes','')),''), updated_at = now(), updated_by = payload->>'username', action = v_act where id = v_id;
      if not found then raise exception 'Item not found'; end if;
    end if;
  exception when unique_violation then raise exception 'This item (type, brand and model) already exists';
  end;
  return jsonb_build_object('id', v_id);
end $function$;

CREATE OR REPLACE FUNCTION public.mc_prices_list(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  return jsonb_build_object(
    'prices', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'type', type, 'brand', brand, 'model', model, 'vendor', vendor_price, 'internal', internal_cost, 'replace', replace_cost, 'notes', notes, 'at', updated_at, 'by', updated_by, 'action', action) order by lower(type), lower(brand), lower(model)) from mc_prices), '[]'::jsonb),
    'types', coalesce((select jsonb_agg(z.t order by z.t) from (select trim(type) as t from usagehistory where trim(coalesce(type,'')) <> '' union select trim(type) from spareparts where trim(coalesce(type,'')) <> '' union select trim(type) from mc_prices where action = '') z), '[]'::jsonb));
end $function$;

CREATE OR REPLACE FUNCTION public.mc_usage_ai()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare pid bigint; pr record;
begin
  begin
    pid := public.mc_match(new.type, new.brand, new.model, new.dest_brand, new.dest_model);
    if pid is not null then
      select * into pr from public.mc_prices where id = pid;
      insert into public.mc_costs(usage_id, price_id, vendor_price, internal_cost, priced_by, source)
        values (new.id, pid, pr.vendor_price, coalesce(pr.replace_cost, pr.internal_cost), 'auto', 'auto') on conflict (usage_id) do nothing;
    end if;
  exception when others then null;
  end;
  return new;
end $function$;

CREATE OR REPLACE FUNCTION public.mc_price_unpriced(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare d1 timestamp := coalesce(nullif(payload->>'from','')::timestamp, '1900-01-01'); n int; rem int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  with ins as (
    insert into mc_costs(usage_id, price_id, vendor_price, internal_cost, priced_by, source)
    select h.id, p.id, p.vendor_price, coalesce(p.replace_cost, p.internal_cost), payload->>'username', 'backfill'
    from usagehistory h cross join lateral (select * from mc_prices where id = mc_match(h.type, h.brand, h.model, h.dest_brand, h.dest_model)) p
    where h.date >= d1 and trim(coalesce(h.incident,'')) <> '' and not exists (select 1 from mc_costs c where c.usage_id = h.id)
    returning 1)
  select count(*) into n from ins;
  select count(*) into rem from usagehistory h where trim(coalesce(h.incident,'')) <> '' and not exists (select 1 from mc_costs c where c.usage_id = h.id);
  return jsonb_build_object('priced', n, 'remaining', rem);
end $function$;

alter table public.mc_manual add column if not exists price_id bigint;
update public.mc_prices set replace_cost = internal_cost where replace_cost is null;
update public.mc_prices set internal_cost = 0, action = '' where true;

CREATE OR REPLACE FUNCTION public.mc_manual_list(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('id', id, 'date', to_char(date,'YYYY-MM-DD"T"HH24:MI'), 'incident', incident, 'device_type', device_type, 'serial', serial, 'component', component, 'details', details, 'condition', part_condition, 'technician', technician, 'qty', qty, 'vendor', vendor_price, 'internal', internal_cost, 'fix', fix_type, 'price_id', price_id) order by date desc) from mc_manual), '[]'::jsonb);
end $function$;

CREATE OR REPLACE FUNCTION public.mc_manual_save(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id bigint := nullif(payload->>'id','')::bigint; v_d timestamp := coalesce(nullif(payload->>'date','')::timestamp, now()::timestamp); v_c text := trim(coalesce(payload->>'component','')); v_q int := greatest(coalesce(nullif(payload->>'qty','')::int, 1), 1);
        v_v numeric; v_i numeric; v_ac text := trim(coalesce(payload->>'condition','')); v_fx text := lower(trim(coalesce(payload->>'condition',''))); v_pid bigint := nullif(payload->>'price_id','')::bigint; v_old mc_manual%rowtype; v_keep boolean := false; v_p mc_prices%rowtype;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  if v_c = '' then raise exception 'Component / issue is required'; end if;
  if v_id is not null then
    select * into v_old from mc_manual where id = v_id;
    if not found then raise exception 'Record not found'; end if;
    if lower(trim(coalesce(v_old.component,''))) = lower(v_c) and lower(trim(coalesce(v_old.part_condition,''))) = v_fx and coalesce(v_old.price_id,0) = coalesce(v_pid,0) then
      v_v := v_old.vendor_price; v_i := v_old.internal_cost; v_keep := true;
    end if;
  end if;
  if not v_keep then
    if v_fx not in ('repair','replace') then raise exception 'Action must be Repair or Replace'; end if;
    v_ac := initcap(v_fx);
    if v_pid is not null then
      select * into v_p from mc_prices p where p.id = v_pid and lower(trim(p.type)) = lower(v_c);
      if not found then raise exception 'Selected price item does not match this component'; end if;
    else
      select * into v_p from mc_prices p where lower(trim(p.type)) = lower(v_c) and p.brand = '' and p.model = '' limit 1;
      if not found then raise exception 'Choose the price item (brand / model) for this component'; end if;
      v_pid := v_p.id;
    end if;
    v_v := v_p.vendor_price;
    if v_fx = 'repair' then v_i := v_p.internal_cost; else v_i := v_p.replace_cost; end if;
    if v_i is null then raise exception 'No % price is set for this item in the Price List.', v_fx; end if;
  else
    v_ac := nullif(v_ac,'');
  end if;
  if v_v < 0 or v_i < 0 then raise exception 'Prices cannot be negative'; end if;
  if v_id is null then
    insert into mc_manual(date, incident, device_type, serial, component, details, part_condition, technician, qty, vendor_price, internal_cost, created_by, fix_type, price_id)
      values (v_d, nullif(trim(coalesce(payload->>'incident','')),''), nullif(trim(coalesce(payload->>'device_type','')),''), nullif(trim(coalesce(payload->>'serial','')),''), v_c, nullif(trim(coalesce(payload->>'details','')),''),
              v_ac, nullif(trim(coalesce(payload->>'technician','')),''), v_q, v_v, v_i, payload->>'username', case when v_fx in ('repair','replace') then v_fx end, v_pid) returning id into v_id;
  else
    update mc_manual set date = v_d, incident = nullif(trim(coalesce(payload->>'incident','')),''), device_type = nullif(trim(coalesce(payload->>'device_type','')),''), serial = nullif(trim(coalesce(payload->>'serial','')),''),
      component = v_c, details = nullif(trim(coalesce(payload->>'details','')),''), part_condition = case when v_keep then v_old.part_condition else v_ac end, technician = nullif(trim(coalesce(payload->>'technician','')),''),
      qty = v_q, vendor_price = v_v, internal_cost = v_i, fix_type = case when v_keep then v_old.fix_type else v_fx end, price_id = case when v_keep then v_old.price_id else v_pid end where id = v_id;
  end if;
  return jsonb_build_object('id', v_id);
end $function$;

CREATE OR REPLACE FUNCTION public._mc_pid(p_comp text, p_dbrand text, p_dmodel text)
 RETURNS bigint
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select public.mc_match(p_comp, '', '', coalesce(nullif(trim(coalesce(p_dbrand,'')),''), split_part(trim(coalesce(p_dmodel,'')),' ',1)), p_dmodel)
$function$;

CREATE OR REPLACE FUNCTION public.mc_price_preview(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_pid bigint; v_p mc_prices%rowtype;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'visible') then raise exception 'Permission denied'; end if;
  v_pid := public._mc_pid(payload->>'component', payload->>'device_brand', payload->>'device_model');
  if v_pid is null then return jsonb_build_object('found', false); end if;
  select * into v_p from mc_prices where id = v_pid;
  return jsonb_build_object('found', true, 'id', v_p.id, 'vendor', v_p.vendor_price, 'repair', v_p.internal_cost, 'replace', v_p.replace_cost, 'label', nullif(trim(concat_ws(' ', v_p.brand, v_p.model)),''));
end $function$;

grant execute on function public.mc_price_preview(jsonb) to anon, authenticated;

CREATE OR REPLACE FUNCTION public.mc_manual_save(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_id bigint := nullif(payload->>'id','')::bigint; v_d timestamp := coalesce(nullif(payload->>'date','')::timestamp, now()::timestamp); v_c text := trim(coalesce(payload->>'component','')); v_q int := greatest(coalesce(nullif(payload->>'qty','')::int, 1), 1);
        v_v numeric; v_i numeric; v_ac text := trim(coalesce(payload->>'condition','')); v_fx text := lower(trim(coalesce(payload->>'condition',''))); v_pid bigint; v_dt text := trim(coalesce(payload->>'device_type','')); v_old mc_manual%rowtype; v_keep boolean := false; v_p mc_prices%rowtype;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'maintenanceCentre', 'canManageRecords') then raise exception 'Permission denied'; end if;
  if v_c = '' then raise exception 'Component / issue is required'; end if;
  if v_id is not null then
    select * into v_old from mc_manual where id = v_id;
    if not found then raise exception 'Record not found'; end if;
    if lower(trim(coalesce(v_old.component,''))) = lower(v_c) and lower(trim(coalesce(v_old.part_condition,''))) = v_fx and lower(trim(coalesce(v_old.device_type,''))) = lower(v_dt) then
      v_v := v_old.vendor_price; v_i := v_old.internal_cost; v_keep := true;
    end if;
  end if;
  if not v_keep then
    if v_fx not in ('repair','replace') then raise exception 'Action must be Repair or Replace'; end if;
    if v_dt = '' then raise exception 'Device model is empty. Check the serial number: it was not found in the company assets.'; end if;
    v_ac := initcap(v_fx);
    v_pid := public._mc_pid(v_c, payload->>'device_brand', coalesce(nullif(trim(coalesce(payload->>'device_model','')),''), v_dt));
    v_v := 0; v_i := 0;
    if v_pid is not null then
      select * into v_p from mc_prices where id = v_pid;
      v_v := coalesce(v_p.vendor_price, 0);
      if v_fx = 'repair' then v_i := coalesce(v_p.internal_cost, 0); else v_i := coalesce(v_p.replace_cost, 0); end if;
    end if;
  else
    v_ac := nullif(v_ac,'');
  end if;
  if v_v < 0 or v_i < 0 then raise exception 'Prices cannot be negative'; end if;
  if v_id is null then
    insert into mc_manual(date, incident, device_type, serial, component, details, part_condition, technician, qty, vendor_price, internal_cost, created_by, fix_type, price_id)
      values (v_d, nullif(trim(coalesce(payload->>'incident','')),''), nullif(v_dt,''), nullif(trim(coalesce(payload->>'serial','')),''), v_c, nullif(trim(coalesce(payload->>'details','')),''),
              v_ac, nullif(trim(coalesce(payload->>'technician','')),''), v_q, v_v, v_i, payload->>'username', case when v_fx in ('repair','replace') then v_fx end, v_pid) returning id into v_id;
  else
    update mc_manual set date = v_d, incident = nullif(trim(coalesce(payload->>'incident','')),''), device_type = nullif(v_dt,''), serial = nullif(trim(coalesce(payload->>'serial','')),''),
      component = v_c, details = nullif(trim(coalesce(payload->>'details','')),''), part_condition = case when v_keep then v_old.part_condition else v_ac end, technician = nullif(trim(coalesce(payload->>'technician','')),''),
      qty = v_q, vendor_price = v_v, internal_cost = v_i, fix_type = case when v_keep then v_old.fix_type else v_fx end, price_id = case when v_keep then v_old.price_id else v_pid end where id = v_id;
  end if;
  return jsonb_build_object('id', v_id);
end $function$;

create table if not exists public.it_ws_sets (
  username text primary key,
  sets jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.it_ws_sets enable row level security;

create or replace function public.get_it_ws(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'itWorkspace', 'visible') then raise exception 'Permission denied'; end if;
  return coalesce((select sets from it_ws_sets where username = payload->>'username'), '[]'::jsonb);
end $$;

create or replace function public.save_it_ws(payload jsonb) returns jsonb
language plpgsql security definer set search_path to 'public' as $$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'itWorkspace', 'visible') then raise exception 'Permission denied'; end if;
  if jsonb_typeof(payload->'sets') <> 'array' then raise exception 'Invalid data'; end if;
  if jsonb_array_length(payload->'sets') > 300 then raise exception 'Too many saved lists'; end if;
  if length((payload->'sets')::text) > 2000000 then raise exception 'Data too large'; end if;
  insert into it_ws_sets(username, sets, updated_at) values (payload->>'username', payload->'sets', now())
  on conflict (username) do update set sets = excluded.sets, updated_at = now();
  return jsonb_build_object('status', 'success');
end $$;

grant execute on function public.get_it_ws(jsonb) to anon, authenticated;
grant execute on function public.save_it_ws(jsonb) to anon, authenticated;

alter table public.installed_computers add column if not exists serial text, add column if not exists serial_lc text;
alter table public.installed_computers drop constraint if exists installed_computers_batch_id_name_lc_key;
drop index if exists public.installed_computers_batch_id_name_lc_key;
create unique index if not exists installed_computers_serial_uq on public.installed_computers (batch_id, serial_lc) where serial_lc is not null;
create unique index if not exists installed_computers_name_nos_uq on public.installed_computers (batch_id, name_lc) where serial_lc is null;
create index if not exists installed_computers_name_idx on public.installed_computers (batch_id, name_lc);

CREATE OR REPLACE FUNCTION public.installed_apps_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid := (payload->>'batchId')::uuid; v_n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then raise exception 'Permission denied'; end if;
  if not exists (select 1 from installed_batches where id = v_batch and active = false and uploaded_by = payload->>'username') then raise exception 'Invalid batch'; end if;
  insert into installed_app_defs(name, version)
  select distinct a->>0, coalesce(a->>1,'') from jsonb_array_elements(payload->'computers') e cross join lateral jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a where a->>0 is not null
  on conflict do nothing;
  with e as (
    select x, public._dl_good_serial(x->>'s') g, lower(trim(coalesce(x->>'s',''))) sl, lower(x->>'c') nl from jsonb_array_elements(payload->'computers') x
  ), ins as (
    insert into installed_computers(batch_id, name, name_lc, serial, serial_lc, scan_date, app_count)
    select v_batch, x->>'c', nl, case when g then trim(x->>'s') end, case when g then sl end, nullif(x->>'d','')::timestamp, jsonb_array_length(coalesce(x->'a','[]'::jsonb)) from e
    on conflict do nothing
    returning id, serial_lc, name_lc
  )
  insert into installed_app_items(computer_id, app_id)
  select ins.id, d.id
  from e join ins on ((e.g and ins.serial_lc = e.sl) or (not e.g and ins.serial_lc is null and ins.name_lc = e.nl))
  cross join lateral jsonb_array_elements(coalesce(e.x->'a','[]'::jsonb)) a
  join installed_app_defs d on d.name = a->>0 and d.version = coalesce(a->>1,'');
  get diagnostics v_n = row_count;
  return jsonb_build_object('apps', v_n);
end;
$function$;

CREATE OR REPLACE FUNCTION public.installed_apps_merge_chunk(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_batch uuid; e jsonb; v_id bigint; v_scan timestamp; v_new timestamp; v_s text; v_added int := 0; v_updated int := 0; v_skipped int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select id into v_batch from installed_batches where active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  insert into installed_app_defs(name, version)
  select distinct a->>0, coalesce(a->>1,'')
  from jsonb_array_elements(payload->'computers') c
  cross join lateral jsonb_array_elements(coalesce(c->'a','[]'::jsonb)) a
  where a->>0 is not null
  on conflict do nothing;
  for e in select * from jsonb_array_elements(payload->'computers') loop
    v_new := nullif(e->>'d','')::timestamp;
    v_s := case when public._dl_good_serial(e->>'s') then lower(trim(e->>'s')) end;
    v_id := null; v_scan := null;
    if v_s is not null then
      select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.serial_lc = v_s limit 1;
      if v_id is null then
        select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.serial_lc is null and ic.name_lc = lower(e->>'c') limit 1;
      end if;
    else
      select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.name_lc = lower(e->>'c') order by (ic.serial_lc is null) desc, ic.id limit 1;
    end if;
    if v_id is null then
      insert into installed_computers(batch_id, name, name_lc, serial, serial_lc, scan_date, app_count)
      values (v_batch, e->>'c', lower(e->>'c'), case when v_s is not null then trim(e->>'s') end, v_s, v_new, jsonb_array_length(coalesce(e->'a','[]'::jsonb)))
      returning id into v_id;
      v_added := v_added + 1;
    elsif v_scan is null or v_new is null or v_new >= v_scan then
      delete from installed_app_items where computer_id = v_id;
      update installed_computers set name = e->>'c', name_lc = lower(e->>'c'), serial = coalesce(case when v_s is not null then trim(e->>'s') end, serial), serial_lc = coalesce(v_s, serial_lc), scan_date = v_new, app_count = jsonb_array_length(coalesce(e->'a','[]'::jsonb)) where id = v_id;
      v_updated := v_updated + 1;
    else
      v_skipped := v_skipped + 1;
      continue;
    end if;
    if v_s is not null then
      delete from installed_app_items i using installed_computers c where i.computer_id = c.id and c.batch_id = v_batch and c.serial_lc is null and c.name_lc = lower(e->>'c') and c.id <> v_id;
      delete from installed_computers c where c.batch_id = v_batch and c.serial_lc is null and c.name_lc = lower(e->>'c') and c.id <> v_id;
    end if;
    insert into installed_app_items(computer_id, app_id)
    select v_id, d.id
    from jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a
    join installed_app_defs d on d.name = a->>0 and d.version = coalesce(a->>1,'');
  end loop;
  return jsonb_build_object('added', v_added, 'updated', v_updated, 'skipped', v_skipped);
end;
$function$;

CREATE OR REPLACE FUNCTION public.installed_apps_of(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare c record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'installedApps', 'visible') then raise exception 'Permission denied'; end if;
  select ic.* into c from installed_computers ic join installed_batches b on b.id = ic.batch_id and b.active where ic.id = (payload->>'computerId')::bigint;
  if not found then return jsonb_build_object('found', false); end if;
  return jsonb_build_object('found', true, 'name', c.name, 'serial', c.serial, 'scanDate', c.scan_date, 'apps', coalesce((select jsonb_agg(jsonb_build_object('n', d.name, 'v', d.version) order by lower(d.name)) from installed_app_items i join installed_app_defs d on d.id = i.app_id where i.computer_id = c.id), '[]'::jsonb));
end;
$function$;

CREATE OR REPLACE FUNCTION public.installed_computers_search(payload jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare q text := lower(trim(coalesce(payload->>'q','')));
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'installedApps', 'visible') then raise exception 'Permission denied'; end if;
  if q = '' then return '[]'::jsonb; end if;
  q := replace(replace(replace(q, '\', '\\'), '%', '\%'), '_', '\_');
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'serial', t.serial, 'scanDate', t.scan_date, 'apps', t.app_count))
    from (
      select c.id, c.name, c.serial, c.scan_date, c.app_count from installed_computers c join installed_batches b on b.id = c.batch_id and b.active
      where c.name_lc like '%' || q || '%' or c.serial_lc like '%' || q || '%'
      order by (c.name_lc = lower(trim(payload->>'q'))) desc, (c.serial_lc = lower(trim(payload->>'q'))) desc, (c.name_lc like q || '%') desc, c.name_lc limit 15
    ) t
  ), '[]'::jsonb);
end;
$function$;

do $p$
declare d text;
begin
  select pg_get_functiondef('public.dl_search(jsonb)'::regprocedure) into d;
  if d not like '%c.serial_lc like%' then
    d := replace(d, 'where (c.name_lc like ''%'' || q || ''%'')', 'where (c.name_lc like ''%'' || q || ''%'' or c.serial_lc like ''%'' || q || ''%'')');
    execute d;
  end if;
end $p$;

create table if not exists public.ar_seen (username text primary key, last_id bigint not null default 0, updated_at timestamptz not null default now());
alter table public.ar_seen enable row level security;

create or replace function public.dl_auto_results(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewAutoReports') then raise exception 'Permission denied'; end if;
  return jsonb_build_object(
    'log', coalesce((select jsonb_agg(to_jsonb(l) - 'ukey') from (select * from dl_auto_log order by id desc limit 60) l), '[]'::jsonb),
    'seen', coalesce((select last_id from ar_seen where username = payload->>'username'), 0)
  );
end $function$;

create or replace function public.dl_auto_mark_seen(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
declare v bigint := coalesce((payload->>'id')::bigint, 0);
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canViewAutoReports') then raise exception 'Permission denied'; end if;
  insert into ar_seen(username, last_id, updated_at) values (payload->>'username', v, now())
  on conflict (username) do update set last_id = greatest(ar_seen.last_id, excluded.last_id), updated_at = now();
  return jsonb_build_object('seen', (select last_id from ar_seen where username = payload->>'username'));
end $function$;

create or replace function public.notify_push_on_auto_log() returns trigger language plpgsql security definer set search_path to 'public', 'extensions' as $b$
declare lbl text; st text; bd text;
begin
  if new.status = 'skipped' then return new; end if;
  if tg_op = 'UPDATE' and new.status is not distinct from old.status then return new; end if;
  lbl := case new.dataset when 'main' then 'Main' when 'keys' then 'Keys' when 'disks' then 'Disks' when 'health' then 'Health' when 'bitlocker' then 'BitLocker' when 'installed_apps' then 'Installed Apps' when 'apps' then 'Installed Apps' else coalesce(new.dataset, 'Report') end;
  st := case new.status when 'success' then 'Uploaded' when 'failed' then 'Failed' when 'missing' then 'Not received' else new.status end;
  bd := coalesce(nullif(left(new.details, 200), ''), case when new.rows is not null then new.rows || ' rows' else null end, new.file_name, '');
  begin
    perform net.http_post(
      url := 'https://auurmvfaqkxaxowxoqkl.supabase.co/functions/v1/send-push',
      headers := jsonb_build_object('Content-Type', 'application/json', 'x-push-secret', '<PUSH_SECRET_REDACTED>'),
      body := jsonb_build_object('title', 'Auto report: ' || lbl || ' - ' || st, 'body', bd, 'tag', 'ar-' || coalesce(new.dataset, 'x'), 'perm', jsonb_build_object('section', 'deviceLookup', 'key', 'canViewAutoReports'))
    );
  exception when others then
    null;
  end;
  return new;
end
$b$;

drop trigger if exists trg_notify_push_on_auto_log on public.dl_auto_log;
create trigger trg_notify_push_on_auto_log after insert or update of status on public.dl_auto_log for each row execute function public.notify_push_on_auto_log();

alter table public.installed_computers add column if not exists app_ids integer[] not null default '{}';
drop table if exists public.installed_app_items;
drop index if exists public.installed_computers_batch_idx;

create or replace function public.installed_apps_chunk(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
declare v_batch uuid := (payload->>'batchId')::uuid; v_n bigint;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then raise exception 'Permission denied'; end if;
  if not exists (select 1 from installed_batches where id = v_batch and active = false and uploaded_by = payload->>'username') then raise exception 'Invalid batch'; end if;
  insert into installed_app_defs(name, version)
  select distinct a->>0, coalesce(a->>1,'') from jsonb_array_elements(payload->'computers') e cross join lateral jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a where a->>0 is not null
  on conflict do nothing;
  with e as (
    select x, public._dl_good_serial(x->>'s') g, lower(trim(coalesce(x->>'s',''))) sl, lower(x->>'c') nl,
      coalesce((select array_agg(distinct d.id) from jsonb_array_elements(coalesce(x->'a','[]'::jsonb)) a join installed_app_defs d on d.name = a->>0 and d.version = coalesce(a->>1,'')), '{}'::int[]) ids
    from jsonb_array_elements(payload->'computers') x
  ), ins as (
    insert into installed_computers(batch_id, name, name_lc, serial, serial_lc, scan_date, app_ids, app_count)
    select v_batch, x->>'c', nl, case when g then trim(x->>'s') end, case when g then sl end, nullif(x->>'d','')::timestamp, ids, coalesce(array_length(ids,1),0) from e
    on conflict do nothing
    returning app_count
  )
  select coalesce(sum(app_count),0) into v_n from ins;
  return jsonb_build_object('apps', v_n);
end;
$function$;

create or replace function public.installed_apps_merge_chunk(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
declare v_batch uuid; e jsonb; v_id bigint; v_scan timestamp; v_new timestamp; v_s text; v_ids int[]; v_added int := 0; v_updated int := 0; v_skipped int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select id into v_batch from installed_batches where active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  insert into installed_app_defs(name, version)
  select distinct a->>0, coalesce(a->>1,'')
  from jsonb_array_elements(payload->'computers') c
  cross join lateral jsonb_array_elements(coalesce(c->'a','[]'::jsonb)) a
  where a->>0 is not null
  on conflict do nothing;
  for e in select * from jsonb_array_elements(payload->'computers') loop
    v_new := nullif(e->>'d','')::timestamp;
    v_s := case when public._dl_good_serial(e->>'s') then lower(trim(e->>'s')) end;
    v_id := null; v_scan := null;
    select coalesce(array_agg(distinct d.id), '{}'::int[]) into v_ids from jsonb_array_elements(coalesce(e->'a','[]'::jsonb)) a join installed_app_defs d on d.name = a->>0 and d.version = coalesce(a->>1,'');
    if v_s is not null then
      select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.serial_lc = v_s limit 1;
      if v_id is null then
        select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.serial_lc is null and ic.name_lc = lower(e->>'c') limit 1;
      end if;
    else
      select ic.id, ic.scan_date into v_id, v_scan from installed_computers ic where ic.batch_id = v_batch and ic.name_lc = lower(e->>'c') order by (ic.serial_lc is null) desc, ic.id limit 1;
    end if;
    if v_id is null then
      insert into installed_computers(batch_id, name, name_lc, serial, serial_lc, scan_date, app_ids, app_count)
      values (v_batch, e->>'c', lower(e->>'c'), case when v_s is not null then trim(e->>'s') end, v_s, v_new, v_ids, coalesce(array_length(v_ids,1),0))
      returning id into v_id;
      v_added := v_added + 1;
    elsif v_scan is null or v_new is null or v_new >= v_scan then
      update installed_computers set name = e->>'c', name_lc = lower(e->>'c'), serial = coalesce(case when v_s is not null then trim(e->>'s') end, serial), serial_lc = coalesce(v_s, serial_lc), scan_date = v_new, app_ids = v_ids, app_count = coalesce(array_length(v_ids,1),0) where id = v_id;
      v_updated := v_updated + 1;
    else
      v_skipped := v_skipped + 1;
      continue;
    end if;
    if v_s is not null then
      delete from installed_computers c where c.batch_id = v_batch and c.serial_lc is null and c.name_lc = lower(e->>'c') and c.id <> v_id;
    end if;
  end loop;
  return jsonb_build_object('added', v_added, 'updated', v_updated, 'skipped', v_skipped);
end;
$function$;

create or replace function public.installed_apps_of(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
declare c record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'installedApps', 'visible') then raise exception 'Permission denied'; end if;
  select ic.* into c from installed_computers ic join installed_batches b on b.id = ic.batch_id and b.active where ic.id = (payload->>'computerId')::bigint;
  if not found then return jsonb_build_object('found', false); end if;
  return jsonb_build_object('found', true, 'name', c.name, 'serial', c.serial, 'scanDate', c.scan_date, 'apps', coalesce((select jsonb_agg(jsonb_build_object('n', d.name, 'v', d.version) order by lower(d.name)) from unnest(c.app_ids) u(aid) join installed_app_defs d on d.id = u.aid), '[]'::jsonb));
end;
$function$;

create or replace function public.installed_apps_cleanup(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
declare v_ids bigint[]; v_left int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select array_agg(c.id) into v_ids from (
    select c.id from installed_computers c join installed_batches b on b.id = c.batch_id
    where b.active = false and b.created_at < now() - interval '30 minutes' or (b.active = false and b.computers > 0)
    limit 800) c;
  if v_ids is not null then
    delete from installed_computers where id = any(v_ids);
  end if;
  select count(*) into v_left from installed_computers c join installed_batches b on b.id = c.batch_id
    where b.active = false and (b.computers > 0 or b.created_at < now() - interval '30 minutes');
  if v_left = 0 then
    delete from installed_batches where active = false and (computers > 0 or created_at < now() - interval '30 minutes');
    delete from installed_app_defs where id not in (select distinct unnest(app_ids) from installed_computers);
  end if;
  return jsonb_build_object('remaining', v_left);
end;
$function$;

create or replace function public.installed_apps_merge_finish(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $function$
declare v_batch uuid; v_c int; v_a bigint;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select id into v_batch from installed_batches where active limit 1;
  if v_batch is null then raise exception 'No report uploaded yet. Use Upload first.'; end if;
  select count(*), coalesce(sum(app_count),0) into v_c, v_a from installed_computers where batch_id = v_batch;
  update installed_batches set computers = v_c, apps = v_a, created_at = now(), uploaded_by = payload->>'username',
    file_name = coalesce(payload->>'fileName', file_name) || ' (update)' where id = v_batch;
  delete from installed_app_defs where id not in (select distinct unnest(app_ids) from installed_computers);
  return jsonb_build_object('computers', v_c, 'apps', v_a);
end;
$function$;

create or replace function public._dl_repoint(p_old text, p_new text, p_new_name text) returns void language plpgsql security definer set search_path to 'public' as $function$
begin
  if p_old is null or p_new is null or p_old = p_new then return; end if;
  update dl_keys k set name_lc = p_new from dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old
    and not exists (select 1 from dl_keys k2 where k2.batch_id = k.batch_id and k2.name_lc = p_new);
  delete from dl_keys k using dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old;
  update dl_bitlocker k set name_lc = p_new from dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old
    and not exists (select 1 from dl_bitlocker k2 where k2.batch_id = k.batch_id and k2.name_lc = p_new);
  delete from dl_bitlocker k using dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old;
  update dl_disks k set name_lc = p_new from dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old
    and not exists (select 1 from dl_disks k2 where k2.batch_id = k.batch_id and k2.name_lc = p_new);
  delete from dl_disks k using dl_batches b where b.id = k.batch_id and b.active and k.name_lc = p_old;
  update installed_computers c set name_lc = p_new, name = coalesce(p_new_name, c.name) from installed_batches ib where ib.id = c.batch_id and ib.active and c.name_lc = p_old
    and not exists (select 1 from installed_computers c2 where c2.batch_id = c.batch_id and c2.name_lc = p_new);
  delete from installed_computers c using installed_batches ib where ib.id = c.batch_id and ib.active and c.name_lc = p_old;
end $function$;

do $p$
declare d text;
begin
  d := pg_get_functiondef('public.dl_device(jsonb)'::regprocedure);
  if d like '%installed_app_items%' then
    d := replace(d, 'select ic2.id, ic2.name, ic2.scan_date into ic from', 'select ic2.id, ic2.name, ic2.scan_date, ic2.app_ids into ic from');
    d := replace(d, 'from installed_app_items i join installed_app_defs d on d.id = i.app_id where i.computer_id = ic.id;', 'from unnest(ic.app_ids) u(aid) join installed_app_defs d on d.id = u.aid;');
    execute d;
  end if;
end $p$;

drop index if exists public.dl_disks_name_idx;

create table if not exists public.upg_projects (
  id serial primary key,
  name text not null,
  created_by text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  actions text[] not null default '{}',
  devices jsonb not null default '{}'::jsonb
);
create unique index if not exists upg_projects_name_uq on public.upg_projects (lower(name));
alter table public.upg_projects enable row level security;

create or replace function public.upg_list(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'visible') then raise exception 'Permission denied'; end if;
  return coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'name', p.name, 'created_by', p.created_by, 'created_at', p.created_at, 'total', (select count(*) from jsonb_object_keys(p.devices))) order by p.created_at desc) from upg_projects p), '[]'::jsonb);
end $f$;

create or replace function public.upg_import(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_name text := trim(coalesce(payload->>'name','')); v_id int; v_actions text[]; v_old jsonb; v_res jsonb; v_new jsonb; v_dev jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  if v_name = '' then raise exception 'Project name is required'; end if;
  if jsonb_typeof(payload->'rows') is distinct from 'array' or jsonb_array_length(payload->'rows') = 0 then raise exception 'No devices to import'; end if;
  select id, actions, devices into v_id, v_actions, v_old from upg_projects where lower(name) = lower(v_name);
  if v_id is null then
    insert into upg_projects(name, created_by) values (v_name, payload->>'username') returning id, actions, devices into v_id, v_actions, v_old;
  end if;
  v_actions := v_actions || coalesce(array(select distinct trim(e->>'a') from jsonb_array_elements(payload->'rows') e where coalesce(trim(e->>'a'),'') <> '' and not (trim(e->>'a') = any(v_actions))), '{}');
  with r as (
    select ord, nullif(trim(e->>'n'),'') n, nullif(trim(e->>'s'),'') s, coalesce(trim(e->>'a'),'') a,
      case upper(trim(coalesce(e->>'w',''))) when 'WFH' then 1 when 'WFS' then 2 else 0 end w, upper(trim(coalesce(e->>'d',''))) d
    from jsonb_array_elements(payload->'rows') with ordinality t(e, ord)
  ), r1 as (
    select r.*, m.name pn, m.memory,
      coalesce(case when public._dl_good_serial(m.serial) then lower(trim(m.serial)) end, case when public._dl_good_serial(r.s) then lower(trim(r.s)) end) sl,
      exists (select 1 from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active where dd.name_lc = lower(r.n) and upper(dd.dtype) = 'SSD') pssd
    from r left join lateral (select dm.name, dm.serial, dm.memory from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active where dm.name_lc = lower(r.n) limit 1) m on true
  ), r2 as (
    select r1.*, a.id aid from r1 left join (select lower(trim(serial_number)) sl, min(id) id from assets where serial_number is not null group by 1) a on a.sl = r1.sl
  ), ok as (
    select distinct on (aid) * from r2 where aid is not null order by aid, ord
  )
  select jsonb_build_object(
    'dev', coalesce((select jsonb_object_agg(ok.aid::text, jsonb_build_array(case when ok.a = '' then -1 else array_position(v_actions, ok.a) - 1 end, ok.w, case when ok.pssd or ok.d = 'SSD' then 1 else 0 end, coalesce(round(nullif(regexp_replace(coalesce(ok.memory,''), '[^0-9.]', '', 'g'), '')::numeric)::int, 0), 0)) from ok), '{}'::jsonb),
    'un', coalesce((select jsonb_agg(jsonb_build_object('n', r2.n, 's', r2.s, 'why', case when r2.sl is null then 'Not found in PDQ report and no valid serial' else 'Serial not found in assets' end) order by r2.ord) from r2 where r2.aid is null), '[]'::jsonb),
    'rows', (select count(*) from r2)
  ) into v_res;
  v_new := v_res->'dev';
  v_dev := v_old || coalesce((select jsonb_object_agg(k, case when v_old ? k then jsonb_build_array(n->0, n->1, v_old->k->2, v_old->k->3, v_old->k->4) else n end) from jsonb_each(v_new) e(k, n)), '{}'::jsonb);
  update upg_projects set actions = v_actions, devices = v_dev, updated_at = now() where id = v_id;
  return jsonb_build_object('id', v_id, 'name', v_name, 'imported', (select count(*) from jsonb_object_keys(v_new)), 'total', (select count(*) from jsonb_object_keys(v_dev)), 'rows', v_res->'rows', 'unmatched', v_res->'un');
end $f$;

create or replace function public.upg_view(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_res jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'visible') then raise exception 'Permission denied'; end if;
  select jsonb_build_object('id', p.id, 'name', p.name, 'actions', to_jsonb(p.actions), 'kinds', p.kinds, 'created_by', p.created_by, 'created_at', p.created_at,
    'rows', coalesce((
      select jsonb_agg(jsonb_build_object('aid', x.aid, 'sn', x.sn, 'name', m.name, 'user', m.usr, 'display', m.display_name, 'os', m.os_name, 'mem', m.memory, 'scan', m.scan_date,
        'a', x.v->0, 'w', (x.v->>1)::int, 's0', (x.v->>2)::int, 'r0', (x.v->>3)::int, 'done', (x.v->>4)::int,
        'ssd', dk.ssd, 'hdd', dk.hdd, 'disks', dk.n, 'use', us.u) order by m.name nulls last, x.sn)
      from (select (e.key)::bigint aid, e.value v, a.serial_number sn, lower(trim(a.serial_number)) sl from jsonb_each(p.devices) e left join assets a on a.id = (e.key)::bigint) x
      left join lateral (select dm.name, dm.usr, dm.display_name, dm.os_name, dm.memory, dm.scan_date, dm.name_lc from dl_main dm join dl_batches b on b.id = dm.batch_id and b.active where dm.serial_lc = x.sl limit 1) m on true
      left join lateral (select bool_or(upper(dd.dtype) = 'SSD') ssd, bool_or(upper(dd.dtype) = 'HDD') hdd, count(*) n from dl_disks dd join dl_batches b on b.id = dd.batch_id and b.active where dd.name_lc = m.name_lc) dk on true
      left join lateral (select jsonb_agg(jsonb_build_object('t', u.type, 'b', u.brand, 'm', u.model, 'd', u.date, 'p', u.upgrade_plan, 'u', u.account) order by u.date) u from usagehistory u where lower(trim(u.dest_sn)) = x.sl and u.type in ('SSD','RAM')) us on true
    ), '[]'::jsonb))
  into v_res from upg_projects p where p.id = v_id;
  if v_res is null then raise exception 'Project not found'; end if;
  return v_res;
end $f$;

create or replace function public.upg_set_done(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_k text := payload->>'aid'; v_done int := case when (payload->>'done')::boolean then 1 else 0 end;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  update upg_projects set devices = jsonb_set(devices, array[v_k, '4'], to_jsonb(v_done)), updated_at = now() where id = v_id and devices ? v_k;
  return jsonb_build_object('ok', found);
end $f$;

create or replace function public.upg_remove_devices(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_n int;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  update upg_projects set devices = devices - array(select jsonb_array_elements_text(payload->'aids')), updated_at = now() where id = v_id;
  select count(*) into v_n from upg_projects p, jsonb_object_keys(p.devices) where p.id = v_id;
  return jsonb_build_object('total', v_n);
end $f$;

create or replace function public.upg_delete(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canDelete') then raise exception 'Permission denied'; end if;
  delete from upg_projects where id = (payload->>'id')::int;
  return jsonb_build_object('ok', true);
end $f$;

create or replace function public.upg_set_action(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_actions text[]; v_dev jsonb; v_acts text[]; v_idx jsonb; v_k text; v_n int := 0; v_t text;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  select actions, devices into v_actions, v_dev from upg_projects where id = v_id for update;
  if v_dev is null then raise exception 'Project not found'; end if;
  v_acts := coalesce(array(select distinct trim(x) from jsonb_array_elements_text(coalesce(payload->'acts','[]'::jsonb)) x where trim(x) <> ''), '{}');
  foreach v_t in array v_acts loop
    if not (v_t = any(v_actions)) then v_actions := v_actions || v_t; end if;
  end loop;
  select coalesce(jsonb_agg(array_position(v_actions, a) - 1 order by array_position(v_actions, a)), '[]'::jsonb) into v_idx from unnest(v_acts) a;
  for v_k in select jsonb_array_elements_text(coalesce(payload->'aids','[]'::jsonb)) loop
    if v_dev ? v_k then
      v_dev := jsonb_set(v_dev, array[v_k, '0'], case when jsonb_array_length(v_idx) = 0 then to_jsonb(-1) when jsonb_array_length(v_idx) = 1 then v_idx->0 else v_idx end);
      v_n := v_n + 1;
    end if;
  end loop;
  update upg_projects set actions = v_actions, devices = v_dev, updated_at = now() where id = v_id;
  return jsonb_build_object('ok', true, 'updated', v_n, 'actions', to_jsonb(v_actions));
end $f$;

alter table public.upg_projects add column if not exists kinds jsonb not null default '{}'::jsonb;
create or replace function public.upg_set_kind(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_a text := payload->>'action'; v_k text := payload->>'kind'; v_kinds jsonb; v_actions text[];
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  if v_k is not null and v_k not in ('replace','add_ssd','ram','os','manual') then raise exception 'Invalid kind'; end if;
  select kinds, actions into v_kinds, v_actions from upg_projects where id = v_id for update;
  if v_kinds is null then raise exception 'Project not found'; end if;
  if not (v_a = any(v_actions)) then raise exception 'Unknown requirement'; end if;
  v_kinds := case when v_k is null or v_k = '' then v_kinds - v_a else jsonb_set(v_kinds, array[v_a], to_jsonb(v_k)) end;
  update upg_projects set kinds = v_kinds, updated_at = now() where id = v_id;
  return jsonb_build_object('ok', true, 'kinds', v_kinds);
end $f$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure);
  d2 := replace(d, 'select r.*, m.name pn, m.memory,', 'select r.*, m.name pn, m.memory, lower(trim(coalesce(m.usr,''''))) pusr,');
  d2 := replace(d2, 'select dm.name, dm.serial, dm.memory from dl_main dm', 'select dm.name, dm.serial, dm.memory, dm.usr from dl_main dm');
  d2 := replace(d2, 'else 0 end, coalesce(round(nullif(regexp_replace(coalesce(ok.memory,''''), ''[^0-9.]'', '''', ''g''), '''')::numeric)::int, 0), 0))', 'else 0 end, coalesce(round(nullif(regexp_replace(coalesce(ok.memory,''''), ''[^0-9.]'', '''', ''g''), '''')::numeric)::int, 0), 0, to_jsonb(ok.pusr)))');
  d2 := replace(d2, 'jsonb_build_array(n->0, n->1, v_old->k->2, v_old->k->3, v_old->k->4)', 'jsonb_build_array(n->0, n->1, v_old->k->2, v_old->k->3, v_old->k->4, coalesce(v_old->k->5, n->5))');
  execute d2;
  d := pg_get_functiondef('public.upg_view(jsonb)'::regprocedure);
  d2 := replace(d, '''ssd'', dk.ssd,', '''u0'', x.v->>5, ''moved'', mv.j, ''ssd'', dk.ssd,');
  d2 := replace(d2, 'dk on true', 'dk on true left join (select lower(trim(dm2.usr)) u, jsonb_agg(jsonb_build_object(''n'', dm2.name, ''s'', dm2.serial, ''d'', dm2.scan_date)) j from dl_main dm2 join dl_batches b2 on b2.id = dm2.batch_id and b2.active where lower(trim(dm2.usr)) in (select nullif(e2.value->>5, '''') from jsonb_each(p.devices) e2) group by 1) mv on mv.u = x.v->>5');
  execute d2;
  d := pg_get_functiondef('public.upg_set_kind(jsonb)'::regprocedure);
  d2 := replace(d, '(''replace'',''add_ssd'',''ram'',''os'',''manual'')', '(''replace'',''add_ssd'',''ram'',''os'',''manual'',''ramos'',''pc'')');
  execute d2;
end $m$;

do $m$ declare d text; d2 text; begin d := pg_get_functiondef('public.upg_set_kind(jsonb)'::regprocedure); d2 := replace(d, '''ramos'',''pc'')', '''ramos'',''pc'',''ssdram'')'); execute d2; end $m$;

alter table public.upg_projects add column if not exists last_import jsonb;
do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure);
  d2 := replace(d, '''rows'', (select count(*) from r2)', '''dup'', coalesce((select jsonb_agg(jsonb_build_object(''n'', r2.n, ''s'', r2.s, ''why'', ''Duplicate: same device appears in another row'') order by r2.ord) from r2 where r2.aid is not null and not exists (select 1 from ok where ok.ord = r2.ord)), ''[]''::jsonb), ''rows'', (select count(*) from r2)');
  d2 := replace(d2, 'update upg_projects set actions = v_actions, devices = v_dev, updated_at = now() where id = v_id;', 'update upg_projects set actions = v_actions, devices = v_dev, updated_at = now(), last_import = jsonb_build_object(''at'', now(), ''rows'', v_res->''rows'', ''imported'', (select count(*) from jsonb_object_keys(v_new)), ''unmatched'', v_res->''un'', ''dups'', v_res->''dup'') where id = v_id;');
  d2 := replace(d2, '''unmatched'', v_res->''un'');', '''unmatched'', v_res->''un'', ''dups'', v_res->''dup'');');
  execute d2;
  d := pg_get_functiondef('public.upg_view(jsonb)'::regprocedure);
  d2 := replace(d, '''kinds'', p.kinds,', '''kinds'', p.kinds, ''last_import'', p.last_import,');
  execute d2;
end $m$;

alter table public.upg_projects add column if not exists problems jsonb not null default '[]'::jsonb;
create or replace function public.upg_remove_problem(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_n text := lower(trim(coalesce(payload->>'n','')));
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  update upg_projects set problems = coalesce((select jsonb_agg(p) from jsonb_array_elements(problems) p where lower(trim(coalesce(p->>'n',''))) <> v_n), '[]'::jsonb), updated_at = now() where id = v_id;
  return jsonb_build_object('ok', found);
end $f$;
do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure);
  d2 := replace(d, 'upper(trim(coalesce(e->>''d'',''''))) d', 'upper(trim(coalesce(e->>''d'',''''))) d, nullif(trim(e->>''u''),'''') u, nullif(trim(e->>''dn''),'''') dn, nullif(trim(e->>''m''),'''') md, nullif(trim(e->>''o''),'''') os, nullif(trim(e->>''mem''),'''') mem');
  d2 := replace(d2, '''dup'', coalesce(', '''prob'', coalesce((select jsonb_agg(jsonb_build_object(''n'', r2.n, ''s'', r2.s, ''u'', r2.u, ''dn'', r2.dn, ''m'', r2.md, ''o'', r2.os, ''mem'', r2.mem, ''w'', r2.w, ''a'', r2.a, ''d'', r2.d, ''why'', case when r2.aid is null then case when r2.sl is null then ''Serial missing or invalid, device not found in PDQ'' else ''Serial not found in assets'' end else ''Duplicate row for the same device'' end) order by r2.ord) from r2 where r2.aid is null or not exists (select 1 from ok where ok.ord = r2.ord)), ''[]''::jsonb), ''dup'', coalesce(');
  d2 := replace(d2, 'last_import = jsonb_build_object(', 'problems = coalesce((select jsonb_agg(pp) from jsonb_array_elements(problems) pp where lower(trim(coalesce(pp->>''n'',''''))) not in (select lower(trim(coalesce(e2->>''n'',''''))) from jsonb_array_elements(payload->''rows'') e2)), ''[]''::jsonb) || coalesce(v_res->''prob'', ''[]''::jsonb), last_import = jsonb_build_object(');
  execute d2;
  d := pg_get_functiondef('public.upg_view(jsonb)'::regprocedure);
  d2 := replace(d, '''kinds'', p.kinds,', '''kinds'', p.kinds, ''problems'', p.problems,');
  execute d2;
  d := pg_get_functiondef('public.upg_list(jsonb)'::regprocedure);
  d2 := replace(d, '(select count(*) from jsonb_object_keys(p.devices))', '((select count(*) from jsonb_object_keys(p.devices)) + jsonb_array_length(p.problems))');
  execute d2;
end $m$;

do $m$
declare d text; d2 text; a int; b int;
begin
  d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure);
  d2 := replace(d, 'to_jsonb(ok.pusr)))', 'to_jsonb(ok.pusr), coalesce((select jsonb_agg(dm3.name_lc) from dl_main dm3 join dl_batches b3 on b3.id = dm3.batch_id and b3.active where coalesce(ok.pusr, '''') <> '''' and split_part(dm3.name_lc, ''-'', 1) in (''l'', ''d'') and split_part(dm3.name_lc, ''-'', 2) = ok.pusr), ''[]''::jsonb)))');
  d2 := replace(d2, 'coalesce(v_old->k->5, n->5))', 'coalesce(v_old->k->5, n->5), coalesce(v_old->k->6, n->6))');
  execute d2;
  d := pg_get_functiondef('public.upg_view(jsonb)'::regprocedure);
  a := position(' left join (select lower(trim(dm2.usr)) u' in d);
  b := position(' mv on mv.u = x.v->>5' in d);
  d2 := substring(d from 1 for a - 1) || ' left join (select split_part(dm2.name_lc, ''-'', 2) u, jsonb_agg(jsonb_build_object(''n'', dm2.name, ''s'', dm2.serial, ''d'', dm2.scan_date)) j from dl_main dm2 join dl_batches b2 on b2.id = dm2.batch_id and b2.active where split_part(dm2.name_lc, ''-'', 1) in (''l'', ''d'') and split_part(dm2.name_lc, ''-'', 2) in (select nullif(e2.value->>5, '''') from jsonb_each(p.devices) e2) group by 1) mv on mv.u = x.v->>5' || substring(d from b + length(' mv on mv.u = x.v->>5'));
  d2 := replace(d2, '''u0'', x.v->>5,', '''u0'', x.v->>5, ''base'', x.v->6,');
  execute d2;
end $m$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure);
  d2 := replace(d, 'nullif(trim(e->>''u''),'''') u,', 'nullif(trim(e->>''fs''),'''') fs, nullif(trim(e->>''u''),'''') u,');
  d2 := replace(d2, 'select r.*, m.name pn, m.memory,', 'select r.*, m.name pn, m.memory, lower(trim(coalesce(m.serial,''''))) psl,');
  d2 := replace(d2, 'coalesce(case when public._dl_good_serial(m.serial) then lower(trim(m.serial)) end, case when public._dl_good_serial(r.s) then lower(trim(r.s)) end) sl', 'coalesce(case when public._dl_good_serial(r.fs) then lower(trim(r.fs)) end, case when public._dl_good_serial(m.serial) then lower(trim(m.serial)) end, case when public._dl_good_serial(r.s) then lower(trim(r.s)) end) sl');
  d2 := replace(d2, 'and split_part(dm3.name_lc, ''-'', 2) = ok.pusr), ''[]''::jsonb)))', 'and split_part(dm3.name_lc, ''-'', 2) = ok.pusr), ''[]''::jsonb), to_jsonb(case when ok.fs is not null and ok.psl <> '''' and ok.psl <> ok.sl then ok.psl else '''' end)))');
  d2 := replace(d2, 'coalesce(v_old->k->6, n->6))', 'coalesce(v_old->k->6, n->6), case when coalesce(n->>7, '''') <> '''' then n->7 else coalesce(v_old->k->7, n->7) end)');
  execute d2;
  d := pg_get_functiondef('public.upg_view(jsonb)'::regprocedure);
  d2 := replace(d, 'lower(trim(a.serial_number)) sl from jsonb_each(p.devices) e', 'coalesce(nullif(e.value->>7, ''''), lower(trim(a.serial_number))) sl from jsonb_each(p.devices) e');
  d2 := replace(d2, 'where lower(trim(u.dest_sn)) = x.sl and', 'where lower(trim(u.dest_sn)) in (x.sl, lower(trim(x.sn))) and');
  execute d2;
end $m$;

do $m$ declare d text; d2 text; begin d := pg_get_functiondef('public.upg_import(jsonb)'::regprocedure); d2 := replace(d, 'last_import = jsonb_build_object(', 'last_import = case when coalesce(payload->>''quiet'','''') = ''true'' then last_import else jsonb_build_object('); d2 := replace(d2, '''dups'', v_res->''dup'') where id = v_id;', '''dups'', v_res->''dup'') end where id = v_id;'); execute d2; end $m$;

create or replace function public.upg_set_noshow(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_id int := (payload->>'id')::int; v_dev jsonb; v_k text; v_n int := 0; v_val int := case when coalesce((payload->>'v')::boolean, true) then 2 else 0 end;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'upgradeTracker', 'canEdit') then raise exception 'Permission denied'; end if;
  select devices into v_dev from upg_projects where id = v_id for update;
  if v_dev is null then raise exception 'Project not found'; end if;
  for v_k in select jsonb_array_elements_text(coalesce(payload->'aids', '[]'::jsonb)) loop
    if v_dev ? v_k then v_dev := jsonb_set(v_dev, array[v_k, '4'], to_jsonb(v_val)); v_n := v_n + 1; end if;
  end loop;
  update upg_projects set devices = v_dev, updated_at = now() where id = v_id;
  return jsonb_build_object('ok', true, 'updated', v_n);
end $f$;

create table if not exists public.sp_followups (
  part_id bigint primary key,
  note text not null default '',
  by_user text not null default '',
  at timestamptz not null default now()
);
alter table public.sp_followups enable row level security;

create or replace function public.sp_unused_list(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_u text := payload->>'username'; v_p text := payload->>'password'; v_rows jsonb;
begin
  if not public._user_has_perm(v_u, v_p, 'spareParts', 'followUpAlerts') then return jsonb_build_object('ok', false, 'error', 'denied'); end if;
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', o.id, 'type', o.type, 'brand', o.brand, 'model', o.model, 'site', o.site, 'location', o.location,
      'qty', o.quantity, 'date', o.date, 'reserved', o.reserved_for,
      'ref', substring(o.comment from 'Ref: (\d+)'),
      'hours', round((extract(epoch from ((now() at time zone 'Africa/Cairo') - o.date)) / 3600)::numeric, 1),
      'note', f.note, 'by', f.by_user, 'at', f.at) order by o.date), '[]'::jsonb)
  into v_rows
  from spareparts o left join sp_followups f on f.part_id = o.id
  where o.comment like 'Transferred from SV Store (Ref: %' and o.quantity > 0 and o.quantity = o.initial_quantity
    and coalesce(o.location,'') !~* 'smart village store'
    and lower(coalesce(o.type,'')) !~ '(screen|keyboard|frame|touchpad|hing)';
  return jsonb_build_object('ok', true, 'rows', v_rows);
end $f$;

create or replace function public.sp_followup_set(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_u text := payload->>'username'; v_p text := payload->>'password'; v_ids bigint[]; v_note text := left(coalesce(payload->>'note',''), 500); v_n int;
begin
  if not public._user_has_perm(v_u, v_p, 'spareParts', 'followUpAlerts') then return jsonb_build_object('ok', false, 'error', 'denied'); end if;
  select array_agg(x::bigint) into v_ids from jsonb_array_elements_text(coalesce(payload->'ids','[]'::jsonb)) x;
  if v_ids is null then return jsonb_build_object('ok', false, 'error', 'no ids'); end if;
  if coalesce((payload->>'clear')::boolean, false) then
    delete from sp_followups where part_id = any(v_ids);
  else
    insert into sp_followups(part_id, note, by_user, at)
    select i, v_note, v_u, now() from unnest(v_ids) i where exists (select 1 from spareparts where id = i)
    on conflict (part_id) do update set note = excluded.note, by_user = excluded.by_user, at = now();
  end if;
  get diagnostics v_n = row_count;
  return jsonb_build_object('ok', true, 'n', v_n);
end $f$;

create or replace function public.sp_unused_push() returns void language plpgsql security definer set search_path to 'public', 'extensions' as $f$
declare v_n int; v_secret text; v_top text;
begin
  select count(*), string_agg(distinct type, ', ') into v_n, v_top
  from spareparts o
  where o.comment like 'Transferred from SV Store (Ref: %' and o.quantity > 0 and o.quantity = o.initial_quantity
    and coalesce(o.location,'') !~* 'smart village store'
    and lower(coalesce(o.type,'')) !~ '(screen|keyboard|frame|touchpad|hing)'
    and o.date <= (now() at time zone 'Africa/Cairo') - interval '24 hours'
    and not exists (select 1 from sp_followups f where f.part_id = o.id);
  if v_n = 0 then return; end if;
  select substring(prosrc from '''x-push-secret'', ''([^'']+)''') into v_secret from pg_proc where proname = 'notify_push_on_auto_log' and pronamespace = 'public'::regnamespace;
  if v_secret is null then return; end if;
  begin
    perform net.http_post(
      url := 'https://auurmvfaqkxaxowxoqkl.supabase.co/functions/v1/send-push',
      headers := jsonb_build_object('Content-Type', 'application/json', 'x-push-secret', v_secret),
      body := jsonb_build_object('title', 'Unused opened cards: ' || v_n, 'body', 'Opened cards with no use for over a day (' || coalesce(left(v_top, 120), '') || '). Open the bell to follow up.', 'tag', 'sp-unused', 'perm', jsonb_build_object('section', 'spareParts', 'key', 'followUpAlerts'))
    );
  exception when others then null;
  end;
end $f$;

select cron.unschedule('sp-unused-daily') where exists (select 1 from cron.job where jobname = 'sp-unused-daily');
select cron.schedule('sp-unused-daily', '0 7 * * *', 'select public.sp_unused_push()');

create or replace function public.dl_device_history(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare sl text; v jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  sl := lower(trim(coalesce(payload->>'serial','')));
  if length(sl) < 3 then return '[]'::jsonb; end if;
  select coalesce(jsonb_agg(to_jsonb(e) order by e.ts desc nulls last), '[]'::jsonb) into v from (
    select * from (
      select 'part_in'::text kind, u.date ts, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), '') part, u.quantity::text qty, nullif(u.incident,'') incident, nullif(u.account,'') by_user, nullif(u.change,'') note, coalesce(u.upgrade_plan,false) flag, nullif(u.source_sn,'') ref
      from usagehistory u where lower(trim(u.dest_sn)) = sl or lower(trim(u.asset)) = sl
      union all
      select 'part_out', u.date, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), ''), u.quantity::text, nullif(u.incident,''), nullif(u.account,''), nullif(u.change,''), false, nullif(u.dest_sn,'')
      from usagehistory u where lower(trim(u.source_sn)) = sl and lower(trim(coalesce(u.dest_sn,''))) <> sl
      union all
      select 'maint', m.date, m.component, nullif(m.details,''), m.qty::text, nullif(m.incident,''), coalesce(nullif(m.technician,''), nullif(m.created_by,'')), nullif(m.fix_type,''), false, nullif(m.part_condition,'')
      from mc_manual m where lower(trim(m.serial)) = sl
      union all
      select 'downgrade', d.timestamp, d.type, nullif(d.part_model,''), d.qty::text, null, nullif(d."user",''), nullif(d.reason,''), false, nullif(d.part_sn,'')
      from downgrade d where lower(trim(d.device_sn)) = sl
    ) x order by x.ts desc nulls last limit 300
  ) e;
  return v;
end $f$;

create table if not exists public.dl_vendor_esc (
  id bigserial primary key,
  serial_lc text not null,
  issue text not null default '',
  esc_date date not null,
  at timestamptz not null default now()
);
create unique index if not exists dl_vendor_esc_uq on public.dl_vendor_esc (serial_lc, esc_date, (lower(issue)));
create index if not exists dl_vendor_esc_sn on public.dl_vendor_esc (serial_lc);
alter table public.dl_vendor_esc enable row level security;

create or replace function public.dl_vendor_upload(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_add int := 0; v_in int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  with src as (
    select distinct lower(trim(r->>0)) sn, left(regexp_replace(trim(coalesce(r->>1,'')), '\s+', ' ', 'g'), 200) iss, (r->>2)::date d
    from jsonb_array_elements(coalesce(payload->'rows','[]'::jsonb)) r
    where length(trim(coalesce(r->>0,''))) >= 3 and coalesce(r->>2,'') ~ '^\d{4}-\d{2}-\d{2}$'
  ), ins as (
    insert into dl_vendor_esc(serial_lc, issue, esc_date)
    select sn, iss, d from src
    on conflict (serial_lc, esc_date, (lower(issue))) do nothing
    returning 1
  )
  select (select count(*) from src), (select count(*) from ins) into v_in, v_add;
  return jsonb_build_object('ok', true, 'received', v_in, 'added', v_add, 'ignored', v_in - v_add);
end $f$;

create or replace function public.dl_vendor_info(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare r record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select count(*) n, max(at) at, count(distinct serial_lc) devs into r from dl_vendor_esc;
  return jsonb_build_object('rows', r.n, 'devices', r.devs, 'at', r.at);
end $f$;

create or replace function public.dl_device_history(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare sl text; v jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  sl := lower(trim(coalesce(payload->>'serial','')));
  if length(sl) < 3 then return '[]'::jsonb; end if;
  select coalesce(jsonb_agg(to_jsonb(e) order by e.ts desc nulls last), '[]'::jsonb) into v from (
    select * from (
      select 'part_in'::text kind, u.date ts, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), '') part, u.quantity::text qty, nullif(u.incident,'') incident, nullif(u.account,'') by_user, nullif(u.change,'') note, coalesce(u.upgrade_plan,false) flag, nullif(u.source_sn,'') ref
      from usagehistory u where lower(trim(u.dest_sn)) = sl or lower(trim(u.asset)) = sl
      union all
      select 'part_out', u.date, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), ''), u.quantity::text, nullif(u.incident,''), nullif(u.account,''), nullif(u.change,''), false, nullif(u.dest_sn,'')
      from usagehistory u where lower(trim(u.source_sn)) = sl and lower(trim(coalesce(u.dest_sn,''))) <> sl
      union all
      select 'maint', m.date, m.component, nullif(m.details,''), m.qty::text, nullif(m.incident,''), coalesce(nullif(m.technician,''), nullif(m.created_by,'')), nullif(m.fix_type,''), false, nullif(m.part_condition,'')
      from mc_manual m where lower(trim(m.serial)) = sl
      union all
      select 'downgrade', d.timestamp, d.type, nullif(d.part_model,''), d.qty::text, null, nullif(d."user",''), nullif(d.reason,''), false, nullif(d.part_sn,'')
      from downgrade d where lower(trim(d.device_sn)) = sl
      union all
      select 'vendor', v.esc_date::timestamp, 'Vendor', nullif(v.issue,''), null, null, null, null, false, null
      from dl_vendor_esc v where v.serial_lc = sl
    ) x order by x.ts desc nulls last limit 300
  ) e;
  return v;
end $f$;

create table if not exists public.dl_issue_log (
  id bigserial primary key,
  serial_lc text not null,
  incident text not null default '',
  item text not null,
  ev_date date,
  at timestamptz not null default now()
);
create unique index if not exists dl_issue_log_uq on public.dl_issue_log (serial_lc, incident, (lower(item)));
create index if not exists dl_issue_log_sn on public.dl_issue_log (serial_lc);
alter table public.dl_issue_log enable row level security;

create or replace function public._dl_item_match(item text, utype text) returns boolean language sql immutable as $f$
  select case lower(trim(coalesce(item,'')))
    when 'hdd' then lower(coalesce(utype,'')) in ('ssd','hdd')
    when 'housing' then lower(coalesce(utype,'')) ~ '^(frame|housing)'
    when 'chargers' then lower(coalesce(utype,'')) ~ '^charger'
    when 'charger socket' then lower(coalesce(utype,'')) ~ '^charger'
    when 'power' then lower(coalesce(utype,'')) ~ '^power'
    when 'mb' then lower(coalesce(utype,'')) ~ '^(mb|motherboard|m\.b)'
    else lower(coalesce(utype,'')) = lower(trim(coalesce(item,'')))
  end
$f$;

create or replace function public.dl_issue_upload(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare v_add int := 0; v_in int := 0;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  with src as (
    select lower(trim(r->>0)) sn, coalesce(regexp_replace(trim(r->>1), '[^0-9-]', '', 'g'), '') inc, left(trim(r->>2), 40) it,
           min(case when coalesce(r->>3,'') ~ '^\d{4}-\d{2}-\d{2}$' then (r->>3)::date end) d
    from jsonb_array_elements(coalesce(payload->'rows','[]'::jsonb)) r
    where length(trim(coalesce(r->>0,''))) >= 3 and length(trim(coalesce(r->>2,''))) > 0
    group by 1, 2, 3
  ), ins as (
    insert into dl_issue_log(serial_lc, incident, item, ev_date)
    select sn, inc, it, d from src
    on conflict (serial_lc, incident, (lower(item))) do nothing
    returning 1
  )
  select (select count(*) from src), (select count(*) from ins) into v_in, v_add;
  return jsonb_build_object('ok', true, 'received', v_in, 'added', v_add, 'ignored', v_in - v_add);
end $f$;

create or replace function public.dl_issue_info(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare r record;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'canUpload') then
    raise exception 'Permission denied';
  end if;
  select count(*) n, max(at) at, count(distinct serial_lc) devs into r from dl_issue_log;
  return jsonb_build_object('rows', r.n, 'devices', r.devs, 'at', r.at);
end $f$;

create or replace function public.dl_device_history(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare sl text; v jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  sl := lower(trim(coalesce(payload->>'serial','')));
  if length(sl) < 3 then return '[]'::jsonb; end if;
  select coalesce(jsonb_agg(to_jsonb(e) order by e.ts desc nulls last), '[]'::jsonb) into v from (
    select * from (
      select 'part_in'::text kind, u.date ts, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), '') part, u.quantity::text qty, nullif(u.incident,'') incident, nullif(u.account,'') by_user, nullif(u.change,'') note, coalesce(u.upgrade_plan,false) flag, nullif(u.source_sn,'') ref
      from usagehistory u where lower(trim(u.dest_sn)) = sl or lower(trim(u.asset)) = sl
      union all
      select 'part_out', u.date, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), ''), u.quantity::text, nullif(u.incident,''), nullif(u.account,''), nullif(u.change,''), false, nullif(u.dest_sn,'')
      from usagehistory u where lower(trim(u.source_sn)) = sl and lower(trim(coalesce(u.dest_sn,''))) <> sl
      union all
      select 'maint', m.date, m.component, nullif(m.details,''), m.qty::text, nullif(m.incident,''), coalesce(nullif(m.technician,''), nullif(m.created_by,'')), nullif(m.fix_type,''), false, nullif(m.part_condition,'')
      from mc_manual m where lower(trim(m.serial)) = sl
      union all
      select 'downgrade', d.timestamp, d.type, nullif(d.part_model,''), d.qty::text, null, nullif(d."user",''), nullif(d.reason,''), false, nullif(d.part_sn,'')
      from downgrade d where lower(trim(d.device_sn)) = sl
      union all
      select 'vendor', v.esc_date::timestamp, 'Vendor', nullif(v.issue,''), null, null, null, null, false, null
      from dl_vendor_esc v where v.serial_lc = sl
      union all
      select 'issue', l.ev_date::timestamp, l.item, null, null, nullif(l.incident,''), null, null, false, null
      from dl_issue_log l where l.serial_lc = sl and not exists (
        select 1 from usagehistory u
        where (lower(trim(u.dest_sn)) = sl or lower(trim(u.asset)) = sl)
          and public._dl_item_match(l.item, u.type)
          and (l.incident = '' or nullif(trim(u.incident),'') = any(string_to_array(l.incident, '-')))
      )
    ) x order by x.ts desc nulls last limit 300
  ) e;
  return v;
end $f$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_device_history(jsonb)'::regprocedure);
  if position('''scrapped''' in d) = 0 then
    d2 := replace(d, '    ) x order by x.ts desc nulls last limit 300', '      union all
      select ''scrapped'', coalesce(lg.ts, (select min(u.date) from usagehistory u where lower(trim(u.source_sn)) = sl)), ''Scrapped'', nullif(trim(concat_ws('' '', l.brand, l.laptop_model)), ''''), null, null, lg.usr, case when lg.ts is not null then ''log'' else ''use'' end, false, null
      from laptops l left join lateral (select g.timestamp ts, g."user" usr from logs g where g.action in (''Create Laptop'', ''saveLaptop'') and position(sl in lower(g.details)) > 0 order by g.timestamp limit 1) lg on true
      where lower(trim(l.serial_number)) = sl
    ) x order by x.ts desc nulls last limit 300');
    if d2 = d then raise exception 'pattern not found'; end if;
    execute d2;
  end if;
end $m$;

create or replace function public.dl_device_history(payload jsonb) returns jsonb language plpgsql security definer set search_path to 'public' as $f$
declare sl text; v jsonb;
begin
  if not public._user_has_perm(payload->>'username', payload->>'password', 'deviceLookup', 'visible') then
    raise exception 'Permission denied';
  end if;
  sl := lower(trim(coalesce(payload->>'serial','')));
  if length(sl) < 3 then return '[]'::jsonb; end if;
  select coalesce(jsonb_agg(to_jsonb(e) order by (e.kind = 'scrapped') desc, e.ts desc nulls last), '[]'::jsonb) into v from (
    select * from (
      select 'part_in'::text kind, u.date ts, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), '') part, u.quantity::text qty, nullif(u.incident,'') incident, nullif(u.account,'') by_user, nullif(u.change,'') note, coalesce(u.upgrade_plan,false) flag, nullif(u.source_sn,'') ref
      from usagehistory u where lower(trim(u.dest_sn)) = sl or lower(trim(u.asset)) = sl
      union all
      select 'part_out', u.date, u.type, nullif(trim(concat_ws(' ', u.brand, u.model)), ''), u.quantity::text, nullif(u.incident,''), nullif(u.account,''), nullif(u.change,''), false, nullif(u.dest_sn,'')
      from usagehistory u where lower(trim(u.source_sn)) = sl and lower(trim(coalesce(u.dest_sn,''))) <> sl
      union all
      select 'maint', m.date, m.component, nullif(m.details,''), m.qty::text, nullif(m.incident,''), coalesce(nullif(m.technician,''), nullif(m.created_by,'')), nullif(m.fix_type,''), false, nullif(m.part_condition,'')
      from mc_manual m where lower(trim(m.serial)) = sl
      union all
      select 'downgrade', d.timestamp, d.type, nullif(d.part_model,''), d.qty::text, null, nullif(d."user",''), nullif(d.reason,''), false, nullif(d.part_sn,'')
      from downgrade d where lower(trim(d.device_sn)) = sl
      union all
      select 'vendor', v.esc_date::timestamp, 'Vendor', nullif(v.issue,''), null, null, null, null, false, null
      from dl_vendor_esc v where v.serial_lc = sl
      union all
      select 'issue', l.ev_date::timestamp, l.item, null, null, nullif(l.incident,''), null, null, false, null
      from dl_issue_log l where l.serial_lc = sl and lower(l.item) <> 'scrapped' and not exists (
        select 1 from usagehistory u
        where (lower(trim(u.dest_sn)) = sl or lower(trim(u.asset)) = sl)
          and public._dl_item_match(l.item, u.type)
          and (l.incident = '' or nullif(trim(u.incident),'') = any(string_to_array(l.incident, '-')))
      )
      union all
      select 'scrapped',
             coalesce(sh.d::timestamp, lg.ts, (select min(u.date) from usagehistory u where lower(trim(u.source_sn)) = sl)),
             'Scrapped', nullif(trim(concat_ws(' ', l.brand, l.laptop_model)), ''), null, null, lg.usr,
             case when sh.d is not null then 'sheet' when lg.ts is not null then 'log' else 'use' end, false, null
      from (select 1) o
      left join laptops l on lower(trim(l.serial_number)) = sl
      left join lateral (select max(i.ev_date) d from dl_issue_log i where i.serial_lc = sl and lower(i.item) = 'scrapped') sh on true
      left join lateral (select g.timestamp ts, g."user" usr from logs g where g.action in ('Create Laptop', 'saveLaptop') and position(sl in lower(g.details)) > 0 order by g.timestamp limit 1) lg on true
      where l.id is not null or exists (select 1 from dl_issue_log i where i.serial_lc = sl and lower(i.item) = 'scrapped')
    ) x order by (x.kind = 'scrapped') desc, x.ts desc nulls last limit 300
  ) e;
  return v;
end $f$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_search(jsonb)'::regprocedure);
  d2 := replace(d,
    $a$where (c.name_lc like '%' || q || '%' or c.serial_lc like '%' || q || '%')$a$,
    $b$where (c.name_lc like '%' || q || '%' or (c.serial_lc like '%' || q || '%' and not exists (select 1 from dl_main xm join dl_batches xb on xb.id = xm.batch_id and xb.active where xm.name_lc = c.name_lc and public._dl_good_serial(xm.serial) and public._dl_good_serial(c.serial) and lower(trim(xm.serial)) <> lower(trim(c.serial)))))$b$);
  if d2 <> d then execute d2; end if;
  d := pg_get_functiondef('public.dl_device(jsonb)'::regprocedure);
  d2 := replace(d,
    $a$where ic2.name_lc = nl limit 1;$a$,
    $b$where ic2.name_lc = nl and not coalesce(v_inmain and public._dl_good_serial(m.serial) and public._dl_good_serial(ic2.serial) and lower(trim(m.serial)) <> lower(trim(ic2.serial)), false) limit 1;$b$);
  if d2 <> d then execute d2; end if;
end $m$;

create or replace function public._dl_model_of(p_serial text) returns text language sql stable security definer set search_path to 'public' as $q$
  select coalesce(
    (select case when coalesce(trim(a.model),'') = '' then nullif(trim(coalesce(a.brand,'')),'')
                 when coalesce(trim(a.brand),'') <> '' and lower(trim(a.model)) not like lower(trim(a.brand)) || '%' then trim(a.brand) || ' ' || trim(a.model)
                 else trim(a.model) end
     from assets a where lower(trim(a.serial_number)) = lower(trim(p_serial)) and (coalesce(trim(a.model),'') <> '' or coalesce(trim(a.brand),'') <> '') limit 1),
    (select case when coalesce(trim(l.laptop_model),'') = '' then nullif(trim(coalesce(l.brand,'')),'')
                 when coalesce(trim(l.brand),'') <> '' and lower(trim(l.laptop_model)) not like lower(trim(l.brand)) || '%' then trim(l.brand) || ' ' || trim(l.laptop_model)
                 else trim(l.laptop_model) end
     from laptops l where lower(trim(l.serial_number)) = lower(trim(p_serial)) and (coalesce(trim(l.laptop_model),'') <> '' or coalesce(trim(l.brand),'') <> '') limit 1),
    (select nullif(trim(w.asset_description),'') from data w where lower(trim(w.serial_number)) = lower(trim(p_serial)) limit 1)
  )
$q$;

do $m$
declare d text; d2 text;
begin
  d := pg_get_functiondef('public.dl_device(jsonb)'::regprocedure);
  d2 := replace(d,
    $a$'serial', coalesce(m.serial, v_bs, case when v_hask then k.serial end), 'ou', m.ou,$a$,
    $b$'serial', coalesce(m.serial, v_bs, case when v_hask then k.serial end), 'model', public._dl_model_of(coalesce(m.serial, v_bs, case when v_hask then k.serial end)), 'ou', m.ou,$b$);
  if d2 <> d then execute d2; end if;
end $m$;

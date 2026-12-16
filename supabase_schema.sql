
create or replace function public._dl_model_of(p_serial text) returns text language sql stable security definer set search_path to 'public' as $q$
  select coalesce(
    (select nullif(trim(w.asset_description),'') from data w
      where nullif(trim(w.asset_description),'') is not null
        and exists (select 1 from unnest(string_to_array(w.serial_number, '/')) s where lower(trim(s)) = lower(trim(p_serial)))
      limit 1),
    (select case when coalesce(trim(a.model),'') = '' then nullif(trim(coalesce(a.brand,'')),'')
                 when coalesce(trim(a.brand),'') <> '' and lower(trim(a.model)) not like lower(trim(a.brand)) || '%' then trim(a.brand) || ' ' || trim(a.model)
                 else trim(a.model) end
     from assets a where lower(trim(a.serial_number)) = lower(trim(p_serial)) and (coalesce(trim(a.model),'') <> '' or coalesce(trim(a.brand),'') <> '') limit 1),
    (select case when coalesce(trim(l.laptop_model),'') = '' then nullif(trim(coalesce(l.brand,'')),'')
                 when coalesce(trim(l.brand),'') <> '' and lower(trim(l.laptop_model)) not like lower(trim(l.brand)) || '%' then trim(l.brand) || ' ' || trim(l.laptop_model)
                 else trim(l.laptop_model) end
     from laptops l where lower(trim(l.serial_number)) = lower(trim(p_serial)) and (coalesce(trim(l.laptop_model),'') <> '' or coalesce(trim(l.brand),'') <> '') limit 1)
  )
$q$;

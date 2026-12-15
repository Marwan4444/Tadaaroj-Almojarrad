-- Run in Supabase SQL Editor for the direct, no-login installation upload.
-- The app can insert public installation metadata and use narrowly scoped
-- RPCs for its display name and access flag. It cannot read rows or change
-- status/block_reason.

create table if not exists public.app_installations (
  install_id text primary key,
  display_name text not null default '',
  platform text not null,
  manufacturer text,
  model text,
  os_version text,
  app_version text,
  status text not null default 'allowed'
    check (status in ('allowed', 'blocked')),
  block_reason text,
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists app_installations_status_idx
  on public.app_installations (status);

create index if not exists app_installations_platform_idx
  on public.app_installations (platform);

create index if not exists app_installations_last_seen_idx
  on public.app_installations (last_seen_at desc);

alter table public.app_installations enable row level security;

-- Remove policies from the earlier authenticated-only setup. The current app
-- sends the public API key without a Supabase Auth session, so its role is anon.
drop policy if exists app_installations_select_own
  on public.app_installations;
drop policy if exists app_installations_insert_own
  on public.app_installations;
drop policy if exists app_installations_update_limited
  on public.app_installations;
drop policy if exists app_installations_update_timestamps
  on public.app_installations;
drop policy if exists app_installations_anon_insert
  on public.app_installations;

revoke all on table public.app_installations from anon, authenticated;
grant usage on schema public to anon;
grant insert (
  install_id,
  display_name,
  platform,
  manufacturer,
  model,
  os_version,
  app_version
)
on table public.app_installations to anon;

create policy app_installations_anon_insert
  on public.app_installations
  for insert
  to anon
  with check (
    status = 'allowed'
    and block_reason is null
    and char_length(install_id) between 20 and 64
    and platform in ('Android', 'Windows', 'Other')
  );

-- Let an installation read only its own blocked/allowed decision. This
-- SECURITY DEFINER function exposes one boolean and does not grant table read
-- access to the app's anon role.
create or replace function public.get_installation_access(p_install_id text)
returns table (is_blocked boolean)
language sql
security definer
set search_path = ''
as $function$
  select (ai.status = 'blocked') as is_blocked
  from public.app_installations as ai
  where ai.install_id = p_install_id
  limit 1;
$function$;

revoke all on function public.get_installation_access(text)
  from public, authenticated, anon;
grant execute on function public.get_installation_access(text) to anon;

-- Update only the display name for an existing installation. This lets the
-- app repair rows created by older builds with an empty name without granting
-- table UPDATE or SELECT privileges to anon.
create or replace function public.update_installation_display_name(
  p_install_id text,
  p_display_name text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $function$
declare
  affected_rows integer;
begin
  if p_install_id is null
    or char_length(p_install_id) not between 20 and 64
    or p_display_name is null
    or char_length(btrim(p_display_name)) not between 1 and 50 then
    return false;
  end if;

  update public.app_installations
  set display_name = btrim(p_display_name),
      updated_at = now()
  where install_id = p_install_id;

  get diagnostics affected_rows = row_count;
  return affected_rows = 1;
end;
$function$;

revoke all on function public.update_installation_display_name(text, text)
  from public, authenticated, anon;
grant execute on function public.update_installation_display_name(text, text)
  to anon;

notify pgrst, 'reload schema';

-- Admin queries (run in SQL Editor):
-- select install_id, display_name, platform, manufacturer, model,
--        os_version, app_version, status, first_seen_at, last_seen_at
-- from public.app_installations
-- order by last_seen_at desc;
--
-- Block one installation:
-- update public.app_installations set status = 'blocked',
--   block_reason = 'سبب الإيقاف', updated_at = now()
-- where install_id = 'UUID_التثبيت';

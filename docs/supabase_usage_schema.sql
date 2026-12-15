-- Legacy/inactive for the current app: usage-event uploads are disabled.
-- The current installation registration uses supabase_installations_schema.sql.
create table if not exists public.app_usage_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  event_name text not null check (
    event_name in (
      'app_open',
      'sap_search',
      'name_search',
      'employee_selected',
      'pdf_print_requested'
    )
  ),
  created_at timestamptz not null default now()
);

create index if not exists app_usage_events_created_at_idx
  on public.app_usage_events (created_at desc);

create index if not exists app_usage_events_user_id_idx
  on public.app_usage_events (user_id);

alter table public.app_usage_events enable row level security;

-- The app can only add its own event name and user id. It cannot read or alter
-- analytics, choose a timestamp, or write events for another user's account.
revoke all on table public.app_usage_events from anon, authenticated;
grant insert (user_id, event_name)
  on table public.app_usage_events to authenticated;

drop policy if exists app_usage_events_anon_insert
  on public.app_usage_events;

create policy app_usage_events_anon_insert
  on public.app_usage_events
  for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and (select auth.jwt() ->> 'is_anonymous') = 'true'
  );

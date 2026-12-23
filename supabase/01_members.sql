-- Step 1: the list of people allowed into Flock Tracker.
-- Safe to run while the old app is live: it only adds things.
begin;

create schema if not exists private;

create table public.app_members (
  user_id uuid primary key references auth.users (id) on delete cascade,
  is_admin boolean not null default false,
  added_at timestamptz not null default now()
);

alter table public.app_members enable row level security;
revoke all on public.app_members from anon, authenticated;
grant select on public.app_members to authenticated;

-- People can see their own membership. Only the project owner, in the Supabase
-- dashboard, can add or remove members.
create policy "read own membership" on public.app_members
  for select to authenticated using (user_id = (select auth.uid()));

create function private.is_member() returns boolean
language sql stable security definer set search_path = ''
as $$ select exists (select 1 from public.app_members where user_id = (select auth.uid())) $$;

revoke all on function private.is_member() from public;
grant usage on schema private to authenticated;
grant execute on function private.is_member() to authenticated;

commit;

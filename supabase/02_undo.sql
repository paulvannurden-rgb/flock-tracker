-- Reverses 02_lock.sql. WARNING: this reopens every record to anyone with the public key.
-- Use only if the lock breaks the app, and lock again as soon as possible.
begin;

do $$
declare t text;
begin
  for t in
    select tablename from pg_tables where schemaname = 'public' and tablename <> 'app_members'
  loop
    execute format('drop policy if exists "members only" on public.%I', t);
    execute format('alter table public.%I disable row level security', t);
    execute format('grant all on public.%I to anon', t);
  end loop;
end $$;

alter default privileges in schema public grant all on tables to anon;

commit;

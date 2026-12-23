-- Step 2: close the database to everyone except the people in app_members.
-- Run only after the new sign-in is live and both logins have been checked.
-- 02_undo.sql reverses this.
begin;

do $$
declare t text;
begin
  if not exists (select 1 from public.app_members) then
    raise exception 'app_members is empty: this would lock everyone out';
  end if;
  for t in
    select tablename from pg_tables where schemaname = 'public' and tablename <> 'app_members'
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format(
      'create policy "members only" on public.%I for all to authenticated
         using ((select private.is_member())) with check ((select private.is_member()))', t);
    execute format('revoke all on public.%I from anon', t);
  end loop;
end $$;

-- Tables added later start closed to people who are not signed in.
alter default privileges in schema public revoke all on tables from anon;

commit;

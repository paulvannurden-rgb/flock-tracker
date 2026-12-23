# Flock Tracker access

There are two logins, both ordinary Supabase accounts: a shared one for everyday use on
any number of devices, and an admin one kept as a backup. Only the admin login is shown
a password box in Settings, so nobody changes the shared password by accident. The
database only answers accounts listed in the `app_members` table. The key in
`index.html` is meant to be public and gives no access by itself once `02_lock.sql` has
run.

## Switching over

Do these in order.

1. Save a copy of all the data.
2. Run `01_members.sql`.
3. In Supabase, under Authentication, turn off new user sign-ups and add two users, shared and admin.
4. Add both as members (below).
5. Merge the new `index.html` and check that both logins get in.
6. Run `02_lock.sql`. Records stay open to the public until this step.
7. Check every screen. If something is broken, `02_undo.sql` reopens the database while it is fixed.

## Adding or removing a login

Add the user under Authentication first, then run this in the SQL editor:

```sql
insert into public.app_members (user_id, is_admin)
select id, false from auth.users where email = 'shared@example.com';  -- true for the admin
```

To remove a login, delete its user under Authentication. Its membership goes with it.

## Changing the shared password

Run this in the SQL editor when someone leaves or the password is lost. It also signs out
every device using that login, which can take up to an hour to reach a device in use.

```sql
update auth.users
set encrypted_password = extensions.crypt('new password here', extensions.gen_salt('bf'))
where email = 'shared@example.com';

delete from auth.sessions
where user_id = (select id from auth.users where email = 'shared@example.com');
```

## Adding a table

New tables need the same rule as the others:

```sql
alter table public.new_table enable row level security;
create policy "members only" on public.new_table for all to authenticated
  using ((select private.is_member())) with check ((select private.is_member()));
```

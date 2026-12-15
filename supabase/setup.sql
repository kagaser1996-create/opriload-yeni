-- Elita OptiLoad: Supabase Auth + roles setup
-- Run once in Supabase Dashboard > SQL Editor. Safe to re-run.

-- 1) Profiles table: one row per auth user, holds the app role.
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  email       text not null,
  full_name   text,
  role        text not null default 'sales' check (role in ('sales', 'logistics', 'admin')),
  created_at  timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- 2) Helper: is the caller an admin? (security definer avoids RLS recursion)
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

-- 3) Policies: users read their own row; admins read all rows and change roles.
--    No one can insert or delete rows from the browser; nobody can change their own role.
drop policy if exists "profiles_select_own_or_admin" on public.profiles;
create policy "profiles_select_own_or_admin" on public.profiles
  for select to authenticated
  using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_update_admin" on public.profiles;
create policy "profiles_update_admin" on public.profiles
  for update to authenticated
  using (public.is_admin() and id <> auth.uid())
  with check (public.is_admin() and id <> auth.uid());

-- Only the role column may be changed from the browser.
revoke update on public.profiles from authenticated, anon;
grant update (role) on public.profiles to authenticated;

-- 4) Create a profile automatically when someone signs up (always as 'sales').
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    coalesce(nullif(new.raw_user_meta_data->>'full_name', ''), split_part(new.email, '@', 1)),
    'sales'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 5) Backfill profiles for any users who signed up before this script ran.
insert into public.profiles (id, email, full_name)
select u.id, u.email, coalesce(nullif(u.raw_user_meta_data->>'full_name', ''), split_part(u.email, '@', 1))
from auth.users u
on conflict (id) do nothing;

-- 6) Make yourself the first admin AFTER you register in the app.
--    Replace the address below with your own (do not commit your real address).
-- update public.profiles set role = 'admin' where email = 'YOUR-EMAIL@example.com';

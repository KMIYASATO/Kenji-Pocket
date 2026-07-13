-- Production RLS policies for Kenji Pocket.
-- Run this in Supabase SQL Editor. It uses auth.uid() only; no service role,
-- database password, JWT secret, or private key is needed.

alter table public.profiles enable row level security;
alter table public.accounts enable row level security;
alter table public.categories enable row level security;
alter table public.movements enable row level security;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'profiles'
      and policyname = 'Users can read own profile'
  ) then
    create policy "Users can read own profile"
    on public.profiles for select
    to authenticated
    using (id = auth.uid());
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'profiles'
      and policyname = 'Users can update own profile'
  ) then
    create policy "Users can update own profile"
    on public.profiles for update
    to authenticated
    using (id = auth.uid())
    with check (id = auth.uid());
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'accounts'
      and policyname = 'Users can manage own accounts'
  ) then
    create policy "Users can manage own accounts"
    on public.accounts for all
    to authenticated
    using (user_id = auth.uid())
    with check (user_id = auth.uid());
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'categories'
      and policyname = 'Users can manage own categories'
  ) then
    create policy "Users can manage own categories"
    on public.categories for all
    to authenticated
    using (user_id = auth.uid())
    with check (user_id = auth.uid());
  end if;
end $$;

do $$
begin
  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'movements'
      and policyname = 'Users can read own movements'
  ) then
    create policy "Users can read own movements"
    on public.movements for select
    to authenticated
    using (user_id = auth.uid());
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'movements'
      and policyname = 'Users can insert own movements'
  ) then
    create policy "Users can insert own movements"
    on public.movements for insert
    to authenticated
    with check (
      user_id = auth.uid()
      and exists (
        select 1 from public.accounts
        where accounts.id = account_id
          and accounts.user_id = auth.uid()
      )
      and exists (
        select 1 from public.categories
        where categories.id = category_id
          and categories.user_id = auth.uid()
      )
    );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'movements'
      and policyname = 'Users can update own movements'
  ) then
    create policy "Users can update own movements"
    on public.movements for update
    to authenticated
    using (user_id = auth.uid())
    with check (
      user_id = auth.uid()
      and exists (
        select 1 from public.accounts
        where accounts.id = account_id
          and accounts.user_id = auth.uid()
      )
      and exists (
        select 1 from public.categories
        where categories.id = category_id
          and categories.user_id = auth.uid()
      )
    );
  end if;

  if not exists (
    select 1 from pg_policies
    where schemaname = 'public' and tablename = 'movements'
      and policyname = 'Users can delete own movements'
  ) then
    create policy "Users can delete own movements"
    on public.movements for delete
    to authenticated
    using (user_id = auth.uid());
  end if;
end $$;

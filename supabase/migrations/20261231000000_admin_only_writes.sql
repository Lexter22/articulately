-- Only people listed in public.admins can add, change or delete content.
-- Everyone can still read it.
--
-- Before this, any signed-in account could add or delete cards, and anyone
-- could create an account.
--
-- After running this, add yourself (use your admin login email):
--
--   insert into public.admins (user_id)
--   select id from auth.users where email = 'you@example.com';

begin;

create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

alter table public.admins     enable row level security;
alter table public.categories enable row level security;
alter table public.flashcards enable row level security;

-- Remove every existing rule on these tables, including any made by hand in
-- the dashboard, so no older and looser rule stays active.
do $$
declare
  rule record;
begin
  for rule in
    select policyname, tablename from pg_policies
    where schemaname = 'public'
      and tablename in ('admins', 'categories', 'flashcards')
  loop
    execute format('drop policy %I on public.%I', rule.policyname, rule.tablename);
  end loop;
end $$;

-- Admins are added from the SQL Editor only, never from the app.
revoke all on public.admins from anon, authenticated;
grant select on public.admins to authenticated;

create policy "users can see their own admin row" on public.admins
  for select to authenticated using (user_id = (select auth.uid()));

create policy "anyone can read categories" on public.categories
  for select using (true);

create policy "anyone can read flashcards" on public.flashcards
  for select using (true);

create policy "admins can manage categories" on public.categories
  for all to authenticated
  using (exists (select 1 from public.admins where user_id = (select auth.uid())))
  with check (exists (select 1 from public.admins where user_id = (select auth.uid())));

create policy "admins can manage flashcards" on public.flashcards
  for all to authenticated
  using (exists (select 1 from public.admins where user_id = (select auth.uid())))
  with check (exists (select 1 from public.admins where user_id = (select auth.uid())));

commit;

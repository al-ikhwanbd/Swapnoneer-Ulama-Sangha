-- অ্যাডমিন ব্যবস্থাপনা: public.admin_users টেবিলের user_id (uuid) কলাম থাকতে হবে।
-- Supabase SQL Editor-এ একবার সম্পূর্ণ SQL চালান।

create or replace function public.is_current_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.admin_users
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_current_admin() from public;
grant execute on function public.is_current_admin() to authenticated;

alter table public.admin_users enable row level security;

-- অ্যাডমিনরা তালিকা দেখতে পারবেন; সাধারণ ব্যবহারকারী শুধু নিজের row যাচাই করতে পারবেন।
drop policy if exists admin_users_read_self_or_admin on public.admin_users;
create policy admin_users_read_self_or_admin
on public.admin_users for select to authenticated
using (user_id = (select auth.uid()) or (select public.is_current_admin()));

-- কেবল বর্তমানে অনুমোদিত অ্যাডমিন নতুন অ্যাডমিন যোগ/বাদ দিতে পারবেন।
drop policy if exists admin_users_insert_by_admin on public.admin_users;
create policy admin_users_insert_by_admin
on public.admin_users for insert to authenticated
with check ((select public.is_current_admin()));

drop policy if exists admin_users_delete_by_admin on public.admin_users;
create policy admin_users_delete_by_admin
on public.admin_users for delete to authenticated
using (user_id <> (select auth.uid()) and (select public.is_current_admin()));

grant select, insert, delete on public.admin_users to authenticated;

-- 003_grants_and_rls.sql: LOCK 1 (grants) and LOCK 2 (row level security).

revoke all on public.user_roles, public.profiles, public.categories, public.products,
  public.product_variants, public.inventory, public.product_private
  from anon, authenticated;

grant select on public.categories, public.products, public.product_variants
  to anon, authenticated;
grant select on public.user_roles to authenticated;
grant select, update on public.profiles to authenticated;
grant insert, update, delete on public.categories, public.products,
  public.product_variants to authenticated;
grant select, insert, update, delete on public.inventory, public.product_private
  to authenticated;

alter table public.user_roles       enable row level security;
alter table public.profiles         enable row level security;
alter table public.categories       enable row level security;
alter table public.products         enable row level security;
alter table public.product_variants enable row level security;
alter table public.inventory        enable row level security;
alter table public.product_private  enable row level security;

-- user_roles: read your OWN role only. No write policies, so nobody can change roles from the app.
create policy "Read own role" on public.user_roles
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "Read own profile or admin" on public.profiles
  for select to authenticated
  using (id = (select auth.uid()) or public.is_admin());

create policy "Update own profile" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

create policy "Public reads active categories" on public.categories
  for select to anon, authenticated
  using (is_active = true);

create policy "Admins manage categories" on public.categories
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Public reads active products" on public.products
  for select to anon, authenticated
  using (is_active = true);

create policy "Admins manage products" on public.products
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Public reads active variants" on public.product_variants
  for select to anon, authenticated
  using (
    is_active = true
    and exists (
      select 1 from public.products p
      where p.id = product_variants.product_id and p.is_active = true
    )
  );

create policy "Admins manage variants" on public.product_variants
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Admins manage inventory" on public.inventory
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

create policy "Admins manage private product info" on public.product_private
  for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

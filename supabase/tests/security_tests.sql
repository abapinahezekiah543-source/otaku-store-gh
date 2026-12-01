-- security_tests.sql: run in the Supabase SQL Editor, ONE TEST PER RUN. All end in rollback.
-- Before Tests D to G: create the users customer@test.com and your admin account, then promote the admin.
-- Replace YOUR_EMAIL_HERE with your admin email.

-- TEST A: anonymous reads products. Expected: exactly 3 rows, NO "Unpublished Hoodie"
begin;
set local role anon;
select name from public.products;
rollback;

-- TEST B: anonymous reads private data. Expected: permission denied
begin;
set local role anon;
select * from public.product_private;
rollback;

-- TEST C: anonymous writes. Expected: permission denied
begin;
set local role anon;
insert into public.products (name, slug, price_pesewas, fulfilment_type)
values ('Hack', 'hack', 1, 'ready_stock');
rollback;

-- TEST D: customer tries to make themselves admin. Expected: permission denied for table user_roles
-- Run it again with this line in place of the update:
--   insert into public.user_roles (user_id, role) values (gen_random_uuid(), 'admin');
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'customer@test.com'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
update public.user_roles set role = 'admin';
rollback;

-- TEST E: customer sees only their own data. Expected: profiles_visible = 1, am_i_admin = false, products_visible = 3
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'customer@test.com'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
select count(*) as profiles_visible from public.profiles;
select public.is_admin() as am_i_admin;
select count(*) as products_visible from public.products;
rollback;

-- TEST F part 1: customer reads supplier costs. Expected: 0
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'customer@test.com'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
select count(*) from public.product_private;
rollback;

-- TEST F part 2: customer writes a product. Expected: row-level security error
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'customer@test.com'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
insert into public.products (name, slug, price_pesewas, fulfilment_type)
values ('Hack', 'hack', 1, 'ready_stock');
rollback;

-- TEST G: admin can do everything. Expected: am_i_admin = true, products_visible = 4, private_rows = 4
begin;
select set_config('request.jwt.claims',
  json_build_object('sub', (select id from auth.users where email = 'YOUR_EMAIL_HERE'),
                    'role', 'authenticated')::text, true);
set local role authenticated;
select public.is_admin() as am_i_admin;
select count(*) as products_visible from public.products;
select count(*) as private_rows from public.product_private;
rollback;

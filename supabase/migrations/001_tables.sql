-- 001_tables.sql: creates all tables. Runs once (the migrate script tracks this).
-- NOTE: the next line removes an old quick-test "products" table if one exists.
drop table if exists public.products cascade;

create table public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'customer' check (role in ('customer', 'admin'))
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  phone text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  image_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid references public.categories(id) on delete set null,
  name text not null,
  slug text not null unique,
  description text,
  price_pesewas integer not null check (price_pesewas >= 0),
  compare_at_price_pesewas integer
    check (compare_at_price_pesewas is null or compare_at_price_pesewas > price_pesewas),
  currency text not null default 'GHS',
  fulfilment_type text not null check (fulfilment_type in ('ready_stock', 'pre_order')),
  lead_time_text text,
  images text[] not null default '{}',
  is_active boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.product_variants (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  sku text unique,
  name text not null default 'Default',
  price_pesewas integer check (price_pesewas is null or price_pesewas >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.inventory (
  variant_id uuid primary key references public.product_variants(id) on delete cascade,
  on_hand integer not null default 0 check (on_hand >= 0),
  reserved integer not null default 0 check (reserved >= 0),
  reorder_threshold integer not null default 0 check (reorder_threshold >= 0),
  check (reserved <= on_hand)
);

create table public.product_private (
  product_id uuid primary key references public.products(id) on delete cascade,
  supplier_cost_pesewas integer
    check (supplier_cost_pesewas is null or supplier_cost_pesewas >= 0),
  supplier_name text,
  supplier_url text,
  internal_notes text
);

create index on public.products (category_id);
create index on public.products (is_active);
create index on public.product_variants (product_id);

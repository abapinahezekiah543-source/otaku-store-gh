-- 004_demo_seed.sql: DEMO DATA ONLY. The migrate script skips this unless --with-seed is passed.
-- The "Unpublished Hoodie" is a trap on purpose: the public must never see it.

insert into public.categories (name, slug, sort_order) values
  ('Accessories', 'accessories', 1),
  ('Phone cases', 'phone-cases', 2),
  ('Clothes', 'clothes', 3);

insert into public.products
  (category_id, name, slug, description, price_pesewas, compare_at_price_pesewas,
   fulfilment_type, lead_time_text, is_active)
select c.id, v.name, v.slug, v.description, v.price, v.compare_at,
       v.fulfilment, v.lead, v.active
from (values
  ('accessories', 'Katana Keychain',   'katana-keychain',   'Demo product.', 2500, null::int, 'ready_stock', 'Ships in 1-2 days',  true),
  ('phone-cases', 'Onigiri Phone Case','onigiri-phone-case','Demo product.', 5500, 7000,      'pre_order',   'Arrives in 2-3 weeks', true),
  ('clothes',     'Samurai Crest Tee', 'samurai-crest-tee', 'Demo product.', 9000, null::int, 'pre_order',   'Arrives in 3-4 weeks', true),
  ('clothes',     'Unpublished Hoodie','unpublished-hoodie','Draft: must stay hidden.', 22000, null::int, 'pre_order', 'Draft', false)
) as v(cat_slug, name, slug, description, price, compare_at, fulfilment, lead, active)
join public.categories c on c.slug = v.cat_slug;

insert into public.product_variants (product_id, sku, name)
select id, upper(slug) || '-DEFAULT', 'Default' from public.products;

insert into public.inventory (variant_id, on_hand, reorder_threshold)
select v.id, case when p.fulfilment_type = 'ready_stock' then 10 else 0 end, 3
from public.product_variants v
join public.products p on p.id = v.product_id;

insert into public.product_private (product_id, supplier_cost_pesewas, internal_notes)
select id, price_pesewas / 2, 'Demo supplier cost' from public.products;

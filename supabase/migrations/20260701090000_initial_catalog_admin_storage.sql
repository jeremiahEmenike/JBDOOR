-- JB DOOR SARL U - initial Supabase setup
-- Run from Supabase SQL Editor or with `supabase db push` after linking the project.

create extension if not exists "pgcrypto";

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint categories_slug_not_empty check (length(trim(slug)) > 0),
  constraint categories_sort_order_positive check (sort_order >= 0)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  category_id uuid not null references public.categories(id) on delete restrict,
  name text not null,
  slug text not null unique,
  reference text unique,
  description text,
  materials text,
  dimensions text,
  options jsonb not null default '[]'::jsonb,
  price numeric(12, 0) not null,
  stock integer not null default 0,
  lead_time text,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint products_slug_not_empty check (length(trim(slug)) > 0),
  constraint products_price_positive check (price >= 0),
  constraint products_stock_positive check (stock >= 0),
  constraint products_options_array check (jsonb_typeof(options) = 'array')
);

create table if not exists public.product_images (
  id uuid primary key default gen_random_uuid(),
  product_id uuid not null references public.products(id) on delete cascade,
  storage_path text not null,
  public_url text,
  alt text,
  is_primary boolean not null default false,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint product_images_storage_path_not_empty check (length(trim(storage_path)) > 0),
  constraint product_images_sort_order_positive check (sort_order >= 0)
);

create table if not exists public.delivery_zones (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  indicative_fee numeric(12, 0),
  requires_confirmation boolean not null default true,
  description text,
  sort_order integer not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint delivery_zones_slug_not_empty check (length(trim(slug)) > 0),
  constraint delivery_zones_fee_positive check (indicative_fee is null or indicative_fee >= 0),
  constraint delivery_zones_sort_order_positive check (sort_order >= 0)
);

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text,
  created_at timestamptz not null default now()
);

create index if not exists categories_active_sort_idx
  on public.categories (is_active, sort_order);

create index if not exists products_category_idx
  on public.products (category_id);

create index if not exists products_active_category_idx
  on public.products (is_active, category_id);

create index if not exists products_reference_idx
  on public.products (reference);

create index if not exists product_images_product_sort_idx
  on public.product_images (product_id, sort_order);

create unique index if not exists product_images_one_primary_per_product_idx
  on public.product_images (product_id)
  where is_primary;

create index if not exists delivery_zones_active_sort_idx
  on public.delivery_zones (is_active, sort_order);

drop trigger if exists set_categories_updated_at on public.categories;
create trigger set_categories_updated_at
before update on public.categories
for each row execute function public.set_updated_at();

drop trigger if exists set_products_updated_at on public.products;
create trigger set_products_updated_at
before update on public.products
for each row execute function public.set_updated_at();

drop trigger if exists set_product_images_updated_at on public.product_images;
create trigger set_product_images_updated_at
before update on public.product_images
for each row execute function public.set_updated_at();

drop trigger if exists set_delivery_zones_updated_at on public.delivery_zones;
create trigger set_delivery_zones_updated_at
before update on public.delivery_zones
for each row execute function public.set_updated_at();

create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
set search_path = public, auth
as $$
  select exists (
    select 1
    from public.admins
    where user_id = auth.uid()
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated, service_role;

alter table public.categories enable row level security;
alter table public.products enable row level security;
alter table public.product_images enable row level security;
alter table public.delivery_zones enable row level security;
alter table public.admins enable row level security;

grant usage on schema public to anon, authenticated;
grant select on public.categories, public.products, public.product_images, public.delivery_zones
  to anon, authenticated;
grant select, insert, update, delete on public.categories, public.products, public.product_images, public.delivery_zones
  to authenticated;
grant select, insert, update, delete on public.admins to authenticated;
grant all on public.categories, public.products, public.product_images, public.delivery_zones, public.admins
  to service_role;

drop policy if exists "public read active categories" on public.categories;
create policy "public read active categories"
on public.categories
for select
to anon, authenticated
using (is_active = true);

drop policy if exists "admin manage categories" on public.categories;
create policy "admin manage categories"
on public.categories
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "public read active products" on public.products;
create policy "public read active products"
on public.products
for select
to anon, authenticated
using (is_active = true);

drop policy if exists "admin manage products" on public.products;
create policy "admin manage products"
on public.products
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "public read active product images" on public.product_images;
create policy "public read active product images"
on public.product_images
for select
to anon, authenticated
using (
  exists (
    select 1
    from public.products
    where products.id = product_images.product_id
      and products.is_active = true
  )
);

drop policy if exists "admin manage product images" on public.product_images;
create policy "admin manage product images"
on public.product_images
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "public read active delivery zones" on public.delivery_zones;
create policy "public read active delivery zones"
on public.delivery_zones
for select
to anon, authenticated
using (is_active = true);

drop policy if exists "admin manage delivery zones" on public.delivery_zones;
create policy "admin manage delivery zones"
on public.delivery_zones
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

drop policy if exists "admin read admins" on public.admins;
create policy "admin read admins"
on public.admins
for select
to authenticated
using (public.is_admin());

drop policy if exists "admin manage admins" on public.admins;
create policy "admin manage admins"
on public.admins
for all
to authenticated
using (public.is_admin())
with check (public.is_admin());

insert into public.categories (name, slug, description, sort_order)
values
  ('Portes blindees', 'portes-blindees', 'Securite renforcee pour logements, bureaux et sites sensibles.', 10),
  ('Portes acoustiques', 'portes-acoustiques', 'Isolation phonique pour bureaux, hotels, logements et espaces professionnels.', 20),
  ('Portes standard', 'portes-standard', 'Gamme courante de portes modernes pour construction et renovation.', 30)
on conflict (slug) do update
set
  name = excluded.name,
  description = excluded.description,
  sort_order = excluded.sort_order,
  is_active = true;

insert into public.delivery_zones (
  name,
  slug,
  indicative_fee,
  requires_confirmation,
  description,
  sort_order
)
values
  ('Retrait boutique', 'retrait-boutique', 0, false, 'Retrait en boutique apres validation du paiement.', 10),
  ('Lome et environs', 'lome-et-environs', null, true, 'Frais variables selon le quartier, le livreur, le volume et le nombre de colis.', 20),
  ('Autres villes du Togo', 'autres-villes-togo', null, true, 'Frais a confirmer selon la destination et le transporteur.', 30),
  ('Dapaong', 'dapaong', 100000, true, 'Exemple indicatif pouvant atteindre 100 000 FCFA.', 40),
  ('Export international', 'export-international', null, true, 'Etude logistique obligatoire avec delai maritime indicatif de deux a trois mois.', 50)
on conflict (slug) do update
set
  name = excluded.name,
  indicative_fee = excluded.indicative_fee,
  requires_confirmation = excluded.requires_confirmation,
  description = excluded.description,
  sort_order = excluded.sort_order,
  is_active = true;

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'product-images',
  'product-images',
  true,
  5242880,
  array['image/webp', 'image/jpeg', 'image/png']::text[]
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "public read product images bucket" on storage.objects;
create policy "public read product images bucket"
on storage.objects
for select
to anon, authenticated
using (bucket_id = 'product-images');

drop policy if exists "admin upload product images" on storage.objects;
create policy "admin upload product images"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'product-images'
  and public.is_admin()
);

drop policy if exists "admin update product images" on storage.objects;
create policy "admin update product images"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'product-images'
  and public.is_admin()
)
with check (
  bucket_id = 'product-images'
  and public.is_admin()
);

drop policy if exists "admin delete product images" on storage.objects;
create policy "admin delete product images"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'product-images'
  and public.is_admin()
);

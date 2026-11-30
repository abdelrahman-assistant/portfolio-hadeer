-- ============================================================
-- Migration 0002: Brands table & project foreign key
-- ============================================================

-- 1. Brands table
create table if not exists public.brands (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  logo_path text not null default '',
  position integer not null default 0,
  published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 2. Indexes on brands
create index if not exists brands_position_idx on public.brands (position);
create index if not exists brands_published_idx on public.brands (published);

-- 3. Add brand_id to projects (keeps brand_group intact for backwards compatibility)
alter table public.projects
  add column if not exists brand_id uuid references public.brands(id) on delete set null;

create index if not exists projects_brand_id_idx on public.projects (brand_id);

-- 4. Row Level Security on brands
alter table public.brands enable row level security;

-- Anon and authenticated users read published brands; admins read all
drop policy if exists "brands_public_read" on public.brands;
create policy "brands_public_read"
  on public.brands for select
  to anon, authenticated
  using (published = true or public.is_admin());

-- Only admins may create brands
drop policy if exists "brands_admin_insert" on public.brands;
create policy "brands_admin_insert"
  on public.brands for insert
  to authenticated
  with check (public.is_admin());

-- Only admins may update brands
drop policy if exists "brands_admin_update" on public.brands;
create policy "brands_admin_update"
  on public.brands for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

-- Only admins may delete brands
drop policy if exists "brands_admin_delete" on public.brands;
create policy "brands_admin_delete"
  on public.brands for delete
  to authenticated
  using (public.is_admin());

-- Note: Brand logos are stored in bucket 'project-images' under 'brands/'.
-- The 'project-images' bucket already exists in 0001_init.sql with public read and admin write policies.

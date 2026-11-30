-- ============================================================
-- Hadeer Portfolio — initial schema, RLS and storage
-- Run this migration once against a fresh Supabase project.
-- ============================================================

create extension if not exists pgcrypto;

-- ============================================================
-- Tables
-- ============================================================

create table public.chapters (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]+$'),
  position integer not null default 0,
  square_number integer not null unique check (square_number between 1 and 100),
  kind text not null check (kind in ('ladder', 'snake', 'normal', 'end')),
  title text not null,
  badge_text text not null default '',
  story_html text not null default '',
  next_html text not null default '',
  target_square integer check (target_square between 1 and 100),
  published boolean not null default true,
  constraint chapters_target_not_self check (target_square is null or target_square <> square_number)
);

create table public.skills (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  name text not null,
  description text not null default '',
  position integer not null default 0
);

create table public.projects (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  title text not null,
  marker text not null default '',
  subtitle text not null default '',
  url text not null default '',
  cta_label text not null default '',
  cover_image_path text not null default '',
  result_text text not null default '',
  brand_group text,
  position integer not null default 0,
  published boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.site_settings (
  key text primary key,
  value text not null default ''
);

create table public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade
);

create index chapters_position_idx on public.chapters (position);
create index skills_chapter_position_idx on public.skills (chapter_id, position);
create index projects_chapter_position_idx on public.projects (chapter_id, position);
create index projects_published_idx on public.projects (published);

-- ============================================================
-- Admin helper
-- SECURITY DEFINER avoids recursive RLS checks on admin_users.
-- ============================================================

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.admin_users
    where user_id = auth.uid()
  );
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- ============================================================
-- RLS
-- ============================================================

alter table public.chapters enable row level security;
alter table public.skills enable row level security;
alter table public.projects enable row level security;
alter table public.site_settings enable row level security;
alter table public.admin_users enable row level security;

-- Chapters: public reads published chapters only; admins read everything.
create policy "chapters_public_read"
  on public.chapters for select
  to anon, authenticated
  using (published = true or public.is_admin());

create policy "chapters_admin_insert"
  on public.chapters for insert
  to authenticated
  with check (public.is_admin());

create policy "chapters_admin_update"
  on public.chapters for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "chapters_admin_delete"
  on public.chapters for delete
  to authenticated
  using (public.is_admin());

-- Skills: public reads skills of published chapters only.
create policy "skills_public_read"
  on public.skills for select
  to anon, authenticated
  using (
    public.is_admin()
    or exists (
      select 1 from public.chapters c
      where c.id = skills.chapter_id and c.published = true
    )
  );

create policy "skills_admin_insert"
  on public.skills for insert
  to authenticated
  with check (public.is_admin());

create policy "skills_admin_update"
  on public.skills for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "skills_admin_delete"
  on public.skills for delete
  to authenticated
  using (public.is_admin());

-- Projects: public reads published projects of published chapters only.
create policy "projects_public_read"
  on public.projects for select
  to anon, authenticated
  using (
    public.is_admin()
    or (
      published = true
      and exists (
        select 1 from public.chapters c
        where c.id = projects.chapter_id and c.published = true
      )
    )
  );

create policy "projects_admin_insert"
  on public.projects for insert
  to authenticated
  with check (public.is_admin());

create policy "projects_admin_update"
  on public.projects for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "projects_admin_delete"
  on public.projects for delete
  to authenticated
  using (public.is_admin());

-- Site settings: public content, readable by everyone; writable by admins only.
create policy "site_settings_public_read"
  on public.site_settings for select
  to anon, authenticated
  using (true);

create policy "site_settings_admin_insert"
  on public.site_settings for insert
  to authenticated
  with check (public.is_admin());

create policy "site_settings_admin_update"
  on public.site_settings for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "site_settings_admin_delete"
  on public.site_settings for delete
  to authenticated
  using (public.is_admin());

-- Admin membership: a signed-in user may read their own row so the app can
-- verify admin status. Only existing admins may write membership rows.
create policy "admin_users_self_read"
  on public.admin_users for select
  to authenticated
  using (user_id = auth.uid());

create policy "admin_users_admin_insert"
  on public.admin_users for insert
  to authenticated
  with check (public.is_admin());

create policy "admin_users_admin_update"
  on public.admin_users for update
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());

create policy "admin_users_admin_delete"
  on public.admin_users for delete
  to authenticated
  using (public.is_admin());

-- ============================================================
-- Storage buckets and policies
-- project-images: project covers (public read, admin write)
-- cv:            downloadable CV (public read, admin write)
-- ============================================================

insert into storage.buckets (id, name, public)
values
  ('project-images', 'project-images', true),
  ('cv', 'cv', true)
on conflict (id) do update set public = excluded.public;

create policy "project_images_public_read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'project-images');

create policy "project_images_admin_insert"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'project-images' and public.is_admin());

create policy "project_images_admin_update"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'project-images' and public.is_admin())
  with check (bucket_id = 'project-images' and public.is_admin());

create policy "project_images_admin_delete"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'project-images' and public.is_admin());

create policy "cv_public_read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'cv');

create policy "cv_admin_insert"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'cv' and public.is_admin());

create policy "cv_admin_update"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'cv' and public.is_admin())
  with check (bucket_id = 'cv' and public.is_admin());

create policy "cv_admin_delete"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'cv' and public.is_admin());

-- ============================================================
-- FIRST ADMIN (manual, one time)
-- 1. Create the user in Supabase Dashboard → Authentication → Users
--    (or with `supabase auth admin create-user --email ... --password ...`).
-- 2. Then run one of these in the SQL editor:
--
--    insert into public.admin_users (user_id)
--    select id from auth.users where email = 'you@example.com'
--    on conflict (user_id) do nothing;
--
--    -- or, if you already copied the user's UUID:
--    insert into public.admin_users (user_id)
--    values ('00000000-0000-0000-0000-000000000000')
--    on conflict (user_id) do nothing;
--
-- There is deliberately no public sign-up page and no self-service way to
-- become an admin.
-- ============================================================

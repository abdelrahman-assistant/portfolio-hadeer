-- ============================================================
-- Update 0005: CV link
-- Point site_settings.cv_url at the current Canva design.
-- Run once against an existing Supabase database.
-- Idempotent: safe to run multiple times.
-- (The same value can also be set from the admin panel:
--  لوحة التحكم -> الإعدادات -> رابط السيرة الذاتية)
-- ============================================================

insert into public.site_settings (key, value)
values
  ('cv_url', 'https://canva.link/o02s2t94hyko160')
on conflict (key) do update set
  value = excluded.value;

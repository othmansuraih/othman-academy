-- إضافة إعدادات الموقع العامة إلى Supabase
create table if not exists public.site_settings (
  id text primary key,
  settings jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.site_settings enable row level security;
drop policy if exists "Public can read site settings" on public.site_settings;
create policy "Public can read site settings"
on public.site_settings for select to anon, authenticated using (true);
drop policy if exists "Academy admin can insert site settings" on public.site_settings;
create policy "Academy admin can insert site settings"
on public.site_settings for insert to authenticated
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com');
drop policy if exists "Academy admin can update site settings" on public.site_settings;
create policy "Academy admin can update site settings"
on public.site_settings for update to authenticated
using (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com')
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com');

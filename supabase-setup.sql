-- أكاديمية عثمان: إعداد قاعدة البيانات والصلاحيات في Supabase
-- نفّذ هذا الملف مرة واحدة من SQL Editor في مشروع vfiznrgmelmguszftnll.

create table if not exists public.courses (
  id text primary key,
  title text not null,
  description text not null default '',
  image_url text not null default '',
  free_telegram text not null default '',
  lessons jsonb not null default '[]'::jsonb,
  quiz jsonb not null default '[]'::jsonb,
  sort_order integer not null default 0,
  updated_at timestamptz not null default now()
);

alter table public.courses enable row level security;

drop policy if exists "Public can read courses" on public.courses;
create policy "Public can read courses"
on public.courses for select
to anon, authenticated
using (true);

drop policy if exists "Academy admin can insert courses" on public.courses;
create policy "Academy admin can insert courses"
on public.courses for insert
to authenticated
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com');

drop policy if exists "Academy admin can update courses" on public.courses;
create policy "Academy admin can update courses"
on public.courses for update
to authenticated
using (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com')
with check (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com');

drop policy if exists "Academy admin can delete courses" on public.courses;
create policy "Academy admin can delete courses"
on public.courses for delete
to authenticated
using (lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com');

-- مخزن صور عام للعرض، والرفع/التعديل/الحذف محصور ببريد الإدارة.
insert into storage.buckets (id, name, public)
values ('course-images', 'course-images', true)
on conflict (id) do update set public = true;

drop policy if exists "Public can view academy course images" on storage.objects;
create policy "Public can view academy course images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'course-images');

drop policy if exists "Academy admin can upload course images" on storage.objects;
create policy "Academy admin can upload course images"
on storage.objects for insert
to authenticated
with check (
  bucket_id = 'course-images'
  and lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com'
);

drop policy if exists "Academy admin can update course images" on storage.objects;
create policy "Academy admin can update course images"
on storage.objects for update
to authenticated
using (
  bucket_id = 'course-images'
  and lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com'
)
with check (
  bucket_id = 'course-images'
  and lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com'
);

drop policy if exists "Academy admin can delete course images" on storage.objects;
create policy "Academy admin can delete course images"
on storage.objects for delete
to authenticated
using (
  bucket_id = 'course-images'
  and lower(coalesce(auth.jwt() ->> 'email', '')) = 'osuraih@gmail.com'
);

-- SOS Teacher Monitoring database setup
-- Before running: replace admin@example.com below with the exact email
-- address of the ONE administrator account you create in Supabase Auth.
-- Then run this entire script in Supabase SQL Editor.
create extension if not exists pgcrypto;
create table if not exists public.reports (
  id uuid primary key default gen_random_uuid(),
  teacher_key text not null check (teacher_key in ('kamil','suleman')),
  teacher_name text not null,
  subject text not null,
  report_date date not null,
  attendance_status text not null check (attendance_status in ('Present','Absent')),
  absence_reason text not null default '',
  sessions jsonb not null default '[]'::jsonb,
  approval_status text not null default 'Pending' check (approval_status in ('Pending','Approved','Correction Required')),
  admin_comment text not null default '',
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists reports_date_idx on public.reports(report_date desc);
create index if not exists reports_teacher_idx on public.reports(teacher_key, report_date desc);
create or replace function public.set_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;
drop trigger if exists reports_set_updated_at on public.reports;
create trigger reports_set_updated_at before update on public.reports for each row execute function public.set_updated_at();
alter table public.reports enable row level security;
drop policy if exists "authenticated users can read reports" on public.reports;
drop policy if exists "single admin can read reports" on public.reports;
drop policy if exists "authenticated users can insert reports" on public.reports;
drop policy if exists "single admin can insert reports" on public.reports;
drop policy if exists "authenticated users can update reports" on public.reports;
drop policy if exists "single admin can update reports" on public.reports;
drop policy if exists "authenticated users can delete reports" on public.reports;
drop policy if exists "single admin can delete reports" on public.reports;
create policy "single admin can read reports" on public.reports for select to authenticated using ((auth.jwt()->>'email') = 'admin@example.com');
create policy "single admin can insert reports" on public.reports for insert to authenticated with check ((auth.jwt()->>'email') = 'admin@example.com');
create policy "single admin can update reports" on public.reports for update to authenticated using ((auth.jwt()->>'email') = 'admin@example.com') with check ((auth.jwt()->>'email') = 'admin@example.com');
create policy "single admin can delete reports" on public.reports for delete to authenticated using ((auth.jwt()->>'email') = 'admin@example.com');

-- Private photo bucket; files are accessed through short-lived signed URLs.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('teaching-photos','teaching-photos',false,8388608,array['image/jpeg','image/png','image/webp'])
on conflict (id) do update set public=false, file_size_limit=8388608, allowed_mime_types=array['image/jpeg','image/png','image/webp'];
drop policy if exists "authenticated users can view teaching photos" on storage.objects;
drop policy if exists "single admin can view teaching photos" on storage.objects;
drop policy if exists "authenticated users can upload teaching photos" on storage.objects;
drop policy if exists "single admin can upload teaching photos" on storage.objects;
drop policy if exists "authenticated users can delete teaching photos" on storage.objects;
drop policy if exists "single admin can delete teaching photos" on storage.objects;
create policy "single admin can view teaching photos" on storage.objects for select to authenticated using (bucket_id='teaching-photos' and (auth.jwt()->>'email') = 'admin@example.com');
create policy "single admin can upload teaching photos" on storage.objects for insert to authenticated with check (bucket_id='teaching-photos' and (auth.jwt()->>'email') = 'admin@example.com');
create policy "single admin can delete teaching photos" on storage.objects for delete to authenticated using (bucket_id='teaching-photos' and (auth.jwt()->>'email') = 'admin@example.com');

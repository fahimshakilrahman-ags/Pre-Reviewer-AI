-- PeerReview AI: private manuscript storage foundation
-- Apply only to a new/test Supabase project first. Review before production use.

create extension if not exists pgcrypto;

create table if not exists public.manuscripts (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 500),
  research_area text,
  object_path text not null unique,
  original_filename text not null,
  mime_type text not null,
  size_bytes bigint not null check (size_bytes > 0 and size_bytes <= 52428800),
  status text not null default 'uploaded'
    check (status in ('uploaded', 'queued', 'processing', 'reviewed', 'failed', 'deleted')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint manuscript_path_belongs_to_owner
    check (object_path like owner_id::text || '/%')
);

alter table public.manuscripts enable row level security;

drop policy if exists "Owners can read their manuscripts" on public.manuscripts;
create policy "Owners can read their manuscripts"
  on public.manuscripts for select to authenticated
  using (owner_id = (select auth.uid()));

drop policy if exists "Owners can create their manuscripts" on public.manuscripts;
create policy "Owners can create their manuscripts"
  on public.manuscripts for insert to authenticated
  with check (owner_id = (select auth.uid()));

drop policy if exists "Owners can update their manuscripts" on public.manuscripts;
create policy "Owners can update their manuscripts"
  on public.manuscripts for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

drop policy if exists "Owners can delete their manuscripts" on public.manuscripts;
create policy "Owners can delete their manuscripts"
  on public.manuscripts for delete to authenticated
  using (owner_id = (select auth.uid()));

-- Private bucket: files are never publicly readable.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'manuscripts',
  'manuscripts',
  false,
  52428800,
  array[
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'text/plain',
    'text/csv',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'image/png',
    'image/jpeg',
    'image/tiff'
  ]
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

-- Object path convention: <authenticated-user-uuid>/<manuscript-uuid>/<filename>
drop policy if exists "Owners can read their manuscript objects" on storage.objects;
create policy "Owners can read their manuscript objects"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'manuscripts'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

drop policy if exists "Owners can upload their manuscript objects" on storage.objects;
create policy "Owners can upload their manuscript objects"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'manuscripts'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

drop policy if exists "Owners can update their manuscript objects" on storage.objects;
create policy "Owners can update their manuscript objects"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'manuscripts'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  )
  with check (
    bucket_id = 'manuscripts'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

drop policy if exists "Owners can delete their manuscript objects" on storage.objects;
create policy "Owners can delete their manuscript objects"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'manuscripts'
    and (storage.foldername(name))[1] = (select auth.uid()::text)
  );

-- Do not add service-role credentials to the browser. Keep AI provider keys server-side.

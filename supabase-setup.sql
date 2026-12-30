-- Motorbook family workspace setup
-- Create the single family Auth user in Supabase first, then replace AUTH_USER_UUID below.

create table if not exists public.family_access (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.family_access enable row level security;
grant select on public.family_access to authenticated;
drop policy if exists family_access_read_self on public.family_access;
create policy family_access_read_self on public.family_access
  for select to authenticated using (user_id = (select auth.uid()));

create table if not exists public.family_garage (
  id integer primary key check (id = 1),
  state jsonb not null default '{"vehicles":[],"services":[],"docs":[]}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.family_garage enable row level security;
revoke all on public.family_garage from anon;
grant select, insert, update on public.family_garage to authenticated;
drop policy if exists family_garage_read on public.family_garage;
drop policy if exists family_garage_insert on public.family_garage;
drop policy if exists family_garage_update on public.family_garage;
create policy family_garage_read on public.family_garage for select to authenticated
  using (exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));
create policy family_garage_insert on public.family_garage for insert to authenticated
  with check (id = 1 and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));
create policy family_garage_update on public.family_garage for update to authenticated
  using (exists (select 1 from public.family_access a where a.user_id = (select auth.uid())))
  with check (id = 1 and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));

insert into storage.buckets (id, name, public)
values ('family-documents', 'family-documents', false)
on conflict (id) do nothing;
drop policy if exists family_documents_read on storage.objects;
drop policy if exists family_documents_insert on storage.objects;
drop policy if exists family_documents_update on storage.objects;
drop policy if exists family_documents_delete on storage.objects;
create policy family_documents_read on storage.objects for select to authenticated
  using (bucket_id = 'family-documents' and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));
create policy family_documents_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'family-documents' and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));
create policy family_documents_update on storage.objects for update to authenticated
  using (bucket_id = 'family-documents' and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())))
  with check (bucket_id = 'family-documents' and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));
create policy family_documents_delete on storage.objects for delete to authenticated
  using (bucket_id = 'family-documents' and exists (select 1 from public.family_access a where a.user_id = (select auth.uid())));

-- After creating the Auth user, replace the UUID and run this one statement:
insert into public.family_access (user_id) values ('AUTH_USER_UUID');

-- Enable Realtime for the shared state row.
alter publication supabase_realtime add table public.family_garage;


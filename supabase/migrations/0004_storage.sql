-- LAUREX invoicing · 0004_storage.sql
-- Storage buckets + RLS policies for brand assets and generated PDFs.

-- ---------------------------------------------------------------------------
-- Buckets
-- ---------------------------------------------------------------------------
-- brand: public read (logo/sceau/signature are referenced by URL in PDFs).
-- documents: private (PDFs are served via signed URLs from the app).

insert into storage.buckets (id, name, public)
values ('brand', 'brand', true)
on conflict (id) do update set public = excluded.public;

insert into storage.buckets (id, name, public)
values ('documents', 'documents', false)
on conflict (id) do update set public = excluded.public;

-- ---------------------------------------------------------------------------
-- brand bucket policies
-- ---------------------------------------------------------------------------
drop policy if exists "brand_public_read" on storage.objects;
drop policy if exists "brand_auth_write"  on storage.objects;

create policy "brand_public_read"
  on storage.objects for select
  using (bucket_id = 'brand');

create policy "brand_auth_write"
  on storage.objects for all
  to authenticated
  using (bucket_id = 'brand')
  with check (bucket_id = 'brand');

-- ---------------------------------------------------------------------------
-- documents bucket policies (private PDFs)
-- ---------------------------------------------------------------------------
drop policy if exists "documents_auth_read"  on storage.objects;
drop policy if exists "documents_auth_write" on storage.objects;

create policy "documents_auth_read"
  on storage.objects for select
  to authenticated
  using (bucket_id = 'documents');

create policy "documents_auth_write"
  on storage.objects for all
  to authenticated
  using (bucket_id = 'documents')
  with check (bucket_id = 'documents');

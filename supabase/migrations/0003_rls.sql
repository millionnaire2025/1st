-- LAUREX invoicing · 0003_rls.sql
-- Enable Row Level Security on all application tables.
--
-- Policy model: single-tenant app for LAUREX. Any authenticated user gets
-- full CRUD; anon is denied. Service role bypasses RLS by design.
-- The document_counters table is internal and only writable by the trigger
-- functions (which run SECURITY DEFINER / as the table owner).

alter table public.clients           enable row level security;
alter table public.invoices          enable row level security;
alter table public.receipts          enable row level security;
alter table public.settings          enable row level security;
alter table public.document_counters enable row level security;

-- ---------------------------------------------------------------------------
-- clients
-- ---------------------------------------------------------------------------
drop policy if exists clients_select on public.clients;
drop policy if exists clients_insert on public.clients;
drop policy if exists clients_update on public.clients;
drop policy if exists clients_delete on public.clients;

create policy clients_select on public.clients
  for select to authenticated using (true);
create policy clients_insert on public.clients
  for insert to authenticated with check (true);
create policy clients_update on public.clients
  for update to authenticated using (true) with check (true);
create policy clients_delete on public.clients
  for delete to authenticated using (true);

-- ---------------------------------------------------------------------------
-- invoices
-- ---------------------------------------------------------------------------
drop policy if exists invoices_select on public.invoices;
drop policy if exists invoices_insert on public.invoices;
drop policy if exists invoices_update on public.invoices;
drop policy if exists invoices_delete on public.invoices;

create policy invoices_select on public.invoices
  for select to authenticated using (true);
create policy invoices_insert on public.invoices
  for insert to authenticated with check (true);
create policy invoices_update on public.invoices
  for update to authenticated using (true) with check (true);
create policy invoices_delete on public.invoices
  for delete to authenticated using (true);

-- ---------------------------------------------------------------------------
-- receipts
-- ---------------------------------------------------------------------------
drop policy if exists receipts_select on public.receipts;
drop policy if exists receipts_insert on public.receipts;
drop policy if exists receipts_update on public.receipts;
drop policy if exists receipts_delete on public.receipts;

create policy receipts_select on public.receipts
  for select to authenticated using (true);
create policy receipts_insert on public.receipts
  for insert to authenticated with check (true);
create policy receipts_update on public.receipts
  for update to authenticated using (true) with check (true);
create policy receipts_delete on public.receipts
  for delete to authenticated using (true);

-- ---------------------------------------------------------------------------
-- settings (singleton: select + update only, no insert/delete)
-- ---------------------------------------------------------------------------
drop policy if exists settings_select on public.settings;
drop policy if exists settings_update on public.settings;

create policy settings_select on public.settings
  for select to authenticated using (true);
create policy settings_update on public.settings
  for update to authenticated using (id = 1) with check (id = 1);

-- ---------------------------------------------------------------------------
-- document_counters: no direct access for authenticated users. The BEFORE
-- INSERT triggers touch this table via SECURITY DEFINER functions.
-- ---------------------------------------------------------------------------
-- (no policies = deny all for non-service-role)

-- Grant execute on the allocator so it is callable from triggers running as
-- the invoking user if they ever bypass SECURITY DEFINER.
grant execute on function public.allocate_document_number(text, integer) to authenticated;

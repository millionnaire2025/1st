-- LAUREX invoicing · 0001_schema.sql
-- Tables, constraints, indexes. No RLS yet (see 0003_rls.sql).

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------------
-- clients
-- ---------------------------------------------------------------------------
create table if not exists public.clients (
  id              uuid primary key default gen_random_uuid(),
  nom             text not null check (length(trim(nom)) > 0),
  type            text not null check (type in ('particulier', 'institutionnel')),
  email           text,
  telephone       text,
  adresse         text,
  nif_institution text,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now(),
  constraint clients_nif_required_for_institutionnel
    check (type <> 'institutionnel' or (nif_institution is not null and length(trim(nif_institution)) > 0))
);

create index if not exists clients_nom_idx on public.clients using btree (lower(nom));
create index if not exists clients_type_idx on public.clients (type);

-- ---------------------------------------------------------------------------
-- invoices (pro forma)
-- ---------------------------------------------------------------------------
create table if not exists public.invoices (
  id                uuid primary key default gen_random_uuid(),
  numero            text not null unique,
  client_id         uuid not null references public.clients(id) on delete restrict,
  date_emission     date not null default current_date,
  date_validite     date not null,
  devise            text not null check (devise in ('HTG', 'USD')),
  taux_change       numeric(10, 4) not null check (taux_change > 0),
  lignes            jsonb not null default '[]'::jsonb
                    check (jsonb_typeof(lignes) = 'array' and jsonb_array_length(lignes) > 0),
  sous_total        numeric(14, 2) not null check (sous_total >= 0),
  remise            numeric(14, 2) not null default 0 check (remise >= 0),
  total             numeric(14, 2) not null check (total >= 0),
  statut            text not null default 'brouillon'
                    check (statut in ('brouillon', 'envoye', 'paye', 'expire')),
  conditions_paiement text,
  notes             text,
  pdf_url           text,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now(),
  constraint invoices_date_validite_ok check (date_validite >= date_emission),
  constraint invoices_total_consistent check (total = sous_total - remise)
);

create index if not exists invoices_client_idx on public.invoices (client_id);
create index if not exists invoices_date_emission_idx on public.invoices (date_emission desc);
create index if not exists invoices_statut_idx on public.invoices (statut);
create index if not exists invoices_devise_idx on public.invoices (devise);

-- ---------------------------------------------------------------------------
-- receipts
-- ---------------------------------------------------------------------------
create table if not exists public.receipts (
  id                    uuid primary key default gen_random_uuid(),
  numero                text not null unique,
  invoice_id            uuid references public.invoices(id) on delete set null,
  client_id             uuid not null references public.clients(id) on delete restrict,
  date                  date not null default current_date,
  montant               numeric(14, 2) not null check (montant > 0),
  devise                text not null check (devise in ('HTG', 'USD')),
  mode_paiement         text not null
                        check (mode_paiement in (
                          'MonCash', 'NatCash', 'Zelle', 'PayPal',
                          'BNC', 'Unibank', 'cheque', 'especes'
                        )),
  reference_transaction text,
  notes                 text,
  pdf_url               text,
  created_at            timestamptz not null default now(),
  updated_at            timestamptz not null default now()
);

create index if not exists receipts_client_idx on public.receipts (client_id);
create index if not exists receipts_invoice_idx on public.receipts (invoice_id);
create index if not exists receipts_date_idx on public.receipts (date desc);
create index if not exists receipts_mode_idx on public.receipts (mode_paiement);

-- ---------------------------------------------------------------------------
-- settings (singleton row, id = 1)
-- ---------------------------------------------------------------------------
create table if not exists public.settings (
  id                    smallint primary key check (id = 1) default 1,
  sceau_url             text,
  signature_url         text,
  logo_url              text,
  taux_change_defaut    numeric(10, 4) not null default 140 check (taux_change_defaut > 0),
  coordonnees_bancaires jsonb not null default jsonb_build_object(
    'bnc_usd', '3341000970',
    'bnc_htg', '3340001569',
    'unibank_epargne_usd', '102 2016 2410 8531',
    'unibank_epargne_htg', '102 2015 2410 8518',
    'cheques_ordre', 'LAUREX'
  ),
  infos_legales         jsonb not null default jsonb_build_object(
    'raison_sociale', 'LAUREX',
    'adresse', 'Port-au-Prince, Haïti',
    'nif', '000-849-814-8',
    'mci', '140 Reg. 79',
    'patente', '5507055410',
    'email', 'laurexads@gmail.com',
    'directrice', 'Yvemania St Joy, Directrice Exécutive'
  ),
  updated_at            timestamptz not null default now()
);

insert into public.settings (id) values (1) on conflict do nothing;

-- ---------------------------------------------------------------------------
-- updated_at trigger
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists trg_clients_updated_at on public.clients;
create trigger trg_clients_updated_at
  before update on public.clients
  for each row execute function public.set_updated_at();

drop trigger if exists trg_invoices_updated_at on public.invoices;
create trigger trg_invoices_updated_at
  before update on public.invoices
  for each row execute function public.set_updated_at();

drop trigger if exists trg_receipts_updated_at on public.receipts;
create trigger trg_receipts_updated_at
  before update on public.receipts
  for each row execute function public.set_updated_at();

drop trigger if exists trg_settings_updated_at on public.settings;
create trigger trg_settings_updated_at
  before update on public.settings
  for each row execute function public.set_updated_at();

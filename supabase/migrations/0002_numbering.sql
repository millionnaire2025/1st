-- LAUREX invoicing · 0002_numbering.sql
-- Gapless, sequential, per-year document numbering for invoices and receipts.
--
-- Guarantees:
--   - unique numero per document (enforced by UNIQUE constraint + trigger)
--   - sequential per (type, year): PF-2026-0001, PF-2026-0002, ...
--   - no gaps: the counter is incremented in the same transaction that inserts
--     the row; a rollback reverts the counter (MVCC). Concurrent inserts wait
--     on the row lock of document_counters, serializing allocations.

create table if not exists public.document_counters (
  type  text    not null check (type in ('PF', 'RC')),
  year  integer not null check (year between 2000 and 2999),
  value integer not null default 0 check (value >= 0),
  primary key (type, year)
);

create or replace function public.allocate_document_number(p_type text, p_year integer)
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_next integer;
begin
  if p_type not in ('PF', 'RC') then
    raise exception 'unknown document type: %', p_type;
  end if;

  insert into public.document_counters(type, year, value)
  values (p_type, p_year, 1)
  on conflict (type, year)
    do update set value = public.document_counters.value + 1
  returning value into v_next;

  return v_next;
end;
$$;

-- ---------------------------------------------------------------------------
-- BEFORE INSERT triggers assign numero atomically
-- ---------------------------------------------------------------------------
create or replace function public.assign_invoice_numero()
returns trigger
language plpgsql
as $$
declare
  v_year integer := extract(year from coalesce(new.date_emission, current_date))::integer;
  v_next integer;
begin
  if new.numero is not null and length(trim(new.numero)) > 0 then
    return new;
  end if;
  v_next := public.allocate_document_number('PF', v_year);
  new.numero := format('PF-%s-%s', v_year, lpad(v_next::text, 4, '0'));
  return new;
end;
$$;

create or replace function public.assign_receipt_numero()
returns trigger
language plpgsql
as $$
declare
  v_year integer := extract(year from coalesce(new.date, current_date))::integer;
  v_next integer;
begin
  if new.numero is not null and length(trim(new.numero)) > 0 then
    return new;
  end if;
  v_next := public.allocate_document_number('RC', v_year);
  new.numero := format('RC-%s-%s', v_year, lpad(v_next::text, 4, '0'));
  return new;
end;
$$;

drop trigger if exists trg_invoices_assign_numero on public.invoices;
create trigger trg_invoices_assign_numero
  before insert on public.invoices
  for each row execute function public.assign_invoice_numero();

drop trigger if exists trg_receipts_assign_numero on public.receipts;
create trigger trg_receipts_assign_numero
  before insert on public.receipts
  for each row execute function public.assign_receipt_numero();

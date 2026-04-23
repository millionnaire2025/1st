# Supabase setup

The application expects a Supabase Postgres project with the schema, policies
and storage buckets defined under `supabase/migrations/`. Apply them once, in
order, before running the app.

## Applying migrations

Two options.

### 1. Supabase Dashboard (SQL Editor)

For each file under `supabase/migrations/` (in numeric order), paste the
contents into the SQL editor and run it:

1. `0001_schema.sql` — tables, constraints, indexes, `settings` seed row, `updated_at` triggers.
2. `0002_numbering.sql` — `document_counters` + `allocate_document_number` + insert triggers.
3. `0003_rls.sql` — enable RLS, create policies for authenticated users.
4. `0004_storage.sql` — create `brand` (public) and `documents` (private) buckets + policies.

### 2. Supabase CLI

```bash
supabase link --project-ref YOUR-PROJECT-REF
supabase db push
```

## Environment variables

Copy `.env.example` to `.env.local` at the repo root and fill in:

- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY` (server-only; never exposed to the browser)

## Data model summary

| Table               | Purpose                                        |
| ------------------- | ---------------------------------------------- |
| `clients`           | Particuliers et institutions facturés.         |
| `invoices`          | Factures pro forma avec lignes jsonb.          |
| `receipts`          | Reçus de paiement, liés ou non à une facture.  |
| `settings`          | Row unique (id=1) : sceau, signature, logo, taux, coordonnées bancaires, infos légales. |
| `document_counters` | Compteurs `(type, year) -> value` pour numérotation séquentielle sans trou. |

## Numbering

Numbers are assigned by `BEFORE INSERT` triggers that call
`allocate_document_number(type, year)`. The counter is incremented inside the
same transaction as the row insert, so a rollback reverts the counter. This
guarantees:

- **unique** — `numero` has a `UNIQUE` constraint.
- **sequential per year** — `PF-2026-0001`, `PF-2026-0002`, ...
- **no gaps** — concurrent inserts serialize on the counter row lock; aborted
  inserts release the allocation.

To reserve a different starting point (e.g. continuing from an existing paper
ledger), update `document_counters.value` directly:

```sql
insert into document_counters (type, year, value)
values ('PF', 2026, 42)
on conflict (type, year) do update set value = excluded.value;
```

## Storage buckets

- `brand` (public) — logo, sceau, signature PNG. Referenced by direct URL in PDFs.
- `documents` (private) — generated invoice and receipt PDFs. Served via signed URLs from the app.

## Row Level Security

All tables have RLS enabled. Policies allow full CRUD to the `authenticated`
role and deny `anon`. The `service_role` key bypasses RLS and is only used
server-side for privileged operations.

`document_counters` has no policies: it is only written by the
`SECURITY DEFINER` allocator function, never directly by the app.

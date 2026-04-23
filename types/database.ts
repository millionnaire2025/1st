// Hand-written Supabase database types matching supabase/migrations/*.sql.
// Replace with `supabase gen types typescript` output once the project is
// linked to a real Supabase instance.

export type Devise = "HTG" | "USD";
export type ClientType = "particulier" | "institutionnel";
export type InvoiceStatut = "brouillon" | "envoye" | "paye" | "expire";
export type ModePaiement =
  | "MonCash"
  | "NatCash"
  | "Zelle"
  | "PayPal"
  | "BNC"
  | "Unibank"
  | "cheque"
  | "especes";

export interface InvoiceLigne {
  description: string;
  quantite: number;
  prix_unitaire: number;
  total: number;
}

export interface CoordonneesBancaires {
  bnc_usd: string;
  bnc_htg: string;
  unibank_epargne_usd: string;
  unibank_epargne_htg: string;
  cheques_ordre: string;
}

export interface InfosLegales {
  raison_sociale: string;
  adresse: string;
  nif: string;
  mci: string;
  patente: string;
  email: string;
  directrice: string;
}

export interface ClientRow {
  id: string;
  nom: string;
  type: ClientType;
  email: string | null;
  telephone: string | null;
  adresse: string | null;
  nif_institution: string | null;
  created_at: string;
  updated_at: string;
}

export interface InvoiceRow {
  id: string;
  numero: string;
  client_id: string;
  date_emission: string;
  date_validite: string;
  devise: Devise;
  taux_change: number;
  lignes: InvoiceLigne[];
  sous_total: number;
  remise: number;
  total: number;
  statut: InvoiceStatut;
  conditions_paiement: string | null;
  notes: string | null;
  pdf_url: string | null;
  created_at: string;
  updated_at: string;
}

export interface ReceiptRow {
  id: string;
  numero: string;
  invoice_id: string | null;
  client_id: string;
  date: string;
  montant: number;
  devise: Devise;
  mode_paiement: ModePaiement;
  reference_transaction: string | null;
  notes: string | null;
  pdf_url: string | null;
  created_at: string;
  updated_at: string;
}

export interface SettingsRow {
  id: 1;
  sceau_url: string | null;
  signature_url: string | null;
  logo_url: string | null;
  taux_change_defaut: number;
  coordonnees_bancaires: CoordonneesBancaires;
  infos_legales: InfosLegales;
  updated_at: string;
}

type Insert<T, OptionalKeys extends keyof T = never> = Partial<Pick<T, OptionalKeys>> &
  Omit<T, OptionalKeys>;

export type ClientInsert = Insert<
  Omit<ClientRow, "id" | "created_at" | "updated_at">,
  "email" | "telephone" | "adresse" | "nif_institution"
>;
export type InvoiceInsert = Insert<
  Omit<InvoiceRow, "id" | "numero" | "created_at" | "updated_at">,
  "statut" | "remise" | "conditions_paiement" | "notes" | "pdf_url"
>;
export type ReceiptInsert = Insert<
  Omit<ReceiptRow, "id" | "numero" | "created_at" | "updated_at">,
  "invoice_id" | "reference_transaction" | "notes" | "pdf_url"
>;

export interface Database {
  public: {
    Tables: {
      clients: {
        Row: ClientRow;
        Insert: ClientInsert;
        Update: Partial<ClientInsert>;
      };
      invoices: {
        Row: InvoiceRow;
        Insert: InvoiceInsert;
        Update: Partial<InvoiceInsert>;
      };
      receipts: {
        Row: ReceiptRow;
        Insert: ReceiptInsert;
        Update: Partial<ReceiptInsert>;
      };
      settings: {
        Row: SettingsRow;
        Insert: Partial<Omit<SettingsRow, "updated_at">> & { id: 1 };
        Update: Partial<Omit<SettingsRow, "id" | "updated_at">>;
      };
    };
    Functions: {
      allocate_document_number: {
        Args: { p_type: "PF" | "RC"; p_year: number };
        Returns: number;
      };
    };
  };
}

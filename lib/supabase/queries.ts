import "server-only";

import { createClient } from "./server";
import type {
  ClientRow,
  InvoiceRow,
  ReceiptRow,
  SettingsRow,
} from "@/types/database";

// Read helpers used across the app. Write helpers live alongside the
// features that own them (e.g. app/factures/actions.ts).

export async function getSettings(): Promise<SettingsRow> {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("settings")
    .select("*")
    .eq("id", 1)
    .single();
  if (error) throw error;
  return data;
}

export async function listClients(): Promise<ClientRow[]> {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("clients")
    .select("*")
    .order("nom", { ascending: true });
  if (error) throw error;
  return data ?? [];
}

export async function listInvoices(): Promise<InvoiceRow[]> {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("invoices")
    .select("*")
    .order("date_emission", { ascending: false })
    .order("numero", { ascending: false });
  if (error) throw error;
  return data ?? [];
}

export async function listReceipts(): Promise<ReceiptRow[]> {
  const supabase = createClient();
  const { data, error } = await supabase
    .from("receipts")
    .select("*")
    .order("date", { ascending: false })
    .order("numero", { ascending: false });
  if (error) throw error;
  return data ?? [];
}

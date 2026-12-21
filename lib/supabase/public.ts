import "server-only";

import { createClient, type SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "@/types/db";
import { getSupabaseEnv } from "./env";

/**
 * Klient anonimowy bez cookies: widzi dokładnie to, co niezalogowany uczeń.
 * Do danych, które serwer trzyma w pamięci i pokazuje wszystkim.
 */
export function getPublicSupabase(): SupabaseClient<Database> {
  const { url, anonKey } = getSupabaseEnv();
  return createClient<Database>(url, anonKey, {
    auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
  });
}

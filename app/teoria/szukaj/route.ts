import { NextResponse, type NextRequest } from "next/server";
import { loadSearchNotes } from "@/lib/supabase/compat";
import { getPublicSupabase } from "@/lib/supabase/public";
import { MAX_ZNAKOW, szukaj, zbudujIndeks, type Indeks } from "@/lib/teoria/szukaj";

export const dynamic = "force-dynamic";

/**
 * Szukanie w treści wszystkich notatek: GET /teoria/szukaj?q=join
 *
 * Notatki ważą ponad 1 MB, więc nie wysyłamy ich do przeglądarki. Serwer trzyma w pamięci gotowy
 * indeks i odświeża go co kilka minut; do ucznia idzie tylko lista trafień. Treść jest publiczna
 * (ta sama polityka odczytu co okno Teoria), a klient bazy nie używa sesji pytającego, żeby
 * wspólny indeks nigdy nie zależał od czyichś uprawnień.
 */
const WAZNY_MS = 5 * 60_000;
let pamiec: { indeks: Indeks; kiedy: number } | null = null;
let wTrakcie: Promise<Indeks> | null = null;

async function pobierzIndeks(): Promise<Indeks> {
  if (pamiec && Date.now() - pamiec.kiedy < WAZNY_MS) return pamiec.indeks;
  // cała klasa pytająca naraz ma wywołać jedno pobranie, nie trzydzieści
  wTrakcie ??= loadSearchNotes(getPublicSupabase())
    .then((notatki) => {
      if (!notatki) throw new Error("teoria_search_load_failed");
      const indeks = zbudujIndeks(notatki);
      pamiec = { indeks, kiedy: Date.now() };
      return indeks;
    })
    .finally(() => {
      wTrakcie = null;
    });
  try {
    return await wTrakcie;
  } catch (e) {
    // baza chwilowo nie odpowiada: lepszy indeks sprzed kilku minut niż żaden
    if (pamiec) return pamiec.indeks;
    throw e;
  }
}

export async function GET(request: NextRequest) {
  const q = (request.nextUrl.searchParams.get("q") ?? "").slice(0, MAX_ZNAKOW);
  try {
    return NextResponse.json(szukaj(await pobierzIndeks(), q), {
      headers: { "Cache-Control": "private, max-age=60" },
    });
  } catch {
    console.error("[teoria] Nie udało się wczytać notatek do wyszukiwarki.");
    return NextResponse.json({ blad: "niedostepne" }, { status: 503, headers: { "Cache-Control": "no-store" } });
  }
}

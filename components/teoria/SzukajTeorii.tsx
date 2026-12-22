"use client";

import { useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { Search, X } from "lucide-react";
import {
  dopasowania,
  MAX_ZNAKOW,
  MIN_ZNAKOW,
  szukaj,
  zbudujIndeks,
  type Kwalifikacja,
  type NotatkaWejscie,
  type Trafienie,
  type WynikSzukania,
} from "@/lib/teoria/szukaj";

type Props = {
  poczatkowe: string;
  /** tytuły notatek do szukania awaryjnego, gdy serwer nie odpowie */
  tytuly: NotatkaWejscie[];
  onOtworz: (t: Trafienie, szukane: string) => void;
  /** na mapie nauki: najpierw pokaż notatki kwalifikacji wybranej klasy */
  kwalifikacja?: Kwalifikacja;
  /** reszta strony, widoczna, gdy pole jest puste */
  children: ReactNode;
};

type Stan = { q: string; wynik: WynikSzukania; tylkoTytuly: boolean };
type Filtr = "wszystko" | Kwalifikacja;

const NA_RAZ = 8;
const NAZWA: Record<Kwalifikacja, string> = { inf03: "INF.03", inf04: "INF.04" };

function Podkreslone({ tekst, szukane }: { tekst: string; szukane: string }) {
  const czesci: ReactNode[] = [];
  let poz = 0;
  for (const [od, doo] of dopasowania(tekst, szukane)) {
    czesci.push(tekst.slice(poz, od));
    czesci.push(
      <mark key={od} className="rounded-sm bg-warn/25 text-fg">
        {tekst.slice(od, doo)}
      </mark>,
    );
    poz = doo;
  }
  czesci.push(tekst.slice(poz));
  return <>{czesci}</>;
}

function ileNotatek(n: number): string {
  if (n === 1) return "1 notatka";
  const [d, s] = [n % 10, n % 100];
  return `${n} ${d >= 2 && d <= 4 && (s < 12 || s > 14) ? "notatki" : "notatek"}`;
}

/** Wyszukiwarka w treści notatek. Szuka serwer (/teoria/szukaj), a zapytanie zostaje w adresie, więc da się je wysłać klasie. */
export function SzukajTeorii({ poczatkowe, tytuly, onOtworz, kwalifikacja, children }: Props) {
  const [pole, setPole] = useState(poczatkowe);
  const [stan, setStan] = useState<Stan | null>(null);
  const domyslny: Filtr = kwalifikacja ?? "wszystko";
  const [filtr, setFiltr] = useState<Filtr>(domyslny);
  // zmiana klasy na mapie zmienia kwalifikację
  useEffect(() => setFiltr(domyslny), [domyslny]);
  const [widac, setWidac] = useState(NA_RAZ);
  const inputRef = useRef<HTMLInputElement>(null);
  const awaryjny = useMemo(() => zbudujIndeks(tytuly), [tytuly]);

  const q = pole.trim().replace(/\s+/g, " ");
  const szuka = q.length >= MIN_ZNAKOW;

  useEffect(() => {
    const adres = new URL(window.location.href);
    if (szuka) adres.searchParams.set("szukaj", q);
    else adres.searchParams.delete("szukaj");

    if (!szuka) {
      setStan(null);
      if (adres.href !== window.location.href) window.history.replaceState(null, "", adres);
      return;
    }
    const przerwij = new AbortController();
    const zegar = setTimeout(() => {
      if (adres.href !== window.location.href) window.history.replaceState(null, "", adres);
      void (async () => {
        try {
          const odp = await fetch(`/teoria/szukaj?q=${encodeURIComponent(q)}`, { signal: przerwij.signal });
          if (!odp.ok) throw new Error(String(odp.status));
          const wynik = (await odp.json()) as WynikSzukania;
          if (!przerwij.signal.aborted) setStan({ q, wynik, tylkoTytuly: false });
        } catch {
          if (!przerwij.signal.aborted) setStan({ q, wynik: szukaj(awaryjny, q), tylkoTytuly: true });
        }
        if (!przerwij.signal.aborted) setWidac(NA_RAZ);
      })();
    }, 200);
    return () => {
      clearTimeout(zegar);
      przerwij.abort();
    };
  }, [q, szuka, awaryjny]);

  const wyczysc = () => {
    setPole("");
    setFiltr(domyslny);
    inputRef.current?.focus();
  };

  const razem = stan ? stan.wynik.razem.inf03 + stan.wynik.razem.inf04 : 0;
  // filtr ma sens tylko wtedy, gdy trafienia są w obu kwalifikacjach
  const obie = stan !== null && stan.wynik.razem.inf03 > 0 && stan.wynik.razem.inf04 > 0;
  const ile = stan && obie && filtr !== "wszystko" ? stan.wynik.razem[filtr] : razem;
  const lista = stan ? stan.wynik.trafienia.filter((t) => !obie || filtr === "wszystko" || t.kwalifikacja === filtr) : [];

  return (
    <div className="space-y-8">
      <div className="max-w-3xl">
        <form role="search" onSubmit={(e) => { e.preventDefault(); inputRef.current?.blur(); }} className="relative">
          <label htmlFor="szukaj-teorii" className="sr-only">
            Szukaj w teorii
          </label>
          <Search size={17} className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-muted" aria-hidden />
          <input
            ref={inputRef}
            id="szukaj-teorii"
            type="text"
            inputMode="search"
            enterKeyHint="search"
            autoComplete="off"
            autoCapitalize="none"
            spellCheck={false}
            maxLength={MAX_ZNAKOW}
            value={pole}
            onChange={(e) => setPole(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === "Escape" && pole) wyczysc();
            }}
            placeholder="Szukaj w teorii, np. JOIN, pętla, $_POST"
            className="input py-2.5 pl-10 pr-11 text-base sm:text-sm"
          />
          {pole && (
            <button
              type="button"
              onClick={wyczysc}
              aria-label="Wyczyść wyszukiwanie"
              className="absolute right-1.5 top-1/2 -translate-y-1/2 rounded-md p-2 text-muted hover:text-fg focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/60"
            >
              <X size={16} aria-hidden />
            </button>
          )}
        </form>
      </div>

      {!szuka ? (
        children
      ) : (
        <section aria-label="Wyniki wyszukiwania" className="max-w-3xl space-y-3">
          <div className="flex min-h-[2rem] flex-wrap items-center gap-2">
            <p className="mr-auto text-sm text-muted" role="status">
              {!stan
                ? "Szukam…"
                : razem === 0
                  ? "Nic nie znaleziono."
                  : stan.wynik.czesciowe
                    ? "Żadna notatka nie ma wszystkich tych słów. Najbliższe:"
                    : ileNotatek(ile)}
            </p>
            {obie &&
              (["wszystko", "inf03", "inf04"] as const).map((f) => (
                <button
                  key={f}
                  type="button"
                  aria-pressed={filtr === f}
                  onClick={() => { setFiltr(f); setWidac(NA_RAZ); }}
                  className={`chip py-1 ${filtr === f ? "border-accent/60 bg-accent/10 text-accent" : "hover:text-fg"}`}
                >
                  {f === "wszystko" ? "Wszystko" : `${NAZWA[f]} (${stan.wynik.razem[f]})`}
                </button>
              ))}
          </div>

          {stan?.tylkoTytuly && (
            <p className="text-sm text-warn">Treść notatek chwilowo się nie wczytała. Szukam tylko w tytułach notatek.</p>
          )}
          {stan && razem === 0 && (
            <p className="text-sm text-muted">
              Spróbuj krótszego słowa albo samego początku, np. „tabl” zamiast „tablicowanie”. Polskie znaki nie są potrzebne.
            </p>
          )}

          {stan && (
            <ul className="space-y-2">
              {lista.slice(0, widac).map((t) => (
                <li key={t.id}>
                  <button type="button" onClick={() => onOtworz(t, stan.q)} className="card-interactive block w-full p-4 text-left">
                    <span className="flex flex-wrap items-center gap-x-2 gap-y-1">
                      <span className="font-medium">
                        <Podkreslone tekst={t.tytul} szukane={stan.q} />
                      </span>
                      <span className={`chip ${t.kwalifikacja === "inf04" ? "text-accent2" : "text-accent"}`}>{NAZWA[t.kwalifikacja]}</span>
                    </span>
                    <span className="mt-1 block text-xs text-muted">
                      {t.dzial}
                      {t.sekcja && ` › ${t.sekcja}`}
                    </span>
                    {t.fragment && (
                      <span className="mt-2 block break-words text-sm leading-relaxed text-muted">
                        <Podkreslone tekst={t.fragment} szukane={stan.q} />
                      </span>
                    )}
                  </button>
                </li>
              ))}
            </ul>
          )}

          {lista.length > widac && (
            <button type="button" className="btn-ghost btn-sm" onClick={() => setWidac((w) => w + NA_RAZ)}>
              Pokaż więcej
            </button>
          )}
          {lista.length <= widac && lista.length < ile && (
            <p className="text-sm text-muted">To {lista.length} najtrafniejszych. Dopisz drugie słowo, żeby zawęzić wyniki.</p>
          )}
        </section>
      )}
    </div>
  );
}

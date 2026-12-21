"use client";

import { useCallback, useEffect, useState, type ReactNode } from "react";
import { ChevronLeft, ChevronRight, Pause, Play, RotateCcw } from "lucide-react";

/** Ramka wspólna dla animacji i rysunków. W środku unikamy <p>, <code> i <ul>, bo stylują je .prose-inf03. */
export function Ramka({ tytul, opis, children }: { tytul: string; opis: string; children: ReactNode }) {
  return (
    <figure
      aria-label={opis}
      data-wizualizacja=""
      className="my-5 overflow-hidden rounded-xl border border-line bg-panel2/60 text-sm text-fg [font-variant-ligatures:none]"
    >
      <figcaption className="border-b border-line px-4 py-2.5 text-xs font-semibold text-accent2">{tytul}</figcaption>
      <div className="space-y-3.5 p-4">{children}</div>
    </figure>
  );
}

/** Grupa przycisków „jeden z wielu”. */
export function Wybor<T extends string>({
  etykieta,
  opcje,
  wartosc,
  onZmiana,
  mono = false,
}: {
  etykieta: string;
  opcje: readonly { id: T; nazwa: string }[];
  wartosc: T;
  onZmiana: (id: T) => void;
  mono?: boolean;
}) {
  return (
    <div role="group" aria-label={etykieta} className="flex flex-wrap items-center gap-1.5">
      {opcje.map((o) => (
        <button
          key={o.id}
          type="button"
          aria-pressed={o.id === wartosc}
          onClick={() => onZmiana(o.id)}
          className={`rounded-md border px-2.5 py-1.5 text-xs transition-colors focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/60 ${
            mono ? "font-mono" : "font-medium"
          } ${
            o.id === wartosc
              ? "border-accent/60 bg-accent/15 text-accent"
              : "border-line text-muted hover:border-white/20 hover:text-fg"
          }`}
        >
          {o.nazwa}
        </button>
      ))}
    </div>
  );
}

export function Legenda({ pozycje }: { pozycje: readonly { kolor: string; nazwa: string }[] }) {
  return (
    <div className="flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted">
      {pozycje.map((p) => (
        <span key={p.nazwa} className="inline-flex items-center gap-1.5">
          <span aria-hidden className="h-2.5 w-2.5 rounded-sm" style={{ background: p.kolor }} />
          {p.nazwa}
        </span>
      ))}
    </div>
  );
}

/** Kod z podświetloną linią. Długie linie się zawijają, żeby nic nie przewijało się w bok. */
export function Kod({ linie, aktywna = null }: { linie: readonly ReactNode[]; aktywna?: number | null }) {
  return (
    <div className="rounded-lg bg-[#1a1b26] py-2 font-mono text-xs leading-relaxed">
      {linie.map((l, i) => (
        <div
          key={i}
          className={`whitespace-pre-wrap break-words border-l-2 px-3 transition-colors ${
            i === aktywna ? "border-warn bg-warn/15" : "border-transparent"
          }`}
        >
          {l}
        </div>
      ))}
    </div>
  );
}

export function Suwak({
  nazwa,
  wartosc,
  min,
  max,
  skok = 1,
  pokaz,
  onZmiana,
}: {
  nazwa: string;
  wartosc: number;
  min: number;
  max: number;
  skok?: number;
  pokaz: string;
  onZmiana: (x: number) => void;
}) {
  return (
    <label className="flex items-center gap-3 text-xs">
      <span className="shrink-0 text-muted">{nazwa}</span>
      <input
        type="range"
        min={min}
        max={max}
        step={skok}
        value={wartosc}
        onChange={(e) => onZmiana(Number(e.target.value))}
        className="min-w-0 flex-1 accent-[#2de2c1]"
      />
      <span className="min-w-[3rem] text-right font-mono tabular-nums">{pokaz}</span>
    </label>
  );
}

/** Odtwarzanie krok po kroku. Nic nie rusza samo, uczeń zawsze zaczyna przyciskiem. */
export function useOdtwarzacz(ile: number, ms = 1300) {
  const [krokSurowy, setKrok] = useState(0);
  const [gra, setGra] = useState(false);
  const ostatni = Math.max(0, ile - 1);
  const krok = Math.min(krokSurowy, ostatni);

  useEffect(() => {
    if (!gra) return;
    if (krok >= ostatni) {
      setGra(false);
      return;
    }
    const t = setTimeout(() => setKrok(krok + 1), ms);
    return () => clearTimeout(t);
  }, [gra, krok, ostatni, ms]);

  const odNowa = useCallback(() => {
    setGra(false);
    setKrok(0);
  }, []);
  const przesun = (o: number) => {
    setGra(false);
    setKrok(Math.min(ostatni, Math.max(0, krok + o)));
  };
  const przelacz = () => {
    if (!gra && krok >= ostatni) setKrok(0);
    setGra(!gra);
  };
  return { krok, ostatni, gra, odNowa, przesun, przelacz };
}

export function Sterowanie({ o, opis }: { o: ReturnType<typeof useOdtwarzacz>; opis: string }) {
  return (
    <div className="space-y-2.5">
      <div aria-live={o.gra ? "off" : "polite"} className="min-h-[4.75rem] sm:min-h-[3.6rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug">
        {opis}
      </div>
      <div className="flex flex-wrap items-center gap-1.5">
        <button type="button" onClick={o.przelacz} className="btn-primary btn-sm">
          {o.gra ? <Pause size={14} aria-hidden /> : <Play size={14} aria-hidden />}
          {o.gra ? "Pauza" : o.krok >= o.ostatni ? "Jeszcze raz" : "Odtwórz"}
        </button>
        <button type="button" onClick={() => o.przesun(-1)} disabled={o.krok === 0} className="btn-ghost btn-sm" aria-label="Krok wstecz">
          <ChevronLeft size={14} aria-hidden />
        </button>
        <button type="button" onClick={() => o.przesun(1)} disabled={o.krok >= o.ostatni} className="btn-ghost btn-sm">
          Krok <ChevronRight size={14} aria-hidden />
        </button>
        <button type="button" onClick={o.odNowa} disabled={o.krok === 0} className="btn-ghost btn-sm" aria-label="Od początku">
          <RotateCcw size={14} aria-hidden />
        </button>
        <span className="ml-auto font-mono text-xs tabular-nums text-muted">
          {o.krok}/{o.ostatni}
        </span>
      </div>
    </div>
  );
}

/** Czy w systemie wyłączono ruch (prefers-reduced-motion). */
export function useMniejRuchu(): boolean {
  const [mniej, setMniej] = useState(false);
  useEffect(() => {
    const m = window.matchMedia("(prefers-reduced-motion: reduce)");
    const zmiana = () => setMniej(m.matches);
    zmiana();
    m.addEventListener("change", zmiana);
    return () => m.removeEventListener("change", zmiana);
  }, []);
  return mniej;
}

export const KOLOR = {
  tlo: "#070c11",
  linia: "#1f2d39",
  szary: "#3a4b59",
  tekst: "#e8f0f5",
  blady: "#9aaebb",
  zielony: "#2de2c1",
  niebieski: "#38bdf8",
  fiolet: "#a78bfa",
  czerwony: "#fb7185",
  zolty: "#fbbf24",
} as const;

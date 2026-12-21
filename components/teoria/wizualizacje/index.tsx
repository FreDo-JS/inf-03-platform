"use client";

import { Component, type ComponentType, type ReactNode } from "react";
import dynamic from "next/dynamic";
import type { WizualizacjaId } from "@/lib/teoria/wizualizacje";

type Rysunek = ComponentType<{ opis: string }>;
const Czekaj = () => <div className="my-5 h-48 animate-pulse rounded-xl border border-line bg-panel2/60" aria-hidden />;

// Opcje muszą być literałem w każdym wywołaniu (wymóg next/dynamic).
// Każdy plik wczytuje się dopiero przy lekcji, która go używa, więc mapa nauki nie robi się cięższa.
const KOMPONENTY: Record<WizualizacjaId, Rysunek> = {
  sortowanie: dynamic(() => import("./Sortowanie").then((m) => m.Sortowanie), { ssr: false, loading: Czekaj }),
  "sortowanie-z-quicksort": dynamic(
    () => import("./Sortowanie").then(({ Sortowanie }) => ({ default: ({ opis }: { opis: string }) => <Sortowanie opis={opis} zQuicksort /> })),
    { ssr: false, loading: Czekaj },
  ),
  "wyszukiwanie-binarne": dynamic(
    () => import("./WyszukiwanieBinarne").then(({ WyszukiwanieBinarne: W }) => ({ default: ({ opis }: { opis: string }) => <W opis={opis} ile={7} /> })),
    { ssr: false, loading: Czekaj },
  ),
  "wyszukiwanie-binarne-10": dynamic(
    () => import("./WyszukiwanieBinarne").then(({ WyszukiwanieBinarne: W }) => ({ default: ({ opis }: { opis: string }) => <W opis={opis} ile={10} /> })),
    { ssr: false, loading: Czekaj },
  ),
  "css-flexbox": dynamic(() => import("./CssFlexbox").then((m) => m.CssFlexbox), { ssr: false, loading: Czekaj }),
  "css-position": dynamic(() => import("./CssPosition").then((m) => m.CssPosition), { ssr: false, loading: Czekaj }),
  "animacje-css": dynamic(() => import("./AnimacjeCss").then((m) => m.AnimacjeCss), { ssr: false, loading: Czekaj }),
  "sql-join": dynamic(() => import("./SqlJoin").then((m) => m.SqlJoin), { ssr: false, loading: Czekaj }),
  wskazniki: dynamic(() => import("./Wskazniki").then((m) => m.Wskazniki), { ssr: false, loading: Czekaj }),
  "barwy-rgb-cmyk": dynamic(() => import("./Barwy").then((m) => m.BarwyRgbCmyk), { ssr: false, loading: Czekaj }),
  "kolo-barw": dynamic(() => import("./Barwy").then((m) => m.KoloBarw), { ssr: false, loading: Czekaj }),
  "kontrast-tekstu": dynamic(() => import("./Barwy").then((m) => m.KontrastTekstu), { ssr: false, loading: Czekaj }),
  "raster-wektor": dynamic(() => import("./RasterWektor").then((m) => m.RasterWektor), { ssr: false, loading: Czekaj }),
  "topologie-sieci": dynamic(() => import("./TopologieSieci").then((m) => m.TopologieSieci), { ssr: false, loading: Czekaj }),
  "erd-symbole": dynamic(() => import("./ErdSymbole").then((m) => m.ErdSymbole), { ssr: false, loading: Czekaj }),
  "model-pudelkowy": dynamic(() => import("./ModelPudelkowy").then((m) => m.ModelPudelkowy), { ssr: false, loading: Czekaj }),
  "pozycja-przy-komputerze": dynamic(() => import("./PozycjaPrzyKomputerze").then((m) => m.PozycjaPrzyKomputerze), { ssr: false, loading: Czekaj }),
};

/** Gdy rysunek się nie wczyta (np. zerwana sieć), reszta lekcji ma dalej działać. */
class Oslona extends Component<{ children: ReactNode }, { blad: boolean }> {
  state = { blad: false };
  static getDerivedStateFromError() {
    return { blad: true };
  }
  render() {
    if (!this.state.blad) return this.props.children;
    return (
      <div className="my-5 rounded-xl border border-line bg-panel2/60 p-4 text-sm text-muted">
        Nie udało się wczytać rysunku. Zamknij teorię i otwórz ją ponownie.
      </div>
    );
  }
}

export function Wizualizacja({ id, opis }: { id: WizualizacjaId; opis: string }) {
  const Komponent = KOMPONENTY[id];
  return (
    <Oslona>
      <Komponent opis={opis} />
    </Oslona>
  );
}

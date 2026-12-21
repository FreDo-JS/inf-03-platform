"use client";

import { useMemo, useState } from "react";
import { krokiSortowania, type AlgorytmSortowania } from "@/lib/teoria/kroki";
import { KOLOR, Legenda, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const WYSOKOSC = 150;

function losowe(ile: number): number[] {
  const pula = Array.from({ length: 9 }, (_, i) => i + 1);
  for (let i = pula.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [pula[i], pula[j]] = [pula[j]!, pula[i]!];
  }
  return pula.slice(0, ile);
}

export function Sortowanie({ opis, zQuicksort = false }: { opis: string; zQuicksort?: boolean }) {
  const zLekcji = useMemo(() => (zQuicksort ? [5, 1, 4, 2] : [5, 2, 4, 1]), [zQuicksort]);
  const algorytmy: { id: AlgorytmSortowania; nazwa: string }[] = [
    { id: "babelkowe", nazwa: "Bąbelkowe" },
    { id: "wybor", nazwa: zQuicksort ? "Przez wybieranie" : "Przez wybór" },
    { id: "wstawianie", nazwa: "Przez wstawianie" },
    ...(zQuicksort ? [{ id: "quicksort" as const, nazwa: "Quicksort" }] : []),
  ];
  const [alg, setAlg] = useState<AlgorytmSortowania>("babelkowe");
  const [dane, setDane] = useState<number[]>(zLekcji);
  const kroki = useMemo(() => krokiSortowania(alg, dane), [alg, dane]);
  const o = useOdtwarzacz(kroki.length);
  const k = kroki[o.krok]!;
  const n = dane.length;
  const max = Math.max(...dane);

  const kolorPozycji = (i: number) => {
    if (k.wyrozniona === i) return KOLOR.fiolet;
    if (k.porownywane.includes(i)) return KOLOR.zolty;
    if (k.gotowe.includes(i)) return KOLOR.zielony;
    return KOLOR.niebieski;
  };
  const rola = { babelkowe: null, wybor: "najmniejszy do tej pory", wstawianie: "element w ręce", quicksort: "pivot" }[alg];

  return (
    <Ramka tytul="Animacja: sortowanie krok po kroku" opis={opis}>
      <Wybor
        etykieta="Algorytm sortowania"
        opcje={algorytmy}
        wartosc={alg}
        onZmiana={(id) => {
          setAlg(id);
          o.odNowa();
        }}
      />
      <div className="relative mx-auto w-full max-w-md" style={{ height: WYSOKOSC }}>
        {dane.map((v, nr) => {
          const poz = k.uklad.indexOf(nr);
          const poza = k.zakres !== null && (poz < k.zakres[0] || poz > k.zakres[1]);
          const wRece = alg === "wstawianie" && k.wyrozniona === poz;
          return (
            <div
              key={nr}
              data-slupek={v}
              className="absolute bottom-0 left-0 px-1 transition-all duration-500 ease-in-out"
              style={{
                width: `${100 / n}%`,
                transform: `translate(${poz * 100}%, ${wRece ? -12 : 0}px)`,
                opacity: poza ? 0.35 : 1,
              }}
            >
              <div
                className="flex items-end justify-center rounded-md pb-1 font-mono text-sm font-bold text-bg transition-colors duration-300"
                style={{ height: 28 + (v / max) * (WYSOKOSC - 46), background: kolorPozycji(poz) }}
              >
                {v}
              </div>
            </div>
          );
        })}
      </div>
      <Legenda
        pozycje={[
          { kolor: KOLOR.zolty, nazwa: "porównywane teraz" },
          ...(rola ? [{ kolor: KOLOR.fiolet, nazwa: rola }] : []),
          { kolor: KOLOR.zielony, nazwa: alg === "wstawianie" ? "część już posortowana" : "na swoim miejscu" },
        ]}
      />
      <Sterowanie o={o} opis={k.opis} />
      <div className="flex flex-wrap items-center gap-x-4 gap-y-2 text-xs text-muted">
        <span>
          Porównania: <strong className="font-mono">{k.porownania}</strong>
        </span>
        <span>
          {alg === "wstawianie" ? "Przesunięcia" : "Zamiany"}: <strong className="font-mono">{k.przestawienia}</strong>
        </span>
        <span className="ml-auto flex gap-1.5">
          <button
            type="button"
            className="btn-ghost btn-sm"
            onClick={() => {
              setDane(zLekcji);
              o.odNowa();
            }}
          >
            Dane z lekcji
          </button>
          <button
            type="button"
            className="btn-ghost btn-sm"
            onClick={() => {
              setDane(losowe(7));
              o.odNowa();
            }}
          >
            Wylosuj 7 liczb
          </button>
        </span>
      </div>
    </Ramka>
  );
}

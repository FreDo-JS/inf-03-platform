"use client";

import { useMemo, useState } from "react";
import { krokiWyszukiwania } from "@/lib/teoria/kroki";
import { Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

// te same tablice co w przykładach w lekcjach
const TABLICE = {
  7: { dane: [3, 8, 12, 17, 23, 31, 40], brak: 20 },
  10: { dane: [2, 5, 8, 12, 16, 23, 38, 56, 72, 91], brak: 40 },
} as const;

export function WyszukiwanieBinarne({ opis, ile }: { opis: string; ile: 7 | 10 }) {
  const { dane, brak } = TABLICE[ile];
  const [szukana, setSzukana] = useState<number>(23);
  const kroki = useMemo(() => krokiWyszukiwania(dane, szukana), [dane, szukana]);
  const o = useOdtwarzacz(kroki.length, 1700);
  const k = kroki[o.krok]!;
  const liniowo = (dane as readonly number[]).indexOf(szukana) + 1 || dane.length;
  const wybierz = (x: number) => {
    setSzukana(x);
    o.odNowa();
  };

  return (
    <Ramka tytul="Animacja: wyszukiwanie binarne" opis={opis}>
      <div className="flex flex-wrap items-center gap-2 text-xs text-muted">
        <span>
          Szukamy: <strong className="font-mono text-sm">{szukana}</strong>. Kliknij inną liczbę, żeby szukać jej, albo
        </span>
        <button type="button" className="btn-ghost btn-sm" aria-pressed={szukana === brak} onClick={() => wybierz(brak)}>
          liczbę {brak}, której nie ma
        </button>
      </div>
      <div className="grid gap-1" style={{ gridTemplateColumns: `repeat(${dane.length}, minmax(0, 1fr))` }}>
        {dane.map((x, i) => {
          const odpada = i < k.lewy || i > k.prawy;
          const srodek = k.srodek === i;
          const trafiony = k.wynik === i;
          return (
            <div key={x} className="min-w-0 text-center">
              <div className="h-4 font-mono text-[10px] text-muted">{i}</div>
              <button
                type="button"
                aria-label={`Szukaj liczby ${x}`}
                onClick={() => wybierz(x)}
                className={`h-11 w-full rounded-md border font-mono text-sm font-bold transition-all duration-500 focus:outline-none focus-visible:ring-2 focus-visible:ring-accent/60 ${
                  trafiony
                    ? "border-accent bg-accent text-bg"
                    : srodek
                      ? "border-warn bg-warn text-bg"
                      : odpada
                        ? "scale-90 border-line text-muted opacity-30"
                        : "border-accent2/60 bg-accent2/15"
                }`}
              >
                {x}
              </button>
              <div className="h-8 text-[10px] font-semibold leading-4">
                {i === k.lewy && <div className="text-accent2">lewy</div>}
                {i === k.prawy && <div className="text-violet">prawy</div>}
              </div>
            </div>
          );
        })}
      </div>
      <Sterowanie o={o} opis={k.opis} />
      <div className="text-xs text-muted">
        Sprawdzone liczby: <strong className="font-mono">{k.porownania}</strong>. Wyszukiwanie liniowe sprawdziłoby ich{" "}
        <strong className="font-mono">{liniowo}</strong>.
      </div>
    </Ramka>
  );
}

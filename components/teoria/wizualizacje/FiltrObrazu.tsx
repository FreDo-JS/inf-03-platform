"use client";

import { useState } from "react";
import { BOK_OBRAZU, FILTRY, OBRAZ, splot, type Filtr } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const OPCJE = [
  { id: "usredniajacy", nazwa: "Uśredniający (rozmycie)" },
  { id: "wyostrzajacy", nazwa: "Wyostrzający" },
  { id: "krawedzie", nazwa: "Krawędzie" },
] as const;
const SRODKI = Array.from({ length: 36 }, (_, i) => ({ w: 1 + Math.floor(i / 6), k: 1 + (i % 6) }));
const szary = (v: number) => `rgb(${v} ${v} ${v})`;

export function FiltrObrazu({ opis }: { opis: string }) {
  const [filtr, setFiltr] = useState<Filtr>("usredniajacy");
  const o = useOdtwarzacz(SRODKI.length, 500);
  const teraz = SRODKI[o.krok]!;
  const { okno, suma, wynik } = splot(teraz.w, teraz.k, filtr);
  const { jadro, dzielnik } = FILTRY[filtr];

  const siatka = (wyjscie: boolean) => (
    <svg viewBox="-1 -1 162 162" className="block w-full" aria-hidden>
      {OBRAZ.map((v, nr) => {
        const [w, k] = [Math.floor(nr / BOK_OBRAZU), nr % BOK_OBRAZU];
        const ktory = SRODKI.findIndex((s) => s.w === w && s.k === k);
        const pusty = wyjscie && (ktory < 0 || ktory > o.krok);
        const kolor = wyjscie ? (pusty ? KOLOR.tlo : szary(splot(w, k, filtr).wynik)) : szary(v);
        return <rect key={nr} x={k * 20} y={w * 20} width="20" height="20" fill={kolor} stroke={KOLOR.linia} strokeWidth="0.7" />;
      })}
      {wyjscie ? (
        <rect x={teraz.k * 20} y={teraz.w * 20} width="20" height="20" fill="none" stroke={KOLOR.zolty} strokeWidth="3" />
      ) : (
        <rect x={(teraz.k - 1) * 20} y={(teraz.w - 1) * 20} width="60" height="60" fill="none" stroke={KOLOR.zolty} strokeWidth="3" />
      )}
    </svg>
  );

  return (
    <Ramka tytul="Animacja: jądro 3×3 przesuwa się po obrazie" opis={opis}>
      <Wybor etykieta="Filtr" opcje={OPCJE} wartosc={filtr} onZmiana={(id) => { setFiltr(id); o.odNowa(); }} />
      <div className="mx-auto grid max-w-md grid-cols-2 gap-4 text-center text-xs">
        <div>
          {siatka(false)}
          <div className="mt-1.5 text-muted">obraz przed</div>
        </div>
        <div>
          {siatka(true)}
          <div className="mt-1.5 text-muted">obraz po filtrze</div>
        </div>
      </div>
      <div className="mx-auto grid max-w-md grid-cols-[1fr_auto_1fr] items-center gap-2 text-center text-xs">
        {[okno, null, jadro].map((t, i) =>
          t === null ? (
            <span key={i} className="text-lg text-muted">×</span>
          ) : (
            <div key={i}>
              <div className="grid grid-cols-3 gap-px overflow-hidden rounded border border-line bg-line font-mono">
                {t.map((v, j) => (
                  <span key={j} className={`bg-bg py-1 ${i === 2 && v !== 0 ? "font-bold text-warn" : ""}`}>
                    {String(v).replace("-", "−")}
                  </span>
                ))}
              </div>
              <div className="mt-1 text-muted">{i === 0 ? "piksele pod jądrem" : `jądro${dzielnik > 1 ? ` (wynik : ${dzielnik})` : ""}`}</div>
            </div>
          ),
        )}
      </div>
      <Sterowanie
        o={o}
        opis={`Mnożymy pary i dodajemy: ${String(suma).replace("-", "−")}${dzielnik > 1 ? ` : ${dzielnik}` : ""} → nowy piksel ma jasność ${wynik}${suma / dzielnik < 0 || suma / dzielnik > 255 ? " (przycięte do 0–255)" : ""}.`}
      />
    </Ramka>
  );
}

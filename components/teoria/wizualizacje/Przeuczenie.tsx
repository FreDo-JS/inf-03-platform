"use client";

import { useState } from "react";
import { dopasuj, sredniBlad, TEST, TRENING, wielomian } from "@/lib/teoria/kroki2";
import { KOLOR, Legenda, Ramka, Wybor } from "./wspolne";

const OPCJE = [
  { id: "1", nazwa: "Niedouczenie" },
  { id: "2", nazwa: "Dobre dopasowanie" },
  { id: "7", nazwa: "Przeuczenie" },
] as const;
type Stopien = (typeof OPCJE)[number]["id"];
const OPISY: Record<Stopien, string> = {
  "1": "Model jest za prosty. Linia prosta nie oddaje kształtu danych, więc myli się i na treningu, i na teście.",
  "2": "Model złapał ogólną zależność. Błąd jest mały i podobny w obu zbiorach.",
  "7": "Model nauczył się punktów treningowych na pamięć. Na treningu nie myli się wcale, a na nowych danych bardzo.",
};
const MODELE = Object.fromEntries(OPCJE.map((o) => [o.id, dopasuj(TRENING, Number(o.id))])) as Record<Stopien, number[]>;
const X = (x: number) => 165 + x * 142;
const Y = (y: number) => 160 - y * 98;

export function Przeuczenie({ opis }: { opis: string }) {
  const [stopien, setStopien] = useState<Stopien>("1");
  const m = MODELE[stopien];
  const linia = Array.from({ length: 201 }, (_, i) => -1 + i * 0.01).map((x) => `${X(x).toFixed(1)},${Y(wielomian(m, x)).toFixed(1)}`);
  const bledy = [
    { nazwa: "Błąd na treningu", v: sredniBlad(m, TRENING), kolor: KOLOR.niebieski },
    { nazwa: "Błąd na teście", v: sredniBlad(m, TEST), kolor: KOLOR.zolty },
  ];
  return (
    <Ramka tytul="Rysunek: niedouczenie, dobre dopasowanie, przeuczenie" opis={opis}>
      <Wybor etykieta="Model" opcje={OPCJE} wartosc={stopien} onZmiana={setStopien} />
      <svg viewBox="0 0 330 184" className="mx-auto block w-full max-w-md rounded-lg bg-bg/60" aria-hidden>
        <polyline points={linia.join(" ")} fill="none" stroke={KOLOR.zielony} strokeWidth="3" strokeLinejoin="round" />
        {TEST.map(([x, y]) => (
          <g key={x}>
            <line x1={X(x)} x2={X(x)} y1={Y(y)} y2={Y(wielomian(m, x))} stroke={KOLOR.zolty} strokeDasharray="3 3" opacity="0.7" />
            <rect x={X(x) - 5} y={Y(y) - 5} width="10" height="10" fill={KOLOR.zolty} stroke={KOLOR.tlo} strokeWidth="1.5" />
          </g>
        ))}
        {TRENING.map(([x, y]) => (
          <circle key={x} cx={X(x)} cy={Y(y)} r="6" fill={KOLOR.niebieski} stroke={KOLOR.tlo} strokeWidth="1.5" />
        ))}
      </svg>
      <Legenda
        pozycje={[
          { kolor: KOLOR.niebieski, nazwa: "dane treningowe (koła)" },
          { kolor: KOLOR.zolty, nazwa: "dane testowe (kwadraty)" },
          { kolor: KOLOR.zielony, nazwa: "model" },
        ]}
      />
      <div className="space-y-1.5 text-xs">
        {bledy.map((b) => (
          <div key={b.nazwa} className="flex items-center gap-2">
            <span className="w-28 shrink-0 text-muted">{b.nazwa}</span>
            <span className="h-3 flex-1 overflow-hidden rounded bg-bg">
              <span className="block h-full rounded transition-all duration-500" style={{ width: `${Math.max(1, (b.v / 0.3) * 100)}%`, background: b.kolor }} />
            </span>
            <strong className="w-10 text-right font-mono tabular-nums">{b.v.toFixed(2).replace(".", ",")}</strong>
          </div>
        ))}
      </div>
      <div className="min-h-[4.75rem] sm:min-h-[3.6rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        {OPISY[stopien]}
      </div>
    </Ramka>
  );
}

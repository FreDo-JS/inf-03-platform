"use client";

import { useState } from "react";
import { KLASY } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Suwak } from "./wspolne";

const BARWY = [KOLOR.zielony, KOLOR.niebieski, KOLOR.fiolet, "#f9a8d4", KOLOR.zolty, KOLOR.czerwony];
const [N, MAX] = [20, 100];
const X = (n: number) => 34 + (n / N) * 270;
const Y = (v: number) => 190 - (v / MAX) * 170;
const liczba = (v: number) => (v >= 100 ? Math.round(v) : Number(v.toFixed(1))).toLocaleString("pl-PL");

// Każda krzywa kończy się tam, gdzie wychodzi poza wykres.
const KRZYWE = KLASY.map((k) => {
  const punkty: string[] = [];
  for (let n = 1; n <= N + 0.001; n += 0.1) {
    const v = k.f(n);
    if (v > MAX) break;
    punkty.push(`${X(n).toFixed(1)},${Y(v).toFixed(1)}`);
  }
  return punkty.join(" ");
});

export function Zlozonosc({ opis }: { opis: string }) {
  const [n, setN] = useState(10);
  return (
    <Ramka tytul="Wypróbuj: jak rośnie liczba operacji" opis={opis}>
      <Suwak nazwa="Ilość danych n" wartosc={n} min={1} max={N} pokaz={String(n)} onZmiana={setN} />
      <svg viewBox="0 0 320 216" className="mx-auto block w-full max-w-lg" aria-hidden>
        {[0, 25, 50, 75, 100].map((v) => (
          <g key={v}>
            <line x1="34" x2="304" y1={Y(v)} y2={Y(v)} stroke={KOLOR.linia} />
            <text x="28" y={Y(v) + 4} textAnchor="end" fontSize="11" fill={KOLOR.blady}>{v}</text>
          </g>
        ))}
        {[1, 5, 10, 15, 20].map((v) => (
          <text key={v} x={X(v)} y="205" textAnchor="middle" fontSize="11" fill={KOLOR.blady}>{v}</text>
        ))}
        <line x1={X(n)} x2={X(n)} y1="20" y2="190" stroke={KOLOR.tekst} strokeDasharray="4 4" />
        {KRZYWE.map((p, i) => (
          <polyline key={i} points={p} fill="none" stroke={BARWY[i]} strokeWidth="2.5" strokeLinejoin="round" />
        ))}
        {KLASY.map((k, i) => (k.f(n) <= MAX ? <circle key={k.id} cx={X(n)} cy={Y(k.f(n))} r="4.5" fill={BARWY[i]} stroke={KOLOR.tlo} strokeWidth="1.5" /> : null))}
      </svg>
      <div className="grid grid-cols-2 gap-1.5 text-xs sm:grid-cols-3">
        {KLASY.map((k, i) => (
          <div key={k.id} className="flex items-center justify-between gap-2 rounded-md border border-line bg-bg/60 px-2 py-1.5">
            <span className="flex items-center gap-1.5 whitespace-nowrap font-mono">
              <span aria-hidden className="h-2.5 w-2.5 rounded-sm" style={{ background: BARWY[i] }} />
              {k.nazwa}
            </span>
            <strong className="font-mono tabular-nums">{liczba(k.f(n))}</strong>
          </div>
        ))}
      </div>
      <div className="text-xs text-muted">Wykres kończy się na 100 operacjach. Liczby pod nim pokazują, co dzieje się dalej.</div>
    </Ramka>
  );
}

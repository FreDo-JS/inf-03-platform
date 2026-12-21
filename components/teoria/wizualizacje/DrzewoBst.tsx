"use client";

import { useMemo, useState } from "react";
import { budujBst, DANE_BST, krokiBst, type PrzejscieBst } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const OPCJE = [
  { id: "budowa", nazwa: "Wstawianie" },
  { id: "in-order", nazwa: "In-order" },
  { id: "pre-order", nazwa: "Pre-order" },
  { id: "post-order", nazwa: "Post-order" },
  { id: "bfs", nazwa: "BFS (poziomami)" },
] as const;

export function DrzewoBst({ opis }: { opis: string }) {
  const [tryb, setTryb] = useState<"budowa" | PrzejscieBst>("budowa");
  const drzewo = useMemo(() => budujBst(DANE_BST), []);
  const kroki = useMemo(() => krokiBst(tryb), [tryb]);
  const o = useOdtwarzacz(kroki.length, tryb === "budowa" ? 2400 : 1300);
  const k = kroki[o.krok]!;
  const poz = (v: number) => {
    const w = drzewo.get(v)!;
    return { x: 24 + w.kolumna * 39, y: 24 + w.poziom * 52 };
  };

  return (
    <Ramka tytul="Animacja: drzewo BST" opis={opis}>
      <Wybor etykieta="Co pokazać" opcje={OPCJE} wartosc={tryb} onZmiana={(id) => { setTryb(id); o.odNowa(); }} />
      <svg viewBox="0 0 321 204" className="mx-auto block w-full max-w-md" aria-hidden>
        {DANE_BST.map((v) => {
          const r = drzewo.get(v)!.rodzic;
          if (r === null) return null;
          const [a, b] = [poz(r), poz(v)];
          const naDrodze = k.droga.includes(r) && (k.droga.includes(v) || k.nowy === v);
          return (
            <line
              key={v}
              x1={a.x} y1={a.y} x2={b.x} y2={b.y}
              stroke={naDrodze ? KOLOR.zolty : KOLOR.szary}
              strokeWidth={naDrodze ? 3 : 2}
              className="transition-opacity duration-500"
              style={{ opacity: k.widoczne.includes(v) ? 1 : 0 }}
            />
          );
        })}
        {DANE_BST.map((v) => {
          const p = poz(v);
          const teraz = k.nowy === v;
          const kolor = teraz ? KOLOR.zolty : k.odwiedzone.includes(v) ? KOLOR.zielony : k.droga.includes(v) ? KOLOR.fiolet : KOLOR.niebieski;
          return (
            <g key={v} className="transition-opacity duration-500" style={{ opacity: k.widoczne.includes(v) ? 1 : 0 }}>
              <circle cx={p.x} cy={p.y} r="17" fill={kolor} className="transition-colors duration-300" />
              <text x={p.x} y={p.y + 5} textAnchor="middle" fontSize="14" fontWeight="700" fill={KOLOR.tlo}>
                {v}
              </text>
            </g>
          );
        })}
      </svg>
      <div className="flex min-h-7 flex-wrap items-center gap-1.5 text-xs">
        <span className="text-muted">{tryb === "budowa" ? "Wstawione:" : "Kolejność:"}</span>
        {(tryb === "budowa" ? k.widoczne : k.odwiedzone).map((v) => (
          <span key={v} className="rounded bg-panel2 px-1.5 py-0.5 font-mono font-bold">
            {v}
          </span>
        ))}
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

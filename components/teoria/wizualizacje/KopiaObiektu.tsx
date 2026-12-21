"use client";

import { useMemo, useState } from "react";
import { kodKopii, krokiKopii, type RodzajKopii } from "@/lib/teoria/kroki2";
import { Kod, KOLOR, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const OPCJE = [
  { id: "przypisanie", nazwa: "Przypisanie b = a" },
  { id: "plytka", nazwa: "Kopia płytka" },
  { id: "gleboka", nazwa: "Kopia głęboka" },
] as const;

export function KopiaObiektu({ opis }: { opis: string }) {
  const [tryb, setTryb] = useState<RodzajKopii>("przypisanie");
  const kroki = useMemo(() => krokiKopii(tryb), [tryb]);
  const o = useOdtwarzacz(kroki.length, 3000);
  const k = kroki[o.krok]!;
  const y = [48, 132]; // środek wiersza: a u góry, b na dole
  const wspolna = k.b !== null && (k.b === 0 || k.obiekty[1]?.lista === 0);

  return (
    <Ramka tytul="Animacja: co naprawdę się kopiuje" opis={opis}>
      <Wybor etykieta="Rodzaj kopiowania" opcje={OPCJE} wartosc={tryb} onZmiana={(id) => { setTryb(id); o.odNowa(); }} />
      <Kod linie={kodKopii(tryb)} aktywna={k.linia} />
      <svg viewBox="0 0 330 172" className="mx-auto block w-full max-w-md" aria-hidden>
        <defs>
          <marker id="kopia-grot" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto">
            <path d="M0 0L8 4L0 8z" fill={KOLOR.blady} />
          </marker>
        </defs>
        <g fontSize="11" fill={KOLOR.blady} textAnchor="middle">
          <text x="22" y="12">zmienne</text>
          <text x="138" y="12">obiekty Klasa</text>
          <text x="277" y="12">listy uczniów</text>
        </g>
        {["a", "b"].map((nazwa, i) => {
          if (i === 1 && k.b === null) return null;
          const cel = i === 0 ? 0 : k.b!;
          return (
            <g key={nazwa}>
              <rect x="4" y={y[i]! - 15} width="36" height="30" rx="6" fill={KOLOR.linia} stroke={KOLOR.niebieski} />
              <text x="22" y={y[i]! + 5} textAnchor="middle" fontSize="14" fontWeight="700" fill={KOLOR.niebieski}>
                {nazwa}
              </text>
              <line x1="41" y1={y[i]} x2="85" y2={y[cel]! + (i !== cel ? 14 : 0)} stroke={KOLOR.blady} strokeWidth="1.8" markerEnd="url(#kopia-grot)" />
            </g>
          );
        })}
        {k.obiekty.map((ob, i) => (
          <g key={i}>
            <rect x="88" y={y[i]! - 26} width="104" height="52" rx="8" fill={KOLOR.linia} stroke={i === 0 ? KOLOR.zielony : KOLOR.fiolet} strokeWidth="1.5" />
            <text x="98" y={y[i]! - 6} fontSize="12" fill={KOLOR.tekst}>
              Nazwa = <tspan fontWeight="700" fill={k.linia === 2 && ob.nazwa === "3b" ? KOLOR.zolty : KOLOR.tekst}>&quot;{ob.nazwa}&quot;</tspan>
            </text>
            <text x="98" y={y[i]! + 14} fontSize="12" fill={KOLOR.tekst}>Uczniowie ●</text>
            <line x1="170" y1={y[i]! + 10} x2="229" y2={y[ob.lista]! + (i !== ob.lista ? 12 : 0)} stroke={KOLOR.blady} strokeWidth="1.8" markerEnd="url(#kopia-grot)" />
          </g>
        ))}
        {k.listy.map((l, i) => (
          <g key={i}>
            <rect x="232" y={y[i]! - 22} width="92" height="44" rx="8" fill={KOLOR.linia} stroke={wspolna ? KOLOR.czerwony : i === 0 ? KOLOR.zielony : KOLOR.fiolet} strokeWidth="1.5" />
            <text x="278" y={y[i]! + 4} textAnchor="middle" fontSize="12" fontWeight="700" fill={k.linia === 3 && l.includes("Ola") ? KOLOR.zolty : KOLOR.tekst}>
              {l.join(", ")}
            </text>
          </g>
        ))}
        {wspolna && (
          <text x="277" y="92" textAnchor="middle" fontSize="11" fontWeight="700" fill={KOLOR.czerwony}>
            wspólna dla a i b
          </text>
        )}
      </svg>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

"use client";

import { useMemo, useState } from "react";
import { krokiStruktury } from "@/lib/teoria/kroki2";
import { Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const OPCJE = [
  { id: "stos", nazwa: "Stos (LIFO)" },
  { id: "kolejka", nazwa: "Kolejka (FIFO)" },
] as const;
const ELEMENTY = [3, 7, 1];
const [SZER, WYS] = [300, 190];
const KLOCEK = 44;

export function StosKolejka({ opis }: { opis: string }) {
  const [rodzaj, setRodzaj] = useState<"stos" | "kolejka">("stos");
  const kroki = useMemo(() => krokiStruktury(rodzaj), [rodzaj]);
  const o = useOdtwarzacz(kroki.length, 1900);
  const k = kroki[o.krok]!;
  const stos = rodzaj === "stos";

  // gdzie stoi klocek: czeka, jest w środku albo już wyszedł
  const miejsce = (x: number): { x: number; y: number; widac: boolean } => {
    const i = k.w.indexOf(x);
    if (stos) {
      if (i >= 0) return { x: 128, y: 130 - i * 50, widac: true };
      if (k.wyszly.includes(x)) return { x: 236, y: 60, widac: true };
      return { x: 128, y: -10, widac: false };
    }
    if (i >= 0) return { x: 72 + i * 56, y: 78, widac: true };
    if (k.wyszly.includes(x)) return { x: 4, y: 78, widac: true };
    return { x: 256, y: 78, widac: false };
  };

  return (
    <Ramka tytul="Animacja: stos i kolejka" opis={opis}>
      <Wybor etykieta="Struktura danych" opcje={OPCJE} wartosc={rodzaj} onZmiana={(id) => { setRodzaj(id); o.odNowa(); }} />
      <div className="mx-auto" style={{ maxWidth: SZER }}>
        <svg viewBox={`0 0 ${SZER} ${WYS}`} className="block w-full" aria-hidden>
          {stos ? (
            <>
              <path d="M118 20V182H182V20" fill="none" stroke="#38bdf8" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
              <text x="104" y="160" textAnchor="end" fontSize="12" fill="#9aaebb">dno</text>
              {k.w.length > 0 && (
                <text x="104" y={156 - (k.w.length - 1) * 50} dy={k.w.length === 1 ? -14 : 0} textAnchor="end" fontSize="12" fontWeight="700" fill="#38bdf8">
                  wierzch →
                </text>
              )}
              <text x="258" y="124" textAnchor="middle" fontSize="12" fill="#9aaebb">zdjęty</text>
            </>
          ) : (
            <>
              <path d="M62 66H244M62 134H244" stroke="#38bdf8" strokeWidth="3" strokeLinecap="round" />
              <text x="66" y="156" fontSize="12" fontWeight="700" fill="#38bdf8">↑ przód</text>
              <text x="240" y="156" textAnchor="end" fontSize="12" fontWeight="700" fill="#38bdf8">koniec ↑</text>
              <text x="26" y="58" textAnchor="middle" fontSize="12" fill="#9aaebb">wyszedł</text>
              <text x="153" y="50" textAnchor="middle" fontSize="12" fill="#9aaebb">← kierunek ruchu</text>
            </>
          )}
          {ELEMENTY.map((x) => {
            const m = miejsce(x);
            const wyrozniony = k.wyrozniony === x;
            return (
              <g
                key={x}
                className="transition-all duration-700 ease-in-out motion-reduce:transition-none"
                style={{ transform: `translate(${m.x}px, ${m.y}px)`, opacity: m.widac ? (k.wyszly.includes(x) && !wyrozniony ? 0.45 : 1) : 0 }}
              >
                <rect width={KLOCEK} height={KLOCEK} rx="8" fill={wyrozniony ? "#fbbf24" : "#2de2c1"} />
                <text x={KLOCEK / 2} y={KLOCEK / 2 + 6} textAnchor="middle" fontSize="18" fontWeight="700" fill="#070c11">
                  {x}
                </text>
              </g>
            );
          })}
        </svg>
      </div>
      <div className="flex flex-wrap gap-x-6 gap-y-1 text-xs">
        <span>
          <span className="text-muted">operacja: </span>
          <strong className="font-mono text-sm text-warn">{k.kod ?? "–"}</strong>
        </span>
        <span>
          <span className="text-muted">zwraca: </span>
          <strong className="font-mono text-sm">{k.zwrot ?? "–"}</strong>
        </span>
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

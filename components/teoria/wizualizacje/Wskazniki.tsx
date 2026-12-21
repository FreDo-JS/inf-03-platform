"use client";

import { useMemo } from "react";
import { ADRES_X, ADRES_Y, KOD_WSKAZNIKI, krokiWskaznikow } from "@/lib/teoria/kroki";
import { KOLOR, Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

const POLA = [
  { id: "x", x: 10, adres: ADRES_X },
  { id: "y", x: 120, adres: ADRES_Y },
  { id: "p", x: 230, adres: "0x1008" },
] as const;

export function Wskazniki({ opis }: { opis: string }) {
  const kroki = useMemo(() => krokiWskaznikow(), []);
  const o = useOdtwarzacz(kroki.length, 2400);
  const k = kroki[o.krok]!;
  const wartosc = {
    x: k.x === null ? "" : String(k.x),
    y: k.y === null ? "" : String(k.y),
    p: k.p === null ? "" : k.p === "x" ? ADRES_X : ADRES_Y,
  };
  const cel = k.p === "y" ? 165 : 55;

  return (
    <Ramka tytul="Animacja: wskaźnik i pamięć" opis={opis}>
      <div className="grid gap-3 sm:grid-cols-[1.3fr_1fr]">
        <div className="rounded-lg bg-[#1a1b26] py-2 font-mono text-xs">
          {KOD_WSKAZNIKI.map((l, i) => (
            <div
              key={l}
              className={`border-l-2 px-3 py-0.5 transition-colors duration-300 ${
                k.linia === i ? "border-warn bg-warn/15 text-fg" : "border-transparent text-muted"
              }`}
            >
              {l}
            </div>
          ))}
        </div>
        <div className="min-h-[5.5rem] rounded-lg border border-line bg-black/60 p-2.5 font-mono text-xs">
          <div className="mb-1 font-sans text-[10px] text-muted">ekran</div>
          {k.ekran.map((e, i) => (
            <div key={i} className="text-accent">{e}</div>
          ))}
        </div>
      </div>
      <svg viewBox="0 0 330 150" className="mx-auto block w-full max-w-lg" aria-hidden>
        <defs>
          <marker id="wiz-grot" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" markerHeight="7" orient="auto">
            <path d="M0 0 10 5 0 10z" fill={KOLOR.fiolet} />
          </marker>
        </defs>
        {k.p !== null && (
          <path
            d={`M 275 52 C 275 0, ${cel} 0, ${cel} 48`}
            fill="none"
            stroke={KOLOR.fiolet}
            strokeWidth="3"
            markerEnd="url(#wiz-grot)"
            style={{ transition: "d .5s ease-in-out" }}
          />
        )}
        {POLA.map((f) => {
          const jest = wartosc[f.id] !== "";
          const aktywne = k.aktywne.includes(f.id);
          return (
            <g key={f.id} opacity={jest ? 1 : 0.35} style={{ transition: "opacity .4s" }}>
              <rect
                x={f.x}
                y="54"
                width="90"
                height="48"
                rx="7"
                fill={aktywne ? "rgba(251,191,36,.2)" : KOLOR.tlo}
                stroke={aktywne ? KOLOR.zolty : f.id === "p" ? KOLOR.fiolet : KOLOR.niebieski}
                strokeWidth="2"
                strokeDasharray={jest ? undefined : "5 4"}
                style={{ transition: "fill .3s, stroke .3s" }}
              />
              <text x={f.x + 45} y="84" textAnchor="middle" fontSize={f.id === "p" ? 16 : 20} fontWeight="700" fill={KOLOR.tekst} fontFamily="monospace">
                {wartosc[f.id]}
              </text>
              <text x={f.x + 45} y="121" textAnchor="middle" fontSize="15" fontWeight="700" fill={KOLOR.tekst} fontFamily="monospace">
                {f.id}
              </text>
              <text x={f.x + 45} y="138" textAnchor="middle" fontSize="11" fill={KOLOR.blady} fontFamily="monospace">
                {f.adres}
              </text>
            </g>
          );
        })}
      </svg>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

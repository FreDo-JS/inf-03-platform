"use client";

import { CWIARTKI, punktSpirali } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

const SKOK = 9.4;
const ILE = 12;
const S = 150; // środek
const droga = (a: number, b: number) =>
  Array.from({ length: (b - a) * 20 + 1 }, (_, i) => punktSpirali(a + i / 20, SKOK))
    .map(([x, y], i) => `${i ? "L" : "M"}${(S + x).toFixed(1)} ${(S + y).toFixed(1)}`)
    .join("");
const WERSJE = ["prototyp", "druga wersja", "wersja końcowa"];
const CO = [
  (p: number) => (p === 0 ? "Ustalamy, co system ma robić i jakie są możliwe rozwiązania." : "Doprecyzowujemy cele na podstawie uwag klienta."),
  () => "Szukamy tego, co może pójść źle, i sprawdzamy to, często na prototypie.",
  (p: number) => `Powstaje i jest testowana kolejna wersja: ${WERSJE[p]}.`,
  (p: number) => (p === 2 ? "Klient odbiera produkt. Projekt się kończy." : "Klient ocenia wersję, a my planujemy następną pętlę."),
];
const ROGI = [
  { x: 6, y: 14, kotwica: "start" },
  { x: 294, y: 14, kotwica: "end" },
  { x: 294, y: 294, kotwica: "end" },
  { x: 6, y: 294, kotwica: "start" },
] as const;

export function ModelSpiralny({ opis }: { opis: string }) {
  const o = useOdtwarzacz(ILE + 1, 1900);
  const teraz = o.krok - 1;
  const cw = teraz < 0 ? -1 : teraz % 4;
  const petla = Math.floor(Math.max(0, teraz) / 4);
  const [x, y] = punktSpirali(o.krok, SKOK);
  return (
    <Ramka tytul="Animacja: model spiralny" opis={opis}>
      <svg viewBox="0 0 300 300" className="mx-auto block w-full max-w-sm" aria-hidden>
        {[[0, 0], [S, 0], [S, S], [0, S]].map(([rx, ry], i) => (
          <rect key={i} x={rx} y={ry} width={S} height={S} fill={cw === i ? "#1c2f3a" : "#0d151c"} className="transition-colors duration-500" />
        ))}
        <path d={`M${S} 0V300M0 ${S}H300`} stroke={KOLOR.szary} strokeWidth="1.5" />
        <path d={droga(0, ILE)} fill="none" stroke={KOLOR.linia} strokeWidth="5" />
        {Array.from({ length: o.krok }, (_, i) => (
          <path key={i} d={droga(i, i + 1)} fill="none" stroke={[KOLOR.niebieski, KOLOR.fiolet, KOLOR.zielony][Math.floor(i / 4)]} strokeWidth="5" strokeLinecap="round" />
        ))}
        <circle r="8" fill={KOLOR.zolty} stroke={KOLOR.tlo} strokeWidth="2" cx={S + x} cy={S + y} />
        {CWIARTKI.map((c, i) => (
          <text key={c} x={ROGI[i]!.x} y={ROGI[i]!.y} textAnchor={ROGI[i]!.kotwica} fontSize="12" fontWeight="700" fill={cw === i ? KOLOR.zolty : KOLOR.blady} stroke="#0d151c" strokeWidth="3" paintOrder="stroke">
            {i + 1}. {c}
          </text>
        ))}
      </svg>
      <Sterowanie
        o={o}
        opis={
          teraz < 0
            ? "Projekt rusza od środka. Każda pętla mija te same cztery ćwiartki, a im dalej od środka, tym większy koszt."
            : `Pętla ${petla + 1}, ${CWIARTKI[cw]!.toLowerCase()}. ${CO[cw]!(petla)}`
        }
      />
    </Ramka>
  );
}

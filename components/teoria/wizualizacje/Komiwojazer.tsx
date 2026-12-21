"use client";

import { useMemo, useState } from "react";
import { dlugoscTrasy, macierz, MIASTA, najblizszySasiad, najlepszaTrasa } from "@/lib/teoria/kroki2";
import { KOLOR, Legenda, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

// Rzut na płaszczyznę: stopień długości jest w Polsce ok. 0,62 stopnia szerokości.
const PUNKTY = MIASTA.map((m) => ({ x: 24 + (m.dl - 16.93) * 0.62 * 78, y: 22 + (54.35 - m.szer) * 50 }));
const ODL = macierz(MIASTA);
const NAJLEPSZA = najlepszaTrasa(ODL);
const NAJ_KM = dlugoscTrasy(ODL, NAJLEPSZA);
const km = (x: number) => `${x.toLocaleString("pl-PL")} km`;

export function Komiwojazer({ opis }: { opis: string }) {
  const [start, setStart] = useState(0);
  const trasa = useMemo(() => najblizszySasiad(ODL, start), [start]);
  // start, każdy przejazd, porównanie z najlepszą trasą
  const o = useOdtwarzacz(trasa.length + 1, 1800);
  const porownanie = o.krok === trasa.length;
  const przejechane = trasa.slice(0, Math.min(o.krok, trasa.length - 1) + 1);
  const tu = przejechane.at(-1)!;
  const suma = dlugoscTrasy(ODL, przejechane);
  const roznica = dlugoscTrasy(ODL, trasa) - NAJ_KM;
  const n = (i: number) => MIASTA[i]!.nazwa;
  const poprzednie = przejechane.at(-2) ?? start;
  const opisKroku = porownanie
    ? roznica > 0
      ? `Wyszło o ${km(roznica)} więcej niż w najlepszej trasie. Heurystyka jest szybka, ale nie gwarantuje ideału.`
      : "Tym razem heurystyka trafiła w najlepszą długość. Z innego startu wychodzi gorzej."
    : o.krok === 0
      ? `Start: ${n(start)}. Zawsze jedziemy do najbliższego miasta, w którym jeszcze nas nie było.`
      : o.krok === trasa.length - 1
        ? `Wszystko odwiedzone, wracamy do startu: ${n(tu)}, ${km(ODL[poprzednie]![tu]!)}.`
        : `Najbliżej jest ${n(tu)}: ${km(ODL[poprzednie]![tu]!)}.`;
  const linia = (t: number[]) => t.map((i) => `${PUNKTY[i]!.x},${PUNKTY[i]!.y}`).join(" ");
  const odwiedzone = new Set(przejechane);

  return (
    <Ramka tytul="Animacja: komiwojażer i najbliższy sąsiad" opis={opis}>
      <div className="text-xs">
        <div className="mb-1 text-muted">Miasto startowe:</div>
        <Wybor
          etykieta="Miasto startowe"
          opcje={MIASTA.map((m, i) => ({ id: String(i), nazwa: m.nazwa }))}
          wartosc={String(start)}
          onZmiana={(id) => { setStart(Number(id)); o.odNowa(); }}
        />
      </div>
      <svg viewBox="0 -8 340 272" className="mx-auto block w-full max-w-md" aria-hidden>
        {porownanie && <polyline points={linia(NAJLEPSZA)} fill="none" stroke={KOLOR.zielony} strokeWidth="8" strokeLinejoin="round" opacity="0.45" />}
        {!porownanie && o.krok < trasa.length - 1 && PUNKTY.map((p, i) =>
          odwiedzone.has(i) ? null : <line key={i} x1={PUNKTY[tu]!.x} y1={PUNKTY[tu]!.y} x2={p.x} y2={p.y} stroke={KOLOR.szary} strokeDasharray="4 5" />,
        )}
        <polyline points={linia(przejechane)} fill="none" stroke={KOLOR.zolty} strokeWidth="3" strokeLinejoin="round" />
        {PUNKTY.map((p, i) => {
          const zLewej = p.x > 250;
          return (
            <g key={i}>
              <circle cx={p.x} cy={p.y} r={i === tu && !porownanie ? 9 : 6.5} fill={i === start ? KOLOR.fiolet : odwiedzone.has(i) ? KOLOR.zolty : KOLOR.niebieski} />
              <text x={p.x} y={p.y + (zLewej || i === 0 || i === 1 || i === 3 ? -12 : 21)} textAnchor={p.x < 40 ? "start" : "middle"} fontSize="12" fontWeight="600" fill={KOLOR.tekst} stroke="#0d151c" strokeWidth="3" paintOrder="stroke">
                {n(i)}
              </text>
            </g>
          );
        })}
      </svg>
      <Legenda
        pozycje={[
          { kolor: KOLOR.zolty, nazwa: `sąsiad: ${km(suma)}` },
          { kolor: KOLOR.zielony, nazwa: `najlepsza: ${porownanie ? km(NAJ_KM) : "?"}` },
        ]}
      />
      <Sterowanie o={o} opis={opisKroku} />
      <div className="text-xs text-muted">Odległości w linii prostej, w zaokrągleniu do kilometra.</div>
    </Ramka>
  );
}

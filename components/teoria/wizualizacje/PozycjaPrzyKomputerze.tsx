"use client";

import { useState } from "react";
import { KOLOR, Ramka, Wybor } from "./wspolne";

type P = [number, number];
type Poza = {
  bark: P; lokiec: P; dlon: P; biodro: P; kolano: P; kostka: P; palce: P; glowa: P; oko: P;
  tulow: string;
  /** górna krawędź i środek ekranu */
  ekran: { x: number; y: number; h: number };
  odleglosc: string;
  punkty: { p: P; t: string }[];
};

const DOBRZE: Poza = {
  bark: [118, 104], lokiec: [120, 152], dlon: [178, 152], biodro: [120, 184], kolano: [184, 184], kostka: [184, 258], palce: [208, 264],
  glowa: [124, 66], oko: [139, 62],
  tulow: "M120 184C117 160 117 130 118 104",
  ekran: { x: 252, y: 62, h: 66 },
  odleglosc: "40–75 cm",
  punkty: [
    { p: [168, 33], t: "Oczy 40–75 cm od ekranu, mniej więcej na długość ręki." },
    { p: [272, 62], t: "Górna krawędź ekranu na wysokości oczu lub trochę niżej, wzrok lekko w dół." },
    { p: [74, 128], t: "Plecy oparte, podparty odcinek lędźwiowy, barki luźno." },
    { p: [108, 170], t: "Łokcie przy tułowiu, zgięte ok. 90°, przedramiona poziomo." },
    { p: [178, 134], t: "Nadgarstki proste, w linii przedramienia." },
    { p: [204, 192], t: "Uda poziomo, kolana zgięte ok. 90°." },
    { p: [222, 250], t: "Całe stopy na podłodze albo na podnóżku." },
  ],
};
const ZLE: Poza = {
  bark: [152, 116], lokiec: [162, 164], dlon: [204, 140], biodro: [128, 184], kolano: [194, 178], kostka: [150, 244], palce: [166, 262],
  glowa: [184, 88], oko: [199, 86],
  tulow: "M128 184C104 158 116 122 152 116",
  ekran: { x: 252, y: 104, h: 48 },
  odleglosc: "za blisko",
  punkty: [
    { p: [226, 66], t: "Oczy za blisko ekranu, wzrok szybko się męczy." },
    { p: [272, 104], t: "Ekran za nisko, więc głowa wysuwa się do przodu („szyja smartfonowa”)." },
    { p: [92, 142], t: "Garbienie się, plecy nie dotykają oparcia." },
    { p: [146, 176], t: "Łokcie odsunięte od tułowia, przedramiona bez podparcia." },
    { p: [196, 122], t: "Nadgarstki wygięte w górę." },
    { p: [212, 186], t: "Siedzenie na brzegu krzesła, ucisk pod kolanami." },
    { p: [182, 246], t: "Stopy podwinięte pod krzesło." },
  ],
};

export function PozycjaPrzyKomputerze({ opis }: { opis: string }) {
  const [wariant, setWariant] = useState<"dobrze" | "zle">("dobrze");
  const ok = wariant === "dobrze";
  const z = ok ? DOBRZE : ZLE;
  const kolor = ok ? KOLOR.zielony : KOLOR.czerwony;
  const l = (...p: P[]) => "M" + p.map((q) => q.join(" ")).join("L");
  const { ekran: e } = z;
  return (
    <Ramka tytul="Rysunek: jak usiąść przy komputerze" opis={opis}>
      <Wybor
        etykieta="Pozycja"
        opcje={[
          { id: "dobrze", nazwa: "Prawidłowo" },
          { id: "zle", nazwa: "Typowe błędy" },
        ]}
        wartosc={wariant}
        onZmiana={setWariant}
      />
      <svg viewBox="40 18 280 262" className="mx-auto block w-full max-w-md" aria-hidden>
        <path d="M44 270H316" stroke={KOLOR.szary} strokeWidth="3" />
        {/* krzesło z podstawą na kółkach */}
        <g stroke={KOLOR.szary} strokeWidth="7" strokeLinecap="round" strokeLinejoin="round" fill="none">
          <path d="M98 104C92 130 104 150 98 172L102 200H162" />
          <path d="M130 200V244" strokeWidth="6" />
          <path d="M98 258L130 244L162 258" strokeWidth="5" />
        </g>
        {[98, 130, 162].map((x) => (
          <circle key={x} cx={x} cy="264" r="5" fill={KOLOR.szary} />
        ))}
        {/* biurko, klawiatura, monitor */}
        <path d="M168 162H306M298 162V268" stroke="#8a6d4b" strokeWidth="7" strokeLinecap="round" />
        <path d="M176 156H214" stroke={KOLOR.blady} strokeWidth="4" strokeLinecap="round" />
        <path d={`M${e.x + 5} ${e.y + e.h - 6}V157M${e.x - 8} 157H${e.x + 20}`} stroke={KOLOR.blady} strokeWidth="4" strokeLinecap="round" />
        <rect x={e.x} y={e.y} width="8" height={e.h} rx="2" fill={KOLOR.niebieski} />
        {/* linia wzroku */}
        <path d={`M${z.oko[0]} ${z.oko[1]}L${e.x} ${e.y + e.h * 0.35}`} stroke={kolor} strokeWidth="1.5" strokeDasharray="4 4" />
        <path d={`M${z.oko[0]} ${ok ? 44 : 68}H${e.x}M${z.oko[0]} ${ok ? 39 : 63}v10M${e.x} ${ok ? 39 : 63}v10`} stroke={kolor} strokeWidth="1.5" />
        <text x={(z.oko[0] + e.x) / 2 + (ok ? 12 : 0)} y={ok ? 37 : 54} textAnchor="middle" fontSize="12" fontWeight="700" fill={kolor}>
          {z.odleglosc}
        </text>
        {/* postać */}
        <g stroke={KOLOR.tekst} strokeLinecap="round" strokeLinejoin="round" fill="none">
          <path d={l(z.biodro, z.kolano, z.kostka)} strokeWidth="19" opacity=".9" />
          <path d={l(z.kostka, z.palce)} strokeWidth="11" opacity=".9" />
          <path d={z.tulow} strokeWidth="27" />
          <path d={l(z.bark, z.glowa)} strokeWidth="11" />
          <path d={l(z.bark, z.lokiec, z.dlon)} strokeWidth="11" stroke={kolor} />
        </g>
        <ellipse cx={z.glowa[0]} cy={z.glowa[1]} rx="17" ry="20" fill={KOLOR.tekst} />
        <circle cx={z.oko[0] - 4} cy={z.oko[1]} r="2.5" fill={KOLOR.tlo} />
        {ok && (
          <g stroke={KOLOR.zolty} strokeWidth="2" fill="none">
            <path d="M120 140h12v12M172 184v12h12" />
          </g>
        )}
        {z.punkty.map(({ p }, i) => (
          <g key={i}>
            <circle cx={p[0]} cy={p[1]} r="9" fill={kolor} stroke={KOLOR.tlo} strokeWidth="2" />
            <text x={p[0]} y={p[1] + 4} textAnchor="middle" fontSize="11" fontWeight="700" fill={KOLOR.tlo}>
              {i + 1}
            </text>
          </g>
        ))}
      </svg>
      <div className="grid gap-x-5 gap-y-1.5 text-xs sm:grid-cols-2" aria-live="polite">
        {z.punkty.map(({ t }, i) => (
          <div key={i} className="flex gap-2 leading-snug">
            <span className={`font-mono font-bold ${ok ? "text-accent" : "text-danger"}`}>{i + 1}</span>
            <span>{t}</span>
          </div>
        ))}
      </div>
    </Ramka>
  );
}

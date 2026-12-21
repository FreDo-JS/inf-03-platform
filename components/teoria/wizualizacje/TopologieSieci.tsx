"use client";

import { useState } from "react";
import { KOLOR, Legenda, Ramka, Wybor } from "./wspolne";

type P = [number, number];
type Siec = {
  nazwa: string;
  komputery: P[];
  kable: [P, P][];
  /** przerwany kabel */
  przerwany: number;
  /** komputery bez łączności po przerwaniu kabla */
  odciete: number[];
  przelacznik?: P;
  sprawna: string;
  awaria: string;
};

const SRODEK: P = [80, 62];
const GWIAZDA: P[] = [[80, 16], [136, 44], [118, 106], [42, 106], [24, 44]];
const KOLO: P[] = [[80, 16], [132, 50], [112, 106], [48, 106], [28, 50]];
const MAGISTRALA: P[] = [[34, 30], [80, 30], [126, 30], [57, 96], [103, 96]];

const SIECI: Siec[] = [
  {
    nazwa: "Gwiazda",
    komputery: GWIAZDA,
    kable: GWIAZDA.map((p) => [p, SRODEK]),
    przerwany: 1,
    odciete: [1],
    przelacznik: SRODEK,
    sprawna: "Każdy komputer ma własny kabel do przełącznika.",
    awaria: "Odpada tylko jeden komputer. Gdyby padł przełącznik, stanęłaby cała sieć.",
  },
  {
    nazwa: "Magistrala",
    komputery: MAGISTRALA,
    kable: [
      [[12, 63], [91, 63]],
      [[91, 63], [148, 63]],
      ...MAGISTRALA.map(([x, y]): [P, P] => [[x, y], [x, 63]]),
    ],
    przerwany: 0,
    odciete: [0, 1, 2, 3, 4],
    sprawna: "Wszystkie komputery wiszą na jednym wspólnym kablu.",
    awaria: "Przerwany wspólny kabel psuje całą sieć.",
  },
  {
    nazwa: "Pierścień",
    komputery: KOLO,
    kable: KOLO.map((p, i): [P, P] => [p, KOLO[(i + 1) % KOLO.length]!]),
    przerwany: 1,
    odciete: [0, 1, 2, 3, 4],
    sprawna: "Dane krążą po kole w jednym kierunku, od sąsiada do sąsiada.",
    awaria: "Dane nie obejdą koła, więc zwykły pierścień przestaje działać.",
  },
  {
    nazwa: "Siatka",
    komputery: KOLO,
    kable: KOLO.flatMap((p, i) => KOLO.slice(i + 1).map((q): [P, P] => [p, q])),
    przerwany: 0,
    odciete: [],
    sprawna: "Każdy z każdym (pełna siatka), dużo kabli.",
    awaria: "Nic się nie dzieje, dane idą inną drogą.",
  },
];

export function TopologieSieci({ opis }: { opis: string }) {
  const [stan, setStan] = useState<"sprawna" | "awaria">("sprawna");
  const awaria = stan === "awaria";
  return (
    <Ramka tytul="Rysunek: cztery topologie" opis={opis}>
      <Wybor
        etykieta="Stan sieci"
        opcje={[
          { id: "sprawna", nazwa: "Sieć sprawna" },
          { id: "awaria", nazwa: "Przerwij jeden kabel" },
        ]}
        wartosc={stan}
        onZmiana={setStan}
      />
      <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        {SIECI.map((s) => {
          const [a, b] = s.kable[s.przerwany]!;
          const [mx, my] = [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2];
          return (
            <div key={s.nazwa}>
              <svg viewBox="0 0 160 124" className="block w-full rounded-lg border border-line bg-bg/60" aria-hidden>
                {s.kable.map(([p, q], i) => {
                  const zerwany = awaria && i === s.przerwany;
                  return (
                    <line
                      key={i}
                      x1={p[0]}
                      y1={p[1]}
                      x2={q[0]}
                      y2={q[1]}
                      stroke={zerwany ? KOLOR.czerwony : KOLOR.niebieski}
                      strokeWidth={s.nazwa === "Magistrala" && i < 2 ? 5 : 2.5}
                      strokeDasharray={zerwany ? "4 5" : undefined}
                    />
                  );
                })}
                {s.przelacznik && (
                  <g>
                    <rect x={s.przelacznik[0] - 19} y={s.przelacznik[1] - 9} width="38" height="18" rx="4" fill={KOLOR.fiolet} />
                    <text x={s.przelacznik[0]} y={s.przelacznik[1] + 4} textAnchor="middle" fontSize="10" fontWeight="700" fill={KOLOR.tlo}>
                      switch
                    </text>
                  </g>
                )}
                {s.komputery.map(([x, y], i) => {
                  const bez = awaria && s.odciete.includes(i);
                  return (
                    <g key={i} style={{ transition: "opacity .3s" }}>
                      <rect x={x - 12} y={y - 10} width="24" height="16" rx="2.5" fill={KOLOR.tlo} stroke={bez ? KOLOR.czerwony : KOLOR.zielony} strokeWidth="2.5" />
                      <path d={`M${x} ${y + 6}v4M${x - 7} ${y + 11}h14`} stroke={bez ? KOLOR.czerwony : KOLOR.zielony} strokeWidth="2.5" />
                    </g>
                  );
                })}
                {awaria && (
                  <path d={`M${mx - 6} ${my - 6}l12 12M${mx + 6} ${my - 6}l-12 12`} stroke={KOLOR.czerwony} strokeWidth="4" strokeLinecap="round" />
                )}
              </svg>
              <div className="mt-1.5 text-xs font-semibold">{s.nazwa}</div>
              <div className="text-xs leading-snug text-muted">{awaria ? s.awaria : s.sprawna}</div>
            </div>
          );
        })}
      </div>
      <Legenda
        pozycje={[
          { kolor: KOLOR.zielony, nazwa: "ma łączność" },
          { kolor: KOLOR.czerwony, nazwa: "bez łączności" },
        ]}
      />
    </Ramka>
  );
}

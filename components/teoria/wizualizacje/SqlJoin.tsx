"use client";

import { useMemo, useState } from "react";
import { KLASY, krokiZlaczenia, UCZNIOWIE, type RodzajZlaczenia } from "@/lib/teoria/kroki";
import { KOLOR, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const WIERSZ = 32;

function Tabela({ nazwa, kolumny, wiersze, podswietlony, para }: {
  nazwa: string;
  kolumny: string[];
  wiersze: (string | null)[][];
  podswietlony: number | null;
  para: boolean;
}) {
  return (
    <div role="table" aria-label={nazwa} className="min-w-0 flex-1 overflow-hidden rounded-lg border border-line text-xs">
      <div role="row" className="flex bg-white/[0.05] font-mono text-muted" style={{ height: WIERSZ }}>
        {kolumny.map((k) => (
          <div key={k} role="columnheader" className="flex min-w-0 flex-1 items-center truncate px-1.5 sm:px-2.5">{k}</div>
        ))}
      </div>
      {wiersze.map((w, i) => (
        <div
          key={i}
          role="row"
          className="flex border-t border-line transition-colors duration-300"
          style={{ height: WIERSZ, background: podswietlony === i ? (para ? "rgba(45,226,193,.25)" : "rgba(251,113,133,.22)") : undefined }}
        >
          {w.map((x, j) => (
            <div key={j} role="cell" className={`flex min-w-0 flex-1 items-center px-1.5 sm:px-2.5 ${x === null ? "italic text-warn" : ""}`}>
              {x ?? "NULL"}
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}

export function SqlJoin({ opis }: { opis: string }) {
  const [rodzaj, setRodzaj] = useState<RodzajZlaczenia>("INNER");
  const kroki = useMemo(() => krokiZlaczenia(rodzaj), [rodzaj]);
  const o = useOdtwarzacz(kroki.length, 2000);
  const k = kroki[o.krok]!;
  const ySrodek = (i: number) => WIERSZ * (i + 1.5) + 1;

  return (
    <Ramka tytul="Animacja: jak JOIN łączy wiersze" opis={opis}>
      <Wybor
        mono
        etykieta="Rodzaj złączenia"
        opcje={(["INNER", "LEFT", "RIGHT"] as const).map((id) => ({ id, nazwa: `${id} JOIN` }))}
        wartosc={rodzaj}
        onZmiana={(id) => {
          setRodzaj(id);
          o.odNowa();
        }}
      />
      <div className="overflow-x-auto rounded-lg bg-[#1a1b26] px-3 py-2 font-mono text-xs leading-relaxed">
        SELECT u.imie, k.nazwa
        <br />
        FROM uczniowie u <strong className="text-accent">{rodzaj} JOIN</strong> klasy k
        <br />
        ON u.klasa_id = k.id;
      </div>
      <div>
        <div className="mb-1 flex text-xs font-semibold">
          <span className="flex-1">uczniowie (lewa)</span>
          <span className="w-10 sm:w-20" />
          <span className="flex-1">klasy (prawa)</span>
        </div>
        <div className="flex items-start">
          <Tabela
            nazwa="uczniowie"
            kolumny={["imie", "klasa_id"]}
            wiersze={UCZNIOWIE.map((u) => [u.imie, u.klasaId === null ? null : String(u.klasaId)])}
            podswietlony={k.uczen}
            para={k.para || rodzaj === "LEFT"}
          />
          <svg aria-hidden className="w-10 shrink-0 sm:w-20" height={WIERSZ * 5 + 5} viewBox={`0 0 100 ${WIERSZ * 5 + 5}`} preserveAspectRatio="none">
            {k.uczen !== null && k.klasa !== null && (
              <line x1="0" y1={ySrodek(k.uczen)} x2="100" y2={ySrodek(k.klasa)} stroke={KOLOR.zielony} strokeWidth="3" vectorEffect="non-scaling-stroke" />
            )}
          </svg>
          <Tabela
            nazwa="klasy"
            kolumny={["id", "nazwa"]}
            wiersze={KLASY.map((x) => [String(x.id), x.nazwa])}
            podswietlony={k.klasa}
            para={k.para || rodzaj === "RIGHT"}
          />
        </div>
      </div>
      <div>
        <div className="mb-1 text-xs font-semibold">
          Wynik zapytania <span className="font-normal text-muted">(wierszy: {k.wynik.length})</span>
        </div>
        <div style={{ minHeight: WIERSZ * 6 }}>
          <Tabela
            nazwa="Wynik zapytania"
            kolumny={["imie", "nazwa"]}
            wiersze={k.wynik.map((w) => [w.imie, w.klasa])}
            podswietlony={k.wynik.length > (kroki[o.krok - 1]?.wynik.length ?? 0) ? k.wynik.length - 1 : null}
            para
          />
        </div>
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

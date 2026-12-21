"use client";

import { useMemo, useState, type ReactNode } from "react";
import { krokiSumy, type BlokSumy } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const OPCJE = [
  { id: "ksztalty", nazwa: "Kształty bloków" },
  { id: "petla", nazwa: "Pętla krok po kroku" },
] as const;

type Ksztalt = "owal" | "prostokat" | "rownoleglobok" | "romb" | "kolo";

function Blok({ x, y, s, w, ksztalt, tekst, aktywny = false }: { x: number; y: number; s: number; w: number; ksztalt: Ksztalt; tekst: ReactNode; aktywny?: boolean }) {
  const styl = {
    fill: aktywny ? KOLOR.zolty : "#131e28",
    stroke: { owal: KOLOR.zielony, prostokat: KOLOR.niebieski, rownoleglobok: KOLOR.fiolet, romb: KOLOR.zolty, kolo: KOLOR.blady }[ksztalt],
    strokeWidth: 2,
    className: "transition-colors duration-300",
  };
  const [l, g] = [x - s / 2, y - w / 2];
  return (
    <g>
      {ksztalt === "owal" && <rect x={l} y={g} width={s} height={w} rx={w / 2} {...styl} />}
      {ksztalt === "prostokat" && <rect x={l} y={g} width={s} height={w} {...styl} />}
      {ksztalt === "rownoleglobok" && <path d={`M${l + 14} ${g}H${l + s}L${l + s - 14} ${g + w}H${l}z`} {...styl} />}
      {ksztalt === "romb" && <path d={`M${x} ${g}L${l + s} ${y}L${x} ${g + w}L${l} ${y}z`} {...styl} />}
      {ksztalt === "kolo" && <circle cx={x} cy={y} r={w / 2} {...styl} />}
      <text x={x} y={y + 4} textAnchor="middle" fontSize="12" fontWeight="600" fill={aktywny ? KOLOR.tlo : KOLOR.tekst}>
        {tekst}
      </text>
    </g>
  );
}

const SPIS: { ksztalt: Ksztalt; tekst: string; nazwa: string; rola: string }[] = [
  { ksztalt: "owal", tekst: "START", nazwa: "Owal", rola: "początek i koniec algorytmu" },
  { ksztalt: "prostokat", tekst: "x ← x + 1", nazwa: "Prostokąt", rola: "operacja: obliczenie, przypisanie" },
  { ksztalt: "rownoleglobok", tekst: "wczytaj n", nazwa: "Równoległobok", rola: "wejście lub wyjście danych" },
  { ksztalt: "romb", tekst: "a > b ?", nazwa: "Romb", rola: "decyzja: dwie strzałki, TAK i NIE" },
  { ksztalt: "kolo", tekst: "1", nazwa: "Małe kółko", rola: "łącznik: tu schemat się przerywa i biegnie dalej w drugim takim kółku" },
];

export function SchematBlokowy({ opis }: { opis: string }) {
  const [widok, setWidok] = useState<"ksztalty" | "petla">("ksztalty");
  const kroki = useMemo(() => krokiSumy(4), []);
  const o = useOdtwarzacz(kroki.length, 1900);
  const k = kroki[o.krok]!;
  const jest = (b: BlokSumy) => k.blok === b;

  return (
    <Ramka tytul={widok === "ksztalty" ? "Rysunek: bloki schematu" : "Animacja: suma liczb od 1 do n, dla n = 4"} opis={opis}>
      <Wybor etykieta="Widok" opcje={OPCJE} wartosc={widok} onZmiana={(id) => { setWidok(id); o.odNowa(); }} />
      {widok === "ksztalty" ? (
        <div className="grid gap-2.5 sm:grid-cols-2">
          {SPIS.map((b) => (
            <div key={b.nazwa} className="flex items-center gap-3 rounded-lg border border-line bg-bg/60 p-2">
              <svg viewBox="0 0 116 60" className="w-28 shrink-0" aria-hidden>
                <Blok x={58} y={30} s={108} w={b.ksztalt === "romb" ? 56 : b.ksztalt === "kolo" ? 30 : 38} ksztalt={b.ksztalt} tekst={b.tekst} />
              </svg>
              <div className="text-xs leading-snug">
                <strong>{b.nazwa}</strong>
                <div className="text-muted">{b.rola}</div>
              </div>
            </div>
          ))}
        </div>
      ) : (
        <>
          <svg viewBox="0 0 330 372" className="mx-auto block w-full max-w-sm" aria-hidden>
            <defs>
              <marker id="schemat-grot" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="7" markerHeight="7" orient="auto">
                <path d="M0 0L8 4L0 8z" fill={KOLOR.blady} />
              </marker>
            </defs>
            <g fill="none" stroke={KOLOR.blady} strokeWidth="1.8" markerEnd="url(#schemat-grot)">
              <path d="M110 32V46" />
              <path d="M110 82V96" />
              <path d="M110 142V166" />
              <path d="M110 246V282" />
              <path d="M110 318V338" />
              <path d="M160 207H190" />
              <path d="M262 184V154H113" stroke={jest("dodaj") ? KOLOR.zolty : KOLOR.blady} />
            </g>
            <text x="176" y="199" textAnchor="middle" fontSize="11" fontWeight="700" fill={KOLOR.zielony}>TAK</text>
            <text x="118" y="264" fontSize="11" fontWeight="700" fill={KOLOR.czerwony}>NIE</text>
            <text x="262" y="148" textAnchor="middle" fontSize="11" fill={KOLOR.blady}>wraca do pytania</text>
            <Blok x={110} y={18} s={90} w={28} ksztalt="owal" tekst="START" aktywny={jest("start")} />
            <Blok x={110} y={65} s={120} w={32} ksztalt="rownoleglobok" tekst="wczytaj n" aktywny={jest("wczytaj")} />
            <Blok x={110} y={120} s={130} w={42} ksztalt="prostokat" tekst="suma ← 0, i ← 1" aktywny={jest("ustaw")} />
            <Blok x={110} y={207} s={100} w={76} ksztalt="romb" tekst="i ≤ n ?" aktywny={jest("warunek")} />
            <Blok x={262} y={207} s={132} w={46} ksztalt="prostokat" tekst="" aktywny={jest("dodaj")} />
            <g fontSize="12" fontWeight="600" textAnchor="middle" fill={jest("dodaj") ? KOLOR.tlo : KOLOR.tekst}>
              <text x="262" y="203">suma ← suma + i</text>
              <text x="262" y="219">i ← i + 1</text>
            </g>
            <Blok x={110} y={301} s={130} w={32} ksztalt="rownoleglobok" tekst="wypisz suma" aktywny={jest("wypisz")} />
            <Blok x={110} y={354} s={90} w={28} ksztalt="owal" tekst="STOP" aktywny={jest("stop")} />
          </svg>
          <div className="flex gap-6 text-xs">
            {([["n", o.krok > 0 ? 4 : null], ["i", k.i], ["suma", k.suma]] as const).map(([nazwa, v]) => (
              <span key={nazwa}>
                <span className="text-muted">{nazwa} = </span>
                <strong className="font-mono text-sm text-accent">{v ?? "–"}</strong>
              </span>
            ))}
          </div>
          <Sterowanie o={o} opis={k.opis} />
        </>
      )}
    </Ramka>
  );
}

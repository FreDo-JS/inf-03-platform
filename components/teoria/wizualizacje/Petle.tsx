"use client";

import { useMemo, useState } from "react";
import { kodPetli, krokiPetli, type RodzajPetli } from "@/lib/teoria/kroki2";
import { Kod, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const RODZAJE = [
  { id: "for", nazwa: "for" },
  { id: "while", nazwa: "while" },
  { id: "do", nazwa: "do…while" },
] as const;
const STARTY = [
  { id: "1", nazwa: "i = 1" },
  { id: "7", nazwa: "i = 7 (warunek od razu fałszywy)" },
] as const;

export function Petle({ opis }: { opis: string }) {
  const [rodzaj, setRodzaj] = useState<RodzajPetli>("for");
  const [start, setStart] = useState<"1" | "7">("1");
  const kroki = useMemo(() => krokiPetli(rodzaj, Number(start)), [rodzaj, start]);
  const o = useOdtwarzacz(kroki.length, 1600);
  const k = kroki[o.krok]!;
  const linie = kodPetli(rodzaj, Number(start)).map((l, i) => (
    <span key={i}>
      {l.map(([t, czesc], j) => (
        <span key={j} className={`rounded px-px py-0.5 transition-colors ${czesc === k.czesc ? "bg-warn text-bg" : czesc === "koniec" ? "text-muted" : ""}`}>
          {t}
        </span>
      ))}
    </span>
  ));

  return (
    <Ramka tytul="Animacja: obroty pętli" opis={opis}>
      <Wybor mono etykieta="Rodzaj pętli" opcje={RODZAJE} wartosc={rodzaj} onZmiana={(id) => { setRodzaj(id); o.odNowa(); }} />
      <Wybor mono etykieta="Wartość początkowa" opcje={STARTY} wartosc={start} onZmiana={(id) => { setStart(id); o.odNowa(); }} />
      <Kod linie={linie} />
      <div className="grid grid-cols-3 gap-2 text-center text-xs">
        <div className="rounded-lg border border-line bg-bg/60 p-2">
          <div className="text-muted">zmienna i</div>
          <div className="mt-1 font-mono text-xl font-bold text-accent2">{k.i}</div>
        </div>
        <div className="rounded-lg border border-line bg-bg/60 p-2">
          <div className="text-muted">warunek i &lt;= 3</div>
          <div className={`mt-1 text-xl font-bold ${k.spelniony === null ? "text-muted" : k.spelniony ? "text-accent" : "text-danger"}`}>
            {k.spelniony === null ? "–" : k.spelniony ? "prawda" : "fałsz"}
          </div>
        </div>
        <div className="rounded-lg border border-line bg-bg/60 p-2">
          <div className="text-muted">ekran</div>
          <div className="mt-1 min-h-7 font-mono text-xl font-bold">{k.ekran.join(" ")}</div>
        </div>
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

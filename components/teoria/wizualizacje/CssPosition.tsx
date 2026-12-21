"use client";

import { useRef, useState, type CSSProperties } from "react";
import { ArrowDown, ArrowUp } from "lucide-react";
import { Ramka, useMniejRuchu, Wybor } from "./wspolne";

type Pozycja = "static" | "relative" | "absolute" | "fixed" | "sticky";

const OPIS: Record<Pozycja, { css: string; tekst: string }> = {
  static: { css: "position: static;", tekst: "Zwykły przepływ. Pudełko stoi tam, gdzie wypada w treści, i przewija się razem z nią." },
  relative: {
    css: "position: relative; top: 14px; left: 40px;",
    tekst: "Przesunięte względem własnego miejsca. Przerywana ramka pokazuje miejsce, które dalej jest zajęte.",
  },
  absolute: {
    css: "position: absolute; top: 8px; right: 8px;",
    tekst: "Wypada z przepływu (tekst wchodzi na jego miejsce) i liczy się od rogu rodzica z position: relative. Przewija się razem z rodzicem.",
  },
  fixed: {
    css: "position: fixed; top: 8px; right: 8px;",
    tekst: "Liczy się od okna, nie od rodzica. Przewiń: pudełko ani drgnie.",
  },
  sticky: {
    css: "position: sticky; top: 0;",
    tekst: "Zachowuje się zwyczajnie, dopóki nie dojdzie do góry okna. Przewiń: wtedy się przykleja.",
  },
};
const STYL: Record<Pozycja, CSSProperties> = {
  static: { position: "static" },
  relative: { position: "relative", top: 14, left: 40 },
  absolute: { position: "absolute", top: 8, right: 8 },
  fixed: { position: "fixed", top: 8, right: 8 },
  sticky: { position: "sticky", top: 0 },
};

const Tekst = ({ ile }: { ile: number }) => (
  <div aria-hidden className="space-y-1.5 py-1.5">
    {Array.from({ length: ile }, (_, i) => (
      <div key={i} className="h-2 rounded bg-white/10" style={{ width: `${[96, 88, 93, 71][i % 4]}%` }} />
    ))}
  </div>
);

export function CssPosition({ opis }: { opis: string }) {
  const [poz, setPoz] = useState<Pozycja>("static");
  const okno = useRef<HTMLDivElement>(null);
  const mniejRuchu = useMniejRuchu();
  const przewin = (top: number) => okno.current?.scrollTo({ top, behavior: mniejRuchu ? "auto" : "smooth" });

  const pudelko = (
    <div data-pudelko="" className="z-10 w-32 rounded-md bg-warn px-2 py-1.5 text-center font-mono text-xs font-bold text-bg" style={STYL[poz]}>
      {poz}
    </div>
  );

  return (
    <Ramka tytul="Wypróbuj: position i przewijanie" opis={opis}>
      <Wybor
        mono
        etykieta="Wartość właściwości position"
        opcje={(Object.keys(OPIS) as Pozycja[]).map((id) => ({ id, nazwa: id }))}
        wartosc={poz}
        onZmiana={(id) => {
          setPoz(id);
          okno.current?.scrollTo({ top: 0 });
        }}
      />
      {/* transform na ramce sprawia, że position: fixed liczy się od tej mini-strony, a nie od całej karty */}
      <div className="overflow-hidden rounded-lg border border-line bg-bg" style={{ transform: "translateZ(0)" }}>
        <div className="flex items-center gap-1.5 border-b border-line bg-panel px-3 py-1.5" aria-hidden>
          <span className="h-2 w-2 rounded-full bg-danger" />
          <span className="h-2 w-2 rounded-full bg-warn" />
          <span className="h-2 w-2 rounded-full bg-accent" />
          <span className="ml-2 text-[10px] text-muted">okno przeglądarki</span>
        </div>
        <div style={{ transform: "translateZ(0)" }}>
          <div ref={okno} tabIndex={0} role="region" aria-label="Mini-strona do przewijania" className="h-56 overflow-y-auto px-3 py-2">
            <Tekst ile={3} />
            <div className="relative rounded-md border border-dashed border-accent2/60 px-3 py-2">
              <div className="text-[10px] text-accent2">rodzic (position: relative)</div>
              <Tekst ile={2} />
              {poz === "relative" ? (
                <div className="w-32 rounded-md outline-dashed outline-1 outline-warn/70">{pudelko}</div>
              ) : (
                pudelko
              )}
              <Tekst ile={22} />
            </div>
            <Tekst ile={12} />
          </div>
        </div>
      </div>
      <div className="flex flex-wrap gap-1.5">
        <button type="button" className="btn-primary btn-sm" onClick={() => przewin(150)}>
          <ArrowDown size={14} aria-hidden /> Przewiń stronę
        </button>
        <button type="button" className="btn-ghost btn-sm" onClick={() => przewin(0)}>
          <ArrowUp size={14} aria-hidden /> Na górę
        </button>
      </div>
      <div className="rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        <span className="font-mono text-xs text-accent">{OPIS[poz].css}</span>
        <br />
        {OPIS[poz].tekst}
      </div>
    </Ramka>
  );
}

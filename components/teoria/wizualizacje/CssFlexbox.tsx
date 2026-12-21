"use client";

import { useLayoutEffect, useRef, useState } from "react";
import { Ramka, useMniejRuchu, Wybor } from "./wspolne";

const JUSTIFY = ["flex-start", "center", "flex-end", "space-between", "space-around"] as const;
const ALIGN = ["stretch", "flex-start", "center", "flex-end"] as const;
const KIERUNEK = ["row", "column"] as const;
const opcje = <T extends string>(t: readonly T[]) => t.map((id) => ({ id, nazwa: id }));

export function CssFlexbox({ opis }: { opis: string }) {
  const [kierunek, setKierunek] = useState<(typeof KIERUNEK)[number]>("row");
  const [justify, setJustify] = useState<(typeof JUSTIFY)[number]>("flex-start");
  const [align, setAlign] = useState<(typeof ALIGN)[number]>("center");
  const mniejRuchu = useMniejRuchu();
  const elementy = useRef<(HTMLDivElement | null)[]>([]);
  const poprzednie = useRef<{ x: number; y: number }[]>([]);

  // Sam flexbox przestawia elementy skokowo. Płynny ruch: zapamiętujemy, gdzie stały, i dojeżdżamy do nowego miejsca.
  useLayoutEffect(() => {
    const nowe = elementy.current.map((el) => ({ x: el?.offsetLeft ?? 0, y: el?.offsetTop ?? 0 }));
    if (!mniejRuchu) {
      elementy.current.forEach((el, i) => {
        const [a, b] = [poprzednie.current[i], nowe[i]];
        if (!el || !a || !b || (a.x === b.x && a.y === b.y)) return;
        el.animate([{ transform: `translate(${a.x - b.x}px, ${a.y - b.y}px)` }, { transform: "none" }], {
          duration: 450,
          easing: "ease-in-out",
        });
      });
    }
    poprzednie.current = nowe;
  }, [kierunek, justify, align, mniejRuchu]);

  const wRzedzie = kierunek === "row";
  return (
    <Ramka tytul="Wypróbuj: flexbox na żywo" opis={opis}>
      <div className="grid gap-2.5 text-xs">
        {(
          [
            ["flex-direction", KIERUNEK, kierunek, setKierunek],
            ["justify-content", JUSTIFY, justify, setJustify],
            ["align-items", ALIGN, align, setAlign],
          ] as const
        ).map(([nazwa, lista, wartosc, ustaw]) => (
          <div key={nazwa}>
            <div className="mb-1 font-mono text-muted">{nazwa}:</div>
            <Wybor
              mono
              etykieta={nazwa}
              opcje={opcje(lista as readonly string[])}
              wartosc={wartosc}
              onZmiana={(id) => (ustaw as (v: string) => void)(id)}
            />
          </div>
        ))}
      </div>
      <div
        className="relative rounded-lg border-2 border-dashed border-accent2/50 bg-bg/60 p-2"
        style={{ display: "flex", flexDirection: kierunek, justifyContent: justify, alignItems: align, height: 220, gap: 8 }}
      >
        {["1", "2", "3"].map((t, i) => (
          <div
            key={t}
            ref={(el) => {
              elementy.current[i] = el;
            }}
            className="flex items-center justify-center rounded-md bg-accent font-mono font-bold text-bg"
            style={{ minWidth: 44 + i * 12, minHeight: 34 + i * 8 }}
          >
            {t}
          </div>
        ))}
      </div>
      <div className="grid gap-1 text-xs text-muted sm:grid-cols-2">
        <span>
          <strong className="text-accent">{wRzedzie ? "→" : "↓"} oś główna</strong> ({wRzedzie ? "poziomo" : "pionowo"}): steruje nią
          justify-content
        </span>
        <span>
          <strong className="text-violet">{wRzedzie ? "↓" : "→"} oś poprzeczna</strong> ({wRzedzie ? "pionowo" : "poziomo"}): steruje nią
          align-items
        </span>
      </div>
    </Ramka>
  );
}

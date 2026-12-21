"use client";

import { useMemo } from "react";
import { KOD_SILNI, krokiSilni } from "@/lib/teoria/kroki2";
import { Kod, Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

const N = 4;

export function Rekurencja({ opis }: { opis: string }) {
  const kroki = useMemo(() => krokiSilni(N), []);
  const o = useOdtwarzacz(kroki.length, 2200);
  const k = kroki[o.krok]!;
  return (
    <Ramka tytul="Animacja: silnia(4) na stosie wywołań" opis={opis}>
      <div className="grid gap-3 sm:grid-cols-2">
        <div className="space-y-3">
          <Kod linie={KOD_SILNI} aktywna={k.linia} />
          <div className="rounded-lg border border-line bg-bg/60 px-3 py-2 text-xs">
            <span className="text-muted">Wynik: </span>
            <strong className="font-mono text-sm text-accent">{k.wynik ?? "jeszcze nie znamy"}</strong>
          </div>
        </div>
        <div className="flex flex-col-reverse gap-1.5 rounded-lg border-2 border-t-0 border-line p-2" style={{ height: 176 }}>
          {k.ramki.map((r, i) => {
            const wierzch = i === k.ramki.length - 1;
            return (
              <div
                key={r.n}
                className={`flex animate-fade-up items-center justify-between gap-2 rounded-md border px-3 font-mono text-xs transition-colors motion-reduce:animate-none ${
                  r.wynik !== null ? "border-accent/60 bg-accent/15" : wierzch ? "border-warn/70 bg-warn/15" : "border-line bg-panel2"
                }`}
                style={{ height: 34 }}
              >
                <strong>silnia({r.n})</strong>
                <span className={r.wynik !== null ? "text-accent" : "text-muted"}>
                  {r.wynik !== null ? `zwraca ${r.wynik}` : `czeka: ${r.n} · ?`}
                </span>
              </div>
            );
          })}
        </div>
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

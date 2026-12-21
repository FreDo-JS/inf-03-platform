"use client";

import { useState } from "react";
import { Pause, Play } from "lucide-react";
import { Ramka, useMniejRuchu, Wybor } from "./wspolne";

type Ruch = "pulsowanie" | "obrot" | "przesuwanie";
const RUCHY: Record<Ruch, { nazwa: string; css: string; animation: string }> = {
  pulsowanie: { nazwa: "pulsowanie", css: "0% scale(1) → 50% scale(1.25) → 100% scale(1)", animation: "wiz-pulsowanie 2s ease-in-out infinite" },
  obrot: { nazwa: "obrot", css: "from rotate(0deg) → to rotate(360deg)", animation: "wiz-obrot 2s linear infinite" },
  przesuwanie: { nazwa: "przesuwanie", css: "0% translateX(-60px) → 50% translateX(60px) → 100% translateX(-60px)", animation: "wiz-przesuwanie 2s ease-in-out infinite" },
};
const KRZYWE = ["linear", "ease", "ease-in", "ease-out", "ease-in-out", "steps(5)"] as const;

export function AnimacjeCss({ opis }: { opis: string }) {
  const mniejRuchu = useMniejRuchu();
  const [ruch, setRuch] = useState<Ruch>("pulsowanie");
  const [gra, setGra] = useState(false);
  const [wyscig, setWyscig] = useState(false);
  const r = RUCHY[ruch];
  const naglowek = "mb-2 text-xs font-semibold text-muted";

  return (
    <Ramka tytul="Zobacz na żywo: transition i @keyframes" opis={opis}>
      {mniejRuchu && (
        <div className="alert-warn text-xs">
          Masz w systemie włączone ograniczenie ruchu, więc animacje poniżej stoją w miejscu. Dokładnie tak działa
          prefers-reduced-motion z tej lekcji.
        </div>
      )}
      <div>
        <div className={naglowek}>1. Najedź myszą albo przytrzymaj palec na przyciskach</div>
        <div className="grid gap-2 sm:grid-cols-2">
          {[
            ["bez transition", "none"],
            ["transition: 0.6s ease", "background-color 0.6s ease, transform 0.6s ease"],
          ].map(([nazwa, transition]) => (
            <button
              key={nazwa}
              type="button"
              className="rounded-lg bg-[#1565c0] px-3 py-3 font-mono text-xs font-bold text-white hover:scale-105 hover:bg-[#e65100] focus-visible:scale-105 focus-visible:bg-[#e65100] focus-visible:outline-none active:scale-105 active:bg-[#e65100]"
              style={{ transition }}
            >
              {nazwa}
            </button>
          ))}
        </div>
      </div>

      <div>
        <div className={naglowek}>2. @keyframes działa sam, bez najechania</div>
        <Wybor
          mono
          etykieta="Animacja"
          opcje={(Object.keys(RUCHY) as Ruch[]).map((id) => ({ id, nazwa: RUCHY[id].nazwa }))}
          wartosc={ruch}
          onZmiana={setRuch}
        />
        <div className="my-2 flex h-28 items-center justify-center overflow-hidden rounded-lg border border-line bg-bg/60">
          <div
            data-logo=""
            className="flex h-14 w-14 items-center justify-center rounded-xl bg-accent font-mono text-lg font-bold text-bg"
            style={{ animation: mniejRuchu ? "none" : `${r.animation} ${gra ? "running" : "paused"}` }}
          >
            T
          </div>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <button type="button" className="btn-primary btn-sm" disabled={mniejRuchu} onClick={() => setGra(!gra)}>
            {gra ? <Pause size={14} aria-hidden /> : <Play size={14} aria-hidden />} {gra ? "Pauza" : "Odtwórz"}
          </button>
          <span className="font-mono text-xs text-muted">{r.css}</span>
        </div>
      </div>

      <div>
        <div className={naglowek}>3. Funkcja czasu: ta sama droga i ten sam czas (2 s), inne tempo</div>
        <div className="space-y-1.5 rounded-lg border border-line bg-bg/60 p-2.5">
          {KRZYWE.map((k) => (
            <div key={k} className="flex items-center gap-2">
              <span className="w-24 shrink-0 font-mono text-[11px] text-muted">{k}</span>
              <div className="relative h-4 flex-1 rounded-full bg-white/[0.06]">
                <div
                  data-krzywa={k}
                  className="absolute inset-y-0 left-0 w-full"
                  style={{ transform: wyscig ? "translateX(calc(100% - 1rem))" : "translateX(0)", transition: `transform 2s ${k}` }}
                >
                  <div className="h-4 w-4 rounded-full bg-violet" />
                </div>
              </div>
            </div>
          ))}
        </div>
        <button type="button" className="btn-primary btn-sm mt-2" onClick={() => setWyscig(!wyscig)}>
          <Play size={14} aria-hidden /> {wyscig ? "Z powrotem" : "Start"}
        </button>
      </div>
    </Ramka>
  );
}

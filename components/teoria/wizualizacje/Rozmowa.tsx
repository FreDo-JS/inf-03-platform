"use client";

import { useLayoutEffect, useRef } from "react";
import { Database, Globe, Laptop, Lock, Server, type LucideIcon } from "lucide-react";
import { ROZMOWA_DNS, ROZMOWA_HTTPS, ROZMOWA_PHP, ROZMOWA_SESJA, type KrokRozmowy } from "@/lib/teoria/kroki2";
import { Ramka, Sterowanie, useMniejRuchu, useOdtwarzacz } from "./wspolne";

type Aktor = { nazwa: string; Ikona: LucideIcon };

/** Wiadomości krążące między komputerami: u góry kto rozmawia, w środku droga listu, na dole co kto ma u siebie. */
function Rozmowa({ tytul, opis, aktorzy, kroki, wysokosc }: { tytul: string; opis: string; aktorzy: Aktor[]; kroki: KrokRozmowy[]; wysokosc: number }) {
  const o = useOdtwarzacz(kroki.length, 3400);
  const k = kroki[o.krok]!;
  const mniejRuchu = useMniejRuchu();
  const list = useRef<HTMLDivElement>(null);
  const n = aktorzy.length;
  const srodek = (i: number) => ((i + 0.5) / n) * 100;
  // przy brzegu napis przesuwamy do środka, żeby nie wyszedł poza ramkę
  const miejsce = (i: number) => {
    const p = (i / (n - 1)) * 100;
    return { left: `${p}%`, transform: `translateX(-${p}%)` };
  };
  const jest = k.od !== undefined && k.do !== undefined && k.wiadomosc !== undefined;

  useLayoutEffect(() => {
    if (mniejRuchu || !jest || !list.current) return;
    const ruch = list.current.animate([miejsce(k.od!), miejsce(k.do!)], { duration: 1500, easing: "ease-in-out" });
    return () => ruch.cancel();
    // eslint-disable-next-line react-hooks/exhaustive-deps -- list leci raz na krok
  }, [o.krok, mniejRuchu]);

  const siatka = { gridTemplateColumns: `repeat(${n}, minmax(0, 1fr))` };
  return (
    <Ramka tytul={tytul} opis={opis}>
      <div>
        <div className="grid gap-2" style={siatka}>
          {aktorzy.map(({ nazwa, Ikona }, i) => {
            const aktywny = k.od === i || k.do === i || k.pracuje === i;
            return (
              <div key={nazwa} className={`flex flex-col items-center gap-1 text-center text-xs font-semibold transition-colors ${aktywny ? "text-accent" : "text-muted"}`}>
                <Ikona size={34} strokeWidth={1.5} aria-hidden />
                {nazwa}
              </div>
            );
          })}
        </div>
        <div className="relative my-2 h-10">
          <div className="absolute top-1/2 border-t-2 border-dashed border-line" style={{ left: `${srodek(0)}%`, right: `${100 - srodek(n - 1)}%` }} />
          {jest && (
            <div
              ref={list}
              key={o.krok}
              className={`absolute top-1.5 flex h-7 items-center gap-1.5 whitespace-nowrap rounded-full px-2.5 font-mono text-[11px] font-bold text-bg ${k.szyfr ? "bg-violet" : "bg-accent"}`}
              style={miejsce(k.do!)}
            >
              {k.szyfr && <Lock size={12} aria-hidden />}
              {k.do! > k.od! ? "" : "← "}
              {k.wiadomosc}
              {k.do! > k.od! ? " →" : ""}
            </div>
          )}
        </div>
        <div className="grid gap-2" style={siatka}>
          {k.stan.map((linie, i) => (
            <div
              key={i}
              className={`overflow-hidden rounded-lg border bg-bg/60 p-2 font-mono text-[11px] leading-relaxed transition-colors ${k.pracuje === i ? "border-warn/70" : "border-line"}`}
              style={{ height: wysokosc }}
            >
              {linie.map((l, j) => (
                <div key={j} className="break-words">
                  {l}
                </div>
              ))}
            </div>
          ))}
        </div>
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

const DWOJE: Aktor[] = [
  { nazwa: "Przeglądarka", Ikona: Laptop },
  { nazwa: "Serwer", Ikona: Server },
];

export const DrogaStronyPhp = ({ opis }: { opis: string }) => (
  <Rozmowa tytul="Animacja: droga strony PHP do przeglądarki" opis={opis} aktorzy={DWOJE} kroki={ROZMOWA_PHP} wysokosc={128} />
);
export const SesjePhp = ({ opis }: { opis: string }) => (
  <Rozmowa tytul="Animacja: logowanie i sesja" opis={opis} aktorzy={DWOJE} kroki={ROZMOWA_SESJA} wysokosc={64} />
);
export const PolaczenieHttps = ({ opis }: { opis: string }) => (
  <Rozmowa tytul="Animacja: nawiązanie połączenia HTTPS" opis={opis} aktorzy={DWOJE} kroki={ROZMOWA_HTTPS} wysokosc={76} />
);
export const ZapytanieDns = ({ opis }: { opis: string }) => (
  <Rozmowa
    tytul="Animacja: DNS zamienia nazwę na adres"
    opis={opis}
    aktorzy={[
      { nazwa: "Twój komputer", Ikona: Laptop },
      { nazwa: "Serwer DNS", Ikona: Database },
      { nazwa: "Serwer WWW", Ikona: Globe },
    ]}
    kroki={ROZMOWA_DNS}
    wysokosc={58}
  />
);

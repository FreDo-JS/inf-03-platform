"use client";

import { KOD_ASYNC, KROKI_ASYNC } from "@/lib/teoria/kroki2";
import { Kod, KOLOR, Ramka, Sterowanie, useOdtwarzacz } from "./wspolne";

function Pudelko({ nazwa, podpis, kolor, pozycje }: { nazwa: string; podpis: string; kolor: string; pozycje: string[] }) {
  return (
    <div className="rounded-lg border bg-bg/60 p-2" style={{ borderColor: kolor }}>
      <div className="text-xs font-semibold" style={{ color: kolor }}>
        {nazwa}
      </div>
      <div className="text-[11px] leading-tight text-muted">{podpis}</div>
      <div className="mt-1.5 h-7">
        {pozycje.map((p) => (
          <div
            key={p}
            className="inline-block animate-fade-up whitespace-nowrap rounded px-1.5 py-1 font-mono text-[11px] font-bold text-bg motion-reduce:animate-none"
            style={{ background: kolor }}
          >
            {p}
          </div>
        ))}
      </div>
    </div>
  );
}

export function PetlaZdarzen({ opis }: { opis: string }) {
  const o = useOdtwarzacz(KROKI_ASYNC.length, 2600);
  const k = KROKI_ASYNC[o.krok]!;
  return (
    <Ramka tytul="Animacja: dlaczego wychodzi 1, 4, 3, 2" opis={opis}>
      <Kod linie={KOD_ASYNC} aktywna={k.linia} />
      <div className="grid gap-2 sm:grid-cols-3">
        <Pudelko nazwa="Stos" podpis="działa teraz" kolor={KOLOR.zolty} pozycje={k.stos ? [k.stos] : []} />
        <Pudelko nazwa="Mikrozadania" podpis="obietnice, idą pierwsze" kolor={KOLOR.zielony} pozycje={k.mikro} />
        <Pudelko nazwa="Makrozadania" podpis="timery i zdarzenia, idą potem" kolor={KOLOR.niebieski} pozycje={k.makro} />
      </div>
      <div className="flex h-9 items-center gap-2 rounded-lg border border-line bg-bg px-3 text-xs">
        <span className="text-muted">konsola:</span>
        <strong className="font-mono text-sm tracking-widest">{k.ekran.join(" ")}</strong>
      </div>
      <Sterowanie o={o} opis={k.opis} />
    </Ramka>
  );
}

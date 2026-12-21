"use client";

import { useState } from "react";
import { KOLOR, Ramka, Wybor } from "./wspolne";

const KROJE = {
  szeryfowy: { nazwa: "Szeryfowy", css: 'Georgia, "Times New Roman", serif', opis: "Małe „stopki” na końcach liter prowadzą oko wzdłuż wiersza. Dobry do dłuższych tekstów i klasycznego stylu." },
  bezszeryfowy: { nazwa: "Bezszeryfowy", css: "Arial, Roboto, sans-serif", opis: "Proste zakończenia, bez stopek. Czytelny na ekranach, dlatego to najczęstszy wybór na strony." },
  mono: { nazwa: "Monospace", css: '"Courier New", Consolas, monospace', opis: "Każdy znak zajmuje tyle samo miejsca, więc kolumny w kodzie stoją równo." },
  ozdobny: { nazwa: "Ozdobny", css: '"Brush Script MT", "Segoe Script", cursive', opis: "Przyciąga wzrok, ale męczy. Tylko do nagłówków i oszczędnie." },
} as const;
type Kroj = keyof typeof KROJE;

export function KrojePisma({ opis }: { opis: string }) {
  const [kroj, setKroj] = useState<Kroj>("szeryfowy");
  const k = KROJE[kroj];
  return (
    <Ramka tytul="Wypróbuj: rodzaje krojów pisma" opis={opis}>
      <Wybor etykieta="Krój pisma" opcje={Object.entries(KROJE).map(([id, x]) => ({ id: id as Kroj, nazwa: x.nazwa }))} wartosc={kroj} onZmiana={setKroj} />
      <div className="grid gap-3 sm:grid-cols-[auto_1fr]">
        <svg viewBox="0 0 200 120" className="mx-auto block w-full max-w-[13rem] rounded-lg bg-bg/60" aria-hidden>
          <g fill={KOLOR.tekst}>
            <path d="M22 20H88V32H61V100H49V32H22z" />
            <path d="M112 20H178V32H151V100H139V32H112z" />
          </g>
          <g fill={KOLOR.zolty}>
            <path d="M22 32L26 44H30L36 32zM88 32L84 44H80L74 32zM49 90C49 96 44 100 38 100V104H72V100C66 100 61 96 61 90z" />
          </g>
          <g fontSize="11" textAnchor="middle" fill={KOLOR.blady}>
            <text x="55" y="116">szeryfy (stopki)</text>
            <text x="145" y="116">bez szeryfów</text>
          </g>
        </svg>
        <div className="min-w-0 rounded-lg bg-white p-3 text-[#222]" style={{ fontFamily: k.css, minHeight: 124 }}>
          <div className="text-xl font-bold leading-tight">Zażółć gęślą jaźń</div>
          <div className="mt-1.5 text-sm leading-normal">Dobrze ułożony tekst czyta się bez wysiłku. 0123456789</div>
        </div>
      </div>
      <div className="space-y-1.5 text-xs">
        <div className="text-muted">Pięć liter „i” i pięć „M”. W monospace oba paski są równe:</div>
        {["iiiii", "MMMMM"].map((t) => (
          <div key={t}>
            <span className="inline-block rounded bg-accent/20 text-2xl leading-snug text-accent" style={{ fontFamily: k.css }}>
              {t}
            </span>
          </div>
        ))}
      </div>
      <div className="min-h-[4.75rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        {k.opis}
        <div className="mt-1 font-mono text-xs text-muted">font-family: {k.css};</div>
      </div>
    </Ramka>
  );
}

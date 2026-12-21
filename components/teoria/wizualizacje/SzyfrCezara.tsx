"use client";

import { useState } from "react";
import { cezar } from "@/lib/teoria/kroki2";
import { KOLOR, Ramka, Suwak, useOdtwarzacz, Sterowanie, Wybor } from "./wspolne";

const ALFABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
const SRODEK = 130;

export function SzyfrCezara({ opis }: { opis: string }) {
  const [k, setK] = useState(3);
  const [tekst, setTekst] = useState("Ala ma kota");
  const [kierunek, setKierunek] = useState<"szyfruj" | "odszyfruj">("szyfruj");
  const przes = kierunek === "szyfruj" ? k : -k;
  const o = useOdtwarzacz(tekst.length + 1, 900);
  const wynik = cezar(tekst, przes);
  const znak = o.krok > 0 ? tekst[o.krok - 1]! : null;
  const nr = znak ? ALFABET.indexOf(znak.toUpperCase()) : -1;
  // przy odszyfrowaniu czytamy z koła wewnętrznego na zewnętrzne
  const jawna = nr < 0 ? -1 : kierunek === "szyfruj" ? nr : (nr - k + 26) % 26;
  const cel = nr < 0 ? -1 : (nr + przes + 26) % 26;
  const opisKroku =
    znak === null
      ? "Na zewnątrz jest zwykły alfabet, w środku ten sam alfabet obrócony o klucz k."
      : nr < 0
        ? `${znak === " " ? "Spacja" : `„${znak}”`} to nie litera A–Z, zostaje bez zmian.`
        : kierunek === "szyfruj"
          ? `${znak.toUpperCase()} ma numer ${nr}. (${nr} + ${k}) mod 26 = ${cel}, czyli ${ALFABET[cel]}.`
          : `${znak.toUpperCase()} ma numer ${nr}. (${nr} − ${k} + 26) mod 26 = ${cel}, czyli ${ALFABET[cel]}.`;

  const litera = (z: string, i: number, r: number, wyroznij: boolean, kolor: string) => {
    const kat = (i / 26) * 2 * Math.PI - Math.PI / 2;
    const [x, y] = [SRODEK + r * Math.cos(kat), SRODEK + r * Math.sin(kat)];
    return (
      <g key={z}>
        {wyroznij && <circle cx={x} cy={y} r="12" fill={KOLOR.zolty} />}
        <text x={x} y={y + 4.5} textAnchor="middle" fontSize="13" fontWeight="700" fill={wyroznij ? KOLOR.tlo : kolor}>
          {z}
        </text>
      </g>
    );
  };

  return (
    <Ramka tytul="Animacja: szyfr Cezara na dwóch kołach" opis={opis}>
      <Wybor
        etykieta="Kierunek"
        opcje={[{ id: "szyfruj", nazwa: "Szyfrowanie" }, { id: "odszyfruj", nazwa: "Deszyfrowanie" }]}
        wartosc={kierunek}
        onZmiana={(id) => {
          if (id === kierunek) return;
          setTekst(wynik);
          setKierunek(id);
          o.odNowa();
        }}
      />
      <Suwak nazwa="Klucz k" wartosc={k} min={0} max={25} pokaz={String(k)} onZmiana={(x) => { setK(x); o.odNowa(); }} />
      <label className="block text-xs">
        <span className="mb-1 block text-muted">Twój tekst</span>
        <input className="input" value={tekst} maxLength={24} onChange={(e) => { setTekst(e.target.value); o.odNowa(); }} />
      </label>
      <svg viewBox="0 0 260 260" className="mx-auto block w-full max-w-[17rem]" aria-hidden>
        <circle cx={SRODEK} cy={SRODEK} r="124" fill={KOLOR.tlo} stroke={KOLOR.niebieski} strokeWidth="1.5" />
        <circle cx={SRODEK} cy={SRODEK} r="97" fill="#131e28" stroke={KOLOR.zielony} strokeWidth="1.5" />
        <circle cx={SRODEK} cy={SRODEK} r="70" fill={KOLOR.tlo} stroke={KOLOR.linia} />
        {[...ALFABET].map((z, i) => litera(z, i, 110, i === jawna, KOLOR.niebieski))}
        {[...ALFABET].map((_, i) => litera(ALFABET[(i + k) % 26]!, i, 83, i === jawna, KOLOR.zielony))}
        <text x={SRODEK} y={SRODEK - 8} textAnchor="middle" fontSize="12" fill={KOLOR.blady}>klucz</text>
        <text x={SRODEK} y={SRODEK + 22} textAnchor="middle" fontSize="30" fontWeight="700" fill={KOLOR.tekst}>{k}</text>
      </svg>
      <div className="flex flex-wrap justify-center gap-1 font-mono text-sm font-bold">
        {[...tekst].map((z, i) => (
          <div key={i} className={`w-6 rounded text-center transition-colors ${i === o.krok - 1 ? "bg-warn/25" : ""}`}>
            <div className={kierunek === "szyfruj" ? "text-accent2" : "text-accent"}>{z === " " ? "\u00a0" : z}</div>
            <div className={kierunek === "szyfruj" ? "text-accent" : "text-accent2"}>{i < o.krok ? (wynik[i] === " " ? "\u00a0" : wynik[i]) : "·"}</div>
          </div>
        ))}
      </div>
      <Sterowanie o={o} opis={opisKroku} />
    </Ramka>
  );
}

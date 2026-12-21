"use client";

import { useState } from "react";
import { UZYTKOWNICY, WPISY, zapytanieSql, type Fragment, type RodzajWpisu, type SposobSql } from "@/lib/teoria/kroki2";
import { KOLOR, Legenda, Ramka, Sterowanie, useOdtwarzacz, Wybor } from "./wspolne";

const SPOSOBY = [
  { id: "sklejanie", nazwa: "Sklejanie napisów" },
  { id: "przygotowane", nazwa: "Zapytanie przygotowane" },
] as const;
const WPISANE = [
  { id: "uczciwy", nazwa: "zwykłe logowanie" },
  { id: "komentarz", nazwa: "atak z --" },
  { id: "zawsze", nazwa: "atak z OR" },
] as const;
const STYL: Record<Fragment["rola"], string> = {
  kod: "text-fg",
  dane: "rounded bg-accent/20 text-accent",
  atak: "rounded bg-danger/25 font-bold text-danger",
  komentarz: "text-muted line-through opacity-60",
};

export function SqlInjection({ opis }: { opis: string }) {
  const [sposob, setSposob] = useState<SposobSql>("sklejanie");
  const [wpis, setWpis] = useState<RodzajWpisu>("uczciwy");
  const o = useOdtwarzacz(3, 3400);
  const { fragmenty, znalezieni } = zapytanieSql(sposob, wpis);
  const pola = WPISY[wpis];
  const przygotowane = sposob === "przygotowane";
  const opisy = [
    "Ktoś wypełnia formularz logowania i wysyła go na serwer.",
    przygotowane
      ? "Do bazy idzie szablon ze znakami ?, a wpisane teksty osobno. Baza traktuje je tylko jako wartości."
      : wpis === "uczciwy"
        ? "PHP wkleja wpisane teksty między apostrofy. Tym razem to zwykłe dane."
        : "PHP wkleja wpisany tekst w środek zapytania. Apostrof zamyka napis, więc dalszy ciąg staje się kodem SQL.",
    wpis === "uczciwy"
      ? "Login i hasło się zgadzają, baza zwraca jeden rekord. Ola jest zalogowana."
      : przygotowane
        ? "Baza szuka kogoś, kto naprawdę ma taki login i takie hasło. Nie ma nikogo, atak się nie udał."
        : wpis === "komentarz"
          ? "Znaki -- zaczynają komentarz, więc sprawdzanie hasła znika. Atakujący wchodzi jako admin bez hasła."
          : "Warunek '1'='1' jest zawsze prawdziwy, więc baza zwraca wszystkie konta.",
  ];
  const wynik = o.krok === 2;

  return (
    <Ramka tytul="Animacja: SQL injection i obrona" opis={opis}>
      <Wybor etykieta="Sposób budowania zapytania" opcje={SPOSOBY} wartosc={sposob} onZmiana={(id) => { setSposob(id); o.odNowa(); }} />
      <Wybor etykieta="Co wpisano w formularz" opcje={WPISANE} wartosc={wpis} onZmiana={(id) => { setWpis(id); o.odNowa(); }} />
      <div className="grid grid-cols-2 gap-2 text-xs">
        {(["login", "haslo"] as const).map((pole) => (
          <div key={pole}>
            <div className="mb-1 text-muted">{pole === "login" ? "Login" : "Hasło"}</div>
            <div className="whitespace-pre rounded-lg border border-line bg-bg px-2.5 py-2 font-mono">{pola[pole]}</div>
          </div>
        ))}
      </div>
      <div className="rounded-lg bg-[#1a1b26] min-h-[8.5rem] px-3 py-2 font-mono text-xs leading-relaxed sm:min-h-[6.2rem]">
        {o.krok === 0 ? (
          <span className="text-muted">-- zapytanie jeszcze nie powstało</span>
        ) : (
          <>
            <div className="break-words">
              {fragmenty.map((f, i) => (
                <span key={i} className={STYL[f.rola]}>
                  {f.t}
                </span>
              ))}
            </div>
            {przygotowane && (
              <div className="mt-2 space-y-1 break-words text-muted">
                <div>
                  ? nr 1 = <span className={STYL.dane}>{pola.login}</span>
                </div>
                <div>
                  ? nr 2 = <span className={STYL.dane}>{pola.haslo}</span>
                </div>
              </div>
            )}
          </>
        )}
      </div>
      <Legenda
        pozycje={[
          { kolor: KOLOR.tekst, nazwa: "kod programisty" },
          { kolor: KOLOR.zielony, nazwa: "dane" },
          { kolor: KOLOR.czerwony, nazwa: "dane, które stały się kodem" },
        ]}
      />
      <div className="flex flex-wrap items-center gap-2 text-xs">
        <span className="text-muted">Baza zwraca:</span>
        {UZYTKOWNICY.map((u) => {
          const jest = wynik && znalezieni.includes(u.login);
          const zle = jest && wpis !== "uczciwy";
          return (
            <span
              key={u.login}
              className={`rounded-md border px-2.5 py-1 font-mono transition-colors duration-500 ${
                zle ? "border-danger bg-danger/20 text-danger" : jest ? "border-accent bg-accent/15 text-accent" : "border-line text-muted opacity-60"
              }`}
            >
              {u.login}
            </span>
          );
        })}
        {wynik && znalezieni.length === 0 && <strong className="text-accent">nikogo</strong>}
      </div>
      <Sterowanie o={o} opis={opisy[o.krok]!} />
    </Ramka>
  );
}

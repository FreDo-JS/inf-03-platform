"use client";

import { useMemo, useState } from "react";
import { Kod, KOLOR, Ramka, Wybor } from "./wspolne";

const HTML = [
  "<body>",
  '  <h1 id="tytul">Sklep</h1>',
  "  <ul>",
  '    <li class="produkt">Mysz</li>',
  '    <li class="produkt">Kabel</li>',
  "  </ul>",
  "  <p>Zapraszamy</p>",
  "</body>",
];
// kolejność jak w dokumencie; linia = wiersz znacznika w HTML-u
const WEZLY = [
  { x: 165, y: 20, r: null, linia: 0, nazwa: "body", id: "" },
  { x: 60, y: 82, r: 0, linia: 1, nazwa: "h1", id: "#tytul" },
  { x: 165, y: 82, r: 0, linia: 2, nazwa: "ul", id: "" },
  { x: 95, y: 148, r: 2, linia: 3, nazwa: "li", id: ".produkt" },
  { x: 235, y: 148, r: 2, linia: 4, nazwa: "li", id: ".produkt" },
  { x: 270, y: 82, r: 0, linia: 6, nazwa: "p", id: "" },
] as const;

const ZAPYTANIA = [
  { id: 'getElementById("tytul")', opis: "Jeden element o podanym id. Sama nazwa, bez #." },
  { id: 'querySelector(".produkt")', opis: "Pierwszy element pasujący do selektora CSS. Drugi produkt jest pominięty." },
  { id: 'querySelectorAll(".produkt")', opis: "Wszystkie pasujące elementy, jako lista." },
  { id: 'getElementsByTagName("p")', opis: "Wszystkie elementy z podanym znacznikiem, też jako lista." },
  { id: 'querySelector("ul").children', opis: "Dzieci elementu ul, czyli węzły o poziom niżej w drzewie." },
  { id: 'getElementById("brak")', opis: "Nie ma takiego elementu, więc wynik to null." },
] as const;
type Zapytanie = (typeof ZAPYTANIA)[number]["id"];

/** zapytanie wykonuje prawdziwa przeglądarka na dokumencie zbudowanym z HTML-a powyżej */
function wykonaj(doc: Document, z: Zapytanie): Element[] {
  switch (z) {
    case 'getElementById("tytul")':
      return [doc.getElementById("tytul")!];
    case 'querySelector(".produkt")':
      return [doc.querySelector(".produkt")!];
    case 'querySelectorAll(".produkt")':
      return [...doc.querySelectorAll(".produkt")];
    case 'getElementsByTagName("p")':
      return [...doc.getElementsByTagName("p")];
    case 'querySelector("ul").children':
      return [...doc.querySelector("ul")!.children];
    default:
      return [];
  }
}

export function DrzewoDom({ opis }: { opis: string }) {
  const [z, setZ] = useState<Zapytanie>(ZAPYTANIA[0].id);
  const { doc, elementy } = useMemo(() => {
    const d = new DOMParser().parseFromString(HTML.join("\n"), "text/html");
    return { doc: d, elementy: [d.body, ...d.body.querySelectorAll("*")] };
  }, []);
  const trafione = wykonaj(doc, z).map((e) => elementy.indexOf(e as HTMLElement));
  const linie = HTML.map((l, i) => (
    <span key={i} className={trafione.some((t) => WEZLY[t]?.linia === i) ? "rounded bg-warn text-bg" : ""}>
      {l}
    </span>
  ));

  return (
    <Ramka tytul="Wypróbuj: drzewo DOM i pobieranie elementów" opis={opis}>
      <Wybor mono etykieta="Polecenie" opcje={ZAPYTANIA.map((x) => ({ id: x.id, nazwa: x.id }))} wartosc={z} onZmiana={setZ} />
      <div className="grid items-center gap-3 sm:grid-cols-2">
        <Kod linie={linie} />
        <svg viewBox="0 0 330 176" className="block w-full" aria-hidden>
          {WEZLY.map((w, i) => (w.r === null ? null : <line key={i} x1={WEZLY[w.r]!.x} y1={WEZLY[w.r]!.y} x2={w.x} y2={w.y} stroke={KOLOR.szary} strokeWidth="2" />))}
          {WEZLY.map((w, i) => {
            const tak = trafione.includes(i);
            const s = w.id ? 92 : 56;
            return (
              <g key={i}>
                <rect x={w.x - s / 2} y={w.y - 17} width={s} height="34" rx="8" fill={tak ? KOLOR.zolty : "#131e28"} stroke={tak ? KOLOR.zolty : KOLOR.niebieski} strokeWidth="1.5" className="transition-colors duration-300" />
                <text x={w.x} y={w.y + 5} textAnchor="middle" fontSize="13" fontWeight="700" fill={tak ? KOLOR.tlo : KOLOR.tekst}>
                  {w.nazwa}
                  <tspan fontWeight="400">{w.id}</tspan>
                </text>
              </g>
            );
          })}
        </svg>
      </div>
      <div className="min-h-[4.75rem] rounded-lg border border-line bg-bg/60 px-3 py-2 leading-snug" aria-live="polite">
        <strong className="text-accent">{trafione.length === 0 ? "null" : trafione.length === 1 ? "1 element" : `${trafione.length} elementy`}. </strong>
        {ZAPYTANIA.find((x) => x.id === z)!.opis}
      </div>
    </Ramka>
  );
}

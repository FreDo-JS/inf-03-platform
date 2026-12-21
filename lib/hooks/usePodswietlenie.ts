"use client";

import { useCallback, useEffect, useRef, useState, type RefObject } from "react";
import { dopasowania } from "@/lib/teoria/szukaj";

const WSZYSTKIE = "teoria-szukane";
const BIEZACE = "teoria-biezace";
const BLOK = "p,li,td,th,h1,h2,h3,h4,h5,h6,pre,blockquote";

/** Miejsca w wyrenderowanej notatce, w których stoją szukane słowa. Rysunki pomijamy, bo ich tekst się zmienia. */
function znajdzMiejsca(korzen: HTMLElement, zapytanie: string): Range[] {
  const chodzik = document.createTreeWalker(korzen, NodeFilter.SHOW_TEXT, (n) =>
    n.parentElement?.closest("figure") ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT,
  );
  const wezly: { wezel: Text; od: number }[] = [];
  let tekst = "";
  let blok: Element | null = null;
  while (chodzik.nextNode()) {
    const wezel = chodzik.currentNode as Text;
    const b = wezel.parentElement?.closest(BLOK) ?? null;
    if (b !== blok) tekst += " "; // sąsiednie komórki tabeli to osobne wyrazy
    blok = b;
    wezly.push({ wezel, od: tekst.length });
    tekst += wezel.data;
  }
  // kolorowanie składni dzieli kod na wiele węzłów, więc zakres może zacząć się w jednym, a skończyć w innym
  const punkt = (poz: number, koniec: boolean) => {
    let i = wezly.length - 1;
    while (i > 0 && (koniec ? wezly[i]!.od >= poz : wezly[i]!.od > poz)) i--;
    const { wezel, od } = wezly[i]!;
    return [wezel, Math.min(Math.max(0, poz - od), wezel.length)] as const;
  };
  return dopasowania(tekst, zapytanie).map(([od, doo]) => {
    const r = document.createRange();
    r.setStart(...punkt(od, false));
    r.setEnd(...punkt(doo, true));
    return r;
  });
}

/**
 * Podkreśla szukane słowa w oknie teorii i pozwala po nich skakać. Używa CSS Custom Highlight API,
 * czyli nie dotyka drzewa Reacta; starsza przeglądarka bez tego API nadal przewija do miejsca.
 */
export function usePodswietlenie(ref: RefObject<HTMLElement | null>, zapytanie: string | null, sekcja?: string) {
  const [stan, setStan] = useState({ nr: 0, ile: 0 });
  const miejsca = useRef<Range[]>([]);

  const pokaz = useCallback(
    (nr: number) => {
      const r = miejsca.current[nr];
      const okno = ref.current;
      if (!r || !okno) return;
      if (CSS.highlights) CSS.highlights.set(BIEZACE, new Highlight(r));
      // długa linia kodu przewija się w bok we własnym pudełku
      const pudelko = r.startContainer.parentElement?.closest<HTMLElement>("pre, .overflow-x-auto");
      if (pudelko) {
        const p = pudelko.getBoundingClientRect();
        const m = r.getBoundingClientRect();
        if (m.left < p.left || m.right > p.right) pudelko.scrollLeft += m.left - p.left - p.width / 3;
      }
      okno.scrollTop += r.getBoundingClientRect().top - okno.getBoundingClientRect().top - okno.clientHeight / 3;
      setStan({ nr, ile: miejsca.current.length });
    },
    [ref],
  );

  useEffect(() => {
    const okno = ref.current;
    if (!okno || !zapytanie) return;

    const odswiez = () => {
      miejsca.current = znajdzMiejsca(okno, zapytanie);
      if (CSS.highlights) {
        const h = new Highlight(...miejsca.current);
        CSS.highlights.set(WSZYSTKIE, h);
      }
    };
    odswiez();
    const naglowek = sekcja
      ? [...okno.querySelectorAll("h1,h2,h3,h4,h5,h6")].find((h) => h.textContent?.trim() === sekcja)
      : undefined;
    const odNaglowka = naglowek
      ? miejsca.current.findIndex((r) => naglowek.compareDocumentPosition(r.startContainer) & Node.DOCUMENT_POSITION_FOLLOWING)
      : 0;
    pokaz(Math.max(0, odNaglowka));

    // Kolory składni i rysunki dochodzą chwilę później i przebudowują fragmenty notatki.
    // Zliczamy miejsca od nowa tylko wtedy, gdy któreś z nich zniknęło ze strony.
    const obserwator = new MutationObserver(() => {
      if (miejsca.current.every((r) => r.startContainer.isConnected && !r.collapsed)) return;
      odswiez();
      setStan((s) => {
        const ile = miejsca.current.length;
        const nr = Math.min(s.nr, Math.max(0, ile - 1));
        const r = miejsca.current[nr];
        if (r && CSS.highlights) CSS.highlights.set(BIEZACE, new Highlight(r));
        return { nr, ile };
      });
    });
    obserwator.observe(okno, { childList: true, subtree: true });
    return () => {
      obserwator.disconnect();
      miejsca.current = [];
      if (CSS.highlights) {
        CSS.highlights.delete(WSZYSTKIE);
        CSS.highlights.delete(BIEZACE);
      }
    };
  }, [ref, zapytanie, sekcja, pokaz]);

  const idz = (o: number) => {
    const ile = miejsca.current.length;
    if (ile > 0) pokaz((stan.nr + o + ile) % ile);
  };
  return { ...stan, idz };
}

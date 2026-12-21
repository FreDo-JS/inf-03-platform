/**
 * Wyszukiwarka teorii: czyste funkcje bez Reacta i bazy (testy: tests/js/teoria-szukaj.test.mjs).
 * Serwer buduje z nich indeks wszystkich notatek (app/teoria/szukaj/route.ts), a przeglądarka
 * używa tej samej funkcji `dopasowania` do podkreślania słów w wynikach i w oknie teorii.
 */

export type Kwalifikacja = "inf03" | "inf04";

export type NotatkaWejscie = {
  id: string;
  tytul: string;
  dzial: string;
  kwalifikacja: Kwalifikacja;
  /** Markdown; pusty = szukamy tylko po tytule i dziale */
  tresc: string;
};

type Tekst = { t: string; f: string };
type Sekcja = { naglowek: Tekst; tekst: Tekst };
export type Indeks = { id: string; kwalifikacja: Kwalifikacja; tytul: Tekst; dzial: Tekst; sekcje: Sekcja[] }[];

export type Trafienie = {
  id: string;
  tytul: string;
  dzial: string;
  kwalifikacja: Kwalifikacja;
  /** nagłówek sekcji, z której pochodzi fragment; pusty = początek notatki albo trafienie w sam tytuł */
  sekcja: string;
  fragment: string;
};

export type WynikSzukania = {
  trafienia: Trafienie[];
  razem: Record<Kwalifikacja, number>;
  /** żadna notatka nie ma wszystkich słów, pokazujemy te z największą ich liczbą */
  czesciowe: boolean;
};

export const MIN_ZNAKOW = 2;
export const MAX_ZNAKOW = 80;
const MAX_SLOW = 6;
const NA_KWALIFIKACJE = 20;
const DLUGOSC_FRAGMENTU = 170;

const OGONKI: Record<string, string> = { ą: "a", ć: "c", ę: "e", ł: "l", ń: "n", ó: "o", ś: "s", ź: "z", ż: "z" };

/** Małe litery bez polskich znaków. Długość się nie zmienia, więc pozycje pasują do oryginału. */
export function uprosc(s: string): string {
  return s
    .replace(/İ/g, "I")
    .toLowerCase()
    .replace(/[ąćęłńóśźż]/g, (z) => OGONKI[z]!)
    .replace(/[\s\u00a0]/g, " ");
}

// Pomijamy je, gdy obok stoi coś konkretniejszego („jak działa join”).
const POMIJANE = new Set(["a", "i", "o", "u", "w", "z", "na", "to", "co", "jak", "czy", "sie", "jest", "dla", "oraz"]);

export function slowa(zapytanie: string): string[] {
  const wszystkie = [
    ...new Set(
      uprosc(zapytanie.slice(0, MAX_ZNAKOW))
        .split(" ")
        .map((s) => s.replace(/^[„”"',.?!]+(?=.)/, "").replace(/([a-z0-9)])[„”"',.?!]+$/, "$1"))
        .filter(Boolean),
    ),
  ];
  const wazne = wszystkie.filter((s) => !POMIJANE.has(s));
  return (wazne.length > 0 ? wazne : wszystkie).slice(0, MAX_SLOW);
}

/** Rdzeń polskiego słowa: „pętla” → „petl”, żeby znaleźć też „pętle” i „pętli”. */
function rdzen(slowo: string): string | null {
  if (!/^[a-z]{5,}$/.test(slowo)) return null;
  const r = slowo.replace(/(ami|ach|owi|iem|ow|om|em|ie|ia|y|i|a|e|o|u)$/, "");
  return r !== slowo && r.length >= 4 ? r : null;
}

const MAKS_KONCOWKA = 4;
const litera = (z: string | undefined) => z !== undefined && /[a-z0-9]/.test(z);
type Zakres = [od: number, doo: number];
type Znalezione = { rodzaj: "cale" | "slowo" | "odmiana" | "srodek"; zakresy: Zakres[] };

/** Najlepszy rodzaj trafienia słowa w uproszczonym tekście: cały wyraz, początek wyrazu, odmiana, a na końcu środek. */
function znajdz(tekst: string, slowo: string): Znalezione | null {
  const cale: Zakres[] = [];
  const poczatki: Zakres[] = [];
  const srodki: Zakres[] = [];
  const odLitery = litera(slowo[0]);
  const doLitery = litera(slowo.at(-1));
  for (let i = tekst.indexOf(slowo); i !== -1; i = tekst.indexOf(slowo, i + slowo.length)) {
    const koniec = i + slowo.length;
    const gdzie = odLitery && litera(tekst[i - 1]) ? srodki : doLitery && litera(tekst[koniec]) ? poczatki : cale;
    gdzie.push([i, koniec]);
  }
  const odmiany: Zakres[] = [];
  const r = rdzen(slowo);
  if (r) {
    for (let i = tekst.indexOf(r); i !== -1; i = tekst.indexOf(r, i + r.length)) {
      if (litera(tekst[i - 1])) continue;
      let koniec = i + r.length;
      while (litera(tekst[koniec])) koniec++;
      if (koniec - i - r.length <= MAKS_KONCOWKA && !tekst.startsWith(slowo, i)) odmiany.push([i, koniec]);
    }
  }
  // „for” ma znaleźć pętlę, a nie „formularz” i „format”
  if (cale.length > 0 && slowo.length <= 3) return { rodzaj: "cale", zakresy: cale };
  if (cale.length + poczatki.length > 0) {
    const zakresy = [...cale, ...poczatki, ...odmiany].sort((a, b) => a[0] - b[0]);
    // sam początek krótkiego słowa mało znaczy („int” w „Intel”)
    return { rodzaj: cale.length > 0 ? "cale" : slowo.length <= 3 ? "srodek" : "slowo", zakresy };
  }
  if (odmiany.length > 0) return { rodzaj: "odmiana", zakresy: odmiany };
  if (srodki.length > 0 && slowo.length >= 4) return { rodzaj: "srodek", zakresy: srodki };
  return null;
}

/** Miejsca do podkreślenia w zwykłym tekście: rosnąco, bez nachodzenia na siebie. */
export function dopasowania(tekst: string, zapytanie: string): Zakres[] {
  const f = uprosc(tekst);
  const zakresy = slowa(zapytanie)
    .flatMap((s) => znajdz(f, s)?.zakresy ?? [])
    .sort((a, b) => a[0] - b[0] || b[1] - a[1]);
  const wynik: Zakres[] = [];
  for (const [od, doo] of zakresy) {
    const ost = wynik.at(-1);
    if (ost && od < ost[1]) ost[1] = Math.max(ost[1], doo);
    else wynik.push([od, doo]);
  }
  return wynik;
}

const tekst = (t: string): Tekst => ({ t, f: uprosc(t) });

/** Markdown jednej linii na zwykły tekst. Kod w `…` zostaje bez zmian. */
function bezZnacznikow(linia: string): string {
  return linia
    .replace(/!\[[^\]]*\]\([^)]*\)/g, "")
    .split(/(`+[^`]+`+)/)
    .map((c, i) =>
      i % 2 === 1
        ? c.replace(/^`+ ?| ?`+$/g, "")
        : c
            .replace(/\[([^\]]*)\]\([^)]*\)/g, "$1")
            .replace(/\*\*|__/g, "")
            .replace(/(^|[^\\*\w])\*([^*\s][^*]*)\*/g, "$1$2"),
    )
    .join("")
    .replace(/\\([|*_`<>#\\-])/g, "$1");
}

/** Dzieli notatkę na sekcje według nagłówków i zdejmuje znaczniki Markdownu. */
export function sekcjeNotatki(md: string): { naglowek: string; tekst: string }[] {
  const sekcje: { naglowek: string; linie: string[] }[] = [{ naglowek: "", linie: [] }];
  let plot: string | null = null;
  for (const linia of md.replace(/\r\n/g, "\n").split("\n")) {
    const p = /^\s*(`{3,}|~{3,})/.exec(linia);
    if (p && (plot === null || linia.trim().startsWith(plot))) {
      plot = plot === null ? p[1]! : null;
      continue;
    }
    const biezaca = sekcje.at(-1)!;
    if (plot !== null) {
      biezaca.linie.push(linia.trim());
      continue;
    }
    const h = /^#{1,6}\s+(.+)$/.exec(linia);
    if (h) {
      sekcje.push({ naglowek: bezZnacznikow(h[1]!).trim(), linie: [] });
      continue;
    }
    if (/^\s*\|?[\s:|-]+\|[\s:|-]*$/.test(linia)) continue; // kreska pod nagłówkiem tabeli
    const wiersz = /^\s*\|(.*)\|\s*$/.exec(linia);
    const goly = wiersz
      ? wiersz[1]!.replace(/\\\|/g, "\u0001").split("|").map((k) => bezZnacznikow(k.replace(/\u0001/g, "|")).trim()).filter(Boolean).join(" · ")
      : bezZnacznikow(linia.replace(/^\s*(?:>\s?)*(?:[-*+]\s+|\d+\.\s+)?/, ""));
    biezaca.linie.push(goly.trim());
  }
  return sekcje
    .map((s) => ({ naglowek: s.naglowek, tekst: s.linie.filter(Boolean).join(" ").replace(/\s+/g, " ") }))
    .filter((s) => s.naglowek || s.tekst);
}

export function zbudujIndeks(notatki: NotatkaWejscie[]): Indeks {
  return notatki.map((n) => ({
    id: n.id,
    kwalifikacja: n.kwalifikacja,
    tytul: tekst(n.tytul),
    dzial: tekst(n.dzial),
    sekcje: sekcjeNotatki(n.tresc).map((s) => ({ naglowek: tekst(s.naglowek), tekst: tekst(s.tekst) })),
  }));
}

/** Pytania i odpowiedzi na końcu lekcji: szukamy w nich, ale nie zdradzamy ich w podglądzie, gdy jest lepsze miejsce. */
const PYTANIA = "sprawdz sie";

const WAGA_TYTULU = { cale: 60, slowo: 50, odmiana: 45, srodek: 4 };
const WAGA_NAGLOWKA = { cale: 14, slowo: 11, odmiana: 10, srodek: 3 };
const WAGA_TRESCI = { cale: 5, slowo: 3, odmiana: 3, srodek: 1 };

function ocen(n: Indeks[number], szukane: string[], fraza: string) {
  let punkty = 0;
  let ile = 0;
  let slabe = 0;
  for (const s of szukane) {
    let zaSlowo = 0;
    let naprawde = false; // coś więcej niż przypadkowy kawałek innego wyrazu
    const wTytule = znajdz(n.tytul.f, s);
    if (wTytule) naprawde = wTytule.rodzaj !== "srodek";
    if (wTytule) zaSlowo += WAGA_TYTULU[wTytule.rodzaj];
    const wDziale = znajdz(n.dzial.f, s);
    if (wDziale && wDziale.rodzaj !== "srodek") [zaSlowo, naprawde] = [zaSlowo + 20, true];
    let naglowek = 0;
    let tresc = 0;
    for (const sek of n.sekcje) {
      const h = znajdz(sek.naglowek.f, s);
      if (h) naglowek = Math.max(naglowek, WAGA_NAGLOWKA[h.rodzaj]);
      const t = znajdz(sek.tekst.f, s);
      if ((h && h.rodzaj !== "srodek") || (t && t.rodzaj !== "srodek")) naprawde = true;
      if (t) tresc += WAGA_TRESCI[t.rodzaj] * t.zakresy.length;
    }
    // logarytm: dziesiąte powtórzenie słowa znaczy mniej niż pierwsze
    zaSlowo += naglowek + 5 * Math.log2(1 + tresc / 5);
    if (zaSlowo > 0) ile++;
    if (zaSlowo > 0 && !naprawde) slabe++;
    punkty += zaSlowo;
  }
  if (szukane.length > 1) {
    if (n.tytul.f.includes(fraza)) punkty += 60;
    else if (n.sekcje.some((s) => s.naglowek.f.includes(fraza))) punkty += 30;
    else if (n.sekcje.some((s) => s.tekst.f.includes(fraza))) punkty += 20;
  }
  return { punkty, ile, slabe };
}

/** Sekcja, którą warto pokazać: najwięcej różnych szukanych słów, potem najwięcej trafień. */
function najlepszaSekcja(n: Indeks[number], szukane: string[], fraza: string): Sekcja | null {
  let naj: Sekcja | null = null;
  let najPunkty = 0;
  for (const s of n.sekcje) {
    let p = 0;
    for (const sl of szukane) {
      const t = znajdz(s.tekst.f, sl);
      if (t) p += 10 + Math.min(t.zakresy.length, 5) + (t.rodzaj === "cale" ? 4 : 0);
      if (znajdz(s.naglowek.f, sl)) p += 6;
    }
    if (p > 0 && szukane.length > 1 && s.tekst.f.includes(fraza)) p += 10;
    if (s.naglowek.f.startsWith(PYTANIA)) p *= 0.2;
    if (p > najPunkty) [naj, najPunkty] = [s, p];
  }
  return naj;
}

/** Kawałek tekstu, w którym mieści się najwięcej szukanych słów, przycięty do całych wyrazów. */
export function fragment(t: string, szukane: string[]): string {
  if (t.length <= DLUGOSC_FRAGMENTU) return t;
  const f = uprosc(t);
  const miejsca = szukane.flatMap((s, nr) => (znajdz(f, s)?.zakresy ?? []).map(([od]) => ({ od, nr })));
  let start = 0;
  let naj = 0;
  for (const m of miejsca.sort((a, b) => a.od - b.od)) {
    const obok = new Set(miejsca.filter((x) => x.od >= m.od && x.od < m.od + DLUGOSC_FRAGMENTU - 50).map((x) => x.nr)).size;
    if (obok > naj) [start, naj] = [m.od, obok];
  }
  let od = Math.max(0, Math.min(start - 40, t.length - DLUGOSC_FRAGMENTU));
  if (od > 0) {
    const spacja = t.indexOf(" ", od);
    od = spacja !== -1 && spacja < start ? spacja + 1 : start;
  }
  let doo = Math.min(t.length, od + DLUGOSC_FRAGMENTU);
  if (doo < t.length) {
    const spacja = t.lastIndexOf(" ", doo);
    if (spacja > od + DLUGOSC_FRAGMENTU / 2) doo = spacja;
  }
  return (od > 0 ? "…" : "") + t.slice(od, doo).replace(/^[·\s]+|[·\s]+$/g, "") + (doo < t.length ? "…" : "");
}

export function szukaj(indeks: Indeks, zapytanie: string): WynikSzukania {
  const pusty: WynikSzukania = { trafienia: [], razem: { inf03: 0, inf04: 0 }, czesciowe: false };
  if (zapytanie.trim().length < MIN_ZNAKOW) return pusty;
  const szukane = slowa(zapytanie);
  if (szukane.length === 0) return pusty;
  const fraza = szukane.join(" ");

  const ocenione = indeks.map((n) => ({ n, ...ocen(n, szukane, fraza) })).filter((x) => x.ile > 0);
  const najwiecej = Math.max(0, ...ocenione.map((x) => x.ile));
  const wybrane = ocenione.filter((x) => x.ile === najwiecej).sort((a, b) => a.slabe - b.slabe || b.punkty - a.punkty);

  const razem = { inf03: 0, inf04: 0 };
  const trafienia: Trafienie[] = [];
  for (const { n } of wybrane) {
    if (++razem[n.kwalifikacja] > NA_KWALIFIKACJE) continue;
    const s = najlepszaSekcja(n, szukane, fraza);
    const pokaz = s ?? n.sekcje[0];
    trafienia.push({
      id: n.id,
      tytul: n.tytul.t,
      dzial: n.dzial.t,
      kwalifikacja: n.kwalifikacja,
      sekcja: s?.naglowek.t ?? "",
      fragment: pokaz ? fragment(pokaz.tekst.t, szukane) : "",
    });
  }
  return { trafienia, razem, czesciowe: wybrane.length > 0 && najwiecej < szukane.length };
}

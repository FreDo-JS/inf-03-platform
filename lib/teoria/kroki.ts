/**
 * Kroki animacji w teorii: czyste funkcje bez Reacta, żeby testy mogły sprawdzić,
 * że animacja pokazuje dokładnie to, co robi algorytm z lekcji.
 */

export type AlgorytmSortowania = "babelkowe" | "wybor" | "wstawianie" | "quicksort";

export type KrokSortowania = {
  /** numery elementów (z tablicy wejściowej) w bieżącej kolejności */
  uklad: number[];
  /** pozycje właśnie porównywane */
  porownywane: number[];
  /** pozycje w części już posortowanej */
  gotowe: number[];
  /** pozycja wyróżniona: minimum, element w ręce albo pivot */
  wyrozniona: number | null;
  /** aktywny zakres (quicksort), reszta jest przygaszona */
  zakres: [number, number] | null;
  porownania: number;
  przestawienia: number;
  opis: string;
};

const od = (a: number, b: number) => Array.from({ length: Math.max(0, b - a) }, (_, i) => a + i);

export function krokiSortowania(alg: AlgorytmSortowania, dane: readonly number[]): KrokSortowania[] {
  const n = dane.length;
  const uklad = od(0, n);
  const t = (i: number) => dane[uklad[i] ?? 0] ?? 0;
  const kroki: KrokSortowania[] = [];
  let porownania = 0;
  let przestawienia = 0;
  const gotowe = new Set<number>();
  const zapisz = (
    opis: string,
    porownywane: number[] = [],
    wyrozniona: number | null = null,
    zakres: [number, number] | null = null,
  ) =>
    kroki.push({
      uklad: [...uklad],
      porownywane,
      gotowe: [...gotowe].sort((a, b) => a - b),
      wyrozniona,
      zakres,
      porownania,
      przestawienia,
      opis,
    });
  const zamien = (a: number, b: number) => {
    const x = uklad[a]!;
    uklad[a] = uklad[b]!;
    uklad[b] = x;
    przestawienia++;
  };
  const koniec = () => {
    for (const i of od(0, n)) gotowe.add(i);
    zapisz("Gotowe, tablica jest posortowana.");
  };

  zapisz("Tablica przed sortowaniem.");

  if (alg === "babelkowe") {
    for (let i = 0; i < n - 1; i++) {
      let zamiana = false;
      for (let j = 0; j < n - 1 - i; j++) {
        porownania++;
        const [a, b] = [t(j), t(j + 1)];
        zapisz(`Przejście ${i + 1}: porównaj sąsiadów ${a} i ${b}.`, [j, j + 1]);
        if (a > b) {
          zamien(j, j + 1);
          zamiana = true;
          zapisz(`${a} > ${b}, więc zamieniają się miejscami.`, [j, j + 1]);
        } else {
          zapisz(`${a} ≤ ${b}, zostają na miejscu.`, [j, j + 1]);
        }
      }
      gotowe.add(n - 1 - i);
      zapisz(
        zamiana
          ? `Koniec przejścia ${i + 1}: ${t(n - 1 - i)} „wypłynęło” na swoje miejsce.`
          : "W całym przejściu nie było zamiany, można skończyć wcześniej.",
      );
      if (!zamiana) break;
    }
  }

  if (alg === "wybor") {
    for (let i = 0; i < n - 1; i++) {
      let min = i;
      zapisz(`Krok ${i + 1}: na razie najmniejszy jest ${t(i)}.`, [], min);
      for (let j = i + 1; j < n; j++) {
        porownania++;
        if (t(j) < t(min)) {
          const stary = t(min);
          min = j;
          zapisz(`${t(j)} < ${stary}, nowe minimum to ${t(j)}.`, [j], min);
        } else {
          zapisz(`${t(j)} ≥ ${t(min)}, minimum bez zmian.`, [j], min);
        }
      }
      const [m, pierwszy] = [t(min), t(i)];
      if (min !== i) zamien(i, min);
      gotowe.add(i);
      zapisz(
        min !== i
          ? `Minimum ${m} zamienia się miejscem z ${pierwszy}.`
          : `${m} już stoi na właściwym miejscu.`,
      );
    }
  }

  if (alg === "wstawianie") {
    gotowe.add(0);
    zapisz(`Pierwszy element (${t(0)}) sam jest już posortowaną częścią.`);
    for (let i = 1; i < n; i++) {
      const x = t(i);
      let j = i - 1;
      zapisz(`Bierzemy ${x} „do ręki”.`, [], i);
      let porownano = false;
      while (j >= 0) {
        porownania++;
        porownano = true;
        if (t(j) <= x) break;
        const wiekszy = t(j);
        zamien(j, j + 1);
        zapisz(`${wiekszy} > ${x}, więc ${wiekszy} przesuwa się w prawo.`, [j + 1], j);
        j--;
      }
      gotowe.add(i);
      zapisz(
        porownano && j >= 0
          ? `${t(j)} ≤ ${x}, więc ${x} wstawiamy tutaj.`
          : `Po lewej nic już nie ma, ${x} trafia na początek.`,
        j >= 0 ? [j] : [],
      );
    }
  }

  if (alg === "quicksort") {
    // ten sam podział co w lekcji: schemat Lomuto, pivot = ostatni element
    const sortuj = (l: number, p: number) => {
      if (l > p) return;
      if (l === p) {
        gotowe.add(l);
        zapisz(`Został jeden element (${t(l)}), więc ta część jest gotowa.`, [], null, [l, p]);
        return;
      }
      const pivot = t(p);
      zapisz(`Pivot to ostatni element części: ${pivot}.`, [], p, [l, p]);
      let i = l - 1;
      for (let j = l; j < p; j++) {
        porownania++;
        const x = t(j);
        if (x <= pivot) {
          i++;
          if (i !== j) zamien(i, j);
          zapisz(`${x} ≤ ${pivot}, trafia do lewej części.`, [i], p, [l, p]);
        } else {
          zapisz(`${x} > ${pivot}, zostaje po prawej.`, [j], p, [l, p]);
        }
      }
      if (i + 1 !== p) zamien(i + 1, p);
      gotowe.add(i + 1);
      zapisz(`Pivot ${pivot} staje między częściami, to jego ostateczne miejsce.`, [], i + 1, [l, p]);
      sortuj(l, i);
      sortuj(i + 2, p);
    };
    sortuj(0, n - 1);
  }

  koniec();
  return kroki;
}

export type KrokWyszukiwania = {
  lewy: number;
  prawy: number;
  srodek: number | null;
  /** ile elementów porównano do tej chwili */
  porownania: number;
  wynik: number | null;
  koniec: boolean;
  opis: string;
};

export function krokiWyszukiwania(dane: readonly number[], szukana: number): KrokWyszukiwania[] {
  let lewy = 0;
  let prawy = dane.length - 1;
  let porownania = 0;
  const kroki: KrokWyszukiwania[] = [];
  const zapisz = (opis: string, srodek: number | null = null, wynik: number | null = null, koniec = false) =>
    kroki.push({ lewy, prawy, srodek, porownania, wynik, koniec, opis });

  zapisz(`Szukamy ${szukana}. Na początku zakres to cała tablica: lewy = 0, prawy = ${prawy}.`);
  while (lewy <= prawy) {
    const s = Math.floor((lewy + prawy) / 2);
    const x = dane[s] ?? 0;
    porownania++;
    zapisz(`Środek: (${lewy} + ${prawy}) / 2 = ${s}. Pod tym indeksem stoi ${x}.`, s);
    if (x === szukana) {
      zapisz(`${x} = ${szukana}, znaleziono pod indeksem ${s}.`, s, s, true);
      return kroki;
    }
    if (x < szukana) {
      lewy = s + 1;
      zapisz(`${x} < ${szukana}, więc odpada lewa część: lewy = ${lewy}.`);
    } else {
      prawy = s - 1;
      zapisz(`${x} > ${szukana}, więc odpada prawa część: prawy = ${prawy}.`);
    }
  }
  zapisz(`Zakres jest pusty (lewy > prawy), liczby ${szukana} nie ma. Wynik: −1.`, null, -1, true);
  return kroki;
}

export type Uczen = { id: number; imie: string; klasaId: number | null };
export type Klasa = { id: number; nazwa: string };
export type RodzajZlaczenia = "INNER" | "LEFT" | "RIGHT";
export type WierszWyniku = { imie: string | null; klasa: string | null };

export const UCZNIOWIE: readonly Uczen[] = [
  { id: 1, imie: "Ala", klasaId: 1 },
  { id: 2, imie: "Olek", klasaId: 2 },
  { id: 3, imie: "Iga", klasaId: 1 },
  { id: 4, imie: "Jan", klasaId: null },
];
export const KLASY: readonly Klasa[] = [
  { id: 1, nazwa: "1A" },
  { id: 2, nazwa: "2B" },
  { id: 3, nazwa: "3C" },
];

export type KrokZlaczenia = {
  uczen: number | null;
  klasa: number | null;
  para: boolean;
  wynik: WierszWyniku[];
  opis: string;
};

export function krokiZlaczenia(rodzaj: RodzajZlaczenia): KrokZlaczenia[] {
  const wynik: WierszWyniku[] = [];
  const kroki: KrokZlaczenia[] = [];
  const zapisz = (opis: string, uczen: number | null = null, klasa: number | null = null) =>
    kroki.push({ uczen, klasa, para: uczen !== null && klasa !== null, wynik: [...wynik], opis });

  zapisz("Dla każdego ucznia szukamy klasy, w której k.id = u.klasa_id.");
  UCZNIOWIE.forEach((u, i) => {
    const k = KLASY.findIndex((x) => x.id === u.klasaId);
    const klasa = KLASY[k];
    if (klasa) {
      wynik.push({ imie: u.imie, klasa: klasa.nazwa });
      zapisz(`${u.imie} ma klasa_id = ${u.klasaId}, pasuje klasa ${klasa.nazwa}. Para trafia do wyniku.`, i, k);
    } else if (rodzaj === "LEFT") {
      wynik.push({ imie: u.imie, klasa: null });
      zapisz(`${u.imie} nie ma pary, ale LEFT JOIN zachowuje lewą tabelę. W miejsce klasy wchodzi NULL.`, i);
    } else {
      zapisz(`${u.imie} ma klasa_id = NULL, czyli nie ma pary. ${rodzaj} JOIN pomija ten wiersz.`, i);
    }
  });
  KLASY.forEach((k, i) => {
    if (UCZNIOWIE.some((u) => u.klasaId === k.id)) return;
    if (rodzaj === "RIGHT") {
      wynik.push({ imie: null, klasa: k.nazwa });
      zapisz(`Klasa ${k.nazwa} nie ma ucznia, ale RIGHT JOIN zachowuje prawą tabelę. W miejsce imienia wchodzi NULL.`, null, i);
    } else {
      zapisz(`Klasa ${k.nazwa} nie ma żadnego ucznia, więc nie pojawia się w wyniku.`, null, i);
    }
  });
  zapisz(`Koniec. ${rodzaj} JOIN zwraca wierszy: ${wynik.length}.`);
  return kroki;
}

export type KrokWskaznika = {
  linia: number | null;
  x: number | null;
  y: number | null;
  /** na co wskazuje p; null = p jeszcze nie istnieje */
  p: "x" | "y" | null;
  /** co właśnie się zmieniło albo zostało odczytane */
  aktywne: ("x" | "y" | "p")[];
  ekran: string[];
  opis: string;
};

export const ADRES_X = "0x1000";
export const ADRES_Y = "0x1004";
export const KOD_WSKAZNIKI: readonly string[] = [
  "int x = 42;",
  "int *p = &x;",
  "cout << p;",
  "cout << *p;",
  "*p = 100;",
  "cout << x;",
  "int y = 7;",
  "p = &y;",
  "*p = 8;",
];

export function krokiWskaznikow(): KrokWskaznika[] {
  const kroki: KrokWskaznika[] = [];
  const s: Omit<KrokWskaznika, "linia" | "aktywne" | "opis"> = { x: null, y: null, p: null, ekran: [] };
  const zapisz = (linia: number | null, aktywne: KrokWskaznika["aktywne"], opis: string) =>
    kroki.push({ ...s, ekran: [...s.ekran], linia, aktywne, opis });

  zapisz(null, [], "Pamięć przed startem programu. Adresy są przykładowe.");
  s.x = 42;
  zapisz(0, ["x"], "Powstaje zmienna x. Pod jej adresem zapisana jest liczba 42.");
  s.p = "x";
  zapisz(1, ["p"], `&x to adres zmiennej x. Wskaźnik p zapamiętuje ${ADRES_X}, a nie liczbę 42.`);
  s.ekran.push(ADRES_X);
  zapisz(2, ["p"], "Samo p to adres, więc na ekranie pojawia się adres.");
  s.ekran.push("42");
  zapisz(3, ["p", "x"], "*p znaczy: idź pod zapamiętany adres i weź wartość. To 42.");
  s.x = 100;
  zapisz(4, ["p", "x"], "*p po lewej stronie zmienia wartość pod adresem, czyli samo x.");
  s.ekran.push("100");
  zapisz(5, ["x"], "x ma teraz 100, choć nigdzie nie napisaliśmy x = 100.");
  s.y = 7;
  zapisz(6, ["y"], "Powstaje druga zmienna, y. Ma własny adres.");
  s.p = "y";
  zapisz(7, ["p"], "Wskaźnik można przepiąć: teraz p przechowuje adres y.");
  s.y = 8;
  zapisz(8, ["p", "y"], "Tym razem *p zmienia y. Zmienna x zostaje bez zmian.");
  return kroki;
}

/** Kontrast dwóch kolorów #rrggbb według WCAG (1–21). */
export function kontrast(a: string, b: string): number {
  const jasnosc = (hex: string) => {
    const kanal = (i: number) => {
      const c = parseInt(hex.slice(i, i + 2), 16) / 255;
      return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
    };
    return 0.2126 * kanal(1) + 0.7152 * kanal(3) + 0.0722 * kanal(5);
  };
  const [l1, l2] = [jasnosc(a), jasnosc(b)];
  return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
}

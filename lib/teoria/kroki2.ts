/**
 * Druga partia animacji w teorii: czyste funkcje bez Reacta. Testy sprawdzają,
 * że liczby i kolejność zgadzają się z lekcjami (tests/js/teoria-wizualizacje2.test.mjs).
 */

const od = (a: number, b: number) => Array.from({ length: Math.max(0, b - a) }, (_, i) => a + i);
const pl = (x: number, miejsca = 2) => String(Number(x.toFixed(miejsca))).replace(".", ",").replace("-", "−");
export const liczbaPl = pl;

// --- pętle -------------------------------------------------------------------

export type RodzajPetli = "for" | "while" | "do";
export type CzescPetli = "start" | "warunek" | "cialo" | "krok" | "koniec";
export type KrokPetli = { czesc: CzescPetli; i: number; ekran: number[]; spelniony: boolean | null; opis: string };
export const KONIEC_PETLI = 3;

/** kod podzielony na fragmenty, żeby podświetlić samą część, która właśnie działa */
export function kodPetli(rodzaj: RodzajPetli, start: number): [string, CzescPetli?][][] {
  const init: [string, CzescPetli?] = [`int i = ${start}`, "start"];
  const war: [string, CzescPetli?] = [`i <= ${KONIEC_PETLI}`, "warunek"];
  const cialo: [string, CzescPetli?][] = [["    "], ['cout << i << " ";', "cialo"]];
  const krok: [string, CzescPetli?][] = [["    "], ["i++;", "krok"]];
  const dalej: [string, CzescPetli?][] = [["// dalsza część programu", "koniec"]];
  if (rodzaj === "for") return [[["for ("], init, ["; "], war, ["; "], ["i++", "krok"], [") {"]], cialo, [["}"]], dalej, [[" "]], [[" "]]];
  if (rodzaj === "while") return [[init, [";"]], [["while ("], war, [") {"]], cialo, krok, [["}"]], dalej];
  return [[init, [";"]], [["do {"]], cialo, krok, [["} while ("], war, [");"]], dalej];
}

export function krokiPetli(rodzaj: RodzajPetli, start: number): KrokPetli[] {
  const kroki: KrokPetli[] = [];
  const ekran: number[] = [];
  let i = start;
  const zapisz = (czesc: CzescPetli, opis: string, spelniony: boolean | null = null) =>
    kroki.push({ czesc, i, ekran: [...ekran], spelniony, opis });
  const warunek = () => {
    const tak = i <= KONIEC_PETLI;
    zapisz("warunek", `Warunek: ${i} <= ${KONIEC_PETLI}? ${tak ? "Prawda, robimy kolejny obrót." : "Fałsz, pętla się kończy."}`, tak);
    return tak;
  };
  const cialo = () => {
    ekran.push(i);
    zapisz("cialo", `Ciało pętli: na ekran trafia ${i}.`);
  };
  const krok = () => {
    i++;
    zapisz("krok", `Krok: i rośnie do ${i}.`);
  };
  zapisz("start", `Inicjalizacja, tylko raz: i = ${i}.`);
  if (rodzaj === "do") {
    do {
      cialo();
      krok();
    } while (warunek());
  } else {
    while (warunek()) {
      cialo();
      krok();
    }
  }
  const ile = ekran.length;
  const razy = ile === 0 ? "ani razu" : ile === 1 ? "1 raz" : `${ile} razy`;
  zapisz("koniec", `Koniec pętli. Ciało wykonało się ${razy}.`);
  return kroki;
}

// --- rekurencja ----------------------------------------------------------------

export const KOD_SILNI = ["long long silnia(int n) {", "    if (n <= 1) return 1;", "    return n * silnia(n - 1);", "}"];
export type KrokSilni = { ramki: { n: number; wynik: number | null }[]; linia: number | null; wynik: number | null; opis: string };

export function krokiSilni(n: number): KrokSilni[] {
  const kroki: KrokSilni[] = [];
  const ramki: { n: number; wynik: number | null }[] = [];
  const zapisz = (linia: number | null, opis: string, wynik: number | null = null) =>
    kroki.push({ ramki: ramki.map((r) => ({ ...r })), linia, wynik, opis });
  zapisz(null, `Program woła silnia(${n}). Stos wywołań jest pusty.`);
  const silnia = (m: number): number => {
    ramki.push({ n: m, wynik: null });
    const ja = ramki[ramki.length - 1]!;
    if (m <= 1) {
      ja.wynik = 1;
      zapisz(1, `silnia(${m}): warunek zakończenia. Zwraca 1 i nie woła nikogo więcej.`);
      return 1;
    }
    zapisz(2, `silnia(${m}) potrzebuje wyniku silnia(${m - 1}), więc czeka na stosie.`);
    const nizej = silnia(m - 1);
    ramki.pop();
    ja.wynik = m * nizej;
    zapisz(2, `silnia(${m - 1}) zwróciła ${nizej}. Teraz silnia(${m}) = ${m} · ${nizej} = ${ja.wynik}.`);
    return ja.wynik;
  };
  const w = silnia(n);
  ramki.pop();
  zapisz(null, `Stos znów jest pusty, a wynik to silnia(${n}) = ${w}.`, w);
  return kroki;
}

// --- stos i kolejka --------------------------------------------------------------

export type KrokStosu = { kod: string | null; w: number[]; wyszly: number[]; wyrozniony: number | null; zwrot: number | null; opis: string };

/** operacje z przykładu w lekcji: 3, 7, 1 wchodzą, jeden wychodzi, potem peek */
export function krokiStruktury(rodzaj: "stos" | "kolejka"): KrokStosu[] {
  const stos = rodzaj === "stos";
  const w: number[] = [];
  const wyszly: number[] = [];
  const kroki: KrokStosu[] = [];
  const zapisz = (kod: string | null, opis: string, wyrozniony: number | null = null, zwrot: number | null = null) =>
    kroki.push({ kod, w: [...w], wyszly: [...wyszly], wyrozniony, zwrot, opis });
  zapisz(null, stos ? "Pusty stos. Elementy odkładamy i zdejmujemy tylko z góry." : "Pusta kolejka. Dodajemy na końcu, zabieramy z przodu.");
  for (const x of [3, 7, 1]) {
    w.push(x);
    zapisz(`${stos ? "push" : "enqueue"}(${x})`, stos ? `${x} ląduje na wierzchu stosu.` : `${x} staje na końcu kolejki.`, x);
  }
  const zdejmij = () => {
    const x = (stos ? w.pop() : w.shift())!;
    wyszly.push(x);
    zapisz(
      stos ? "pop()" : "dequeue()",
      stos ? `Wychodzi ${x}, czyli element włożony jako ostatni (LIFO).` : `Wychodzi ${x}, czyli element, który przyszedł pierwszy (FIFO).`,
      x,
      x,
    );
  };
  zdejmij();
  const p = (stos ? w.at(-1) : w[0])!;
  zapisz("peek()", `Podgląd: ${stos ? "na wierzchu" : "z przodu"} jest ${p}. Nic nie wychodzi.`, p, p);
  return kroki;
}

// --- drzewo BST --------------------------------------------------------------------

export const DANE_BST = [8, 3, 10, 1, 6, 14, 4, 7];
export type WezelBst = { v: number; lewy: number | null; prawy: number | null; rodzic: number | null; poziom: number; kolumna: number };

export function budujBst(dane: readonly number[]): Map<number, WezelBst> {
  const drzewo = new Map<number, WezelBst>();
  const korzen = dane[0];
  for (const v of dane) {
    const nowy: WezelBst = { v, lewy: null, prawy: null, rodzic: null, poziom: 0, kolumna: 0 };
    let akt = v === korzen ? null : (korzen ?? null);
    while (akt !== null) {
      const w: WezelBst = drzewo.get(akt)!;
      nowy.rodzic = akt;
      nowy.poziom = w.poziom + 1;
      const strona = v < akt ? "lewy" : "prawy";
      if (w[strona] === null) {
        w[strona] = v;
        akt = null;
      } else akt = w[strona];
    }
    drzewo.set(v, nowy);
  }
  // kolumna = numer w porządku in-order, dzięki temu gałęzie nigdy się nie przecinają
  przejdzBst(drzewo, korzen ?? 0, "in-order").forEach((v, i) => (drzewo.get(v)!.kolumna = i));
  return drzewo;
}

export type PrzejscieBst = "in-order" | "pre-order" | "post-order" | "bfs";
export function przejdzBst(drzewo: Map<number, WezelBst>, korzen: number, jak: PrzejscieBst): number[] {
  const wynik: number[] = [];
  if (jak === "bfs") {
    const kolejka = [korzen];
    while (kolejka.length) {
      const w = drzewo.get(kolejka.shift()!)!;
      wynik.push(w.v);
      if (w.lewy !== null) kolejka.push(w.lewy);
      if (w.prawy !== null) kolejka.push(w.prawy);
    }
    return wynik;
  }
  const idz = (v: number | null) => {
    if (v === null) return;
    const w = drzewo.get(v)!;
    if (jak === "pre-order") wynik.push(v);
    idz(w.lewy);
    if (jak === "in-order") wynik.push(v);
    idz(w.prawy);
    if (jak === "post-order") wynik.push(v);
  };
  idz(korzen);
  return wynik;
}

export type KrokBst = { widoczne: number[]; droga: number[]; nowy: number | null; odwiedzone: number[]; opis: string };

export function krokiBst(jak: "budowa" | PrzejscieBst): KrokBst[] {
  const drzewo = budujBst(DANE_BST);
  const korzen = DANE_BST[0]!;
  if (jak === "budowa") {
    const kroki: KrokBst[] = [{ widoczne: [], droga: [], nowy: null, odwiedzone: [], opis: `Wstawiamy po kolei: ${DANE_BST.join(", ")}.` }];
    DANE_BST.forEach((v, nr) => {
      const droga: number[] = [];
      for (let r = drzewo.get(v)!.rodzic; r !== null; r = drzewo.get(r)!.rodzic) droga.unshift(r);
      const opis = droga.length
        ? `Wstawiamy ${v}: ${droga.map((r) => `${v} ${v < r ? "<" : ">"} ${r}, w ${v < r ? "lewo" : "prawo"}`).join("; ")}.`
        : `Pierwsza liczba, ${v}, zostaje korzeniem.`;
      kroki.push({ widoczne: DANE_BST.slice(0, nr + 1), droga, nowy: v, odwiedzone: [], opis });
    });
    return kroki;
  }
  const kolejnosc = przejdzBst(drzewo, korzen, jak);
  const zasada = {
    "in-order": "In-order: lewe poddrzewo, węzeł, prawe poddrzewo.",
    "pre-order": "Pre-order: węzeł, lewe poddrzewo, prawe poddrzewo.",
    "post-order": "Post-order: lewe poddrzewo, prawe poddrzewo, węzeł.",
    bfs: "BFS: poziom po poziomie, od lewej do prawej.",
  }[jak];
  const razem = kolejnosc.length;
  return od(0, razem + 1).map((ile) => ({
    widoczne: [...DANE_BST],
    droga: [],
    nowy: ile === 0 ? null : kolejnosc[ile - 1]!,
    odwiedzone: kolejnosc.slice(0, ile),
    opis:
      ile === razem
        ? `Wynik: ${kolejnosc.join(", ")}.${jak === "in-order" ? " In-order w BST zawsze daje liczby rosnąco." : ""}`
        : ile === 0
          ? zasada
          : `${zasada} Teraz ${kolejnosc[ile - 1]}.`,
  }));
}

// --- pętla zdarzeń --------------------------------------------------------------------

export const KOD_ASYNC = [
  'console.log("1");',
  'setTimeout(() => console.log("2"), 0);',
  'Promise.resolve().then(() => console.log("3"));',
  'console.log("4");',
];
export type KrokZdarzen = { linia: number | null; stos: string | null; mikro: string[]; makro: string[]; ekran: string[]; opis: string };
const L = (x: string) => `log("${x}")`;
export const KROKI_ASYNC: KrokZdarzen[] = [
  { linia: null, stos: null, mikro: [], makro: [], ekran: [], opis: "JavaScript ma jeden stos. Najpierw wykona cały zwykły kod, linia po linii." },
  { linia: 0, stos: L("1"), mikro: [], makro: [], ekran: ["1"], opis: "Zwykły kod: od razu wypisuje 1." },
  { linia: 1, stos: "setTimeout", mikro: [], makro: [L("2")], ekran: ["1"], opis: "Timer odkłada funkcję do makrozadań. Nawet 0 ms nie znaczy „teraz”." },
  { linia: 2, stos: "then", mikro: [L("3")], makro: [L("2")], ekran: ["1"], opis: "Obietnica odkłada funkcję do mikrozadań." },
  { linia: 3, stos: L("4"), mikro: [L("3")], makro: [L("2")], ekran: ["1", "4"], opis: "Znów zwykły kod: wypisuje 4." },
  { linia: null, stos: L("3"), mikro: [], makro: [L("2")], ekran: ["1", "4", "3"], opis: "Zwykły kod się skończył. Najpierw idą wszystkie mikrozadania: 3." },
  { linia: null, stos: L("2"), mikro: [], makro: [], ekran: ["1", "4", "3", "2"], opis: "Dopiero teraz makrozadanie z timera: 2." },
  { linia: null, stos: null, mikro: [], makro: [], ekran: ["1", "4", "3", "2"], opis: "Wynik: 1, 4, 3, 2." },
];

// --- kopia płytka i głęboka ---------------------------------------------------------------

export type RodzajKopii = "przypisanie" | "plytka" | "gleboka";
export type StanKopii = {
  linia: number;
  /** obiekty w pamięci, `lista` to numer listy */
  obiekty: { nazwa: string; lista: number }[];
  listy: string[][];
  /** na który obiekt wskazuje zmienna b (null = jeszcze nie ma) */
  b: number | null;
  opis: string;
};

export function kodKopii(r: RodzajKopii): string[] {
  const srodek = {
    przypisanie: "var b = a;",
    plytka: "var b = new Klasa { Nazwa = a.Nazwa, Uczniowie = a.Uczniowie };",
    gleboka: "var b = new Klasa { Nazwa = a.Nazwa, Uczniowie = new List<string>(a.Uczniowie) };",
  }[r];
  return ['var a = …;  // "3a", ["Ala"]', srodek, 'b.Nazwa = "3b";', 'b.Uczniowie.Add("Ola");'];
}

export function krokiKopii(r: RodzajKopii): StanKopii[] {
  type K = { nazwa: string; uczniowie: string[] };
  const a: K = { nazwa: "3a", uczniowie: ["Ala"] };
  let b: K | null = null;
  const kroki: StanKopii[] = [];
  // zapis prawdziwego stanu obiektów: te same odwołania dają te same numery
  const zapisz = (linia: number, opis: string) => {
    const ob = b === null || b === a ? [a] : [a, b];
    const listy = [...new Set(ob.map((x) => x.uczniowie))];
    kroki.push({
      linia,
      obiekty: ob.map((x) => ({ nazwa: x.nazwa, lista: listy.indexOf(x.uczniowie) })),
      listy: listy.map((l) => [...l]),
      b: b === null ? null : ob.indexOf(b),
      opis,
    });
  };
  zapisz(0, "Jest jeden obiekt z listą uczniów. Zmienna a przechowuje odwołanie do niego.");
  if (r === "przypisanie") b = a;
  if (r === "plytka") b = { ...a };
  if (r === "gleboka") b = { ...a, uczniowie: [...a.uczniowie] };
  zapisz(
    1,
    {
      przypisanie: "To nie jest kopia. Zmienna b wskazuje na ten sam obiekt.",
      plytka: "Powstał nowy obiekt, ale lista jest wspólna, bo skopiowało się tylko odwołanie do niej.",
      gleboka: "Powstał nowy obiekt i nowa lista. Nic nie jest wspólne.",
    }[r],
  );
  b!.nazwa = "3b";
  zapisz(2, r === "przypisanie" ? "Zmiana przez b jest widoczna w a, bo to jeden obiekt: a.Nazwa to też 3b." : "Nazwa zmienia się tylko w kopii. W oryginale dalej jest 3a.");
  b!.uczniowie.push("Ola");
  zapisz(
    3,
    r === "gleboka" ? "Ola trafia tylko na listę w kopii. Oryginał jest nietknięty." : "Ola pojawia się także w oryginale, bo lista jest jedna.",
  );
  return kroki;
}

// --- szyfr Cezara ---------------------------------------------------------------------------

export function cezar(tekst: string, k: number): string {
  const p = ((k % 26) + 26) % 26;
  return tekst.replace(/[a-z]/gi, (z) => {
    const baza = z <= "Z" ? 65 : 97;
    return String.fromCharCode(baza + ((z.charCodeAt(0) - baza + p) % 26));
  });
}

// --- komiwojażer --------------------------------------------------------------------------------

export type Miasto = { nazwa: string; szer: number; dl: number };
export const MIASTA: readonly Miasto[] = [
  { nazwa: "Gdańsk", szer: 54.35, dl: 18.65 },
  { nazwa: "Poznań", szer: 52.41, dl: 16.93 },
  { nazwa: "Wrocław", szer: 51.11, dl: 17.03 },
  { nazwa: "Łódź", szer: 51.76, dl: 19.46 },
  { nazwa: "Warszawa", szer: 52.23, dl: 21.01 },
  { nazwa: "Kraków", szer: 50.06, dl: 19.94 },
  { nazwa: "Lublin", szer: 51.25, dl: 22.57 },
];

/** odległość w linii prostej, w pełnych kilometrach */
export function odleglosc(a: Miasto, b: Miasto): number {
  const r = Math.PI / 180;
  const h =
    Math.sin(((b.szer - a.szer) * r) / 2) ** 2 + Math.cos(a.szer * r) * Math.cos(b.szer * r) * Math.sin(((b.dl - a.dl) * r) / 2) ** 2;
  return Math.round(2 * 6371 * Math.asin(Math.sqrt(h)));
}
export const macierz = (m: readonly Miasto[]) => m.map((a) => m.map((b) => odleglosc(a, b)));
export const dlugoscTrasy = (odl: readonly (readonly number[])[], trasa: readonly number[]) =>
  trasa.slice(1).reduce((s, m, i) => s + odl[trasa[i]!]![m]!, 0);

export function najblizszySasiad(odl: readonly (readonly number[])[], start: number): number[] {
  const trasa = [start];
  while (trasa.length < odl.length) {
    const akt = trasa.at(-1)!;
    const wolne = od(0, odl.length).filter((j) => !trasa.includes(j));
    trasa.push(wolne.reduce((naj, j) => (odl[akt]![j]! < odl[akt]![naj]! ? j : naj)));
  }
  return [...trasa, start];
}

/** brute force: sprawdza wszystkie trasy z miasta 0 */
export function najlepszaTrasa(odl: readonly (readonly number[])[]): number[] {
  let naj: number[] = [];
  let min = Infinity;
  const szukaj = (trasa: number[], suma: number) => {
    if (suma >= min) return;
    if (trasa.length === odl.length) {
      const cala = suma + odl[trasa.at(-1)!]![0]!;
      if (cala < min) {
        min = cala;
        naj = [...trasa, 0];
      }
      return;
    }
    for (let j = 1; j < odl.length; j++) if (!trasa.includes(j)) szukaj([...trasa, j], suma + odl[trasa.at(-1)!]![j]!);
  };
  szukaj([0], 0);
  return naj;
}

// --- filtr na obrazie ------------------------------------------------------------------------------

export type Filtr = "usredniajacy" | "wyostrzajacy" | "krawedzie";
export const FILTRY: Record<Filtr, { jadro: number[]; dzielnik: number }> = {
  usredniajacy: { jadro: [1, 1, 1, 1, 1, 1, 1, 1, 1], dzielnik: 9 },
  wyostrzajacy: { jadro: [0, -1, 0, -1, 5, -1, 0, -1, 0], dzielnik: 1 },
  krawedzie: { jadro: [0, -1, 0, -1, 4, -1, 0, -1, 0], dzielnik: 1 },
};
export const BOK_OBRAZU = 8;
// ciemne tło z jasnym kwadratem i jedną „zepsutą” kropką
export const OBRAZ: readonly number[] = od(0, 64).map((nr) => {
  const [w, k] = [Math.floor(nr / 8), nr % 8];
  if (w === 1 && k === 6) return 200;
  return w >= 3 && w <= 6 && k >= 1 && k <= 4 ? 180 : 40;
});
export const przytnij = (x: number) => Math.min(255, Math.max(0, Math.round(x)));

/** wynik splotu dla środka w wierszu w, kolumnie k (bez brzegu obrazu) */
export function splot(w: number, k: number, filtr: Filtr) {
  const { jadro, dzielnik } = FILTRY[filtr];
  const okno = od(0, 9).map((i) => OBRAZ[(w - 1 + Math.floor(i / 3)) * BOK_OBRAZU + (k - 1 + (i % 3))]!);
  const suma = okno.reduce((s, p, i) => s + p * jadro[i]!, 0);
  return { okno, suma, wynik: przytnij(suma / dzielnik) };
}

// --- schemat blokowy: suma od 1 do n ------------------------------------------------------------------

export type BlokSumy = "start" | "wczytaj" | "ustaw" | "warunek" | "dodaj" | "wypisz" | "stop";
export type KrokSumy = { blok: BlokSumy; suma: number | null; i: number | null; opis: string };
export function krokiSumy(n: number): KrokSumy[] {
  const kroki: KrokSumy[] = [
    { blok: "start", suma: null, i: null, opis: "START to owal. Od niego zaczynamy." },
    { blok: "wczytaj", suma: null, i: null, opis: `Równoległobok, czyli wejście: wczytujemy n = ${n}.` },
  ];
  let suma = 0;
  let i = 1;
  kroki.push({ blok: "ustaw", suma, i, opis: "Prostokąt, czyli operacja: suma ← 0, i ← 1." });
  for (;;) {
    const tak = i <= n;
    kroki.push({ blok: "warunek", suma, i, opis: `Romb, czyli pytanie: ${i} ≤ ${n}? ${tak ? "TAK, wchodzimy do pętli." : "NIE, wychodzimy z pętli."}` });
    if (!tak) break;
    const przed = suma;
    suma += i;
    i++;
    kroki.push({ blok: "dodaj", suma, i, opis: `suma ← ${przed} + ${i - 1} = ${suma}, i ← ${i}. Strzałka wraca do pytania.` });
  }
  kroki.push({ blok: "wypisz", suma, i, opis: `Równoległobok, czyli wyjście: na ekranie pojawia się ${suma}.` });
  kroki.push({ blok: "stop", suma, i, opis: "STOP. Algorytm się zakończył." });
  return kroki;
}

// --- złożoność ------------------------------------------------------------------------------------------

export const KLASY = [
  { id: "1", nazwa: "O(1)", f: () => 1 },
  { id: "log", nazwa: "O(log n)", f: (n: number) => Math.log2(n) },
  { id: "n", nazwa: "O(n)", f: (n: number) => n },
  { id: "nlog", nazwa: "O(n log n)", f: (n: number) => n * Math.log2(n) },
  { id: "n2", nazwa: "O(n²)", f: (n: number) => n * n },
  { id: "2n", nazwa: "O(2ⁿ)", f: (n: number) => 2 ** n },
] as const;

// --- perceptron ---------------------------------------------------------------------------------------------

export const KONCERT = { x: [1, 0, 1], w: [0.6, 0.2, 0.4], b: -0.7 } as const;
/** zaokrąglenie usuwa ślad po ułamkach dwójkowych (0,1 + 0,2), żeby próg działał tak jak na kartce */
export function perceptron(x: readonly number[], w: readonly number[], b: number) {
  const z = Number((x.reduce((s, xi, i) => s + xi * (w[i] ?? 0), 0) + b).toFixed(6));
  return { z, y: z >= 0 ? 1 : 0 };
}
export const AKTYWACJE = [
  { id: "progowa", nazwa: "Progowa", f: (z: number) => (z >= 0 ? 1 : 0) },
  { id: "sigmoidalna", nazwa: "Sigmoidalna", f: (z: number) => 1 / (1 + Math.exp(-z)) },
  { id: "tanh", nazwa: "tanh", f: (z: number) => Math.tanh(z) },
  { id: "relu", nazwa: "ReLU", f: (z: number) => Math.max(0, z) },
] as const;

// --- przeuczenie ------------------------------------------------------------------------------------------------

// Punkty wokół tej samej krzywej: na jednych model się uczy, drugich nie widział.
export const TRENING: readonly [number, number][] = [
  [-1, 0.82], [-0.72, 0.28], [-0.45, 0.32], [-0.15, -0.06], [0.14, 0.14], [0.43, 0.08], [0.71, 0.58], [1, 0.96],
];
export const TEST: readonly [number, number][] = [
  [-0.88, 0.66], [-0.6, 0.4], [-0.3, 0.12], [0, 0.02], [0.28, 0.02], [0.57, 0.38], [0.86, 0.68],
];

/** współczynniki wielomianu metodą najmniejszych kwadratów */
export function dopasuj(punkty: readonly (readonly [number, number])[], stopien: number): number[] {
  const m = stopien + 1;
  const a = od(0, m).map((w) => [
    ...od(0, m).map((k) => punkty.reduce((s, [x]) => s + x ** (w + k), 0)),
    punkty.reduce((s, [x, y]) => s + y * x ** w, 0),
  ]);
  for (let k = 0; k < m; k++) {
    const naj = od(k, m).reduce((n, w) => (Math.abs(a[w]![k]!) > Math.abs(a[n]![k]!) ? w : n), k);
    [a[k], a[naj]] = [a[naj]!, a[k]!];
    for (let w = 0; w < m; w++) {
      if (w === k) continue;
      const q = a[w]![k]! / a[k]![k]!;
      for (let j = k; j <= m; j++) a[w]![j]! -= q * a[k]![j]!;
    }
  }
  return a.map((w, i) => w[m]! / w[i]!);
}
export const wielomian = (wsp: readonly number[], x: number) => wsp.reduce((s, c, i) => s + c * x ** i, 0);
export const sredniBlad = (wsp: readonly number[], punkty: readonly (readonly [number, number])[]) =>
  punkty.reduce((s, [x, y]) => s + Math.abs(wielomian(wsp, x) - y), 0) / punkty.length;

// --- SQL injection ----------------------------------------------------------------------------------------------------

export type SposobSql = "sklejanie" | "przygotowane";
export type RodzajWpisu = "uczciwy" | "komentarz" | "zawsze";
export const UZYTKOWNICY = [
  { login: "admin", haslo: "Zima-77" },
  { login: "ola", haslo: "kot5" },
  { login: "jan", haslo: "rower" },
] as const;
export const WPISY: Record<RodzajWpisu, { login: string; haslo: string }> = {
  uczciwy: { login: "ola", haslo: "kot5" },
  komentarz: { login: "admin' -- ", haslo: "abc" },
  zawsze: { login: "ola", haslo: "' OR '1'='1" },
};
/** kod = napisał programista, dane = wartość, atak = dane, które stały się kodem, komentarz = baza to pomija */
export type Fragment = { t: string; rola: "kod" | "dane" | "atak" | "komentarz" };

export function zapytanieSql(sposob: SposobSql, wpis: RodzajWpisu): { fragmenty: Fragment[]; znalezieni: string[] } {
  const { login, haslo } = WPISY[wpis];
  const kod = (t: string): Fragment => ({ t, rola: "kod" });
  if (sposob === "przygotowane") {
    return {
      fragmenty: [kod("SELECT * FROM uzytkownicy WHERE login = ? AND haslo = ?")],
      znalezieni: UZYTKOWNICY.filter((u) => u.login === login && u.haslo === haslo).map((u) => u.login),
    };
  }
  const poczatek = kod("SELECT * FROM uzytkownicy WHERE login = '");
  if (wpis === "komentarz") {
    return {
      fragmenty: [poczatek, { t: "admin", rola: "dane" }, { t: "' -- ", rola: "atak" }, { t: `' AND haslo = '${haslo}'`, rola: "komentarz" }],
      znalezieni: ["admin"],
    };
  }
  return {
    fragmenty: [
      poczatek,
      { t: login, rola: "dane" },
      kod("' AND haslo = '"),
      { t: haslo, rola: wpis === "zawsze" ? "atak" : "dane" },
      kod("'"),
    ],
    znalezieni: wpis === "zawsze" ? UZYTKOWNICY.map((u) => u.login) : ["ola"],
  };
}

// --- rozmowy przeglądarki z serwerem -------------------------------------------------------------------------------------

export type KrokRozmowy = {
  opis: string;
  /** kto wysyła i do kogo (numery aktorów) */
  od?: number;
  do?: number;
  wiadomosc?: string;
  /** treść zaszyfrowana, w drodze nie da się jej przeczytać */
  szyfr?: boolean;
  /** kto teraz pracuje u siebie */
  pracuje?: number;
  /** co w tej chwili ma u siebie każdy aktor */
  stan: string[][];
};

const PHP_KOD = ['<?php $imie = "Ola"; ?>', "<h1>Witaj,", "<?php echo $imie; ?></h1>"];
const PHP_HTML = ["<h1>Witaj, Ola</h1>"];
export const ROZMOWA_PHP: KrokRozmowy[] = [
  { opis: "Na serwerze leży plik index.php. Jest w nim kod PHP wymieszany z HTML-em.", stan: [["(pusta karta)"], PHP_KOD] },
  { opis: "Przeglądarka prosi serwer o index.php.", od: 0, do: 1, wiadomosc: "GET /index.php", stan: [["czekam…"], PHP_KOD] },
  { opis: "Apache z PHP wykonuje kod. echo wstawia w tekst wartość zmiennej $imie.", pracuje: 1, stan: [["czekam…"], ["PHP pracuje…", "$imie → Ola"]] },
  { opis: "Zostaje zwykły HTML. Kodu PHP już w nim nie ma.", pracuje: 1, stan: [["czekam…"], ["wynik:", ...PHP_HTML]] },
  { opis: "Do przeglądarki leci tylko gotowy HTML.", od: 1, do: 0, wiadomosc: "HTML", stan: [["odebrano HTML"], ["gotowe"]] },
  { opis: "Przeglądarka rysuje stronę. W „Pokaż źródło” widać tylko HTML, nigdy PHP.", pracuje: 0, stan: [["źródło:", ...PHP_HTML], ["gotowe"]] },
];

const SID = "PHPSESSID=k7f2";
export const ROZMOWA_SESJA: KrokRozmowy[] = [
  { opis: "Ola nie jest jeszcze zalogowana. Przeglądarka nie ma ciasteczka, a serwer nie ma sesji.", stan: [["ciasteczka: brak"], ["sesje: brak"]] },
  { opis: "Ola wysyła formularz logowania.", od: 0, do: 1, wiadomosc: "login i hasło", stan: [["ciasteczka: brak"], ["sprawdzam hasło"]] },
  { opis: 'Hasło się zgadza. session_start() tworzy sesję k7f2, a skrypt zapisuje w niej $_SESSION["login"] = "ola".', pracuje: 1, stan: [["ciasteczka: brak"], ["sesja k7f2:", 'login = "ola"']] },
  { opis: "Do przeglądarki leci tylko identyfikator sesji. Dane zostają na serwerze.", od: 1, do: 0, wiadomosc: SID, stan: [["ciasteczko:", SID], ["sesja k7f2:", 'login = "ola"']] },
  { opis: "Przy każdej następnej stronie przeglądarka sama dołącza ciasteczko.", od: 0, do: 1, wiadomosc: SID, stan: [["ciasteczko:", SID], ["sesja k7f2:", 'login = "ola"']] },
  { opis: "Po identyfikatorze serwer znajduje sesję i już wie, że to Ola.", od: 1, do: 0, wiadomosc: "Witaj, ola", stan: [["ciasteczko:", SID], ["sesja k7f2:", 'login = "ola"']] },
  { opis: "Wylogowanie: session_destroy() kasuje dane na serwerze. Samo ciasteczko już nic nie otwiera.", pracuje: 1, stan: [["ciasteczko:", SID], ["sesje: brak"]] },
];

export const ROZMOWA_HTTPS: KrokRozmowy[] = [
  { opis: "Przeglądarka chce się połączyć z https://www.szkola.pl na porcie 443.", stan: [["klucz sesji: brak"], ["certyfikat", "klucz prywatny"]] },
  { opis: "Najpierw prośba o bezpieczne połączenie.", od: 0, do: 1, wiadomosc: "połączmy się", stan: [["klucz sesji: brak"], ["certyfikat", "klucz prywatny"]] },
  { opis: "Serwer odsyła certyfikat z kluczem publicznym. Klucz prywatny nigdy go nie opuszcza.", od: 1, do: 0, wiadomosc: "certyfikat", stan: [["mam certyfikat"], ["certyfikat", "klucz prywatny"]] },
  { opis: "Przeglądarka sprawdza, czy certyfikat jest ważny, dla tej domeny i podpisany przez zaufany urząd (CA).", pracuje: 0, stan: [["ważny ✓", "domena ✓", "podpis CA ✓"], ["certyfikat", "klucz prywatny"]] },
  { opis: "Strony uzgadniają wspólny klucz sesji. Do tego służy kryptografia asymetryczna.", od: 0, do: 1, wiadomosc: "uzgadniamy klucz", stan: [["klucz sesji ✓"], ["klucz sesji ✓"]] },
  { opis: "Od teraz wszystko szyfruje szybki szyfr symetryczny. Podsłuchujący widzi same krzaczki.", od: 0, do: 1, wiadomosc: "x9#Q!r2…", szyfr: true, stan: [["wysyłam:", "hasło: kot5"], ["czytam:", "hasło: kot5"]] },
  { opis: "Odpowiedź wraca zaszyfrowana tym samym kluczem.", od: 1, do: 0, wiadomosc: "p0&Lz~7…", szyfr: true, stan: [["czytam:", "Witaj, Ola"], ["wysyłam:", "Witaj, Ola"]] },
];

export const ROZMOWA_DNS: KrokRozmowy[] = [
  { opis: "Wpisujesz www.szkola.pl. Komputer nie zna jeszcze adresu IP tego serwera.", stan: [["adres IP: ?"], ["www.szkola.pl", "185.12.34.56"], ["185.12.34.56"]] },
  { opis: "Komputer pyta serwer DNS, jaki adres ma www.szkola.pl.", od: 0, do: 1, wiadomosc: "www.szkola.pl?", stan: [["adres IP: ?"], ["www.szkola.pl", "185.12.34.56"], ["185.12.34.56"]] },
  { opis: "DNS działa jak książka telefoniczna: znajduje nazwę i odsyła adres z rekordu A.", od: 1, do: 0, wiadomosc: "185.12.34.56", stan: [["adres IP:", "185.12.34.56"], ["www.szkola.pl", "185.12.34.56"], ["185.12.34.56"]] },
  { opis: "Przeglądarka łączy się już prosto z tym adresem. DNS nie bierze w tym udziału.", od: 0, do: 2, wiadomosc: "daj stronę", stan: [["adres IP:", "185.12.34.56"], ["(odpoczywa)"], ["185.12.34.56"]] },
  { opis: "Serwer WWW odsyła stronę. Adres zostaje na jakiś czas zapamiętany, więc następnym razem pójdzie szybciej.", od: 2, do: 0, wiadomosc: "strona HTML", stan: [["adres IP:", "185.12.34.56"], ["(odpoczywa)"], ["185.12.34.56"]] },
];

// --- spirala i Scrum --------------------------------------------------------------------------------------------------------

export const CWIARTKI = ["Określenie celów", "Analiza ryzyka", "Realizacja i testy", "Ocena i planowanie"] as const;
/** punkt spirali Archimedesa; t = liczba przebytych ćwiartek, start po lewej, zgodnie z ruchem wskazówek zegara */
export function punktSpirali(t: number, skok: number): [number, number] {
  const r = 10 + t * skok;
  const kat = Math.PI + (t * Math.PI) / 2;
  return [r * Math.cos(kat), r * Math.sin(kat)];
}

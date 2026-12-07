// Zadanie praktyczne „Sklep meblowy” — źródło migracji 051.
//
// Część witryny z arkusza CKE INF.03-10-24.06-SG (czerwiec 2024, „Nasz zespół”)
// przeniesiona na sklep meblowy: dwa banery, trzy karty pracowników, cytaty
// przełączane skryptem, stopka. Bez bazy danych i GIMP-a — moduł Praktyka
// sprawdza tylko HTML/CSS/JS.
//
// Ocena jak w karcie oceny CKE: KAŻDY myślnik arkusza to jeden test albo jedno
// kryterium za 1 pkt (spełnia / nie spełnia). Myślniki z kilkoma właściwościami
// CSS są w arkuszu rozbite na osobne myślniki, żeby punkt zawsze znaczył jedno
// wymaganie. Numer przy myślniku (W1, C5, J3…) jest też na początku nazwy testu,
// więc uczeń, nauczyciel i oceniający kolega widzą od razu, czego test dotyczy.
//
//   node scripts/praktyka/sklep-meblowy.mjs   → supabase/051_praktyka_sklep_meblowy.sql
import { mkdirSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..", "..");

// --------------------------------------------------------------------------
// Obrazy. Pliki zadania mogą być tylko tekstowe (html/css/js/txt), więc grafiki
// są adresami data URI z SVG — uczeń kopiuje je z pliku tekstyNaStrone.txt.
// --------------------------------------------------------------------------
const dataUri = (svg) =>
  "data:image/svg+xml," +
  encodeURIComponent(svg.replace(/\s*\n\s*/g, " ").trim())
    .replace(/%20/g, " ")
    .replace(/%3D/g, "=")
    .replace(/%3A/g, ":")
    .replace(/%2F/g, "/")
    .replace(/%2C/g, ",");

const LOGO = dataUri(`<svg xmlns='http://www.w3.org/2000/svg' width='150' height='100' viewBox='0 0 150 100'>
  <rect x='15' y='38' width='120' height='34' rx='8' fill='#ffffff'/>
  <rect x='5' y='30' width='22' height='46' rx='8' fill='#e0f2f1'/>
  <rect x='123' y='30' width='22' height='46' rx='8' fill='#e0f2f1'/>
  <rect x='27' y='14' width='96' height='30' rx='8' fill='#e0f2f1'/>
  <rect x='18' y='76' width='8' height='14' fill='#ffffff'/>
  <rect x='124' y='76' width='8' height='14' fill='#ffffff'/>
</svg>`);

const osoba = (tlo, ubranie, wlosy) =>
  dataUri(`<svg xmlns='http://www.w3.org/2000/svg' width='300' height='200' viewBox='0 0 300 200'>
  <rect width='300' height='200' fill='${tlo}'/>
  <rect x='40' y='150' width='220' height='12' fill='#8d6e63'/>
  <rect x='55' y='162' width='10' height='38' fill='#6d4c41'/>
  <rect x='235' y='162' width='10' height='38' fill='#6d4c41'/>
  <path d='M100 200 Q100 130 150 130 Q200 130 200 200 Z' fill='${ubranie}'/>
  <circle cx='150' cy='95' r='32' fill='#f1c9a5'/>
  <path d='M118 92 Q118 58 150 58 Q182 58 182 92 Q170 74 150 74 Q130 74 118 92 Z' fill='${wlosy}'/>
</svg>`);

const PRACOWNICY = [
  {
    imie: "Anna Kowalczyk",
    stanowisko: "Doradca klienta",
    opis: "Pomoże dobrać meble do każdego wnętrza i doradzi w wyborze tkanin obiciowych.",
    telefon: "tel. 501 234 567",
    email: "anna.kowalczyk@meble.example",
    obraz: osoba("#b2dfdb", "#00796b", "#5d4037"),
  },
  {
    imie: "Piotr Nowicki",
    stanowisko: "Projektant wnętrz",
    opis: "Przygotuje projekt kuchni lub salonu w 3D i dopasuje meble na wymiar.",
    telefon: "tel. 502 345 678",
    email: "piotr.nowicki@meble.example",
    obraz: osoba("#ffe0b2", "#455a64", "#212121"),
  },
  {
    imie: "Katarzyna Wiśniewska",
    stanowisko: "Kierownik sklepu",
    opis: "Odpowiada za zamówienia, terminowe dostawy i montaż mebli u klienta.",
    telefon: "tel. 503 456 789",
    email: "katarzyna.wisniewska@meble.example",
    obraz: osoba("#e1bee7", "#8e24aa", "#bf360c"),
  },
];

const CYTATY = [
  { tresc: "Dom to nie meble, ale to meble sprawiają, że czujemy się w nim jak w domu.", imie: "Marta" },
  { tresc: "Szafa na wymiar zmieściła się co do centymetra. Polecam każdemu!", imie: "Tomasz" },
  { tresc: "Szybka dostawa, sprawny montaż i bardzo miła obsługa.", imie: "Ewa" },
];

// --------------------------------------------------------------------------
// Plik z tekstami i obrazami — odpowiednik tekstyNaStrone.txt z archiwum CKE.
// --------------------------------------------------------------------------
const TEKSTY = `TEKSTY I OBRAZY NA STRONĘ „SKLEP MEBLOWY”
==========================================
Skopiuj teksty do pliku pracownicy.html. Adresy obrazów (długie napisy
zaczynające się od data:image/svg+xml) wklej w całości do atrybutu src.

LOGO (pierwszy baner)
---------------------
${LOGO}

${PRACOWNICY.map(
  (p, i) => `KARTA ${i + 1}
-------
Obraz:
${p.obraz}

Imię i nazwisko: ${p.imie}
Stanowisko: ${p.stanowisko}
Opis: ${p.opis}
Telefon: ${p.telefon}
E-mail: ${p.email}
`,
).join("\n")}
CYTATY
------
${CYTATY.map((c, i) => `${i + 1}. „${c.tresc}”\n   ${c.imie}`).join("\n\n")}
`;

// --------------------------------------------------------------------------
// Arkusz. Każdy myślnik = 1 punkt; numer przy myślniku = początek nazwy testu.
// --------------------------------------------------------------------------
const SHEET = `# Sklep meblowy — strona „Nasz zespół”

Sklep meblowy chce pokazać na stronie swoich pracowników i opinie klientów.
Zadanie odpowiada części **Witryna internetowa** arkusza INF.03 (czerwiec 2024).

| | |
|---|---|
| **Czas** | 90 minut |
| **Pliki** | \`pracownicy.html\`, \`styl.css\`, \`skrypt.js\` |
| **Materiały** | \`tekstyNaStrone.txt\` — teksty kart, cytaty i adresy obrazów |
| **Ocena** | **każdy myślnik = 1 pkt** (spełnia albo nie spełnia) |

Kod z \`tekstyNaStrone.txt\` kopiuj — nie przepisuj. Podgląd strony otworzysz
przyciskiem **Uruchom**.

## Układ strony (obraz poglądowy)

\`\`\`
+--------------------------------+--------------------------------+
|  [logo]                        |  N a s z   z e s p ó ł         |  ← dwa banery obok siebie
+--------------------------------+--------------------------------+
| +------------+  +------------+  +------------+                  |
| |   obraz    |  |   obraz    |  |   obraz    |                  |
| | Imię (h2)  |  | Imię (h2)  |  | Imię (h2)  |                  |  ← blok główny:
| | Stan. (h3) |  | Stan. (h3) |  | Stan. (h3) |                  |    trzy karty obok siebie
| | opis       |  | opis       |  | opis       |                  |
| | telefon    |  | telefon    |  | telefon    |                  |
| | [Kontakt]  |  | [Kontakt]  |  | [Kontakt]  |                  |
| +------------+  +------------+  +------------+                  |
+-----------------------------------------------------------------+
|          „Treść cytatu…”    (kliknięcie → następny cytat)       |  ← blok cytatów
|                         Imię                                    |
+-----------------------------------------------------------------+
| Stronę wykonał: …                                               |  ← stopka
+-----------------------------------------------------------------+
\`\`\`

---

## 1. Witryna internetowa — \`pracownicy.html\`

**Dokument**

- **W1.** Strona jest zapisana w języku HTML5 (deklaracja \`<!DOCTYPE html>\`).
- **W2.** Język zawartości strony ustawiony na polski.
- **W3.** Jawnie zastosowane kodowanie polskich znaków UTF-8.
- **W4.** Tytuł strony widoczny na karcie przeglądarki: **Nasz zespół**.
- **W5.** Arkusz stylów \`styl.css\` prawidłowo połączony z kodem strony.

**Układ bloków**

- **W6.** Podział strony **wyłącznie znacznikami semantycznymi**, bezpośrednio w \`<body>\`, w tej kolejności:
  \`<header>\` (baner 1), \`<header>\` (baner 2), \`<main>\` (blok główny), \`<section>\` (blok cytatów),
  \`<footer>\` (stopka).
- **W7.** Wygląd układu bloków jest zgodny z obrazem poglądowym (banery obok siebie, karty obok siebie,
  cytaty i stopka pod spodem). *Ocenia nauczyciel.*

**Banery**

- **W8.** Pierwszy baner: obraz logo z tekstem alternatywnym **logo sklepu**.
- **W9.** Drugi baner: nagłówek pierwszego stopnia o treści **Nasz zespół**.

**Blok główny — karty pracowników**

- **W10.** W bloku głównym są **trzy** karty pracowników — każda to znacznik \`<article>\`.
- **W11.** Dane kart (imiona i nazwiska) są skopiowane z \`tekstyNaStrone.txt\`, w kolejności jak w pliku.
- **W12.** Każda karta ma obraz z niepustym tekstem alternatywnym.
- **W13.** Każda karta ma imię i nazwisko w nagłówku **drugiego** stopnia.
- **W14.** Każda karta ma stanowisko w nagłówku **trzeciego** stopnia.
- **W15.** Każda karta ma opis i numer telefonu w **dwóch** paragrafach.
- **W16.** Każda karta ma nagłówek **piątego** stopnia z odnośnikiem pocztowym (\`mailto:\`) do adresu e-mail
  tej osoby.
- **W17.** Treść odnośnika pocztowego to **Kontakt**.

**Blok cytatów**

- **W18.** Trzy cytaty skopiowane z \`tekstyNaStrone.txt\`, każdy w znaczniku \`<blockquote>\`; imię w paragrafie
  wewnątrz cytatu.
- **W19.** Treść cytatu jest zapisana w cudzysłowie („…”).
- **W20.** Kliknięcie cytatu wywołuje funkcję — atrybut \`onclick\` przy każdym \`<blockquote>\`.

**Stopka**

- **W21.** Paragraf o treści **Stronę wykonał:**, a po nim Twoje imię i nazwisko.

---

## 2. Styl CSS — \`styl.css\`

Styl jest zdefiniowany **w całości** w pliku \`styl.css\`.

**Cała strona**

- **C1.** Domyślnie dla wszystkich elementów krój czcionki **Bookman Old Style**, a gdy go brak — **serif**.

**Banery** (oba bloki)

- **C2.** Kolor tła **DarkCyan**.
- **C3.** Biały kolor czcionki.
- **C4.** Szerokość **50%**.
- **C5.** Wysokość **100 px**.
- **C6.** Odstępy między literami **15 px**.

**Stopka**

- **C7.** Kolor tła **DarkCyan**.
- **C8.** Biały kolor czcionki.

**Karta pracownika**

- **C9.** Kolor tła **Azure**.
- **C10.** Szerokość **30%**.
- **C11.** Marginesy zewnętrzne **1%**.
- **C12.** Cień bloku: przesunięcie w obu osiach **4 px**, rozmycie **8 px**, kolor **DimGray**.
- **C13.** **Jedynie** obrazy w karcie pracownika mają szerokość **100%** (logo w banerze nie).

**Tekst w kartach**

- **C14.** Paragraf oraz nagłówki drugiego i trzeciego stopnia: marginesy zewnętrzne **15 px**.

**Odnośnik**

- **C15.** Biały kolor czcionki odnośnika.
- **C16.** Styl odnośnika zdefiniowany **wyłącznie selektorem znacznika** \`a\` (reguła \`a { … }\`, bez klas
  i bez selektorów potomka) — tak wymaga projekt rozbudowy witryny.

**Nagłówek piątego stopnia**

- **C17.** Kolor tła **Teal**.
- **C18.** Szerokość **100%**.
- **C19.** Wyrównanie tekstu do środka.
- **C20.** Marginesy wewnętrzne: górny i dolny **10 px**, pozostałe **0**.
- **C21.** Po najechaniu kursorem kolor tła zmienia się na **LightSeaGreen**.

**Blok cytatów**

- **C22.** Wyrównanie tekstu do środka.
- **C23.** Marginesy wewnętrzne: górny i dolny **30 px**, pozostałe **0**.
- **C24.** Czcionka pochylona.
- **C25.** Drugi cytat jest usunięty (nie jest wyświetlany).
- **C26.** Trzeci cytat jest usunięty (nie jest wyświetlany).

---

## 3. Skrypt — \`skrypt.js\`

Podłącz plik na końcu \`<body>\`: \`<script src="skrypt.js"></script>\`. Skrypt może być jedną funkcją
z parametrem albo trzema osobnymi funkcjami.

- **J1.** Strona wczytuje się bez błędów JavaScript.
- **J2.** Cytaty są ukrywane i uwidaczniane **zmianą właściwości CSS** \`display\`
  (np. \`element.style.display = "none"\`).
- **J3.** Kliknięcie **pierwszego** cytatu: pierwszy cytat jest ukryty.
- **J4.** Kliknięcie **pierwszego** cytatu: drugi cytat jest widoczny (blokowo — \`block\`).
- **J5.** Kliknięcie **drugiego** cytatu: drugi cytat jest ukryty.
- **J6.** Kliknięcie **drugiego** cytatu: trzeci cytat jest widoczny (blokowo).
- **J7.** Kliknięcie **trzeciego** cytatu: trzeci cytat jest ukryty.
- **J8.** Kliknięcie **trzeciego** cytatu: pierwszy cytat jest widoczny (blokowo).
- **J9.** Znaczące nazwy wszystkich zmiennych i funkcji. *Ocenia nauczyciel.*

---

## Punktacja

| Część | Myślniki | Punkty |
|---|---|---|
| Witryna internetowa (W1–W21) | 21 | 21 |
| Styl CSS (C1–C26) | 26 | 26 |
| Skrypt (J1–J9) | 9 | 9 |
| **Razem** | **56** | **56** |

W7 i J9 ocenia nauczyciel, pozostałe sprawdzają testy automatyczne. Za każdy myślnik jest
**1 punkt albo 0** — bez punktów cząstkowych.
`;

// --------------------------------------------------------------------------
// Pliki startowe: jak na egzaminie — puste pliki i materiały.
// --------------------------------------------------------------------------
const FILES = [
  { name: "pracownicy.html", content: "<!-- Tutaj napisz stronę „Nasz zespół” sklepu meblowego -->\n" },
  { name: "styl.css", content: "/* Tutaj napisz style strony */\n" },
  { name: "skrypt.js", content: "// Tutaj napisz skrypt przełączający cytaty\n" },
  { name: "tekstyNaStrone.txt", content: TEKSTY },
];

// --------------------------------------------------------------------------
// Rozwiązanie wzorcowe — przechodzi wszystkie testy automatyczne.
// --------------------------------------------------------------------------
const karty = PRACOWNICY.map(
  (p) => `    <article>
      <img src="${p.obraz}" alt="${p.imie} — ${p.stanowisko.toLowerCase()}">
      <h2>${p.imie}</h2>
      <h3>${p.stanowisko}</h3>
      <p>${p.opis}</p>
      <p>${p.telefon}</p>
      <h5><a href="mailto:${p.email}">Kontakt</a></h5>
    </article>`,
).join("\n");

const cytaty = CYTATY.map(
  (c, i) => `    <blockquote onclick="pokazNastepnyCytat(${i})">
      „${c.tresc}”
      <p>${c.imie}</p>
    </blockquote>`,
).join("\n");

const REF_HTML = `<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Nasz zespół</title>
  <link rel="stylesheet" href="styl.css">
</head>
<body>
  <header>
    <img src="${LOGO}" alt="logo sklepu">
  </header>
  <header>
    <h1>Nasz zespół</h1>
  </header>
  <main>
${karty}
  </main>
  <section>
${cytaty}
  </section>
  <footer>
    <p>Stronę wykonał: Jan Kowalski</p>
  </footer>
  <script src="skrypt.js"></script>
</body>
</html>
`;

const REF_CSS = `* {
  font-family: "Bookman Old Style", serif;
}

header {
  background-color: DarkCyan;
  color: white;
  width: 50%;
  height: 100px;
  letter-spacing: 15px;
  float: left;
}

main {
  clear: both;
  overflow: hidden;
}

footer {
  background-color: DarkCyan;
  color: white;
}

article {
  background-color: Azure;
  width: 30%;
  margin: 1%;
  box-shadow: 4px 4px 8px DimGray;
  float: left;
}

article img {
  width: 100%;
}

p, h2, h3 {
  margin: 15px;
}

a {
  color: white;
}

h5 {
  background-color: Teal;
  width: 100%;
  text-align: center;
  padding: 10px 0;
}

h5:hover {
  background-color: LightSeaGreen;
}

section {
  text-align: center;
  padding: 30px 0;
  font-style: italic;
}

section blockquote:nth-of-type(2),
section blockquote:nth-of-type(3) {
  display: none;
}
`;

const REF_JS = `// Ukrywa kliknięty cytat i pokazuje następny (po trzecim wraca pierwszy).
function pokazNastepnyCytat(numerCytatu) {
  const cytaty = document.querySelectorAll("section blockquote");
  const numerNastepnego = (numerCytatu + 1) % cytaty.length;
  cytaty[numerCytatu].style.display = "none";
  cytaty[numerNastepnego].style.display = "block";
}
`;

const REFERENCE = [
  { name: "pracownicy.html", content: REF_HTML },
  { name: "styl.css", content: REF_CSS },
  { name: "skrypt.js", content: REF_JS },
  { name: "tekstyNaStrone.txt", content: TEKSTY },
];

// --------------------------------------------------------------------------
// Testy automatyczne — po jednym na myślnik, każdy za 1 pkt.
// --------------------------------------------------------------------------
const P = "pracownicy.html";
const css = (id, name, selector, property, expected) => ({ id, name, points: 1, type: "css_computed", page: P, selector, property, expected });
const ileJest = (id, name, selector, min, max = min) => ({ id, name, points: 1, type: "selector_count", page: P, selector, min, max });
const wStylu = (id, name, value) => ({ id, name, points: 1, type: "file_content", file: "styl.css", mode: "regex", value, ignoreCase: true });
// Selektory nie zależą od znaczników bloków, żeby jeden błąd w układzie (np. <div>
// zamiast <section>) kosztował tylko W6/W10, a nie wszystkie myślniki pod spodem.
const cytat = (n) => `blockquote:nth-of-type(${n})`;
const KARTA = "main > :first-child";
const CYTATY_BLOK = ":has(> blockquote)";
const klik = (...numery) => numery.map((n) => ({ action: "click", selector: cytat(n) }));
const poKliknieciu = (id, name, numery, n, stan) => ({
  id,
  name,
  points: 1,
  type: "interaction",
  page: P,
  steps: klik(...numery),
  // Właściwość ustawiona skryptem trafia do atrybutu style ("display: none;").
  expect: { selector: `${cytat(n)}[style*="display"][style*="${stan}"]`, mode: "exists" },
});
const imiona = PRACOWNICY.map((p) => p.imie.replace(/ /g, "\\s+")).join("[\\s\\S]*");

const TESTS = [
  // ---- Witryna ----
  { id: "w1", name: "W1. Deklaracja HTML5 <!DOCTYPE html>", points: 1, type: "file_content", file: P, mode: "regex", value: "^\\s*<!DOCTYPE\\s+html\\s*>", ignoreCase: true },
  { id: "w2", name: "W2. Język strony: polski (lang=\"pl\")", points: 1, type: "html_lang_doctype", page: P, lang: "pl" },
  ileJest("w3", "W3. Kodowanie UTF-8 (meta charset)", 'meta[charset="utf-8" i]', 1, 1),
  { id: "w4", name: "W4. Tytuł strony: Nasz zespół", points: 1, type: "selector_text", page: P, selector: "title", mode: "equals", value: "Nasz zespół" },
  // Silnik podmienia <link rel="stylesheet"> na <style data-inf03-file> tylko wtedy,
  // gdy link jest poprawny i wskazuje istniejący plik — to jest dowód połączenia.
  ileJest("w5", "W5. Arkusz styl.css połączony ze stroną", 'style[data-inf03-file="styl.css"]', 1, 1),
  ileJest("w6", "W6. Bloki semantyczne: header, header, main, section, footer", "body > header:first-of-type + header + main + section + footer", 1, 1),
  { id: "w8", name: "W8. Pierwszy baner: logo z alt „logo sklepu”", points: 1, type: "selector_attribute", page: P, selector: "body > header:first-of-type img", attribute: "alt", mode: "equals", value: "logo sklepu" },
  { id: "w9", name: "W9. Drugi baner: h1 „Nasz zespół”", points: 1, type: "selector_text", page: P, selector: "body > header:nth-of-type(2) > h1", mode: "equals", value: "Nasz zespół" },
  ileJest("w10", "W10. Trzy karty pracowników (article) w bloku głównym", "main > article", 3),
  { id: "w11", name: "W11. Dane kart skopiowane z pliku (imiona w kolejności)", points: 1, type: "file_content", file: P, mode: "regex", value: imiona },
  ileJest("w12", "W12. Obraz z tekstem alternatywnym w każdej karcie", 'main img[alt]:not([alt=""])', 3),
  ileJest("w13", "W13. Imię i nazwisko w h2 w każdej karcie", "main h2", 3),
  ileJest("w14", "W14. Stanowisko w h3 w każdej karcie", "main h3", 3),
  ileJest("w15", "W15. Opis i telefon w dwóch paragrafach w każdej karcie", "main p", 6),
  ileJest("w16", "W16. Odnośnik mailto: w h5 w każdej karcie", 'main h5 > a[href^="mailto:"]', 3),
  { id: "w17", name: "W17. Treść odnośnika pocztowego: Kontakt", points: 1, type: "selector_text", page: P, selector: "main h5 > a", mode: "equals", value: "Kontakt" },
  ileJest("w18", "W18. Trzy cytaty w blockquote, imię w paragrafie", "blockquote > p", 3),
  { id: "w19", name: "W19. Treść cytatu w cudzysłowie", points: 1, type: "selector_text", page: P, selector: cytat(1), mode: "regex", value: "[„\"“][^„\"“”]{10,}[”\"]" },
  ileJest("w20", "W20. Każdy cytat ma onclick", "blockquote[onclick]", 3),
  { id: "w21", name: "W21. Stopka: „Stronę wykonał: ” i imię", points: 1, type: "selector_text", page: P, selector: "footer > p", mode: "regex", value: "^Stronę wykonał: \\S+" },

  // ---- CSS ----
  css("c1", "C1. Czcionka: Bookman Old Style, serif", "main h3", "font-family", '"Bookman Old Style", serif'),
  css("c2", "C2. Banery: tło DarkCyan", "body > header:nth-of-type(2)", "background-color", "DarkCyan"),
  css("c3", "C3. Banery: biała czcionka", "body > header:nth-of-type(2)", "color", "white"),
  wStylu("c4", "C4. Banery: szerokość 50%", "header[^{}]*\\{[^}]*\\bwidth\\s*:\\s*50%"),
  css("c5", "C5. Banery: wysokość 100 px", "body > header:first-of-type", "height", "100px"),
  css("c6", "C6. Banery: odstępy między literami 15 px", "body > header:nth-of-type(2)", "letter-spacing", "15px"),
  css("c7", "C7. Stopka: tło DarkCyan", "footer", "background-color", "DarkCyan"),
  css("c8", "C8. Stopka: biała czcionka", "footer", "color", "white"),
  css("c9", "C9. Karta: tło Azure", KARTA, "background-color", "Azure"),
  wStylu("c10", "C10. Karta: szerokość 30%", "\\{[^}]*\\bwidth\\s*:\\s*30%"),
  wStylu("c11", "C11. Karta: marginesy zewnętrzne 1%", "\\{[^}]*\\bmargin\\s*:\\s*1%\\s*[;}]"),
  css("c12", "C12. Karta: cień 4px 4px 8px DimGray", KARTA, "box-shadow", "4px 4px 8px DimGray"),
  wStylu("c13", "C13. Tylko obrazy w karcie: szerokość 100%", "[\\w\\].#)-]\\s+img\\s*\\{[^}]*\\bwidth\\s*:\\s*100%"),
  css("c14", "C14. p, h2, h3: marginesy zewnętrzne 15 px", "main h3", "margin-left", "15px"),
  css("c15", "C15. Odnośnik: biała czcionka", "main a", "color", "white"),
  wStylu("c16", "C16. Styl odnośnika tylko selektorem znacznika a", "(^|\\})\\s*a\\s*\\{[^}]*\\bcolor\\s*:"),
  css("c17", "C17. h5: tło Teal", "main h5", "background-color", "Teal"),
  wStylu("c18", "C18. h5: szerokość 100%", "h5\\s*\\{[^}]*\\bwidth\\s*:\\s*100%"),
  css("c19", "C19. h5: tekst wyrównany do środka", "main h5", "text-align", "center"),
  css("c20", "C20. h5: marginesy wewnętrzne 10 px góra i dół", "main h5", "padding-bottom", "10px"),
  wStylu("c21", "C21. h5 po najechaniu: tło LightSeaGreen", "h5:hover\\s*\\{[^}]*background(-color)?\\s*:\\s*(lightseagreen|#20b2aa)"),
  css("c22", "C22. Cytaty: tekst wyrównany do środka", CYTATY_BLOK, "text-align", "center"),
  css("c23", "C23. Cytaty: marginesy wewnętrzne 30 px góra i dół", CYTATY_BLOK, "padding-top", "30px"),
  css("c24", "C24. Cytaty: czcionka pochylona", CYTATY_BLOK, "font-style", "italic"),
  css("c25", "C25. Drugi cytat ukryty", cytat(2), "display", "none"),
  css("c26", "C26. Trzeci cytat ukryty", cytat(3), "display", "none"),

  // ---- Skrypt ----
  { id: "j1", name: "J1. Strona bez błędów JavaScript", points: 1, type: "no_js_errors", page: P },
  { id: "j2", name: "J2. Skrypt zmienia właściwość CSS display", points: 1, type: "file_content", file: "skrypt.js", mode: "regex", value: "\\.style\\.display\\s*=" },
  poKliknieciu("j3", "J3. Klik w 1. cytat: pierwszy ukryty", [1], 1, "none"),
  poKliknieciu("j4", "J4. Klik w 1. cytat: drugi widoczny (block)", [1], 2, "block"),
  poKliknieciu("j5", "J5. Klik w 2. cytat: drugi ukryty", [1, 2], 2, "none"),
  poKliknieciu("j6", "J6. Klik w 2. cytat: trzeci widoczny (block)", [1, 2], 3, "block"),
  poKliknieciu("j7", "J7. Klik w 3. cytat: trzeci ukryty", [1, 2, 3], 3, "none"),
  poKliknieciu("j8", "J8. Klik w 3. cytat: pierwszy widoczny (block)", [1, 2, 3], 1, "block"),
];

const CRITERIA = [
  {
    id: "w7",
    name: "W7. Układ bloków zgodny z obrazem poglądowym",
    description: "Banery obok siebie, trzy karty obok siebie, pod nimi cytaty i stopka.",
    points: 1,
  },
  {
    id: "j9",
    name: "J9. Znaczące nazwy zmiennych i funkcji",
    description: "Nazwy mówią, do czego służą (np. pokazNastepnyCytat, cytaty), a nie x, f1, a.",
    points: 1,
  },
];

export const TASK = {
  title: "Sklep meblowy (HTML/CSS/JS)",
  summary:
    "Strona „Nasz zespół” sklepu meblowego wg arkusza INF.03 z czerwca 2024: banery, trzy karty pracowników, cytaty przełączane skryptem. Każdy myślnik = 1 pkt.",
  content_md: SHEET,
  files: FILES,
  reference_files: REFERENCE,
  auto_tests: TESTS,
  manual_criteria: CRITERIA,
  default_minutes: 90,
  allow_new_files: false,
  student_can_run_tests: false,
};

// --------------------------------------------------------------------------
// Kontrole spójności — wywalają generator, zanim powstanie zły plik SQL.
// --------------------------------------------------------------------------
{
  const blad = (m) => {
    throw new Error(`sklep-meblowy: ${m}`);
  };
  const idy = [...TESTS.map((t) => t.id), ...CRITERIA.map((k) => k.id)];
  if (new Set(idy).size !== idy.length) blad("powtórzony identyfikator");
  if (TESTS.length > 60) blad("więcej niż 60 testów");
  for (const t of [...TESTS, ...CRITERIA]) {
    if (t.points !== 1) blad(`${t.id}: każdy myślnik to 1 pkt`);
    if (t.name.length > 200) blad(`${t.id}: nazwa za długa`);
  }
  // Każdy myślnik arkusza ma dokładnie jeden test albo kryterium — i odwrotnie.
  const mysliniki = [...SHEET.matchAll(/^- \*\*([WCJ]\d+)\.\*\*/gm)].map((m) => m[1].toLowerCase());
  const oceniane = idy.slice().sort();
  if (mysliniki.slice().sort().join() !== oceniane.join()) {
    blad(`myślniki arkusza (${mysliniki.length}) nie odpowiadają testom i kryteriom (${idy.length})`);
  }
  if (!SHEET.includes(`| **Razem** | **${idy.length}** | **${idy.length}** |`)) blad("tabela punktacji nie zgadza się z liczbą myślników");
  if (SHEET.length > 20000) blad("arkusz dłuższy niż 20000 znaków");
  for (const f of [...FILES, ...REFERENCE]) if (Buffer.byteLength(f.content) > 200000) blad(`${f.name} > 200 KB`);
}

// --------------------------------------------------------------------------
// Migracja.
// --------------------------------------------------------------------------
const sqlStr = (v) => "'" + String(v).replace(/'/g, "''") + "'";
const sqlJson = (v) => sqlStr(JSON.stringify(v, null, 2)) + "::jsonb";

const sql = `-- =============================================================================
-- 051_praktyka_sklep_meblowy.sql — zadanie praktyczne „${TASK.title}"
--
-- Uruchom po 047_praktyka_zero_jedynkowo.sql.
--
-- PLIK JEST GENEROWANY — nie edytuj go ręcznie.
-- Źródło: scripts/praktyka/sklep-meblowy.mjs → node scripts/praktyka/sklep-meblowy.mjs
--
-- Część „Witryna internetowa" arkusza INF.03-10-24.06-SG na motywie sklepu
-- meblowego. Każdy myślnik arkusza = 1 pkt: ${TASK.auto_tests.length} testów automatycznych
-- + ${TASK.manual_criteria.length} kryteria ręczne = ${TASK.auto_tests.length + TASK.manual_criteria.length} pkt.
-- =============================================================================

do $$
begin
  if to_regclass('public.practical_tasks') is null then
    raise exception 'Brakuje migracji 006_practical.sql — uruchom migracje po kolei przed 051.';
  end if;
  if to_regprocedure('public.practical_tasks_points_one()') is null then
    raise exception 'Brakuje migracji 047_praktyka_zero_jedynkowo.sql — uruchom ją przed 051.';
  end if;
end $$;

-- Ponowne uruchomienie aktualizuje zadanie zamiast dodawać drugie o tym samym
-- tytule. Sesje wskazują zadanie przez id, więc poprawka treści nie zrywa powiązań.
insert into practical_tasks (
  title, summary, content_md, files, reference_files, auto_tests, manual_criteria,
  default_minutes, allow_new_files, student_can_run_tests, is_ready
)
select
  ${sqlStr(TASK.title)},
  ${sqlStr(TASK.summary)},
  ${sqlStr(TASK.content_md)},
  ${sqlJson(TASK.files)},
  ${sqlJson(TASK.reference_files)},
  ${sqlJson(TASK.auto_tests)},
  ${sqlJson(TASK.manual_criteria)},
  ${TASK.default_minutes},
  ${TASK.allow_new_files},
  ${TASK.student_can_run_tests},
  true
where not exists (select 1 from practical_tasks where title = ${sqlStr(TASK.title)});

update practical_tasks set
  summary = ${sqlStr(TASK.summary)},
  content_md = ${sqlStr(TASK.content_md)},
  files = ${sqlJson(TASK.files)},
  reference_files = ${sqlJson(TASK.reference_files)},
  auto_tests = ${sqlJson(TASK.auto_tests)},
  manual_criteria = ${sqlJson(TASK.manual_criteria)},
  default_minutes = ${TASK.default_minutes},
  allow_new_files = ${TASK.allow_new_files},
  student_can_run_tests = ${TASK.student_can_run_tests},
  is_ready = true,
  updated_at = now()
where title = ${sqlStr(TASK.title)};
`;

const czyGlowny = process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1];
if (czyGlowny) {
  const out = join(root, "supabase", "051_praktyka_sklep_meblowy.sql");
  mkdirSync(dirname(out), { recursive: true });
  writeFileSync(out, sql);
  console.log(
    `supabase/051_praktyka_sklep_meblowy.sql — ${TESTS.length} testow + ${CRITERIA.length} kryteria = ${TESTS.length + CRITERIA.length} pkt`,
  );
}

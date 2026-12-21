// Zadanie praktyczne „Atlas drzew” — źródło migracji 060.
//
// Część HTML/CSS/JavaScript arkusza CKE INF.03-11-26.06-SG (czerwiec 2026). Bez bazy
// danych i bez obróbki grafiki: zdjęcia z arkusza są gotowe (dab.jpg ma już 300 px).
// Ocena: KAŻDY myślnik = jeden test automatyczny = 1 pkt. Myślniki arkusza z kilkoma
// właściwościami CSS są rozbite, żeby punkt zawsze znaczył jedno wymaganie.
//
// Skrypt jest w znaczniku <script> na stronie, jak na liście plików w arkuszu
// (nie ma tam pliku .js); zadanie mieści się dzięki temu w limicie 15 plików.
//
//   node scripts/praktyka/atlas-drzew.mjs   → supabase/060_praktyka_atlas_drzew.sql
import { readFileSync } from "node:fs";
import { dokladnie, klasa, klik, obraz, testyStrony, wpisz, zapiszMigracje, znacznik } from "./arkusz-sql.mjs";

const DO_STRONY = readFileSync(new URL("./atlas-drzew/do_strony.txt", import.meta.url), "utf8");
const [NAZWY, OPISY] = [...DO_STRONY.matchAll(/^\[[\s\S]*?\]$/gm)].map((m) => JSON.parse(m[0]));
const POWITANIE = DO_STRONY.split("\n").find((l) => l.startsWith("Witamy"));
const BRAK = "Drzewa, o którym chcesz znaleźć informacje, nie ma w naszym Atlasie drzew.";
const DRZEWA = ["buk", "lipa", "wierzba", "brzoza", "dab", "kasztanowiec", "jarzebina", "klon", "magnolia"];

const SHEET = `[arkusz-egzaminacyjny]
INF.03-11-26.06-SG | czerwiec 2026 | HTML · CSS · JavaScript | 90 minut

# Zanim zaczniesz
Przygotuj stronę atlasu drzew. Pracujesz na częściach **witryna**, **styl CSS** i **skrypty** z arkusza egzaminacyjnego.
> Każdy wiersz z numerem to jedno wymaganie: **1 punkt**, gdy je spełniasz, albo **0**, gdy nie. Efekt końcowy zobaczysz pod przyciskiem **Pokaż stronę**.
## Pliki
- \`lisciaste.html\` to strona, którą tworzysz; skrypty też wpisz tutaj, w znaczniku \`<script>\`
- \`styl.css\` to miejsce na styl
- \`do_strony.txt\` zawiera tekst powitania i dwie tablice do skopiowania
- \`naglowek.png\` to tło nagłówka, a zdjęcia drzew są gotowe; w kodzie wpisz samą nazwę pliku
> Plików \`iglaste.png\` i \`owocowe.png\` nie dostajesz. Wystarczy odsyłacz z poprawną nazwą.

# Witryna internetowa
## Strona lisciaste.html
- **W1.** Zapisana w języku HTML5: \`<!DOCTYPE html>\`
- **W2.** Zadeklarowany polski język zawartości witryny
- **W3.** Jawnie zastosowany właściwy standard kodowania polskich znaków
- **W4.** Tytuł strony: „Atlas drzew”
- **W5.** Arkusz stylów w pliku \`styl.css\` prawidłowo połączony z kodem strony
## Układ bloków
\`\`\`uklad
blok nagłówkowy
blok boczny | blok nawigacyjny / blok główny
blok stopki
\`\`\`
- **W6.** Podział strony semantycznymi znacznikami HTML5 na bloki: nagłówkowy, boczny, nawigacyjny, główny i stopkę
- **W7.** Po uruchomieniu w przeglądarce układ bloków jest zgodny ze szkicem
## Blok nagłówkowy
- **W8.** Nagłówek pierwszego stopnia o treści: „Atlas drzew”
## Blok boczny
- **W9.** Nagłówek trzeciego stopnia o treści: „Wybierz drzewo, aby przeczytać o nim informacje”
- **W10.** Blok obrazów, a w nim kolejno: \`buk.jpg\`, \`lipa.jpg\`, \`wierzba.jpg\`, \`brzoza.jpg\`, \`dab.jpg\`, \`kasztanowiec.jpg\`, \`jarzebina.jpg\`, \`klon.jpg\`, \`magnolia.jpg\`
- **W11.** Każdy obraz ma tekst alternatywny: nazwę drzewa z nazwy pliku, np. „buk”
- **W12.** Pole edycyjne z podpowiedzią „Wyszukaj drzewo…”
- **W13.** Przycisk „Szukaj”
## Blok nawigacyjny
- **W14.** Lista punktowana (nieuporządkowana) z trzema elementami
- **W15.** Pierwszy element: odsyłacz do \`lisciaste.html\` o treści „drzewa liściaste”
- **W16.** Drugi element: odsyłacz do \`iglaste.png\` o treści „drzewa iglaste”
- **W17.** Trzeci element: odsyłacz do \`owocowe.png\` o treści „drzewa owocowe”
## Blok główny
- **W18.** Paragraf z przypisaną klasą \`opis\`
- **W19.** Zawartość paragrafu: tekst „Witamy w naszym…” z pliku \`do_strony.txt\`
- **W20.** Fragment „Atlasie drzew” w znaczniku semantycznym oznaczającym tekst ważny (domyślnie pogrubiony)
## Stopka
- **W21.** Paragraf o treści „Autor: ”, dalej wstawiony numer zdającego

# Styl CSS witryny internetowej
Cały styl zapisz w pliku \`styl.css\`.
> Styl nagłówka pierwszego stopnia zdefiniuj wyłącznie selektorem znacznika. Wynika to z projektu rozbudowy witryny.
## Blok nagłówkowy
- **C1.** Tło w postaci obrazu \`naglowek.png\`
- **C2.** Wysokość 170 px
## Blok boczny
- **C3.** Szerokość 25%
- **C4.** Wysokość 720 px
- **C5.** Wyrównanie tekstu do środka
## Blok nawigacyjny
- **C6.** Szerokość 55%
- **C7.** Wysokość 90 px
## Blok główny
- **C8.** Szerokość 55%
- **C9.** Wysokość 530 px
- **C10.** Marginesy wewnętrzne 22 px
- **C11.** Jedynie margines zewnętrzny lewy 3%
- **C12.** Cień bloku bez przesunięcia, o rozmyciu 25 px i kolorze \`Grey\`
- **C13.** Paski przewijania widoczne tylko wtedy, gdy zawartość nie mieści się w bloku
## Blok obrazów w bloku bocznym
- **C14.** Wysokość 530 px
- **C15.** Paski przewijania widoczne tylko wtedy, gdy zawartość nie mieści się w bloku
## Blok stopki
- **C16.** Kolor tła \`Crimson\`
## Klasa opis
- **C17.** Rozmiar czcionki 150%
- **C18.** Wysokość wiersza (interlinia) 150%
- **C19.** Tekst wyrównany z lewej i prawej strony (wyjustowany)
## Elementy listy
- **C20.** Sposób wyświetlania liniowo-blokowy
- **C21.** Szerokość 30%
## Odsyłacze
- **C22.** Sposób wyświetlania blokowy
- **C23.** Kolor czcionki \`#382828\`
- **C24.** Rozmiar czcionki 180%
- **C25.** Brak podkreślenia
- **C26.** Tekst przekształcony na wielkie litery
## Obrazy w bloku bocznym
- **C27.** Obramowanie tylko prawe i dolne, o szerokości 4 px
- **C28.** Obramowanie linią ciągłą
- **C29.** Kolor obramowania \`Crimson\`
- **C30.** Zaokrąglenie rogów 25 px
- **C31.** Gdy kursor znajdzie się na obrazie, kolor obramowania zmienia się na \`Teal\`
## Nagłówek pierwszego stopnia
- **C32.** Krój czcionki \`Chiller\`, w przypadku braku \`fantasy\`
- **C33.** Kolor czcionki \`Crimson\`
- **C34.** Rozmiar czcionki 152 px
- **C35.** Odstępy między literami 30 px
- **C36.** Brak marginesu zewnętrznego

# Skrypty działające po stronie klienta
W pliku \`do_strony.txt\` są dwie tablice: nazwy drzew i ich opisy. Nazwa i opis tego samego drzewa mają ten sam indeks, np. buk ma w obu tablicach indeks 0.
## Wymagania ogólne
- **J1.** Zapisane w języku JavaScript, strona działa bez błędów
- **J2.** Znaczące nazwy zmiennych i funkcji w języku polskim lub angielskim
## Skrypt 1: kliknięcie obrazu w bloku bocznym
- **J3.** Usuwa zawartość bloku głównego
- **J4.** Dodaje do bloku głównego nagłówek drugiego stopnia z nazwą klikniętego drzewa
- **J5.** Dodaje do bloku głównego paragraf z opisem klikniętego drzewa
- **J6.** Dodany paragraf ma klasę \`opis\`
- **J7.** Działa dla pozostałych obrazów, np. \`dab.jpg\` pokazuje nagłówek „dąb”
- **J8.** Kolejne kliknięcie zastępuje poprzednie drzewo nowym
## Skrypt 2: kliknięcie przycisku „Szukaj”
- **J9.** Pobiera nazwę z pola edycyjnego; gdy jest w tablicy, wypisuje w bloku głównym nagłówek z nazwą drzewa
- **J10.** Pod nagłówkiem wypisuje opis tego drzewa, tak samo jak skrypt 1
- **J11.** Gdy nazwy nie ma w tablicy, wypisuje w bloku głównym: „${BRAK}”
- **J12.** Ten komunikat zastępuje wcześniejszą zawartość bloku głównego

# Ściąga z arkusza
## Wyszukiwanie elementów (JavaScript)
\`\`\`tekst
document.getElementById(id)
document.getElementsByTagName(znacznik)
document.querySelector(selektorCSS)
document.querySelectorAll(selektorCSS)
\`\`\`
## Tworzenie elementów i wstawianie ich do bloków
\`\`\`tekst
document.createElement("h2")        tworzy element i zwraca go
element.classList.add("klasa1")     dodaje klasę CSS
element.innerText = "tekst"         ustawia tekst elementu
element.innerHTML = "wartość"       ustawia zawartość elementu
element1.appendChild(element2)      wstawia element2 do elementu1
\`\`\`
## Wybrane zdarzenia
- \`onclick\` to kliknięcie elementu
- \`onload\` to załadowanie strony
- \`onkeyup\` to puszczenie klawisza
## Właściwość CSS box-shadow
\`\`\`tekst
box-shadow: przesunięcie-w-poziomie przesunięcie-w-pionie rozmycie kolor;
\`\`\`
## Właściwość CSS display
- \`inline\` wyświetla element w linii, np. \`<span>\`
- \`block\` wyświetla element w bloku, np. \`<p>\`
- \`inline-block\` wyświetla element jako kontener liniowo-blokowy
- \`none\` usuwa element
`;

const TXT = { name: "do_strony.txt", content: DO_STRONY };
const FILES = [
  { name: "lisciaste.html", content: "<!-- Tutaj napisz stronę lisciaste.html. Skrypty wpisz w znaczniku script. -->\n" },
  { name: "styl.css", content: "/* Tutaj napisz styl witryny */\n" },
  TXT,
  ...[...DRZEWA.map((d) => `${d}.jpg`), "naglowek.png", "widok-strony.webp", "widok-po-kliknieciu-obrazu.webp"].map((n) => obraz("atlas-drzew", n)),
];

const REF_HTML = `<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Atlas drzew</title>
  <link rel="stylesheet" href="styl.css">
</head>
<body>
  <header>
    <h1>Atlas drzew</h1>
  </header>
  <aside>
    <h3>Wybierz drzewo, aby przeczytać o nim informacje</h3>
    <div class="obrazy">
${DRZEWA.map((d, i) => `      <img src="${d}.jpg" alt="${d}" onclick="pokazDrzewo(${i})">`).join("\n")}
    </div>
    <input type="text" id="szukane" placeholder="Wyszukaj drzewo…">
    <button onclick="szukajDrzewa()">Szukaj</button>
  </aside>
  <nav>
    <ul>
      <li><a href="lisciaste.html">drzewa liściaste</a></li>
      <li><a href="iglaste.png">drzewa iglaste</a></li>
      <li><a href="owocowe.png">drzewa owocowe</a></li>
    </ul>
  </nav>
  <main>
    <p class="opis">${POWITANIE.replace('"Atlasie drzew"', '<strong>"Atlasie drzew"</strong>')}</p>
  </main>
  <footer>
    <p>Autor: 00000000000</p>
  </footer>
  <script>
    const nazwyDrzew = ${JSON.stringify(NAZWY)};
    const opisyDrzew = [
${OPISY.map((o) => "      " + JSON.stringify(o)).join(",\n")}
    ];
    const blokGlowny = document.querySelector("main");

    // skrypt 1: nagłówek i opis drzewa o podanym indeksie
    function pokazDrzewo(indeks) {
      blokGlowny.innerHTML = "";
      const naglowek = document.createElement("h2");
      naglowek.innerText = nazwyDrzew[indeks];
      const paragraf = document.createElement("p");
      paragraf.innerText = opisyDrzew[indeks];
      paragraf.classList.add("opis");
      blokGlowny.appendChild(naglowek);
      blokGlowny.appendChild(paragraf);
    }

    // skrypt 2: szukanie drzewa po nazwie
    function szukajDrzewa() {
      const szukane = document.getElementById("szukane").value;
      const indeks = nazwyDrzew.indexOf(szukane);
      if (indeks >= 0) {
        pokazDrzewo(indeks);
      } else {
        blokGlowny.innerHTML = "${BRAK}";
      }
    }
  </script>
</body>
</html>
`;

const REF_CSS = `header {
  background-image: url("naglowek.png");
  height: 170px;
}

aside {
  float: left;
  width: 25%;
  height: 720px;
  text-align: center;
}

nav, main {
  float: left;
  width: 55%;
}

nav {
  height: 90px;
}

main {
  padding: 22px;
  margin-left: 3%;
  box-shadow: 0 0 25px Grey;
}

main, .obrazy {
  height: 530px;
  overflow: auto;
}

footer {
  clear: both;
  background-color: Crimson;
}

.opis {
  font-size: 150%;
  line-height: 150%;
  text-align: justify;
}

li {
  display: inline-block;
  width: 30%;
}

a {
  display: block;
  color: #382828;
  font-size: 180%;
  text-decoration: none;
  text-transform: uppercase;
}

aside img {
  border-right: 4px solid Crimson;
  border-bottom: 4px solid Crimson;
  border-radius: 25px;
}

aside img:hover {
  border-color: Teal;
}

h1 {
  font-family: Chiller, fantasy;
  color: Crimson;
  font-size: 152px;
  letter-spacing: 30px;
  margin: 0;
}
`;

// --------------------------------------------------------------------------
// Testy: po jednym na myślnik.
// --------------------------------------------------------------------------
const { css, ileJest, tekst, wStronie, wStylu, interakcja, naglowekDokumentu, ukladBlokow, znaczaceNazwy } = testyStrony("lisciaste.html");
const drzewo = (d) => `img[src*="name=${d}.jpg"]`;
const PRZYCISK = 'button, input[type="button"], input[type="submit"]';
const POLE = 'input:not([type]), input[type="text"], input[type="search"]';
const szukaj = (nazwa) => [wpisz(POLE, nazwa), klik(PRZYCISK)];
const opisDrzewa = (nazwa) => `(^|\\s)${dokladnie(OPISY[NAZWY.indexOf(nazwa)].slice(0, 90))}`;
const odsylacz = (id, plik, tresc) => wStronie(id, `${id.toUpperCase()}. Odsyłacz do ${plik}: ${tresc}`,
  `<li[^>]*>\\s*<a[^>]*\\shref\\s*=\\s*["']?(\\./)?${dokladnie(plik)}["'\\s>][^<]*(?<=>\\s*)${dokladnie(tresc)}\\s*</a>`);
const BLOK_OBRAZOW = "aside :not(img):has(img)";

const TESTS = [
  // ---- Witryna ----
  ...naglowekDokumentu("Atlas drzew"),
  ileJest("w6", "W6. Bloki semantyczne: header, aside, nav, main, footer", "html:has(header):has(aside):has(nav):has(main):has(footer)", 1),
  ukladBlokow("w7", "W7. Blok boczny obok nawigacyjnego i głównego (float, flex, grid lub inline-block)"),
  tekst("w8", "W8. Nagłówek h1: Atlas drzew", "h1", "Atlas drzew"),
  tekst("w9", "W9. Nagłówek h3: Wybierz drzewo, aby przeczytać o nim informacje", "h3", "^Wybierz drzewo, aby przeczytać o nim informacje[.:]?$", "regex"),
  wStronie("w10", "W10. Dziewięć obrazów w kolejności z arkusza", DRZEWA.map((d) => `<img[^>]*src\\s*=\\s*["']?(\\./)?${d}\\.jpg`).join("[\\s\\S]*")),
  ileJest("w11", "W11. Każdy obraz ma alt z nazwą drzewa", DRZEWA.map((d, i) => `${drzewo(d)}:is([alt="${d}" i], [alt="${NAZWY[i]}" i])`).join(", "), 9),
  ileJest("w12", "W12. Pole edycyjne z podpowiedzią Wyszukaj drzewo…", 'input[placeholder^="Wyszukaj drzewo" i]', 1),
  wStronie("w13", "W13. Przycisk Szukaj", "<button[^>]*>\\s*Szukaj\\s*</button>|<input(?=[^>]*type\\s*=\\s*[\"']?(button|submit))[^>]*value\\s*=\\s*[\"']?Szukaj"),
  ileJest("w14", "W14. Lista punktowana z trzema elementami", "nav ul > li:nth-child(3):last-child", 1),
  odsylacz("w15", "lisciaste.html", "drzewa liściaste"),
  odsylacz("w16", "iglaste.png", "drzewa iglaste"),
  odsylacz("w17", "owocowe.png", "drzewa owocowe"),
  ileJest("w18", "W18. Paragraf z klasą opis w bloku głównym", "main p.opis", 1),
  tekst("w19", "W19. Tekst „Witamy w naszym…” z pliku do_strony.txt", "main p", dokladnie(POWITANIE).replace(/"/g, "[\"„”]?\\s?"), "regex"),
  tekst("w20", "W20. Tekst ważny (strong): Atlasie drzew", "strong", "^[\"„”]?Atlasie drzew[\"„”]?,?$", "regex"),
  tekst("w21", "W21. Paragraf „Autor: ” z numerem zdającego", "footer p", "^Autor: ?\\d+", "regex"),

  // ---- CSS ----
  wStylu("c1", "C1. Blok nagłówkowy: obraz naglowek.png w tle", znacznik("header"), "background(-image)?\\s*:[^;}]*url\\(\\s*[\"']?(\\./)?naglowek\\.png"),
  css("c2", "C2. Blok nagłówkowy: wysokość 170 px", "header", "height", "170px"),
  wStylu("c3", "C3. Blok boczny: szerokość 25%", znacznik("aside"), "width\\s*:\\s*25%"),
  css("c4", "C4. Blok boczny: wysokość 720 px", "aside", "height", "720px"),
  css("c5", "C5. Blok boczny: tekst do środka", "aside", "text-align", "center"),
  wStylu("c6", "C6. Blok nawigacyjny: szerokość 55%", znacznik("nav"), "width\\s*:\\s*55%"),
  css("c7", "C7. Blok nawigacyjny: wysokość 90 px", "nav", "height", "90px"),
  wStylu("c8", "C8. Blok główny: szerokość 55%", znacznik("main"), "width\\s*:\\s*55%"),
  css("c9", "C9. Blok główny: wysokość 530 px", "main", "height", "530px"),
  css("c10", "C10. Blok główny: marginesy wewnętrzne 22 px", "main", "padding", "22px"),
  wStylu("c11", "C11. Blok główny: jedynie margines zewnętrzny lewy 3%", znacznik("main"), "margin-left\\s*:\\s*3%|margin\\s*:\\s*0(px|%)?\\s+0(px|%)?\\s+0(px|%)?\\s+3%"),
  css("c12", "C12. Blok główny: cień 25 px w kolorze Grey", "main", "box-shadow", "0 0 25px Grey"),
  css("c13", "C13. Blok główny: paski przewijania w razie potrzeby (auto)", "main", "overflow-y", "auto"),
  css("c14", "C14. Blok obrazów: wysokość 530 px", BLOK_OBRAZOW, "height", "530px"),
  css("c15", "C15. Blok obrazów: paski przewijania w razie potrzeby (auto)", BLOK_OBRAZOW, "overflow-y", "auto"),
  css("c16", "C16. Stopka: tło Crimson", "footer", "background-color", "Crimson"),
  wStylu("c17", "C17. Klasa opis: rozmiar czcionki 150%", klasa("opis"), "font-size\\s*:\\s*150%"),
  wStylu("c18", "C18. Klasa opis: wysokość wiersza 150%", klasa("opis"), "line-height\\s*:\\s*(150%|1\\.5(em)?\\s*[;}])"),
  css("c19", "C19. Klasa opis: tekst wyjustowany", ".opis", "text-align", "justify"),
  css("c20", "C20. Elementy listy: wyświetlanie liniowo-blokowe", "li", "display", "inline-block"),
  wStylu("c21", "C21. Elementy listy: szerokość 30%", znacznik("li"), "width\\s*:\\s*30%"),
  css("c22", "C22. Odsyłacze: wyświetlanie blokowe", "a", "display", "block"),
  css("c23", "C23. Odsyłacze: kolor #382828", "a", "color", "#382828"),
  wStylu("c24", "C24. Odsyłacze: rozmiar czcionki 180%", znacznik("a"), "font-size\\s*:\\s*180%"),
  css("c25", "C25. Odsyłacze: brak podkreślenia", "a", "text-decoration-line", "none"),
  css("c26", "C26. Odsyłacze: wielkie litery", "a", "text-transform", "uppercase"),
  css("c27", "C27. Obrazy: obramowanie tylko prawe i dolne, 4 px", "aside img", "border-width", "0px 4px 4px 0px"),
  css("c28", "C28. Obrazy: obramowanie linią ciągłą", "aside img", "border-right-style", "solid"),
  css("c29", "C29. Obrazy: obramowanie w kolorze Crimson", "aside img", "border-right-color", "Crimson"),
  css("c30", "C30. Obrazy: zaokrąglenie rogów 25 px", "aside img", "border-top-left-radius", "25px"),
  wStylu("c31", "C31. Obraz pod kursorem: obramowanie Teal", ":hover", "border[\\w-]*\\s*:[^;}]*(teal|#008080)"),
  wStylu("c32", "C32. Nagłówek h1: krój Chiller, fantasy", znacznik("h1"), "font-family\\s*:\\s*[\"']?Chiller[\"']?\\s*,\\s*([^;}]*,\\s*)?fantasy"),
  css("c33", "C33. Nagłówek h1: kolor Crimson", "h1", "color", "Crimson"),
  css("c34", "C34. Nagłówek h1: rozmiar czcionki 152 px", "h1", "font-size", "152px"),
  css("c35", "C35. Nagłówek h1: odstępy między literami 30 px", "h1", "letter-spacing", "30px"),
  css("c36", "C36. Nagłówek h1: brak marginesu zewnętrznego", "h1", "margin", "0px"),

  // ---- Skrypty ----
  { id: "j1", name: "J1. Skrypt JavaScript, strona bez błędów", points: 1, type: "no_js_errors", page: "lisciaste.html" },
  znaczaceNazwy("j2", "J2. Znaczące nazwy zmiennych i funkcji"),
  interakcja("j3", "J3. Klik w obraz usuwa powitanie z bloku głównego", [klik(drzewo("buk"))], "main", "^(?!.*Witamy w naszym)"),
  interakcja("j4", "J4. Klik w obraz buk dodaje nagłówek h2: buk", [klik(drzewo("buk"))], "main h2", "^buk$"),
  interakcja("j5", "J5. Klik w obraz buk dodaje paragraf z opisem buka", [klik(drzewo("buk"))], "main h2 ~ p, main h2 ~ * p", opisDrzewa("buk")),
  interakcja("j6", "J6. Dodany paragraf ma klasę opis", [klik(drzewo("buk"))], "main h2 ~ p.opis, main h2 ~ * p.opis"),
  interakcja("j7", "J7. Klik w obraz dab.jpg pokazuje dąb i jego opis", [klik(drzewo("dab"))], "main", `^dąb ?${opisDrzewa("dąb").replace("(^|\\s)", "")}`),
  interakcja("j8", "J8. Kolejne kliknięcie zastępuje poprzednie drzewo", [klik(drzewo("buk")), klik(drzewo("klon"))], "main", `^klon ?${opisDrzewa("klon").replace("(^|\\s)", "")}`),
  interakcja("j9", "J9. Szukanie „lipa” wypisuje nagłówek z nazwą drzewa", szukaj("lipa"), "main h2", "^lipa$"),
  interakcja("j10", "J10. Szukanie „lipa” wypisuje opis drzewa z klasą opis", szukaj("lipa"), "main p.opis", opisDrzewa("lipa")),
  interakcja("j11", "J11. Szukanie „akacja” wypisuje komunikat o braku drzewa", szukaj("akacja"), "main", dokladnie(BRAK.slice(0, -1))),
  interakcja("j12", "J12. Komunikat zastępuje wcześniejszą zawartość", [klik(drzewo("buk")), ...szukaj("akacja")], "main", `^${dokladnie(BRAK.slice(0, -1))}\\.?$`),
];

export const TASK = {
  title: "Atlas drzew (HTML/CSS/JS)",
  summary: "Strona atlasu z galerią drzew, opisami po kliknięciu i wyszukiwarką, według arkusza INF.03 z czerwca 2026.",
  content_md: SHEET,
  files: FILES,
  reference_files: [{ name: "lisciaste.html", content: REF_HTML }, { name: "styl.css", content: REF_CSS }, TXT],
  auto_tests: TESTS,
  manual_criteria: [],
  default_minutes: 90,
  allow_new_files: false,
  student_can_run_tests: false,
};

zapiszMigracje(import.meta, { plik: "060_praktyka_atlas_drzew.sql", zrodlo: "atlas-drzew", arkusz: "INF.03-11-26.06-SG", TASK });

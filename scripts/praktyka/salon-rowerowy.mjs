// Zadanie praktyczne „Salon rowerowy” — źródło migracji 061.
//
// Część HTML/CSS/JavaScript arkusza CKE INF.03-12-26.06-SG (czerwiec 2026). Bez bazy
// danych i bez obróbki grafiki: 1.jpg jest już obrócony i ma 400 px szerokości.
// Ocena: KAŻDY myślnik = jeden test automatyczny = 1 pkt. Myślniki arkusza z kilkoma
// właściwościami CSS są rozbite, żeby punkt zawsze znaczył jedno wymaganie. Jest ich
// równo 80, czyli tyle, ile testów mieści jedno zadanie.
//
// Uwaga do arkusza: ilustracja 4 pokazuje wynik 20 cali dla szosy i 189 cm, a wzór
// z treści daje 22. Testy i zrzut trzymają się wzoru.
//
//   node scripts/praktyka/salon-rowerowy.mjs   → supabase/061_praktyka_salon_rowerowy.sql
import { dokladnie, klasa, klik, obraz, testyStrony, wpisz, zapiszMigracje, znacznik } from "./arkusz-sql.mjs";

const TYPY = ["górski z kołami 29", "szosa", "trekking"];
const ZDJECIA = [1, 2, 3, 4, 5].map((n) => `${n}.jpg`);

const SHEET = `[arkusz-egzaminacyjny]
INF.03-12-26.06-SG | czerwiec 2026 | HTML · CSS · JavaScript | 90 minut

# Zanim zaczniesz
Przygotuj stronę salonu rowerowego. Pracujesz na częściach **witryna**, **styl CSS** i **skrypty** z arkusza egzaminacyjnego.
> Każdy wiersz z numerem to jedno wymaganie: **1 punkt**, gdy je spełniasz, albo **0**, gdy nie. Efekt końcowy zobaczysz pod przyciskiem **Pokaż stronę**.
## Pliki
- \`index.html\` to strona, którą tworzysz; skrypty też wpisz tutaj, w znaczniku \`<script>\`
- \`styl.css\` to miejsce na styl
- \`1.jpg\` do \`5.jpg\` to gotowe zdjęcia rowerów; w kodzie wpisz samą nazwę pliku

# Witryna internetowa
## Strona index.html
- **W1.** Zapisana w języku HTML5: \`<!DOCTYPE html>\`
- **W2.** Zadeklarowany polski język zawartości witryny
- **W3.** Jawnie zastosowany właściwy standard kodowania polskich znaków
- **W4.** Tytuł strony: „Salon rowerowy”
- **W5.** Arkusz stylów w pliku \`styl.css\` prawidłowo połączony z kodem strony
## Układ bloków
\`\`\`uklad
blok nagłówkowy
blok główny | blok boczny
pierwszy blok stopki | drugi blok stopki
\`\`\`
- **W6.** Podział strony semantycznymi znacznikami HTML5 na bloki: nagłówkowy, główny, boczny i dwa bloki stopki
- **W7.** Po uruchomieniu w przeglądarce układ bloków jest zgodny ze szkicem
## Blok nagłówkowy
- **W8.** Pięć obrazów, kolejno od \`1.jpg\` do \`5.jpg\`
- **W9.** Wszystkie obrazy mają tekst alternatywny „rower”
## Blok główny: rodzaj roweru
- **W10.** Nagłówek pierwszego stopnia o treści „Dobierz rozmiar ramy roweru do wzrostu”
- **W11.** Nagłówek drugiego stopnia o treści „Wybierz rodzaj roweru”
- **W12.** Pole opcji, domyślnie zaznaczone, z etykietą „górski z kołami 29”
- **W13.** Pole opcji z etykietą „szosa”
- **W14.** Pole opcji z etykietą „trekking”
- **W15.** Znacznik każdej etykiety ma przypisaną klasę \`klasa_etykiety\`
- **W16.** Każda etykieta ma podpowiedź w postaci „dymku”, taką samą jak jej treść
- **W17.** W jednym momencie można zaznaczyć tylko jedno pole opcji
## Blok główny: wzrost
- **W18.** Nagłówek drugiego stopnia o treści „Podaj swój wzrost”
- **W19.** Pole zakresu liczbowego (suwak): wartość domyślna 150, minimalna 100, maksymalna 220
- **W20.** Pole edycyjne typu numerycznego z wartością domyślną 150
- **W21.** Poniżej przycisk „Sprawdź” z przypisaną klasą \`klasa_etykiety\`
## Blok boczny
- **W22.** Nagłówek pierwszego stopnia o treści „Polecane firmy”
- **W23.** Paragraf z klasami \`logo1\` i \`prawa\` o treści „cup”
- **W24.** Paragraf z klasą \`logo2\` o treści „glass”
- **W25.** Paragraf z klasami \`logo1\` i \`srodek\` o treści „spoon”
- **W26.** Paragraf z klasami \`logo2\` i \`prawa\` o treści „teaspoon”
- **W27.** Paragraf z klasą \`logo1\` o treści „fork”
## Bloki stopki
- **W28.** Nagłówki czwartego stopnia: w pierwszym bloku „Oferowane typy rowerów”, w drugim „Informacje”
- **W29.** Pierwszy blok: lista punktowana z elementami „górskie”, „szosowe”, „miejskie”
- **W30.** Pierwszy element zagnieżdża drugą listę punktowaną: „koła 29 cali”, „koła 26 cali”
- **W31.** Drugi blok: tabela o dwóch wierszach i dwóch kolumnach
- **W32.** W pierwszym wierszu tabeli „Autor: ” i numer zdającego, w drugim „Aktualna data: ” i efekt działania skryptu 3

# Styl CSS witryny internetowej
Cały styl zapisz w pliku \`styl.css\`.
> Styl listy punktowanej i obrazu zdefiniuj wyłącznie selektorem znacznika. Wynika to z projektu rozbudowy witryny.
## Ciało strony
- **C1.** Szerokość 80%
- **C2.** Marginesy zewnętrzne automatycznie wyliczane przez przeglądarkę
## Blok nagłówkowy
- **C3.** Wysokość 200 px
- **C4.** Biały kolor tła
- **C5.** Wyrównanie tekstu do środka
- **C6.** Blok zawsze 0 px od góry okna przeglądarki, także po przewinięciu strony
> Blok o takiej pozycji sam nie dopasuje się szerokością do strony. Ustaw mu szerokość 80%.
## Blok główny
- **C7.** Szerokość 60%
- **C8.** Jedynie marginesy wewnętrzne prawy i lewy 2%
## Blok boczny
- **C9.** Szerokość 20%
- **C10.** Cień bloku bez przesunięcia, o rozmyciu 100 px i kolorze \`#02220a\`
## Blok główny i blok boczny
- **C11.** Oba bloki: wysokość 650 px
- **C12.** Oba bloki: jedynie margines zewnętrzny górny 200 px
## Oba bloki stopki
- **C13.** Szerokość 50%
- **C14.** Wysokość 170 px
- **C15.** Kolor tła \`#02220a\`
- **C16.** Biały kolor czcionki
## Obrazy
- **C17.** Szerokość 16%
- **C18.** Marginesy zewnętrzne 8 px
- **C19.** Marginesy wewnętrzne 3 px
- **C20.** Zaokrąglenie rogów 50%
## Klasa klasa_etykiety
- **C21.** Szerokość 18%
- **C22.** Wysokość 60 px
- **C23.** Wysokość wiersza (interlinia) 60 px
- **C24.** Sposób wyświetlania liniowo-blokowy
- **C25.** Kolor tła \`#02220a\`
- **C26.** Biały kolor czcionki
- **C27.** Wyrównanie tekstu do środka
- **C28.** Przepełnienie elementu ukryte
- **C29.** Gdy kursor znajdzie się na elemencie, kolor tła zmienia się na \`ForestGreen\`
## Klasa logo1
- **C30.** Wielkość czcionki 50 px
- **C31.** Tekst przekształcony na wielkie litery
- **C32.** Czcionka pochylona
## Klasa logo2
- **C33.** Wielkość czcionki 30 px
- **C34.** Podkreślenie
- **C35.** Krój czcionki \`Impact\`
## Klasy prawa i srodek
- **C36.** Klasa \`prawa\`: wyrównanie tekstu do prawej
- **C37.** Klasa \`srodek\`: wyrównanie tekstu do środka
## Lista punktowana
- **C38.** Brak punktora

# Skrypty działające po stronie klienta
## Wymagania ogólne
- **J1.** Zapisane w języku JavaScript, strona działa bez błędów
- **J2.** Znaczące nazwy zmiennych i funkcji w języku polskim lub angielskim
## Skrypt 1: przesunięcie suwaka
- **J3.** Pobiera wartość z pola zakresu liczbowego i wpisuje ją do pola edycyjnego
## Skrypt 2: kliknięcie przycisku „Sprawdź”
Wzór: **wzrost × współczynnik ÷ 2,54**, a wynik zaokrąglony do liczby całkowitej.
- **J4.** Gdy zaznaczono „górski z kołami 29”, współczynnik wynosi 0,26
- **J5.** Gdy zaznaczono „szosa”, współczynnik wynosi 0,3
- **J6.** Gdy zaznaczono „trekking”, współczynnik wynosi 0,28
- **J7.** Wynik jest zaokrąglony do liczby całkowitej
- **J8.** Pod przyciskiem, w paragrafie, wypisuje: „Zalecany rozmiar ramy to: <rozmiar> cali”
## Skrypt 3: załadowanie strony
- **J9.** W drugim wierszu tabeli wyświetla datę w formacie DD.MM.RRRR
- **J10.** Jest to aktualna data, pobrana z obiektu \`Date\`

# Ściąga z arkusza
## Wyszukiwanie i zmiana elementów (JavaScript)
\`\`\`tekst
document.getElementById(id)
document.getElementsByName(nazwa)
document.querySelector(selektorCSS)
document.querySelectorAll(selektorCSS)
element.innerHTML = "wartość"
\`\`\`
## Wybrane zdarzenia
- \`onclick\` to kliknięcie elementu
- \`onload\` to załadowanie strony
- \`onchange\` to zmiana wartości pola
- \`oninput\` to każda zmiana w trakcie wpisywania lub przesuwania
## Metody obiektu Date
\`\`\`tekst
getDate()              dzień miesiąca (1 - 31)
getMonth()             miesiąc (0 - styczeń, 1 - luty, itd.)
getFullYear()          rok
toLocaleDateString()   data jako tekst
\`\`\`
## Właściwość CSS position
- \`static\` to wartość domyślna
- \`relative\` ustawia element względem jego normalnej pozycji
- \`absolute\` ustawia element względem pozycjonowanego przodka
- \`fixed\` ustawia element względem okna przeglądarki
- \`sticky\` przykleja element po przewinięciu do niego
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

const FILES = [
  { name: "index.html", content: "<!-- Tutaj napisz stronę index.html. Skrypty wpisz w znaczniku script. -->\n" },
  { name: "styl.css", content: "/* Tutaj napisz styl witryny */\n" },
  ...[...ZDJECIA, "widok-strony.webp", "widok-wyniku.webp"].map((n) => obraz("salon-rowerowy", n)),
];

const REF_HTML = `<!DOCTYPE html>
<html lang="pl">
<head>
  <meta charset="UTF-8">
  <title>Salon rowerowy</title>
  <link rel="stylesheet" href="styl.css">
</head>
<body onload="pokazDate()">
  <header>
${ZDJECIA.map((z) => `    <img src="${z}" alt="rower">`).join("\n")}
  </header>
  <main>
    <h1>Dobierz rozmiar ramy roweru do wzrostu</h1>
    <h2>Wybierz rodzaj roweru</h2>
    <input type="radio" name="rodzaj" id="gorski" checked>
    <label for="gorski" class="klasa_etykiety" title="górski z kołami 29">górski z kołami 29</label>
    <input type="radio" name="rodzaj" id="szosa">
    <label for="szosa" class="klasa_etykiety" title="szosa">szosa</label>
    <input type="radio" name="rodzaj" id="trekking">
    <label for="trekking" class="klasa_etykiety" title="trekking">trekking</label>
    <h2>Podaj swój wzrost</h2>
    <input type="range" id="suwak" min="100" max="220" value="150" onchange="przepiszWzrost()">
    <input type="number" id="wzrost" value="150"><br>
    <button class="klasa_etykiety" onclick="obliczRozmiar()">Sprawdź</button>
    <p id="wynik"></p>
  </main>
  <aside>
    <h1>Polecane firmy</h1>
    <p class="logo1 prawa">cup</p>
    <p class="logo2">glass</p>
    <p class="logo1 srodek">spoon</p>
    <p class="logo2 prawa">teaspoon</p>
    <p class="logo1">fork</p>
  </aside>
  <footer>
    <h4>Oferowane typy rowerów</h4>
    <ul>
      <li>górskie
        <ul>
          <li>koła 29 cali</li>
          <li>koła 26 cali</li>
        </ul>
      </li>
      <li>szosowe</li>
      <li>miejskie</li>
    </ul>
  </footer>
  <footer>
    <h4>Informacje</h4>
    <table>
      <tr>
        <td>Autor: </td>
        <td>00000000000</td>
      </tr>
      <tr>
        <td>Aktualna data: </td>
        <td id="data"></td>
      </tr>
    </table>
  </footer>
  <script>
    // skrypt 1: wartość suwaka trafia do pola edycyjnego
    function przepiszWzrost() {
      document.getElementById("wzrost").value = document.getElementById("suwak").value;
    }

    // skrypt 2: rozmiar ramy według wzrostu i rodzaju roweru
    function obliczRozmiar() {
      const wzrost = document.getElementById("wzrost").value;
      let wspolczynnik = 0.26;
      if (document.getElementById("szosa").checked) {
        wspolczynnik = 0.3;
      } else if (document.getElementById("trekking").checked) {
        wspolczynnik = 0.28;
      }
      const rozmiar = Math.round(wzrost * wspolczynnik / 2.54);
      document.getElementById("wynik").innerHTML = "Zalecany rozmiar ramy to: " + rozmiar + " cali";
    }

    // skrypt 3: dzisiejsza data w formacie DD.MM.RRRR
    function pokazDate() {
      const dzis = new Date();
      const dzien = String(dzis.getDate()).padStart(2, "0");
      const miesiac = String(dzis.getMonth() + 1).padStart(2, "0");
      document.getElementById("data").innerHTML = dzien + "." + miesiac + "." + dzis.getFullYear();
    }
  </script>
</body>
</html>
`;

const REF_CSS = `body {
  width: 80%;
  margin: auto;
}

header {
  position: fixed;
  top: 0;
  width: 80%;
  height: 200px;
  background-color: white;
  text-align: center;
}

main, aside {
  float: left;
  height: 650px;
  margin-top: 200px;
}

main {
  width: 60%;
  padding: 0 2%;
}

aside {
  width: 20%;
  box-shadow: 0 0 100px #02220a;
}

footer {
  float: left;
  width: 50%;
  height: 170px;
  background-color: #02220a;
  color: white;
}

img {
  width: 16%;
  margin: 8px;
  padding: 3px;
  border-radius: 50%;
}

.klasa_etykiety {
  width: 18%;
  height: 60px;
  line-height: 60px;
  display: inline-block;
  background-color: #02220a;
  color: white;
  text-align: center;
  overflow: hidden;
}

.klasa_etykiety:hover {
  background-color: ForestGreen;
}

.logo1 {
  font-size: 50px;
  text-transform: uppercase;
  font-style: italic;
}

.logo2 {
  font-size: 30px;
  text-decoration: underline;
  font-family: Impact;
}

.prawa {
  text-align: right;
}

.srodek {
  text-align: center;
}

ul {
  list-style-type: none;
}
`;

// --------------------------------------------------------------------------
// Testy: po jednym na myślnik.
// --------------------------------------------------------------------------
const { css, ileJest, tekst, wStronie, wStylu, wStyluKazdy, interakcja, naglowekDokumentu, ukladBlokow, znaczaceNazwy } = testyStrony("index.html");

// Pole opcji połączone z etykietą przez for/id (w dowolnej kolejności) albo włożone w etykietę.
const opcja = (id, name, tresc, zaznaczona = "") => {
  const pole = `<input(?=[^>]*radio)${zaznaczona && "(?=[^>]*\\schecked)"}`;
  const t = dokladnie(tresc);
  return wStronie(id, name,
    `<label[^>]*>\\s*(${t}\\s*${pole}[^>]*>|${pole}[^>]*>\\s*${t})\\s*</label>|` +
    `^(?=[\\s\\S]*<label[^>]*\\sfor\\s*=\\s*["']?([\\w-]+)["'\\s>][^<]*(?<=>\\s*)${t}\\s*</label>)[\\s\\S]*${pole}(?=[^>]*\\sid\\s*=\\s*["']?\\2["'\\s/>])`);
};
const RADIO = 'input[type="radio"]';
const ZBLOKIEM = `:has(> ${RADIO})`;
/** Drugie i trzecie pole opcji: obok siebie albo każde w swojej etykiecie. */
const radio = (n) => [Array(n).fill(RADIO).join(" ~ "), `${Array(n).fill(ZBLOKIEM).join(" ~ ")} > ${RADIO}`].join(", ");
const PRZYCISK = "button.klasa_etykiety, input.klasa_etykiety";
const WYNIK = 'button ~ p, input[type="button"] ~ p, :has(> button) ~ p, :has(> input[type="button"]) ~ p';
const SUWAK = 'input[type="range"]';
const LICZBA = 'input[type="number"]';
// Arkusz pozwala czytać wzrost z suwaka albo z pola edycyjnego, więc ustawiamy oba.
const sprawdz = (wzrost, n = 1) => [...(n > 1 ? [klik(radio(n))] : []), wpisz(SUWAK, wzrost), wpisz(LICZBA, wzrost), klik(PRZYCISK)];
const cali = (n) => `(^|[^\\d.,])${n}([.,]\\d+)?(?!\\d)`;
const wPionieZGory = "margin-top\\s*:\\s*200px|margin\\s*:\\s*200px\\s+0(px|%)?\\s+0(px|%)?(\\s+0(px|%)?)?\\s*[;}]";
const STOPKA = "footer|[.#][\\w-]*(stop|foot)[\\w-]*";

const TESTS = [
  // ---- Witryna ----
  ...naglowekDokumentu("Salon rowerowy"),
  ileJest("w6", "W6. Bloki semantyczne: header, main, aside i dwa footer", "html:has(header):has(main):has(aside):has(footer ~ footer)", 1),
  ukladBlokow("w7", "W7. Bloki obok siebie jak na szkicu (float, flex, grid lub inline-block)"),
  wStronie("w8", "W8. Pięć obrazów w kolejności od 1.jpg do 5.jpg", ZDJECIA.map((z) => `<img[^>]*src\\s*=\\s*["']?(\\./)?${dokladnie(z)}`).join("[\\s\\S]*")),
  ileJest("w9", "W9. Wszystkie obrazy mają alt „rower”", 'header img[alt="rower" i]', 5),
  tekst("w10", "W10. Nagłówek h1: Dobierz rozmiar ramy roweru do wzrostu", "main h1", "Dobierz rozmiar ramy roweru do wzrostu"),
  tekst("w11", "W11. Nagłówek h2: Wybierz rodzaj roweru", "main h2", "Wybierz rodzaj roweru"),
  opcja("w12", "W12. Pole opcji „górski z kołami 29”, domyślnie zaznaczone", TYPY[0], "zaznaczona"),
  opcja("w13", "W13. Pole opcji z etykietą „szosa”", TYPY[1]),
  opcja("w14", "W14. Pole opcji z etykietą „trekking”", TYPY[2]),
  ileJest("w15", "W15. Etykiety mają klasę klasa_etykiety", "label.klasa_etykiety", 3, 5),
  ileJest("w16", "W16. Etykiety mają podpowiedź (title) taką jak treść", TYPY.map((t) => `label[title="${t}" i]`).join(", "), 3),
  wStronie("w17", "W17. Pola opcji mają wspólną nazwę: można zaznaczyć jedno",
    `<input(?=[^>]*radio)(?=[^>]*\\sname\\s*=\\s*["']?([\\w-]+)["'\\s/>])` + `[\\s\\S]*<input(?=[^>]*radio)(?=[^>]*\\sname\\s*=\\s*["']?\\1["'\\s/>])`.repeat(2)),
  tekst("w18", "W18. Nagłówek h2: Podaj swój wzrost", "main h2 ~ h2, main * ~ * h2", "Podaj swój wzrost"),
  ileJest("w19", "W19. Suwak: wartość 150, minimum 100, maksimum 220", `${SUWAK}[value="150"][min="100"][max="220"]`, 1),
  ileJest("w20", "W20. Pole numeryczne z wartością 150", `${LICZBA}[value="150"]`, 1),
  wStronie("w21", "W21. Przycisk Sprawdź z klasą klasa_etykiety",
    "<button(?=[^>]*klasa_etykiety)[^>]*>\\s*Sprawdź\\s*</button>|<input(?=[^>]*klasa_etykiety)(?=[^>]*(button|submit))[^>]*value\\s*=\\s*[\"']?Sprawdź"),
  tekst("w22", "W22. Nagłówek h1: Polecane firmy", "aside h1", "Polecane firmy"),
  tekst("w23", "W23. Paragraf z klasami logo1 i prawa: cup", "aside p.logo1.prawa", "cup"),
  tekst("w24", "W24. Paragraf z klasą logo2: glass", "aside p.logo2:not(.prawa)", "glass"),
  tekst("w25", "W25. Paragraf z klasami logo1 i srodek: spoon", "aside p.logo1.srodek", "spoon"),
  tekst("w26", "W26. Paragraf z klasami logo2 i prawa: teaspoon", "aside p.logo2.prawa", "teaspoon"),
  tekst("w27", "W27. Paragraf z klasą logo1: fork", "aside p.logo1:not(.prawa, .srodek)", "fork"),
  wStronie("w28", "W28. Nagłówki h4 w stopkach: Oferowane typy rowerów, Informacje",
    `<footer[\\s\\S]*<h4[^>]*>\\s*${dokladnie("Oferowane typy rowerów")}:?\\s*</h4>[\\s\\S]*</footer>[\\s\\S]*<footer[\\s\\S]*<h4[^>]*>\\s*Informacje:?\\s*</h4>`),
  wStronie("w29", "W29. Lista: górskie, szosowe, miejskie", "<ul[^>]*>\\s*<li[^>]*>\\s*górskie[\\s\\S]*<li[^>]*>\\s*szosowe\\s*(</li>\\s*)?<li[^>]*>\\s*miejskie\\s*</"),
  wStronie("w30", "W30. Lista w pierwszym elemencie: koła 29 cali, koła 26 cali",
    `<li[^>]*>\\s*górskie\\s*<ul[^>]*>\\s*<li[^>]*>\\s*${dokladnie("koła 29 cali")}\\s*(</li>\\s*)?<li[^>]*>\\s*${dokladnie("koła 26 cali")}\\s*(</li>\\s*)?</ul>`),
  ileJest("w31", "W31. Tabela: dwa wiersze i dwie kolumny", "footer table tr:has(> :nth-child(2):last-child)", 2),
  tekst("w32", "W32. Pierwszy wiersz tabeli: Autor i numer zdającego", "footer table tr", "^Autor:\\s*\\d+$", "regex"),

  // ---- CSS ----
  wStylu("c1", "C1. Ciało strony: szerokość 80%", znacznik("body"), "width\\s*:\\s*80%"),
  wStylu("c2", "C2. Ciało strony: marginesy automatyczne", znacznik("body"),
    "margin\\s*:\\s*(0(px)?\\s+)?auto|margin-inline\\s*:\\s*auto|margin-(left|right)\\s*:\\s*auto[^}]*margin-(left|right)\\s*:\\s*auto"),
  css("c3", "C3. Blok nagłówkowy: wysokość 200 px", "header", "height", "200px"),
  css("c4", "C4. Blok nagłówkowy: białe tło", "header", "background-color", "white"),
  css("c5", "C5. Blok nagłówkowy: tekst do środka", "header", "text-align", "center"),
  wStylu("c6", "C6. Blok nagłówkowy: stała pozycja, 0 px od góry", znacznik("header"), ["position\\s*:\\s*fixed", "(top|inset)\\s*:\\s*0"]),
  wStylu("c7", "C7. Blok główny: szerokość 60%", znacznik("main"), "width\\s*:\\s*60%"),
  wStylu("c8", "C8. Blok główny: jedynie marginesy wewnętrzne prawy i lewy 2%", znacznik("main"),
    "padding\\s*:\\s*0(px|%)?\\s+2%(\\s+0(px|%)?(\\s+2%)?)?\\s*[;}]|padding-inline\\s*:\\s*2%|padding-(left|right)\\s*:\\s*2%[^}]*padding-(left|right)\\s*:\\s*2%"),
  wStylu("c9", "C9. Blok boczny: szerokość 20%", znacznik("aside"), "width\\s*:\\s*20%"),
  css("c10", "C10. Blok boczny: cień 100 px w kolorze #02220a", "aside", "box-shadow", "0 0 100px #02220a"),
  wStyluKazdy("c11", "C11. Blok główny i boczny: wysokość 650 px", [znacznik("main"), znacznik("aside")], "height\\s*:\\s*650px"),
  wStyluKazdy("c12", "C12. Blok główny i boczny: margines zewnętrzny górny 200 px", [znacznik("main"), znacznik("aside")], wPionieZGory),
  wStylu("c13", "C13. Bloki stopki: szerokość 50%", znacznik(`(${STOPKA})`), "width\\s*:\\s*50%"),
  css("c14", "C14. Bloki stopki: wysokość 170 px", "footer", "height", "170px"),
  css("c15", "C15. Bloki stopki: tło #02220a", "footer", "background-color", "#02220a"),
  css("c16", "C16. Bloki stopki: biała czcionka", "footer", "color", "white"),
  wStylu("c17", "C17. Obrazy: szerokość 16%", znacznik("img"), "width\\s*:\\s*16%"),
  css("c18", "C18. Obrazy: marginesy zewnętrzne 8 px", "img", "margin", "8px"),
  css("c19", "C19. Obrazy: marginesy wewnętrzne 3 px", "img", "padding", "3px"),
  css("c20", "C20. Obrazy: zaokrąglenie rogów 50%", "img", "border-top-left-radius", "50%"),
  wStylu("c21", "C21. klasa_etykiety: szerokość 18%", klasa("klasa_etykiety"), "width\\s*:\\s*18%"),
  css("c22", "C22. klasa_etykiety: wysokość 60 px", ".klasa_etykiety", "height", "60px"),
  css("c23", "C23. klasa_etykiety: wysokość wiersza 60 px", ".klasa_etykiety", "line-height", "60px"),
  css("c24", "C24. klasa_etykiety: wyświetlanie liniowo-blokowe", "label.klasa_etykiety", "display", "inline-block"),
  css("c25", "C25. klasa_etykiety: tło #02220a", ".klasa_etykiety", "background-color", "#02220a"),
  css("c26", "C26. klasa_etykiety: biała czcionka", ".klasa_etykiety", "color", "white"),
  css("c27", "C27. klasa_etykiety: tekst do środka", "label.klasa_etykiety", "text-align", "center"),
  css("c28", "C28. klasa_etykiety: przepełnienie ukryte", ".klasa_etykiety", "overflow-x", "hidden"),
  wStylu("c29", "C29. klasa_etykiety pod kursorem: tło ForestGreen", `${klasa("klasa_etykiety")}[^{},]*:hover`, "background(-color)?\\s*:[^;}]*(forestgreen|#228b22)"),
  css("c30", "C30. Klasa logo1: czcionka 50 px", ".logo1", "font-size", "50px"),
  css("c31", "C31. Klasa logo1: wielkie litery", ".logo1", "text-transform", "uppercase"),
  css("c32", "C32. Klasa logo1: czcionka pochylona", ".logo1", "font-style", "italic"),
  css("c33", "C33. Klasa logo2: czcionka 30 px", ".logo2", "font-size", "30px"),
  css("c34", "C34. Klasa logo2: podkreślenie", ".logo2", "text-decoration-line", "underline"),
  wStylu("c35", "C35. Klasa logo2: krój czcionki Impact", klasa("logo2"), "font(-family)?\\s*:[^;}]*Impact"),
  css("c36", "C36. Klasa prawa: tekst do prawej", ".prawa", "text-align", "right"),
  css("c37", "C37. Klasa srodek: tekst do środka", ".srodek", "text-align", "center"),
  css("c38", "C38. Lista punktowana: brak punktora", "ul", "list-style-type", "none"),

  // ---- Skrypty ----
  { id: "j1", name: "J1. Skrypt JavaScript, strona bez błędów", points: 1, type: "no_js_errors", page: "index.html" },
  znaczaceNazwy("j2", "J2. Znaczące nazwy zmiennych i funkcji"),
  // „150.5” to dla pola numerycznego zła wartość (krok 1); po ruchu suwaka ma ją zastąpić 189.
  interakcja("j3", "J3. Przesunięcie suwaka wpisuje wartość do pola edycyjnego", [wpisz(LICZBA, "150.5"), wpisz(SUWAK, "189")], `${LICZBA}:valid`),
  interakcja("j4", "J4. Górski, 150 cm: 15 cali", sprawdz("150"), "main", cali(15)),
  interakcja("j5", "J5. Szosa, 180 cm: 21 cali", sprawdz("180", 2), "main", cali(21)),
  interakcja("j6", "J6. Trekking, 175 cm: 19 cali", sprawdz("175", 3), "main", cali(19)),
  interakcja("j7", "J7. Górski, 185 cm: 18,94 zaokrąglone do 19", sprawdz("185"), "main", "(^|[^\\d.,])19(?![\\d.,]*\\d)"),
  interakcja("j8", "J8. Zdanie z wynikiem w paragrafie pod przyciskiem", sprawdz("150"), WYNIK, `^${dokladnie("Zalecany rozmiar ramy to:")}\\s*\\d+([.,]\\d+)?\\s+cali\\.?$`),
  interakcja("j9", "J9. Data w formacie DD.MM.RRRR w tabeli", [{ action: "wait", ms: 200 }], "footer table tr:nth-child(2)", "^Aktualna data:\\s*\\d{2}\\.\\d{2}\\.\\d{4}$"),
  wStronie("j10", "J10. Aktualna data z obiektu Date", "\\bDate\\s*\\(\\s*\\)|new\\s+Date\\b|\\bDate\\.now\\b"),
];

export const TASK = {
  title: "Salon rowerowy (HTML/CSS/JS)",
  summary: "Strona salonu, która dobiera rozmiar ramy roweru do wzrostu, według arkusza INF.03 z czerwca 2026.",
  content_md: SHEET,
  files: FILES,
  reference_files: [{ name: "index.html", content: REF_HTML }, { name: "styl.css", content: REF_CSS }],
  auto_tests: TESTS,
  manual_criteria: [],
  default_minutes: 90,
  allow_new_files: false,
  student_can_run_tests: false,
};

zapiszMigracje(import.meta, { plik: "061_praktyka_salon_rowerowy.sql", zrodlo: "salon-rowerowy", arkusz: "INF.03-12-26.06-SG", TASK });

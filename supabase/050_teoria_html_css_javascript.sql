-- generuj: html-css,javascript 050
-- =============================================================================
-- 050_teoria_html_css_javascript.sql — teoria do podtematów: html-css, javascript
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   html-css: css-rwd, css-selektory, css-uklad, html-multimedia, html-struktura, html-tabele-formularze
--   javascript: js-biblioteki, js-devtools, js-dom, js-formularze, js-podstawy, js-sterowanie, js-tablice-obiekty
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 050.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$css-rwd$t0$, $t0$**W skrócie:** RWD (Responsive Web Design) to strona, która dopasowuje się do szerokości ekranu: telefonu, tabletu i komputera. Potrzebne są trzy rzeczy: znacznik `meta viewport`, elastyczne jednostki (%, `fr`, `rem`, `vw`) i **media queries** — reguły CSS działające tylko przy określonej szerokości okna.

## Viewport

```html
<meta name="viewport" content="width=device-width, initial-scale=1.0">
```

Bez niego telefon udaje szeroki ekran (ok. 980 px) i pomniejsza całą stronę — media queries nie zadziałają tak, jak chcesz.

## Media queries

```css
/* domyślnie (szeroki ekran): dwa panele obok siebie */
.kontener { display: flex; }
.panel    { width: 50%; }

/* ekran do 600 px włącznie: panele jeden pod drugim */
@media (max-width: 600px) {
    .kontener { flex-direction: column; }
    .panel    { width: 100%; }
}
```

| Zapis | Kiedy działa |
|---|---|
| `@media (max-width: 600px)` | szerokość okna **do** 600 px |
| `@media (min-width: 768px)` | szerokość okna **od** 768 px |
| `@media (min-width: 600px) and (max-width: 900px)` | w przedziale |
| `@media print` | podczas drukowania |
| `@media (orientation: landscape)` | ekran poziomy |

**Mobile first** — najpierw style dla telefonu, potem `min-width` dla większych ekranów. **Desktop first** — odwrotnie, z `max-width`.

## Jednostki

| Jednostka | Względem czego |
|---|---|
| `px` | stała, piksel CSS |
| `%` | rozmiaru rodzica |
| `em` | rozmiaru czcionki rodzica |
| `rem` | rozmiaru czcionki elementu `html` (zwykle 16 px) |
| `vw`, `vh` | 1% szerokości / wysokości okna |
| `fr` | część wolnego miejsca w siatce Grid |

## Elastyczne obrazy

```css
img {
    max-width: 100%;   /* obraz nigdy nie wyjdzie poza rodzica */
    height: auto;      /* zachowa proporcje */
}
```

## Na egzaminie

- Arkusz podaje próg, np. „dla ekranu o szerokości mniejszej niż 800 px bloki mają się ułożyć jeden pod drugim” — to `@media (max-width: 799px)` (albo `max-width: 800px`, jeśli tak opisano warunek).
- Wewnątrz media query nadpisujesz tylko to, co się zmienia (np. `width: 100%`, `flex-direction: column`, `display: none` dla zbędnego panelu).
- Test responsywności: narzędzia deweloperskie (F12) → tryb urządzenia (Ctrl+Shift+M).

## Sprawdź się

1. Do czego służy `meta name="viewport"`?
2. Napisz początek reguły, która działa tylko na ekranach o szerokości do 480 px.
3. Jak sprawić, by obraz nie wychodził poza swój kontener?

**Odpowiedzi:** 1. Każe przeglądarce w telefonie użyć prawdziwej szerokości ekranu zamiast udawać szeroki monitor. 2. `@media (max-width: 480px) { … }`. 3. `max-width: 100%; height: auto;`.$t0$),
  ($t0$css-selektory$t0$, $t0$**W skrócie:** reguła CSS to selektor i blok deklaracji `właściwość: wartość;`. Gdy kilka reguł dotyczy tego samego elementu, wygrywa ta o **większej specyficzności**, a przy remisie — **późniejsza**. Część właściwości (kolor, czcionka) jest **dziedziczona** przez dzieci. Każdy element to pudełko: treść, `padding`, `border`, `margin`.

## Podłączenie CSS

```html
<link rel="stylesheet" href="styl.css">          <!-- zewnętrzny arkusz (zalecany) -->
<style> p { color: navy; } </style>               <!-- wewnętrzny, w head -->
<p style="color: red;">Tekst</p>                  <!-- styl liniowy (inline) -->
```

## Selektory

| Selektor | Wybiera |
|---|---|
| `p` | wszystkie akapity |
| `.wazne` | elementy z `class="wazne"` (klasa — wiele elementów) |
| `#menu` | element z `id="menu"` (identyfikator — jeden na stronie) |
| `nav a` | `a` **wewnątrz** `nav` (potomek, na dowolnym poziomie) |
| `ul > li` | `li` będące **bezpośrednimi** dziećmi `ul` |
| `h1, h2` | jedne i drugie (grupowanie) |
| `a:hover` | odnośnik pod kursorem myszy |
| `li:nth-child(2)` | drugi element `li` w rodzicu |
| `input[type="text"]` | elementy z danym atrybutem |
| `p::first-letter` | pierwsza litera akapitu (pseudoelement) |

## Kaskada i specyficzność

Od najsłabszego do najmocniejszego: selektor znacznika (`p`) → klasa, pseudoklasa, atrybut (`.x`, `:hover`) → identyfikator (`#x`) → styl liniowy `style="…"`. `!important` przebija wszystko (używaj wyjątkowo).

```css
#tekst { color: green; }   /* wygrywa — identyfikator */
.tekst { color: blue; }
p      { color: red; }
```

Przy tej samej sile wygrywa reguła zapisana **niżej** w arkuszu.

## Dziedziczenie

Dziedziczą się m.in. `color`, `font-family`, `font-size`, `line-height`, `text-align`. Nie dziedziczą się `margin`, `padding`, `border`, `width`, `background`. Dlatego `body { font-family: Arial; }` ustawia czcionkę całej strony.

## Model pudełkowy

Od środka: **treść → padding (wewnętrzny odstęp) → border (ramka) → margin (zewnętrzny odstęp)**.

```css
div {
    width: 200px;
    padding: 10px;
    border: 5px solid black;
    margin: 20px;
}
/* szerokość na stronie: 200 + 2·10 + 2·5 = 230 px (margines to odstęp od sąsiadów) */
```

Z `box-sizing: border-box;` `width` obejmuje już padding i ramkę (div ma wtedy 200 px).

Skróty: `margin: 10px 20px;` — góra/dół 10, lewo/prawo 20; `margin: 1px 2px 3px 4px;` — góra, prawo, dół, lewo (zgodnie z ruchem wskazówek zegara); `margin: 0 auto;` — wyśrodkowanie bloku o ustalonej szerokości.

![Pudełko z warstw: treść, padding, border i margin, z zaznaczonym tym, co obejmuje width przy content-box i border-box](#wizualizacja-model-pudelkowy)

## Przydatne właściwości

`color`, `background-color`, `font-size`, `font-weight: bold`, `font-style: italic`, `text-align: center`, `text-decoration: none` (np. bez podkreślenia linku), `text-transform: uppercase`, `border-radius` (zaokrąglenie), `overflow: auto` (pasek przewijania, gdy treść się nie mieści).

## Na egzaminie

- Klasa: kropka `.nazwa`, identyfikator: krzyżyk `#nazwa`.
- `padding` jest **w środku** ramki, `margin` — **na zewnątrz**.
- Arkusz często wymaga stylu dla `:hover` (np. zmiana koloru tła po najechaniu).

## Sprawdź się

1. Który selektor wybierze element z `id="baner"`?
2. Reguły `p { color: red; }` i `.info { color: blue; }` dotyczą akapitu z klasą `info`. Jaki będzie kolor?
3. Jaka jest szerokość pudełka: `width: 100px; padding: 5px; border: 2px solid;` (bez `box-sizing`)?

**Odpowiedzi:** 1. `#baner`. 2. Niebieski — klasa ma większą specyficzność niż znacznik. 3. 100 + 10 + 4 = 114 px.$t0$),
  ($t0$css-uklad$t0$, $t0$**W skrócie:** układ strony budujesz dziś na **Flexboksie** (elementy w jednym rzędzie lub kolumnie) albo **Gridzie** (siatka wierszy i kolumn). Starsze arkusze egzaminacyjne używają też `float`. Właściwość `position` pozwala przesunąć element lub przykleić go do okna, a `overflow` decyduje, co zrobić z treścią, która się nie mieści.

## Flexbox

```css
.kontener {
    display: flex;
    flex-direction: row;            /* row | column */
    justify-content: space-between; /* rozkład w osi głównej */
    align-items: center;            /* wyrównanie w osi poprzecznej */
    flex-wrap: wrap;                /* zawijanie do nowej linii */
    gap: 10px;                      /* odstęp między elementami */
}
.lewy  { flex: 1; }   /* zajmuje 1 część wolnego miejsca */
.prawy { flex: 3; }   /* 3 razy więcej niż lewy */
```

| Wartość `justify-content` | Efekt |
|---|---|
| `flex-start` | do początku |
| `center` | na środek |
| `space-between` | skrajne przy krawędziach, odstępy równe między |
| `space-around` | równe odstępy wokół każdego elementu |

Zapamiętaj: `justify-content` — oś główna (przy `row`: poziomo), `align-items` — oś poprzeczna (przy `row`: pionowo).

![Trzy pudełka w kontenerze flex, które przestawiają się po zmianie flex-direction, justify-content i align-items](#wizualizacja-css-flexbox)

## Grid

```css
.strona {
    display: grid;
    grid-template-columns: 200px 1fr 1fr;   /* 3 kolumny: stała + dwie równe części */
    grid-template-rows: auto 1fr auto;
    gap: 10px;
}
.baner { grid-column: 1 / 4; }             /* od linii 1 do 4 = przez trzy kolumny */
```

Jednostka `fr` to część wolnej przestrzeni. `repeat(3, 1fr)` = trzy równe kolumny.

## Float (stare arkusze)

```css
#lewy  { float: left; width: 30%; }
#prawy { float: left; width: 70%; }
#stopka { clear: both; }   /* stopka pod pływającymi blokami */
```

## Pozycjonowanie

| `position` | Zachowanie |
|---|---|
| `static` | domyślne — zwykły przepływ |
| `relative` | przesunięcie względem własnego miejsca (miejsce zostaje zajęte) |
| `absolute` | względem najbliższego przodka z `position` innym niż static; wypada z przepływu |
| `fixed` | względem okna — nie przewija się (np. menu przyklejone na górze) |
| `sticky` | zwykłe, dopóki nie dojdzie do krawędzi przy przewijaniu, potem przyklejone |

Przesunięcie ustawiasz `top`, `right`, `bottom`, `left`, a kolejność nakładania — `z-index`.

![Mini-strona do przewijania z pudełkiem, które zachowuje się inaczej przy każdej wartości position](#wizualizacja-css-position)

## Overflow — treść, która się nie mieści

```css
.panel {
    height: 300px;
    overflow: auto;   /* pasek przewijania pojawi się tylko wtedy, gdy trzeba */
}
```

| Wartość | Efekt |
|---|---|
| `visible` | domyślnie — treść wychodzi poza pudełko |
| `hidden` | nadmiar jest ucięty |
| `scroll` | pasek przewijania zawsze widoczny |
| `auto` | pasek tylko przy nadmiarze treści |

## Display

`block` (cała szerokość), `inline` (w tekście, bez `width`/`height`), `inline-block` (w linii, ale z wymiarami), `none` (element ukryty i nie zajmuje miejsca — w odróżnieniu od `visibility: hidden`).

## Na egzaminie

- Bloki obok siebie: `display: flex` na rodzicu albo `float: left` na blokach + `clear: both` w stopce.
- Szerokości paneli w procentach muszą się sumować do 100%.
- Panel z długą treścią i stałą wysokością: `overflow: auto`.

## Sprawdź się

1. Która właściwość wyrównuje elementy flex w pionie przy `flex-direction: row`?
2. Jak zrobić menu, które zostaje na górze okna przy przewijaniu?
3. Czym różni się `overflow: scroll` od `overflow: auto`?

**Odpowiedzi:** 1. `align-items`. 2. `position: fixed; top: 0;` (lub `sticky`). 3. `scroll` pokazuje pasek zawsze, `auto` — tylko gdy treść się nie mieści.$t0$),
  ($t0$html-multimedia$t0$, $t0$**W skrócie:** obraz wstawia się znacznikiem `img` z obowiązkowymi atrybutami `src` (ścieżka) i `alt` (tekst alternatywny). Dźwięk i film — znacznikami `audio` i `video`. Grafikę na stronę przygotowuje się w odpowiednim formacie i rozmiarze, bo ciężkie pliki spowalniają wczytywanie.

## Obraz

```html
<img src="img/kot.jpg" alt="Rudy kot śpiący na kanapie" width="400" height="300">

<a href="duzy.jpg"><img src="maly.jpg" alt="Miniatura zdjęcia"></a>   <!-- miniatura jako odnośnik -->

<figure>
    <img src="wykres.png" alt="Wykres sprzedaży w 2025 r.">
    <figcaption>Sprzedaż w 2025 roku</figcaption>
</figure>
```

| Atrybut | Znaczenie |
|---|---|
| `src` | ścieżka do pliku (względna `img/kot.jpg` albo pełny adres) |
| `alt` | tekst zamiast obrazu: dla czytników ekranu i gdy obraz się nie wczyta |
| `width`, `height` | wymiary w pikselach — przeglądarka rezerwuje miejsce, strona nie „skacze” |
| `title` | dymek po najechaniu myszą (nie zastępuje `alt`) |

Ścieżki względne: `kot.jpg` — ten sam katalog, `img/kot.jpg` — podkatalog, `../kot.jpg` — katalog wyżej.

## Dźwięk i film

```html
<audio src="muzyka.mp3" controls></audio>

<video width="640" controls poster="okladka.jpg">
    <source src="film.mp4" type="video/mp4">
    <source src="film.webm" type="video/webm">
    Twoja przeglądarka nie obsługuje wideo.
</video>
```

- `controls` — przyciski odtwarzacza, `autoplay` — start od razu (przeglądarki pozwalają na to zwykle tylko z `muted`), `loop` — w kółko, `poster` — obrazek przed startem.
- Kilka `source` = kilka formatów; przeglądarka bierze pierwszy, który obsługuje.

## Formaty i optymalizacja

| Format | Kiedy |
|---|---|
| JPG | zdjęcia (kompresja stratna, bez przezroczystości) |
| PNG | grafiki z przezroczystością, zrzuty ekranu, logo (bezstratny) |
| GIF | proste animacje, najwyżej 256 kolorów |
| SVG | ikony i logo wektorowe — ostre w każdym rozmiarze |
| WebP | nowoczesny format do stron: mniejsze pliki, ma też przezroczystość |

Optymalizacja: przeskaluj obraz do rozmiaru, w jakim jest wyświetlany (zdjęcie 4000 px w ramce 400 px to strata transferu), dobierz jakość kompresji JPG, używaj `loading="lazy"` dla obrazów niżej na stronie.

## Na egzaminie

- Arkusz podaje dokładny tekst `alt` — przepisz go co do znaku.
- Obraz jako odnośnik: `img` w środku znacznika `a`.
- Atrybut `alt` jest wymagany przez walidator W3C i dostępność (WCAG).

## Sprawdź się

1. Do czego służy atrybut `alt`?
2. Jak wstawić film z przyciskami sterowania?
3. Jaki format wybrać dla logo z przezroczystym tłem?

**Odpowiedzi:** 1. To tekst alternatywny: odczytuje go czytnik ekranu, wyświetla się, gdy obraz się nie wczyta. 2. `video` z atrybutem `controls`. 3. PNG lub SVG (albo WebP) — JPG nie ma przezroczystości.$t0$),
  ($t0$html-struktura$t0$, $t0$**W skrócie:** dokument HTML5 zaczyna się od `<!DOCTYPE html>`, ma element `html` z atrybutem `lang`, a w nim `head` (informacje o stronie) i `body` (to, co widać). Znaczniki semantyczne mówią, **czym** jest fragment strony (nagłówek, nawigacja, artykuł), a nie jak wygląda — wygląd to zadanie CSS.

## Szkielet dokumentu

```html
<!DOCTYPE html>
<html lang="pl">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hodowla kotów</title>
    <link rel="stylesheet" href="styl.css">
</head>
<body>
    <header>
        <h1>Hodowla kotów</h1>
    </header>
    <nav>
        <a href="index.html">Start</a>
        <a href="kontakt.html">Kontakt</a>
    </nav>
    <main>
        <section>
            <h2>Nasze koty</h2>
            <p>Mamy <strong>12 kotów</strong> rasy <em>maine coon</em>.</p>
        </section>
    </main>
    <aside>Promocja tygodnia</aside>
    <footer>Stronę wykonał: 00000000000</footer>
</body>
</html>
```

## Znaczniki semantyczne

| Znacznik | Znaczenie |
|---|---|
| `header` | nagłówek strony lub sekcji (logo, tytuł) |
| `nav` | główna nawigacja (menu) |
| `main` | główna treść — **jeden** na stronie |
| `section` | tematyczna część treści, zwykle z nagłówkiem |
| `article` | samodzielna całość: wpis, news, komentarz |
| `aside` | treść poboczna: reklama, panel boczny |
| `footer` | stopka strony lub sekcji (autor, prawa) |
| `div` | kontener **bez** znaczenia — gdy nic innego nie pasuje |

## Tekst: znaczenie a wygląd

| Semantycznie (znaczenie) | Tylko wygląd | Co oznacza |
|---|---|---|
| `strong` | `b` | ważny tekst — pogrubiony |
| `em` | `i` | akcent, nacisk — kursywa |
| `mark` | — | tekst wyróżniony (zakreślacz) |
| `h1` … `h6` | — | nagłówki, hierarchia od 1 do 6 |

Czytnik ekranu zaakcentuje `strong` i `em`, a `b` i `i` potraktuje jak zwykły tekst. Na egzaminie „pogrubienie ważnego tekstu” = `strong`.

Inne przydatne: `p` (akapit), `br` (złamanie wiersza, znacznik pusty), `hr` (linia pozioma), `a href` (odnośnik), `img src alt` (obraz), `blockquote` (cytat blokowy), `sub` / `sup` (indeks dolny i górny, np. H₂O, m²).

## Elementy blokowe i liniowe

- **blokowe** (`div`, `p`, `h1`, `section`, `ul`) — zaczynają się od nowej linii i zajmują całą szerokość;
- **liniowe** (`span`, `a`, `strong`, `em`, `img`) — płyną w tekście, nie łamią wiersza.

## Na egzaminie

- Arkusz zwykle każe użyć konkretnych bloków: baner, panel lewy, panel prawy, stopka — często jako `header`, `section`, `footer` albo `div` z identyfikatorem.
- `title` w `head` to tytuł karty przeglądarki, a `h1` — nagłówek widoczny na stronie.
- Kodowanie znaków: `meta charset="UTF-8"` — bez niego polskie litery mogą się „rozsypać”.
- Pogrubienie ważnego tekstu semantycznie: `strong`, wyróżnienie kursywą: `em`.

## Sprawdź się

1. Który znacznik powinien otaczać główne menu strony?
2. Czym różni się `strong` od `b`?
3. Gdzie wpisuje się tytuł wyświetlany na karcie przeglądarki?

**Odpowiedzi:** 1. `nav`. 2. `strong` oznacza, że tekst jest ważny (znaczenie), a `b` tylko pogrubia (wygląd). 3. W znaczniku `title` w sekcji `head`.$t0$),
  ($t0$html-tabele-formularze$t0$, $t0$**W skrócie:** tabela to wiersze `tr` z komórkami `td` (dane) lub `th` (nagłówki). Listy: `ul` (punktowana), `ol` (numerowana), `li` (element). Formularz `form` zbiera dane z pól `input`, `select`, `textarea` i wysyła je pod adres z atrybutu `action` metodą z `method`.

## Tabela

```html
<table>
    <tr>
        <th>Imię</th>
        <th>Ocena</th>
    </tr>
    <tr>
        <td>Ala</td>
        <td>5</td>
    </tr>
    <tr>
        <td colspan="2">Średnia: 5</td>
    </tr>
</table>
```

| Element / atrybut | Znaczenie |
|---|---|
| `tr` | wiersz tabeli (table row) |
| `th` | komórka nagłówkowa — domyślnie pogrubiona i wyśrodkowana |
| `td` | zwykła komórka z danymi |
| `colspan="2"` | komórka zajmuje **2 kolumny** (scalenie w poziomie) |
| `rowspan="2"` | komórka zajmuje **2 wiersze** (scalenie w pionie) |
| `thead`, `tbody`, `tfoot` | grupy wierszy: nagłówek, treść, podsumowanie |

Obramowanie i odstępy ustawia się w CSS: `border: 1px solid black; border-collapse: collapse;`.

## Listy

```html
<ol type="A" start="3">     <!-- numeracja literami od C -->
    <li>pierwszy</li>
    <li>drugi
        <ul>                <!-- lista zagnieżdżona — wewnątrz li -->
            <li>podpunkt</li>
        </ul>
    </li>
</ol>
```

Styl punktorów zmienia CSS: `list-style-type: square;` (albo `circle`, `disc`, `none`).

## Formularz

```html
<form action="zapisz.php" method="post">
    <label for="imie">Imię:</label>
    <input type="text" id="imie" name="imie" required>

    <input type="number" name="wiek" min="1" max="120">
    <input type="email" name="email" placeholder="adres@domena.pl">

    <input type="radio" name="plec" value="k"> kobieta
    <input type="radio" name="plec" value="m"> mężczyzna

    <input type="checkbox" name="zgoda" value="tak"> zgoda

    <select name="klasa">
        <option value="1a">1a</option>
        <option value="2a" selected>2a</option>
    </select>

    <textarea name="uwagi" rows="4" cols="40"></textarea>
    <button type="submit">Wyślij</button>
    <input type="reset" value="Wyczyść">
</form>
```

| Atrybut | Rola |
|---|---|
| `name` | nazwa pola — pod nią dane trafiają do serwera (`$_POST['imie']`) |
| `id` + `label for` | łączy etykietę z polem (klik w etykietę ustawia kursor w polu) |
| `method="get"` | dane w adresie URL (widoczne, do wyszukiwania) |
| `method="post"` | dane w treści żądania (formularze, hasła) |
| `required` | pole wymagane |
| `placeholder` | szary tekst podpowiedzi w pustym polu |
| `value` | wartość wysyłana (przy radio/checkbox) lub wpisana na start |

Przyciski `radio` z **tą samą** wartością `name` tworzą grupę — da się zaznaczyć tylko jeden.

## Na egzaminie

- Scalanie komórek: `colspan` — kolumny, `rowspan` — wiersze.
- Pole hasła: `type="password"`, liczbowe: `type="number"`, wyboru jednego z wielu: `radio` ze wspólnym `name`.
- Bez atrybutu `name` pole **nie zostanie wysłane** do skryptu PHP.

## Sprawdź się

1. Jak scalić komórkę na trzy kolumny?
2. Co łączy grupę przycisków radio?
3. Którą metodą wysłać formularz logowania i dlaczego?

**Odpowiedzi:** 1. `colspan="3"` w komórce `td` lub `th`. 2. Ten sam atrybut `name`. 3. `post` — dane nie trafiają do adresu URL ani historii przeglądarki.$t0$),
  ($t0$js-biblioteki$t0$, $t0$**W skrócie:** biblioteka to gotowy zestaw funkcji, które wywołujesz we własnym kodzie (np. jQuery). Framework narzuca strukturę całej aplikacji i to on wywołuje twój kod (np. Angular). React to biblioteka do budowania interfejsu z komponentów. Na egzaminie INF.03 piszesz w czystym JavaScripcie, ale trzeba umieć rozpoznać te narzędzia i ich zapis.

## Porównanie

| Narzędzie | Czym jest | Charakterystyczny zapis |
|---|---|---|
| jQuery | biblioteka ułatwiająca DOM, zdarzenia i AJAX | `$("#menu").hide();` |
| React | biblioteka UI od Meta: komponenty + JSX | `function Licznik() { return <p>…</p>; }` |
| Angular | pełny framework od Google, w TypeScripcie | dekorator `@Component`, szablony z `{{ }}` |
| Vue | lekki framework progresywny | `v-if`, `v-for`, `{{ }}` w szablonie |
| Node.js | środowisko uruchomieniowe JS **poza** przeglądarką (serwer) | `require("fs")`, `npm install` |
| Bootstrap | biblioteka **CSS** (z dodatkami JS) — gotowe klasy | `class="btn btn-primary"` |

## jQuery

```html
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
    $(document).ready(function () {
        $("#przycisk").click(function () {
            $(".opis").toggle();                 // pokaż / ukryj wszystkie .opis
            $("#tytul").text("Nowy tytuł");
            $("p").css("color", "blue");
        });
    });
</script>
```

`$("selektor")` działa jak `document.querySelectorAll` i od razu pozwala wywołać metodę na wszystkich znalezionych elementach.

## React — idea

```javascript
function Licznik() {
    const [ile, setIle] = useState(0);          // stan komponentu
    return <button onClick={() => setIle(ile + 1)}>Kliknięto {ile} razy</button>;
}
```

Zmiana stanu → React sam odświeża widok (wirtualny DOM). Komponenty składa się jak klocki: `<Naglowek />`, `<Lista />`.

## Jak dołączyć bibliotekę

- **CDN** — znacznik `script` z adresem pliku na zewnętrznym serwerze (szybko, wymaga internetu);
- **plik lokalny** — pobrany do katalogu projektu (działa bez sieci, np. w pracowni egzaminacyjnej);
- **menedżer pakietów npm** — `npm install nazwa` (projekty budowane narzędziami, np. React).

## Wady i zalety

Zalety: mniej kodu, sprawdzone rozwiązania, zgodność z przeglądarkami. Wady: dodatkowy rozmiar strony, zależność od cudzego kodu (aktualizacje, luki), krzywa nauki. Proste zadanie — często wystarczy czysty JavaScript (tzw. vanilla JS).

## Na egzaminie

- Rozpoznaj zapis: `$(...)` to jQuery, JSX i `useState` — React, `@Component` — Angular.
- Node.js nie jest frameworkiem frontendowym — to JavaScript na serwerze.
- Bootstrap dotyczy przede wszystkim wyglądu (CSS), nie logiki.

## Sprawdź się

1. Czym różni się biblioteka od frameworka?
2. Co zrobi `$("#menu").hide();`?
3. Które z narzędzi uruchamia JavaScript poza przeglądarką?

**Odpowiedzi:** 1. Bibliotekę wywołujesz sam, gdy potrzebujesz; framework narzuca strukturę aplikacji i sam wywołuje twój kod. 2. Ukryje element o `id="menu"` (jQuery). 3. Node.js.$t0$),
  ($t0$js-devtools$t0$, $t0$**W skrócie:** narzędzia deweloperskie przeglądarki otwierasz klawiszem **F12** (lub Ctrl+Shift+I). Pozwalają podejrzeć i chwilowo zmienić HTML i CSS, czytać błędy skryptów w konsoli, zatrzymać kod w wybranym miejscu (breakpoint), obejrzeć ruch sieciowy i sprawdzić, jak strona wygląda na telefonie.

## Karty narzędzi

| Karta | Do czego |
|---|---|
| Elements / Elementy | drzewo DOM i style elementu; zmiany na żywo (nie zapisują się w pliku) |
| Console / Konsola | błędy i ostrzeżenia, wynik `console.log`, wpisywanie poleceń JS |
| Sources / Źródła | pliki skryptów, punkty przerwania, praca krok po kroku |
| Network / Sieć | żądania HTTP: adres, kod odpowiedzi (200, 404, 500), rozmiar, czas |
| Application / Aplikacja | ciasteczka, `localStorage`, `sessionStorage` |
| Lighthouse | raport: wydajność, dostępność, SEO |
| Tryb urządzenia (Ctrl+Shift+M) | podgląd strony na ekranach różnej szerokości (RWD) |

## Konsola

```javascript
console.log("wartość x:", x);    // zwykły komunikat
console.warn("uwaga");           // ostrzeżenie (żółte)
console.error("błąd!");          // błąd (czerwony)
console.table(lista);            // tablica obiektów jako tabela
```

Typowe błędy w konsoli:

| Komunikat | Przyczyna |
|---|---|
| `ReferenceError: x is not defined` | literówka w nazwie albo zmienna niezadeklarowana |
| `TypeError: Cannot set properties of null` | `getElementById` nie znalazł elementu (zły id lub skrypt przed HTML-em) |
| `TypeError: x is not a function` | wywołanie czegoś, co nie jest funkcją (np. literówka w nazwie metody) |
| `SyntaxError: Unexpected token` | brak nawiasu, przecinka lub cudzysłowu |
| `404 (Not Found)` w karcie Sieć | zła ścieżka do pliku (skrypt, obraz, arkusz CSS) |

## Debugowanie krok po kroku

1. W karcie Sources kliknij numer wiersza — ustawisz **breakpoint** (albo wpisz w kodzie `debugger;`).
2. Wykonaj akcję na stronie — skrypt zatrzyma się w tym miejscu.
3. Najedź na zmienne, żeby zobaczyć ich wartości, albo obserwuj je w panelu *Watch*.
4. Przyciski: *Step over* (następna linia), *Step into* (wejdź do funkcji), *Resume* (wznów).

## Inspekcja CSS

W karcie Elements widać, które reguły działają, a które są **przekreślone** (nadpisane przez silniejszą regułę), oraz model pudełkowy elementu z wartościami `margin`, `border`, `padding`.

## Na egzaminie

- Skrypt nie działa → najpierw konsola (F12): nazwa błędu i numer linii.
- `null` przy pobieraniu elementu: sprawdź id i to, czy skrypt jest na końcu `body`.
- Zły wygląd → Elements: czy reguła jest przekreślona albo w ogóle nie dotyczy elementu.

## Sprawdź się

1. Którym klawiszem otworzysz narzędzia deweloperskie?
2. W której karcie sprawdzisz, czy obraz nie zwrócił błędu 404?
3. Co oznacza przekreślona reguła w panelu stylów?

**Odpowiedzi:** 1. F12 (albo Ctrl+Shift+I). 2. W karcie Network (Sieć). 3. Regułę nadpisała inna o większej specyficzności lub zapisana później.$t0$),
  ($t0$js-dom$t0$, $t0$**W skrócie:** DOM (Document Object Model) to drzewo obiektów, które przeglądarka buduje z HTML-a. Skrypt **pobiera element do zmiennej** (`getElementById`, `querySelector`), czyta lub zmienia jego treść, styl i atrybuty, a **zdarzenia** (`onclick`, `addEventListener`) uruchamiają funkcję, gdy użytkownik coś zrobi.

## Pobieranie elementów

```javascript
const naglowek = document.getElementById("tytul");      // po id — jeden element (bez #!)
const pierwszy = document.querySelector(".produkt");    // pierwszy pasujący selektor CSS
const wszystkie = document.querySelectorAll(".produkt"); // wszystkie pasujące (lista)
const akapity = document.getElementsByTagName("p");      // po nazwie znacznika
const pozycje = document.getElementsByClassName("poz");  // po klasie
```

`getElementById("tytul")` — sama nazwa, a `querySelector("#tytul")` — selektor CSS z `#`. Gdy elementu nie ma, wynik to `null`.

![Rysunek: strona HTML jako drzewo elementów, w którym podświetla się to, co zwraca wybrane polecenie, na przykład querySelector](#wizualizacja-drzewo-dom)

## Zmiana treści, stylu i atrybutów

```javascript
naglowek.innerHTML = "Nowy <em>tytuł</em>";   // treść z interpretacją znaczników
naglowek.textContent = "Zwykły tekst";         // sam tekst (bezpieczniejsze dla danych użytkownika)

naglowek.style.color = "red";
naglowek.style.backgroundColor = "yellow";    // w JS: camelCase zamiast background-color
naglowek.style.display = "none";              // ukrycie elementu

naglowek.classList.add("aktywny");
naglowek.classList.remove("aktywny");
naglowek.classList.toggle("ciemny");          // dodaj, a jeśli jest — usuń

const obraz = document.getElementById("foto");
obraz.src = "kot2.jpg";
obraz.setAttribute("alt", "Drugi kot");
```

## Tworzenie i usuwanie elementów

```javascript
const li = document.createElement("li");
li.textContent = "Nowe zadanie";
document.getElementById("lista").appendChild(li);   // dopisanie na końcu listy
li.remove();                                         // usunięcie
```

## Zdarzenia

Sposób 1 — atrybut w HTML-u (spotykany w arkuszach CKE):

```html
<button onclick="policz()">Oblicz</button>
<p id="wynik"></p>

<script>
    function policz() {
        const a = Number(document.getElementById("a").value);
        const b = Number(document.getElementById("b").value);
        document.getElementById("wynik").innerHTML = "Suma: " + (a + b);
    }
</script>
```

Sposób 2 — w samym skrypcie:

```javascript
const przycisk = document.getElementById("oblicz");
przycisk.addEventListener("click", policz);   // bez nawiasów — przekazujemy funkcję, nie wynik
// albo: przycisk.onclick = policz;
```

| Zdarzenie | Kiedy |
|---|---|
| `click` | kliknięcie |
| `input` | każda zmiana treści pola |
| `change` | zmiana wartości po opuszczeniu pola / wyborze z listy |
| `submit` | wysłanie formularza |
| `mouseover`, `mouseout` | najechanie i zjechanie myszą |
| `keydown` | wciśnięcie klawisza |
| `load` / `DOMContentLoaded` | strona wczytana |

Skrypt na końcu `body` (albo z atrybutem `defer`) — wtedy elementy już istnieją, gdy kod je pobiera.

## Na egzaminie

- Wartość pola: `document.getElementById("id").value` — to **napis**.
- Wynik na stronie: `innerHTML` (lub `textContent`) wybranego elementu.
- Przycisk: `onclick="nazwaFunkcji()"` w HTML-u albo `addEventListener("click", nazwaFunkcji)`.
- Zmiana stylu: `element.style.właściwość` w zapisie camelCase.

## Sprawdź się

1. Jak pobrać do zmiennej element z `id="cena"`?
2. Dlaczego w `addEventListener("click", policz)` nie piszemy `policz()`?
3. Czym różni się `innerHTML` od `textContent`?

**Odpowiedzi:** 1. `const cena = document.getElementById("cena");` (lub `document.querySelector("#cena")`). 2. Z nawiasami funkcja wykonałaby się od razu, a do zdarzenia trafiłby jej wynik zamiast samej funkcji. 3. `innerHTML` interpretuje znaczniki HTML, `textContent` wstawia czysty tekst.$t0$),
  ($t0$js-formularze$t0$, $t0$**W skrócie:** walidacja po stronie klienta sprawdza dane, zanim formularz trafi na serwer — szybciej informuje użytkownika o błędzie. Masz dwa narzędzia: atrybuty HTML5 (`required`, `min`, `pattern`…) i własny skrypt na zdarzeniu `submit`. **Nie zastępuje walidacji na serwerze** — użytkownik może wyłączyć JavaScript albo wysłać żądanie z pominięciem strony.

## Walidacja atrybutami HTML5

```html
<form>
    <input type="text" name="login" required minlength="3" maxlength="20">
    <input type="email" name="email" required>
    <input type="number" name="wiek" min="13" max="120">
    <input type="text" name="kod" pattern="[0-9]{2}-[0-9]{3}" title="Format: 00-000">
    <button>Wyślij</button>
</form>
```

| Atrybut | Sprawdza |
|---|---|
| `required` | pole nie może być puste |
| `minlength`, `maxlength` | długość tekstu |
| `min`, `max`, `step` | zakres liczby lub daty |
| `type="email"`, `"url"` | format adresu |
| `pattern` | zgodność z wyrażeniem regularnym |

## Walidacja skryptem

```html
<form id="rejestracja">
    <input type="password" id="haslo">
    <input type="password" id="haslo2">
    <p id="blad"></p>
    <button type="submit">Załóż konto</button>
</form>

<script>
    const formularz = document.getElementById("rejestracja");
    formularz.addEventListener("submit", function (e) {
        const h1 = document.getElementById("haslo").value;
        const h2 = document.getElementById("haslo2").value;
        if (h1.length < 8) {
            e.preventDefault();                       // zatrzymaj wysyłkę
            document.getElementById("blad").textContent = "Hasło musi mieć co najmniej 8 znaków";
        } else if (h1 !== h2) {
            e.preventDefault();
            document.getElementById("blad").textContent = "Hasła nie są takie same";
        }
    });
</script>
```

`e.preventDefault()` blokuje domyślne działanie zdarzenia — tu wysłanie formularza.

## Odczyt różnych pól

```javascript
document.getElementById("imie").value          // pole tekstowe — napis
Number(document.getElementById("ile").value)   // liczba z pola
document.getElementById("zgoda").checked       // checkbox — true / false
document.querySelector('input[name="plec"]:checked')?.value   // zaznaczone radio
document.getElementById("klasa").value         // wybrana opcja select
```

Sprawdzenia pustego pola: `if (imie.trim() === "")`. Sprawdzenie liczby: `if (isNaN(wiek) || wiek <= 0)`.

## Wyrażenia regularne — podstawy

```javascript
/^[0-9]{9}$/.test("123456789")    // true — dokładnie 9 cyfr
/^[A-ZĄĆĘŁŃÓŚŹŻ]/.test("Ola")     // true — zaczyna się wielką literą
```

`^` — początek, `$` — koniec, `[0-9]` — cyfra, `{9}` — dokładnie 9 razy, `+` — co najmniej raz.

## Na egzaminie

- Komunikat o błędzie wypisuj w elemencie strony (`innerHTML`/`textContent`), chyba że arkusz każe użyć `alert`.
- Wartości z pól to napisy — porównując liczby, zamień je przez `Number()`.
- Pole wymagane bez skryptu: atrybut `required`.

## Sprawdź się

1. Która metoda zatrzymuje wysłanie formularza?
2. Jak sprawdzić, czy checkbox `zgoda` jest zaznaczony?
3. Dlaczego walidacja w JavaScripcie nie wystarcza?

**Odpowiedzi:** 1. `e.preventDefault()` w obsłudze zdarzenia `submit`. 2. `document.getElementById("zgoda").checked` — zwraca `true` lub `false`. 3. Można ją ominąć (wyłączony JS, ręcznie wysłane żądanie), więc serwer musi sprawdzić dane jeszcze raz.$t0$),
  ($t0$js-podstawy$t0$, $t0$**W skrócie:** JavaScript działa w przeglądarce i ożywia stronę. Zmienne deklarujesz przez `let` (można zmieniać) lub `const` (stała), dawniej `var`. Typy są dynamiczne — zmienna może przechować liczbę, napis, wartość logiczną, tablicę, obiekt. Uwaga na `+`: z napisem **skleja**, a `==` porównuje z konwersją typów (bezpieczniej `===`).

## Podłączenie skryptu

```html
<script src="skrypt.js"></script>          <!-- zwykle na końcu body -->
<script>
    console.log("Witaj");                  // komunikat w konsoli (F12)
</script>
```

## Zmienne

```javascript
let wiek = 17;            // zmienna — można przypisać nową wartość
const PI = 3.14;          // stała — ponowne przypisanie to błąd
var stara = 1;            // stary sposób (zasięg funkcji, unikaj)

wiek = 18;                // ok
// PI = 3;                // TypeError: Assignment to constant variable
```

## Typy danych

| Typ | Przykład | `typeof` |
|---|---|---|
| liczba | `5`, `3.14`, `NaN` | `"number"` |
| napis | `"Ala"`, `'kot'`, `` `Wiek: ${wiek}` `` | `"string"` |
| logiczny | `true`, `false` | `"boolean"` |
| niezdefiniowany | zmienna bez wartości | `"undefined"` |
| pusty | `null` | `"object"` (historyczny błąd języka) |
| tablica, obiekt | `[1, 2]`, `{ imie: "Ola" }` | `"object"` |
| funkcja | `function () {}` | `"function"` |

## Operatory i pułapki

```javascript
"5" + 3        // "53"  — plus z napisem skleja
"5" - 3        // 2     — minus zamienia napis na liczbę
"5" * "2"      // 10
5 / 2          // 2.5   — w JS nie ma dzielenia całkowitego
7 % 3          // 1     — reszta z dzielenia
Math.floor(5 / 2)   // 2

5 == "5"       // true  — porównanie z konwersją typu
5 === "5"      // false — porównanie wartości I typu
```

Operatory logiczne: `&&` (i), `||` (lub), `!` (nie). Inkrementacja: `i++`, `i--`. Skrócone przypisanie: `+=`, `-=`, `*=`.

## Konwersje

```javascript
Number("12")      // 12
parseInt("12px")  // 12   — czyta liczbę z początku napisu
parseFloat("2.5") // 2.5
String(12)        // "12"
Number("abc")     // NaN — „nie liczba”; sprawdzenie: isNaN(x)
```

Wartość z pola formularza (`.value`) jest **zawsze napisem** — przed dodawaniem zamień ją na liczbę.

## Wypisywanie

`console.log(x)` — konsola, `alert("…")` — okno komunikatu, `document.write("…")` — dopisanie do dokumentu (przestarzałe), `element.innerHTML = "…"` — wstawienie treści do elementu strony.

## Na egzaminie

- Liczby z pól formularza: `Number(...)` lub `parseInt(...)`, inaczej `"2" + "3"` da `"23"`.
- `===` zamiast `==`.
- Szablon napisu: odwrócone apostrofy i `${zmienna}`.

## Sprawdź się

1. Jaki wynik da `"10" + 5`, a jaki `"10" - 5`?
2. Czym różni się `let` od `const`?
3. Ile wynosi `5 === "5"`?

**Odpowiedzi:** 1. `"105"` i `5`. 2. Zmiennej `let` można przypisać nową wartość, `const` — nie. 3. `false`, bo typy są różne (liczba i napis).$t0$),
  ($t0$js-sterowanie$t0$, $t0$**W skrócie:** instrukcja `if … else` wybiera drogę według warunku, `switch` — według wartości. Pętle `for`, `while` i `do … while` powtarzają kod. Funkcja to nazwany fragment kodu z parametrami, który może zwrócić wynik przez `return`.

## Warunki

```javascript
let ocena = 4;

if (ocena >= 5) {
    console.log("bardzo dobry");
} else if (ocena >= 3) {
    console.log("dostateczny lub dobry");
} else {
    console.log("popraw");
}

let tekst = ocena >= 2 ? "zdane" : "niezdane";   // operator warunkowy (trójargumentowy)
```

## Switch

```javascript
switch (dzien) {
    case 6:
    case 7:
        console.log("weekend");
        break;              // bez break wykonanie „przelatuje” do kolejnego case
    default:
        console.log("dzień roboczy");
}
```

## Pętle

```javascript
for (let i = 1; i <= 5; i++) {     // 1, 2, 3, 4, 5
    console.log(i);
}

let n = 10;
while (n > 0) {                    // warunek sprawdzany PRZED obrotem
    n -= 3;
}

do {
    // wykona się co najmniej raz — warunek sprawdzany PO obrocie
} while (false);

for (const owoc of ["jabłko", "gruszka"]) {   // po elementach tablicy
    console.log(owoc);
}
```

`break` kończy pętlę, `continue` przeskakuje do następnego obrotu.

## Funkcje

```javascript
function pole(a, b) {           // deklaracja z parametrami
    return a * b;               // return kończy funkcję i oddaje wynik
}
let wynik = pole(3, 4);         // wywołanie z argumentami → 12

const poleKola = (r) => Math.PI * r * r;   // funkcja strzałkowa

function powitaj(imie = "gościu") {        // parametr z wartością domyślną
    console.log("Cześć, " + imie);
}
```

Funkcja bez `return` zwraca `undefined`. Zmienne `let` i `const` zadeklarowane w funkcji są widoczne tylko w niej (zasięg lokalny).

## Przydatne z obiektu Math

`Math.round(2.5)` → 3, `Math.floor(2.9)` → 2, `Math.ceil(2.1)` → 3, `Math.max(3, 7)` → 7, `Math.random()` → liczba z [0, 1), `Math.floor(Math.random() * 6) + 1` → rzut kostką 1–6.

## Na egzaminie

- Arkusz opisuje funkcję słowami („po kliknięciu przycisku oblicz …”) — zwykle: pobierz wartości z pól, policz w funkcji, wypisz wynik.
- Pętla `for` z licznikiem do sumowania, zliczania i generowania elementów listy.
- Pamiętaj o `break` w każdym `case`.

## Sprawdź się

1. Ile razy wykona się pętla `for (let i = 0; i < 5; i++)`?
2. Czym różni się `while` od `do … while`?
3. Co zwróci funkcja bez instrukcji `return`?

**Odpowiedzi:** 1. 5 razy (i = 0…4). 2. `do … while` wykona ciało co najmniej raz, bo sprawdza warunek po obrocie. 3. `undefined`.$t0$),
  ($t0$js-tablice-obiekty$t0$, $t0$**W skrócie:** tablica to uporządkowana lista wartości numerowana **od 0**, a obiekt — zestaw par `klucz: wartość`. Tablice mają wbudowane metody do dodawania, usuwania, przeszukiwania i przekształcania elementów.

## Tablice

```javascript
let oceny = [5, 3, 4];

oceny[0]          // 5 — pierwszy element
oceny.length      // 3
oceny[oceny.length - 1]   // 4 — ostatni element

oceny.push(6);    // dodaj na końcu     → [5, 3, 4, 6]
oceny.pop();      // usuń z końca       → [5, 3, 4]
oceny.unshift(2); // dodaj na początku  → [2, 5, 3, 4]
oceny.shift();    // usuń z początku    → [5, 3, 4]
```

| Metoda | Co robi |
|---|---|
| `indexOf(x)` | indeks elementu albo −1, gdy go nie ma |
| `includes(x)` | `true` / `false` — czy element jest |
| `join(", ")` | łączy elementy w napis |
| `slice(1, 3)` | kopia fragmentu (indeksy 1 i 2), tablica bez zmian |
| `splice(1, 2)` | **usuwa** 2 elementy od indeksu 1 (zmienia tablicę) |
| `sort()` | sortuje **jak napisy** — liczby: `sort((a, b) => a - b)` |
| `reverse()` | odwraca kolejność |

## Przechodzenie i przekształcanie

```javascript
for (let i = 0; i < oceny.length; i++) { console.log(oceny[i]); }
oceny.forEach((o) => console.log(o));

const podwojone = oceny.map((o) => o * 2);        // nowa tablica: [10, 6, 8]
const dobre     = oceny.filter((o) => o >= 4);    // [5, 4]
const suma      = oceny.reduce((s, o) => s + o, 0); // 12
```

Pułapka: `[10, 9, 1].sort()` daje `[1, 10, 9]`, bo porównuje napisy „1”, „10”, „9”.

## Obiekty

```javascript
const uczen = {
    imie: "Ola",
    klasa: "2a",
    oceny: [5, 4],
    przedstaw() {                       // metoda obiektu
        return this.imie + " z " + this.klasa;
    },
};

uczen.imie            // "Ola" — zapis z kropką
uczen["klasa"]        // "2a"  — zapis z nawiasami (gdy klucz jest w zmiennej)
uczen.wiek = 16;      // dodanie nowej właściwości
uczen.przedstaw();    // "Ola z 2a"

for (const klucz in uczen) { console.log(klucz); }   // po kluczach obiektu
```

Tablica obiektów to typowe dane z serwera:

```javascript
const lista = [{ imie: "Ala", wiek: 17 }, { imie: "Jan", wiek: 18 }];
const pelnoletni = lista.filter((u) => u.wiek >= 18);
```

## JSON

`JSON.stringify(obiekt)` — obiekt → tekst (np. do `localStorage`), `JSON.parse(tekst)` — tekst → obiekt.

## Na egzaminie

- Indeksy od 0: ostatni element to `t[t.length - 1]`.
- `push` dodaje na końcu, `pop` usuwa z końca.
- Sortowanie liczb wymaga funkcji porównującej `(a, b) => a - b`.

## Sprawdź się

1. Jaki indeks ma trzeci element tablicy?
2. Co zwróci `[3, 1, 2].indexOf(5)`?
3. Jak odczytać wartość klucza `imie` z obiektu `osoba`?

**Odpowiedzi:** 1. 2. 2. −1 (brak elementu). 3. `osoba.imie` lub `osoba["imie"]`.$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;

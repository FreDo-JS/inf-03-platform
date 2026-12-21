**W skrócie:** reguła CSS to selektor i blok deklaracji `właściwość: wartość;`. Gdy kilka reguł dotyczy tego samego elementu, wygrywa ta o **większej specyficzności**, a przy remisie — **późniejsza**. Część właściwości (kolor, czcionka) jest **dziedziczona** przez dzieci. Każdy element to pudełko: treść, `padding`, `border`, `margin`.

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

**Odpowiedzi:** 1. `#baner`. 2. Niebieski — klasa ma większą specyficzność niż znacznik. 3. 100 + 10 + 4 = 114 px.

**W skrócie:** RWD (Responsive Web Design) to strona, która dopasowuje się do szerokości ekranu: telefonu, tabletu i komputera. Potrzebne są trzy rzeczy: znacznik `meta viewport`, elastyczne jednostki (%, `fr`, `rem`, `vw`) i **media queries** — reguły CSS działające tylko przy określonej szerokości okna.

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

**Odpowiedzi:** 1. Każe przeglądarce w telefonie użyć prawdziwej szerokości ekranu zamiast udawać szeroki monitor. 2. `@media (max-width: 480px) { … }`. 3. `max-width: 100%; height: auto;`.

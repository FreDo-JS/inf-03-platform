**W skrócie:** dokument HTML5 zaczyna się od `<!DOCTYPE html>`, ma element `html` z atrybutem `lang`, a w nim `head` (informacje o stronie) i `body` (to, co widać). Znaczniki semantyczne mówią, **czym** jest fragment strony (nagłówek, nawigacja, artykuł), a nie jak wygląda — wygląd to zadanie CSS.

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

**Odpowiedzi:** 1. `nav`. 2. `strong` oznacza, że tekst jest ważny (znaczenie), a `b` tylko pogrubia (wygląd). 3. W znaczniku `title` w sekcji `head`.

**W skrócie:** obraz wstawia się znacznikiem `img` z obowiązkowymi atrybutami `src` (ścieżka) i `alt` (tekst alternatywny). Dźwięk i film — znacznikami `audio` i `video`. Grafikę na stronę przygotowuje się w odpowiednim formacie i rozmiarze, bo ciężkie pliki spowalniają wczytywanie.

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

**Odpowiedzi:** 1. To tekst alternatywny: odczytuje go czytnik ekranu, wyświetla się, gdy obraz się nie wczyta. 2. `video` z atrybutem `controls`. 3. PNG lub SVG (albo WebP) — JPG nie ma przezroczystości.

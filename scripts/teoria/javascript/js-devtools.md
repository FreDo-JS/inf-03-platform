**W skrócie:** narzędzia deweloperskie przeglądarki otwierasz klawiszem **F12** (lub Ctrl+Shift+I). Pozwalają podejrzeć i chwilowo zmienić HTML i CSS, czytać błędy skryptów w konsoli, zatrzymać kod w wybranym miejscu (breakpoint), obejrzeć ruch sieciowy i sprawdzić, jak strona wygląda na telefonie.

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

**Odpowiedzi:** 1. F12 (albo Ctrl+Shift+I). 2. W karcie Network (Sieć). 3. Regułę nadpisała inna o większej specyficzności lub zapisana później.

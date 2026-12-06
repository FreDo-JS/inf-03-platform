**W skrócie:** JavaScript działa w przeglądarce i ożywia stronę. Zmienne deklarujesz przez `let` (można zmieniać) lub `const` (stała), dawniej `var`. Typy są dynamiczne — zmienna może przechować liczbę, napis, wartość logiczną, tablicę, obiekt. Uwaga na `+`: z napisem **skleja**, a `==` porównuje z konwersją typów (bezpieczniej `===`).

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

**Odpowiedzi:** 1. `"105"` i `5`. 2. Zmiennej `let` można przypisać nową wartość, `const` — nie. 3. `false`, bo typy są różne (liczba i napis).

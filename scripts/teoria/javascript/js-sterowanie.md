**W skrócie:** instrukcja `if … else` wybiera drogę według warunku, `switch` — według wartości. Pętle `for`, `while` i `do … while` powtarzają kod. Funkcja to nazwany fragment kodu z parametrami, który może zwrócić wynik przez `return`.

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

**Odpowiedzi:** 1. 5 razy (i = 0…4). 2. `do … while` wykona ciało co najmniej raz, bo sprawdza warunek po obrocie. 3. `undefined`.

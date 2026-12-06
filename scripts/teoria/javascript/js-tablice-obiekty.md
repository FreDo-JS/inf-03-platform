**W skrócie:** tablica to uporządkowana lista wartości numerowana **od 0**, a obiekt — zestaw par `klucz: wartość`. Tablice mają wbudowane metody do dodawania, usuwania, przeszukiwania i przekształcania elementów.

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

**Odpowiedzi:** 1. 2. 2. −1 (brak elementu). 3. `osoba.imie` lub `osoba["imie"]`.

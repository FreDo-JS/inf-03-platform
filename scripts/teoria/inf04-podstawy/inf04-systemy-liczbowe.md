**W skrócie:** system pozycyjny o podstawie *p* zapisuje liczbę cyframi od 0 do *p*−1, a każda pozycja ma wagę *p*ⁿ. Komputer liczy w **dwójkowym (BIN, p=2)**, a programista często używa **szesnastkowego (HEX, p=16)**, bo jedna cyfra HEX to dokładnie **4 bity**, oraz **ósemkowego (OCT, p=8)** — jedna cyfra to **3 bity**. Na egzaminie trzeba sprawnie zamieniać liczby między tymi systemami i wykonywać proste działania na liczbach binarnych.

## Systemy w skrócie

| System | Podstawa | Cyfry | Zapis w kodzie (C#, C++, Java, JS) |
|---|---|---|---|
| dziesiętny (DEC) | 10 | 0–9 | `255` |
| dwójkowy (BIN) | 2 | 0, 1 | `0b11111111` |
| ósemkowy (OCT) | 8 | 0–7 | `0377` w C/C++ i Javie, `0o377` w JS |
| szesnastkowy (HEX) | 16 | 0–9, A–F | `0xFF` |

W zadaniach zapisuje się podstawę w indeksie: 1011₂, 17₈, 2F₁₆, 47₁₀ — albo z literą: `1011b`, `2Fh`.

## Wartości cyfr szesnastkowych

| HEX | DEC | BIN | | HEX | DEC | BIN |
|---|---|---|---|---|---|---|
| 0 | 0 | 0000 | | 8 | 8 | 1000 |
| 1 | 1 | 0001 | | 9 | 9 | 1001 |
| 2 | 2 | 0010 | | A | 10 | 1010 |
| 3 | 3 | 0011 | | B | 11 | 1011 |
| 4 | 4 | 0100 | | C | 12 | 1100 |
| 5 | 5 | 0101 | | D | 13 | 1101 |
| 6 | 6 | 0110 | | E | 14 | 1110 |
| 7 | 7 | 0111 | | F | 15 | 1111 |

Warto znać na pamięć potęgi dwójki: 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024.

## Zamiana na dziesiętny — suma wag

Każdą cyfrę mnożymy przez podstawę podniesioną do numeru pozycji (licząc od 0 z prawej):

- 101101₂ = 1·32 + 0·16 + 1·8 + 1·4 + 0·2 + 1·1 = **45**
- 2F₁₆ = 2·16 + 15·1 = **47**
- 175₈ = 1·64 + 7·8 + 5·1 = **125**

## Zamiana z dziesiętnego — dzielenie z resztą

Dzielimy liczbę przez podstawę, zapisujemy reszty, a wynik czytamy **od ostatniej reszty do pierwszej** (od dołu do góry).

45 → BIN:

| Dzielenie | Wynik | Reszta |
|---|---|---|
| 45 : 2 | 22 | 1 |
| 22 : 2 | 11 | 0 |
| 11 : 2 | 5 | 1 |
| 5 : 2 | 2 | 1 |
| 2 : 2 | 1 | 0 |
| 1 : 2 | 0 | 1 |

Odczyt od dołu: **101101₂**.

Szybsza metoda dla BIN: odejmuj największe mieszczące się potęgi dwójki. 45 = 32 + 8 + 4 + 1 → bity na pozycjach 5, 3, 2, 0 → 101101.

## BIN ↔ HEX i BIN ↔ OCT — grupowanie bitów

Nie trzeba przechodzić przez dziesiętny:

- **BIN → HEX**: dziel bity na grupy **po 4 od prawej**, każdą grupę zamień na cyfrę HEX.
  1011 0110₂ → B6₁₆
- **HEX → BIN**: każdą cyfrę HEX rozpisz na 4 bity. 3E₁₆ → 0011 1110₂
- **BIN → OCT**: grupy **po 3 bity od prawej**. 101 101₂ → 55₈
- **OCT → HEX**: przez dwójkowy: 755₈ → 111 101 101 → 1 1110 1101 → 1ED₁₆

## Działania na liczbach binarnych

**Dodawanie**: 0+0=0, 0+1=1, 1+1=10 (0 i przeniesienie 1), 1+1+1=11.

```text
   1011   (11)
 + 0110   ( 6)
 ------
  10001   (17)
```

**Odejmowanie**: 0−1 wymaga pożyczki z wyższej pozycji (10−1=1).

**Mnożenie**: jak pisemne dziesiętne, tylko łatwiejsze — mnożymy przez 0 lub 1 i dodajemy przesunięte wiersze. Mnożenie przez 2 to **przesunięcie bitów w lewo** (`x << 1`), dzielenie całkowite przez 2 — w prawo (`x >> 1`).

## Liczby ujemne — kod U2

Komputery zapisują liczby całkowite ze znakiem w **kodzie uzupełnień do dwóch (U2)**. Najstarszy bit ma wagę **ujemną**: w 8 bitach to −128.

Jak zapisać −5 w 8 bitach:
1. 5 = 0000 0101
2. odwróć bity (negacja): 1111 1010
3. dodaj 1: **1111 1011**

Zakres liczby *n*-bitowej w U2: od −2ⁿ⁻¹ do 2ⁿ⁻¹−1. Dla 8 bitów: −128…127, dla `int` (32 bity): ok. −2,1 mld…2,1 mld. Przekroczenie zakresu to **przepełnienie** (overflow) — np. 127 + 1 w typie `sbyte` daje −128.

## Jednostki informacji

| Jednostka | Wielkość |
|---|---|
| bit (b) | 0 lub 1 |
| bajt (B) | 8 bitów |
| kilobajt (kB) | 1000 B (SI); KiB = 1024 B |
| megabajt (MB) | 1000 kB; MiB = 1024 KiB |
| gigabajt (GB) | 1000 MB; GiB = 1024 MiB |

Bajt przechowuje 256 wartości (0–255 bez znaku), czyli dokładnie **dwie cyfry HEX** (00–FF).

## Konwersje w kodzie

```csharp
// C#
int n = Convert.ToInt32("101101", 2);     // 45
string bin = Convert.ToString(45, 2);     // "101101"
string hex = 45.ToString("X");            // "2D"
int z = Convert.ToInt32("2D", 16);        // 45
```

```javascript
// JavaScript
parseInt("101101", 2);   // 45
(45).toString(2);        // "101101"
(45).toString(16);       // "2d"
```

Na egzaminie praktycznym bywa zadanie „napisz własną funkcję konwersji” — wtedy implementuje się algorytm dzielenia z resztą w pętli, bez gotowych metod.

```csharp
static string NaSystem(int liczba, int podstawa)
{
    const string cyfry = "0123456789ABCDEF";
    if (liczba == 0) return "0";
    string wynik = "";
    while (liczba > 0)
    {
        wynik = cyfry[liczba % podstawa] + wynik;  // reszta na początek
        liczba /= podstawa;
    }
    return wynik;
}
```

## Na egzaminie

- Jedna cyfra HEX = 4 bity, jedna cyfra OCT = 3 bity.
- Zamiana DEC → inny system: dzielenie z resztą, odczyt reszt **od końca**.
- FF₁₆ = 255₁₀ = 1111 1111₂.
- Liczby ujemne: kod U2 (negacja bitów + 1).

## Sprawdź się

1. Zamień 1101 0111₂ na system szesnastkowy i dziesiętny.
2. Zamień 100₁₀ na system dwójkowy.
3. Ile wynosi 1F₁₆ + 1₁₆ w systemie dziesiętnym?
4. Zapisz liczbę 63₈ w systemie dwójkowym.
5. Jak w kodzie U2 (8 bitów) wygląda liczba −1?

**Odpowiedzi:** 1. D7₁₆ = 215₁₀. 2. 1100100₂ (64 + 32 + 4). 3. 20₁₆ = 32₁₀. 4. 110 011₂ (6 → 110, 3 → 011). 5. 1111 1111.

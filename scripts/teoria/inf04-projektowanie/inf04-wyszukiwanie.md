**W skrócie:** **wyszukiwanie liniowe** sprawdza elementy po kolei od początku — działa na **dowolnych** danych, ale w najgorszym razie wykonuje **n** porównań (O(n)). **Wyszukiwanie binarne** działa tylko na danych **posortowanych**: porównuje szukaną wartość ze **środkowym** elementem i odrzuca połowę zakresu, więc potrzebuje najwyżej ok. **log₂ n** kroków (O(log n)). Dla miliona elementów to 20 porównań zamiast miliona.

## Wyszukiwanie liniowe (sekwencyjne)

```csharp
static int Liniowe(int[] t, int szukana)
{
    for (int i = 0; i < t.Length; i++)
        if (t[i] == szukana) return i;   // indeks pierwszego wystąpienia
    return -1;                            // brak
}
```

| Przypadek | Liczba porównań |
|---|---|
| najlepszy (element pierwszy) | 1 |
| najgorszy (ostatni lub brak) | n |
| średni | ok. n/2 |

### Wyszukiwanie z wartownikiem

Dopisujemy szukaną wartość na koniec tablicy (**wartownik**), dzięki czemu w pętli nie trzeba sprawdzać warunku końca tablicy — jedno porównanie mniej na krok. Jeśli znaleziony indeks to pozycja wartownika — elementu nie ma.

```csharp
static int ZWartownikiem(int[] dane, int szukana)
{
    int[] t = new int[dane.Length + 1];
    dane.CopyTo(t, 0);
    t[^1] = szukana;                      // wartownik
    int i = 0;
    while (t[i] != szukana) i++;
    return i < dane.Length ? i : -1;
}
```

### Odmiany liniowego

- **wszystkie wystąpienia** — zamiast `return` zapisujemy indeksy do listy,
- **minimum / maksimum** — zapamiętujemy najlepszą dotychczas wartość,
- **zliczanie** — licznik zwiększany przy każdym trafieniu.

## Wyszukiwanie binarne (połówkowe)

Warunek: **tablica posortowana**.

1. Ustaw `lewy = 0`, `prawy = n − 1`.
2. Dopóki `lewy <= prawy`: wylicz `srodek`.
3. Jeśli `t[srodek] == szukana` — znaleziono.
4. Jeśli `t[srodek]` jest mniejsze od szukanej — szukaj w prawej połowie (`lewy = srodek + 1`), w przeciwnym razie w lewej (`prawy = srodek − 1`).
5. Gdy zakres pusty — brak elementu.

```csharp
static int Binarne(int[] t, int szukana)
{
    int lewy = 0, prawy = t.Length - 1;
    while (lewy <= prawy)
    {
        int srodek = lewy + (prawy - lewy) / 2;   // bez przepełnienia
        if (t[srodek] == szukana) return srodek;
        if (t[srodek] < szukana) lewy = srodek + 1;
        else prawy = srodek - 1;
    }
    return -1;
}
```

`lewy + (prawy - lewy) / 2` zamiast `(lewy + prawy) / 2` — przy bardzo dużych indeksach suma mogłaby przekroczyć zakres `int`.

### Przykład

Szukamy 23 w [2, 5, 8, 12, 16, 23, 38, 56, 72, 91]:

| Krok | lewy | prawy | środek | t[środek] | Decyzja |
|---|---|---|---|---|---|
| 1 | 0 | 9 | 4 | 16 | 23 większe → w prawo |
| 2 | 5 | 9 | 7 | 56 | 23 mniejsze → w lewo |
| 3 | 5 | 6 | 5 | 23 | **znaleziono, indeks 5** |

![Animacja: w każdym kroku wyszukiwania binarnego odpada połowa tablicy, a znaczniki lewy i prawy zbliżają się do szukanej liczby](#wizualizacja-wyszukiwanie-binarne-10)

### Wersja rekurencyjna

```csharp
static int BinarneRek(int[] t, int x, int lewy, int prawy)
{
    if (lewy > prawy) return -1;
    int s = lewy + (prawy - lewy) / 2;
    if (t[s] == x) return s;
    return t[s] < x ? BinarneRek(t, x, s + 1, prawy)
                    : BinarneRek(t, x, lewy, s - 1);
}
```

### Ile kroków?

| Liczba elementów | Maks. porównań liniowo | Maks. porównań binarnie |
|---|---|---|
| 16 | 16 | 5 |
| 1 000 | 1 000 | 10 |
| 1 000 000 | 1 000 000 | 20 |
| 1 000 000 000 | 1 000 000 000 | 30 |

Opłaca się, gdy wyszukujemy **wiele razy** w tych samych danych — jednorazowe posortowanie (O(n log n)) zwraca się przy kolejnych wyszukiwaniach.

## Inne algorytmy wyszukiwania (pojawiają się w podstawie)

| Algorytm | Idea | Złożoność | Wymaganie |
|---|---|---|---|
| **skokowe** (jump search) | skacz co √n elementów, potem liniowo w ostatnim bloku | O(√n) | posortowane |
| **trójkowe** (ternary search) | dziel zakres na **trzy** części dwoma punktami | O(log₃ n) | posortowane |
| **wykładnicze** (exponential search) | sprawdzaj indeksy 1, 2, 4, 8… aż przekroczysz wartość, potem binarne w ostatnim przedziale | O(log n) | posortowane, przydatne dla bardzo dużych lub „nieskończonych” danych |
| **interpolacyjne** | zgaduj pozycję proporcjonalnie do wartości (jak w książce telefonicznej) | średnio O(log log n) | posortowane, równomierny rozkład |
| **haszowanie** | wylicz pozycję z klucza funkcją skrótu | średnio **O(1)** | tablica haszująca (`Dictionary`, `HashSet`) |

## Gotowe metody

```csharp
int i = Array.IndexOf(tab, 7);          // liniowe
bool jest = lista.Contains(7);          // liniowe
int j = Array.BinarySearch(posort, 7);  // binarne — tablica MUSI być posortowana
var pierwszy = lista.Find(x => x > 10); // pierwszy spełniający warunek
```

`Array.BinarySearch` na nieposortowanej tablicy zwraca wynik bez sensu, ale **nie zgłasza błędu** — częsta pułapka.

## Na egzaminie

- Liniowe: dowolne dane, O(n).
- Binarne: tylko **posortowane** dane, O(log n), co krok połowa zakresu odpada.
- Pętla binarnego: `while (lewy <= prawy)`, aktualizacja `srodek ± 1`.
- Wartownik usuwa sprawdzanie końca tablicy w pętli.

## Sprawdź się

1. Ile maksymalnie porównań wykona wyszukiwanie binarne w tablicy 1024-elementowej?
2. Dlaczego nie można użyć wyszukiwania binarnego na tablicy [7, 2, 9, 4]?
3. Jaki będzie indeks środka w pierwszym kroku dla tablicy 9-elementowej (indeksy 0–8)?
4. Czym jest wartownik w wyszukiwaniu liniowym?
5. Co się stanie, gdy w pętli binarnego zapiszesz `lewy = srodek` zamiast `lewy = srodek + 1`?

**Odpowiedzi:** 1. 11 (log₂ 1024 = 10, plus ostatnie porównanie potwierdzające brak). 2. Bo nie jest posortowana — odrzucanie połowy zakresu nie miałoby podstaw. 3. 4. 4. Szukana wartość dopisana na końcu tablicy, która gwarantuje zatrzymanie pętli bez sprawdzania granicy. 5. Pętla może się zapętlić, bo zakres przestanie się zmniejszać (np. gdy lewy i prawy sąsiadują).

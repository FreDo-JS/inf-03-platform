**W skrócie:** **złożoność obliczeniowa** opisuje, jak rośnie czas działania (**złożoność czasowa**) albo zużycie pamięci (**złożoność pamięciowa**) algorytmu, gdy rośnie rozmiar danych *n*. **Notacja dużego O** podaje górne ograniczenie tego wzrostu, pomijając stałe i składniki mniej istotne: algorytm wykonujący 3n² + 5n + 2 operacji ma złożoność **O(n²)**. Dzięki temu można porównać algorytmy niezależnie od szybkości komputera.

## Najważniejsze klasy złożoności

| Notacja | Nazwa | Przykład | n = 1 000 → ok. operacji |
|---|---|---|---|
| **O(1)** | stała | dostęp do `t[i]`, push/pop na stosie, odczyt z `Dictionary` | 1 |
| **O(log n)** | logarytmiczna | wyszukiwanie binarne, operacje na zrównoważonym BST | 10 |
| **O(n)** | liniowa | wyszukiwanie liniowe, suma elementów, min/max | 1 000 |
| **O(n log n)** | liniowo-logarytmiczna | quicksort (średnio), mergesort, `Array.Sort` | 10 000 |
| **O(n²)** | kwadratowa | sortowanie bąbelkowe, dwie zagnieżdżone pętle po n | 1 000 000 |
| **O(n³)** | sześcienna | trzy zagnieżdżone pętle, naiwne mnożenie macierzy | 10⁹ |
| **O(2ⁿ)** | wykładnicza | naiwny rekurencyjny Fibonacci, wszystkie podzbiory | ~10³⁰¹ |
| **O(n!)** | silniowa | wszystkie permutacje — brute force komiwojażera | ogromnie dużo |

Kolejność od najszybszej: **O(1) → O(log n) → O(n) → O(n log n) → O(n²) → O(n³) → O(2ⁿ) → O(n!)**.

## Jak wyznaczać złożoność — reguły

1. **Pomijamy stałe**: O(2n) = O(n), O(n/2) = O(n).
2. **Zostawiamy składnik dominujący**: O(n² + n) = O(n²).
3. **Instrukcje po kolei — dodajemy**: pętla O(n), potem pętla O(n) → O(n).
4. **Pętle zagnieżdżone — mnożymy**: pętla po n wewnątrz pętli po n → O(n²).
5. **Zakres dzielony na pół w każdym kroku** → O(log n).
6. Liczymy zwykle **przypadek pesymistyczny** (najgorszy).

## Przykłady

```csharp
// O(1) — niezależnie od rozmiaru tablicy
int pierwszy = t[0];

// O(n) — jedna pętla
int suma = 0;
for (int i = 0; i < n; i++) suma += t[i];

// O(n²) — pętla w pętli
for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++)
        if (t[i] + t[j] == cel) licznik++;

// też O(n²): wewnętrzna wykonuje się n-1, n-2, ..., 1 razy → n(n-1)/2
for (int i = 0; i < n; i++)
    for (int j = i + 1; j < n; j++) { /* ... */ }

// O(log n) — i podwaja się
for (int i = 1; i < n; i *= 2) { /* ... */ }

// O(n log n) — pętla po n, a w środku pętla logarytmiczna
for (int i = 0; i < n; i++)
    for (int j = 1; j < n; j *= 2) { /* ... */ }

// O(n + m) — dwie niezależne pętle po różnych danych
foreach (var a in listaA) { }
foreach (var b in listaB) { }
```

**Uwaga na ukryte pętle**: `lista.Contains(x)`, `IndexOf`, `string.Replace` czy `List.Insert(0, x)` są O(n). Wywołane w pętli dają O(n²), choć w kodzie widać jedną pętlę.

## Złożoność rekurencji

| Rekurencja | Złożoność |
|---|---|
| silnia `n * Silnia(n-1)` | O(n) czasu i O(n) pamięci stosu |
| wyszukiwanie binarne rekurencyjne | O(log n) |
| naiwny Fibonacci `F(n-1) + F(n-2)` | **O(2ⁿ)** — te same wartości liczone wielokrotnie |
| Fibonacci z zapamiętywaniem (memoizacja) lub iteracyjnie | O(n) |
| mergesort | O(n log n) |

```csharp
// O(2^n) — dla n = 45 liczy się kilka sekund
static long Fib(int n) => n < 2 ? n : Fib(n - 1) + Fib(n - 2);

// O(n) — iteracyjnie
static long FibIt(int n)
{
    long a = 0, b = 1;
    for (int i = 0; i < n; i++) (a, b) = (b, a + b);
    return a;
}
```

## Złożoność pamięciowa

Mierzy **dodatkową** pamięć zużytą przez algorytm (bez danych wejściowych):
- sortowanie bąbelkowe — O(1) (sortuje w miejscu),
- mergesort — O(n) (tablica pomocnicza),
- rekurencja o głębokości n — O(n) na stosie wywołań,
- tworzenie kopii tablicy — O(n).

Często wymienia się czas na pamięć: słownik (`Dictionary`) zużywa dodatkową pamięć O(n), ale pozwala wyszukiwać w O(1) zamiast O(n).

## Przypadki: optymistyczny, średni, pesymistyczny

| Algorytm | Optymistyczny | Średni | Pesymistyczny |
|---|---|---|---|
| wyszukiwanie liniowe | O(1) | O(n) | O(n) |
| quicksort | O(n log n) | O(n log n) | O(n²) |
| sortowanie przez wstawianie | O(n) | O(n²) | O(n²) |

Formalnie: **O** — ograniczenie z góry, **Ω (omega)** — z dołu, **Θ (theta)** — dokładne tempo wzrostu. W praktyce i na egzaminie mówi się zwykle o O dla przypadku pesymistycznego.

## Dlaczego to ma znaczenie

Komputer wykonuje ok. 10⁸–10⁹ prostych operacji na sekundę. Dla n = 100 000:
- O(n log n) ≈ 1,7 mln operacji — ułamek sekundy,
- O(n²) = 10¹⁰ operacji — kilkadziesiąt sekund,
- O(2ⁿ) — nigdy się nie skończy.

Szybszy komputer przyspiesza program kilka razy; lepszy algorytm — tysiące razy.

## Na egzaminie

- Pętla po n → O(n); dwie zagnieżdżone → O(n²); dzielenie na pół → O(log n).
- Stałe i mniejsze składniki pomijamy: O(3n² + n) = O(n²).
- Binarne O(log n), bąbelkowe O(n²), quicksort średnio O(n log n).
- Naiwny rekurencyjny Fibonacci — O(2ⁿ).

## Sprawdź się

1. Jaka jest złożoność kodu: `for (i = 0; i < n; i++) for (j = 0; j < 5; j++) x++;`?
2. Uprość: O(4n³ + 100n² + 7).
3. Ile razy wykona się ciało pętli `for (int i = n; i > 1; i /= 2)` dla n = 64 i jaka to złożoność?
4. W pętli po n elementach wywołujesz `lista.Contains(x)` na liście n-elementowej. Jaka jest łączna złożoność i jak ją poprawić?
5. Uporządkuj od najszybszej: O(n²), O(1), O(n log n), O(log n), O(2ⁿ), O(n).

**Odpowiedzi:** 1. O(n) — wewnętrzna pętla wykonuje stałą liczbę (5) obrotów. 2. O(n³). 3. 6 razy (64, 32, 16, 8, 4, 2) — O(log n). 4. O(n²); zamienić listę na `HashSet`, wtedy `Contains` działa w O(1) i całość w O(n). 5. O(1), O(log n), O(n), O(n log n), O(n²), O(2ⁿ).

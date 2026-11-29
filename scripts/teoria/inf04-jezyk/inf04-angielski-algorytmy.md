**W skrócie:** algorytmy mają ustalone **angielskie nazwy**, pod którymi występują w dokumentacji, bibliotekach, na rozmowach rekrutacyjnych i w zadaniach egzaminacyjnych. Wśród algorytmów wyszukiwania podstawa wymienia: **linear search** (liniowe), **binary search** (binarne/połówkowe), **jump search** (skokowe), **ternary search** (trójkowe) i **exponential search** (wykładnicze). Warto też znać angielskie nazwy algorytmów sortowania (**bubble sort, insertion sort, selection sort, quicksort, merge sort**), struktur danych i pojęć złożoności („**time complexity**”, „**Big O notation**”, „**worst case**”).

## Algorytmy wyszukiwania

| Angielska nazwa | Polska nazwa | Idea | Złożoność | Wymaganie |
|---|---|---|---|---|
| **linear search** (sequential search) | wyszukiwanie liniowe (sekwencyjne) | sprawdzaj elementy po kolei | O(n) | brak |
| **sentinel search** | z wartownikiem | szukana wartość dopisana na koniec — mniej porównań | O(n) | brak |
| **binary search** | wyszukiwanie binarne (połówkowe) | porównaj ze środkiem, odrzuć połowę | O(log n) | **sorted** (posortowane) |
| **jump search** (block search) | wyszukiwanie skokowe | skacz co √n, potem liniowo w bloku | O(√n) | posortowane |
| **ternary search** | wyszukiwanie trójkowe | dwa punkty podziału — trzy części | O(log₃ n) | posortowane (lub funkcja unimodalna przy szukaniu maksimum) |
| **exponential search** (doubling, galloping) | wyszukiwanie wykładnicze | sprawdzaj indeksy 1, 2, 4, 8… aż przekroczysz wartość, potem binarne | O(log n) | posortowane; dobre dla bardzo dużych / nieograniczonych danych |
| **interpolation search** | wyszukiwanie interpolacyjne | szacuj pozycję proporcjonalnie do wartości | średnio O(log log n) | posortowane, równomierny rozkład |
| **hashing / hash table lookup** | haszowanie | pozycja wyliczana z klucza | średnio O(1) | tablica haszująca |

### Jump search — przykład

```csharp
static int JumpSearch(int[] t, int x)
{
    int n = t.Length;
    int krok = (int)Math.Sqrt(n);
    int poprz = 0;
    while (poprz < n && t[Math.Min(poprz + krok, n) - 1] < x)   // skacz blokami
        poprz += krok;
    for (int i = poprz; i < Math.Min(poprz + krok, n); i++)      // liniowo w bloku
        if (t[i] == x) return i;
    return -1;
}
```

### Ternary search — przykład

```csharp
static int TernarySearch(int[] t, int x)
{
    int l = 0, r = t.Length - 1;
    while (l <= r)
    {
        int m1 = l + (r - l) / 3;
        int m2 = r - (r - l) / 3;
        if (t[m1] == x) return m1;
        if (t[m2] == x) return m2;
        if (x < t[m1]) r = m1 - 1;            // pierwsza trzecia
        else if (x > t[m2]) l = m2 + 1;       // ostatnia trzecia
        else { l = m1 + 1; r = m2 - 1; }      // środkowa trzecia
    }
    return -1;
}
```

Choć dzieli na trzy części, w praktyce wykonuje **więcej porównań** niż binary search — dlatego do zwykłego wyszukiwania w tablicy wybiera się binarne, a trójkowe stosuje się głównie do szukania ekstremum funkcji.

### Exponential search — przykład

```csharp
static int ExponentialSearch(int[] t, int x)
{
    if (t.Length == 0) return -1;
    if (t[0] == x) return 0;
    int i = 1;
    while (i < t.Length && t[i] <= x) i *= 2;            // 1, 2, 4, 8, ...
    int idx = Array.BinarySearch(t, i / 2, Math.Min(i, t.Length - 1) - i / 2 + 1, x);
    return idx >= 0 ? idx : -1;
}
```

## Algorytmy sortowania

| Angielski | Polski | Złożoność (średnio) |
|---|---|---|
| **bubble sort** | sortowanie bąbelkowe | O(n²) |
| **selection sort** | przez wybieranie | O(n²) |
| **insertion sort** | przez wstawianie | O(n²) |
| **merge sort** | przez scalanie | O(n log n) |
| **quicksort** (partition-exchange sort) | szybkie | O(n log n) |
| **heap sort** | przez kopcowanie | O(n log n) |
| **counting sort** | przez zliczanie | O(n + k) |
| **radix sort** | pozycyjne | O(d·(n + k)) |
| **bucket sort** | kubełkowe | O(n + k) średnio |
| **shell sort** | Shella | zależnie od ciągu odstępów |

Pojęcia: **pivot** (element osiowy), **partition** (podział), **swap** (zamiana), **in-place** (w miejscu, bez dodatkowej tablicy), **stable** (stabilne), **comparison sort** (sortowanie przez porównania), **divide and conquer** (dziel i zwyciężaj).

## Inne algorytmy i techniki

| Angielski | Polski |
|---|---|
| **recursion**, base case, recursive case | rekurencja, przypadek bazowy, krok rekurencyjny |
| **iteration** | iteracja |
| **divide and conquer** | dziel i zwyciężaj |
| **greedy algorithm** | algorytm zachłanny |
| **dynamic programming**, memoization | programowanie dynamiczne, zapamiętywanie wyników |
| **backtracking** | algorytm z nawrotami |
| **brute force** | przegląd zupełny (siłowy) |
| **heuristic** | heurystyka |
| **Euclidean algorithm** (GCD) | algorytm Euklidesa (NWD) |
| **Sieve of Eratosthenes** | sito Eratostenesa |
| **Fibonacci sequence**, factorial, prime number | ciąg Fibonacciego, silnia, liczba pierwsza |
| **palindrome**, anagram | palindrom, anagram |
| **Caesar cipher**, transposition cipher | szyfr Cezara, szyfr przestawieniowy |
| **Travelling Salesman Problem (TSP)**, nearest neighbour | problem komiwojażera, najbliższy sąsiad |
| **breadth-first search (BFS)**, **depth-first search (DFS)** | przeszukiwanie wszerz, w głąb |
| **Dijkstra's algorithm**, shortest path | algorytm Dijkstry, najkrótsza ścieżka |

## Struktury danych

| Angielski | Polski |
|---|---|
| array, dynamic array | tablica, tablica dynamiczna |
| linked list (singly / doubly) | lista wiązana (jedno-/dwukierunkowa) |
| stack (push, pop, peek), LIFO | stos |
| queue (enqueue, dequeue), FIFO | kolejka |
| deque, priority queue, heap | kolejka dwustronna, priorytetowa, kopiec |
| tree, binary tree, binary search tree (BST), node, root, leaf, parent, child | drzewo, drzewo binarne, BST, węzeł, korzeń, liść, rodzic, dziecko |
| graph, vertex, edge, weighted, directed | graf, wierzchołek, krawędź, ważony, skierowany |
| hash table, hash function, collision | tablica haszująca, funkcja skrótu, kolizja |
| traversal: in-order, pre-order, post-order | przejście drzewa: poprzeczne, wzdłużne, wsteczne |

## Złożoność — słownictwo

| Angielski | Polski |
|---|---|
| **time complexity** / **space complexity** | złożoność czasowa / pamięciowa |
| **Big O notation** | notacja dużego O |
| best case / average case / **worst case** | przypadek optymistyczny / średni / pesymistyczny |
| constant, logarithmic, linear, linearithmic, quadratic, exponential, factorial | stała, logarytmiczna, liniowa, liniowo-logarytmiczna, kwadratowa, wykładnicza, silniowa |
| **trade-off** | kompromis (np. czas kontra pamięć) |
| scalable / efficient | skalowalny / wydajny |

Typowe zdanie z dokumentacji: *„This method performs a binary search; therefore, this method is an O(log n) operation, where n is the Length of array. The array must be sorted before calling this method.”* — metoda wykonuje wyszukiwanie binarne, ma złożoność O(log n), a tablica musi być wcześniej posortowana.

## Na egzaminie

- **binary search** — posortowane dane, O(log n); **linear search** — dowolne, O(n).
- **jump search** — skoki co √n; **ternary search** — podział na trzy; **exponential search** — zakres 1, 2, 4, 8…, potem binarne.
- Nazwy sortowań: bubble, insertion, selection, merge, quick, heap sort.
- Pojęcia: time complexity, worst case, divide and conquer, greedy, recursion, pivot, stable, in-place.

## Sprawdź się

1. Jak po polsku nazywa się *exponential search* i na czym polega?
2. Jaka jest długość skoku w *jump search* dla tablicy 100-elementowej?
3. Które z algorytmów: linear, binary, jump, ternary — wymagają posortowanych danych?
4. Przetłumacz: *Quicksort is not a stable sorting algorithm and its worst-case time complexity is O(n²).*
5. Jak po angielsku nazywa się „przypadek bazowy” w rekurencji i „element osiowy” w quicksorcie?

**Odpowiedzi:** 1. Wyszukiwanie wykładnicze — sprawdza indeksy 1, 2, 4, 8… aż znajdzie przedział zawierający szukaną wartość, potem wykonuje w nim wyszukiwanie binarne. 2. √100 = 10. 3. Binary, jump i ternary (linear nie wymaga). 4. „Quicksort nie jest stabilnym algorytmem sortowania, a jego pesymistyczna złożoność czasowa wynosi O(n²).” 5. *Base case* i *pivot*.

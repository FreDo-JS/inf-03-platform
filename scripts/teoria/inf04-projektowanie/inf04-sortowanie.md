**W skrócie:** sortowanie ustawia elementy w określonym porządku (rosnąco, malejąco, alfabetycznie). Na egzaminie INF.04 trzeba umieć **napisać** proste algorytmy — **bąbelkowe**, **przez wybieranie**, **przez wstawianie** — i znać zasadę działania szybkich: **quicksort** i **mergesort**. Proste algorytmy mają złożoność **O(n²)**, szybkie średnio **O(n log n)**. W prawdziwych projektach używa się metod bibliotecznych (`Array.Sort`, `List.Sort`, `std::sort`), ale zadanie egzaminacyjne często zabrania ich użycia.

## Porównanie algorytmów

| Algorytm | Najlepiej | Średnio | Najgorzej | Pamięć | Stabilny |
|---|---|---|---|---|---|
| bąbelkowe | O(n)* | O(n²) | O(n²) | O(1) | tak |
| przez wybieranie | O(n²) | O(n²) | O(n²) | O(1) | nie |
| przez wstawianie | O(n) | O(n²) | O(n²) | O(1) | tak |
| **quicksort** | O(n log n) | O(n log n) | O(n²) | O(log n) | nie |
| **przez scalanie** (mergesort) | O(n log n) | O(n log n) | O(n log n) | **O(n)** | tak |
| przez kopcowanie (heapsort) | O(n log n) | O(n log n) | O(n log n) | O(1) | nie |
| przez zliczanie (counting) | O(n + k) | O(n + k) | O(n + k) | O(k) | tak |

\* bąbelkowe z flagą „czy była zamiana” kończy po jednym przebiegu, gdy tablica jest już posortowana.

**Stabilność** — elementy o równych kluczach zachowują pierwotną kolejność. Ważne np. przy sortowaniu uczniów po ocenie, gdy wcześniej byli posortowani po nazwisku.

![Animacja: słupki z liczbami porównywane i przestawiane krok po kroku w sortowaniu bąbelkowym, przez wybieranie, przez wstawianie i w quicksorcie](#wizualizacja-sortowanie-z-quicksort)

## Sortowanie bąbelkowe

Porównuje **sąsiednie** elementy i zamienia je, jeśli są w złej kolejności. Po każdym przebiegu największy element „wypływa” na koniec jak bąbelek.

```csharp
static void Babelkowe(int[] t)
{
    for (int i = 0; i < t.Length - 1; i++)
    {
        bool zamiana = false;
        for (int j = 0; j < t.Length - 1 - i; j++)   // koniec już posortowany
        {
            if (t[j] > t[j + 1])
            {
                (t[j], t[j + 1]) = (t[j + 1], t[j]);  // zamiana miejscami
                zamiana = true;
            }
        }
        if (!zamiana) break;   // nic nie zamieniono — gotowe
    }
}
```

Przebieg dla [5, 1, 4, 2]:
- przebieg 1: [1, 5, 4, 2] → [1, 4, 5, 2] → [1, 4, 2, **5**]
- przebieg 2: [1, 4, 2, 5] → [1, 2, **4**, 5]
- przebieg 3: brak zamian → koniec.

## Sortowanie przez wybieranie

W każdym kroku znajduje **najmniejszy** element w nieposortowanej części i zamienia go z pierwszym elementem tej części. Wykonuje mało zamian (n−1), ale zawsze O(n²) porównań.

```csharp
static void PrzezWybieranie(int[] t)
{
    for (int i = 0; i < t.Length - 1; i++)
    {
        int min = i;
        for (int j = i + 1; j < t.Length; j++)
            if (t[j] < t[min]) min = j;
        (t[i], t[min]) = (t[min], t[i]);
    }
}
```

## Sortowanie przez wstawianie

Jak układanie kart w ręce: bierzemy kolejny element i **wstawiamy go we właściwe miejsce** posortowanej części po lewej, przesuwając większe w prawo. Bardzo szybkie dla danych **prawie posortowanych** i małych tablic (biblioteki używają go dla małych fragmentów).

```csharp
static void PrzezWstawianie(int[] t)
{
    for (int i = 1; i < t.Length; i++)
    {
        int klucz = t[i];
        int j = i - 1;
        while (j >= 0 && t[j] > klucz)
        {
            t[j + 1] = t[j];   // przesuń większy w prawo
            j--;
        }
        t[j + 1] = klucz;
    }
}
```

## Quicksort (sortowanie szybkie)

Strategia **dziel i zwyciężaj**:
1. Wybierz **element osiowy (pivot)** — np. ostatni, środkowy albo losowy.
2. **Podziel** tablicę: na lewo elementy mniejsze od pivota, na prawo większe.
3. **Rekurencyjnie** posortuj obie części.

```csharp
static void Quicksort(int[] t, int lewy, int prawy)
{
    if (lewy >= prawy) return;
    int p = Podziel(t, lewy, prawy);
    Quicksort(t, lewy, p - 1);
    Quicksort(t, p + 1, prawy);
}

// schemat Lomuto: pivot = ostatni element
static int Podziel(int[] t, int lewy, int prawy)
{
    int pivot = t[prawy];
    int i = lewy - 1;
    for (int j = lewy; j < prawy; j++)
    {
        if (t[j] <= pivot)
        {
            i++;
            (t[i], t[j]) = (t[j], t[i]);
        }
    }
    (t[i + 1], t[prawy]) = (t[prawy], t[i + 1]);
    return i + 1;           // pivot stoi już na swoim miejscu
}
// wywołanie: Quicksort(tab, 0, tab.Length - 1);
```

Przypadek pesymistyczny O(n²): pivot zawsze najmniejszy lub największy (np. pivot = ostatni element, a tablica już posortowana). Zabezpieczenie: pivot losowy albo „mediana z trzech”.

## Sortowanie przez scalanie (mergesort)

1. Dziel tablicę na pół aż do fragmentów jednoelementowych.
2. **Scalaj** posortowane połówki: porównuj pierwsze elementy obu i bierz mniejszy.

Zawsze O(n log n), stabilne, ale potrzebuje dodatkowej tablicy O(n). Dobrze sprawdza się dla list wiązanych i bardzo dużych danych.

## Sortowanie przez zliczanie

Dla liczb całkowitych z małego zakresu (np. oceny 1–6, wiek 0–120): liczymy wystąpienia każdej wartości, a potem wypisujemy je po kolei. Nie porównuje elementów, więc może być szybsze niż O(n log n).

## Sortowanie w bibliotekach

```csharp
int[] t = { 5, 2, 9 };
Array.Sort(t);                         // rosnąco, w miejscu
Array.Reverse(t);                      // odwrócenie

var lista = new List<Osoba>();
lista.Sort((a, b) => a.Wiek.CompareTo(b.Wiek));          // własny komparator
var posort = lista.OrderBy(o => o.Nazwisko).ThenBy(o => o.Imie).ToList();  // LINQ, stabilne
```

```cpp
std::sort(v.begin(), v.end());                       // rosnąco
std::sort(v.begin(), v.end(), std::greater<int>());  // malejąco
```

```javascript
[10, 9, 1].sort();                 // ["1", "10", "9"] — domyślnie jak napisy!
[10, 9, 1].sort((a, b) => a - b);  // [1, 9, 10]
```

Pułapka JavaScriptu: `sort()` bez funkcji porównującej sortuje **tekstowo**.

## Na egzaminie

- Bąbelkowe: porównanie sąsiadów, O(n²); z flagą kończy wcześniej.
- Wstawianie: dobre dla danych prawie posortowanych.
- Quicksort: pivot + podział + rekurencja; średnio O(n log n), pesymistycznie O(n²).
- Mergesort: zawsze O(n log n), stabilny, potrzebuje O(n) pamięci.
- Gdy zadanie zabrania gotowych funkcji — napisz pętle samodzielnie.

## Sprawdź się

1. Jak wygląda tablica [4, 3, 2, 1] po pierwszym przebiegu sortowania bąbelkowego (rosnąco)?
2. Który algorytm wybrać dla tablicy, która jest już niemal posortowana?
3. Kiedy quicksort działa w czasie O(n²)?
4. Co oznacza, że algorytm sortowania jest stabilny?
5. Co zwróci w JavaScripcie `[3, 20, 100].sort()`?

**Odpowiedzi:** 1. [3, 2, 1, 4]. 2. Sortowanie przez wstawianie (wtedy działa w czasie bliskim O(n)). 3. Gdy pivot jest za każdym razem skrajną wartością, np. ostatni element w już posortowanej tablicy. 4. Elementy o równych kluczach zachowują wzajemną kolejność z danych wejściowych. 5. `[100, 20, 3]` — elementy są porównywane jako napisy.

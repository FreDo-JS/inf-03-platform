**W skrócie:** **algorytm heurystyczny** szuka rozwiązania **dobrego, ale niekoniecznie najlepszego** w rozsądnym czasie. Stosuje się go, gdy dokładny algorytm byłby zbyt wolny — tak jest w **problemie komiwojażera (TSP)**: znaleźć najkrótszą trasę odwiedzającą każde miasto dokładnie raz i wracającą do startu. Sprawdzenie wszystkich tras to **(n−1)!/2** możliwości — dla 20 miast ok. 6·10¹⁶, czyli lata obliczeń. Heurystyka **najbliższego sąsiada** daje trasę w ułamku sekundy, zwykle o kilkanaście–kilkadziesiąt procent dłuższą od optymalnej.

## Algorytm dokładny a heurystyczny

| | Dokładny | Heurystyczny |
|---|---|---|
| Wynik | zawsze optymalny | przybliżony, „wystarczająco dobry” |
| Czas | może rosnąć wykładniczo lub silniowo | zwykle wielomianowy, szybki |
| Gwarancja | tak | brak (czasem znane ograniczenie błędu) |
| Kiedy | małe dane, wymagana pewność | duże dane, ograniczony czas |

Problemy, dla których nie znamy szybkich algorytmów dokładnych, nazywa się **NP-trudnymi** — należą do nich TSP, problem plecakowy (w ogólnej postaci), układanie planu lekcji, kolorowanie grafu.

## Problem komiwojażera (TSP)

Dane: miasta i odległości między każdą parą (graf pełny z wagami). Szukamy **cyklu Hamiltona** o najmniejszej sumie wag.

| Liczba miast | Liczba różnych tras (n−1)!/2 |
|---|---|
| 5 | 12 |
| 10 | 181 440 |
| 15 | ok. 4,4·10¹⁰ |
| 20 | ok. 6·10¹⁶ |

Zastosowania: trasy kurierów i śmieciarek, wiercenie otworów w płytkach PCB, kolejność odwiedzin serwisanta, planowanie produkcji.

### Brute force (dokładnie, tylko dla małych n)

Generujemy wszystkie permutacje miast (z ustalonym miastem startowym), liczymy długość każdej trasy i wybieramy najkrótszą. Złożoność **O(n!)**.

### Heurystyka najbliższego sąsiada (algorytm zachłanny)

1. Zacznij w mieście startowym.
2. Spośród **nieodwiedzonych** wybierz **najbliższe** miasto i przejdź do niego.
3. Powtarzaj, aż odwiedzisz wszystkie.
4. Wróć do miasta startowego.

Złożoność **O(n²)**.

```csharp
static (List<int> trasa, double dlugosc) NajblizszySasiad(double[,] odl, int start = 0)
{
    int n = odl.GetLength(0);
    var odwiedzone = new bool[n];
    var trasa = new List<int> { start };
    odwiedzone[start] = true;
    double suma = 0;
    int akt = start;

    for (int krok = 1; krok < n; krok++)
    {
        int najblizsze = -1;
        double min = double.MaxValue;
        for (int j = 0; j < n; j++)
        {
            if (!odwiedzone[j] && odl[akt, j] < min)
            {
                min = odl[akt, j];
                najblizsze = j;
            }
        }
        odwiedzone[najblizsze] = true;
        trasa.Add(najblizsze);
        suma += min;
        akt = najblizsze;
    }
    suma += odl[akt, start];      // powrót do startu
    trasa.Add(start);
    return (trasa, suma);
}
```

### Przykład

Odległości między miastami A, B, C, D:

| | A | B | C | D |
|---|---|---|---|---|
| A | – | 10 | 15 | 20 |
| B | 10 | – | 35 | 25 |
| C | 15 | 35 | – | 30 |
| D | 20 | 25 | 30 | – |

Najbliższy sąsiad od A: A → B (10) → D (25) → C (30) → A (15) = **80**. Optymalna trasa A → B → D → C → A też ma 80 — tu heurystyka trafiła, ale nie zawsze tak jest. Wynik zależy też od **miasta startowego**; prosta poprawa to uruchomić heurystykę z każdego miasta i wziąć najlepszy wynik.

![Animacja: na mapie siedmiu polskich miast trasa zawsze biegnie do najbliższego nieodwiedzonego miasta, a na końcu jest porównana z najkrótszą](#wizualizacja-komiwojazer)

### Ulepszanie trasy — 2-opt

Bierzemy dwie krawędzie trasy, „rozplątujemy” je (odwracamy fragment między nimi) i zostawiamy zmianę, jeśli trasa się skróciła. Powtarzamy, dopóki są poprawy. Usuwa skrzyżowania trasy.

## Inne heurystyki i metaheurystyki

| Metoda | Idea |
|---|---|
| **Algorytm zachłanny** | w każdym kroku wybór lokalnie najlepszy (najbliższy sąsiad, wydawanie reszty największymi nominałami) |
| **Wspinaczka (hill climbing)** | drobne zmiany rozwiązania, akceptowane tylko poprawy — może utknąć w optimum lokalnym |
| **Symulowane wyżarzanie** | czasem akceptuje gorsze rozwiązanie (z malejącym prawdopodobieństwem), by wyjść z optimum lokalnego |
| **Algorytm genetyczny** | populacja rozwiązań, krzyżowanie, mutacje i selekcja najlepszych — jak ewolucja |
| **Algorytm mrówkowy** | wirtualne mrówki zostawiają „feromon” na dobrych trasach — dobry dla TSP |
| **Przeszukiwanie tabu** | lista zakazanych ruchów zapobiega krążeniu wokół tych samych rozwiązań |
| **A\*** | wyszukiwanie najkrótszej ścieżki z heurystyką szacującą odległość do celu (gry, nawigacja) |

## Algorytm zachłanny — wydawanie reszty

```csharp
static Dictionary<int, int> Reszta(int kwota, int[] nominaly)   // nominały malejąco
{
    var wynik = new Dictionary<int, int>();
    foreach (int n in nominaly)
    {
        if (kwota >= n)
        {
            wynik[n] = kwota / n;
            kwota %= n;
        }
    }
    return wynik;
}
// Reszta(87, new[] { 50, 20, 10, 5, 2, 1 }) → 50×1, 20×1, 10×1, 5×1, 2×1
```

Dla polskich nominałów zachłanny daje wynik optymalny, ale dla nominałów {1, 3, 4} i kwoty 6 wybierze 4 + 1 + 1 (3 monety), a optimum to 3 + 3 (2 monety) — dowód, że heurystyka nie gwarantuje najlepszego wyniku.

## Kiedy wybrać heurystykę

- dane są duże, a dokładny algorytm ma złożoność wykładniczą lub silniową,
- wynik potrzebny „na teraz” (nawigacja, gry),
- niewielka strata jakości jest akceptowalna,
- dane wejściowe i tak są przybliżone (np. czasy przejazdu).

## Na egzaminie

- Heurystyka: szybko, dobrze, ale **bez gwarancji optimum**.
- TSP: najkrótszy cykl przez wszystkie miasta; brute force O(n!).
- Najbliższy sąsiad: zawsze idź do najbliższego nieodwiedzonego, na końcu wróć; O(n²).
- Zachłanny = lokalnie najlepszy wybór w każdym kroku.

## Sprawdź się

1. Dlaczego problemu komiwojażera dla 30 miast nie rozwiązuje się metodą sprawdzenia wszystkich tras?
2. Opisz kroki heurystyki najbliższego sąsiada.
3. Czy wynik heurystyki najbliższego sąsiada zależy od miasta startowego?
4. Podaj przykład, w którym algorytm zachłanny wydawania reszty nie daje najmniejszej liczby monet.
5. Na czym polega różnica między wspinaczką a symulowanym wyżarzaniem?

**Odpowiedzi:** 1. Liczba tras to (n−1)!/2 — dla 30 miast astronomicznie dużo (ok. 4·10³⁰), obliczenia trwałyby dłużej niż istnieje wszechświat. 2. Start w wybranym mieście; w każdym kroku przejście do najbliższego nieodwiedzonego miasta; po odwiedzeniu wszystkich powrót do startu. 3. Tak — różne miasta startowe mogą dać trasy o różnej długości. 4. Nominały {1, 3, 4}, kwota 6: zachłanny 4+1+1 (3 monety), optymalnie 3+3 (2 monety). 5. Wspinaczka akceptuje tylko poprawy (utyka w optimum lokalnym), wyżarzanie czasem akceptuje gorsze rozwiązania, by z niego wyjść.

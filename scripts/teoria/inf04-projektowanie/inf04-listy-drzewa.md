**W skrócie:** **lista wiązana** to ciąg węzłów, z których każdy przechowuje wartość i **wskaźnik (odwołanie) do następnego** węzła — w przeciwieństwie do tablicy elementy nie leżą obok siebie w pamięci. **Drzewo binarne** to struktura, w której każdy węzeł ma co najwyżej **dwoje dzieci** (lewe i prawe). Szczególnie ważne jest **drzewo BST** (binarne drzewo poszukiwań): w lewym poddrzewie są wartości mniejsze, w prawym większe, dzięki czemu wyszukiwanie trwa średnio **O(log n)**.

## Lista wiązana

```text
głowa
  │
  ▼
[ 3 | •]──►[ 7 | •]──►[ 1 | null]
```

| Rodzaj | Opis |
|---|---|
| **jednokierunkowa** | węzeł zna tylko następnika |
| **dwukierunkowa** | węzeł zna następnika i poprzednika (C#: `LinkedList<T>`, C++: `std::list`) |
| **cykliczna** | ostatni węzeł wskazuje na pierwszy |

### Lista a tablica

| Operacja | Tablica / `List<T>` | Lista wiązana |
|---|---|---|
| dostęp do i-tego elementu | **O(1)** | O(n) — trzeba przejść od głowy |
| wstawienie na początek | O(n) — przesuwanie | **O(1)** |
| wstawienie w środek (znając węzeł) | O(n) | **O(1)** |
| wyszukanie wartości | O(n) | O(n) |
| pamięć | zwarta, mały narzut | dodatkowe odwołania w każdym węźle |

W praktyce `List<T>` (tablica dynamiczna) jest najczęściej szybsza dzięki pamięci podręcznej procesora; listę wiązaną wybiera się, gdy często wstawia się i usuwa elementy w środku.

### Implementacja (C#)

```csharp
class Wezel
{
    public int Wartosc;
    public Wezel? Nastepny;
    public Wezel(int w) => Wartosc = w;
}

class ListaJednokierunkowa
{
    private Wezel? glowa;

    public void DodajNaPoczatek(int w)
    {
        var nowy = new Wezel(w) { Nastepny = glowa };
        glowa = nowy;
    }

    public void DodajNaKoniec(int w)
    {
        var nowy = new Wezel(w);
        if (glowa == null) { glowa = nowy; return; }
        var akt = glowa;
        while (akt.Nastepny != null) akt = akt.Nastepny;
        akt.Nastepny = nowy;
    }

    public bool Usun(int w)
    {
        if (glowa == null) return false;
        if (glowa.Wartosc == w) { glowa = glowa.Nastepny; return true; }
        var akt = glowa;
        while (akt.Nastepny != null && akt.Nastepny.Wartosc != w) akt = akt.Nastepny;
        if (akt.Nastepny == null) return false;
        akt.Nastepny = akt.Nastepny.Nastepny;   // „przepinamy” wskaźnik
        return true;
    }

    public void Wypisz()
    {
        for (var akt = glowa; akt != null; akt = akt.Nastepny)
            Console.Write(akt.Wartosc + " ");
    }
}
```

## Drzewa — pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **korzeń** | węzeł na górze, bez rodzica |
| **rodzic / dziecko** | węzeł i węzły bezpośrednio pod nim |
| **liść** | węzeł bez dzieci |
| **poddrzewo** | węzeł wraz ze wszystkimi potomkami |
| **głębokość węzła** | liczba krawędzi od korzenia |
| **wysokość drzewa** | najdłuższa droga od korzenia do liścia |
| **drzewo pełne** | każdy węzeł ma 0 albo 2 dzieci |
| **drzewo zrównoważone** | wysokości poddrzew różnią się co najwyżej o 1 (AVL, czerwono-czarne) |

Drzewa są wszędzie: system plików (katalogi), drzewo DOM w HTML, drzewo wyrażenia arytmetycznego, struktura menu, indeksy w bazach danych (B-drzewa), kopiec w kolejce priorytetowej.

## Drzewo BST

Reguła: dla każdego węzła — **lewe poddrzewo ma wartości mniejsze, prawe większe**.

Wstawienie kolejno 8, 3, 10, 1, 6, 14, 4, 7:

```text
          8
        /   \
       3     10
      / \      \
     1   6      14
        / \
       4   7
```

| Operacja | Średnio | Pesymistycznie |
|---|---|---|
| wyszukiwanie | O(log n) | O(n) |
| wstawianie | O(log n) | O(n) |
| usuwanie | O(log n) | O(n) |

Przypadek pesymistyczny: wstawianie **posortowanych** danych (1, 2, 3, 4…) daje drzewo zdegenerowane do listy. Dlatego biblioteki używają drzew samorównoważących się (`SortedDictionary` w C#, `std::map` w C++, `TreeMap` w Javie).

```csharp
class WezelBST
{
    public int Wartosc;
    public WezelBST? Lewy, Prawy;
    public WezelBST(int w) => Wartosc = w;
}

static WezelBST Wstaw(WezelBST? korzen, int w)
{
    if (korzen == null) return new WezelBST(w);
    if (w < korzen.Wartosc) korzen.Lewy = Wstaw(korzen.Lewy, w);
    else korzen.Prawy = Wstaw(korzen.Prawy, w);
    return korzen;
}

static bool Szukaj(WezelBST? korzen, int w)
{
    while (korzen != null)
    {
        if (w == korzen.Wartosc) return true;
        korzen = w < korzen.Wartosc ? korzen.Lewy : korzen.Prawy;
    }
    return false;
}
```

Najmniejszy element BST: idź cały czas w lewo. Największy: w prawo.

## Przechodzenie drzewa binarnego

| Kolejność | Schemat | Wynik dla drzewa powyżej |
|---|---|---|
| **pre-order** (wzdłużna) | węzeł → lewe → prawe | 8 3 1 6 4 7 10 14 |
| **in-order** (poprzeczna) | lewe → węzeł → prawe | 1 3 4 6 7 8 10 14 — **posortowane!** |
| **post-order** (wsteczna) | lewe → prawe → węzeł | 1 4 7 6 3 14 10 8 |
| **poziomami** (BFS) | kolejką, poziom po poziomie | 8 3 10 1 6 14 4 7 |

```csharp
static void InOrder(WezelBST? w)
{
    if (w == null) return;
    InOrder(w.Lewy);
    Console.Write(w.Wartosc + " ");
    InOrder(w.Prawy);
}
```

Przejście in-order drzewa BST zawsze daje wartości **rosnąco** — to częste pytanie egzaminacyjne. Post-order wykorzystuje się m.in. do usuwania drzewa (najpierw dzieci, potem rodzic) i obliczania wyrażeń.

![Animacja: wstawianie liczb 8, 3, 10, 1, 6, 14, 4, 7 do drzewa BST oraz kolejność węzłów w przejściach in-order, pre-order, post-order i BFS](#wizualizacja-drzewo-bst)

## Kopiec (dla porządku)

**Kopiec** to drzewo binarne zupełne, w którym rodzic jest zawsze ≥ (kopiec max) albo ≤ (kopiec min) od dzieci. Przechowuje się go w tablicy: dzieci węzła `i` mają indeksy `2i+1` i `2i+2`. Służy do kolejek priorytetowych i sortowania przez kopcowanie (heapsort).

## Na egzaminie

- Lista wiązana: węzeł = wartość + odwołanie do następnego; dostęp O(n), wstawienie O(1).
- Drzewo binarne: max. dwoje dzieci; liść nie ma dzieci, korzeń nie ma rodzica.
- BST: lewe mniejsze, prawe większe; in-order daje posortowany ciąg.
- Posortowane dane wstawione do BST tworzą drzewo zdegenerowane (O(n)).

## Sprawdź się

1. Dlaczego dostęp do 1000. elementu listy wiązanej jest wolniejszy niż w tablicy?
2. Do pustego BST wstawiono 50, 30, 70, 20, 40, 60. Kto jest lewym dzieckiem węzła 30, a kto prawym dzieckiem 70?
3. Podaj kolejność pre-order dla drzewa z pytania 2.
4. Które przejście BST zwraca elementy posortowane rosnąco?
5. Co się stanie z wydajnością BST, jeśli wstawimy do niego liczby 1, 2, 3, …, 1000 w tej kolejności?

**Odpowiedzi:** 1. Trzeba przejść po kolei od głowy przez 999 węzłów (O(n)); w tablicy adres wylicza się od razu (O(1)). 2. Lewe dziecko 30 to 20; 70 ma tylko lewe dziecko 60, prawego brak. 3. 50 30 20 40 70 60. 4. In-order (lewe → węzeł → prawe). 5. Drzewo zdegeneruje się do listy — wyszukiwanie spadnie z O(log n) do O(n).

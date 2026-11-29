**W skrócie:** funkcja w C++ ma **typ zwracany**, **nazwę**, **listę parametrów** i **ciało**. Argumenty można przekazać na trzy sposoby: **przez wartość** (funkcja dostaje kopię — oryginał się nie zmienia), **przez referencję** `int&` (funkcja pracuje na oryginale) i **przez wskaźnik** `int*` (funkcja dostaje adres i odwołuje się do oryginału przez `*`). Duże obiekty przekazuje się przez **stałą referencję** `const string&` — bez kopiowania i bez ryzyka zmiany. Funkcję trzeba **zadeklarować przed użyciem** (definicja lub prototyp nad `main`).

## Budowa funkcji

```cpp
#include <iostream>
using namespace std;

double poleProstokata(double a, double b);   // deklaracja (prototyp)

int main()
{
    cout << poleProstokata(3, 4.5) << endl;  // wywołanie
}

double poleProstokata(double a, double b)    // definicja
{
    return a * b;
}
```

- `void` — funkcja nic nie zwraca (`return;` opcjonalne).
- Funkcja niebędąca `void` musi zwrócić wartość w każdej ścieżce.
- Bez prototypu funkcja zdefiniowana **pod** `main` daje błąd „was not declared in this scope”.

## Przekazywanie przez wartość

```cpp
void zwieksz(int x)
{
    x++;                       // zmienia KOPIĘ
}

int a = 5;
zwieksz(a);
cout << a;                     // 5 — bez zmian
```

Bezpieczne, ale kopiuje dane — dla dużych obiektów (`vector`, `string`) to koszt.

## Przekazywanie przez referencję

**Referencja** to inna nazwa (alias) istniejącej zmiennej.

```cpp
void zwieksz(int& x)
{
    x++;                       // zmienia ORYGINAŁ
}

void zamien(int& a, int& b)
{
    int t = a;
    a = b;
    b = t;
}

int p = 1, q = 5;
zwieksz(p);                    // p == 2
zamien(p, q);                  // p == 5, q == 2
```

Do argumentu referencyjnego `int&` nie można przekazać literału ani wyrażenia (`zwieksz(5)` — błąd), bo nie ma czego modyfikować.

### Stała referencja

```cpp
int policzSamogloski(const string& s)     // bez kopii i bez możliwości zmiany
{
    int ile = 0;
    for (char c : s)
        if (string("aeiouy").find(tolower(c)) != string::npos) ile++;
    return ile;
}
```

Reguła praktyczna: typy proste (`int`, `double`, `char`) **przez wartość**; obiekty (`string`, `vector`, własne klasy) **przez `const&`**, gdy tylko czytamy, i **przez `&`**, gdy funkcja ma je zmienić.

### Zwracanie kilku wyników przez referencję

```cpp
void minMax(const vector<int>& v, int& mn, int& mx)
{
    mn = mx = v[0];
    for (int x : v)
    {
        if (x < mn) mn = x;
        if (x > mx) mx = x;
    }
}

int najmniejsza, najwieksza;
minMax({4, 9, 1, 7}, najmniejsza, najwieksza);
```

## Wskaźniki

**Wskaźnik** przechowuje **adres** zmiennej w pamięci.

| Zapis | Znaczenie |
|---|---|
| `int* p;` | deklaracja wskaźnika na `int` |
| `p = &x;` | `&x` — **adres** zmiennej x |
| `*p` | **dereferencja** — wartość spod adresu |
| `p->pole` | pole obiektu wskazywanego (`(*p).pole`) |
| `nullptr` | wskaźnik pusty (w starym kodzie `NULL` lub `0`) |

```cpp
int x = 10;
int* p = &x;
cout << p;      // adres, np. 0x61fe14
cout << *p;     // 10
*p = 20;        // zmienia x przez wskaźnik
cout << x;      // 20
```

### Przekazywanie przez wskaźnik

```cpp
void zwieksz(int* x)
{
    if (x != nullptr)
        (*x)++;                // nawiasy! *x++ przesunęłoby wskaźnik
}

int a = 5;
zwieksz(&a);                   // przekazujemy ADRES
cout << a;                     // 6
```

### Referencja a wskaźnik

| | Referencja `int&` | Wskaźnik `int*` |
|---|---|---|
| Może być pusta | nie | tak (`nullptr`) |
| Musi być zainicjowana | tak | nie |
| Można przepiąć na inną zmienną | nie | tak |
| Składnia użycia | jak zwykła zmienna | `*p`, `p->` |
| Arytmetyka | nie | tak (`p + 1` — następny element) |
| Typowe użycie | parametry funkcji | dynamiczna pamięć, struktury danych, opcjonalny argument |

### Tablice i wskaźniki

Nazwa tablicy przekazana do funkcji zamienia się we **wskaźnik na pierwszy element** — funkcja nie zna rozmiaru, trzeba go przekazać osobno. Zmiany w tablicy są widoczne na zewnątrz.

```cpp
void wyzeruj(int t[], int n)          // to samo co int* t
{
    for (int i = 0; i < n; i++) t[i] = 0;
}
int tab[5] = {1, 2, 3, 4, 5};
wyzeruj(tab, 5);                      // tab jest teraz wyzerowana
```

## Pamięć dynamiczna

```cpp
int* p = new int(42);        // jeden obiekt na stercie
delete p;                    // zwolnienie
p = nullptr;

int n;
cin >> n;
int* t = new int[n];         // tablica o rozmiarze znanym w czasie działania
delete[] t;                  // tablica — delete[]
```

Brak `delete` = **wyciek pamięci**. Nowoczesny C++ zamiast tego: `vector<int> t(n);` albo `auto p = make_unique<int>(42);`.

## Inne cechy funkcji

```cpp
// parametr domyślny — tylko od prawej strony
double potega(double x, int n = 2);

// przeciążanie — ta sama nazwa, różne parametry
int maks(int a, int b) { return a > b ? a : b; }
double maks(double a, double b) { return a > b ? a : b; }

// funkcja inline (sugestia wstawienia kodu w miejsce wywołania)
inline int kwadrat(int x) { return x * x; }

// lambda
auto dodaj = [](int a, int b) { return a + b; };
sort(v.begin(), v.end(), [](int a, int b) { return a > b; });   // malejąco
```

**Nie zwracaj referencji ani wskaźnika do zmiennej lokalnej** — po wyjściu z funkcji zmienna przestaje istnieć (*dangling reference*).

## Na egzaminie

- Przez wartość — kopia; przez referencję `&` — oryginał; przez wskaźnik `*` — adres oryginału.
- `&x` — adres, `*p` — wartość spod adresu.
- Duże obiekty: `const T&`.
- Tablica w parametrze to wskaźnik — przekaż też rozmiar.
- Każde `new` → `delete`, `new[]` → `delete[]`.

## Sprawdź się

1. Co wypisze program: `void f(int x) { x = 10; } int main() { int a = 1; f(a); cout << a; }`?
2. Jak zmienić nagłówek funkcji z pytania 1, żeby `a` przyjęło wartość 10?
3. Zapisz wywołanie funkcji `void zeruj(int* p)` dla zmiennej `int licznik`.
4. Czym różni się `(*p)++` od `*p++`?
5. Dlaczego parametr `vector<int> v` lepiej zapisać jako `const vector<int>& v`, gdy funkcja tylko liczy sumę?

**Odpowiedzi:** 1. 1 — funkcja zmieniła kopię. 2. `void f(int& x)` (lub wskaźnik `int* x` i `*x = 10`, wywołanie `f(&a)`). 3. `zeruj(&licznik);`. 4. `(*p)++` zwiększa wartość wskazywaną, `*p++` odczytuje wartość i przesuwa wskaźnik na następny element. 5. Unika się kopiowania całego wektora, a `const` gwarantuje, że funkcja go nie zmieni.

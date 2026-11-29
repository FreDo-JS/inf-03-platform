**W skrócie:** pierwsza część egzaminu praktycznego INF.04 to zwykle **aplikacja konsolowa z algorytmem**: sprawdzenie palindromu, odwrócenie napisu, liczby pierwsze, NWD, silnia, ciąg Fibonacciego, sito Eratostenesa, sortowanie, wyszukiwanie, zamiana systemów liczbowych. Często arkusz wymaga, by algorytm był w osobnej **funkcji (metodzie)** z określonymi parametrami, czasem **rekurencyjnej**, i zabrania gotowych funkcji bibliotecznych. **Rekurencja** to wywołanie funkcji przez samą siebie — zawsze musi mieć **warunek zakończenia** (przypadek bazowy).

## Rekurencja — zasady

1. **Przypadek bazowy** — warunek, przy którym funkcja zwraca wynik bez dalszego wywołania.
2. **Krok rekurencyjny** — wywołanie dla **mniejszego** problemu, zbliżającego się do przypadku bazowego.

Brak przypadku bazowego albo krok, który się do niego nie zbliża → nieskończona rekurencja i **`StackOverflowException`** (każde wywołanie zajmuje miejsce na stosie).

```csharp
// silnia: n! = n · (n-1)!, 0! = 1
static long Silnia(int n)
{
    if (n <= 1) return 1;          // przypadek bazowy
    return n * Silnia(n - 1);      // krok rekurencyjny
}
```

Przebieg `Silnia(4)`: 4 · Silnia(3) → 3 · Silnia(2) → 2 · Silnia(1) → 1; potem wyniki „wracają”: 2, 6, **24**.

### Rekurencja czy iteracja?

| | Rekurencja | Iteracja (pętla) |
|---|---|---|
| Czytelność | naturalna dla problemów rekurencyjnych (drzewa, dziel i zwyciężaj) | prosta dla przejść liniowych |
| Pamięć | stos wywołań O(głębokość) | zwykle O(1) |
| Ryzyko | przepełnienie stosu, wielokrotne liczenie (Fibonacci) | brak |

Każdą rekurencję da się zamienić na iterację (czasem z własnym stosem).

## Zbiór typowych algorytmów

### Odwracanie napisu

```csharp
static string Odwroc(string s)
{
    string wynik = "";
    for (int i = s.Length - 1; i >= 0; i--)
        wynik += s[i];
    return wynik;
}

// rekurencyjnie
static string OdwrocRek(string s) =>
    s.Length <= 1 ? s : OdwrocRek(s.Substring(1)) + s[0];
```

### Palindrom (iteracyjnie i rekurencyjnie)

```csharp
static bool CzyPalindrom(string s)
{
    s = s.ToLower().Replace(" ", "");
    int i = 0, j = s.Length - 1;
    while (i < j)
    {
        if (s[i] != s[j]) return false;
        i++; j--;
    }
    return true;
}

static bool PalindromRek(string s, int i, int j)
{
    if (i >= j) return true;                  // przypadek bazowy
    if (s[i] != s[j]) return false;
    return PalindromRek(s, i + 1, j - 1);
}
```

### Liczba pierwsza

Wystarczy sprawdzać dzielniki do **√n**.

```csharp
static bool CzyPierwsza(int n)
{
    if (n < 2) return false;
    for (int d = 2; d * d <= n; d++)
        if (n % d == 0) return false;
    return true;
}
```

### Sito Eratostenesa — wszystkie pierwsze do n

```csharp
static List<int> Sito(int n)
{
    var zlozona = new bool[n + 1];
    var pierwsze = new List<int>();
    for (int i = 2; i <= n; i++)
    {
        if (zlozona[i]) continue;
        pierwsze.Add(i);
        for (long k = (long)i * i; k <= n; k += i)
            zlozona[k] = true;               // wykreśl wielokrotności
    }
    return pierwsze;
}
```

### NWD i NWW — algorytm Euklidesa

```csharp
static int Nwd(int a, int b)
{
    while (b != 0)
    {
        int r = a % b;
        a = b;
        b = r;
    }
    return a;
}
static int NwdRek(int a, int b) => b == 0 ? a : NwdRek(b, a % b);
static long Nww(int a, int b) => (long)a / Nwd(a, b) * b;
```

### Ciąg Fibonacciego

```csharp
static long FibRek(int n) => n < 2 ? n : FibRek(n - 1) + FibRek(n - 2);   // O(2^n) — wolne!

static long FibIter(int n)
{
    long a = 0, b = 1;
    for (int i = 0; i < n; i++)
    {
        long t = a + b;
        a = b;
        b = t;
    }
    return a;
}
```

### Potęgowanie szybkie

```csharp
static long Potega(long x, int n)
{
    if (n == 0) return 1;
    long p = Potega(x, n / 2);
    return n % 2 == 0 ? p * p : p * p * x;    // O(log n) zamiast O(n)
}
```

### Suma cyfr, liczba doskonała, Armstrong

```csharp
static int SumaCyfr(int n) => n < 10 ? n : n % 10 + SumaCyfr(n / 10);

static bool Doskonala(int n)      // równa sumie dzielników właściwych, np. 6, 28
{
    int s = 1;
    for (int d = 2; d * d <= n; d++)
        if (n % d == 0) s += d + (d != n / d ? n / d : 0);
    return n > 1 && s == n;
}
```

### Minimum, maksimum, średnia bez LINQ

```csharp
static (int min, int max, double sr) Statystyka(int[] t)
{
    int min = t[0], max = t[0];
    long suma = 0;
    foreach (int x in t)
    {
        if (x < min) min = x;
        if (x > max) max = x;
        suma += x;
    }
    return (min, max, (double)suma / t.Length);
}
```

### Wieże Hanoi (klasyka rekurencji)

```csharp
static void Hanoi(int n, char z, char na, char pom)
{
    if (n == 0) return;
    Hanoi(n - 1, z, pom, na);
    Console.WriteLine($"Przenieś krążek {n} z {z} na {na}");
    Hanoi(n - 1, pom, na, z);
}   // liczba ruchów: 2^n − 1
```

## Jak pisać rozwiązanie na egzaminie

1. **Przeczytaj dokładnie** nazwę funkcji, parametry, typ zwracany i format wyjścia z arkusza — sprawdzający porównuje je z opisem.
2. Oddziel **logikę** (funkcja zwracająca wynik) od **wejścia/wyjścia** (`Main` wczytuje dane i wypisuje wynik).
3. Nie używaj zakazanych funkcji (np. `Array.Sort`, `Reverse`, `Math.Pow`), jeśli arkusz każe napisać algorytm samodzielnie.
4. Obsłuż **przypadki brzegowe**: pusta tablica, 0, 1, liczba ujemna, pusty napis.
5. Dodaj **komentarz nagłówkowy** funkcji (nazwa, opis, parametry, wynik, autor) — często jest punktowany.
6. Uruchom na danych z arkusza i zrób zrzut ekranu.

```csharp
/**********************************************
 nazwa funkcji: CzyPierwsza
 opis funkcji: sprawdza, czy liczba jest pierwsza
 parametry: n - sprawdzana liczba całkowita
 zwracany typ i opis: bool - true, gdy n jest pierwsza
 autor: <numer zdającego>
***********************************************/
```

## Na egzaminie

- Rekurencja = przypadek bazowy + krok zbliżający się do niego.
- Brak warunku stopu → `StackOverflowException`.
- Liczba pierwsza: dzielniki do √n; NWD: Euklides `(b, a % b)`.
- Rekurencyjny Fibonacci jest wykładniczy — w praktyce iteracja.
- Trzymaj się nazw i sygnatur funkcji podanych w arkuszu.

## Sprawdź się

1. Co jest przypadkiem bazowym w rekurencyjnej silni?
2. Dlaczego przy sprawdzaniu liczby pierwszej wystarczy badać dzielniki do √n?
3. Ile wynosi NWD(84, 36)? Pokaż kroki algorytmu Euklidesa.
4. Ile ruchów potrzeba do przeniesienia 5 krążków w wieżach Hanoi?
5. Co zwróci `OdwrocRek("kot")`? Rozpisz wywołania.

**Odpowiedzi:** 1. `n <= 1` → zwraca 1. 2. Jeśli n = a·b i oba czynniki byłyby większe od √n, iloczyn przekroczyłby n — więc co najmniej jeden dzielnik jest ≤ √n. 3. 12: (84, 36) → (36, 12) → (12, 0) → wynik 12. 4. 2⁵ − 1 = 31. 5. `"tok"`: OdwrocRek("kot") = OdwrocRek("ot") + 'k' = (OdwrocRek("t") + 'o') + 'k' = "t" + "o" + "k".

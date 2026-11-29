**W skrócie:** podstawa każdego programu to **zmienne** (nazwane miejsca w pamięci o określonym typie), **operatory**, **instrukcje warunkowe** (`if`, `else if`, `else`, `switch`) i **pętle** (`for`, `while`, `do-while`, `foreach`). C# jest językiem **silnie i statycznie typowanym** — typ zmiennej jest znany w czasie kompilacji i nie zmienia się. Pętlę `for` wybiera się, gdy znana jest liczba powtórzeń, `while` — gdy powtarzamy do spełnienia warunku, `do-while` — gdy ciało ma wykonać się **co najmniej raz**.

## Zmienne i stałe

```csharp
int wiek = 17;
double srednia = 4.75;
decimal cena = 19.99m;
bool zdal = true;
char klasa = 'A';
string imie = "Ola";
var liczba = 10;              // typ wywnioskowany (int) — nadal statyczny!
const double VAT = 0.23;      // stała czasu kompilacji
readonly int maks;            // (pole klasy) ustawiane raz, np. w konstruktorze
```

Zasady nazewnictwa w C#: zmienne lokalne i parametry — **camelCase** (`liczbaUczniow`), klasy, metody i właściwości — **PascalCase** (`ObliczSrednia`), stałe — PascalCase. Nazwa nie może zaczynać się cyfrą ani być słowem kluczowym.

**Zakres (scope)**: zmienna istnieje w bloku `{ }`, w którym ją zadeklarowano. Zmienna z pętli `for` nie jest widoczna za pętlą.

## Operatory

| Grupa | Operatory | Uwagi |
|---|---|---|
| arytmetyczne | `+ - * / %` | `7 / 2` = **3** (dzielenie całkowite dla `int`!), `7 / 2.0` = 3.5, `7 % 2` = 1 |
| inkrementacja | `++ --` | `i++` (najpierw użyj, potem zwiększ), `++i` (najpierw zwiększ) |
| przypisania | `= += -= *= /= %=` | `x += 5` to `x = x + 5` |
| porównania | `== != > >= < <=` | wynik typu `bool` |
| logiczne | `&& \|\| !` | **skrócone** — `&&` nie sprawdza prawej strony, gdy lewa jest fałszywa |
| warunkowy | `warunek ? a : b` | `string s = wiek >= 18 ? "dorosły" : "niepełnoletni";` |
| null | `?? ?. ??=` | `nazwa ?? "brak"`, `osoba?.Imie` |

Pułapka: `int a = 5, b = 2; double w = a / b;` daje **2**, bo dzielenie wykonuje się na `int` przed przypisaniem. Poprawnie: `(double)a / b`.

## Instrukcja if

```csharp
if (punkty >= 90)
    Console.WriteLine("celujący");
else if (punkty >= 75)
    Console.WriteLine("bardzo dobry");
else if (punkty >= 50)
    Console.WriteLine("dostateczny");
else
    Console.WriteLine("niedostateczny");

if (wiek >= 18 && maDowod) { /* ... */ }   // oba warunki
if (x < 0 || x > 100) { /* ... */ }         // przynajmniej jeden
```

Kolejność `else if` ma znaczenie — sprawdzane są od góry, wykona się **pierwsza** spełniona gałąź.

## Instrukcja switch

```csharp
switch (dzien)
{
    case 1:
        Console.WriteLine("Poniedziałek");
        break;                        // w C# break (lub return) jest obowiązkowy
    case 6:
    case 7:                           // kilka przypadków, jeden kod
        Console.WriteLine("Weekend");
        break;
    default:
        Console.WriteLine("Dzień roboczy");
        break;
}

// wyrażenie switch (C# 8+) — zwraca wartość
string ocena = punkty switch
{
    >= 90 => "celujący",
    >= 75 => "bardzo dobry",
    >= 50 => "dostateczny",
    _ => "niedostateczny"            // _ = w każdym innym przypadku
};
```

## Pętle

| Pętla | Kiedy | Sprawdzenie warunku |
|---|---|---|
| `for` | znana liczba powtórzeń, indeksy | przed obrotem |
| `while` | powtarzaj, dopóki warunek prawdziwy (liczba obrotów nieznana) | przed obrotem — może nie wykonać się ani razu |
| `do-while` | ciało musi wykonać się **min. raz** (menu, walidacja wejścia) | po obrocie |
| `foreach` | przejście po wszystkich elementach kolekcji | — |

```csharp
// for: liczby 1..10
for (int i = 1; i <= 10; i++)
    Console.Write(i + " ");

// for wstecz co 2
for (int i = 10; i >= 0; i -= 2) { }

// while: suma cyfr liczby
int n = 4721, suma = 0;
while (n > 0)
{
    suma += n % 10;    // ostatnia cyfra
    n /= 10;           // usunięcie ostatniej cyfry
}

// do-while: menu
int wybor;
do
{
    Console.WriteLine("1 - dodaj, 2 - usuń, 0 - wyjście");
    int.TryParse(Console.ReadLine(), out wybor);
} while (wybor != 0);

// foreach
int[] oceny = { 5, 4, 3, 5 };
foreach (int o in oceny)
    Console.Write(o + " ");
```

### break i continue

- `break` — natychmiast **kończy** pętlę.
- `continue` — **przechodzi do następnego obrotu**, pomijając resztę ciała.

```csharp
for (int i = 1; i <= 20; i++)
{
    if (i % 3 == 0) continue;   // pomiń wielokrotności 3
    if (i > 10) break;          // zakończ po 10
    Console.Write(i + " ");     // 1 2 4 5 7 8 10
}
```

### Pętle zagnieżdżone — tabliczka mnożenia

```csharp
for (int w = 1; w <= 10; w++)
{
    for (int k = 1; k <= 10; k++)
        Console.Write($"{w * k,4}");   // ,4 — wyrównanie do 4 znaków
    Console.WriteLine();
}
```

## Tablice

```csharp
int[] t = new int[5];               // 5 zer
int[] p = { 2, 3, 5, 7, 11 };
Console.WriteLine(p.Length);        // 5
Console.WriteLine(p[0]);            // 2 — indeksy od 0
Console.WriteLine(p[^1]);           // 11 — ostatni element
int[,] m = new int[3, 4];           // macierz 3x4, m[w, k]
int[][] post = new int[3][];        // tablica tablic (poszarpana)
```

Odwołanie do `p[5]` w tablicy 5-elementowej → wyjątek `IndexOutOfRangeException`.

## Losowanie

```csharp
var rnd = new Random();
int kostka = rnd.Next(1, 7);        // 1..6 — górna granica WYŁĄCZNA
double u = rnd.NextDouble();        // [0, 1)
// lub: Random.Shared.Next(1, 7)
```

## Na egzaminie

- `/` na dwóch `int` daje wynik całkowity — rzutuj na `double`.
- `for` — znana liczba powtórzeń; `while` — warunek; `do-while` — przynajmniej raz.
- W `switch` każdy `case` kończy się `break`.
- `Random.Next(a, b)` losuje od `a` do `b − 1`.
- Indeksy tablic od 0 do `Length − 1`.

## Sprawdź się

1. Ile wynosi `17 / 5` i `17 % 5` w C# dla zmiennych typu `int`?
2. Ile razy wykona się ciało pętli `for (int i = 0; i < 10; i += 3)` i jakie wartości przyjmie `i`?
3. Którą pętlę wybierzesz do wyświetlania menu, które ma się pokazać co najmniej raz?
4. Jak wylosować liczbę całkowitą z zakresu 1–100?
5. Co wypisze kod: `int x = 5; Console.Write(x++ + " " + ++x);`?

**Odpowiedzi:** 1. 3 i 2. 2. 4 razy: 0, 3, 6, 9. 3. `do-while`. 4. `new Random().Next(1, 101)`. 5. `5 7` — `x++` zwraca 5 i zwiększa do 6, `++x` zwiększa do 7 i zwraca 7.

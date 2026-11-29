**W skrócie:** typ danych mówi, **jakie wartości** może przechowywać zmienna, **ile zajmuje pamięci** i **jakie operacje** są na niej dozwolone. Typy **proste** przechowują jedną wartość (liczba, znak, logiczna), typy **złożone** grupują wiele wartości (tablica, struktura, klasa, napis). **Kolekcje** to złożone struktury z bibliotek (lista, słownik, zbiór, kolejka), a **iterator** to obiekt, który pozwala przejść po elementach kolekcji jeden po drugim, nie znając jej budowy — dzięki niemu działa pętla `foreach`.

## Typy proste (na przykładzie C#)

| Typ | Rozmiar | Zakres / zawartość | Uwagi |
|---|---|---|---|
| `bool` | 1 B | `true` / `false` | |
| `char` | 2 B | jeden znak UTF-16 | `'A'` w apostrofach |
| `byte` | 1 B | 0–255 | bez znaku |
| `sbyte` | 1 B | −128–127 | |
| `short` | 2 B | −32 768–32 767 | |
| `int` | 4 B | ok. ±2,1 mld | domyślny typ całkowity |
| `long` | 8 B | ok. ±9,2·10¹⁸ | literał z `L`: `5L` |
| `float` | 4 B | ~7 cyfr znaczących | literał z `f`: `1.5f` |
| `double` | 8 B | ~15–16 cyfr znaczących | domyślny typ rzeczywisty |
| `decimal` | 16 B | 28–29 cyfr, **dziesiętny** | **pieniądze**; literał `m`: `9.99m` |

Odpowiedniki: C++ ma `int`, `long long`, `float`, `double`, `char` (1 bajt), `bool`; Java — `int`, `long`, `double`, `char`, `boolean`, `byte`. JavaScript ma jeden typ liczbowy `number` (double) i `bigint`.

**Dlaczego `decimal` do pieniędzy?** `double` zapisuje liczby binarnie, więc 0,1 nie da się zapisać dokładnie (`0.1 + 0.2` daje `0.30000000000000004`). `decimal` liczy w systemie dziesiętnym i nie gubi groszy.

## Typy wartościowe i referencyjne

| | Wartościowe (value types) | Referencyjne (reference types) |
|---|---|---|
| Przykłady w C# | `int`, `double`, `bool`, `char`, `struct`, `enum` | `class`, `string`, tablice, `List`, delegaty |
| Gdzie wartość | bezpośrednio w zmiennej (zwykle stos) | zmienna trzyma **odwołanie**, obiekt jest na **stercie** |
| Przypisanie `b = a` | **kopiuje wartość** | kopiuje **odwołanie** — obie zmienne wskazują ten sam obiekt |
| Wartość domyślna | 0, `false` | `null` |

```csharp
int a = 5; int b = a; b = 10;          // a nadal 5
int[] t1 = { 1, 2 }; int[] t2 = t1;
t2[0] = 99;                            // t1[0] też 99 — ta sama tablica
```

`string` jest typem referencyjnym, ale **niezmiennym** (immutable) — każda „zmiana” tworzy nowy napis. Przy sklejaniu w pętli używa się `StringBuilder`.

## Typy złożone

| Typ | Opis | Przykład |
|---|---|---|
| **Tablica** | stała liczba elementów jednego typu, dostęp po indeksie od 0 | `int[] oceny = new int[5];` |
| **Tablica wielowymiarowa** | macierz | `int[,] plansza = new int[3, 3];` |
| **Napis** | ciąg znaków | `string imie = "Ala";` |
| **Struktura** (`struct`) | grupa pól, typ wartościowy | `struct Punkt { public int X, Y; }` |
| **Klasa** | pola + metody, typ referencyjny | `class Osoba { ... }` |
| **Wyliczenie** (`enum`) | nazwany zbiór stałych | `enum Dzien { Pon, Wt, Sr }` |
| **Rekord** (`record`) | klasa do przechowywania danych, porównywana po wartościach | `record Produkt(string Nazwa, decimal Cena);` |
| **Krotka** | szybkie grupowanie kilku wartości | `(int min, int max) = (1, 9);` |

## Kolekcje

Kolekcje mają zmienny rozmiar i gotowe operacje. W C# są w przestrzeni `System.Collections.Generic`.

| Kolekcja C# | Odpowiednik Java / C++ | Cechy | Kiedy użyć |
|---|---|---|---|
| `List<T>` | `ArrayList` / `vector` | dynamiczna tablica, dostęp po indeksie | najczęstszy wybór |
| `Dictionary<K,V>` | `HashMap` / `unordered_map` | pary klucz–wartość, szybkie wyszukiwanie po kluczu | słownik, licznik wystąpień |
| `HashSet<T>` | `HashSet` / `unordered_set` | unikalne elementy, bez kolejności | usuwanie duplikatów |
| `Queue<T>` | `Queue` / `queue` | FIFO | kolejka zadań |
| `Stack<T>` | `Stack`/`Deque` / `stack` | LIFO | cofanie operacji, nawiasy |
| `LinkedList<T>` | `LinkedList` / `list` | lista dwukierunkowa | częste wstawianie w środku |
| `SortedDictionary<K,V>` | `TreeMap` / `map` | klucze posortowane | ranking, raport alfabetyczny |

```csharp
var lista = new List<string> { "Ala", "Ola" };
lista.Add("Ela");
lista.Remove("Ala");
int ile = lista.Count;

var wiek = new Dictionary<string, int>();
wiek["Ola"] = 17;
if (wiek.TryGetValue("Ola", out int w)) Console.WriteLine(w);
```

## Iterator

**Iterator** to obiekt, który wie, **jaki jest bieżący element** i potrafi **przejść do następnego**. Kolekcja udostępnia iterator, a kod korzystający z niego nie musi wiedzieć, czy to tablica, lista wiązana czy drzewo — to wzorzec projektowy **Iterator**.

W C# kolekcja implementuje interfejs `IEnumerable<T>` (metoda `GetEnumerator()`), a iterator — `IEnumerator<T>` (`MoveNext()`, `Current`). Pętla `foreach` to skrót:

```csharp
foreach (var x in lista) Console.WriteLine(x);

// co robi kompilator — mniej więcej:
using var it = lista.GetEnumerator();
while (it.MoveNext())
{
    var x = it.Current;
    Console.WriteLine(x);
}
```

Własny iterator można napisać słowem `yield return`:

```csharp
static IEnumerable<int> Parzyste(int max)
{
    for (int i = 0; i <= max; i += 2)
        yield return i;      // zwraca element i „zawiesza” metodę do następnego kroku
}
foreach (int p in Parzyste(10)) Console.Write(p + " ");   // 0 2 4 6 8 10
```

Odpowiedniki: w Javie `Iterator` z `hasNext()` i `next()`, w C++ iteratory `begin()`/`end()` (`for (auto x : v)`), w JavaScript protokół iteracji i pętla `for...of`.

**Ważna zasada:** nie wolno modyfikować kolekcji (dodawać/usuwać) w trakcie przechodzenia jej `foreach` — C# rzuci `InvalidOperationException`. Usuwa się pętlą `for` od końca albo metodą `RemoveAll`.

## Konwersje typów

- **Niejawna** (bezpieczna, poszerzająca): `int` → `long`, `int` → `double`.
- **Jawna (rzutowanie)**: `(int)3.9` → 3 (obcina część ułamkową, nie zaokrągla).
- **Z tekstu**: `int.Parse("12")` (wyjątek przy błędzie), `int.TryParse(s, out int n)` (zwraca `false` zamiast wyjątku) — do danych od użytkownika zawsze `TryParse`.
- `Convert.ToInt32(3.5)` zaokrągla do parzystej (4), `Math.Round` — do najbliższej.

## Na egzaminie

- Typ prosty = jedna wartość; złożony = wiele (tablica, struktura, klasa).
- Typy referencyjne kopiują **odwołanie**, wartościowe — **wartość**.
- `decimal` do kwot, `double` do obliczeń naukowych.
- Iterator: bieżący element + przejście do następnego; podstawa `foreach`.
- `List` — dynamiczna tablica, `Dictionary` — klucz → wartość.

## Sprawdź się

1. Jaki typ wybierzesz do przechowywania ceny produktu w C# i dlaczego?
2. Co wypisze kod: `int[] a = {1,2}; int[] b = a; b[1] = 5; Console.Write(a[1]);`?
3. Jakiej kolekcji użyjesz, by policzyć, ile razy każde słowo występuje w tekście?
4. Do czego służy iterator i jakie dwie operacje udostępnia?
5. Ile wynosi `(int)7.8` w C#?

**Odpowiedzi:** 1. `decimal` — liczy dziesiętnie, nie ma błędów zaokrągleń typowych dla `double`. 2. 5 — tablica jest typem referencyjnym, `a` i `b` wskazują ten sam obiekt. 3. `Dictionary` (słowo → licznik). 4. Do przechodzenia po elementach kolekcji bez znajomości jej budowy; przejście do następnego elementu (`MoveNext`) i odczyt bieżącego (`Current`). 5. 7 — rzutowanie obcina część ułamkową.

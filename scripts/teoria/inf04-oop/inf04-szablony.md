**W skrócie:** **typy ogólne (generics)** w C# i Javie oraz **szablony (templates)** w C++ pozwalają napisać klasę lub metodę **raz**, dla wielu typów danych, z zachowaniem kontroli typów. Typ podaje się jako parametr w nawiasach ostrych: `List<int>`, `Dictionary<string, decimal>`, własna `Para<TKlucz, TWartosc>`. Dzięki temu nie trzeba pisać osobnej klasy `StosInt`, `StosString`, a kompilator pilnuje, by do `List<int>` nie trafił tekst. **Ograniczenia** (`where T : ...`) określają, jakie typy wolno podstawić.

## Problem, który rozwiązują

```csharp
// bez generyków — osobna klasa dla każdego typu albo object
class StosObject
{
    private readonly List<object> dane = new();
    public void Push(object x) => dane.Add(x);
    public object Pop() { var x = dane[^1]; dane.RemoveAt(dane.Count - 1); return x; }
}

var s = new StosObject();
s.Push(5);
s.Push("tekst");                 // kompilator nie protestuje
int liczba = (int)s.Pop();       // InvalidCastException w czasie działania!
```

Wady `object`: brak kontroli typów w czasie kompilacji, rzutowania, a dla typów wartościowych dodatkowo **boxing** (opakowywanie w obiekt) — wolniej.

## Klasa ogólna

```csharp
public class Stos<T>                       // T — parametr typu
{
    private readonly List<T> dane = new();

    public void Push(T x) => dane.Add(x);

    public T Pop()
    {
        if (dane.Count == 0) throw new InvalidOperationException("Stos pusty");
        T x = dane[^1];
        dane.RemoveAt(dane.Count - 1);
        return x;
    }

    public T Peek() => dane[^1];
    public bool IsEmpty => dane.Count == 0;
    public int Count => dane.Count;
}

var liczby = new Stos<int>();
liczby.Push(5);
// liczby.Push("tekst");         // BŁĄD KOMPILACJI — kontrola typów
int x = liczby.Pop();            // bez rzutowania

var napisy = new Stos<string>();
```

Kilka parametrów typu:

```csharp
public class Para<TKlucz, TWartosc>
{
    public TKlucz Klucz { get; }
    public TWartosc Wartosc { get; }
    public Para(TKlucz k, TWartosc w) { Klucz = k; Wartosc = w; }
    public override string ToString() => $"{Klucz} = {Wartosc}";
}

var p = new Para<string, int>("wiek", 17);
```

Konwencja nazw: `T` dla jednego parametru, przy wielu — opisowe z prefiksem `T` (`TKey`, `TValue`, `TResult`).

## Metoda ogólna

```csharp
public static void Zamien<T>(ref T a, ref T b)
{
    T tmp = a;
    a = b;
    b = tmp;
}

int x = 1, y = 2;
Zamien(ref x, ref y);            // typ wywnioskowany: Zamien<int>
string s1 = "a", s2 = "b";
Zamien<string>(ref s1, ref s2);  // typ podany jawnie
```

## Ograniczenia (constraints)

Bez ograniczeń o `T` wiadomo tylko tyle, że jest `object` — nie można np. porównać dwóch wartości operatorem `>`. Ograniczenie mówi kompilatorowi, czego można się po typie spodziewać.

```csharp
public static T Maks<T>(IEnumerable<T> elementy) where T : IComparable<T>
{
    using var it = elementy.GetEnumerator();
    if (!it.MoveNext()) throw new ArgumentException("Pusta kolekcja");
    T maks = it.Current;
    while (it.MoveNext())
        if (it.Current.CompareTo(maks) > 0) maks = it.Current;
    return maks;
}

Maks(new[] { 3, 9, 2 });           // 9
Maks(new[] { "kot", "ala" });      // "kot"
```

| Ograniczenie | Znaczenie |
|---|---|
| `where T : class` | typ referencyjny |
| `where T : struct` | typ wartościowy |
| `where T : new()` | ma konstruktor bezparametrowy (można zrobić `new T()`) |
| `where T : Zwierze` | dziedziczy po klasie `Zwierze` |
| `where T : IComparable<T>` | implementuje interfejs |
| `where T : notnull` | typ nie dopuszcza `null` |

Można łączyć: `where T : class, IDisposable, new()`.

## Interfejsy ogólne

```csharp
public interface IRepozytorium<T>
{
    void Dodaj(T element);
    T? Pobierz(int id);
    IEnumerable<T> Wszystkie();
}

public class RepozytoriumWPamieci<T> : IRepozytorium<T> where T : class
{
    private readonly Dictionary<int, T> dane = new();
    private int nastepneId = 1;
    public void Dodaj(T element) => dane[nastepneId++] = element;
    public T? Pobierz(int id) => dane.GetValueOrDefault(id);
    public IEnumerable<T> Wszystkie() => dane.Values;
}
```

## Generyki w bibliotece .NET

| Typ | Opis |
|---|---|
| `List<T>` | lista dynamiczna |
| `Dictionary<TKey, TValue>` | słownik |
| `HashSet<T>`, `Queue<T>`, `Stack<T>` | zbiór, kolejka, stos |
| `IEnumerable<T>` | sekwencja do przejścia `foreach`, podstawa LINQ |
| `Nullable<T>` (zapis `int?`) | typ wartościowy dopuszczający `null` |
| `Func<T, TResult>`, `Action<T>` | typy delegatów (funkcji) — używane w lambdach |
| `Task<T>` | wynik operacji asynchronicznej |

```csharp
Func<int, int, int> dodaj = (a, b) => a + b;
Action<string> pisz = s => Console.WriteLine(s);
Predicate<int> parzysta = n => n % 2 == 0;
```

## Szablony w C++

```cpp
template <typename T>
T maks(T a, T b) {
    return a > b ? a : b;
}

template <typename T>
class Pudelko {
    T zawartosc;
public:
    Pudelko(T z) : zawartosc(z) {}
    T pobierz() const { return zawartosc; }
};

int m = maks(3, 7);                 // T = int
std::string s = maks<std::string>("ala", "kot");
Pudelko<double> p(2.5);
```

Różnica: C++ generuje **osobną kopię kodu** dla każdego użytego typu podczas kompilacji (*instancjonowanie szablonu*); szablon sprawdza się dopiero przy użyciu, więc błędy bywają długie i nieczytelne. Od C++20 ograniczenia zapisuje się **konceptami** (`template <std::integral T>`). Biblioteka **STL** (`vector<T>`, `map<K,V>`, `sort`) jest w całości oparta na szablonach.

## Generyki w Javie

```java
List<Integer> lista = new ArrayList<>();     // typy proste przez klasy opakowujące
public static <T extends Comparable<T>> T maks(List<T> l) { ... }
```

Java usuwa informację o typie po kompilacji (**type erasure**), więc nie można np. napisać `new T()` ani używać typów prostych (`List<int>` — błąd).

## Na egzaminie

- Generyki/szablony = jeden kod dla wielu typów **z kontrolą typów**.
- Składnia C#: `class Stos<T>`, `void Metoda<T>(T x)`, użycie `new Stos<int>()`.
- Ograniczenia: `where T : IComparable<T>`, `class`, `struct`, `new()`.
- C++: `template <typename T>`; STL opiera się na szablonach.
- Przewaga nad `object`: brak rzutowań, błędy wykrywane podczas kompilacji, brak boxingu.

## Sprawdź się

1. Jaka jest główna zaleta `List<int>` nad listą przechowującą `object`?
2. Dlaczego w metodzie `Maks<T>` potrzebne jest ograniczenie `where T : IComparable<T>`?
3. Zapisz nagłówek ogólnej klasy `Magazyn` z jednym parametrem typu, który musi być klasą z konstruktorem bezparametrowym.
4. Jak w C++ zadeklarować szablon funkcji `zamien` dla dowolnego typu?
5. Czy w Javie można utworzyć `ArrayList<int>`?

**Odpowiedzi:** 1. Kontrola typów w czasie kompilacji, brak rzutowania i brak boxingu (lepsza wydajność). 2. Żeby wolno było porównywać elementy metodą `CompareTo` — bez ograniczenia kompilator nie wie, że typ ją ma. 3. `public class Magazyn<T> where T : class, new()`. 4. `template <typename T> void zamien(T& a, T& b)`. 5. Nie — trzeba użyć klasy opakowującej: `ArrayList<Integer>`.

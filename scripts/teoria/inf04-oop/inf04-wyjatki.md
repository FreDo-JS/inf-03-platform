**W skrócie:** **wyjątek** to obiekt opisujący błąd, który wystąpił w czasie działania programu (dzielenie przez zero, zły format liczby, brak pliku). Kod, który może zawieść, umieszcza się w bloku **`try`**; **`catch`** przechwytuje wyjątek określonego typu i go obsługuje; **`finally`** wykonuje się **zawsze** (np. zamknięcie pliku); **`throw`** zgłasza wyjątek. Nieobsłużony wyjątek kończy program. Wyjątki służą do sytuacji **wyjątkowych** — zwykłej walidacji danych lepiej dokonać warunkiem (`TryParse`).

## Składnia

```csharp
try
{
    Console.Write("Podaj liczbę: ");
    int a = int.Parse(Console.ReadLine()!);
    Console.Write("Podaj dzielnik: ");
    int b = int.Parse(Console.ReadLine()!);
    Console.WriteLine($"Wynik: {a / b}");
}
catch (FormatException)
{
    Console.WriteLine("To nie jest liczba całkowita.");
}
catch (DivideByZeroException)
{
    Console.WriteLine("Nie można dzielić przez zero.");
}
catch (Exception ex)                 // wszystkie pozostałe — ZAWSZE na końcu
{
    Console.WriteLine("Nieoczekiwany błąd: " + ex.Message);
}
finally
{
    Console.WriteLine("Koniec obliczeń.");   // wykona się zawsze
}
```

Zasady:
- bloki `catch` sprawdzane są **od góry**; wykona się **pierwszy pasujący**,
- dlatego **bardziej szczegółowe typy wyżej**, ogólny `Exception` na końcu (odwrotna kolejność to błąd kompilacji CS0160),
- `finally` wykona się nawet po `return` w `try` — służy do zwalniania zasobów,
- dopuszczalne kombinacje: `try-catch`, `try-finally`, `try-catch-finally`.

## Hierarchia wyjątków (wybór)

```text
System.Exception
├── SystemException
│   ├── ArithmeticException
│   │   ├── DivideByZeroException
│   │   └── OverflowException
│   ├── FormatException
│   ├── IndexOutOfRangeException
│   ├── NullReferenceException
│   ├── InvalidCastException
│   ├── InvalidOperationException
│   ├── ArgumentException
│   │   ├── ArgumentNullException
│   │   └── ArgumentOutOfRangeException
│   ├── IO.IOException
│   │   ├── FileNotFoundException
│   │   └── DirectoryNotFoundException
│   └── KeyNotFoundException
└── (wyjątki własne aplikacji)
```

| Wyjątek | Kiedy powstaje |
|---|---|
| `FormatException` | `int.Parse("abc")` |
| `DivideByZeroException` | dzielenie **całkowite** przez 0 (dla `double` wynik to nieskończoność, bez wyjątku!) |
| `OverflowException` | przepełnienie w bloku `checked`, `Convert.ToByte(300)` |
| `IndexOutOfRangeException` | indeks poza tablicą |
| `ArgumentOutOfRangeException` | indeks poza listą, zły argument metody |
| `NullReferenceException` | wywołanie metody na `null` |
| `InvalidCastException` | nieudane rzutowanie `(Samochod)rower` |
| `InvalidOperationException` | operacja niedozwolona w obecnym stanie (np. `Pop` z pustego stosu, zmiana kolekcji w `foreach`) |
| `KeyNotFoundException` | brak klucza w słowniku |
| `FileNotFoundException` | brak pliku |

## Obiekt wyjątku

```csharp
catch (Exception ex)
{
    Console.WriteLine(ex.Message);      // opis błędu
    Console.WriteLine(ex.GetType());    // typ, np. System.FormatException
    Console.WriteLine(ex.StackTrace);   // gdzie wystąpił (do logów, nie dla użytkownika)
    Console.WriteLine(ex.InnerException?.Message);  // przyczyna pierwotna
}
```

## Zgłaszanie wyjątków — throw

```csharp
public void Wyplac(decimal kwota)
{
    if (kwota <= 0)
        throw new ArgumentOutOfRangeException(nameof(kwota), "Kwota musi być dodatnia.");
    if (kwota > Saldo)
        throw new InvalidOperationException("Brak wystarczających środków.");
    Saldo -= kwota;
}
```

**Ponowne zgłoszenie** w `catch`:

```csharp
catch (IOException ex)
{
    Log(ex);
    throw;          // DOBRZE — zachowuje oryginalny ślad stosu
    // throw ex;    // ŹLE — gubi informację, gdzie błąd powstał
}
```

**Filtr wyjątku** (`when`):

```csharp
catch (HttpRequestException ex) when (ex.StatusCode == System.Net.HttpStatusCode.NotFound)
{
    Console.WriteLine("Nie znaleziono zasobu.");
}
```

## Własne wyjątki

```csharp
public class BrakSrodkowException : Exception
{
    public decimal Brakuje { get; }

    public BrakSrodkowException(decimal brakuje)
        : base($"Brakuje {brakuje:C} na koncie.")
    {
        Brakuje = brakuje;
    }
}

// użycie
if (kwota > Saldo) throw new BrakSrodkowException(kwota - Saldo);

try { konto.Wyplac(500); }
catch (BrakSrodkowException ex) { Console.WriteLine(ex.Message); }
```

Konwencja: nazwa kończy się na **`Exception`**, klasa dziedziczy po `Exception` (lub bardziej szczegółowym wyjątku).

## Zwalnianie zasobów — using

`using` gwarantuje wywołanie `Dispose()` (zamknięcie pliku, połączenia) nawet przy wyjątku — to skrót dla `try-finally`.

```csharp
try
{
    using var czytnik = new StreamReader("dane.txt");   // zamknie się automatycznie
    string? linia;
    while ((linia = czytnik.ReadLine()) != null)
        Console.WriteLine(linia);
}
catch (FileNotFoundException)
{
    Console.WriteLine("Nie znaleziono pliku dane.txt");
}
```

## Wyjątki czy warunki?

| Sytuacja | Lepiej |
|---|---|
| użytkownik może wpisać tekst zamiast liczby | `int.TryParse` (warunek) |
| klucz może nie istnieć w słowniku | `TryGetValue` |
| plik może nie istnieć | `File.Exists` + obsługa wyjątku (plik mógł zniknąć w międzyczasie) |
| zerwane połączenie sieciowe, brak dysku | wyjątek |
| błąd programisty (null tam, gdzie nie powinno być) | wyjątek — i poprawka kodu |

Wyjątki są **kosztowne** wydajnościowo i nie powinny sterować normalnym przebiegiem programu.

## Dobre praktyki

- Łap **konkretne** wyjątki, które umiesz obsłużyć; nie łap wszystkiego „na ślepo”.
- **Nie zostawiaj pustego `catch { }`** — błąd znika bez śladu.
- Użytkownikowi pokazuj zrozumiały komunikat, szczegóły zapisuj do logu.
- Waliduj argumenty publicznych metod na początku (`ArgumentNullException.ThrowIfNull(x)`).
- W aplikacjach okienkowych i mobilnych nieobsłużony wyjątek zamyka aplikację — obsługuj błędy w procedurach zdarzeń.

## Porównanie z innymi językami

| Język | Składnia | Różnice |
|---|---|---|
| Java | `try / catch / finally`, `throw new ...` | wyjątki **kontrolowane** (checked) — trzeba je obsłużyć lub zadeklarować `throws` |
| C++ | `try / catch (const std::exception& e)` / `throw` | brak `finally` — zasoby zwalnia destruktor (RAII); można rzucić dowolny typ |
| JavaScript | `try / catch (e) / finally`, `throw new Error()` | jeden blok `catch`, rozróżnianie przez `instanceof` |
| Python | `try / except / else / finally`, `raise` | |

## Na egzaminie

- `try` — kod ryzykowny, `catch` — obsługa, `finally` — zawsze, `throw` — zgłoszenie.
- Kolejność `catch`: od szczegółowych do ogólnego `Exception`.
- `int.Parse("x")` → `FormatException`; dzielenie całkowite przez 0 → `DivideByZeroException`.
- Własny wyjątek: klasa dziedzicząca po `Exception`, nazwa kończy się na `Exception`.

## Sprawdź się

1. Co wypisze program, jeśli w `try` wystąpi `FormatException`, a są bloki `catch (FormatException)` i `finally`?
2. Dlaczego `catch (Exception)` nie może stać przed `catch (FormatException)`?
3. Jaki wyjątek zgłosi `int[] t = new int[3]; t[3] = 1;`?
4. Czy `double x = 5.0 / 0;` zgłasza wyjątek?
5. Czym różni się `throw;` od `throw ex;` w bloku `catch`?

**Odpowiedzi:** 1. Komunikat z bloku `catch (FormatException)`, a następnie komunikat z `finally`. 2. Ogólny `Exception` przechwyciłby wszystko, więc szczegółowy blok byłby nieosiągalny (błąd kompilacji). 3. `IndexOutOfRangeException`. 4. Nie — wynik to `double.PositiveInfinity`. 5. `throw;` zachowuje oryginalny ślad stosu, `throw ex;` go nadpisuje, przez co traci się informację o miejscu powstania błędu.

**W skrócie:** program w C# tworzy się na platformie **.NET** (obecnie .NET 8/9) w **Visual Studio**, **Visual Studio Code** lub z linii poleceń (`dotnet`). Kod C# jest **kompilowany** do języka pośredniego **IL**, a przy uruchomieniu środowisko **CLR** zamienia go na kod maszynowy (kompilacja **JIT**). Na egzaminie praktycznym pierwsza część zadania to zwykle **aplikacja konsolowa** — trzeba sprawnie utworzyć projekt, napisać kod w `Program.cs`, skompilować, uruchomić i zrobić zrzut ekranu z wynikiem.

## Platforma .NET — pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **.NET** | platforma (dawniej .NET Core); wieloplatformowa: Windows, Linux, macOS |
| **.NET Framework** | starsza wersja tylko dla Windows (4.8) — w nowych projektach nie wybieramy |
| **SDK** | narzędzia do tworzenia programów (kompilator, `dotnet`) |
| **Runtime** | środowisko potrzebne do uruchamiania gotowych programów |
| **CLR** | Common Language Runtime — maszyna wykonująca kod, zarządza pamięcią (**garbage collector**), wyjątkami, bezpieczeństwem typów |
| **IL / CIL / MSIL** | język pośredni, do którego kompiluje się C# |
| **JIT** | Just-In-Time — kompilacja IL do kodu maszynowego podczas działania |
| **Assembly (zestaw)** | wynik kompilacji: plik `.dll` lub `.exe` |
| **NuGet** | menedżer pakietów (bibliotek) dla .NET |

```text
Program.cs  --(kompilator csc / Roslyn)-->  MojaApka.dll (kod IL)  --(CLR + JIT)-->  kod maszynowy
```

## Tworzenie projektu w Visual Studio

1. **Utwórz nowy projekt** → szablon **Aplikacja konsolowa** (*Console App*) dla C#. Uwaga: nie wybierać „Aplikacja konsolowa (.NET Framework)”, jeśli zadanie nie wymaga.
2. Podaj **nazwę projektu** i **lokalizację** — na egzaminie dokładnie taką, jak w arkuszu (np. folder z numerem PESEL).
3. Wybierz wersję .NET.
4. Opcjonalnie zaznacz „Nie używaj instrukcji najwyższego poziomu” — wtedy szablon wygeneruje klasyczną klasę `Program` z metodą `Main`.
5. **Uruchomienie**: `F5` (z debugowaniem) lub **`Ctrl+F5`** (bez debugowania — okno konsoli nie zamyka się od razu).
6. **Kompilacja**: menu Kompilowanie → Kompiluj rozwiązanie (`Ctrl+Shift+B`). Błędy w oknie **Lista błędów**.

Struktura: **rozwiązanie** (`.sln`) zawiera jeden lub więcej **projektów** (`.csproj`). Pliki wynikowe trafiają do `bin\Debug\net8.0\` (lub `bin\Release\…`).

## Linia poleceń (dotnet CLI)

```bash
dotnet new console -n Kalkulator   # nowy projekt konsolowy w folderze Kalkulator
cd Kalkulator
dotnet build                       # kompilacja
dotnet run                         # kompilacja + uruchomienie
dotnet run -- 5 7                  # przekazanie argumentów do programu
dotnet publish -c Release          # wersja do wdrożenia
dotnet add package Newtonsoft.Json # dodanie pakietu NuGet
```

## Budowa programu

Klasyczna postać (pełna):

```csharp
using System;                      // dołączenie przestrzeni nazw

namespace Kalkulator               // przestrzeń nazw projektu
{
    internal class Program
    {
        static void Main(string[] args)    // punkt wejścia programu
        {
            Console.WriteLine("Witaj!");
        }
    }
}
```

Nowa postać — **instrukcje najwyższego poziomu** (top-level statements, od C# 9). Kompilator sam „opakowuje” kod w klasę i `Main`:

```csharp
Console.WriteLine("Witaj!");
```

Obie wersje działają tak samo. Własne metody pomocnicze w wersji top-level zapisuje się pod kodem głównym (jako funkcje lokalne) albo w osobnych klasach.

| Element | Rola |
|---|---|
| `using` | skraca nazwy — zamiast `System.Console` piszemy `Console` |
| `namespace` | grupuje klasy, zapobiega konfliktom nazw |
| `class Program` | klasa zawierająca punkt wejścia |
| `static void Main(string[] args)` | od tej metody zaczyna się wykonanie; `args` — argumenty z linii poleceń |
| `;` | kończy instrukcję |
| `{ }` | blok kodu |
| `//`, `/* */`, `///` | komentarz jednowierszowy, wielowierszowy, dokumentacyjny XML |

C# **rozróżnia wielkość liter**: `Main` to nie `main`, `Console` to nie `console`.

## Wejście i wyjście konsoli

```csharp
Console.Write("Podaj imię: ");          // bez nowej linii
string? imie = Console.ReadLine();      // wczytuje wiersz tekstu (może zwrócić null)

Console.Write("Podaj wiek: ");
int wiek = int.Parse(Console.ReadLine()!);   // zamiana tekstu na liczbę

Console.WriteLine("Cześć " + imie);             // konkatenacja
Console.WriteLine($"{imie} ma {wiek} lat");      // interpolacja — najwygodniejsza
Console.WriteLine("{0} ma {1} lat", imie, wiek); // formatowanie złożone
Console.WriteLine($"Średnia: {4.5678:F2}");      // 4,57 — dwa miejsca po przecinku
```

Bezpieczne wczytanie liczby:

```csharp
int n;
Console.Write("Podaj liczbę: ");
while (!int.TryParse(Console.ReadLine(), out n))
    Console.Write("To nie jest liczba, spróbuj ponownie: ");
```

Przydatne: `Console.ReadKey()` (czeka na klawisz), `Console.Clear()`, `Console.ForegroundColor = ConsoleColor.Green;`, `Console.OutputEncoding = System.Text.Encoding.UTF8;` (polskie znaki).

**Przecinek czy kropka?** `double.Parse("3.5")` na polskich ustawieniach regionalnych zgłosi błąd, bo separatorem jest przecinek. Rozwiązanie: wpisywać `3,5` albo użyć `double.Parse(s, CultureInfo.InvariantCulture)`.

## Typowe błędy kompilacji

| Komunikat (skrót) | Przyczyna |
|---|---|
| CS1002: oczekiwano `;` | brak średnika |
| CS0103: nazwa nie istnieje w bieżącym kontekście | literówka, zmienna spoza zakresu, brak `using` |
| CS0029 / CS0266: nie można niejawnie przekonwertować typu | np. `int x = 3.5;` — potrzebne rzutowanie |
| CS0165: użycie nieprzypisanej zmiennej lokalnej | zmienna bez wartości początkowej |
| CS0161: nie wszystkie ścieżki zwracają wartość | brak `return` w którejś gałęzi |
| CS5001: brak statycznej metody Main | zła nazwa `main` lub dwie wersje programu w projekcie |

**Ostrzeżenia** (np. o możliwym `null`) nie blokują kompilacji, błędy — tak.

## Na egzaminie

- Szablon: **Aplikacja konsolowa** (.NET), nazwa i lokalizacja zgodnie z arkuszem.
- `Ctrl+F5` — uruchomienie bez debugowania, konsola nie znika.
- Punkt wejścia: `static void Main(string[] args)` lub instrukcje najwyższego poziomu.
- Wczytywanie: `Console.ReadLine()` + `int.Parse` / `int.TryParse`.
- Zrzut ekranu z działania programu dołącza się do dokumentacji.

## Sprawdź się

1. Do jakiej postaci kompilowany jest kod C# i co ją wykonuje?
2. Jaka metoda jest punktem wejścia programu konsolowego w C#?
3. Którym poleceniem z linii poleceń utworzysz nowy projekt konsolowy?
4. Co zwraca `Console.ReadLine()` i jak zamienić wynik na liczbę całkowitą bez ryzyka wyjątku?
5. Czym różni się uruchomienie przez F5 od Ctrl+F5?

**Odpowiedzi:** 1. Do języka pośredniego IL, wykonywanego przez CLR z kompilacją JIT do kodu maszynowego. 2. `static void Main(string[] args)` (lub instrukcje najwyższego poziomu). 3. `dotnet new console -n Nazwa`. 4. Tekst (`string`, może być `null`); `int.TryParse(tekst, out int n)`. 5. F5 uruchamia z debugerem (działają punkty przerwania), Ctrl+F5 bez debugera i nie zamyka okna konsoli po zakończeniu.

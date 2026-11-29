**W skrócie:** **biblioteka standardowa** to zestaw gotowych klas i funkcji dostarczanych razem z językiem — w .NET to **BCL** (Base Class Library): kolekcje, napisy, matematyka, daty, pliki, sieć, JSON, LINQ. Czego nie ma w bibliotece standardowej, dodaje się jako **pakiet** z menedżera pakietów: w .NET to **NuGet**, w JavaScripcie **npm**, w Pythonie **pip**, w Javie Maven/Gradle. Dobry programista najpierw sprawdza, czy rozwiązanie jest już w bibliotece standardowej, a dodając pakiet, ocenia jego **licencję, popularność i aktualność**.

## Przestrzenie nazw .NET, które warto znać

| Przestrzeń nazw | Zawartość |
|---|---|
| `System` | typy podstawowe, `Console`, `Math`, `Convert`, `DateTime`, `Random`, `Exception` |
| `System.Collections.Generic` | `List`, `Dictionary`, `HashSet`, `Queue`, `Stack` |
| `System.Linq` | zapytania LINQ do kolekcji |
| `System.Text` | `StringBuilder`, kodowania (`Encoding.UTF8`) |
| `System.Text.RegularExpressions` | wyrażenia regularne (`Regex`) |
| `System.Text.Json` | serializacja JSON |
| `System.IO` | pliki i katalogi: `File`, `Directory`, `Path`, `StreamReader` |
| `System.Net.Http` | `HttpClient` — zapytania HTTP |
| `System.Threading.Tasks` | `Task`, `async`/`await` |
| `System.Globalization` | `CultureInfo` — formatowanie liczb i dat |
| `System.Diagnostics` | `Stopwatch`, `Debug`, `Process` |

W nowych projektach część z nich jest dołączona **niejawnie** (*implicit usings*), więc `using System;` itp. nie trzeba pisać.

## Najczęściej używane klasy

### Math

```csharp
Math.Sqrt(16);        // 4
Math.Pow(2, 10);      // 1024
Math.Abs(-5);         // 5
Math.Round(2.567, 2); // 2,57
Math.Floor(2.9);      // 2
Math.Ceiling(2.1);    // 3
Math.Max(3, 8);       // 8
Math.PI;              // 3,14159...
```

### String i StringBuilder

```csharp
string s = "  Ala ma kota  ";
s.Trim().ToUpper();                 // "ALA MA KOTA"
s.Contains("kot");                  // true
s.Split(' ', StringSplitOptions.RemoveEmptyEntries);   // ["Ala","ma","kota"]
string.Join(", ", new[] { "a", "b" });                 // "a, b"
s.Replace("kota", "psa");
string.IsNullOrWhiteSpace(s);
s.PadLeft(20, '*');

var sb = new StringBuilder();
for (int i = 0; i < 1000; i++) sb.Append(i).Append(';');
string wynik = sb.ToString();       // wydajne sklejanie w pętli
```

### DateTime i TimeSpan

```csharp
DateTime teraz = DateTime.Now;
DateTime data = new DateTime(2026, 6, 10);
TimeSpan roznica = data - teraz;
Console.WriteLine(roznica.Days);
Console.WriteLine(teraz.ToString("dd.MM.yyyy HH:mm"));
DateTime.TryParse("2026-06-10", out var d);
DateOnly dzien = DateOnly.FromDateTime(teraz);
```

### Pliki

```csharp
File.WriteAllText("wynik.txt", "Linia 1\nLinia 2");
string tresc = File.ReadAllText("wynik.txt");
string[] linie = File.ReadAllLines("dane.csv");
File.AppendAllText("log.txt", "nowy wpis\n");
bool jest = File.Exists("dane.csv");
string sciezka = Path.Combine("dane", "2026", "plik.txt");   // poprawne separatory
```

### LINQ — zapytania do kolekcji

```csharp
var oceny = new List<int> { 5, 3, 4, 6, 2, 5 };

var dobre = oceny.Where(o => o >= 4).ToList();      // filtrowanie
var podwojone = oceny.Select(o => o * 2);           // przekształcenie
double srednia = oceny.Average();
int maks = oceny.Max();
int ile = oceny.Count(o => o == 5);
bool jest = oceny.Any(o => o == 1);
var posort = oceny.OrderByDescending(o => o).ToList();
var unikalne = oceny.Distinct();
var pierwsza = oceny.FirstOrDefault(o => o > 10);   // 0 gdy brak

var uczniowie = new List<(string Imie, string Klasa, double Sr)> { /* ... */ };
var wgKlas = uczniowie.GroupBy(u => u.Klasa)
                      .Select(g => new { Klasa = g.Key, Srednia = g.Average(u => u.Sr) });
```

Na egzaminie: jeżeli arkusz każe **samodzielnie** zaimplementować algorytm (sortowanie, wyszukiwanie, średnia), nie wolno zastąpić go LINQ.

### JSON

```csharp
using System.Text.Json;

record Produkt(string Nazwa, decimal Cena);

string json = JsonSerializer.Serialize(new Produkt("Mysz", 49.99m));
// {"Nazwa":"Mysz","Cena":49.99}
var p = JsonSerializer.Deserialize<Produkt>(json);
```

### Regex

```csharp
bool poprawnyKod = Regex.IsMatch("31-042", @"^\d{2}-\d{3}$");
```

## Pakiety NuGet

**NuGet** to menedżer pakietów .NET (repozytorium nuget.org). Pakiet to skompresowana biblioteka (`.nupkg`) z metadanymi i zależnościami.

Dodawanie pakietu:
- **Visual Studio**: prawy klik na projekt → **Zarządzaj pakietami NuGet** → Przeglądaj → Zainstaluj,
- **konsola menedżera pakietów**: `Install-Package Newtonsoft.Json`,
- **CLI**: `dotnet add package Newtonsoft.Json`.

Wpis trafia do pliku projektu `.csproj`:

```xml
<ItemGroup>
  <PackageReference Include="Newtonsoft.Json" Version="13.0.3" />
</ItemGroup>
```

Przy `dotnet restore` / `dotnet build` pakiety są pobierane automatycznie — do repozytorium **nie** dodaje się katalogów `bin` i `obj`.

Popularne pakiety: `Newtonsoft.Json` (JSON), `Microsoft.EntityFrameworkCore` (ORM, bazy danych), `Dapper` (lekki dostęp do bazy), `xunit` / `NUnit` / `MSTest` (testy), `Moq` (atrapy w testach), `Serilog` (logowanie), `CommunityToolkit.Mvvm` (MVVM w MAUI/WPF), `sqlite-net-pcl` (SQLite w MAUI).

## Menedżery pakietów w innych ekosystemach

| Ekosystem | Menedżer | Plik z zależnościami | Polecenie |
|---|---|---|---|
| .NET | NuGet | `.csproj` | `dotnet add package X` |
| JavaScript / React | npm, yarn, pnpm | `package.json` (+ `package-lock.json`) | `npm install axios` |
| Python | pip | `requirements.txt` | `pip install numpy` |
| Java | Maven, Gradle | `pom.xml`, `build.gradle` | — |
| C++ | vcpkg, Conan | `vcpkg.json`, `conanfile.txt` | `vcpkg install fmt` |

## Wersjonowanie semantyczne (SemVer)

Wersja **MAJOR.MINOR.PATCH**, np. `13.0.3`:
- **MAJOR** — zmiany niezgodne wstecz (może popsuć twój kod),
- **MINOR** — nowe funkcje zgodne wstecz,
- **PATCH** — poprawki błędów.

W npm `^1.4.2` pozwala na aktualizacje do `<2.0.0`, `~1.4.2` — do `<1.5.0`. **Plik blokady** (`package-lock.json`) zapisuje dokładne wersje, by wszyscy w zespole mieli to samo.

## Jak wybrać bibliotekę

- **licencja** zgodna z projektem (MIT/Apache — zwykle bezpieczne; GPL — ostrożnie w projektach zamkniętych),
- **aktywność**: data ostatniej wersji, reagowanie na zgłoszenia,
- **popularność**: liczba pobrań, gwiazdki,
- **dokumentacja** i przykłady,
- **bezpieczeństwo**: znane podatności (`dotnet list package --vulnerable`, `npm audit`),
- **rozmiar i liczba zależności** — każda zależność to potencjalny problem.

## Na egzaminie

- BCL w .NET: `System`, `System.Collections.Generic`, `System.Linq`, `System.IO`, `System.Text`.
- Pakiety w .NET instaluje **NuGet** (`dotnet add package`), w JS — **npm** (`npm install`).
- `using` dołącza przestrzeń nazw, pakiet dodaje bibliotekę do projektu — to dwie różne rzeczy.
- SemVer: MAJOR.MINOR.PATCH.

## Sprawdź się

1. Jaką klasę z biblioteki standardowej wykorzystasz do wydajnego sklejania tekstu w pętli?
2. Jak dodać pakiet `Newtonsoft.Json` do projektu z linii poleceń?
3. Co oznacza zmiana wersji pakietu z `2.4.1` na `3.0.0`?
4. W której przestrzeni nazw są `List` i `Dictionary`?
5. Dlaczego do repozytorium Git nie dodaje się katalogu `node_modules` ani `bin`/`obj`?

**Odpowiedzi:** 1. `StringBuilder` (System.Text). 2. `dotnet add package Newtonsoft.Json`. 3. Zmiana MAJOR — mogą być zmiany niezgodne wstecz. 4. `System.Collections.Generic`. 5. To pliki wynikowe i pobierane zależności — odtwarza się je poleceniem (`npm install`, `dotnet build`) na podstawie pliku z listą zależności.

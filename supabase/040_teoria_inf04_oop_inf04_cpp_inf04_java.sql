-- generuj: inf04-oop,inf04-cpp,inf04-java 040
-- =============================================================================
-- 040_teoria_inf04_oop_inf04_cpp_inf04_java.sql — teoria do podtematów: inf04-oop, inf04-cpp, inf04-java
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   inf04-oop: inf04-biblioteki, inf04-csharp-algorytmy, inf04-csharp-dostep, inf04-csharp-klasy, inf04-csharp-skladnia, inf04-csharp-start, inf04-kompilacja, inf04-konstruktory, inf04-oop-filary, inf04-statyczne, inf04-szablony, inf04-wirtualne, inf04-wyjatki
--   inf04-cpp: inf04-cpp-dziedziczenie, inf04-cpp-funkcje, inf04-cpp-klasy, inf04-cpp-start, inf04-cpp-sterowanie, inf04-cpp-stl, inf04-cpp-tablice, inf04-cpp-typy
--   inf04-java: inf04-java-klasy, inf04-java-kolekcje, inf04-java-okna, inf04-java-oop, inf04-java-start, inf04-java-sterowanie, inf04-java-typy, inf04-java-wyjatki
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 040.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$inf04-biblioteki$t0$, $t0$**W skrócie:** **biblioteka standardowa** to zestaw gotowych klas i funkcji dostarczanych razem z językiem — w .NET to **BCL** (Base Class Library): kolekcje, napisy, matematyka, daty, pliki, sieć, JSON, LINQ. Czego nie ma w bibliotece standardowej, dodaje się jako **pakiet** z menedżera pakietów: w .NET to **NuGet**, w JavaScripcie **npm**, w Pythonie **pip**, w Javie Maven/Gradle. Dobry programista najpierw sprawdza, czy rozwiązanie jest już w bibliotece standardowej, a dodając pakiet, ocenia jego **licencję, popularność i aktualność**.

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

**Odpowiedzi:** 1. `StringBuilder` (System.Text). 2. `dotnet add package Newtonsoft.Json`. 3. Zmiana MAJOR — mogą być zmiany niezgodne wstecz. 4. `System.Collections.Generic`. 5. To pliki wynikowe i pobierane zależności — odtwarza się je poleceniem (`npm install`, `dotnet build`) na podstawie pliku z listą zależności.$t0$),
  ($t0$inf04-csharp-algorytmy$t0$, $t0$**W skrócie:** pierwsza część egzaminu praktycznego INF.04 to zwykle **aplikacja konsolowa z algorytmem**: sprawdzenie palindromu, odwrócenie napisu, liczby pierwsze, NWD, silnia, ciąg Fibonacciego, sito Eratostenesa, sortowanie, wyszukiwanie, zamiana systemów liczbowych. Często arkusz wymaga, by algorytm był w osobnej **funkcji (metodzie)** z określonymi parametrami, czasem **rekurencyjnej**, i zabrania gotowych funkcji bibliotecznych. **Rekurencja** to wywołanie funkcji przez samą siebie — zawsze musi mieć **warunek zakończenia** (przypadek bazowy).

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

**Odpowiedzi:** 1. `n <= 1` → zwraca 1. 2. Jeśli n = a·b i oba czynniki byłyby większe od √n, iloczyn przekroczyłby n — więc co najmniej jeden dzielnik jest ≤ √n. 3. 12: (84, 36) → (36, 12) → (12, 0) → wynik 12. 4. 2⁵ − 1 = 31. 5. `"tok"`: OdwrocRek("kot") = OdwrocRek("ot") + 'k' = (OdwrocRek("t") + 'o') + 'k' = "t" + "o" + "k".$t0$),
  ($t0$inf04-csharp-dostep$t0$, $t0$**W skrócie:** **kwalifikatory (modyfikatory) dostępu** określają, **skąd** wolno odwołać się do klasy lub jej składnika. `public` — zewsząd, `private` — tylko z wnętrza tej samej klasy, `protected` — z tej klasy i z **klas pochodnych**, `internal` — z całego projektu (zestawu). Służą **hermetyzacji**: obiekt ukrywa szczegóły i pilnuje poprawności swoich danych, a na zewnątrz udostępnia tylko przemyślany interfejs. Domyślnie składniki klasy w C# są **prywatne**.

## Modyfikatory w C#

| Modyfikator | Ta sama klasa | Klasa pochodna (ten sam projekt) | Inna klasa w projekcie | Klasa pochodna w innym projekcie | Inny projekt |
|---|---|---|---|---|---|
| `public` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `protected internal` | ✔ | ✔ | ✔ | ✔ | ✘ |
| `internal` | ✔ | ✔ | ✔ | ✘ | ✘ |
| `protected` | ✔ | ✔ | ✘ | ✔ | ✘ |
| `private protected` | ✔ | ✔ | ✘ | ✘ | ✘ |
| `private` | ✔ | ✘ | ✘ | ✘ | ✘ |

Na egzaminie liczą się przede wszystkim trzy: **public**, **protected**, **private**.

### Wartości domyślne

| Element | Domyślny dostęp |
|---|---|
| składnik klasy lub struktury (pole, metoda, właściwość) | `private` |
| klasa najwyższego poziomu (nie zagnieżdżona) | `internal` |
| składnik interfejsu | `public` |
| element wyliczenia `enum` | `public` |

Dobra praktyka: **zawsze pisz modyfikator jawnie** — kod jest czytelniejszy.

## Przykład

```csharp
public class Konto
{
    private decimal saldo;                 // tylko ta klasa
    protected string numer;                // ta klasa i pochodne
    public string Wlasciciel { get; }      // wszyscy

    public Konto(string wlasciciel, string numer)
    {
        Wlasciciel = wlasciciel;
        this.numer = numer;
    }

    public decimal Saldo => saldo;         // odczyt dla wszystkich

    public void Wplac(decimal kwota)
    {
        if (kwota <= 0) throw new ArgumentException("Kwota musi być dodatnia");
        saldo += kwota;
        Zapisz("wpłata", kwota);
    }

    protected void ZmienSaldo(decimal o) => saldo += o;   // dla klas pochodnych

    private void Zapisz(string typ, decimal kwota)        // szczegół wewnętrzny
        => Console.WriteLine($"[{numer}] {typ}: {kwota}");
}

public class KontoOszczednosciowe : Konto
{
    public decimal Oprocentowanie { get; set; } = 0.05m;

    public KontoOszczednosciowe(string w, string n) : base(w, n) { }

    public void DopiszOdsetki()
    {
        ZmienSaldo(Saldo * Oprocentowanie);   // OK — protected
        Console.WriteLine(numer);             // OK — protected
        // saldo += 1;                        // BŁĄD — private w klasie bazowej
        // Zapisz("x", 1);                    // BŁĄD — private
    }
}

// w innej klasie, np. Program
var k = new Konto("Ola", "PL01");
k.Wplac(100);              // OK — public
Console.WriteLine(k.Saldo);// OK
// k.saldo = 1000000;      // BŁĄD CS0122: niedostępny z powodu poziomu ochrony
// k.numer = "X";          // BŁĄD — protected
```

## Hermetyzacja (enkapsulacja)

**Hermetyzacja** to ukrywanie wewnętrznego stanu obiektu i udostępnianie go tylko przez kontrolowane metody i właściwości.

Korzyści:
- **ochrona poprawności danych** — saldo nie stanie się ujemne, wiek nie będzie −5,
- **swoboda zmian implementacji** — można zmienić sposób przechowywania danych bez psucia kodu, który używa klasy,
- **prostszy interfejs** — użytkownik klasy widzi tylko to, czego potrzebuje,
- łatwiejsze **testowanie i debugowanie** — dane zmieniają się w znanych miejscach.

### Metody dostępowe (getter i setter)

W innych językach (Java, C++) zamiast właściwości pisze się metody `getX()` / `setX()`. W C# ich rolę pełnią **właściwości**:

```csharp
// styl Java / C++
private int wiek;
public int GetWiek() { return wiek; }
public void SetWiek(int w) { if (w >= 0) wiek = w; }

// styl C# — właściwość
private int wiek;
public int Wiek
{
    get => wiek;
    set => wiek = value >= 0 ? value : throw new ArgumentException("Wiek ujemny");
}
```

Różne poziomy dostępu dla get i set:

```csharp
public int Punkty { get; private set; }      // każdy czyta, zmienia tylko klasa
public string Haslo { private get; set; }    // rzadko: tylko zapis z zewnątrz
```

## Inne modyfikatory (nie dotyczą dostępu, ale często idą w parze)

| Słowo | Znaczenie |
|---|---|
| `static` | składnik należy do klasy, nie do obiektu |
| `readonly` | pole ustawiane tylko w deklaracji lub konstruktorze |
| `const` | stała czasu kompilacji |
| `sealed` | klasy nie można dziedziczyć / metody nie można dalej nadpisywać |
| `abstract` | klasa niepełna / metoda bez implementacji |
| `virtual` / `override` | metoda może / jest nadpisywana w klasie pochodnej |

## Porównanie z innymi językami

| Język | Domyślny dostęp składnika klasy | Uwagi |
|---|---|---|
| **C#** | `private` | `internal` = w obrębie zestawu |
| **Java** | pakietowy (bez słowa kluczowego) | `protected` daje też dostęp w całym pakiecie |
| **C++** | `private` w `class`, `public` w `struct` | sekcje `public:`, `protected:`, `private:`; dziedziczenie też ma modyfikator |
| **JavaScript** | publiczny | pola prywatne z `#`: `#saldo` |
| **Python** | publiczny | konwencja `_nazwa`, „ukrywanie” przez `__nazwa` |

## Typowe błędy

- Wszystkie pola `public` — brak kontroli nad danymi.
- Getter zwracający **prywatną listę** — ktoś z zewnątrz może ją zmodyfikować. Lepiej udostępnić `IReadOnlyList` lub kopię:
  ```csharp
  private readonly List<int> oceny = new();
  public IReadOnlyList<int> Oceny => oceny;
  ```
- `protected` na polach „na wszelki wypadek” — klasy pochodne zaczynają zależeć od szczegółów implementacji; lepiej `protected` metody.

## Na egzaminie

- `public` — wszędzie, `protected` — klasa i pochodne, `private` — tylko klasa.
- Domyślnie składnik klasy w C# jest **prywatny**.
- Hermetyzacja: pola prywatne + publiczne właściwości/metody z walidacją.
- Błąd CS0122 = odwołanie do składnika niedostępnego z powodu poziomu ochrony.

## Sprawdź się

1. Pole w klasie zadeklarowano jako `int licznik;`. Jaki ma poziom dostępu?
2. Klasa `Pies` dziedziczy po `Zwierze`. Do których składników `Zwierze` ma dostęp: `public`, `protected`, `private`?
3. Zapisz właściwość `Punkty` typu `int`, którą można odczytać spoza klasy, a zmienić tylko w jej wnętrzu.
4. Podaj dwie korzyści z hermetyzacji.
5. Dlaczego zwrócenie z właściwości prywatnej `List` może łamać hermetyzację?

**Odpowiedzi:** 1. `private`. 2. Do `public` i `protected`, nie do `private`. 3. `public int Punkty { get; private set; }`. 4. Np. ochrona poprawności danych przez walidację; możliwość zmiany implementacji bez zmian w kodzie korzystającym z klasy. 5. Bo kod zewnętrzny dostaje odwołanie do tej samej listy i może dodawać lub usuwać elementy z pominięciem walidacji klasy.$t0$),
  ($t0$inf04-csharp-klasy$t0$, $t0$**W skrócie:** **klasa** to szablon opisujący, jakie **dane** (pola, właściwości) i jakie **zachowania** (metody) mają mieć obiekty danego rodzaju. **Obiekt** (instancja) to konkretny egzemplarz klasy utworzony operatorem `new`, z własnymi wartościami pól. **Konstruktor** to specjalna metoda o nazwie klasy, wywoływana przy tworzeniu obiektu — ustawia jego stan początkowy. Na egzaminie praktycznym prawie zawsze trzeba napisać klasę z polami, konstruktorem i metodami według opisu z arkusza.

## Składniki klasy

| Składnik | Opis | Przykład |
|---|---|---|
| **Pole** | zmienna należąca do obiektu | `private string imie;` |
| **Właściwość** | kontrolowany dostęp do danych (get/set) | `public int Wiek { get; set; }` |
| **Metoda** | funkcja należąca do klasy | `public void Przedstaw() { }` |
| **Konstruktor** | inicjalizacja obiektu | `public Osoba(string imie) { }` |
| **Stała / pole tylko do odczytu** | wartość niezmienna | `public const int MaxWiek = 150;` |
| **Zdarzenie** | powiadomienie innych obiektów | `public event EventHandler? Zmieniono;` |

## Przykład kompletnej klasy

```csharp
public class Uczen
{
    // pola prywatne
    private string imie;
    private string nazwisko;
    private readonly List<int> oceny = new();

    // właściwość automatyczna
    public string Klasa { get; set; }

    // właściwość tylko do odczytu, wyliczana
    public string PelneImie => $"{imie} {nazwisko}";

    // konstruktor
    public Uczen(string imie, string nazwisko, string klasa)
    {
        this.imie = imie;           // this odróżnia pole od parametru o tej samej nazwie
        this.nazwisko = nazwisko;
        Klasa = klasa;
    }

    // metody
    public void DodajOcene(int ocena)
    {
        if (ocena < 1 || ocena > 6)
            throw new ArgumentOutOfRangeException(nameof(ocena), "Ocena musi być w zakresie 1–6");
        oceny.Add(ocena);
    }

    public double Srednia()
    {
        if (oceny.Count == 0) return 0;
        return oceny.Average();
    }

    public override string ToString() => $"{PelneImie} ({Klasa}), średnia {Srednia():F2}";
}
```

Użycie:

```csharp
Uczen u1 = new Uczen("Jan", "Kowalski", "3a");
var u2 = new Uczen("Ola", "Nowak", "3a");   // var — typ z prawej strony
u1.DodajOcene(5);
u1.DodajOcene(4);
Console.WriteLine(u1.Srednia());   // 4,5
Console.WriteLine(u1);             // wywołuje ToString()
```

Każdy obiekt ma **własną kopię pól** — oceny `u1` nie mieszają się z ocenami `u2`.

## Pole a właściwość

```csharp
// pole publiczne — każdy może wpisać cokolwiek (źle)
public int wiek;

// właściwość z walidacją (dobrze)
private int wiek;
public int Wiek
{
    get { return wiek; }
    set
    {
        if (value < 0) throw new ArgumentException("Wiek nie może być ujemny");
        wiek = value;               // value — przypisywana wartość
    }
}

// warianty skrócone
public string Nazwa { get; set; } = "";           // automatyczna z wartością domyślną
public decimal Cena { get; private set; }         // odczyt publiczny, zapis tylko w klasie
public DateTime Utworzono { get; } = DateTime.Now; // tylko do odczytu
public string Kod { get; init; } = "";            // ustawiana tylko przy tworzeniu obiektu
```

Konwencja C#: dane udostępnia się przez **właściwości** (PascalCase), a pola zostają **prywatne** (camelCase, czasem z podkreśleniem `_wiek`).

## Konstruktory

- Nazwa = nazwa klasy, **brak typu zwracanego** (nawet `void`).
- Jeśli nie napiszemy żadnego, kompilator tworzy **konstruktor domyślny** (bezparametrowy). Gdy dopiszemy konstruktor z parametrami — domyślny **znika**.
- Można mieć wiele konstruktorów (**przeciążanie**) różniących się parametrami.
- Jeden konstruktor może wywołać drugi przez `: this(...)`.

```csharp
public class Prostokat
{
    public double A { get; }
    public double B { get; }

    public Prostokat(double a, double b) { A = a; B = b; }
    public Prostokat(double bok) : this(bok, bok) { }   // kwadrat
    public Prostokat() : this(1) { }                     // domyślnie 1x1

    public double Pole() => A * B;
    public double Obwod() => 2 * (A + B);
}

var p = new Prostokat(3, 4);
var k = new Prostokat(5);
```

**Inicjalizator obiektu** — ustawianie właściwości przy tworzeniu bez konstruktora z parametrami:

```csharp
var produkt = new Produkt { Nazwa = "Mysz", Cena = 49.99m };
```

**Konstruktor główny** (C# 12): `public class Punkt(int x, int y) { public int X => x; }`.

## Metody

```csharp
public double Oblicz(double a, double b, char op = '+')   // parametr domyślny
{
    return op switch
    {
        '+' => a + b,
        '-' => a - b,
        '*' => a * b,
        '/' => b != 0 ? a / b : throw new DivideByZeroException(),
        _ => throw new ArgumentException("Nieznany operator")
    };
}
```

- **Typ zwracany** (`void`, gdy nic nie zwraca) + nazwa + lista parametrów.
- **Przeciążanie**: ta sama nazwa, różne parametry (liczba lub typy).
- **Parametry nazwane**: `Oblicz(b: 2, a: 10)`.
- **`ref`** — przekazanie zmiennej przez referencję (metoda może ją zmienić), **`out`** — parametr wyjściowy, który metoda musi ustawić (`int.TryParse(s, out int n)`).
- Typy referencyjne (obiekty) przekazywane są przez wartość **odwołania** — metoda może zmienić stan obiektu.

## this

`this` oznacza **bieżący obiekt**. Używa się go, gdy parametr ma tę samą nazwę co pole, przy przekazywaniu obiektu do innej metody (`rejestr.Dodaj(this)`) i przy wywołaniu innego konstruktora (`: this(...)`).

## Obiekty a referencje

```csharp
var a = new Uczen("Jan", "K", "3a");
var b = a;              // b wskazuje TEN SAM obiekt
b.Klasa = "3b";
Console.WriteLine(a.Klasa);   // 3b

Uczen? c = null;        // brak obiektu
c.Srednia();            // NullReferenceException!
c?.Srednia();           // bezpiecznie: wynik null, brak wyjątku
```

Porównanie `a == b` dla klas sprawdza, czy to **ten sam obiekt**, a nie czy mają te same dane (chyba że to `record` albo klasa nadpisuje `Equals`).

Obiektów nie usuwa się ręcznie — **garbage collector** zwalnia pamięć, gdy nie ma do nich odwołań.

## Klasy w osobnych plikach

Zwyczajowo każda klasa w osobnym pliku o tej samej nazwie (`Uczen.cs`). W Visual Studio: prawy klik na projekt → Dodaj → Klasa. Ta sama przestrzeń nazw (`namespace`) w każdym pliku projektu.

## Na egzaminie

- Klasa = szablon, obiekt = egzemplarz utworzony przez `new`.
- Konstruktor: nazwa klasy, bez typu zwracanego; ustawia stan początkowy.
- Pola prywatne, dostęp przez właściwości lub metody (hermetyzacja).
- `this` — bieżący obiekt; `ToString()` nadpisany = czytelne wypisywanie obiektu.
- Napisanie konstruktora z parametrami usuwa konstruktor domyślny.

## Sprawdź się

1. Czym różni się klasa od obiektu?
2. Co się stanie przy `new Prostokat()`, jeśli klasa ma tylko konstruktor `Prostokat(double a, double b)`?
3. Po co w konstruktorze piszemy `this.imie = imie;`?
4. Zapisz właściwość `Cena`, którą każdy może odczytać, ale zmienić tylko metody klasy.
5. Co wypisze `Console.WriteLine(u1)`, jeśli klasa nie nadpisuje `ToString()`?

**Odpowiedzi:** 1. Klasa jest szablonem (typem), obiekt to konkretny egzemplarz tej klasy z własnymi wartościami pól. 2. Błąd kompilacji — konstruktor domyślny nie istnieje, bo zdefiniowano inny. 3. `this.imie` to pole obiektu, `imie` — parametr; bez `this` przypisalibyśmy parametr do samego siebie. 4. `public decimal Cena { get; private set; }`. 5. Pełną nazwę typu, np. `Szkola.Uczen`.$t0$),
  ($t0$inf04-csharp-skladnia$t0$, $t0$**W skrócie:** podstawa każdego programu to **zmienne** (nazwane miejsca w pamięci o określonym typie), **operatory**, **instrukcje warunkowe** (`if`, `else if`, `else`, `switch`) i **pętle** (`for`, `while`, `do-while`, `foreach`). C# jest językiem **silnie i statycznie typowanym** — typ zmiennej jest znany w czasie kompilacji i nie zmienia się. Pętlę `for` wybiera się, gdy znana jest liczba powtórzeń, `while` — gdy powtarzamy do spełnienia warunku, `do-while` — gdy ciało ma wykonać się **co najmniej raz**.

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

**Odpowiedzi:** 1. 3 i 2. 2. 4 razy: 0, 3, 6, 9. 3. `do-while`. 4. `new Random().Next(1, 101)`. 5. `5 7` — `x++` zwraca 5 i zwiększa do 6, `++x` zwiększa do 7 i zwraca 7.$t0$),
  ($t0$inf04-csharp-start$t0$, $t0$**W skrócie:** program w C# tworzy się na platformie **.NET** (obecnie .NET 8/9) w **Visual Studio**, **Visual Studio Code** lub z linii poleceń (`dotnet`). Kod C# jest **kompilowany** do języka pośredniego **IL**, a przy uruchomieniu środowisko **CLR** zamienia go na kod maszynowy (kompilacja **JIT**). Na egzaminie praktycznym pierwsza część zadania to zwykle **aplikacja konsolowa** — trzeba sprawnie utworzyć projekt, napisać kod w `Program.cs`, skompilować, uruchomić i zrobić zrzut ekranu z wynikiem.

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

**Odpowiedzi:** 1. Do języka pośredniego IL, wykonywanego przez CLR z kompilacją JIT do kodu maszynowego. 2. `static void Main(string[] args)` (lub instrukcje najwyższego poziomu). 3. `dotnet new console -n Nazwa`. 4. Tekst (`string`, może być `null`); `int.TryParse(tekst, out int n)`. 5. F5 uruchamia z debugerem (działają punkty przerwania), Ctrl+F5 bez debugera i nie zamyka okna konsoli po zakończeniu.$t0$),
  ($t0$inf04-kompilacja$t0$, $t0$**W skrócie:** **kompilator** tłumaczy cały kod źródłowy na inny język (maszynowy lub pośredni) **przed** uruchomieniem i zgłasza błędy składni od razu. **Interpreter** wykonuje kod **instrukcja po instrukcji** w czasie działania. Wiele współczesnych języków łączy oba podejścia: C# i Java kompilują się do **kodu pośredniego** (IL, bytecode), który maszyna wirtualna (CLR, JVM) kompiluje „w locie” (**JIT**). Budowanie programu w C/C++ to: **preprocesor → kompilacja → asemblacja → linkowanie**.

## Kompilator a interpreter

| | Kompilator | Interpreter |
|---|---|---|
| Kiedy tłumaczy | przed uruchomieniem, cały program | w trakcie działania, na bieżąco |
| Wynik | plik wykonywalny lub kod pośredni | brak osobnego pliku |
| Wykrywanie błędów składni | wszystkie przed uruchomieniem | dopiero gdy dojdzie do błędnej linii |
| Szybkość działania | wyższa | niższa (choć nowoczesne silniki JIT to niwelują) |
| Przenośność | plik wykonywalny dla konkretnego systemu i procesora | kod działa wszędzie, gdzie jest interpreter |
| Przykłady | C, C++, Rust, Go | Python (CPython, z kompilacją do bytecode), PHP, Bash; JavaScript w silnikach z JIT |

### Rozwiązania mieszane

| Język | Etap 1 | Etap 2 |
|---|---|---|
| **C#** | kompilator (Roslyn, `csc`) → **IL** w `.dll` | **CLR** kompiluje IL metodą **JIT** do kodu maszynowego |
| **Java** | `javac` → **bytecode** w `.class` | **JVM** interpretuje i kompiluje JIT |
| **JavaScript** | — | silnik (V8, SpiderMonkey) interpretuje i optymalizuje JIT |
| **Python** | kompilacja do bytecode `.pyc` | interpreter maszyny wirtualnej |

Zaleta kodu pośredniego: **przenośność** (ten sam `.dll` działa na Windows, Linuksie, macOS) i optymalizacje pod konkretny procesor w czasie działania. Wada: wolniejszy start — dlatego istnieje też kompilacja **AOT** (Ahead-Of-Time), np. Native AOT w .NET, często używana w aplikacjach mobilnych.

## Etapy budowania programu w C/C++

```text
main.cpp ──[preprocesor]──► kod po rozwinięciu ──[kompilator]──► main.s (asembler)
         ──[asembler]──► main.o (kod obiektowy)
main.o + inne .o + biblioteki ──[linker]──► program.exe
```

| Etap | Co robi | Typowe błędy |
|---|---|---|
| **Preprocesor** | wykonuje dyrektywy `#include` (wkleja pliki nagłówkowe), `#define` (makra), `#ifdef` (kompilacja warunkowa), usuwa komentarze | brak pliku nagłówkowego |
| **Kompilacja** | analiza leksykalna (podział na tokeny), składniowa (drzewo składni), semantyczna (typy), optymalizacja, generowanie asemblera | błędy składni, niezgodność typów, niezadeklarowana zmienna |
| **Asemblacja** | zamiana asemblera na kod maszynowy — plik obiektowy `.o` / `.obj` | rzadkie |
| **Linkowanie (konsolidacja)** | łączy pliki obiektowe i biblioteki, rozwiązuje odwołania do funkcji z innych plików | **undefined reference** — zadeklarowana, ale niezdefiniowana funkcja; brak biblioteki |

```bash
g++ -E main.cpp -o main.i     # tylko preprocesor
g++ -S main.cpp               # do asemblera (main.s)
g++ -c main.cpp               # do kodu obiektowego (main.o)
g++ main.o util.o -o program  # linkowanie
g++ main.cpp -o program -Wall # wszystko naraz, z ostrzeżeniami
```

### Linkowanie statyczne i dynamiczne

| | Statyczne | Dynamiczne |
|---|---|---|
| Biblioteka | dołączona do pliku wykonywalnego (`.lib`, `.a`) | ładowana przy uruchomieniu (`.dll`, `.so`) |
| Rozmiar programu | większy | mniejszy |
| Wymaga plików przy uruchomieniu | nie | tak — brak `.dll` = błąd startu |
| Aktualizacja biblioteki | wymaga ponownej kompilacji | wystarczy podmienić plik |

## Budowanie programu w .NET

```text
*.cs ──[kompilator Roslyn]──► Projekt.dll (IL + metadane + manifest)
     ──[dotnet run / CLR]──► JIT ──► kod maszynowy
```

- **Debug** — bez optymalizacji, z symbolami do debugowania (plik `.pdb`), do pracy programisty.
- **Release** — z optymalizacjami, do wdrożenia.
- `dotnet build` — kompilacja, `dotnet publish` — przygotowanie do wdrożenia (z wybranym środowiskiem uruchomieniowym, pojedynczym plikiem, AOT).
- Pakiety NuGet są pobierane (**restore**) przed kompilacją.

**Narzędzia budowania** automatyzują proces: **MSBuild** (.NET), **Make/CMake** (C/C++), **Maven/Gradle** (Java), **npm scripts / Vite / webpack** (JavaScript — tu „budowanie” to łączenie, transpilacja i minifikacja plików).

## Rodzaje błędów

| Rodzaj | Kiedy wychodzi | Przykład |
|---|---|---|
| **Składniowy** | kompilacja | brak średnika, niedomknięty nawias |
| **Semantyczny / typów** | kompilacja | `int x = "tekst";` |
| **Linkera** | linkowanie (C/C++) | `undefined reference to 'licz()'` |
| **Wykonania (runtime)** | działanie | dzielenie przez zero, `NullReferenceException`, wyjście poza tablicę |
| **Logiczny** | wyniki testów lub użytkownik | program działa, ale liczy źle (`<` zamiast `<=`) |

Kompilator wykrywa tylko dwa pierwsze rodzaje. Błędy wykonania i logiczne wyłapują **testy** i **debugger**.

## Transpilacja

**Transpilator** tłumaczy kod z jednego języka wysokiego poziomu na inny: **TypeScript → JavaScript** (`tsc`), JSX (React) → JavaScript (Babel, SWC), nowoczesny JavaScript → starszy. To także rodzaj kompilacji.

## Języki a poziom abstrakcji

| Poziom | Przykład |
|---|---|
| kod maszynowy | ciągi bitów wykonywane przez procesor |
| asembler | `mov eax, 1` — mnemoniki instrukcji procesora |
| język wysokiego poziomu | C, C++, C#, Java, Python, JavaScript |

## Na egzaminie

- Kompilator tłumaczy całość przed uruchomieniem, interpreter wykonuje na bieżąco.
- C# → IL → CLR (JIT); Java → bytecode → JVM.
- C/C++: preprocesor → kompilacja → asemblacja → linkowanie.
- `undefined reference` to błąd linkera; brak średnika — błąd kompilacji.
- Debug (do pracy, z symbolami) a Release (zoptymalizowany).

## Sprawdź się

1. Co robi preprocesor z dyrektywą `#include <iostream>`?
2. Program się skompilował, ale linker zgłasza `undefined reference to 'oblicz(int)'`. Co jest najbardziej prawdopodobną przyczyną?
3. Dlaczego ten sam plik `.dll` z aplikacją C# może działać na Windows i na Linuksie?
4. Do jakiej grupy błędów należy pomyłka `for (i = 0; i <= n; i++)` zamiast `i < n` przy indeksach tablicy?
5. Wymień różnicę między kompilacją Debug a Release.

**Odpowiedzi:** 1. Wkleja zawartość pliku nagłówkowego w miejsce dyrektywy przed właściwą kompilacją. 2. Funkcja została zadeklarowana, ale nie ma jej definicji (albo plik z definicją nie został dołączony do linkowania). 3. Zawiera kod pośredni IL, który na każdym systemie kompiluje do kodu maszynowego środowisko .NET (CLR, JIT). 4. Do błędów wykonania/logicznych — kompilator go nie wykryje; skutkiem będzie wyjście poza tablicę. 5. Debug — bez optymalizacji, z symbolami dla debugera; Release — zoptymalizowany kod do wdrożenia.$t0$),
  ($t0$inf04-konstruktory$t0$, $t0$**W skrócie:** **konstruktor kopiujący** tworzy nowy obiekt jako kopię istniejącego obiektu tej samej klasy. Problem polega na tym, **jak głęboko** kopiować: **kopia płytka** przepisuje wartości pól, więc pola referencyjne (listy, inne obiekty) nadal wskazują **te same** dane; **kopia głęboka** tworzy też kopie tych danych. **Sprzątanie po obiekcie** w C++ wykonuje **destruktor** (`~Klasa()`), wywoływany deterministycznie; w C# pamięć zwalnia **garbage collector**, a zasoby zewnętrzne (pliki, połączenia) zwalnia się przez interfejs **`IDisposable`** i instrukcję **`using`**.

## Kopia płytka a głęboka

```csharp
public class Klasa
{
    public string Nazwa;
    public List<string> Uczniowie = new();
}

var a = new Klasa { Nazwa = "3a" };
a.Uczniowie.Add("Ala");

var b = a;                    // to NIE jest kopia — to samo odwołanie
b.Nazwa = "3b";
Console.WriteLine(a.Nazwa);   // 3b
```

| | Przypisanie `b = a` | Kopia płytka | Kopia głęboka |
|---|---|---|---|
| Nowy obiekt | nie | tak | tak |
| Pola wartościowe (`int`, `double`) | wspólne | skopiowane | skopiowane |
| `string` | wspólny | wspólny (ale niezmienny — bezpieczne) | wspólny lub skopiowany |
| Pola referencyjne (lista, obiekt) | wspólne | **wspólne** — zmiana listy w kopii widoczna w oryginale | **skopiowane** — niezależne |

![Animacja: przypisanie daje drugą nazwę tego samego obiektu, kopia płytka dzieli z oryginałem listę, a kopia głęboka jest całkiem niezależna](#wizualizacja-kopia-obiektu)

## Konstruktor kopiujący w C#

C# nie tworzy go automatycznie — pisze się go samodzielnie jako konstruktor przyjmujący obiekt tej samej klasy.

```csharp
public class Adres
{
    public string Miasto { get; set; } = "";
    public Adres() { }
    public Adres(Adres inny) => Miasto = inny.Miasto;     // kopiujący
}

public class Osoba
{
    public string Imie { get; set; }
    public Adres Adres { get; set; }
    public List<string> Hobby { get; }

    public Osoba(string imie, Adres adres)
    {
        Imie = imie;
        Adres = adres;
        Hobby = new List<string>();
    }

    // konstruktor kopiujący — kopia GŁĘBOKA
    public Osoba(Osoba inna)
    {
        Imie = inna.Imie;
        Adres = new Adres(inna.Adres);              // nowy obiekt adresu
        Hobby = new List<string>(inna.Hobby);       // nowa lista z tymi samymi elementami
    }
}

var o1 = new Osoba("Ala", new Adres { Miasto = "Kraków" });
o1.Hobby.Add("szachy");

var o2 = new Osoba(o1);       // kopia
o2.Adres.Miasto = "Gdańsk";
o2.Hobby.Add("rower");

Console.WriteLine(o1.Adres.Miasto);   // Kraków — oryginał nietknięty
Console.WriteLine(o1.Hobby.Count);    // 1
```

Inne sposoby kopiowania w C#:
- `MemberwiseClone()` — chroniona metoda `object`, robi **kopię płytką**,
- interfejs `ICloneable` z metodą `Clone()` — niezalecany, bo nie mówi, czy kopia jest płytka czy głęboka,
- **rekordy**: `var r2 = r1 with { Cena = 10 };` — kopia płytka ze zmienionymi właściwościami,
- serializacja do JSON i z powrotem — prosta kopia głęboka (wolniejsza).

## Konstruktor kopiujący w C++

W C++ kompilator **sam generuje** konstruktor kopiujący (kopię składnik po składniku). Przy **wskaźnikach** to kopia płytka — dwa obiekty wskazują tę samą pamięć, a oba destruktory zwolnią ją dwukrotnie (**double free** → awaria).

```cpp
class Tablica {
    int* dane;
    size_t n;
public:
    Tablica(size_t n) : dane(new int[n]{}), n(n) {}

    // konstruktor kopiujący — kopia głęboka
    Tablica(const Tablica& inna) : dane(new int[inna.n]), n(inna.n) {
        for (size_t i = 0; i < n; i++) dane[i] = inna.dane[i];
    }

    // operator przypisania kopiującego
    Tablica& operator=(const Tablica& inna) {
        if (this != &inna) {
            delete[] dane;
            n = inna.n;
            dane = new int[n];
            for (size_t i = 0; i < n; i++) dane[i] = inna.dane[i];
        }
        return *this;
    }

    // destruktor — sprzątanie
    ~Tablica() { delete[] dane; }
};

Tablica a(5);
Tablica b = a;     // konstruktor kopiujący
Tablica c(3);
c = a;             // operator przypisania
```

**Reguła trzech**: jeśli klasa potrzebuje własnego destruktora, konstruktora kopiującego **lub** operatora przypisania — zwykle potrzebuje **wszystkich trzech**. W nowoczesnym C++ (**reguła pięciu**) dochodzą konstruktor przenoszący i przenoszący operator przypisania. Najlepiej zaś (**reguła zera**) używać `std::vector`, `std::string` i inteligentnych wskaźników (`std::unique_ptr`, `std::shared_ptr`), które same zarządzają pamięcią.

## Sprzątanie po obiekcie

### C++ — destruktor i RAII

- Destruktor `~Klasa()` wywołuje się **automatycznie**, gdy obiekt wychodzi z zakresu (`}`) albo przy `delete`.
- **RAII** (Resource Acquisition Is Initialization): zasób zdobywa konstruktor, zwalnia destruktor — dzięki temu nie ma wycieków nawet przy wyjątkach.
- Każde `new` wymaga `delete`, każde `new[]` — `delete[]`. Brak = **wyciek pamięci**.

### C# — garbage collector

- Obiekty na stercie usuwa **GC**, gdy nic już na nie nie wskazuje. Moment jest **niedeterministyczny**.
- **Pamięci** nie zwalnia się ręcznie (`delete` nie istnieje).
- **Zasoby niezarządzane** (pliki, połączenia z bazą, gniazda sieciowe, uchwyty okien) trzeba zwolnić jawnie: interfejs **`IDisposable`** z metodą `Dispose()`.

```csharp
public class Dziennik : IDisposable
{
    private readonly StreamWriter plik;
    public Dziennik(string sciezka) => plik = new StreamWriter(sciezka, append: true);
    public void Zapisz(string tekst) => plik.WriteLine($"{DateTime.Now:T} {tekst}");
    public void Dispose() => plik.Dispose();     // zamknięcie pliku
}

using (var d = new Dziennik("log.txt"))
{
    d.Zapisz("start");
}                                   // tu automatycznie Dispose(), także przy wyjątku

using var d2 = new Dziennik("log.txt");   // deklaracja using — Dispose na końcu bloku
```

- **Finalizator** (`~Klasa()` w C#) — wywoływany przez GC przed usunięciem obiektu, w nieznanym momencie; stosuje się go rzadko, tylko jako zabezpieczenie dla zasobów niezarządzanych.
- **Java**: GC jak w C#, zasoby zwalnia `try-with-resources` i interfejs `AutoCloseable`.

### Wycieki w językach z GC

GC nie usunie obiektu, do którego wciąż jest odwołanie: obiekty trzymane w statycznej liście „na zawsze”, niewypisane subskrypcje zdarzeń (`przycisk.Click += ...` bez `-=`), rosnący bufor. To też są wycieki pamięci.

## Na egzaminie

- Konstruktor kopiujący: tworzy obiekt na podstawie innego obiektu tej samej klasy.
- Kopia płytka dzieli obiekty wewnętrzne, głęboka tworzy ich kopie.
- C++: destruktor `~Klasa()`, `delete` dla `new`, reguła trzech/pięciu.
- C#: pamięć sprząta GC, zasoby — `IDisposable` + `using`.

## Sprawdź się

1. Czym różni się kopia płytka od głębokiej?
2. Co się stanie w C++, jeśli klasa z polem `int*` przydzielanym przez `new` nie ma własnego konstruktora kopiującego, a destruktor wywołuje `delete`?
3. Jak w C# zagwarantować zamknięcie pliku nawet wtedy, gdy wystąpi wyjątek?
4. Czy w C# trzeba ręcznie zwalniać pamięć obiektów utworzonych przez `new`?
5. Zapisz nagłówek konstruktora kopiującego dla klasy `Punkt` w C# i w C++.

**Odpowiedzi:** 1. Płytka kopiuje wartości pól, więc obiekty wewnętrzne (listy, inne obiekty) są wspólne; głęboka tworzy też ich kopie, więc oryginał i kopia są niezależne. 2. Oba obiekty będą wskazywać tę samą pamięć; drugi destruktor zwolni ją ponownie (double free) — błąd/awaria programu. 3. Instrukcją `using` (obiekt implementujący `IDisposable`). 4. Nie — robi to garbage collector. 5. C#: `public Punkt(Punkt inny)`; C++: `Punkt(const Punkt& inny)`.$t0$),
  ($t0$inf04-oop-filary$t0$, $t0$**W skrócie:** programowanie obiektowe opiera się na czterech filarach. **Abstrakcja** — model obejmuje tylko istotne cechy. **Hermetyzacja** — obiekt ukrywa swój stan i udostępnia kontrolowany interfejs. **Dziedziczenie** — klasa pochodna przejmuje pola i metody klasy bazowej i może je rozszerzać. **Polimorfizm** — to samo wywołanie działa różnie zależnie od rzeczywistego typu obiektu. Do tego dochodzi **przeciążanie** (ta sama nazwa metody, różne parametry), które bywa nazywane polimorfizmem statycznym.

## Abstrakcja

Modelujemy tylko to, co ważne w danym systemie. Klasa `Samochod` w systemie wypożyczalni ma numer rejestracyjny, stawkę dzienną i dostępność — nie potrzebuje liczby zębów na kole zębatym skrzyni biegów. Abstrakcję wyrażają też **klasy abstrakcyjne** i **interfejsy**: opisują, *co* obiekt potrafi, bez *jak*.

## Hermetyzacja

Pola prywatne, dostęp przez właściwości i metody, walidacja w jednym miejscu (szczegóły w temacie o kwalifikatorach dostępu).

```csharp
public class Termometr
{
    private double stopnie;
    public double Stopnie
    {
        get => stopnie;
        set => stopnie = value >= -273.15 ? value
            : throw new ArgumentOutOfRangeException(nameof(value), "Poniżej zera absolutnego");
    }
}
```

## Dziedziczenie

Klasa **pochodna** (potomna, podklasa) dziedziczy po klasie **bazowej** (nadrzędnej) — przejmuje jej składniki (poza konstruktorami i składnikami prywatnymi, do których nie ma dostępu) i może dodać własne. Relacja „**jest**” (*is-a*): `Pies` **jest** `Zwierze`.

```csharp
public class Pojazd
{
    public string Marka { get; }
    public int RokProdukcji { get; }

    public Pojazd(string marka, int rok)
    {
        Marka = marka;
        RokProdukcji = rok;
    }

    public virtual string Opis() => $"{Marka} ({RokProdukcji})";
    public int Wiek() => DateTime.Now.Year - RokProdukcji;
}

public class Samochod : Pojazd               // dwukropek = dziedziczenie
{
    public int LiczbaDrzwi { get; }

    public Samochod(string marka, int rok, int drzwi) : base(marka, rok)   // konstruktor bazowy
    {
        LiczbaDrzwi = drzwi;
    }

    public override string Opis() => base.Opis() + $", drzwi: {LiczbaDrzwi}";
}

public class Rower : Pojazd
{
    public Rower(string marka, int rok) : base(marka, rok) { }
    public override string Opis() => "Rower " + base.Opis();
}
```

Zasady w C#:
- **jednokrotne dziedziczenie klas** — klasa ma dokładnie jedną klasę bazową (wiele interfejsów można implementować),
- wszystkie klasy dziedziczą pośrednio po `object` (`ToString`, `Equals`, `GetHashCode`),
- **`base`** — odwołanie do klasy bazowej: `base(...)` w konstruktorze, `base.Metoda()` w metodzie,
- konstruktor klasy bazowej wykonuje się **przed** konstruktorem pochodnej,
- `sealed class` — zakaz dalszego dziedziczenia.

**Dziedziczenie czy kompozycja?** Dziedziczenie wybieramy dla relacji „jest” (`Samochod` jest `Pojazdem`). Dla relacji „**ma**” (*has-a*) — kompozycja: `Samochod` **ma** `Silnik`, więc pole typu `Silnik`, nie dziedziczenie po `Silnik`.

## Polimorfizm (dynamiczny)

Zmienna typu bazowego może wskazywać obiekt klasy pochodnej. Wywołanie metody **wirtualnej** wykona wersję z **rzeczywistego** typu obiektu, ustalaną w czasie działania programu (**późne wiązanie**).

```csharp
List<Pojazd> flota = new()
{
    new Samochod("Toyota", 2019, 5),
    new Rower("Kross", 2022),
    new Pojazd("Ursus", 1975)
};

foreach (Pojazd p in flota)
    Console.WriteLine(p.Opis());   // każdy obiekt wywoła SWOJĄ wersję Opis()

// Toyota (2019), drzwi: 5
// Rower Kross (2022)
// Ursus (1975)
```

Warunki działania polimorfizmu w C#:
- metoda w klasie bazowej oznaczona **`virtual`** (lub `abstract`),
- w klasie pochodnej oznaczona **`override`**.

### override a new (ukrywanie)

```csharp
class A { public virtual string Kto() => "A"; public string Imie() => "A"; }
class B : A { public override string Kto() => "B"; public new string Imie() => "B"; }

A obj = new B();
obj.Kto();    // "B" — override, polimorfizm działa
obj.Imie();   // "A" — new tylko UKRYWA metodę, decyduje typ zmiennej
```

### Sprawdzanie i rzutowanie typów

```csharp
if (p is Samochod s)              // sprawdzenie + rzutowanie w jednym
    Console.WriteLine(s.LiczbaDrzwi);

Samochod? s2 = p as Samochod;     // null, gdy nie da się zrzutować
Samochod s3 = (Samochod)p;        // InvalidCastException, gdy się nie da
```

## Przeciążanie (polimorfizm statyczny)

Wiele metod o **tej samej nazwie** w jednej klasie, różniących się **listą parametrów** (liczbą, typami lub kolejnością typów). Kompilator wybiera wersję **w czasie kompilacji**. Sam typ zwracany **nie wystarcza** do przeciążenia.

```csharp
public static class Geometria
{
    public static double Pole(double bok) => bok * bok;                 // kwadrat
    public static double Pole(double a, double b) => a * b;             // prostokąt
    public static double Pole(double a, double b, double h) => (a + b) * h / 2;  // trapez
    public static int Pole(int bok) => bok * bok;                       // inny typ parametru
}
```

Przeciążać można też konstruktory oraz **operatory**:

```csharp
public record Wektor(double X, double Y)
{
    public static Wektor operator +(Wektor a, Wektor b) => new(a.X + b.X, a.Y + b.Y);
}
```

### Przeciążanie a nadpisywanie

| | Przeciążanie (overloading) | Nadpisywanie (overriding) |
|---|---|---|
| Gdzie | ta sama klasa (lub hierarchia) | klasa pochodna |
| Sygnatura | **różne** parametry | **identyczna** sygnatura |
| Słowa kluczowe | brak | `virtual` + `override` |
| Wybór wersji | w czasie **kompilacji** | w czasie **działania** |
| Rodzaj polimorfizmu | statyczny | dynamiczny |

## Na egzaminie

- Cztery filary: **abstrakcja, hermetyzacja, dziedziczenie, polimorfizm**.
- Dziedziczenie: `class B : A`, konstruktor bazowy przez `: base(...)`; w C# jedna klasa bazowa.
- Polimorfizm: `virtual` w bazowej + `override` w pochodnej; zmienna typu bazowego, obiekt pochodny.
- Przeciążanie: ta sama nazwa, różne parametry; sam typ zwracany nie wystarcza.

## Sprawdź się

1. Co wypisze `Pojazd p = new Rower("Kross", 2022); Console.WriteLine(p.Opis());`?
2. Jakie dwa słowa kluczowe są potrzebne, by metoda była polimorficzna w C#?
3. Czy można przeciążyć metodę, zmieniając tylko typ zwracany?
4. Jak wywołać konstruktor klasy bazowej z konstruktora klasy pochodnej?
5. `Samochod` i `Silnik`: dziedziczenie czy kompozycja? Uzasadnij.

**Odpowiedzi:** 1. `Rower Kross (2022)` — wywołana jest wersja z rzeczywistego typu obiektu. 2. `virtual` (w klasie bazowej) i `override` (w pochodnej). 3. Nie — przeciążenie wymaga różnej listy parametrów. 4. Przez `: base(argumenty)` po nagłówku konstruktora. 5. Kompozycja — samochód „ma” silnik, a nie „jest” silnikiem.$t0$),
  ($t0$inf04-statyczne$t0$, $t0$**W skrócie:** składnik oznaczony **`static`** należy do **klasy**, a nie do pojedynczego obiektu — istnieje w **jednej kopii** wspólnej dla wszystkich obiektów i wywołuje się go przez nazwę klasy (`Math.Sqrt(9)`, `Uczen.Licznik`). Statyczne bywają pola (wspólny licznik), metody (funkcje pomocnicze niezależne od stanu obiektu), właściwości, konstruktory i całe klasy (`static class`). **Metody dostępowe** (gettery i settery, w C# właściwości) to kontrolowany sposób odczytu i zmiany prywatnych pól obiektu.

## Pola statyczne a pola instancji

```csharp
public class Uczen
{
    private static int licznik = 0;          // jedna wartość dla całej klasy
    public static int Licznik => licznik;    // właściwość statyczna

    public int Numer { get; }                // każdy obiekt ma własny
    public string Imie { get; }

    public Uczen(string imie)
    {
        Imie = imie;
        licznik++;                           // wspólny licznik rośnie
        Numer = licznik;                     // każdy dostaje kolejny numer
    }
}

var a = new Uczen("Ala");
var b = new Uczen("Ola");
Console.WriteLine(Uczen.Licznik);   // 2 — przez nazwę KLASY
Console.WriteLine(a.Numer);         // 1
Console.WriteLine(b.Numer);         // 2
// a.Licznik                        // BŁĄD w C# — do statycznych nie odwołujemy się przez obiekt
```

| | Składnik instancji | Składnik statyczny |
|---|---|---|
| Należy do | konkretnego obiektu | klasy |
| Liczba kopii | tyle, ile obiektów | jedna |
| Wywołanie | `obiekt.Skladnik` | `Klasa.Skladnik` |
| Dostęp do `this` | tak | **nie** |
| Może używać składników instancji | tak | **nie** (bezpośrednio) — nie wie, o który obiekt chodzi |
| Czas życia | od `new` do usunięcia przez GC | od pierwszego użycia klasy do końca programu |

## Metody statyczne

Używa się ich, gdy metoda **nie potrzebuje stanu obiektu** — dostaje wszystko przez parametry.

```csharp
public class Kalkulator
{
    public static double Pole(double r) => Math.PI * r * r;
    public static bool CzyParzysta(int n) => n % 2 == 0;
}

double p = Kalkulator.Pole(2);   // bez tworzenia obiektu
```

Metoda `Main` jest statyczna, bo program startuje, zanim powstanie jakikolwiek obiekt. Dlatego metody pomocnicze wywoływane wprost z `Main` w aplikacji konsolowej też oznacza się `static`:

```csharp
class Program
{
    static void Main()
    {
        Console.WriteLine(Kwadrat(5));     // OK
    }
    static int Kwadrat(int x) => x * x;   // bez static: błąd CS0120
}
```

Błąd **CS0120** „Dla niestatycznego pola, metody lub właściwości wymagane jest odwołanie do obiektu” — najczęstszy błąd początkujących.

## Klasy statyczne

`static class` może zawierać **tylko składniki statyczne**, nie można utworzyć jej obiektu ani po niej dziedziczyć. Służy do grupowania funkcji pomocniczych.

```csharp
public static class Konwersje
{
    public static double CelsjuszNaFahrenheit(double c) => c * 9 / 5 + 32;
    public static string NaBinarny(int n) => Convert.ToString(n, 2);
}
```

Przykłady z .NET: `Math`, `Console`, `Convert`, `File`, `Path`, `Environment`.

### Metody rozszerzające

Metoda statyczna w klasie statycznej z `this` przed pierwszym parametrem „dokleja się” do istniejącego typu:

```csharp
public static class RozszerzeniaNapisow
{
    public static bool CzyPalindrom(this string s)
    {
        var t = s.ToLower();
        return t.SequenceEqual(t.Reverse());
    }
}

"kajak".CzyPalindrom();   // true — wygląda jak metoda klasy string
```

Na tej zasadzie działa cały LINQ (`Where`, `Select`, `OrderBy`).

## Konstruktor statyczny

Wykonuje się **raz**, automatycznie, przed pierwszym użyciem klasy. Nie ma modyfikatora dostępu ani parametrów.

```csharp
public class Konfiguracja
{
    public static readonly string Wersja;
    static Konfiguracja()
    {
        Wersja = "1.0." + DateTime.Now.Year;
    }
}
```

## Stałe i pola tylko do odczytu

| | `const` | `static readonly` | `readonly` (instancji) |
|---|---|---|---|
| Kiedy ustalana | w czasie kompilacji | przy inicjalizacji klasy | w konstruktorze obiektu |
| Typy | proste i `string` | dowolne | dowolne |
| Statyczna | zawsze (niejawnie) | tak | nie |
| Przykład | `const int MaxGraczy = 4;` | `static readonly DateTime Start = DateTime.Now;` | `readonly Guid id = Guid.NewGuid();` |

## Metody dostępowe — gettery i settery

**Getter** zwraca wartość prywatnego pola, **setter** ją ustawia — z walidacją. W C# realizują to **właściwości** (akcesory `get` i `set`):

```csharp
public class Produkt
{
    private string nazwa = "";
    private decimal cena;

    public string Nazwa
    {
        get => nazwa;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("Nazwa nie może być pusta");
            nazwa = value.Trim();
        }
    }

    public decimal Cena
    {
        get => cena;
        set => cena = value >= 0 ? value : throw new ArgumentException("Cena ujemna");
    }

    public decimal CenaBrutto => cena * 1.23m;     // tylko getter, wartość wyliczana

    public int Ilosc { get; private set; }         // publiczny odczyt, prywatny zapis
    public void Przyjmij(int n) => Ilosc += n;
}
```

Odpowiednik w Javie i C++:

```java
private double cena;
public double getCena() { return cena; }
public void setCena(double cena) {
    if (cena < 0) throw new IllegalArgumentException("Cena ujemna");
    this.cena = cena;
}
```

Właściwość może być też **statyczna** (`public static int Licznik { get; private set; }`).

## Kiedy static, a kiedy nie

**static** — gdy: funkcja jest czysta (wynik zależy tylko od parametrów), potrzebny jest wspólny licznik lub konfiguracja, klasa narzędziowa.

**nie static** — gdy: metoda korzysta ze stanu obiektu, chcemy wielu niezależnych egzemplarzy, potrzebny jest polimorfizm (metody statyczne **nie mogą być wirtualne**) lub podmiana w testach.

Nadużywanie pól statycznych to w praktyce **zmienne globalne** — trudne do testowania i źródło błędów przy wielu wątkach.

## Na egzaminie

- `static` = jeden egzemplarz dla klasy, wywołanie przez nazwę klasy.
- Metoda statyczna nie ma `this` i nie odwoła się wprost do pól instancji.
- Metody wywoływane z `Main` muszą być `static` (albo wywołane na obiekcie) — błąd CS0120.
- `static class` — tylko składniki statyczne, bez obiektów (np. `Math`).
- Gettery/settery = właściwości `get` / `set`, setter z walidacją.

## Sprawdź się

1. Utworzono trzy obiekty klasy `Uczen` z przykładu. Ile wynosi `Uczen.Licznik` i jaki numer ma trzeci uczeń?
2. Dlaczego metoda statyczna nie może odwołać się do pola `Imie`?
3. Skąd się bierze błąd CS0120 w aplikacji konsolowej i jak go naprawić?
4. Podaj trzy przykłady klas statycznych z biblioteki .NET.
5. Zapisz właściwość `Wiek` z setterem odrzucającym wartości ujemne.

**Odpowiedzi:** 1. 3 i numer 3. 2. Bo metoda statyczna nie jest wywoływana na żadnym obiekcie — nie wiadomo, czyje `Imie` miałoby zostać użyte. 3. Z wywołania metody niestatycznej z poziomu statycznego `Main`; trzeba oznaczyć metodę `static` albo utworzyć obiekt i wywołać ją na nim. 4. Np. `Math`, `Console`, `Convert` (także `File`, `Path`). 5. `private int wiek; public int Wiek { get => wiek; set => wiek = value >= 0 ? value : throw new ArgumentException("Wiek ujemny"); }`.$t0$),
  ($t0$inf04-szablony$t0$, $t0$**W skrócie:** **typy ogólne (generics)** w C# i Javie oraz **szablony (templates)** w C++ pozwalają napisać klasę lub metodę **raz**, dla wielu typów danych, z zachowaniem kontroli typów. Typ podaje się jako parametr w nawiasach ostrych: `List<int>`, `Dictionary<string, decimal>`, własna `Para<TKlucz, TWartosc>`. Dzięki temu nie trzeba pisać osobnej klasy `StosInt`, `StosString`, a kompilator pilnuje, by do `List<int>` nie trafił tekst. **Ograniczenia** (`where T : ...`) określają, jakie typy wolno podstawić.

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

**Odpowiedzi:** 1. Kontrola typów w czasie kompilacji, brak rzutowania i brak boxingu (lepsza wydajność). 2. Żeby wolno było porównywać elementy metodą `CompareTo` — bez ograniczenia kompilator nie wie, że typ ją ma. 3. `public class Magazyn<T> where T : class, new()`. 4. `template <typename T> void zamien(T& a, T& b)`. 5. Nie — trzeba użyć klasy opakowującej: `ArrayList<Integer>`.$t0$),
  ($t0$inf04-wirtualne$t0$, $t0$**W skrócie:** **metoda wirtualna** (`virtual`) ma implementację w klasie bazowej, ale klasa pochodna **może** ją nadpisać (`override`) — wywołanie trafia do wersji z rzeczywistego typu obiektu. **Klasa abstrakcyjna** (`abstract class`) nie pozwala tworzyć własnych obiektów i może zawierać **metody abstrakcyjne** — bez ciała, które klasy pochodne **muszą** zaimplementować. **Interfejs** (`interface`) to czysty kontrakt: lista metod i właściwości, które klasa obiecuje udostępnić; klasa może implementować **wiele** interfejsów, ale dziedziczyć tylko po **jednej** klasie.

## Metody wirtualne

```csharp
public class Pracownik
{
    public string Imie { get; }
    public decimal Podstawa { get; }

    public Pracownik(string imie, decimal podstawa) { Imie = imie; Podstawa = podstawa; }

    public virtual decimal Wyplata() => Podstawa;          // domyślna implementacja
}

public class Kierownik : Pracownik
{
    public decimal Dodatek { get; }
    public Kierownik(string imie, decimal podstawa, decimal dodatek) : base(imie, podstawa)
        => Dodatek = dodatek;

    public override decimal Wyplata() => base.Wyplata() + Dodatek;   // rozszerza bazową
}

Pracownik p = new Kierownik("Anna", 6000, 1500);
Console.WriteLine(p.Wyplata());   // 7500 — wersja z Kierownika
```

- `virtual` — „można nadpisać”, `override` — „nadpisuję”,
- `base.Metoda()` — wywołanie wersji z klasy bazowej,
- `sealed override` — nadpisuję, ale dalsze klasy już nie mogą,
- bez `virtual` metody **nie da się** nadpisać (można ją tylko ukryć słowem `new`, co nie daje polimorfizmu).

W C++ działa to tak samo (`virtual` w bazowej, opcjonalnie `override` w pochodnej). W **Javie wszystkie metody** (poza `final`, `static`, `private`) są domyślnie wirtualne.

## Klasy abstrakcyjne

```csharp
public abstract class Figura
{
    public string Nazwa { get; }
    protected Figura(string nazwa) => Nazwa = nazwa;

    public abstract double Pole();          // bez ciała — MUSI być zaimplementowana
    public abstract double Obwod();

    public virtual string Opis() =>         // może mieć zwykłe i wirtualne metody
        $"{Nazwa}: pole {Pole():F2}, obwód {Obwod():F2}";
}

public class Kolo : Figura
{
    public double R { get; }
    public Kolo(double r) : base("Koło") => R = r;
    public override double Pole() => Math.PI * R * R;
    public override double Obwod() => 2 * Math.PI * R;
}

public class Prostokat : Figura
{
    public double A { get; }
    public double B { get; }
    public Prostokat(double a, double b) : base("Prostokąt") { A = a; B = b; }
    public override double Pole() => A * B;
    public override double Obwod() => 2 * (A + B);
}

// Figura f = new Figura("x");   // BŁĄD — nie można utworzyć instancji klasy abstrakcyjnej
List<Figura> figury = new() { new Kolo(1), new Prostokat(2, 3) };
foreach (var f in figury) Console.WriteLine(f.Opis());
```

Cechy klasy abstrakcyjnej:
- **nie można** utworzyć jej obiektu (`new`),
- może mieć **pola, konstruktory**, zwykłe metody, metody wirtualne i abstrakcyjne,
- klasa pochodna musi zaimplementować **wszystkie** metody abstrakcyjne — albo sama być abstrakcyjna,
- metoda abstrakcyjna jest automatycznie wirtualna.

W C++ odpowiednikiem jest klasa z **metodą czysto wirtualną**: `virtual double pole() = 0;`.

## Interfejsy

```csharp
public interface IDrukowalny
{
    void Drukuj();
}

public interface IPorownywalnyCena
{
    decimal Cena { get; }
    bool TanszyNiz(IPorownywalnyCena inny) => Cena < inny.Cena;   // implementacja domyślna (C# 8+)
}

public class Faktura : IDrukowalny, IPorownywalnyCena          // wiele interfejsów
{
    public decimal Cena { get; init; }
    public void Drukuj() => Console.WriteLine($"Faktura na {Cena:C}");
}

IDrukowalny d = new Faktura { Cena = 120 };
d.Drukuj();
```

Cechy interfejsu:
- nazwa zwyczajowo zaczyna się od **`I`** (`IEnumerable`, `IComparable`, `IDisposable`),
- składniki są domyślnie **publiczne**,
- **nie ma pól** instancji ani konstruktorów,
- klasa może implementować **dowolnie wiele** interfejsów,
- struktury (`struct`) też mogą implementować interfejsy.

### Interfejsy z biblioteki .NET, które warto znać

| Interfejs | Znaczenie |
|---|---|
| `IComparable<T>` | obiekt umie porównać się z innym (`CompareTo`) — wtedy działa `Sort()` |
| `IEquatable<T>` | porównanie równości |
| `IEnumerable<T>` | można przejść `foreach` |
| `IDisposable` | ma metodę `Dispose()` — używany z `using` |
| `INotifyPropertyChanged` | powiadamia o zmianie właściwości — **data binding** w WPF i .NET MAUI |

```csharp
public class Uczen : IComparable<Uczen>
{
    public string Nazwisko { get; init; } = "";
    public int CompareTo(Uczen? inny) => string.Compare(Nazwisko, inny?.Nazwisko);
}
// lista.Sort() posortuje uczniów alfabetycznie
```

## Klasa abstrakcyjna czy interfejs?

| | Klasa abstrakcyjna | Interfejs |
|---|---|---|
| Relacja | „**jest**” — wspólna natura (Figura → Koło) | „**potrafi**” — zdolność (IDrukowalny) |
| Dziedziczenie | tylko **jedna** klasa bazowa | **wiele** interfejsów |
| Pola i konstruktory | **tak** | nie |
| Implementacja metod | tak | tylko domyślna (C# 8+) |
| Modyfikatory dostępu składników | dowolne | domyślnie public |
| Kiedy | wspólny kod i stan dla spokrewnionych klas | wspólne zachowanie niespokrewnionych klas, luźne powiązanie, testowanie (atrapy) |

Często łączy się oba: interfejs opisuje kontrakt, klasa abstrakcyjna daje częściową implementację, a konkretne klasy ją uzupełniają.

## Polimorfizm przez interfejs

```csharp
public interface IPlatnosc { bool Zaplac(decimal kwota); }
public class Karta : IPlatnosc { public bool Zaplac(decimal k) { /* ... */ return true; } }
public class Blik : IPlatnosc { public bool Zaplac(decimal k) { /* ... */ return true; } }

public class Kasa
{
    private readonly IPlatnosc platnosc;           // zależność od interfejsu, nie od klasy
    public Kasa(IPlatnosc p) => platnosc = p;
    public void Finalizuj(decimal suma) => platnosc.Zaplac(suma);
}

new Kasa(new Blik()).Finalizuj(99m);
```

Dzięki temu dodanie nowej metody płatności nie wymaga zmian w klasie `Kasa` (zasada otwarte/zamknięte), a w testach można podstawić atrapę `IPlatnosc`.

## Na egzaminie

- `virtual` — można nadpisać; `override` — nadpisanie; `abstract` — trzeba zaimplementować.
- Nie można utworzyć obiektu klasy abstrakcyjnej ani interfejsu.
- C#: jedna klasa bazowa, wiele interfejsów.
- Interfejs: nazwa z `I`, składniki publiczne, brak pól.
- C++: metoda czysto wirtualna `= 0` czyni klasę abstrakcyjną.

## Sprawdź się

1. Czym różni się metoda wirtualna od abstrakcyjnej?
2. Klasa `Zwierze` jest abstrakcyjna i ma metodę `abstract string Dzwiek();`. Co musi zrobić klasa `Kot : Zwierze`?
3. Czy klasa w C# może jednocześnie dziedziczyć po `Pojazd` i implementować `IDisposable` oraz `IComparable<Pojazd>`?
4. Jakiego interfejsu użyjesz, żeby `List.Sort()` umiała sortować twoje obiekty?
5. Kiedy wybrać interfejs zamiast klasy abstrakcyjnej?

**Odpowiedzi:** 1. Wirtualna ma implementację i może być nadpisana; abstrakcyjna nie ma ciała i musi zostać zaimplementowana w klasie pochodnej. 2. Zaimplementować `public override string Dzwiek()` (albo sama zostać klasą abstrakcyjną). 3. Tak — jedna klasa bazowa i dowolna liczba interfejsów. 4. `IComparable<T>` (metoda `CompareTo`). 5. Gdy chcemy opisać zdolność wspólną dla niespokrewnionych klas, potrzebujemy wielu „typów bazowych” albo luźnego powiązania (np. do testów).$t0$),
  ($t0$inf04-wyjatki$t0$, $t0$**W skrócie:** **wyjątek** to obiekt opisujący błąd, który wystąpił w czasie działania programu (dzielenie przez zero, zły format liczby, brak pliku). Kod, który może zawieść, umieszcza się w bloku **`try`**; **`catch`** przechwytuje wyjątek określonego typu i go obsługuje; **`finally`** wykonuje się **zawsze** (np. zamknięcie pliku); **`throw`** zgłasza wyjątek. Nieobsłużony wyjątek kończy program. Wyjątki służą do sytuacji **wyjątkowych** — zwykłej walidacji danych lepiej dokonać warunkiem (`TryParse`).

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

**Odpowiedzi:** 1. Komunikat z bloku `catch (FormatException)`, a następnie komunikat z `finally`. 2. Ogólny `Exception` przechwyciłby wszystko, więc szczegółowy blok byłby nieosiągalny (błąd kompilacji). 3. `IndexOutOfRangeException`. 4. Nie — wynik to `double.PositiveInfinity`. 5. `throw;` zachowuje oryginalny ślad stosu, `throw ex;` go nadpisuje, przez co traci się informację o miejscu powstania błędu.$t0$),
  ($t0$inf04-cpp-dziedziczenie$t0$, $t0$**W skrócie:** dziedziczenie w C++ zapisuje się `class Pochodna : public Bazowa`. Klasa pochodna przejmuje pola i metody bazowej i może dodawać własne. **Polimorfizm** działa tylko dla metod oznaczonych **`virtual`** i tylko przy dostępie przez **wskaźnik lub referencję** do klasy bazowej. Metoda **czysto wirtualna** (`virtual void f() = 0;`) czyni klasę **abstrakcyjną**. Klasa bazowa używana polimorficznie musi mieć **wirtualny destruktor**. C++ — w odróżnieniu od C# i Javy — pozwala na **wielodziedziczenie** klas.

## Dziedziczenie

```cpp
class Zwierze
{
protected:                       // dostępne w klasach pochodnych
    string imie;
public:
    Zwierze(string imie) : imie(move(imie)) {}
    virtual ~Zwierze() = default;               // wirtualny destruktor!
    virtual string dzwiek() const { return "..."; }
    void przedstaw() const { cout << imie << " mowi: " << dzwiek() << '\n'; }
};

class Pies : public Zwierze
{
public:
    Pies(string imie) : Zwierze(move(imie)) {}  // wywołanie konstruktora bazowego
    string dzwiek() const override { return "Hau!"; }
    void aportuj() const { cout << imie << " przynosi patyk\n"; }
};

class Kot : public Zwierze
{
public:
    using Zwierze::Zwierze;                       // dziedziczenie konstruktorów (C++11)
    string dzwiek() const override { return "Miau!"; }
};
```

Kolejność: konstruktor **bazowej** → konstruktor **pochodnej**; destruktory odwrotnie: **pochodna** → **bazowa**.

### Tryby dziedziczenia

| Składnik w bazowej | `: public` | `: protected` | `: private` |
|---|---|---|---|
| `public` | public | protected | private |
| `protected` | protected | protected | private |
| `private` | niedostępny | niedostępny | niedostępny |

Prawie zawsze używa się **`public`** — wyraża relację „jest”. Uwaga: dla `class` domyślny tryb dziedziczenia to `private` — trzeba pisać `public` jawnie.

## Metody wirtualne i polimorfizm

```cpp
int main()
{
    vector<unique_ptr<Zwierze>> zoo;
    zoo.push_back(make_unique<Pies>("Burek"));
    zoo.push_back(make_unique<Kot>("Filemon"));

    for (const auto& z : zoo)
        z->przedstaw();          // Burek mowi: Hau!   Filemon mowi: Miau!
}
```

Dzięki `virtual` wywołanie `dzwiek()` w `przedstaw()` trafia do wersji z **rzeczywistego** typu obiektu — **późne wiązanie** przez tablicę metod wirtualnych (**vtable**).

Bez `virtual`:

```cpp
class A { public: string kto() const { return "A"; } };
class B : public A { public: string kto() const { return "B"; } };

A* p = new B();
p->kto();          // "A" — decyduje typ WSKAŹNIKA (wiązanie wczesne)
```

### Wycinanie obiektu (object slicing)

```cpp
Pies p("Reksio");
Zwierze z = p;      // KOPIA tylko części bazowej
z.dzwiek();         // "..." — polimorfizm nie działa na kopii
Zwierze& r = p;     // referencja — działa
r.dzwiek();         // "Hau!"
```

Polimorfizm w C++ wymaga **wskaźnika lub referencji**.

### override i final (C++11)

- `override` — kompilator sprawdza, czy metoda faktycznie nadpisuje wirtualną (literówka w nazwie lub brak `const` = błąd zamiast cichego błędu logicznego),
- `final` — zakaz dalszego nadpisywania metody albo dziedziczenia po klasie.

## Klasy abstrakcyjne

```cpp
class Figura
{
public:
    virtual ~Figura() = default;
    virtual double pole() const = 0;        // czysto wirtualna
    virtual double obwod() const = 0;
    virtual string nazwa() const { return "figura"; }
};

class Kolo : public Figura
{
    double r;
public:
    explicit Kolo(double r) : r(r) {}
    double pole() const override { return 3.14159 * r * r; }
    double obwod() const override { return 2 * 3.14159 * r; }
    string nazwa() const override { return "kolo"; }
};

// Figura f;          // BŁĄD — nie można utworzyć obiektu klasy abstrakcyjnej
Figura* f = new Kolo(2);
cout << f->pole();
delete f;             // dzięki wirtualnemu destruktorowi wywoła się ~Kolo i ~Figura
```

Klasa z samymi metodami czysto wirtualnymi pełni w C++ rolę **interfejsu** (w C++ nie ma słowa `interface`).

## Wirtualny destruktor

```cpp
Zwierze* z = new Pies("Azor");
delete z;
```

Jeśli destruktor `Zwierze` **nie** jest wirtualny, wywoła się tylko `~Zwierze` — część `Pies` nie zostanie posprzątana (zachowanie niezdefiniowane, wyciek). Zasada: **klasa z jakąkolwiek metodą wirtualną ma wirtualny destruktor**.

## Rzutowanie w hierarchii

```cpp
Zwierze* z = zoo[0].get();
if (Pies* p = dynamic_cast<Pies*>(z))   // nullptr, gdy z nie wskazuje na Psa
    p->aportuj();
```

`dynamic_cast` działa tylko dla klas polimorficznych (z metodą wirtualną). `static_cast` nie sprawdza typu — szybszy, ale niebezpieczny przy pomyłce.

## Wielodziedziczenie

```cpp
class Drukowalny { public: virtual void drukuj() const = 0; virtual ~Drukowalny() = default; };
class Zapisywalny { public: virtual void zapisz() const = 0; virtual ~Zapisywalny() = default; };

class Raport : public Drukowalny, public Zapisywalny
{
public:
    void drukuj() const override { cout << "drukuje\n"; }
    void zapisz() const override { cout << "zapisuje\n"; }
};
```

**Problem diamentu**: `B` i `C` dziedziczą po `A`, a `D` po `B` i `C` — `D` ma dwie kopie `A`. Rozwiązanie: **dziedziczenie wirtualne** (`class B : virtual public A`). W praktyce wielodziedziczenie stosuje się głównie z klasami-interfejsami (bez pól).

## Porównanie z C# i Javą

| | C++ | C# | Java |
|---|---|---|---|
| Składnia | `class B : public A` | `class B : A` | `class B extends A` |
| Wywołanie bazowego konstruktora | lista inicjalizacyjna `: A(x)` | `: base(x)` | `super(x)` |
| Metoda wirtualna | `virtual` (opt-in) | `virtual` (opt-in) | domyślnie wszystkie |
| Nadpisanie | `override` (opcjonalne, zalecane) | `override` (wymagane) | `@Override` (adnotacja) |
| Klasa abstrakcyjna | metoda `= 0` | `abstract` | `abstract` |
| Wielodziedziczenie klas | **tak** | nie (interfejsy) | nie (interfejsy) |

## Na egzaminie

- `class Pies : public Zwierze`; konstruktor bazowy przez listę inicjalizacyjną.
- Polimorfizm: `virtual` + wskaźnik/referencja do klasy bazowej.
- `virtual f() = 0;` → klasa abstrakcyjna, nie da się utworzyć obiektu.
- Wirtualny destruktor w klasie bazowej z metodami wirtualnymi.
- C++ ma wielodziedziczenie.

## Sprawdź się

1. Co wypisze `Zwierze* z = new Kot("Mruczek"); z->przedstaw();`?
2. Jak zmieni się wynik, jeśli usuniemy `virtual` przy `dzwiek()` w klasie `Zwierze`?
3. Dlaczego destruktor klasy `Zwierze` powinien być wirtualny?
4. Jak zapisać metodę czysto wirtualną `obwod` zwracającą `double`?
5. Do czego służy słowo `override`?

**Odpowiedzi:** 1. `Mruczek mowi: Miau!`. 2. Wypisze `Mruczek mowi: ...` — wywoła się wersja z klasy bazowej. 3. Żeby `delete` przez wskaźnik na klasę bazową wywołał też destruktor klasy pochodnej (inaczej wyciek / zachowanie niezdefiniowane). 4. `virtual double obwod() const = 0;`. 5. Do oznaczenia, że metoda nadpisuje metodę wirtualną — kompilator zgłosi błąd, jeśli w klasie bazowej nie ma pasującej metody wirtualnej.$t0$),
  ($t0$inf04-cpp-funkcje$t0$, $t0$**W skrócie:** funkcja w C++ ma **typ zwracany**, **nazwę**, **listę parametrów** i **ciało**. Argumenty można przekazać na trzy sposoby: **przez wartość** (funkcja dostaje kopię — oryginał się nie zmienia), **przez referencję** `int&` (funkcja pracuje na oryginale) i **przez wskaźnik** `int*` (funkcja dostaje adres i odwołuje się do oryginału przez `*`). Duże obiekty przekazuje się przez **stałą referencję** `const string&` — bez kopiowania i bez ryzyka zmiany. Funkcję trzeba **zadeklarować przed użyciem** (definicja lub prototyp nad `main`).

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

**Odpowiedzi:** 1. 1 — funkcja zmieniła kopię. 2. `void f(int& x)` (lub wskaźnik `int* x` i `*x = 10`, wywołanie `f(&a)`). 3. `zeruj(&licznik);`. 4. `(*p)++` zwiększa wartość wskazywaną, `*p++` odczytuje wartość i przesuwa wskaźnik na następny element. 5. Unika się kopiowania całego wektora, a `const` gwarantuje, że funkcja go nie zmieni.$t0$),
  ($t0$inf04-cpp-klasy$t0$, $t0$**W skrócie:** klasa w C++ łączy **pola** (dane) i **metody** (funkcje składowe) i dzieli je na sekcje **`public:`**, **`protected:`** i **`private:`** (domyślnie w `class` wszystko jest prywatne, w `struct` — publiczne). **Konstruktor** ma nazwę klasy i inicjalizuje obiekt — najlepiej przez **listę inicjalizacyjną**; **destruktor** `~Klasa()` sprząta. Obiekty mogą żyć na **stosie** (`Punkt p(1, 2);` — usuwane automatycznie) albo na **stercie** (`new` / `delete`, lepiej `make_unique`). Definicję klasy kończy **średnik** po klamrze.

## Definicja klasy

```cpp
#include <iostream>
#include <string>
using namespace std;

class Prostokat
{
private:                          // dostęp tylko z wnętrza klasy
    double a;
    double b;

public:                           // interfejs publiczny
    Prostokat();                              // konstruktor domyślny
    Prostokat(double a, double b);            // konstruktor z parametrami

    double pole() const;                      // const — metoda nie zmienia obiektu
    double obwod() const;
    void skaluj(double k);

    double getA() const { return a; }         // getter zdefiniowany w klasie
    void setA(double wartosc)                 // setter z walidacją
    {
        if (wartosc > 0) a = wartosc;
    }
};                                            // <-- średnik!

// definicje metod poza klasą — operator zakresu ::
Prostokat::Prostokat() : a(1), b(1) {}

Prostokat::Prostokat(double a, double b) : a(a), b(b)   // lista inicjalizacyjna
{
    if (a <= 0 || b <= 0) throw invalid_argument("Boki musza byc dodatnie");
}

double Prostokat::pole() const { return a * b; }
double Prostokat::obwod() const { return 2 * (a + b); }
void Prostokat::skaluj(double k) { a *= k; b *= k; }

int main()
{
    Prostokat p1;                 // konstruktor domyślny — BEZ nawiasów!
    Prostokat p2(3, 4);
    Prostokat p3{2.5, 2};         // inicjalizacja klamrowa
    cout << p2.pole() << '\n';    // 12
    p2.skaluj(2);
    cout << p2.obwod() << '\n';   // 28
    // p2.a = 5;                  // BŁĄD — pole prywatne
}
```

Pułapka: `Prostokat p1();` to **deklaracja funkcji** zwracającej `Prostokat`, a nie obiekt (*most vexing parse*). Obiekt z konstruktorem domyślnym: `Prostokat p1;` lub `Prostokat p1{};`.

Zwykle klasę dzieli się na **plik nagłówkowy** `Prostokat.h` (definicja klasy) i **plik źródłowy** `Prostokat.cpp` (definicje metod).

## Modyfikatory dostępu

| Sekcja | Dostęp |
|---|---|
| `public:` | z każdego miejsca |
| `protected:` | z tej klasy i klas pochodnych |
| `private:` | tylko z tej klasy (i jej „przyjaciół” — `friend`) |

`class` — domyślnie `private`, `struct` — domyślnie `public`. Poza tym są identyczne; zwyczajowo `struct` stosuje się do prostych zbiorów danych bez logiki.

**Hermetyzacja**: pola prywatne, dostęp przez metody publiczne (gettery/settery) z walidacją.

## Konstruktory

```cpp
class Uczen
{
    string imie;
    int rocznik;
    vector<int> oceny;
public:
    Uczen() = default;                                     // domyślny wygenerowany przez kompilator
    Uczen(string imie, int rocznik)
        : imie(move(imie)), rocznik(rocznik) {}            // lista inicjalizacyjna
    explicit Uczen(string imie) : Uczen(imie, 2008) {}     // delegowanie do innego konstruktora
};
```

- **Lista inicjalizacyjna** (`: pole(wartosc)`) inicjalizuje pola **przed** wejściem do ciała konstruktora — jest wydajniejsza i konieczna dla pól `const`, referencji i obiektów bez konstruktora domyślnego.
- Jeśli zdefiniujemy jakikolwiek konstruktor, kompilator **nie wygeneruje** domyślnego (chyba że `= default`).
- `explicit` blokuje niejawne konwersje (`Uczen u = "Ola";` — błąd).
- Kompilator generuje też automatycznie **konstruktor kopiujący**, **operator przypisania** i **destruktor**.

## Destruktor

```cpp
class Plik
{
    FILE* f;
public:
    Plik(const char* nazwa) { f = fopen(nazwa, "w"); }
    ~Plik() { if (f) fclose(f); }     // wywoływany automatycznie
};

void zapis()
{
    Plik p("log.txt");
    // ...
}   // tu p wychodzi z zakresu — destruktor zamyka plik
```

Destruktor: nazwa `~Klasa`, brak parametrów i typu zwracanego, jeden na klasę. Obiekty na stosie niszczone są w **odwrotnej kolejności** do tworzenia.

## Obiekty na stosie i na stercie

```cpp
Prostokat a(2, 3);                 // stos — automatyczne zniszczenie
a.pole();

Prostokat* p = new Prostokat(2, 3);// sterta
p->pole();                          // -> dla wskaźnika
(*p).pole();                        // to samo
delete p;                           // obowiązkowo! inaczej wyciek

#include <memory>
auto u = make_unique<Prostokat>(2, 3);   // inteligentny wskaźnik — delete automatycznie
u->pole();
```

## Wskaźnik this

`this` to wskaźnik na bieżący obiekt: `this->a = a;` (gdy parametr przesłania pole), zwracanie `*this` w metodach łańcuchowych.

## Metody const, składniki statyczne

```cpp
class Licznik
{
    static int ile;                // jedno dla całej klasy
public:
    Licznik() { ile++; }
    static int ileObiektow() { return ile; }
};
int Licznik::ile = 0;              // definicja pola statycznego poza klasą

cout << Licznik::ileObiektow();
```

Metoda oznaczona `const` nie może zmieniać pól obiektu — tylko takie metody można wywołać na obiekcie `const` i przez `const&`.

## Przeciążanie operatorów

```cpp
class Wektor
{
public:
    double x, y;
    Wektor(double x = 0, double y = 0) : x(x), y(y) {}
    Wektor operator+(const Wektor& o) const { return Wektor(x + o.x, y + o.y); }
    bool operator==(const Wektor& o) const { return x == o.x && y == o.y; }
};

ostream& operator<<(ostream& os, const Wektor& w)     // wypisywanie przez cout
{
    return os << "(" << w.x << ", " << w.y << ")";
}

Wektor a(1, 2), b(3, 4);
cout << a + b;          // (4, 6)
```

## Funkcje i klasy zaprzyjaźnione

`friend` daje funkcji lub klasie dostęp do prywatnych składników. Używa się oszczędnie (np. dla `operator<<`), bo osłabia hermetyzację.

## Na egzaminie

- `class Nazwa { private: ... public: ... };` — średnik po klamrze.
- Domyślny dostęp: `class` — private, `struct` — public.
- Konstruktor: nazwa klasy; lista inicjalizacyjna `: pole(wart)`.
- Destruktor `~Nazwa()` — sprzątanie, wywoływany automatycznie.
- Metody poza klasą: `Typ Klasa::metoda()`; wskaźnik na obiekt — `->`.

## Sprawdź się

1. Jaki jest domyślny poziom dostępu do pól w `class`, a jaki w `struct`?
2. Dlaczego `Prostokat p();` nie tworzy obiektu?
3. Zapisz konstruktor klasy `Punkt` z polami `x`, `y`, używając listy inicjalizacyjnej.
4. Kiedy zostanie wywołany destruktor obiektu utworzonego na stosie w funkcji?
5. Jak wywołać metodę `pole()` na obiekcie wskazywanym przez `Prostokat* p`?

**Odpowiedzi:** 1. `class` — private, `struct` — public. 2. Kompilator traktuje to jako deklarację funkcji `p` zwracającej `Prostokat` (most vexing parse); obiekt to `Prostokat p;` lub `Prostokat p{};`. 3. `Punkt(double x, double y) : x(x), y(y) {}`. 4. Przy wyjściu z zakresu (bloku), w którym go utworzono — automatycznie. 5. `p->pole()` (lub `(*p).pole()`).$t0$),
  ($t0$inf04-cpp-start$t0$, $t0$**W skrócie:** C++ to język **kompilowany** do kodu maszynowego — szybki, z bezpośrednim dostępem do pamięci, wieloparadygmatowy (strukturalny i obiektowy). Program zaczyna się od funkcji **`main`**, biblioteki dołącza się dyrektywą **`#include`**, a wejście/wyjście konsoli obsługują strumienie **`std::cin`** i **`std::cout`**. Kod kompiluje się kompilatorem (g++/MinGW, clang, MSVC) w IDE (Visual Studio, Code::Blocks, CLion, VS Code) lub z linii poleceń, a wynikiem jest plik wykonywalny `.exe`.

## Pierwszy program

```cpp
#include <iostream>      // strumienie wejścia/wyjścia
#include <string>

using namespace std;     // pozwala pisać cout zamiast std::cout

int main()
{
    string imie;
    int wiek;

    cout << "Podaj imie: ";
    cin >> imie;                     // wczytuje do pierwszego białego znaku
    cout << "Podaj wiek: ";
    cin >> wiek;

    cout << "Czesc, " << imie << "! Za rok bedziesz mial " << wiek + 1 << " lat." << endl;
    return 0;                        // 0 = poprawne zakończenie
}
```

| Element | Znaczenie |
|---|---|
| `#include <iostream>` | dyrektywa preprocesora — dołącza plik nagłówkowy biblioteki |
| `using namespace std;` | otwiera przestrzeń nazw biblioteki standardowej (w dużych projektach unika się jej i pisze `std::`) |
| `int main()` | punkt wejścia; zwraca kod zakończenia do systemu |
| `cout <<` | wypisanie (operator wstawiania do strumienia) |
| `cin >>` | wczytanie (operator pobierania ze strumienia) |
| `endl` / `"\n"` | nowa linia (`endl` dodatkowo opróżnia bufor — wolniejszy) |
| `return 0;` | w `main` można pominąć — kompilator doda go sam |

Wczytanie całej linii ze spacjami:

```cpp
string zdanie;
getline(cin, zdanie);
// po wcześniejszym cin >> liczba w buforze zostaje Enter:
cin.ignore();               // pominięcie znaku nowej linii przed getline
```

Polskie znaki w konsoli Windows bywają zniekształcone — na egzaminie zwykle pisze się bez nich albo ustawia stronę kodową (`system("chcp 65001");` lub `SetConsoleOutputCP(65001)`).

## Kompilacja i uruchomienie

**Linia poleceń (g++/MinGW):**

```bash
g++ main.cpp -o program        # kompilacja do program.exe
g++ -std=c++17 -Wall main.cpp -o program   # standard języka + ostrzeżenia
./program                      # uruchomienie (Windows: program.exe)
g++ main.cpp funkcje.cpp -o program        # kilka plików naraz
```

**Visual Studio:** Nowy projekt → **Aplikacja konsolowa** (C++) → kod w pliku `.cpp` → `Ctrl+F5` (uruchom bez debugowania). Kompilator MSVC.

**Code::Blocks / Dev-C++:** File → New → Project → Console application → C++; Build and run (`F9`).

Etapy: **preprocesor** (`#include`, `#define`) → **kompilacja** do kodu obiektowego `.o` → **linkowanie** z bibliotekami → `.exe`. Błąd składni zgłasza kompilator, błąd `undefined reference` — linker.

## Podział na pliki

```cpp
// matematyka.h — plik nagłówkowy: deklaracje
#pragma once                     // ochrona przed wielokrotnym dołączeniem
int kwadrat(int x);
```

```cpp
// matematyka.cpp — definicje
#include "matematyka.h"          // własne pliki w cudzysłowie
int kwadrat(int x) { return x * x; }
```

```cpp
// main.cpp
#include <iostream>
#include "matematyka.h"
int main() { std::cout << kwadrat(5); }
```

`#include <...>` szuka w katalogach biblioteki standardowej, `#include "..."` najpierw w katalogu projektu.

## Formatowanie wyjścia

```cpp
#include <iomanip>
double pi = 3.14159265;
cout << fixed << setprecision(2) << pi << endl;   // 3.14
cout << setw(8) << 42 << endl;                    // wyrównanie do 8 znaków
cout << hex << 255 << endl;                       // ff
cout << boolalpha << true << endl;                // true zamiast 1
```

Alternatywa w stylu C: `printf("%.2f\n", pi);` (biblioteka `<cstdio>`). W C++20/23 dostępne jest `std::format` / `std::print`.

## Argumenty wiersza poleceń

```cpp
int main(int argc, char* argv[])
{
    // argc — liczba argumentów (z nazwą programu), argv[0] — nazwa programu
    for (int i = 1; i < argc; i++)
        cout << argv[i] << endl;
}
```

## Najczęstsze błędy początkujących

| Błąd | Skutek |
|---|---|
| brak `;` po instrukcji lub po definicji klasy `};` | błąd kompilacji |
| brak `#include <string>` przy użyciu `string` | czasem działa „przypadkiem”, czasem błąd |
| `cin >>` przed `getline` bez `cin.ignore()` | `getline` wczytuje pustą linię |
| `=` zamiast `==` w warunku | warunek zawsze prawdziwy (przypisanie) |
| zmienna lokalna bez inicjalizacji | **wartość przypadkowa** (śmieci w pamięci) |
| dzielenie `int / int` | wynik całkowity: `7 / 2 == 3` |

## C++ na tle C# i Javy

| | C++ | C# / Java |
|---|---|---|
| Wynik kompilacji | kod maszynowy | kod pośredni dla maszyny wirtualnej |
| Pamięć | ręczne zarządzanie (`new`/`delete`) lub RAII, inteligentne wskaźniki | garbage collector |
| Wskaźniki | pełne | brak (C# ma je tylko w `unsafe`) |
| Inicjalizacja zmiennych lokalnych | brak — wartość przypadkowa | kompilator wymusza |
| Kontrola indeksów tablic | brak (zachowanie niezdefiniowane) | wyjątek |
| Wielodziedziczenie klas | tak | nie |

## Na egzaminie

- Szkielet: `#include <iostream>`, `using namespace std;`, `int main() { ... return 0; }`.
- `cout <<` wypisuje, `cin >>` wczytuje; całą linię — `getline(cin, s)`.
- Kompilacja: `g++ plik.cpp -o program`.
- Zmienne lokalne inicjalizuj — C++ nie robi tego za ciebie.

## Sprawdź się

1. Do czego służy `#include <iostream>`?
2. Co oznacza wartość `0` zwracana przez `main`?
3. Użytkownik wpisuje „Jan Kowalski”, a program wczytuje `cin >> imie;`. Co znajdzie się w zmiennej?
4. Zapisz polecenie kompilujące `zadanie.cpp` do programu `zadanie` w standardzie C++17.
5. Jak wypisać liczbę `2.0/3` z dokładnością do trzech miejsc po przecinku?

**Odpowiedzi:** 1. Dołącza bibliotekę strumieni wejścia/wyjścia (`cin`, `cout`). 2. Poprawne zakończenie programu (kod zwracany do systemu). 3. Tylko „Jan” — `cin >>` czyta do pierwszej spacji; całą linię wczyta `getline`. 4. `g++ -std=c++17 zadanie.cpp -o zadanie`. 5. `cout << fixed << setprecision(3) << 2.0 / 3;` (z `#include <iomanip>`) → 0.667.$t0$),
  ($t0$inf04-cpp-sterowanie$t0$, $t0$**W skrócie:** instrukcje sterujące w C++ wyglądają prawie tak samo jak w C#, Javie i JavaScripcie: **`if` / `else if` / `else`**, **`switch`**, operator warunkowy **`?:`** oraz pętle **`for`**, **`while`**, **`do-while`** i **zakresowa `for (auto x : kolekcja)`**. Różnice, które łatwo przeoczyć: w warunku może stać dowolna liczba (0 = fałsz, reszta = prawda), więc pomyłka `=` zamiast `==` **kompiluje się**; w `switch` bez `break` wykonanie **przechodzi do kolejnego** `case` (*fall-through*).

## Instrukcja if

```cpp
int punkty;
cin >> punkty;

if (punkty >= 90)
    cout << "celujacy\n";
else if (punkty >= 75)
    cout << "bardzo dobry\n";
else if (punkty >= 50)
    cout << "dostateczny\n";
else
    cout << "niedostateczny\n";
```

Operatory logiczne: `&&` (i), `||` (lub), `!` (nie) — z **wartościowaniem skróconym**. Można też pisać słownie: `and`, `or`, `not`.

```cpp
if (wiek >= 18 && wiek <= 65) { /* ... */ }
if (!(x > 0)) { /* x nie jest dodatnie */ }
```

### Pułapka: przypisanie w warunku

```cpp
int x = 5;
if (x = 0)           // przypisuje 0 → warunek fałszywy, a x zmienione!
    cout << "zero";
// poprawnie: if (x == 0)
```

Kompilator z `-Wall` ostrzeże. Niektórzy piszą „warunki Yody” `if (0 == x)` — pomyłka `0 = x` daje błąd kompilacji.

### Pułapka: dyndający else

```cpp
if (a > 0)
    if (b > 0)
        cout << "oba dodatnie";
else                     // należy do WEWNĘTRZNEGO if, mimo wcięcia!
    cout << "a niedodatnie?";
```

Rozwiązanie: **zawsze klamry** przy zagnieżdżonych warunkach.

## Operator warunkowy

```cpp
string wynik = (punkty >= 50) ? "zdal" : "nie zdal";
int maks = a > b ? a : b;
```

## switch

```cpp
char op;
double a, b;
cin >> a >> op >> b;

switch (op)
{
    case '+': cout << a + b; break;
    case '-': cout << a - b; break;
    case '*': cout << a * b; break;
    case '/':
        if (b != 0) cout << a / b;
        else cout << "Dzielenie przez zero!";
        break;
    default:
        cout << "Nieznany operator";
}
```

- Wyrażenie w `switch` musi być **typu całkowitego** lub `char`/`enum` — **nie `string`**, nie `double`.
- Bez `break` wykonanie przechodzi do kolejnego `case` (czasem celowo: kilka wartości, jeden kod).
- Deklarując zmienną w `case`, otocz kod klamrami `{ }`.

```cpp
switch (miesiac)
{
    case 12: case 1: case 2: cout << "zima"; break;
    case 3: case 4: case 5:  cout << "wiosna"; break;
    // ...
}
```

## Pętla for

```cpp
for (int i = 0; i < 10; i++)          // 0..9
    cout << i << " ";

for (int i = 10; i > 0; i -= 2)       // 10 8 6 4 2
    cout << i << " ";

for (int i = 0, j = 9; i < j; i++, j--)   // dwa liczniki
    swap(t[i], t[j]);                 // odwrócenie tablicy
```

Każda z trzech części jest opcjonalna: `for (;;)` to pętla nieskończona.

## Pętla zakresowa (range-based for, C++11)

```cpp
vector<int> oceny = {5, 4, 3, 6};
for (int o : oceny) cout << o << " ";        // kopia elementu

for (int& o : oceny) o += 1;                 // referencja — można zmieniać elementy

for (const auto& s : listaNapisow)           // bez kopiowania, tylko odczyt
    cout << s << "\n";
```

## while i do-while

```cpp
// while — może nie wykonać się ani razu
int n = 12345, cyfry = 0;
while (n > 0)
{
    n /= 10;
    cyfry++;
}

// do-while — wykona się co najmniej raz (walidacja wejścia)
int liczba;
do
{
    cout << "Podaj liczbe z zakresu 1-10: ";
    cin >> liczba;
} while (liczba < 1 || liczba > 10);
```

Bezpieczne wczytywanie, gdy użytkownik wpisze literę:

```cpp
while (!(cin >> liczba))
{
    cin.clear();                                        // wyczyść stan błędu
    cin.ignore(numeric_limits<streamsize>::max(), '\n');// usuń błędne dane
    cout << "To nie liczba, sprobuj ponownie: ";
}
```

## break, continue, return

- `break` — wyjście z najbliższej pętli lub `switch`,
- `continue` — przejście do następnego obrotu,
- `return` — wyjście z całej funkcji (także z zagnieżdżonych pętli),
- `goto` — istnieje, ale się go nie używa.

```cpp
// pierwsza liczba podzielna przez 7 i 11 większa od 500
for (int i = 501; ; i++)
{
    if (i % 7 != 0) continue;
    if (i % 11 == 0) { cout << i; break; }
}
```

## Pętle zagnieżdżone — przykłady egzaminacyjne

```cpp
// trójkąt z gwiazdek
for (int w = 1; w <= 5; w++)
{
    for (int k = 1; k <= w; k++) cout << '*';
    cout << '\n';
}

// liczby pierwsze do 100
for (int n = 2; n <= 100; n++)
{
    bool pierwsza = true;
    for (int d = 2; d * d <= n; d++)
        if (n % d == 0) { pierwsza = false; break; }
    if (pierwsza) cout << n << " ";
}
```

## Losowanie

```cpp
#include <random>
mt19937 gen(random_device{}());                 // generator
uniform_int_distribution<int> kostka(1, 6);     // zakres WŁĄCZNIE z 6
int rzut = kostka(gen);

// styl C (prostszy, gorszej jakości)
#include <cstdlib>
#include <ctime>
srand(time(nullptr));      // raz na początku programu
int r = rand() % 6 + 1;    // 1..6
```

## Na egzaminie

- `=` w warunku to przypisanie — porównanie to `==`.
- `switch` tylko dla typów całkowitych i `char`; `break` po każdym `case`.
- `for (auto x : v)` — kopia, `for (auto& x : v)` — modyfikacja elementów.
- `do-while` — co najmniej jedno wykonanie (walidacja danych).
- `rand() % 6 + 1` → 1–6; `srand(time(nullptr))` tylko raz.

## Sprawdź się

1. Co wypisze `int x = 3; if (x = 0) cout << "A"; else cout << "B";`?
2. Ile razy wykona się ciało pętli `for (int i = 1; i < 100; i *= 3)`?
3. Czy w C++ można użyć `switch` na zmiennej typu `string`?
4. Co się stanie, jeśli w `switch` po `case 1:` zabraknie `break`, a zmienna ma wartość 1?
5. Zapisz pętlę `do-while`, która wczytuje liczby, dopóki użytkownik nie poda liczby dodatniej.

**Odpowiedzi:** 1. `B` — `x = 0` przypisuje zero, warunek jest fałszywy. 2. 5 razy (i = 1, 3, 9, 27, 81). 3. Nie — tylko typy całkowite, `char` i wyliczenia; dla napisów używa się `if-else`. 4. Wykona się kod z `case 1`, a potem kolejnych `case` aż do najbliższego `break` (fall-through). 5. `int n; do { cin >> n; } while (n <= 0);`.$t0$),
  ($t0$inf04-cpp-stl$t0$, $t0$**W skrócie:** **STL** (Standard Template Library) to część biblioteki standardowej C++ złożona z trzech elementów: **kontenerów** (`vector`, `list`, `deque`, `set`, `map`, `unordered_map`, `stack`, `queue`), **iteratorów** (uogólnionych wskaźników do przechodzenia po kontenerach) i **algorytmów** z nagłówka `<algorithm>` (`sort`, `find`, `count`, `reverse`, `binary_search`, `min_element`…). Algorytmy działają na **zakresie** `[begin, end)` — dzięki temu ten sam `sort` posortuje wektor, tablicę i fragment kontenera.

## Kontenery

| Kontener | Nagłówek | Opis | Dostęp / wyszukiwanie |
|---|---|---|---|
| `vector<T>` | `<vector>` | dynamiczna tablica | `[i]` O(1), szukanie O(n) |
| `deque<T>` | `<deque>` | kolejka dwustronna | dodawanie na obu końcach O(1) |
| `list<T>` | `<list>` | lista dwukierunkowa | wstawianie O(1), brak `[i]` |
| `array<T,N>` | `<array>` | tablica o stałym rozmiarze | `[i]` O(1) |
| `set<T>` | `<set>` | posortowany zbiór **unikalnych** | O(log n) |
| `multiset<T>` | `<set>` | posortowany, z powtórzeniami | O(log n) |
| `map<K,V>` | `<map>` | słownik z kluczami **posortowanymi** | O(log n) |
| `unordered_set<T>` | `<unordered_set>` | zbiór z haszowaniem | średnio O(1) |
| `unordered_map<K,V>` | `<unordered_map>` | słownik z haszowaniem | średnio O(1) |
| `stack<T>` | `<stack>` | stos (LIFO) | `push`, `pop`, `top` |
| `queue<T>` | `<queue>` | kolejka (FIFO) | `push`, `pop`, `front` |
| `priority_queue<T>` | `<queue>` | kolejka priorytetowa (kopiec, domyślnie maks.) | `top` O(1), `push`/`pop` O(log n) |

`map` i `set` są zbudowane na drzewie czerwono-czarnym (posortowane), `unordered_*` — na tablicy haszującej (szybsze, bez kolejności).

## map — słownik

```cpp
#include <map>
map<string, int> wiek;
wiek["Ola"] = 17;
wiek["Jan"] = 18;
wiek.insert({"Ala", 16});

cout << wiek["Ola"];           // 17
// uwaga: wiek["Nikt"] DODAJE klucz z wartością 0!

if (wiek.count("Jan")) { }     // czy istnieje (0 lub 1)
if (wiek.find("Ala") != wiek.end()) { }
if (wiek.contains("Ala")) { }  // C++20

for (const auto& [imie, lata] : wiek)      // przejście w kolejności kluczy (C++17)
    cout << imie << ": " << lata << '\n';  // Ala, Jan, Ola — alfabetycznie

wiek.erase("Jan");
```

Zliczanie wystąpień słów:

```cpp
map<string, int> licznik;
string slowo;
while (cin >> slowo) licznik[slowo]++;
```

## set — zbiór

```cpp
#include <set>
set<int> s = {5, 1, 3, 1, 5};    // {1, 3, 5} — bez duplikatów, posortowany
s.insert(2);
s.erase(3);
bool jest = s.count(5);
for (int x : s) cout << x << ' ';  // 1 2 5
```

Usunięcie duplikatów z wektora: `set<int> u(v.begin(), v.end());`.

## stack i queue

```cpp
stack<int> st;
st.push(1); st.push(2);
st.top();    // 2
st.pop();    // usuwa, NIC nie zwraca
st.empty();

queue<string> q;
q.push("A"); q.push("B");
q.front();   // "A"
q.pop();

priority_queue<int> pq;                               // największy na wierzchu
priority_queue<int, vector<int>, greater<int>> minpq; // najmniejszy na wierzchu
```

## Iteratory

Iterator wskazuje element kontenera: `begin()` — pierwszy, `end()` — **za ostatnim** (nie wolno go dereferencjonować).

```cpp
vector<int> v = {4, 2, 7};
for (auto it = v.begin(); it != v.end(); ++it)
    cout << *it << ' ';

auto it = v.begin() + 1;   // iterator na drugi element (tylko dla iteratorów dostępu swobodnego)
v.erase(it);
v.rbegin(); v.rend();      // iteratory odwrotne
```

## Algorytmy (nagłówek algorithm)

```cpp
#include <algorithm>
#include <numeric>
vector<int> v = {5, 2, 9, 1, 5, 6};

sort(v.begin(), v.end());                          // 1 2 5 5 6 9
sort(v.begin(), v.end(), greater<int>());          // malejąco
sort(v.begin(), v.end(), [](int a, int b) { return a % 10 < b % 10; });  // własne kryterium
stable_sort(...);                                  // stabilne

reverse(v.begin(), v.end());
auto it = find(v.begin(), v.end(), 9);             // iterator lub end()
if (it != v.end()) cout << "indeks: " << (it - v.begin());

int ile = count(v.begin(), v.end(), 5);
int parzyste = count_if(v.begin(), v.end(), [](int x) { return x % 2 == 0; });

auto mn = *min_element(v.begin(), v.end());
auto mx = *max_element(v.begin(), v.end());
int suma = accumulate(v.begin(), v.end(), 0);      // <numeric>

sort(v.begin(), v.end());
bool jest = binary_search(v.begin(), v.end(), 6);  // wymaga posortowania!
auto pos = lower_bound(v.begin(), v.end(), 5);     // pierwszy element >= 5

v.erase(unique(v.begin(), v.end()), v.end());      // usuń sąsiednie duplikaty (po sortowaniu)
fill(v.begin(), v.end(), 0);
swap(a, b);
int m = max(3, 7);
```

Algorytmy działają też na zwykłych tablicach:

```cpp
int t[] = {3, 1, 2};
sort(t, t + 3);            // wskaźniki jako iteratory
```

## string jako kontener

`std::string` ma iteratory, więc działają na nim algorytmy:

```cpp
string s = "kajak";
string r(s.rbegin(), s.rend());             // odwrócony
bool palindrom = (s == r);
sort(s.begin(), s.end());                   // litery posortowane — test anagramu
transform(s.begin(), s.end(), s.begin(), ::toupper);
int a = count(s.begin(), s.end(), 'a');
```

## pair i tuple

```cpp
pair<string, int> p = {"Ola", 17};
p.first; p.second;
auto [imie, wiek] = p;                      // rozpakowanie (C++17)

vector<pair<int, string>> wyniki = {{90, "Jan"}, {75, "Ola"}};
sort(wyniki.rbegin(), wyniki.rend());       // malejąco po punktach
```

## Jak wybrać kontener

| Potrzeba | Wybór |
|---|---|
| lista elementów, dostęp po indeksie | `vector` |
| unikalne elementy, sprawdzanie „czy jest” | `unordered_set` (lub `set`, gdy potrzebna kolejność) |
| klucz → wartość | `unordered_map` (lub `map` — posortowane klucze) |
| LIFO | `stack` |
| FIFO | `queue` |
| zawsze najmniejszy/największy element | `priority_queue` |
| częste wstawianie na początku i końcu | `deque` |

## Na egzaminie

- `sort(v.begin(), v.end())` — sortowanie rosnąco; `greater<int>()` — malejąco.
- `find` zwraca iterator; brak elementu = `end()`.
- `binary_search` tylko na posortowanym zakresie.
- `map` — klucze posortowane, `operator[]` dodaje brakujący klucz.
- `stack::pop()` nie zwraca wartości — najpierw `top()`.

## Sprawdź się

1. Jaki kontener wybierzesz, by policzyć wystąpienia każdego słowa i wypisać je alfabetycznie?
2. Co zawiera `set<int> s = {4, 1, 4, 2};` i w jakiej kolejności?
3. Jak posortować `vector<int> v` malejąco?
4. Co zwróci `find(v.begin(), v.end(), 100)`, jeśli w wektorze nie ma 100?
5. Dlaczego `cout << m["X"];` dla mapy bez klucza `"X"` zmienia jej zawartość?

**Odpowiedzi:** 1. `map<string, int>`. 2. `{1, 2, 4}` — posortowane, bez duplikatów. 3. `sort(v.begin(), v.end(), greater<int>());` (lub `sort(v.rbegin(), v.rend());`). 4. `v.end()`. 5. Bo `operator[]` przy braku klucza wstawia go z wartością domyślną (0); do samego sprawdzenia służy `count`, `find` lub `contains`.$t0$),
  ($t0$inf04-cpp-tablice$t0$, $t0$**W skrócie:** w C++ są trzy główne sposoby przechowywania wielu wartości: **tablica wbudowana** `int t[10]` (stały rozmiar, brak kontroli indeksów, nie zna własnej długości), **`std::array`** (stały rozmiar, ale zachowuje się jak obiekt) i **`std::vector`** (dynamiczna tablica, która rośnie przy `push_back` — domyślny wybór). Tekst przechowuje się w **`std::string`**; stare **C-napisy** to tablice `char` zakończone znakiem `'\0'`. Indeksy zawsze od **0** do **rozmiar − 1**.

## Tablica wbudowana

```cpp
int oceny[5];                       // 5 elementów, wartości przypadkowe (lokalnie)
int t[5] = {3, 4, 5, 2, 6};         // inicjalizacja
int z[5] = {};                      // same zera
int u[] = {1, 2, 3};                // rozmiar wywnioskowany: 3
const int N = 10;
double pomiary[N];                  // rozmiar musi być stałą czasu kompilacji

int rozmiar = sizeof(t) / sizeof(t[0]);   // 5 — działa tylko tam, gdzie zadeklarowano tablicę

for (int i = 0; i < 5; i++)
    cout << t[i] << " ";
```

- **Brak kontroli zakresu**: `t[5]` w tablicy 5-elementowej to **zachowanie niezdefiniowane** — program może zadziałać, wypisać śmieci albo się wysypać.
- Tablicy nie można przypisać do innej (`a = b` — błąd) ani porównać `==`.
- Przekazana do funkcji staje się wskaźnikiem — trzeba podać rozmiar osobno.

### Tablica dwuwymiarowa

```cpp
int m[3][4] = {
    {1, 2, 3, 4},
    {5, 6, 7, 8},
    {9, 10, 11, 12}
};
for (int w = 0; w < 3; w++)
{
    for (int k = 0; k < 4; k++)
        cout << setw(4) << m[w][k];
    cout << '\n';
}
```

## std::array (C++11)

```cpp
#include <array>
array<int, 5> a = {3, 1, 4, 1, 5};
a.size();          // 5 — zna swój rozmiar
a.at(2);           // 4, z kontrolą zakresu (wyjątek out_of_range)
a.front(); a.back();
array<int, 5> b = a;   // kopiowanie i porównanie działają
```

## std::vector — dynamiczna tablica

```cpp
#include <vector>

vector<int> v;                 // pusty
vector<int> w(5);              // 5 zer
vector<int> x(5, 7);           // 5 siódemek
vector<int> y = {4, 8, 15};

v.push_back(10);               // dodaj na koniec
v.push_back(20);
v.pop_back();                  // usuń ostatni
v.size();                      // liczba elementów
v.empty();                     // czy pusty
v[0];                          // dostęp bez kontroli
v.at(0);                       // dostęp z kontrolą (wyjątek)
v.front(); v.back();
v.insert(v.begin() + 1, 99);   // wstaw na pozycję 1
v.erase(v.begin());            // usuń pierwszy
v.clear();                     // wyczyść
v.resize(10);                  // zmień rozmiar
```

Przechodzenie:

```cpp
for (size_t i = 0; i < y.size(); i++) cout << y[i] << " ";
for (int e : y) cout << e << " ";
for (auto it = y.begin(); it != y.end(); ++it) cout << *it << " ";   // iteratory
```

Wektor 2D:

```cpp
vector<vector<int>> plansza(3, vector<int>(3, 0));   // 3x3 zer
plansza[1][2] = 5;
```

Wczytanie n liczb:

```cpp
int n;
cin >> n;
vector<int> dane(n);
for (int& d : dane) cin >> d;
```

**Pojemność a rozmiar**: `size()` to liczba elementów, `capacity()` — zarezerwowane miejsce. Gdy brakuje miejsca, wektor alokuje większy blok (zwykle 2×) i przenosi dane — dlatego `push_back` ma zamortyzowany koszt O(1). `reserve(n)` rezerwuje miejsce z góry.

## Napisy: std::string

```cpp
#include <string>
string s = "Programowanie";
s.length();                 // 13 (to samo co s.size())
s[0];                       // 'P'
s + " w C++";               // konkatenacja
s += "!";
s.substr(0, 7);             // "Program" (start, długość)
s.find("gram");             // 3; gdy brak — string::npos
s.replace(0, 7, "Kod");     // zamiana fragmentu
s.insert(0, ">> ");
s.erase(0, 3);
s.empty();
s == "abc";                 // porównanie działa normalnie
s < "xyz";                  // porównanie leksykograficzne
```

Przetwarzanie znaków — biblioteka `<cctype>`:

```cpp
for (char& c : s)
    c = toupper(c);                    // tolower, isalpha, isdigit, isspace, isupper

int litery = 0;
for (char c : s) if (isalpha(c)) litery++;
```

Odwracanie i podział na słowa:

```cpp
#include <algorithm>
#include <sstream>
string r = s;
reverse(r.begin(), r.end());

stringstream ss("Ala ma kota");
string slowo;
while (ss >> slowo) cout << slowo << '\n';
```

Konwersje: `stoi`, `stod`, `to_string`.

## C-napisy (tablice char)

```cpp
char imie[20] = "Ola";       // 'O','l','a','\0', reszta zer
#include <cstring>
strlen(imie);                // 3 — liczy do '\0'
strcpy(cel, zrodlo);         // kopiowanie (ryzyko przepełnienia bufora!)
strcat(cel, zrodlo);         // doklejenie
strcmp(a, b);                // 0 gdy równe, <0 / >0 przy różnicy
```

Znak `'\0'` (kod 0) kończy napis — tablica musi mieć na niego miejsce. Porównanie `a == b` dla C-napisów porównuje **adresy**, nie treść. W nowym kodzie używa się `std::string`; C-napisy spotyka się przy `argv`, starych bibliotekach i literałach.

## Typowe algorytmy na tablicach

```cpp
// suma i średnia
int suma = 0;
for (int x : v) suma += x;
double sr = static_cast<double>(suma) / v.size();

// maksimum z indeksem
int imax = 0;
for (size_t i = 1; i < v.size(); i++)
    if (v[i] > v[imax]) imax = i;

// zliczanie wystąpień
int ile = 0;
for (int x : v) if (x == szukana) ile++;

// odwrócenie w miejscu
for (size_t i = 0, j = v.size() - 1; i < j; i++, j--)
    swap(v[i], v[j]);
```

## Porównanie

| | `int t[N]` | `array<int,N>` | `vector<int>` | `string` |
|---|---|---|---|---|
| Rozmiar | stały, kompilacja | stały, kompilacja | **zmienny** | zmienny |
| Zna swój rozmiar | nie (poza zakresem deklaracji) | `size()` | `size()` | `size()` / `length()` |
| Kontrola zakresu | brak | `at()` | `at()` | `at()` |
| Kopiowanie `=` | nie | tak | tak | tak |
| Pamięć | stos | stos | sterta | sterta (krótkie napisy — w obiekcie) |

## Na egzaminie

- Indeksy od 0 do n−1; wyjście poza zakres w C++ **nie zgłasza błędu** automatycznie.
- `vector`: `push_back`, `size`, `[]`, `at`, `pop_back`, `clear`.
- `string`: `length`, `substr(start, dl)`, `find` (`npos` gdy brak), `+`.
- C-napis kończy się `'\0'`; nowy kod — `std::string`.

## Sprawdź się

1. Ile elementów ma `vector<int> v(4, 2);` i jakie mają wartości?
2. Co zwróci `string("informatyka").substr(2, 5)`?
3. Ile bajtów zajmuje tablica `char s[] = "kot";`?
4. Czym różni się `v[10]` od `v.at(10)` dla wektora 5-elementowego?
5. Jak sprawdzić, czy `find` nie znalazł fragmentu w napisie?

**Odpowiedzi:** 1. 4 elementy o wartości 2. 2. `"forma"`. 3. 4 bajty (trzy litery + `'\0'`). 4. `v[10]` to zachowanie niezdefiniowane (brak kontroli), `v.at(10)` zgłosi wyjątek `out_of_range`. 5. Porównać wynik z `string::npos`.$t0$),
  ($t0$inf04-cpp-typy$t0$, $t0$**W skrócie:** C++ jest językiem **statycznie typowanym** — każda zmienna ma typ ustalony w kodzie. Typy wbudowane to całkowite (`int`, `short`, `long long`, wersje `unsigned`), zmiennoprzecinkowe (`float`, `double`), znakowy `char` i logiczny `bool`. Rozmiary zależą od platformy (`int` ma zwykle 4 bajty). **Stałe** deklaruje się słowem `const` (lub `constexpr` — znane w czasie kompilacji). **Konwersje** mogą być niejawne (z ryzykiem utraty danych) lub jawne — w nowoczesnym C++ przez `static_cast`.

## Typy podstawowe

| Typ | Typowy rozmiar | Zakres / precyzja | Przykład |
|---|---|---|---|
| `bool` | 1 B | `true` / `false` | `bool zdal = true;` |
| `char` | 1 B | −128…127 lub 0…255 (kod znaku ASCII) | `char c = 'A';` |
| `short` | 2 B | −32 768…32 767 | |
| `int` | 4 B | ok. ±2,1·10⁹ | `int n = 42;` |
| `unsigned int` | 4 B | 0…ok. 4,29·10⁹ | |
| `long` | 4 B (Windows) / 8 B (Linux) | zależny od systemu | |
| `long long` | 8 B | ok. ±9,2·10¹⁸ | `long long silnia = 1LL;` |
| `float` | 4 B | ~7 cyfr znaczących | `float f = 1.5f;` |
| `double` | 8 B | ~15–16 cyfr | `double x = 3.14;` |
| `long double` | 8–16 B | większa precyzja (zależna od kompilatora) | |

Rozmiar sprawdza operator `sizeof`: `cout << sizeof(int);`. Zakresy — `<limits>`: `numeric_limits<int>::max()`. Typy o **gwarantowanym** rozmiarze: `int32_t`, `int64_t`, `uint8_t` z `<cstdint>`.

**Przepełnienie**: `int x = 2147483647; x++;` — dla typów ze znakiem to zachowanie niezdefiniowane (w praktyce zwykle −2147483648). Silnię 20! liczy się w `long long`, 13! nie mieści się już w `int`.

## Deklaracja i inicjalizacja

```cpp
int a;            // NIEZAINICJOWANA — wartość przypadkowa (zmienna lokalna)
int b = 5;        // inicjalizacja kopiująca
int c(5);         // bezpośrednia
int d{5};         // jednolita (klamrowa) — zalecana od C++11
int e{};          // zero
int f{3.7};       // BŁĄD — klamry nie pozwalają na zawężającą konwersję
auto g = 2.5;     // typ wywnioskowany: double
auto h = 10LL;    // long long
```

Zmienne **globalne** i `static` są inicjalizowane zerem, **lokalne — nie**.

## Literały

| Zapis | Typ / znaczenie |
|---|---|
| `42` | `int` |
| `42u`, `42L`, `42LL`, `42ULL` | unsigned, long, long long, unsigned long long |
| `3.14` | `double` |
| `3.14f` | `float` |
| `1e6` | 1 000 000.0 (`double`) |
| `0x1F`, `017`, `0b1010` | szesnastkowy, ósemkowy, dwójkowy (C++14) |
| `1'000'000` | separator cyfr (C++14) |
| `'A'` | `char` |
| `"tekst"` | tablica znaków (C-napis) zakończona `'\0'` |
| `"tekst"s` | `std::string` (z `using namespace std::string_literals`) |

## Stałe

```cpp
const double PI = 3.14159;           // nie można zmienić po inicjalizacji
constexpr int ROZMIAR = 10;          // stała czasu kompilacji — np. rozmiar tablicy
int tab[ROZMIAR];

#define MAX 100                      // makro preprocesora — styl C, unikać w C++
enum class Kolor { Czerwony, Zielony, Niebieski };   // wyliczenie z zakresem
Kolor k = Kolor::Zielony;
```

`const` przy parametrze funkcji (`const string& s`) gwarantuje, że funkcja nie zmieni argumentu.

## Operatory — na co uważać

- `7 / 2` → **3** (dzielenie całkowite), `7 / 2.0` → 3.5, `7 % 2` → 1, `-7 % 2` → −1.
- `%` działa tylko na typach całkowitych (dla `double` — funkcja `fmod`).
- `++i` / `i++`, `+=`, `-=` jak w C#.
- Porównanie liczb zmiennoprzecinkowych przez `==` jest ryzykowne: `0.1 + 0.2 == 0.3` → `false`. Porównuje się z tolerancją: `fabs(a - b) < 1e-9`.

## Konwersje typów

### Niejawne

```cpp
int i = 3.99;        // 3 — obcięcie części ułamkowej (ostrzeżenie)
double d = 5;        // 5.0 — bezpieczne poszerzenie
char c = 65;         // 'A'
int kod = 'a';       // 97
bool b = 7;          // true (każda wartość różna od 0)
unsigned u = -1;     // 4294967295 — zaskakujące!
```

W wyrażeniach mieszanych typ „węższy” jest podnoszony do „szerszego”: `int + double` → `double`.

### Jawne (rzutowanie)

```cpp
int a = 7, b = 2;
double w = static_cast<double>(a) / b;   // 3.5 — zalecany styl C++
double w2 = (double)a / b;               // styl C — działa, ale mniej bezpieczny
int z = static_cast<int>(3.99);          // 3
char znak = static_cast<char>(66);       // 'B'
```

| Rzutowanie | Zastosowanie |
|---|---|
| `static_cast` | zwykłe konwersje między typami liczbowymi, w hierarchii klas (bez sprawdzania) |
| `dynamic_cast` | bezpieczne rzutowanie w dół hierarchii klas polimorficznych (sprawdza w czasie działania) |
| `const_cast` | dodanie/usunięcie `const` |
| `reinterpret_cast` | niskopoziomowa reinterpretacja bitów — ostrożnie |

### Konwersje tekst ↔ liczba

```cpp
#include <string>
int n = stoi("123");             // string → int (wyjątek invalid_argument przy błędzie)
double d = stod("3.14");
long long ll = stoll("9000000000");
string s = to_string(42);        // liczba → string
int cyfra = '7' - '0';           // znak cyfry → liczba
char znak = '0' + 5;             // liczba → znak '5'
```

## Zakres i czas życia zmiennych

- **lokalna** — w bloku `{ }`, znika po wyjściu z bloku,
- **globalna** — poza funkcjami, widoczna w całym pliku (unikać),
- **`static` lokalna** — zachowuje wartość między wywołaniami funkcji,
- przesłonięcie: zmienna lokalna o tej samej nazwie ukrywa globalną (globalna dostępna jako `::nazwa`).

```cpp
int licznikWywolan()
{
    static int ile = 0;     // inicjalizacja tylko raz
    return ++ile;
}
```

## Na egzaminie

- `int` (4 B), `long long` (8 B), `double`, `char` (1 B), `bool`.
- Zmienne lokalne bez inicjalizacji mają przypadkową wartość.
- `const` / `constexpr` — stałe; `#define` to styl C.
- `static_cast<double>(a) / b` — dzielenie z częścią ułamkową.
- `stoi`, `stod`, `to_string` — konwersje tekst ↔ liczba.

## Sprawdź się

1. Jaki typ wybierzesz do zapisania 20! (ok. 2,4·10¹⁸)?
2. Ile wynosi `int x = 9 / 4 * 4;`?
3. Co wypisze `cout << (char)('a' + 2);`?
4. Czym różni się `int a{3.5};` od `int a = 3.5;`?
5. Jak zamienić napis `"45"` na liczbę całkowitą?

**Odpowiedzi:** 1. `long long` (lub `unsigned long long`). 2. 8 (9 / 4 = 2, potem 2 · 4). 3. `c`. 4. Inicjalizacja klamrowa zgłosi błąd kompilacji (konwersja zawężająca), zwykła — po cichu obetnie do 3. 5. `stoi("45")`.$t0$),
  ($t0$inf04-java-klasy$t0$, $t0$**W skrócie:** w Javie cały kod jest w **klasach**. Klasa ma **pola**, **konstruktory** i **metody**; obiekt tworzy się operatorem `new`. Dostęp regulują modyfikatory **`public`**, **`protected`**, **`private`** i **domyślny (pakietowy)** — bez słowa kluczowego, widoczny w obrębie pakietu. Java **nie ma właściwości** jak C#, więc do pól prywatnych dostęp dają metody **`getX()`** i **`setX()`**. Każda klasa dziedziczy po `Object`, więc warto nadpisywać `toString()`, `equals()` i `hashCode()`.

## Klasa i obiekt

```java
public class Uczen {
    // pola prywatne
    private String imie;
    private String nazwisko;
    private int rokUrodzenia;
    private final List<Integer> oceny = new ArrayList<>();

    // pole statyczne — wspólne dla wszystkich obiektów
    private static int licznik = 0;

    // konstruktor
    public Uczen(String imie, String nazwisko, int rokUrodzenia) {
        this.imie = imie;                 // this — pole obiektu
        this.nazwisko = nazwisko;
        setRokUrodzenia(rokUrodzenia);    // walidacja przez setter
        licznik++;
    }

    // przeciążony konstruktor wywołujący inny przez this(...)
    public Uczen(String imie, String nazwisko) {
        this(imie, nazwisko, 2008);
    }

    // gettery i settery
    public String getImie() { return imie; }
    public int getRokUrodzenia() { return rokUrodzenia; }

    public void setRokUrodzenia(int rok) {
        if (rok < 1900 || rok > java.time.Year.now().getValue())
            throw new IllegalArgumentException("Nieprawidlowy rok: " + rok);
        this.rokUrodzenia = rok;
    }

    // metody
    public void dodajOcene(int ocena) {
        if (ocena < 1 || ocena > 6) throw new IllegalArgumentException("Ocena 1-6");
        oceny.add(ocena);
    }

    public double srednia() {
        if (oceny.isEmpty()) return 0;
        int suma = 0;
        for (int o : oceny) suma += o;
        return (double) suma / oceny.size();
    }

    public static int getLicznik() { return licznik; }

    @Override
    public String toString() {
        return imie + " " + nazwisko + " (sr. " + String.format("%.2f", srednia()) + ")";
    }
}
```

Użycie:

```java
Uczen u = new Uczen("Jan", "Kowalski", 2008);
u.dodajOcene(5);
u.dodajOcene(4);
System.out.println(u);                 // wywołuje toString()
System.out.println(u.srednia());       // 4.5
System.out.println(Uczen.getLicznik());// przez nazwę klasy
```

Konwencja JavaBeans: getter `getNazwa()`, dla `boolean` — `isAktywny()`, setter `setNazwa(...)`. IDE generuje je automatycznie (IntelliJ: `Alt+Insert` → Getter and Setter).

## Konstruktory

- Nazwa = nazwa klasy, **brak typu zwracanego**.
- Bez żadnego konstruktora kompilator dodaje **domyślny bezparametrowy**; po napisaniu własnego — domyślny znika.
- `this(...)` — wywołanie innego konstruktora tej klasy, musi być **pierwszą instrukcją**.
- `super(...)` — wywołanie konstruktora klasy bazowej, też jako pierwsza instrukcja.
- Pola niezainicjowane dostają wartości domyślne (0, `false`, `null`).

## Modyfikatory dostępu

| Modyfikator | Ta sama klasa | Ten sam pakiet | Podklasa w innym pakiecie | Wszędzie |
|---|---|---|---|---|
| `public` | ✔ | ✔ | ✔ | ✔ |
| `protected` | ✔ | ✔ | ✔ | ✘ |
| *(brak — pakietowy)* | ✔ | ✔ | ✘ | ✘ |
| `private` | ✔ | ✘ | ✘ | ✘ |

Różnice względem C#:
- brak modyfikatora w Javie = **dostęp pakietowy**, w C# = `private`,
- `protected` w Javie daje dostęp także **wszystkim klasom w tym samym pakiecie**.

Klasa najwyższego poziomu może być tylko `public` albo pakietowa; w jednym pliku najwyżej jedna klasa `public`.

## Inne modyfikatory

| Słowo | Znaczenie |
|---|---|
| `static` | składnik klasy, nie obiektu |
| `final` (pole) | wartość ustawiona raz (w deklaracji lub konstruktorze) |
| `final` (metoda) | nie można nadpisać |
| `final` (klasa) | nie można dziedziczyć (np. `String`) |
| `abstract` | klasa/metoda abstrakcyjna |

## Metody klasy Object

| Metoda | Do czego | Domyślnie |
|---|---|---|
| `toString()` | tekstowy opis obiektu | `Uczen@1b6d3586` |
| `equals(Object o)` | porównanie zawartości | porównuje referencje (jak `==`) |
| `hashCode()` | skrót do `HashMap`/`HashSet` | oparty na adresie |
| `getClass()` | informacja o typie | |

Kontrakt: jeśli nadpisujesz `equals`, **musisz** nadpisać `hashCode` (równe obiekty → równe skróty), inaczej `HashSet` i `HashMap` działają błędnie.

```java
@Override
public boolean equals(Object o) {
    if (this == o) return true;
    if (!(o instanceof Uczen inny)) return false;     // pattern matching (Java 16+)
    return imie.equals(inny.imie) && nazwisko.equals(inny.nazwisko);
}

@Override
public int hashCode() {
    return java.util.Objects.hash(imie, nazwisko);
}
```

## Rekordy (Java 16+)

Do klas przechowujących dane — kompilator generuje konstruktor, gettery (`nazwa()`), `equals`, `hashCode`, `toString`:

```java
public record Produkt(String nazwa, double cena) {
    public Produkt {                         // konstruktor kompaktowy — walidacja
        if (cena < 0) throw new IllegalArgumentException("Cena ujemna");
    }
}
Produkt p = new Produkt("Mysz", 49.99);
p.nazwa();    // "Mysz"
```

## Przekazywanie argumentów

Java przekazuje **zawsze przez wartość** — ale dla obiektów wartością jest **referencja**. Metoda może więc zmienić **stan** obiektu, ale nie podmieni obiektu na zewnątrz:

```java
void zmien(Uczen u) {
    u.dodajOcene(6);          // zmiana widoczna na zewnątrz
    u = new Uczen("X", "Y");  // NIE wpływa na zmienną wywołującego
}
```

## Wyliczenia (enum)

```java
public enum Dzien { PON, WT, SR, CZW, PT, SOB, ND;
    public boolean weekend() { return this == SOB || this == ND; }
}
Dzien d = Dzien.SOB;
d.weekend();          // true
Dzien.valueOf("PT");  // z napisu
```

## Na egzaminie

- Pola `private` + publiczne gettery/settery (`getImie`, `setImie`, `isAktywny`).
- `this(...)` / `super(...)` — pierwsza instrukcja konstruktora.
- Brak modyfikatora = dostęp **pakietowy**.
- Nadpisuj `toString()`; `equals()` zawsze razem z `hashCode()`.
- `final` — stała / brak nadpisywania / brak dziedziczenia.

## Sprawdź się

1. Jaki dostęp ma pole zadeklarowane jako `int wiek;` w klasie Javy?
2. Jak nazwiesz getter dla pola `boolean aktywny`?
3. Co wypisze `System.out.println(u)`, jeśli klasa nie nadpisuje `toString()`?
4. Dlaczego przy nadpisaniu `equals()` trzeba też nadpisać `hashCode()`?
5. Czy metoda może przez parametr podmienić obiekt w zmiennej wywołującego? Uzasadnij.

**Odpowiedzi:** 1. Pakietowy (widoczne w klasach tego samego pakietu). 2. `isAktywny()`. 3. Nazwę klasy i skrót, np. `Uczen@1b6d3586`. 4. Bo kolekcje haszujące (`HashMap`, `HashSet`) najpierw porównują `hashCode` — równe obiekty o różnych skrótach nie zostałyby uznane za równe. 5. Nie — Java przekazuje kopię referencji; metoda może zmienić stan obiektu, ale przypisanie nowego obiektu do parametru nie zmienia zmiennej na zewnątrz.$t0$),
  ($t0$inf04-java-kolekcje$t0$, $t0$**W skrócie:** **Java Collections Framework** to zestaw interfejsów i klas do przechowywania grup obiektów. Główne interfejsy: **`List`** (uporządkowana, z duplikatami, dostęp po indeksie), **`Set`** (bez duplikatów), **`Map`** (pary klucz → wartość), **`Queue`/`Deque`** (kolejki). Najczęściej używane implementacje to **`ArrayList`** (lista na tablicy dynamicznej) i **`HashMap`** (słownik z haszowaniem). Kolekcje przechowują tylko **obiekty** — dla liczb używa się klas opakowujących (`List<Integer>`).

## Hierarchia (uproszczona)

```text
Collection
├── List   → ArrayList, LinkedList
├── Set    → HashSet, LinkedHashSet, TreeSet
└── Queue  → LinkedList, ArrayDeque, PriorityQueue

Map        → HashMap, LinkedHashMap, TreeMap
```

Dobra praktyka: zmienną deklaruje się typem **interfejsu**, a tworzy konkretną klasą — łatwo potem zmienić implementację.

```java
List<String> imiona = new ArrayList<>();    // <> — operator diamentowy, typ wywnioskowany
Map<String, Integer> wiek = new HashMap<>();
```

## ArrayList

```java
import java.util.*;

List<String> lista = new ArrayList<>();
lista.add("Ala");                 // na koniec
lista.add("Ola");
lista.add(0, "Ela");              // na pozycję 0
lista.get(1);                     // "Ala"
lista.set(1, "Iza");              // podmiana
lista.size();                     // 3
lista.contains("Ola");            // true
lista.indexOf("Ola");             // 2; -1 gdy brak
lista.remove("Ola");              // usuń wartość
lista.remove(0);                  // usuń indeks
lista.isEmpty();
lista.clear();
```

Pułapka z `List<Integer>`: `lista.remove(1)` usuwa element o **indeksie** 1, a `lista.remove(Integer.valueOf(1))` — element o **wartości** 1.

Przechodzenie:

```java
for (int i = 0; i < lista.size(); i++) System.out.println(lista.get(i));
for (String s : lista) System.out.println(s);
lista.forEach(s -> System.out.println(s));
lista.forEach(System.out::println);       // referencja do metody
```

Usuwanie w trakcie przechodzenia — **nie** w pętli for-each (`ConcurrentModificationException`), tylko:

```java
lista.removeIf(s -> s.startsWith("A"));
// lub przez Iterator
Iterator<String> it = lista.iterator();
while (it.hasNext()) if (it.next().isEmpty()) it.remove();
```

Listy niemodyfikowalne: `List.of("a", "b")` (Java 9+) — `add` rzuci `UnsupportedOperationException`.

### ArrayList a LinkedList

| Operacja | `ArrayList` | `LinkedList` |
|---|---|---|
| `get(i)` | **O(1)** | O(n) |
| dodanie na koniec | O(1) zamortyzowane | O(1) |
| wstawienie/usunięcie na początku | O(n) | **O(1)** |
| pamięć | mniejsza | większa (węzły) |

W praktyce prawie zawsze `ArrayList`.

## HashMap

```java
Map<String, Integer> punkty = new HashMap<>();
punkty.put("Ola", 85);
punkty.put("Jan", 72);
punkty.put("Ola", 90);              // nadpisuje wartość dla istniejącego klucza

punkty.get("Ola");                  // 90
punkty.get("Nikt");                 // null!
punkty.getOrDefault("Nikt", 0);     // 0
punkty.containsKey("Jan");          // true
punkty.containsValue(72);
punkty.remove("Jan");
punkty.size();
punkty.putIfAbsent("Ela", 60);

for (Map.Entry<String, Integer> e : punkty.entrySet())
    System.out.println(e.getKey() + " -> " + e.getValue());

for (String klucz : punkty.keySet()) { }
for (int w : punkty.values()) { }
punkty.forEach((k, v) -> System.out.println(k + "=" + v));
```

Zliczanie wystąpień:

```java
Map<String, Integer> licznik = new HashMap<>();
for (String slowo : tekst.split("\\s+"))
    licznik.merge(slowo.toLowerCase(), 1, Integer::sum);
    // to samo: licznik.put(s, licznik.getOrDefault(s, 0) + 1);
```

**Kolejność**: `HashMap` nie gwarantuje kolejności elementów. `LinkedHashMap` zachowuje kolejność wstawiania, **`TreeMap`** sortuje klucze.

Klucze w `HashMap` muszą mieć poprawne `equals()` i `hashCode()` — dla `String` i klas opakowujących to działa od razu, dla własnych klas trzeba je nadpisać.

## Set

```java
Set<String> unikalne = new HashSet<>(List.of("a", "b", "a"));   // [a, b]
unikalne.add("c");          // true
unikalne.add("a");          // false — już jest
Set<Integer> posort = new TreeSet<>(List.of(5, 1, 3));          // [1, 3, 5]
```

## Kolejki

```java
Deque<Integer> stos = new ArrayDeque<>();
stos.push(1); stos.push(2);
stos.pop();        // 2 (LIFO)
stos.peek();

Queue<String> kolejka = new ArrayDeque<>();
kolejka.offer("A"); kolejka.offer("B");
kolejka.poll();    // "A" (FIFO), null gdy pusta
kolejka.peek();

PriorityQueue<Integer> pq = new PriorityQueue<>();   // najmniejszy pierwszy
```

Klasa `Stack` i `Vector` są przestarzałe — zamiast nich `ArrayDeque` i `ArrayList`.

## Sortowanie i klasa Collections

```java
List<Integer> liczby = new ArrayList<>(List.of(5, 2, 9, 1));
Collections.sort(liczby);                         // rosnąco
liczby.sort(Comparator.reverseOrder());           // malejąco
Collections.max(liczby); Collections.min(liczby);
Collections.shuffle(liczby);
Collections.reverse(liczby);
Collections.frequency(liczby, 5);

List<Uczen> uczniowie = new ArrayList<>();
uczniowie.sort(Comparator.comparing(Uczen::getNazwisko)
                         .thenComparing(Uczen::getImie));
uczniowie.sort(Comparator.comparingDouble(Uczen::srednia).reversed());
```

## Strumienie (Stream API, Java 8+)

```java
List<Integer> oceny = List.of(5, 3, 4, 6, 2, 5);

List<Integer> dobre = oceny.stream()
        .filter(o -> o >= 4)
        .sorted()
        .toList();                    // Java 16+; wcześniej collect(Collectors.toList())

double srednia = oceny.stream().mapToInt(Integer::intValue).average().orElse(0);
long ilePiatek = oceny.stream().filter(o -> o == 5).count();

Map<String, List<Uczen>> wgKlas = uczniowie.stream()
        .collect(Collectors.groupingBy(Uczen::getKlasa));
```

Odpowiednik LINQ z C#: `filter` = `Where`, `map` = `Select`, `sorted` = `OrderBy`.

## Porównanie z C#

| Java | C# |
|---|---|
| `ArrayList` / `List` | `List` |
| `HashMap` / `Map` | `Dictionary` |
| `HashSet` | `HashSet` |
| `ArrayDeque` (stos/kolejka) | `Stack`, `Queue` |
| `list.size()` | `list.Count` |
| `map.get(k)` zwraca `null` przy braku | `dict[k]` rzuca wyjątek, `TryGetValue` |
| Stream API | LINQ |

## Na egzaminie

- `List<String> l = new ArrayList<>();` — `add`, `get`, `set`, `remove`, `size`.
- `Map<K, V> m = new HashMap<>();` — `put`, `get`, `containsKey`, `getOrDefault`, `entrySet`.
- Kolekcje przechowują obiekty: `List<Integer>`, nie `List<int>`.
- `HashMap` bez kolejności, `TreeMap` posortowana, `LinkedHashMap` — kolejność wstawiania.
- Nie usuwaj elementów w for-each — `removeIf` lub iterator.

## Sprawdź się

1. Jaką kolekcję wybierzesz, by zapisać numer telefonu dla każdego imienia?
2. Co zwróci `map.get("X")`, jeśli klucza nie ma w `HashMap`?
3. Lista `List<Integer> l = new ArrayList<>(List.of(10, 20, 30));`. Co zawiera po `l.remove(1)`?
4. Jak posortować listę napisów alfabetycznie malejąco?
5. Dlaczego nie można napisać `ArrayList<double>`?

**Odpowiedzi:** 1. `HashMap<String, String>` (imię → numer). 2. `null`. 3. `[10, 30]` — usunięto element o indeksie 1. 4. `lista.sort(Comparator.reverseOrder());`. 5. Typy generyczne w Javie przyjmują tylko typy obiektowe — trzeba użyć `ArrayList<Double>`.$t0$),
  ($t0$inf04-java-okna$t0$, $t0$**W skrócie:** aplikacje okienkowe w Javie tworzy się w bibliotece **Swing** (starsza, wbudowana w JDK, klasy z prefiksem `J`: `JFrame`, `JButton`, `JTextField`) albo **JavaFX** (nowocześniejsza, osobna biblioteka OpenJFX, z widokiem opisanym w **FXML** i stylami CSS). Widok w JavaFX projektuje się wizualnie w programie **Scene Builder**, a logikę pisze w klasie **kontrolera** połączonej z FXML przez `fx:controller`, `fx:id` i `onAction`. Oba podejścia są **zdarzeniowe** — kod reaguje na kliknięcia i zmiany.

## Swing — podstawy

| Klasa | Rola |
|---|---|
| `JFrame` | główne okno |
| `JPanel` | kontener (panel) na inne komponenty |
| `JLabel` | etykieta tekstowa |
| `JButton` | przycisk |
| `JTextField` / `JPasswordField` / `JTextArea` | pole tekstowe jednoliniowe / hasła / wieloliniowe |
| `JCheckBox`, `JRadioButton` (+ `ButtonGroup`) | pola wyboru |
| `JComboBox` | lista rozwijana |
| `JList`, `JTable` | lista, tabela |
| `JOptionPane` | gotowe okna dialogowe (komunikat, pytanie, wprowadzanie) |

```java
import javax.swing.*;
import java.awt.*;

public class Kalkulator extends JFrame {
    private final JTextField poleA = new JTextField(8);
    private final JTextField poleB = new JTextField(8);
    private final JLabel wynik = new JLabel("Wynik: ");

    public Kalkulator() {
        super("Kalkulator");
        setLayout(new FlowLayout());               // menedżer układu
        add(new JLabel("a:")); add(poleA);
        add(new JLabel("b:")); add(poleB);

        JButton suma = new JButton("Dodaj");
        suma.addActionListener(e -> oblicz());     // obsługa kliknięcia (lambda)
        add(suma);
        add(wynik);

        setSize(400, 120);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);               // wyśrodkowanie
    }

    private void oblicz() {
        try {
            double a = Double.parseDouble(poleA.getText());
            double b = Double.parseDouble(poleB.getText());
            wynik.setText("Wynik: " + (a + b));
        } catch (NumberFormatException ex) {
            JOptionPane.showMessageDialog(this, "Podaj poprawne liczby", "Blad",
                    JOptionPane.ERROR_MESSAGE);
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new Kalkulator().setVisible(true));  // wątek GUI
    }
}
```

**Menedżery układu** (layout managers): `FlowLayout` (w rzędzie), `BorderLayout` (NORTH, SOUTH, EAST, WEST, CENTER — domyślny dla `JFrame`), `GridLayout` (siatka), `BoxLayout`, `GridBagLayout` (elastyczna siatka). Kreator graficzny Swing ma np. **NetBeans** (GUI Builder).

Zasada: GUI tworzy się i modyfikuje w **wątku obsługi zdarzeń** (EDT) — stąd `SwingUtilities.invokeLater`. Długich operacji nie wykonuje się w procedurze kliknięcia, bo okno „zamarza” (do tego `SwingWorker`).

## JavaFX — architektura

```text
Stage (okno) → Scene (scena) → korzeń (Parent, np. VBox) → węzły (Button, Label, TextField...)
```

| Pojęcie | Znaczenie |
|---|---|
| `Application` | klasa bazowa aplikacji, metoda `start(Stage)` |
| `Stage` | okno |
| `Scene` | zawartość okna (graf sceny) |
| `Node` | każdy element: kontrolka lub kontener |
| **Kontenery (layouty)** | `VBox` (pionowo), `HBox` (poziomo), `GridPane` (siatka), `BorderPane` (5 regionów), `StackPane` (warstwy), `AnchorPane` (kotwiczenie do krawędzi) |
| **Kontrolki** | `Label`, `Button`, `TextField`, `PasswordField`, `TextArea`, `CheckBox`, `RadioButton` + `ToggleGroup`, `ComboBox`, `ListView`, `TableView`, `Slider`, `DatePicker`, `ImageView` |

### FXML — widok

```xml
<?xml version="1.0" encoding="UTF-8"?>
<?import javafx.scene.control.*?>
<?import javafx.scene.layout.*?>

<VBox xmlns:fx="http://javafx.com/fxml"
      fx:controller="pl.szkola.KontrolerLogowania"
      spacing="10" alignment="CENTER" prefWidth="300">
    <Label text="Logowanie" style="-fx-font-size: 18px;"/>
    <TextField fx:id="poleLogin" promptText="Login"/>
    <PasswordField fx:id="poleHaslo" promptText="Haslo"/>
    <Button text="Zaloguj" onAction="#zaloguj" defaultButton="true"/>
    <Label fx:id="komunikat"/>
</VBox>
```

- `fx:controller` — pełna nazwa klasy kontrolera,
- `fx:id` — nazwa pola w kontrolerze, do którego zostanie wstrzyknięta kontrolka,
- `onAction="#zaloguj"` — metoda kontrolera wywoływana po kliknięciu.

### Kontroler

```java
package pl.szkola;

import javafx.fxml.FXML;
import javafx.scene.control.*;

public class KontrolerLogowania {
    @FXML private TextField poleLogin;       // nazwa = fx:id
    @FXML private PasswordField poleHaslo;
    @FXML private Label komunikat;

    @FXML
    private void initialize() {              // wywoływana po załadowaniu FXML
        komunikat.setText("");
    }

    @FXML
    private void zaloguj() {
        if (poleLogin.getText().isBlank() || poleHaslo.getText().isBlank()) {
            komunikat.setText("Uzupelnij wszystkie pola");
            komunikat.setStyle("-fx-text-fill: red;");
            return;
        }
        komunikat.setText("Witaj, " + poleLogin.getText() + "!");
    }
}
```

### Klasa startowa

```java
public class Aplikacja extends javafx.application.Application {
    @Override
    public void start(Stage stage) throws Exception {
        Parent root = FXMLLoader.load(getClass().getResource("logowanie.fxml"));
        stage.setTitle("Logowanie");
        stage.setScene(new Scene(root, 320, 240));
        stage.show();
    }
    public static void main(String[] args) { launch(args); }
}
```

## Scene Builder

Program do **wizualnego projektowania FXML** (przeciągnij i upuść):
- panel **Library** — kontrolki i kontenery,
- **Hierarchy** — drzewo elementów sceny,
- **Inspector**: **Properties** (tekst, czcionka, styl), **Layout** (rozmiary, marginesy, wyrównanie), **Code** (`fx:id`, `On Action`),
- w **Document → Controller** wpisuje się klasę kontrolera,
- **View → Show Sample Controller Skeleton** generuje szkielet kontrolera z polami `@FXML`.

Integracja z IDE: w IntelliJ / Eclipse plik `.fxml` można otworzyć w Scene Builderze (trzeba wskazać ścieżkę do programu).

## Zdarzenia i właściwości w JavaFX

```java
przycisk.setOnAction(e -> licznik++);
pole.textProperty().addListener((obs, stara, nowa) -> walidacja(nowa));
suwak.valueProperty().addListener((obs, s, n) -> etykieta.setText(String.format("%.0f", n)));
etykieta.textProperty().bind(pole.textProperty());   // wiązanie danych (binding)
poleTekst.setOnKeyReleased(e -> { if (e.getCode() == KeyCode.ENTER) szukaj(); });
```

Okna dialogowe: `Alert` (`AlertType.INFORMATION`, `ERROR`, `CONFIRMATION`), `TextInputDialog`, `FileChooser`.

Stylowanie: arkusz CSS z właściwościami `-fx-...` podpięty przez `scene.getStylesheets().add(...)`.

## Swing a JavaFX

| | Swing | JavaFX |
|---|---|---|
| Dostępność | w JDK | osobna biblioteka (OpenJFX), w projektach przez Maven/Gradle |
| Projektowanie widoku | kod lub kreator NetBeans | **FXML + Scene Builder** |
| Wygląd | „klasyczny” | nowoczesny, CSS, animacje, efekty |
| Wiązanie danych | ręczne | właściwości i `bind` |
| Model | komponenty `J...` | graf sceny `Stage → Scene → Node` |

## Na egzaminie

- Swing: `JFrame`, `JButton`, `JTextField`, `addActionListener`, `JOptionPane`.
- JavaFX: `Stage` → `Scene` → węzły; layouty `VBox`, `HBox`, `GridPane`, `BorderPane`.
- FXML: `fx:controller`, `fx:id`, `onAction="#metoda"`; w kontrolerze adnotacja `@FXML`.
- Scene Builder — wizualny edytor FXML.
- Odczyt pola tekstowego `getText()`, ustawienie `setText()`.

## Sprawdź się

1. Jak w FXML powiązać przycisk z metodą `oblicz` kontrolera?
2. Do czego służy atrybut `fx:id`?
3. Jaki kontener JavaFX ułoży elementy jeden pod drugim?
4. Jak w Swingu wyświetlić okno z komunikatem o błędzie?
5. Czym jest Scene Builder?

**Odpowiedzi:** 1. Atrybutem `onAction="#oblicz"` (metoda w kontrolerze oznaczona `@FXML`). 2. Nadaje kontrolce identyfikator — pole o tej nazwie z adnotacją `@FXML` w kontrolerze dostaje do niej referencję. 3. `VBox`. 4. `JOptionPane.showMessageDialog(okno, "Treść", "Błąd", JOptionPane.ERROR_MESSAGE);`. 5. Wizualnym edytorem plików FXML (projektowanie interfejsu JavaFX metodą przeciągnij i upuść).$t0$),
  ($t0$inf04-java-oop$t0$, $t0$**W skrócie:** w Javie klasa dziedziczy po **jednej** klasie słowem **`extends`** i może implementować **wiele interfejsów** słowem **`implements`**. Wszystkie metody instancji (poza `private`, `static`, `final`) są **domyślnie wirtualne** — nadpisanie w podklasie od razu daje polimorfizm; adnotacja **`@Override`** każe kompilatorowi to sprawdzić. **Klasa abstrakcyjna** (`abstract class`) nie może mieć obiektów i może zawierać metody bez ciała; **interfejs** to kontrakt, który od Javy 8 może mieć też metody **`default`** i **`static`**.

## Dziedziczenie

```java
public class Pracownik {
    protected String imie;
    protected double pensja;

    public Pracownik(String imie, double pensja) {
        this.imie = imie;
        this.pensja = pensja;
    }

    public double wyplata() { return pensja; }

    @Override
    public String toString() { return imie + ": " + wyplata() + " zl"; }
}

public class Kierownik extends Pracownik {
    private double premia;

    public Kierownik(String imie, double pensja, double premia) {
        super(imie, pensja);           // konstruktor bazowy — PIERWSZA instrukcja
        this.premia = premia;
    }

    @Override
    public double wyplata() {
        return super.wyplata() + premia;   // wywołanie wersji z klasy bazowej
    }
}
```

- `extends` — dziedziczenie, **tylko jedna** klasa bazowa.
- `super(...)` — konstruktor bazowy; jeśli go nie napiszemy, kompilator wstawi `super()` (wymaga konstruktora bezparametrowego w bazowej).
- `super.metoda()` — wersja z klasy bazowej.
- Każda klasa pośrednio dziedziczy po `java.lang.Object`.
- `final class` — nie można po niej dziedziczyć, `final` metoda — nie można jej nadpisać.

## Polimorfizm

```java
List<Pracownik> zespol = List.of(
    new Pracownik("Ola", 5000),
    new Kierownik("Jan", 7000, 1500)
);
for (Pracownik p : zespol) {
    System.out.println(p);     // Ola: 5000.0 zl   Jan: 8500.0 zl
}
```

W Javie nie trzeba oznaczać metod jako `virtual` — wybór wersji następuje w czasie działania według rzeczywistego typu obiektu. **`@Override`** nie jest obowiązkowe, ale chroni przed literówką (bez niego `wyplta()` byłaby nową metodą, a nie nadpisaniem).

Sprawdzanie typu:

```java
if (p instanceof Kierownik k) {      // Java 16+: sprawdzenie + rzutowanie
    System.out.println("Kierownik " + k.imie);
}
Kierownik k2 = (Kierownik) p;        // ClassCastException, gdy p nie jest Kierownikiem
```

## Klasy abstrakcyjne

```java
public abstract class Figura {
    private final String nazwa;

    protected Figura(String nazwa) { this.nazwa = nazwa; }

    public abstract double pole();          // bez ciała
    public abstract double obwod();

    public String opis() {                  // zwykła metoda
        return String.format("%s: pole=%.2f, obwod=%.2f", nazwa, pole(), obwod());
    }
}

public class Kolo extends Figura {
    private final double r;
    public Kolo(double r) { super("Kolo"); this.r = r; }
    @Override public double pole() { return Math.PI * r * r; }
    @Override public double obwod() { return 2 * Math.PI * r; }
}

// Figura f = new Figura("x");   // BŁĄD — klasa abstrakcyjna
Figura f = new Kolo(2);
System.out.println(f.opis());
```

Klasa z choć jedną metodą abstrakcyjną **musi** być abstrakcyjna. Podklasa musi zaimplementować wszystkie metody abstrakcyjne albo sama być abstrakcyjna.

## Interfejsy

```java
public interface Platnosc {
    double PROWIZJA = 0.01;                     // stała: domyślnie public static final

    boolean zaplac(double kwota);               // domyślnie public abstract

    default String potwierdzenie(double kwota) {// metoda domyślna (Java 8+)
        return "Zaplacono " + kwota + " zl";
    }

    static boolean poprawnaKwota(double k) {    // metoda statyczna interfejsu
        return k > 0;
    }
}

public interface Zwrot {
    void zwroc(double kwota);
}

public class Karta implements Platnosc, Zwrot {  // wiele interfejsów
    @Override public boolean zaplac(double kwota) { /* ... */ return true; }
    @Override public void zwroc(double kwota) { /* ... */ }
}

// klasa może naraz dziedziczyć i implementować
public class KartaFirmowa extends Karta implements Comparable<KartaFirmowa> { /* ... */ }
```

Cechy interfejsu:
- metody abstrakcyjne domyślnie `public abstract`, pola — `public static final` (stałe),
- **brak konstruktorów** i pól instancji,
- metody `default` (z implementacją), `static`, a od Javy 9 także `private`,
- interfejs może dziedziczyć po innych interfejsach (`interface A extends B, C`).

**Interfejs funkcyjny** — dokładnie jedna metoda abstrakcyjna; można go implementować **lambdą**:

```java
@FunctionalInterface
interface Operacja { int wykonaj(int a, int b); }

Operacja dodaj = (a, b) -> a + b;
dodaj.wykonaj(2, 3);   // 5
```

Gotowe interfejsy funkcyjne (`java.util.function`): `Function`, `Predicate`, `Consumer`, `Supplier`, `Comparator`.

## Ważne interfejsy biblioteki standardowej

| Interfejs | Metoda | Zastosowanie |
|---|---|---|
| `Comparable<T>` | `compareTo(T o)` | naturalny porządek — `Collections.sort(lista)` |
| `Comparator<T>` | `compare(T a, T b)` | porządek zewnętrzny — `lista.sort(Comparator.comparing(Uczen::getNazwisko))` |
| `Iterable<T>` | `iterator()` | pętla for-each |
| `Runnable` | `run()` | zadanie do wykonania w wątku |
| `AutoCloseable` | `close()` | `try-with-resources` |

```java
public class Uczen implements Comparable<Uczen> {
    private String nazwisko;
    @Override
    public int compareTo(Uczen o) { return nazwisko.compareTo(o.nazwisko); }
}
```

## Klasa abstrakcyjna czy interfejs

| | Klasa abstrakcyjna | Interfejs |
|---|---|---|
| Słowo przy klasie potomnej | `extends` (jedna) | `implements` (wiele) |
| Pola instancji | tak | nie (tylko stałe) |
| Konstruktory | tak | nie |
| Metody z ciałem | tak | `default`, `static`, `private` |
| Relacja | „jest” — wspólna natura | „potrafi” — zdolność |

## Kompozycja zamiast dziedziczenia

Dziedziczenie tylko dla relacji „jest”. Dla relacji „ma” — pole innej klasy:

```java
public class Samochod {
    private final Silnik silnik;          // samochód MA silnik
    public Samochod(Silnik s) { this.silnik = s; }
}
```

## Porównanie z C#

| | Java | C# |
|---|---|---|
| Dziedziczenie | `extends` | `:` |
| Implementacja interfejsu | `implements` | `:` |
| Konstruktor bazowy | `super(...)` w ciele | `: base(...)` w nagłówku |
| Metody wirtualne | domyślnie wszystkie | tylko `virtual` |
| Nadpisanie | `@Override` (adnotacja, zalecana) | `override` (wymagane) |
| Zakaz dziedziczenia | `final` | `sealed` |

## Na egzaminie

- `class B extends A` — jedna klasa bazowa; `implements X, Y` — wiele interfejsów.
- `super(...)` jako pierwsza instrukcja konstruktora.
- Metody w Javie są domyślnie wirtualne; `@Override` sprawdza nadpisanie.
- `abstract class` — bez obiektów; `interface` — kontrakt, pola to stałe.
- `Comparable` (`compareTo`) do sortowania własnych obiektów.

## Sprawdź się

1. Jak w Javie zapisać klasę `Kot`, która dziedziczy po `Zwierze` i implementuje `Comparable<Kot>`?
2. Co się stanie, jeśli w konstruktorze klasy pochodnej nie wywołamy `super(...)`, a klasa bazowa ma tylko konstruktor z parametrami?
3. Do czego służy adnotacja `@Override`?
4. Jakie modyfikatory mają niejawnie pola zadeklarowane w interfejsie?
5. Czym różni się `Comparable` od `Comparator`?

**Odpowiedzi:** 1. `public class Kot extends Zwierze implements Comparable<Kot>`. 2. Błąd kompilacji — kompilator wstawi `super()`, a takiego konstruktora nie ma. 3. Kompilator sprawdza, czy metoda rzeczywiście nadpisuje metodę z klasy bazowej lub interfejsu. 4. `public static final` (są stałymi). 5. `Comparable` implementuje sama klasa (naturalny porządek, `compareTo`), `Comparator` to osobny obiekt porównujący (`compare`) — można mieć wiele różnych porządków.$t0$),
  ($t0$inf04-java-start$t0$, $t0$**W skrócie:** Java to obiektowy język kompilowany do **kodu bajtowego (bytecode)**, który wykonuje **maszyna wirtualna Javy (JVM)** — stąd hasło „napisz raz, uruchamiaj wszędzie”. Do pisania programów potrzebny jest **JDK** (Java Development Kit: kompilator `javac`, narzędzia i biblioteki), do samego uruchamiania wystarczy środowisko uruchomieniowe (**JRE**, dziś zwykle część JDK). Każdy kod jest w **klasie**, program startuje od metody `public static void main(String[] args)`, a nazwa pliku musi być taka jak nazwa klasy publicznej.

## JDK, JRE, JVM

| Skrót | Pełna nazwa | Zawartość | Kto potrzebuje |
|---|---|---|---|
| **JVM** | Java Virtual Machine | wykonuje bytecode, zarządza pamięcią (garbage collector), kompiluje JIT | każdy komputer uruchamiający program |
| **JRE** | Java Runtime Environment | JVM + biblioteki standardowe | użytkownik programu |
| **JDK** | Java Development Kit | JRE + `javac`, `jar`, `javadoc`, `jshell`, debugger | programista |

Dystrybucje JDK: Oracle JDK, **OpenJDK** (Eclipse Temurin, Microsoft Build of OpenJDK, Amazon Corretto). Wersje **LTS** (wsparcie długoterminowe): 8, 11, 17, 21, 25.

```text
Program.java --[javac]--> Program.class (bytecode) --[JVM: interpretacja + JIT]--> kod maszynowy
```

Ten sam plik `.class` działa na Windows, Linuksie i macOS — wystarczy JVM dla danego systemu.

## Pierwszy program

```java
// plik: Witaj.java — nazwa pliku = nazwa klasy publicznej
import java.util.Scanner;

public class Witaj {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Podaj imie: ");
        String imie = sc.nextLine();

        System.out.print("Podaj wiek: ");
        int wiek = sc.nextInt();

        System.out.println("Czesc, " + imie + "! Masz " + wiek + " lat.");
        System.out.printf("Za 10 lat bedziesz miec %d lat%n", wiek + 10);

        sc.close();
    }
}
```

| Element | Znaczenie |
|---|---|
| `public class Witaj` | klasa publiczna — plik musi nazywać się `Witaj.java` |
| `public static void main(String[] args)` | punkt wejścia; `static` — bez tworzenia obiektu |
| `System.out.println` | wypisanie z nową linią (`print` — bez, `printf` — formatowanie) |
| `Scanner` | wczytywanie danych z klawiatury (`nextInt`, `nextDouble`, `nextLine`, `next`) |
| `import` | dołączenie klasy z pakietu (`java.lang` jest dołączony automatycznie) |

Pułapka `Scanner`: po `nextInt()` w buforze zostaje znak nowej linii, więc następne `nextLine()` zwróci pusty napis. Rozwiązanie: dodatkowe `sc.nextLine();` albo wczytywanie wszystkiego przez `nextLine()` i `Integer.parseInt(...)`.

## Kompilacja i uruchomienie z linii poleceń

```bash
javac Witaj.java          # kompilacja → Witaj.class
java Witaj                # uruchomienie (nazwa klasy, BEZ .class)
java Witaj.java           # Java 11+: kompilacja i uruchomienie jednego pliku naraz
javac -d out src/*.java   # pliki wynikowe do katalogu out
jar cfe app.jar Witaj Witaj.class   # spakowanie do archiwum JAR z klasą startową
java -jar app.jar         # uruchomienie JAR-a
java -version             # sprawdzenie wersji
```

`jshell` — interaktywna konsola do testowania fragmentów kodu.

## Środowiska programistyczne

| IDE | Uwagi |
|---|---|
| **IntelliJ IDEA** (Community — darmowa) | najpopularniejsze; New Project → Java, wybór JDK; uruchamianie zieloną strzałką przy `main` |
| **Eclipse** | darmowe; File → New → Java Project, potem klasa z `main` |
| **NetBeans** | darmowe, wbudowany kreator GUI Swing |
| **VS Code** | z pakietem Extension Pack for Java |

## Pakiety i struktura projektu

```java
package pl.szkola.oceny;           // pierwsza linia pliku — pakiet

import java.util.ArrayList;        // pojedyncza klasa
import java.util.*;                // wszystkie z pakietu (bez podpakietów)
```

Pakiet odpowiada katalogom: `pl/szkola/oceny/Uczen.java`. Konwencja nazw: odwrócona domena, małe litery.

Narzędzia budowania i zależności: **Maven** (`pom.xml`) i **Gradle** (`build.gradle`) — pobierają biblioteki z repozytorium Maven Central, kompilują, uruchamiają testy, budują JAR.

## Konwencje nazewnicze Javy

| Element | Konwencja | Przykład |
|---|---|---|
| klasa, interfejs | PascalCase | `KontoBankowe` |
| metoda, zmienna | camelCase | `obliczSrednia`, `liczbaUczniow` |
| stała | WIELKIE_LITERY | `MAX_ROZMIAR` |
| pakiet | małe litery | `pl.szkola.app` |

Różnica względem C#: w Javie **metody** piszemy camelCase (`toString()`, `getImie()`), w C# — PascalCase (`ToString()`).

## Java a C#

| | Java | C# |
|---|---|---|
| Kod pośredni | bytecode `.class` / `.jar` | IL w `.dll` / `.exe` |
| Maszyna wirtualna | JVM | CLR |
| Wypisanie | `System.out.println` | `Console.WriteLine` |
| Wczytanie | `Scanner` | `Console.ReadLine` |
| Napis | `String` (wielka litera) | `string` |
| Logiczny | `boolean` | `bool` |
| Dziedziczenie | `extends`, `implements` | `:` |
| Właściwości | brak — gettery/settery | `get; set;` |
| Porównanie napisów | **`equals()`** (`==` porównuje referencje!) | `==` porównuje treść |

## Na egzaminie

- JDK = narzędzia programisty (`javac`), JVM wykonuje bytecode.
- `javac Plik.java` → `Plik.class`; `java Plik` uruchamia.
- Nazwa pliku = nazwa klasy publicznej.
- `public static void main(String[] args)`.
- Wczytywanie: `Scanner sc = new Scanner(System.in);`.

## Sprawdź się

1. Czym różni się JDK od JVM?
2. Plik nazywa się `Kalkulator.java`, a w środku jest `public class Main`. Co się stanie przy kompilacji?
3. Do jakiej postaci kompiluje się program w Javie i dlaczego jest przenośny?
4. Dlaczego po `sc.nextInt()` kolejne `sc.nextLine()` zwraca pusty tekst?
5. Jakim poleceniem uruchomisz skompilowaną klasę `Gra`?

**Odpowiedzi:** 1. JDK to zestaw narzędzi programisty (kompilator, biblioteki, JRE), JVM to maszyna wirtualna wykonująca bytecode. 2. Błąd kompilacji — klasa publiczna musi być w pliku o tej samej nazwie (`Main.java`). 3. Do kodu bajtowego (bytecode), który wykonuje JVM dostępna na wielu systemach. 4. `nextInt()` nie wczytuje znaku nowej linii, który zostaje w buforze i jest odczytywany przez `nextLine()`. 5. `java Gra`.$t0$),
  ($t0$inf04-java-sterowanie$t0$, $t0$**W skrócie:** instrukcje sterujące w Javie mają składnię jak w C# i C++: `if` / `else if` / `else`, `switch` (także na napisach i w nowej postaci **wyrażenia `switch` ze strzałkami**), operator `?:`, pętle `for`, `while`, `do-while` i **`for-each`** (`for (int x : tablica)`). Warunek musi być typu **`boolean`** — `if (x = 5)` się nie skompiluje. **Tablice** są obiektami o stałym rozmiarze, mają pole `length`, a wyjście poza zakres zgłasza `ArrayIndexOutOfBoundsException`.

## if i operator warunkowy

```java
Scanner sc = new Scanner(System.in);
int punkty = sc.nextInt();

if (punkty >= 90) {
    System.out.println("celujacy");
} else if (punkty >= 75) {
    System.out.println("bardzo dobry");
} else if (punkty >= 50) {
    System.out.println("dostateczny");
} else {
    System.out.println("niedostateczny");
}

String status = punkty >= 50 ? "zdal" : "nie zdal";
```

W Javie warunek **musi** być typu `boolean`, więc pomyłka `if (x = 5)` daje błąd kompilacji (inaczej niż w C++).

## switch

Klasyczny — z `break` (bez niego wykonanie przechodzi do kolejnego `case`):

```java
switch (dzien) {
    case 1:
        System.out.println("Poniedzialek");
        break;
    case 6:
    case 7:
        System.out.println("Weekend");
        break;
    default:
        System.out.println("Dzien roboczy");
}
```

`switch` działa na: `int`, `char`, `byte`, `short`, ich klasach opakowujących, **`String`** (od Java 7) i `enum`. Nie działa na `long`, `double`, `boolean`.

Nowoczesny — **wyrażenie switch** (Java 14+), bez `break` i bez przechodzenia:

```java
String pora = switch (miesiac) {
    case 12, 1, 2 -> "zima";
    case 3, 4, 5 -> "wiosna";
    case 6, 7, 8 -> "lato";
    case 9, 10, 11 -> "jesien";
    default -> throw new IllegalArgumentException("Zly miesiac: " + miesiac);
};

double wynik = switch (op) {
    case "+" -> a + b;
    case "-" -> a - b;
    case "/" -> {
        if (b == 0) throw new ArithmeticException("Dzielenie przez zero");
        yield a / b;          // yield zwraca wartość z bloku
    }
    default -> 0;
};
```

## Pętle

```java
// for
for (int i = 1; i <= 10; i++) {
    System.out.print(i + " ");
}

// while — liczba cyfr
int n = 90210, cyfry = 0;
while (n > 0) {
    n /= 10;
    cyfry++;
}

// do-while — walidacja wejścia
int liczba;
do {
    System.out.print("Podaj liczbe 1-10: ");
    liczba = sc.nextInt();
} while (liczba < 1 || liczba > 10);

// for-each (pętla rozszerzona)
int[] oceny = {5, 4, 3, 6};
for (int o : oceny) {
    System.out.print(o + " ");
}
```

`break` i `continue` jak w innych językach. Java ma też **etykiety** do wyjścia z zagnieżdżonych pętli:

```java
zewnetrzna:
for (int i = 0; i < 5; i++) {
    for (int j = 0; j < 5; j++) {
        if (i * j == 6) break zewnetrzna;   // kończy obie pętle
    }
}
```

## Tablice

```java
int[] t = new int[5];               // 5 zer (tablice są zawsze inicjalizowane)
int[] p = {2, 3, 5, 7, 11};
String[] imiona = new String[3];    // 3 x null
double[] d = new double[]{1.5, 2.5};

p.length;                           // 5 — POLE, bez nawiasów
p[0];                               // 2
p[p.length - 1];                    // 11
p[5];                               // ArrayIndexOutOfBoundsException
```

Różnice w nazewnictwie długości:
- tablica — `t.length` (pole),
- `String` — `s.length()` (metoda),
- kolekcja — `lista.size()` (metoda).

### Tablica dwuwymiarowa

```java
int[][] m = new int[3][4];          // 3 wiersze, 4 kolumny
int[][] z = { {1, 2}, {3, 4}, {5, 6} };
for (int w = 0; w < z.length; w++) {
    for (int k = 0; k < z[w].length; k++) {
        System.out.print(z[w][k] + "\t");
    }
    System.out.println();
}
int[][] postrzepiona = new int[3][];   // wiersze różnej długości
postrzepiona[0] = new int[5];
```

### Klasa Arrays

```java
import java.util.Arrays;

int[] a = {5, 2, 9, 1};
Arrays.sort(a);                          // [1, 2, 5, 9]
System.out.println(Arrays.toString(a));  // wypisanie tablicy
int idx = Arrays.binarySearch(a, 5);     // 2 — tablica musi być posortowana
int[] kopia = Arrays.copyOf(a, a.length);
Arrays.fill(a, 0);
Arrays.equals(a, kopia);                 // porównanie zawartości
int suma = Arrays.stream(a).sum();       // strumienie (Java 8+)
```

`System.out.println(a)` wypisze coś w rodzaju `[I@1b6d3586` (typ i hash), a nie zawartość — do tego służy `Arrays.toString`.

Tablice to obiekty — przypisanie `b = a` kopiuje referencję; przekazana do metody tablica może zostać przez nią zmieniona.

## Losowanie

```java
import java.util.Random;
Random rnd = new Random();
int kostka = rnd.nextInt(6) + 1;          // 1..6 (nextInt(n) daje 0..n-1)
int zakres = rnd.nextInt(10, 21);         // Java 17+: 10..20
double u = Math.random();                 // [0, 1)
```

## Typowe programy egzaminacyjne

```java
// suma, średnia, maksimum
int[] dane = {4, 8, 15, 16, 23, 42};
int suma = 0, max = dane[0];
for (int x : dane) {
    suma += x;
    if (x > max) max = x;
}
double sr = (double) suma / dane.length;
System.out.printf("Suma: %d, srednia: %.2f, max: %d%n", suma, sr, max);

// sortowanie bąbelkowe
for (int i = 0; i < dane.length - 1; i++)
    for (int j = 0; j < dane.length - 1 - i; j++)
        if (dane[j] > dane[j + 1]) {
            int tmp = dane[j];
            dane[j] = dane[j + 1];
            dane[j + 1] = tmp;
        }
```

## Na egzaminie

- Warunek musi być `boolean`; napisy porównuj `equals`.
- `switch` działa na `String`; nowa postać `case X ->` bez `break`.
- `for (typ x : tablica)` — pętla po wszystkich elementach.
- Tablica: `length` bez nawiasów; indeksy 0…length−1; wyjście poza zakres → wyjątek.
- `Arrays.sort`, `Arrays.toString`.

## Sprawdź się

1. Czy w Javie skompiluje się `int x = 5; if (x) { }`?
2. Co wypisze `System.out.println(new int[]{1, 2})`? Jak poprawnie wypisać zawartość?
3. Jak wylosować liczbę całkowitą od 1 do 100 klasą `Random`?
4. Czym różni się `case 1 -> ...` od `case 1: ...` w instrukcji `switch`?
5. Jak sprawdzić liczbę elementów tablicy `t`, napisu `s` i listy `l`?

**Odpowiedzi:** 1. Nie — warunek musi być typu `boolean` (trzeba napisać np. `x != 0`). 2. Typ i skrót adresu (np. `[I@...`); poprawnie: `Arrays.toString(t)`. 3. `new Random().nextInt(100) + 1`. 4. Postać ze strzałką nie przechodzi do kolejnych przypadków (nie potrzebuje `break`) i może zwracać wartość. 5. `t.length`, `s.length()`, `l.size()`.$t0$),
  ($t0$inf04-java-typy$t0$, $t0$**W skrócie:** Java ma **8 typów prostych** (prymitywnych): `byte`, `short`, `int`, `long`, `float`, `double`, `char`, `boolean` — przechowują wartość bezpośrednio i mają **stały rozmiar na każdej platformie**. Wszystko inne to **typy obiektowe (referencyjne)**: `String`, tablice, klasy, a także **klasy opakowujące** (`Integer`, `Double`, `Boolean`…), dzięki którym liczby można wkładać do kolekcji. Java automatycznie zamienia `int` ↔ `Integer` (**autoboxing / unboxing**). Najważniejsza pułapka: obiekty (w tym `String`) porównuje się metodą **`equals()`**, a nie `==`.

## Typy proste

| Typ | Rozmiar | Zakres | Wartość domyślna (pole) | Klasa opakowująca |
|---|---|---|---|---|
| `byte` | 1 B | −128…127 | 0 | `Byte` |
| `short` | 2 B | −32 768…32 767 | 0 | `Short` |
| `int` | 4 B | ok. ±2,1·10⁹ | 0 | `Integer` |
| `long` | 8 B | ok. ±9,2·10¹⁸ | 0L | `Long` |
| `float` | 4 B | ~7 cyfr | 0.0f | `Float` |
| `double` | 8 B | ~15 cyfr | 0.0 | `Double` |
| `char` | 2 B | znak UTF-16 (0…65535) | `'\u0000'` | `Character` |
| `boolean` | — | `true` / `false` | `false` | `Boolean` |

- W Javie **nie ma typów bez znaku** (`unsigned`).
- Literały: `long` z `L` (`10000000000L`), `float` z `f` (`1.5f`), separator cyfr `1_000_000`, `0x1F`, `0b1010`.
- `boolean` **nie jest** liczbą — `if (1)` to błąd kompilacji.
- Do pieniędzy: klasa **`BigDecimal`** (dokładna arytmetyka dziesiętna); do bardzo dużych liczb całkowitych — `BigInteger`.

## Zmienne i stałe

```java
int wiek = 17;
double srednia = 4.5;
char klasa = 'B';
boolean zdal = true;
String imie = "Ola";
var liczba = 10;                  // Java 10+: typ wywnioskowany (int), tylko zmienne lokalne
final double VAT = 0.23;          // stała — nie można ponownie przypisać
static final int MAX_GRACZY = 4;  // stała klasy (pole)
```

Zmienne **lokalne** muszą być zainicjowane przed użyciem (kompilator pilnuje). **Pola** klasy dostają wartości domyślne (0, `false`, `null`).

## Typy obiektowe i null

```java
String s = null;          // referencja bez obiektu
s.length();               // NullPointerException!

int[] t = new int[3];     // tablica to obiekt
Integer x = null;         // klasa opakowująca może być null
int y = x;                // unboxing null → NullPointerException
```

Zmienna typu obiektowego przechowuje **referencję** — przypisanie `b = a` kopiuje referencję, nie obiekt.

## Autoboxing i klasy opakowujące

```java
List<Integer> lista = new ArrayList<>();
lista.add(5);                  // autoboxing: int → Integer
int pierwszy = lista.get(0);   // unboxing: Integer → int

Integer.parseInt("123");       // String → int
Double.parseDouble("3.14");
Integer.valueOf(42);           // int → Integer
String.valueOf(42);            // liczba → String
Integer.MAX_VALUE;             // 2147483647
Character.isDigit('7');        // true
Character.toUpperCase('a');    // 'A'
```

Pułapka: `Integer a = 1000, b = 1000; a == b` → **false** (dwa różne obiekty), ale dla wartości −128…127 bywa `true` (pamięć podręczna). Obiekty porównuj `a.equals(b)`.

## String

`String` jest **niezmienny** (immutable) — każda „modyfikacja” tworzy nowy obiekt.

```java
String s = "Programowanie";
s.length();                 // 13
s.charAt(0);                // 'P'
s.substring(0, 7);          // "Program" — indeks końca WYŁĄCZNIE
s.indexOf("gram");          // 3; -1 gdy brak
s.contains("ram");
s.toUpperCase(); s.toLowerCase(); s.trim();
s.replace("a", "o");
s.split(" ");               // tablica String[]
s.startsWith("Pro");
s.isEmpty(); s.isBlank();   // isBlank — Java 11
String.join(", ", "a", "b");
"abc".compareTo("abd");     // < 0 — porównanie leksykograficzne
new StringBuilder(s).reverse().toString();   // odwrócenie
```

### Porównywanie napisów

```java
String a = "kot";
String b = new String("kot");
a == b;                     // false — różne obiekty!
a.equals(b);                // true — ta sama treść
a.equalsIgnoreCase("KOT");  // true
```

To najczęstszy błąd osób przechodzących z C#: w Javie `==` dla obiektów porównuje **referencje**.

### StringBuilder

Do sklejania w pętli: `StringBuilder sb = new StringBuilder(); sb.append(x); sb.toString();`.

## Konwersje między typami prostymi

```java
int i = 100;
long l = i;              // niejawna (poszerzająca) — bezpieczna
double d = i;            // 100.0

double x = 9.99;
int y = (int) x;         // jawne rzutowanie — 9 (obcięcie)
long duza = 3_000_000_000L;
int z = (int) duza;      // przepełnienie — wynik bez sensu

char c = 'A';
int kod = c;             // 65
char n = (char) (c + 1); // 'B'

int wynik = 7 / 2;       // 3
double w2 = 7 / 2.0;     // 3.5
double w3 = (double) 7 / 2;   // 3.5
```

Kolejność poszerzania: `byte → short → int → long → float → double` (oraz `char → int`). W wyrażeniu `byte + byte` wynik ma typ `int`.

Formatowanie liczb:

```java
String.format("%.2f", 3.14159);       // "3,14" lub "3.14" — zależnie od Locale
System.out.printf("%5d|%-8s|%.1f%n", 42, "Ala", 4.567);
```

## Operatory — na co uważać

- `%` działa też na `double`.
- `==` na typach prostych porównuje wartości, na obiektach — referencje.
- `&&`, `||` skrócone; `&`, `|` na `boolean` — bez skracania.
- Operator potrójny: `String s = x > 0 ? "dodatnia" : "niedodatnia";`.
- `Math`: `Math.sqrt`, `Math.pow`, `Math.abs`, `Math.round` (zwraca `long`), `Math.max`, `Math.random()` (0 ≤ x < 1).

## Na egzaminie

- 8 typów prostych; `String` to klasa (wielka litera).
- `int` ↔ `Integer` — autoboxing; kolekcje przechowują tylko obiekty.
- Napisy porównujemy **`equals()`**, nie `==`.
- `Integer.parseInt` — tekst na liczbę; `(int) x` — rzutowanie z obcięciem.
- Zmienna lokalna musi być zainicjowana przed użyciem.

## Sprawdź się

1. Ile typów prostych ma Java? Wymień typy całkowite.
2. Co zwróci `"java".substring(1, 3)`?
3. Dlaczego `if (imie == "Ola")` może dać `false`, choć użytkownik wpisał „Ola”?
4. Jak zamienić napis `"2026"` na liczbę `int`?
5. Ile wynosi `(int) 7.9 + 7 / 2`?

**Odpowiedzi:** 1. Osiem; całkowite: `byte`, `short`, `int`, `long` (oraz `char` jako typ znakowy). 2. `"av"` (indeksy 1 i 2, koniec wyłącznie). 3. `==` porównuje referencje obiektów — napis wczytany z klawiatury to inny obiekt niż literał; trzeba użyć `imie.equals("Ola")`. 4. `Integer.parseInt("2026")`. 5. 10 (7 + 3).$t0$),
  ($t0$inf04-java-wyjatki$t0$, $t0$**W skrócie:** wyjątki w Javie obsługuje się konstrukcją **`try` / `catch` / `finally`**, a zgłasza słowem **`throw`**. Wyróżnikiem Javy są wyjątki **kontrolowane (checked)** — np. `IOException` — które kompilator **zmusza** obsłużyć w `catch` albo zadeklarować w nagłówku metody słowem **`throws`**. Wyjątki **niekontrolowane (unchecked)** dziedziczą po `RuntimeException` (np. `NullPointerException`, `ArithmeticException`) i obsługa nie jest wymagana. Zasoby (pliki, połączenia) zamyka się automatycznie w **`try-with-resources`**.

## Składnia

```java
Scanner sc = new Scanner(System.in);
try {
    System.out.print("Podaj dzielna: ");
    int a = Integer.parseInt(sc.nextLine());
    System.out.print("Podaj dzielnik: ");
    int b = Integer.parseInt(sc.nextLine());
    System.out.println("Wynik: " + a / b);
} catch (NumberFormatException e) {
    System.out.println("To nie jest liczba calkowita.");
} catch (ArithmeticException e) {
    System.out.println("Nie mozna dzielic przez zero.");
} catch (Exception e) {
    System.out.println("Nieoczekiwany blad: " + e.getMessage());
} finally {
    System.out.println("Koniec.");      // wykona się zawsze
}
```

- `catch` sprawdzane są **od góry** — bardziej szczegółowe najpierw (odwrotna kolejność to błąd kompilacji „exception has already been caught”).
- **Multi-catch** (Java 7+): `catch (NumberFormatException | ArithmeticException e)`.
- `finally` wykonuje się po `try`/`catch` zawsze, także po `return`.

## Hierarchia

```text
Throwable
├── Error                      — poważne błędy JVM, nie obsługujemy (OutOfMemoryError, StackOverflowError)
└── Exception                  — CHECKED (poza RuntimeException)
    ├── IOException
    │   ├── FileNotFoundException
    │   └── ...
    ├── SQLException
    ├── InterruptedException
    └── RuntimeException       — UNCHECKED
        ├── NullPointerException
        ├── ArithmeticException
        ├── ArrayIndexOutOfBoundsException
        ├── IndexOutOfBoundsException
        ├── ClassCastException
        ├── IllegalArgumentException
        │   └── NumberFormatException
        ├── IllegalStateException
        ├── UnsupportedOperationException
        └── ConcurrentModificationException
```

## Wyjątki kontrolowane a niekontrolowane

| | Checked | Unchecked |
|---|---|---|
| Dziedziczy po | `Exception` (nie `RuntimeException`) | `RuntimeException` (lub `Error`) |
| Kompilator wymaga obsługi | **tak** — `catch` lub `throws` | nie |
| Typowa przyczyna | zewnętrzne okoliczności: brak pliku, błąd sieci, bazy | błąd programisty: `null`, zły indeks, zły argument |
| Przykłady | `IOException`, `SQLException`, `FileNotFoundException` | `NullPointerException`, `ArithmeticException`, `NumberFormatException` |

```java
// metoda deklaruje, że może zgłosić wyjątek kontrolowany
public static String wczytaj(String sciezka) throws IOException {
    return java.nio.file.Files.readString(java.nio.file.Path.of(sciezka));
}

public static void main(String[] args) {
    try {
        System.out.println(wczytaj("dane.txt"));
    } catch (IOException e) {          // bez tego — błąd kompilacji
        System.out.println("Nie udalo sie odczytac pliku: " + e.getMessage());
    }
}
```

`throws` — w **nagłówku** metody, deklaracja; `throw` — w **ciele**, zgłoszenie konkretnego wyjątku.

## Zgłaszanie wyjątków

```java
public void wyplac(double kwota) {
    if (kwota <= 0)
        throw new IllegalArgumentException("Kwota musi byc dodatnia");
    if (kwota > saldo)
        throw new IllegalStateException("Brak srodkow");
    saldo -= kwota;
}
```

## Własne wyjątki

```java
// kontrolowany
public class BrakSrodkowException extends Exception {
    private final double brakuje;
    public BrakSrodkowException(double brakuje) {
        super("Brakuje " + brakuje + " zl");
        this.brakuje = brakuje;
    }
    public double getBrakuje() { return brakuje; }
}

// niekontrolowany
public class NieprawidlowyPeselException extends RuntimeException {
    public NieprawidlowyPeselException(String pesel) {
        super("Nieprawidlowy PESEL: " + pesel);
    }
}

public void wyplac(double kwota) throws BrakSrodkowException {
    if (kwota > saldo) throw new BrakSrodkowException(kwota - saldo);
    saldo -= kwota;
}
```

## try-with-resources (Java 7+)

Zasób implementujący `AutoCloseable` zostanie **automatycznie zamknięty** po bloku — także przy wyjątku.

```java
try (BufferedReader br = new BufferedReader(new FileReader("dane.txt"));
     PrintWriter pw = new PrintWriter("wynik.txt")) {
    String linia;
    while ((linia = br.readLine()) != null) {
        pw.println(linia.toUpperCase());
    }
} catch (FileNotFoundException e) {
    System.out.println("Brak pliku");
} catch (IOException e) {
    System.out.println("Blad odczytu");
}
```

Odpowiednik `using` w C#.

## Informacje o wyjątku

```java
catch (Exception e) {
    e.getMessage();          // komunikat
    e.getClass().getName();  // typ
    e.printStackTrace();     // pełny ślad stosu na standardowe wyjście błędów
    e.getCause();            // przyczyna (wyjątek opakowany)
}
```

**Opakowywanie** — zamiana wyjątku niskiego poziomu na wyjątek aplikacji z zachowaniem przyczyny:

```java
catch (SQLException e) {
    throw new RuntimeException("Nie udalo sie zapisac ucznia", e);
}
```

## Dobre praktyki

- Nie łap ogólnego `Exception`, gdy umiesz obsłużyć konkretny typ.
- **Nigdy pusty `catch {}`** — przynajmniej zaloguj błąd.
- Nie łap `Error` (np. `OutOfMemoryError`) — program i tak jest w złym stanie.
- Waliduj dane warunkiem, zanim pozwolisz na wyjątek (np. sprawdź `b != 0`, użyj `hasNextInt()` w `Scanner`).
- Komunikat dla użytkownika — prosty; `printStackTrace` — tylko w logach/podczas debugowania.
- `Objects.requireNonNull(x, "x nie moze byc null")` — szybka walidacja argumentów.

## Porównanie z C#

| | Java | C# |
|---|---|---|
| Wyjątki kontrolowane | **tak** (`throws` w nagłówku) | nie |
| Zwalnianie zasobów | try-with-resources | `using` |
| Kilka typów w jednym catch | `catch (A \| B e)` | `catch (Exception e) when (...)` lub osobne bloki |
| Błąd parsowania liczby | `NumberFormatException` | `FormatException` |
| Dereferencja null | `NullPointerException` | `NullReferenceException` |

## Na egzaminie

- `try` / `catch` / `finally`; `throw` zgłasza, `throws` deklaruje.
- Checked (`IOException`) — trzeba obsłużyć lub zadeklarować; unchecked (`RuntimeException`) — nie trzeba.
- `Integer.parseInt("abc")` → `NumberFormatException`; `5 / 0` → `ArithmeticException`.
- try-with-resources zamyka zasoby automatycznie.
- Kolejność `catch`: od szczegółowego do ogólnego.

## Sprawdź się

1. Czym różni się `throw` od `throws`?
2. Czy `NullPointerException` trzeba deklarować w nagłówku metody?
3. Metoda czyta plik i może zgłosić `IOException`. Jakie są dwie możliwości, by kod się skompilował?
4. Jaki wyjątek zgłosi `int[] t = new int[2]; t[2] = 5;`?
5. Jaką zaletę ma try-with-resources nad zamykaniem pliku w `finally`?

**Odpowiedzi:** 1. `throw` zgłasza wyjątek w ciele metody, `throws` w nagłówku deklaruje, jakie wyjątki kontrolowane metoda może zgłosić. 2. Nie — to wyjątek niekontrolowany (dziedziczy po `RuntimeException`). 3. Obsłużyć go w `try-catch` albo dodać `throws IOException` do nagłówka metody. 4. `ArrayIndexOutOfBoundsException`. 5. Zasób zamyka się automatycznie (nawet przy wyjątku), kod jest krótszy i nie ma ryzyka zapomnienia `close()` lub błędu w samym zamykaniu.$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;

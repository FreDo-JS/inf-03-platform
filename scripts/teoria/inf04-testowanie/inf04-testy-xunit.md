**W skrócie:** w .NET testy jednostkowe pisze się najczęściej we frameworku **xUnit** (alternatywy: NUnit, MSTest). Testy umieszcza się w **osobnym projekcie testowym**, który ma referencję do testowanego projektu. Metoda testowa bez parametrów ma atrybut **`[Fact]`**, a test parametryzowany — **`[Theory]`** z danymi w **`[InlineData(...)]`**. Sprawdzenia wykonuje klasa **`Assert`** (`Assert.Equal(oczekiwane, faktyczne)`, `Assert.True`, `Assert.Throws`). Uruchomienie: **`dotnet test`** albo okno **Eksplorator testów** w Visual Studio.

## Projekt testowy

```bash
dotnet new sln -n Kalkulator
dotnet new classlib -n Kalkulator.Core          # testowany kod (biblioteka)
dotnet new xunit -n Kalkulator.Tests            # projekt testów xUnit
dotnet sln add Kalkulator.Core Kalkulator.Tests
dotnet add Kalkulator.Tests reference Kalkulator.Core   # referencja do testowanego projektu
dotnet test                                     # uruchomienie wszystkich testów
```

Visual Studio: prawy klik na rozwiązanie → Dodaj → Nowy projekt → **Projekt testowy xUnit** → w projekcie testów: Dodaj → Odwołanie do projektu. Testy widać w **Test → Eksplorator testów** (`Ctrl+E, T`), uruchamia się je przyciskiem „Uruchom wszystkie” (`Ctrl+R, A`).

Klasy testowane muszą być **publiczne** (albo `internal` z atrybutem `InternalsVisibleTo`). Aplikację konsolową też da się testować, ale wygodniej wydzielić logikę do biblioteki klas.

## Testowany kod

```csharp
namespace Kalkulator.Core;

public static class Matematyka
{
    public static int Dodaj(int a, int b) => a + b;

    public static long Silnia(int n)
    {
        if (n < 0) throw new ArgumentOutOfRangeException(nameof(n), "Silnia liczby ujemnej");
        long w = 1;
        for (int i = 2; i <= n; i++) w *= i;
        return w;
    }

    public static bool CzyPierwsza(int n)
    {
        if (n < 2) return false;
        for (int d = 2; d * d <= n; d++)
            if (n % d == 0) return false;
        return true;
    }
}
```

## Testy

```csharp
using Kalkulator.Core;
using Xunit;

public class MatematykaTests
{
    [Fact]
    public void Dodaj_DwieLiczbyDodatnie_ZwracaSume()
    {
        // Arrange
        int a = 2, b = 3;
        // Act
        int wynik = Matematyka.Dodaj(a, b);
        // Assert
        Assert.Equal(5, wynik);               // najpierw OCZEKIWANE, potem FAKTYCZNE
    }

    [Theory]
    [InlineData(0, 1)]
    [InlineData(1, 1)]
    [InlineData(5, 120)]
    [InlineData(10, 3628800)]
    public void Silnia_PoprawneDane_ZwracaWynik(int n, long oczekiwane)
    {
        Assert.Equal(oczekiwane, Matematyka.Silnia(n));
    }

    [Fact]
    public void Silnia_LiczbaUjemna_RzucaWyjatek()
    {
        var ex = Assert.Throws<ArgumentOutOfRangeException>(() => Matematyka.Silnia(-1));
        Assert.Contains("ujemnej", ex.Message);
    }

    [Theory]
    [InlineData(2, true)]
    [InlineData(17, true)]
    [InlineData(1, false)]
    [InlineData(0, false)]
    [InlineData(21, false)]
    public void CzyPierwsza_Dziala(int n, bool oczekiwane)
    {
        Assert.Equal(oczekiwane, Matematyka.CzyPierwsza(n));
    }
}
```

Wynik `dotnet test`:

```text
Zakończono powodzeniem!  — niepowodzenie: 0, powodzenie: 11, pominięto: 0, łącznie: 11
```

**Konwencja nazw**: `Metoda_Scenariusz_OczekiwanyWynik` — z nazwy wiadomo, co nie działa, gdy test się wywali.

## Najważniejsze asercje (Assert)

| Asercja | Sprawdza |
|---|---|
| `Assert.Equal(oczekiwane, faktyczne)` | równość (także kolekcji, element po elemencie) |
| `Assert.Equal(3.333, wynik, 3)` | liczby zmiennoprzecinkowe z dokładnością do 3 miejsc |
| `Assert.NotEqual(a, b)` | różność |
| `Assert.True(warunek)` / `Assert.False(warunek)` | warunek logiczny |
| `Assert.Null(x)` / `Assert.NotNull(x)` | null |
| `Assert.Same(a, b)` | ten sam obiekt (referencja) |
| `Assert.Empty(kolekcja)` / `Assert.NotEmpty(...)` | pustość |
| `Assert.Single(kolekcja)` | dokładnie jeden element |
| `Assert.Contains(element, kolekcja)` / `Assert.Contains("fragment", napis)` | zawieranie |
| `Assert.InRange(x, min, max)` | zakres |
| `Assert.IsType<T>(obj)` | typ |
| `Assert.Throws<T>(() => ...)` | rzucenie wyjątku typu `T` |
| `await Assert.ThrowsAsync<T>(() => ...)` | wyjątek w kodzie asynchronicznym |

Kolejność argumentów w `Assert.Equal` ma znaczenie dla czytelności komunikatu błędu: „Expected: 5, Actual: 6”.

## Przygotowanie i sprzątanie

xUnit tworzy **nową instancję klasy testowej dla każdego testu**:
- przygotowanie → **konstruktor** klasy testowej,
- sprzątanie → **`IDisposable.Dispose()`**,
- wspólny, kosztowny zasób dla wielu testów → `IClassFixture<T>`.

```csharp
public class KoszykTests : IDisposable
{
    private readonly Koszyk koszyk;
    public KoszykTests() => koszyk = new Koszyk();       // przed każdym testem
    public void Dispose() { /* sprzątanie po każdym teście */ }

    [Fact]
    public void Dodaj_NowyProdukt_ZwiekszaSume()
    {
        koszyk.Dodaj(new Produkt("Mysz", 50m), 2);
        Assert.Equal(100m, koszyk.Suma);
    }
}
```

## Inne możliwości

```csharp
[Fact(Skip = "Czeka na poprawkę błędu #12")]          // pominięcie
public void TestTymczasowoWylaczony() { }

[Theory]
[MemberData(nameof(DaneTestowe))]                     // dane z metody/właściwości
public void Sortowanie_Dziala(int[] wejscie, int[] oczekiwane)
    => Assert.Equal(oczekiwane, Sortuj(wejscie));

public static IEnumerable<object[]> DaneTestowe => new[]
{
    new object[] { new[] { 3, 1, 2 }, new[] { 1, 2, 3 } },
    new object[] { Array.Empty<int>(), Array.Empty<int>() },
};

[Fact]
public async Task PobierzAsync_ZwracaDane()             // test asynchroniczny
{
    var wynik = await serwis.PobierzAsync(1);
    Assert.NotNull(wynik);
}

[Trait("Kategoria", "Wolne")]                          // kategoria do filtrowania testów
```

Filtrowanie przy uruchamianiu: `dotnet test --filter "FullyQualifiedName~Silnia"`.

## Atrapy (mock)

Zależności zewnętrzne (baza, sieć, czas, plik) zastępuje się atrapami — np. biblioteką **Moq** lub **NSubstitute**. Kod musi zależeć od **interfejsów**, a nie konkretnych klas:

```csharp
var repo = new Mock<IRepozytoriumUczniow>();
repo.Setup(r => r.Pobierz(1)).Returns(new Uczen("Ola"));
var serwis = new SerwisOcen(repo.Object);
Assert.Equal("Ola", serwis.ImieUcznia(1));
repo.Verify(r => r.Pobierz(1), Times.Once);
```

## Porównanie frameworków .NET

| | xUnit | NUnit | MSTest |
|---|---|---|---|
| Test | `[Fact]` | `[Test]` | `[TestMethod]` |
| Test z danymi | `[Theory]` + `[InlineData]` | `[TestCase]` | `[DataTestMethod]` + `[DataRow]` |
| Klasa testowa | bez atrybutu | `[TestFixture]` (opcjonalnie) | `[TestClass]` |
| Przygotowanie | konstruktor | `[SetUp]` | `[TestInitialize]` |
| Sprzątanie | `Dispose` | `[TearDown]` | `[TestCleanup]` |

Odpowiedniki w Javie: **JUnit** (`@Test`, `assertEquals`), w C++: Google Test (`TEST`, `EXPECT_EQ`), w JS: Jest (`it`, `expect`).

## Co testować

- przypadki **typowe** (poprawne dane),
- **wartości brzegowe**: 0, 1, wartości maksymalne, pusta lista, pusty napis,
- **dane niepoprawne**: ujemne, `null`, zły format — oczekiwany wyjątek lub komunikat,
- każdą **gałąź** `if` / `switch`.

## Na egzaminie

- Osobny projekt **xUnit** z referencją do testowanego projektu; `dotnet test`.
- `[Fact]` — test bez parametrów, `[Theory]` + `[InlineData]` — test z danymi.
- `Assert.Equal(oczekiwane, faktyczne)`, `Assert.True`, `Assert.Throws<T>(() => ...)`.
- Wzorzec **Arrange–Act–Assert**, nazwy `Metoda_Scenariusz_Wynik`.
- Testuj przypadki typowe, brzegowe i błędne.

## Sprawdź się

1. Czym różni się `[Fact]` od `[Theory]`?
2. Zapisz test sprawdzający, że `Matematyka.Dodaj(-2, 2)` zwraca 0.
3. Jak sprawdzić w xUnit, że metoda rzuca `DivideByZeroException`?
4. Gdzie w xUnit umieszcza się kod przygotowujący dane przed każdym testem?
5. Jakim poleceniem uruchomisz testy z linii poleceń?

**Odpowiedzi:** 1. `[Fact]` to test bez parametrów, zawsze z tymi samymi danymi; `[Theory]` to test parametryzowany uruchamiany dla każdego zestawu danych (np. `[InlineData]`). 2. `[Fact] public void Dodaj_LiczbyPrzeciwne_ZwracaZero() { Assert.Equal(0, Matematyka.Dodaj(-2, 2)); }`. 3. `Assert.Throws<DivideByZeroException>(() => Metoda(...));`. 4. W konstruktorze klasy testowej (xUnit tworzy nową instancję dla każdego testu). 5. `dotnet test`.

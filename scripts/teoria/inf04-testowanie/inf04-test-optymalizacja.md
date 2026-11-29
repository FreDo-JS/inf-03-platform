**W skrócie:** **optymalizacja** to poprawa kodu pod względem **szybkości**, **zużycia pamięci**, **rozmiaru** lub **czytelności** bez zmiany jego działania. Kolejność jest zawsze ta sama: **najpierw poprawność, potem pomiar, potem optymalizacja** — „przedwczesna optymalizacja jest źródłem wszelkiego zła” (D. Knuth). Największe zyski daje zwykle **lepszy algorytm i struktura danych** (np. `HashSet` zamiast przeszukiwania listy, O(n log n) zamiast O(n²)), potem ograniczenie pracy w pętlach, operacji wejścia/wyjścia i zapytań do bazy. **Refaktoryzacja** poprawia strukturę kodu, a **testy** pilnują, by nic się przy tym nie zepsuło.

## Proces

1. **Kod działa poprawnie** i ma testy.
2. **Zmierz** — gdzie naprawdę jest problem (profiler, `Stopwatch`, DevTools, logi czasu zapytań).
3. Zoptymalizuj **wąskie gardło** (zwykle kilka procent kodu odpowiada za większość czasu — zasada 80/20).
4. **Zmierz ponownie** i porównaj.
5. Uruchom **testy** — zachowanie się nie zmieniło.

```csharp
var sw = System.Diagnostics.Stopwatch.StartNew();
WykonajObliczenia();
sw.Stop();
Console.WriteLine($"Czas: {sw.ElapsedMilliseconds} ms");
```

Narzędzia: **Diagnostic Tools / Profiler** w Visual Studio (CPU, pamięć), **BenchmarkDotNet** (dokładne pomiary w .NET), zakładki **Wydajność** i **Pamięć** w DevTools przeglądarki, **Lighthouse**, React Profiler, `EXPLAIN` w SQL.

## 1. Algorytmy i struktury danych — największe zyski

| Zamiast | Użyj | Zysk |
|---|---|---|
| `lista.Contains(x)` w pętli | `HashSet` | O(n²) → O(n) |
| wyszukiwanie liniowe w danych posortowanych wielokrotnie | wyszukiwanie binarne | O(n) → O(log n) |
| sortowanie bąbelkowe | `Array.Sort` (O(n log n)) | |
| rekurencyjny Fibonacci | iteracja / memoizacja | O(2ⁿ) → O(n) |
| liczenie tego samego wiele razy | zapamiętanie wyniku (cache) | |
| sprawdzanie dzielników do n | do √n | O(n) → O(√n) |

```csharp
// O(n·m) — dla 10 000 × 10 000 elementów: 100 mln porównań
var wspolne = listaA.Where(a => listaB.Contains(a)).ToList();

// O(n + m) — kilkadziesiąt tysięcy operacji
var zbiorB = new HashSet<int>(listaB);
var wspolne2 = listaA.Where(zbiorB.Contains).ToList();
```

## 2. Pętle

- **Wynoś niezmienne obliczenia przed pętlę** (`lista.Count`, `Math.Sqrt(n)`, pobranie konfiguracji).
- **Przerywaj wcześniej** (`break`, `return`), gdy wynik jest już znany.
- **Nie twórz obiektów** w pętli bez potrzeby.
- Unikaj **zagnieżdżonych pętli** po dużych zbiorach — słownik zamiast pętli wewnętrznej.

```csharp
// źle: √n liczony w każdym obrocie, brak wczesnego wyjścia
bool pierwsza = true;
for (int d = 2; d <= Math.Sqrt(n); d++)
    if (n % d == 0) pierwsza = false;

// lepiej
bool CzyPierwsza(int n)
{
    if (n < 2) return false;
    if (n % 2 == 0) return n == 2;
    for (int d = 3; d * d <= n; d += 2)      // tylko nieparzyste, bez pierwiastka
        if (n % d == 0) return false;        // wczesne wyjście
    return true;
}
```

## 3. Napisy i pamięć

```csharp
// źle: string jest niezmienny — każde += tworzy nowy napis: O(n²)
string wynik = "";
for (int i = 0; i < 10000; i++) wynik += i + ";";

// dobrze: StringBuilder — O(n)
var sb = new StringBuilder();
for (int i = 0; i < 10000; i++) sb.Append(i).Append(';');
string wynik2 = sb.ToString();
```

- Rezerwuj pojemność, gdy znasz rozmiar: `new List<int>(10000)`, `vector.reserve(n)`.
- Zwalniaj zasoby (`using`), nie trzymaj niepotrzebnych odwołań (wycieki w językach z GC).
- W C++ przekazuj duże obiekty przez `const&`, a nie przez wartość.
- Leniwe wczytywanie i przetwarzanie strumieniowe zamiast ładowania całego dużego pliku do pamięci.

## 4. Baza danych i sieć

Wolne operacje wejścia/wyjścia zwykle dominują nad obliczeniami.

| Problem | Rozwiązanie |
|---|---|
| **zapytanie w pętli (N+1)** — 1 zapytanie o listę + N o szczegóły | jedno zapytanie z `JOIN` / `Include` |
| `SELECT *` | pobieraj tylko potrzebne kolumny |
| wyszukiwanie po kolumnie bez indeksu | **indeks** na kolumnach w `WHERE`, `JOIN`, `ORDER BY` |
| pobranie tysięcy rekordów | **stronicowanie** (`LIMIT`/`OFFSET`, `Skip`/`Take`) |
| filtrowanie w C# po pobraniu wszystkiego | filtrowanie w bazie (`Where` przed `ToList`) |
| wiele osobnych `INSERT` | jedna transakcja / wsadowe wstawianie |
| powtarzane te same zapytania | pamięć podręczna (cache) |
| sekwencyjne żądania HTTP | równoległe (`Task.WhenAll`, `Promise.all`) |

```csharp
// źle: pobiera całą tabelę i filtruje w pamięci
var drogie = db.Produkty.ToList().Where(p => p.Cena > 100);

// dobrze: filtr i limit trafiają do SQL
var drogie2 = await db.Produkty.Where(p => p.Cena > 100).OrderBy(p => p.Cena).Take(20).ToListAsync();
```

## 5. Frontend (React, web)

- **minifikacja i kompresja** plików (`npm run build`, gzip/brotli),
- **optymalizacja obrazów**: właściwy rozmiar, formaty WebP/AVIF, `loading="lazy"`,
- **dzielenie kodu** (`React.lazy`, dynamiczny `import()`) — ładowanie tylko potrzebnych części,
- unikanie **zbędnych ponownych renderowań**: `React.memo`, `useMemo`, `useCallback`, stabilne `key` w listach,
- **wirtualizacja** długich list (renderowanie tylko widocznych elementów),
- **debounce** przy wyszukiwaniu „na bieżąco” (zapytanie dopiero po przerwie w pisaniu),
- pamięć podręczna przeglądarki (`Cache-Control`), CDN.

## 6. Aplikacje mobilne i desktopowe

- długie operacje **asynchronicznie** (`async`/`await`) — interfejs nie zamarza,
- `CollectionView` z wirtualizacją zamiast stosu setek kontrolek,
- płaskie układy (jedna `Grid` zamiast zagnieżdżonych `StackLayout`),
- obrazy w odpowiedniej rozdzielczości, cache,
- oszczędzanie baterii i transferu (mniej zapytań, kompresja).

## Optymalizacja czytelności — refaktoryzacja

**Refaktoryzacja** — zmiana struktury kodu bez zmiany działania, dla czytelności i łatwiejszego utrzymania:

| Technika | Przykład |
|---|---|
| **wyodrębnienie metody** | długą metodę dzielimy na kilka nazwanych kroków |
| **zmiana nazwy** | `x` → `liczbaUczniow`, `Oblicz()` → `ObliczSredniaOcen()` |
| **usunięcie duplikacji (DRY)** | powtórzony kod → wspólna funkcja |
| **zastąpienie „magicznych liczb” stałymi** | `0.23` → `const decimal Vat = 0.23m;` |
| **uproszczenie warunków** | wczesny `return` zamiast głębokiego zagnieżdżenia `if` |
| **usunięcie martwego kodu** | nieużywane zmienne, metody, zakomentowane fragmenty |
| **zastąpienie `switch` polimorfizmem** | gdy rośnie liczba przypadków |

„Zapachy kodu” (code smells) sygnalizujące potrzebę refaktoryzacji: bardzo długie metody i klasy, długie listy parametrów, powtórzony kod, głębokie zagnieżdżenia, niejasne nazwy, komentarze tłumaczące zawiły kod.

Analiza statyczna (lintery, SonarQube, ostrzeżenia kompilatora) automatycznie wskazuje wiele takich miejsc.

## Kompromisy

- szybkość ↔ pamięć (cache zużywa pamięć),
- szybkość ↔ czytelność (sprytny, ale nieczytelny kod jest droższy w utrzymaniu),
- czas programisty ↔ czas działania (optymalizacja kodu wykonywanego raz dziennie przez 10 ms nie ma sensu),
- kompilator i środowisko (JIT, tryb **Release**) już wiele optymalizują — mierz zawsze w trybie Release.

## Na egzaminie

- Najpierw poprawność i **pomiar**, potem optymalizacja wąskiego gardła.
- Największy zysk: lepszy **algorytm i struktura danych** (złożoność).
- `StringBuilder` do sklejania napisów w pętli; obliczenia stałe przed pętlą; wczesne wyjście.
- Baza: indeksy, filtrowanie i stronicowanie w SQL, unikanie zapytań w pętli (N+1).
- Refaktoryzacja: czytelność bez zmiany działania, z testami jako zabezpieczeniem.

## Sprawdź się

1. Dlaczego przed optymalizacją należy wykonać pomiar?
2. Jak przyspieszyć sprawdzanie, czy elementy listy A występują w liście B (po 50 000 elementów)?
3. Co jest nie tak z budowaniem długiego napisu przez `+=` w pętli w C#?
4. Na czym polega problem zapytań N+1 i jak go rozwiązać?
5. Czym jest refaktoryzacja i co ją zabezpiecza przed wprowadzeniem błędów?

**Odpowiedzi:** 1. Bo intuicja często myli się co do miejsca problemu; pomiar pokazuje rzeczywiste wąskie gardło i pozwala potwierdzić efekt zmiany. 2. Zamienić listę B na `HashSet` — sprawdzanie zawierania spadnie z O(n) do O(1), całość z O(n·m) do O(n + m). 3. `string` jest niezmienny — każde `+=` tworzy nowy napis i kopiuje dotychczasowy (O(n²)); należy użyć `StringBuilder`. 4. Najpierw pobiera się listę, a potem dla każdego elementu wysyła osobne zapytanie (N dodatkowych zapytań); rozwiązaniem jest jedno zapytanie z `JOIN`/`Include`. 5. Zmiana struktury kodu bez zmiany jego zachowania, dla czytelności i łatwiejszego utrzymania; zabezpieczają ją testy automatyczne uruchamiane przed i po zmianie.

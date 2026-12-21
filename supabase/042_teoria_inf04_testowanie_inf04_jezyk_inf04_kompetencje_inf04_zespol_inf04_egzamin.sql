-- generuj: inf04-testowanie,inf04-jezyk,inf04-kompetencje,inf04-zespol,inf04-egzamin 042
-- =============================================================================
-- 042_teoria_inf04_testowanie_inf04_jezyk_inf04_kompetencje_inf04_zespol_inf04_egzamin.sql — teoria do podtematów: inf04-testowanie, inf04-jezyk, inf04-kompetencje, inf04-zespol, inf04-egzamin
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   inf04-testowanie: inf04-debugowanie, inf04-dokumentacja-kodu, inf04-dokumentacja-wdrozenia, inf04-test-automat, inf04-test-instrukcja, inf04-test-interfejs, inf04-test-niefunkcjonalne, inf04-test-optymalizacja, inf04-test-raporty, inf04-test-scenariusze, inf04-test-srodowisko, inf04-testy-jest, inf04-testy-xunit
--   inf04-jezyk: inf04-angielski-algorytmy, inf04-angielski-dokumentacja
--   inf04-kompetencje: inf04-komunikacja-klient, inf04-pytania-wymagania
--   inf04-zespol: inf04-git, inf04-podzial-zadan, inf04-scrum
--   inf04-egzamin: inf04-egzamin-aplikacja, inf04-egzamin-arkusze, inf04-egzamin-dokumentacja, inf04-egzamin-konsola, inf04-egzamin-pisemny
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 042.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$inf04-debugowanie$t0$, $t0$**W skrócie:** **debugowanie** to wyszukiwanie i usuwanie przyczyn błędów. Najskuteczniejszym narzędziem jest **debugger**: program zatrzymuje się w **punkcie przerwania (breakpoint)**, a programista **wykonuje kod krokowo** i **śledzi wartości zmiennych** (okna Zmienne lokalne, Kontrolka/Watch, podpowiedzi po najechaniu). W Visual Studio: **F9** — punkt przerwania, **F5** — uruchom/kontynuuj, **F10** — krok nad (Step Over), **F11** — krok do wnętrza (Step Into), **Shift+F11** — wyjście z funkcji (Step Out).

## Rodzaje błędów

| Rodzaj | Kiedy wychodzi | Przykład | Jak szukać |
|---|---|---|---|
| **składniowy** | kompilacja | brak `;`, literówka w nazwie | lista błędów kompilatora |
| **wykonania (runtime)** | działanie programu | `NullReferenceException`, dzielenie przez 0, indeks poza tablicą | komunikat wyjątku, stos wywołań, debugger |
| **logiczny** | wynik jest zły | `<` zamiast `<=`, zła kolejność działań | debugger, testy, wypisywanie wartości |

## Debugger w Visual Studio

### Punkty przerwania

- **F9** lub klik na lewym marginesie — czerwona kropka; wykonanie zatrzyma się **przed** tą linią.
- **Warunkowy** punkt przerwania (prawy klik → Warunki): zatrzymaj tylko, gdy `i == 50` albo gdy wartość się zmieni.
- **Licznik trafień** — zatrzymaj przy n-tym przejściu.
- **Punkt śledzenia (tracepoint)** — zamiast zatrzymywać, wypisuje komunikat do okna Dane wyjściowe.
- Okno **Punkty przerwania** (`Ctrl+Alt+B`) — lista, wyłączanie, usuwanie wszystkich.
- Zatrzymanie przy **wyjątku**: okno Ustawienia wyjątków (`Ctrl+Alt+E`) — zatrzymuj się w miejscu zgłoszenia, nawet jeśli wyjątek jest obsłużony.

### Wykonywanie krokowe

| Klawisz | Polecenie | Działanie |
|---|---|---|
| **F5** | Rozpocznij / Kontynuuj | uruchomienie z debugerem, przejście do następnego punktu przerwania |
| **F10** | Przekrocz (Step Over) | wykonaj bieżącą linię; wywołanie funkcji wykona się w całości |
| **F11** | Wkrocz (Step Into) | wejdź do wnętrza wywoływanej funkcji |
| **Shift+F11** | Wyjdź (Step Out) | dokończ bieżącą funkcję i wróć do miejsca wywołania |
| **Ctrl+F10** | Uruchom do kursora | wykonaj do linii z kursorem |
| **Shift+F5** | Zatrzymaj debugowanie | |
| **Ctrl+Shift+F5** | Uruchom ponownie | |
| przeciągnięcie żółtej strzałki | Ustaw następną instrukcję | cofnięcie lub pominięcie fragmentu (ostrożnie) |

Żółta strzałka na marginesie pokazuje **następną** instrukcję do wykonania.

### Śledzenie zmiennych

| Okno | Zawartość |
|---|---|
| **Zmienne lokalne (Locals)** | wszystkie zmienne bieżącej funkcji |
| **Automatyczne (Autos)** | zmienne z bieżącej i poprzedniej linii |
| **Kontrolka (Watch)** | wybrane zmienne i **wyrażenia** (`suma / n`, `lista.Count`) |
| **Stos wywołań (Call Stack)** | łańcuch wywołań funkcji prowadzący do bieżącego miejsca |
| **Okno bezpośrednie (Immediate)** | obliczanie wyrażeń i wywoływanie metod w czasie przerwy |
| **DataTip** | podgląd wartości po najechaniu myszą na zmienną (można ją przypiąć i edytować) |

Wartości zmiennych można **zmieniać** w czasie przerwy (dwuklik w oknie Zmienne lokalne) — przydatne do sprawdzenia „co by było, gdyby”.

**Hot Reload / Edit and Continue** — poprawka kodu w czasie przerwy bez ponownego uruchamiania (w pewnych granicach).

## Przykład — szukanie błędu logicznego

```csharp
static double Srednia(int[] oceny)
{
    int suma = 0;
    for (int i = 1; i < oceny.Length; i++)   // błąd: pomija oceny[0]
        suma += oceny[i];
    return suma / oceny.Length;             // błąd: dzielenie całkowite
}
// Srednia(new[] { 5, 4, 4 }) zwraca 2 zamiast 4,33
```

Postępowanie:
1. Punkt przerwania na `for`, uruchomienie **F5**.
2. **F10** krok po kroku, obserwacja `i` i `suma` w oknie Zmienne lokalne → widać, że `i` zaczyna od 1, a `suma` po pętli = 8 zamiast 13.
3. W oknie Kontrolka wyrażenie `suma / oceny.Length` → 2 (typ `int`) → drugi błąd.
4. Poprawki: `i = 0` i `return (double)suma / oceny.Length;`.

## Inne techniki

- **Wypisywanie diagnostyczne**: `Console.WriteLine`, `Debug.WriteLine` (tylko w Debug, do okna Dane wyjściowe), `console.log` w JS — szybkie, ale trzeba je potem usunąć.
- **Logowanie** (Serilog, NLog, `ILogger`) — trwałe zapisy z poziomami: Trace, Debug, Information, Warning, Error, Critical.
- **Asercje**: `Debug.Assert(n > 0, "n musi być dodatnie");` — zatrzymanie, gdy założenie nie jest spełnione.
- **Metoda „gumowej kaczki”** — tłumaczenie kodu linijka po linijce (komuś lub przedmiotowi) często ujawnia błąd.
- **Bisekcja** — zawężanie miejsca błędu przez dzielenie kodu (lub historii commitów: `git bisect`) na pół.
- **Minimalny przykład** — odtworzenie błędu w jak najmniejszym kodzie.
- Czytanie **śladu stosu** (stack trace) wyjątku: pierwsza linia z własnego kodu wskazuje miejsce.

## Debugowanie w innych środowiskach

| Środowisko | Narzędzia |
|---|---|
| **przeglądarka** (`F12`) | zakładka **Źródła/Sources**: punkty przerwania w JS, instrukcja `debugger;` w kodzie, Watch, Call Stack, krokowanie (F10, F11); zakładka **Sieć** — żądania HTTP; **Konsola** |
| **React** | React Developer Tools — props i stan komponentów |
| **VS Code** | Uruchom i debuguj (`F5`), konfiguracja `launch.json`, te same skróty F9/F10/F11 |
| **C++** | Visual Studio, gdb (`break`, `next`, `step`, `print`), debugger w Code::Blocks/CLion |
| **Java** | IntelliJ IDEA / Eclipse — Debug, Step Over (F8 w IntelliJ), Step Into (F7) |
| **.NET MAUI** | debugowanie na emulatorze lub telefonie, okno Dane wyjściowe, logi `adb logcat` |

```javascript
function oblicz(koszyk) {
  debugger;              // przeglądarka zatrzyma się tutaj przy otwartych narzędziach F12
  return koszyk.reduce((s, p) => s + p.cena * p.ilosc, 0);
}
```

## Debug a Release

Debugowanie wykonuje się w konfiguracji **Debug** (bez optymalizacji, z plikami symboli `.pdb`). W **Release** kompilator optymalizuje kod — zmienne mogą „znikać”, kolejność wykonania się zmienia, punkty przerwania bywają nieprecyzyjne.

## Dobre praktyki

- najpierw **odtwórz błąd** w powtarzalny sposób,
- formułuj **hipotezę** i sprawdzaj ją debuggerem, zamiast zmieniać kod na ślepo,
- po znalezieniu błędu napisz **test**, który go wykrywa — błąd nie wróci (test regresyjny),
- usuń tymczasowe `Console.WriteLine` i `debugger;` przed oddaniem kodu.

## Na egzaminie

- **F9** — punkt przerwania, **F5** — start/kontynuuj, **F10** — krok nad, **F11** — krok do wnętrza, **Shift+F11** — wyjście.
- Okna: Zmienne lokalne, Kontrolka (Watch), Stos wywołań.
- Punkt przerwania warunkowy — zatrzymanie przy określonej wartości.
- Błąd logiczny nie daje komunikatu — szuka się go debuggerem lub testami.
- W JS: instrukcja `debugger;` i zakładka Źródła w narzędziach F12.

## Sprawdź się

1. Czym różni się F10 od F11 podczas debugowania?
2. Pętla wykonuje się 1000 razy, a błąd pojawia się dla `i == 734`. Jak zatrzymać program dokładnie w tym momencie?
3. Które okno pokaże, jaka sekwencja wywołań funkcji doprowadziła do bieżącego miejsca?
4. Program się kompiluje i nie zgłasza wyjątków, ale wynik jest zły. Jaki to rodzaj błędu?
5. Jak zatrzymać wykonywanie kodu JavaScript w konkretnym miejscu bez klikania w narzędziach przeglądarki?

**Odpowiedzi:** 1. F10 wykonuje bieżącą linię w całości (wywołana funkcja nie jest otwierana), F11 wchodzi do wnętrza wywoływanej funkcji. 2. Ustawić warunkowy punkt przerwania z warunkiem `i == 734`. 3. Stos wywołań (Call Stack). 4. Błąd logiczny. 5. Wstawić instrukcję `debugger;` (przy otwartych narzędziach deweloperskich).$t0$),
  ($t0$inf04-dokumentacja-kodu$t0$, $t0$**W skrócie:** dokumentacja kodu wyjaśnia **co robi** funkcja lub klasa, **jakie przyjmuje parametry** i **co zwraca** — tak, by ktoś inny (albo ty za pół roku) mógł z niej korzystać bez czytania całej implementacji. Na egzaminie INF.04 wymagany jest **komentarz nagłówkowy** funkcji w formacie podanym w arkuszu (nazwa, opis, parametry, zwracany typ, autor). W C# standardem są **komentarze dokumentacyjne XML** (`///` z `<summary>`, `<param>`, `<returns>`), w Javie **Javadoc**, w JavaScripcie **JSDoc**, w C++ **Doxygen** — narzędzia generują z nich dokumentację HTML i podpowiedzi w edytorze.

## Komentarz nagłówkowy na egzaminie

Arkusz egzaminacyjny podaje zwykle wzór, który trzeba odtworzyć **dokładnie** — np.:

```csharp
/**********************************************
 nazwa funkcji: SortujBabelkowo
 opis funkcji: sortuje rosnąco tablicę liczb całkowitych metodą bąbelkową
 parametry: tablica - tablica liczb całkowitych do posortowania
 zwracany typ i opis: brak (void) - sortowanie odbywa się w miejscu
 autor: 01234567890
***********************************************/
static void SortujBabelkowo(int[] tablica)
{
    // ...
}
```

Sprawdzający ocenia obecność komentarza **przy każdej wymaganej funkcji/metodzie/klasie** i zgodność z kodem (parametry i typ zwracany muszą się zgadzać). Zamiast nazwiska wpisuje się zwykle **numer PESEL lub numer zdającego** — zgodnie z instrukcją.

Analogicznie dokumentuje się **klasę** (nazwa, opis, pola, metody) i komponenty aplikacji, jeśli arkusz tego wymaga.

## Komentarze dokumentacyjne XML w C#

Rozpoczyna się je **trzema ukośnikami** `///` bezpośrednio nad elementem. Visual Studio po wpisaniu `///` samo wstawia szablon.

```csharp
/// <summary>
/// Reprezentuje konto bankowe z możliwością wpłat i wypłat.
/// </summary>
public class Konto
{
    /// <summary>Aktualne saldo konta w złotych.</summary>
    public decimal Saldo { get; private set; }

    /// <summary>
    /// Wypłaca podaną kwotę z konta.
    /// </summary>
    /// <param name="kwota">Kwota do wypłaty; musi być większa od zera.</param>
    /// <returns><c>true</c>, jeśli wypłata się powiodła; <c>false</c>, gdy brakuje środków.</returns>
    /// <exception cref="ArgumentOutOfRangeException">Gdy <paramref name="kwota"/> nie jest dodatnia.</exception>
    /// <example>
    /// <code>
    /// var k = new Konto();
    /// k.Wplac(100);
    /// bool ok = k.Wyplac(30);   // true, saldo 70
    /// </code>
    /// </example>
    /// <remarks>Operacja nie jest bezpieczna wielowątkowo.</remarks>
    public bool Wyplac(decimal kwota)
    {
        if (kwota <= 0) throw new ArgumentOutOfRangeException(nameof(kwota));
        if (kwota > Saldo) return false;
        Saldo -= kwota;
        return true;
    }
}
```

| Znacznik | Znaczenie |
|---|---|
| `summary` | krótki opis elementu — pokazywany w podpowiedziach IntelliSense |
| `param name="..."` | opis parametru |
| `returns` | opis zwracanej wartości |
| `exception cref="..."` | wyjątek, który może zostać zgłoszony |
| `remarks` | dodatkowe uwagi |
| `example`, `code` | przykład użycia |
| `see cref="..."`, `seealso` | odwołanie do innego elementu |
| `paramref`, `c` | odwołanie do parametru, kod w tekście |
| `value` | opis wartości właściwości |
| `typeparam` | opis parametru typu ogólnego |

Generowanie pliku XML z dokumentacją: właściwości projektu → Kompilacja → Dane wyjściowe → **Plik dokumentacji** (w `.csproj`: `<GenerateDocumentationFile>true</GenerateDocumentationFile>`). Kompilator ostrzega wtedy o publicznych elementach bez dokumentacji. Z pliku XML narzędzia takie jak **DocFX** lub **Doxygen** tworzą stronę HTML.

## Javadoc (Java)

```java
/**
 * Oblicza silnię liczby nieujemnej.
 *
 * @param n liczba, dla której liczona jest silnia (0 ≤ n ≤ 20)
 * @return wartość n!
 * @throws IllegalArgumentException gdy n jest ujemne
 * @author 01234567890
 * @since 1.0
 * @see Math
 */
public static long silnia(int n) { ... }
```

Generowanie: `javadoc -d docs *.java`.

## JSDoc (JavaScript)

```javascript
/**
 * Zwraca sumę cen produktów w koszyku.
 * @param {Array<{cena: number, ilosc: number}>} koszyk - pozycje koszyka
 * @param {number} [rabat=0] - rabat procentowy (opcjonalny)
 * @returns {number} kwota do zapłaty
 * @example
 * suma([{ cena: 10, ilosc: 2 }]); // 20
 */
function suma(koszyk, rabat = 0) {
  const s = koszyk.reduce((acc, p) => acc + p.cena * p.ilosc, 0);
  return s * (1 - rabat / 100);
}
```

Komponent React dokumentuje się podobnie — opis i props (`@param {Object} props`, `@param {string} props.tytul`). Edytory (VS Code) pokazują JSDoc w podpowiedziach i sprawdzają typy.

## Doxygen (C++)

```cpp
/**
 * @brief Sprawdza, czy liczba jest pierwsza.
 * @param n badana liczba całkowita
 * @return true, jeśli n jest liczbą pierwszą
 */
bool czyPierwsza(int n);
```

## Zwykłe komentarze w kodzie

| Dobre komentarze | Złe komentarze |
|---|---|
| wyjaśniają **dlaczego** (decyzja, ograniczenie, obejście błędu) | powtarzają **co** robi oczywisty kod (`i++; // zwiększ i`) |
| opisują złożony algorytm lub wzór | są nieaktualne po zmianie kodu |
| `// TODO:`, `// FIXME:` z opisem | zakomentowane fragmenty starego kodu („na wszelki wypadek”) |
| ostrzegają (`// nie zmieniać kolejności — zależy od tego X`) | zastępują dobre nazwy (`int d; // liczba dni`) |

**Samodokumentujący się kod** — czytelne nazwy zmiennych, metod i klas zmniejszają potrzebę komentarzy:

```csharp
// słabo
int d = (k - p).Days; // dni między datami

// lepiej
int dniDoEgzaminu = (dataEgzaminu - dzisiaj).Days;
```

## Inne formy dokumentacji kodu

- **README.md** w repozytorium: cel projektu, wymagania, instalacja, uruchomienie, przykłady, licencja,
- **dokumentacja API**: OpenAPI/Swagger (generowana z kontrolerów ASP.NET Core),
- **diagramy UML**: klas, sekwencji, przypadków użycia,
- **CHANGELOG** — historia zmian w wersjach,
- **komentarze w commitach** — opisowe, w trybie rozkazującym („Dodaj walidację e-maila”).

## Na egzaminie

- Komentarz nagłówkowy przy **każdej** wymaganej funkcji — według wzoru z arkusza (nazwa, opis, parametry, typ zwracany, autor).
- C#: `///` + `<summary>`, `<param name="">`, `<returns>`.
- Java: `/** ... */` z `@param`, `@return`, `@throws`; JS: JSDoc z typami w klamrach.
- Komentarz ma się zgadzać z kodem (liczba i nazwy parametrów, typ wyniku).
- Komentuj „dlaczego”, nie „co”; używaj czytelnych nazw.

## Sprawdź się

1. Jakie elementy zawiera typowy komentarz nagłówkowy funkcji na egzaminie INF.04?
2. Jak rozpocząć komentarz dokumentacyjny XML w C# i który znacznik zawiera krótki opis?
3. Zapisz komentarz XML parametru `wiek` metody, opisujący, że musi być nieujemny.
4. Czym różni się komentarz Javadoc od zwykłego komentarza wielowierszowego w Javie?
5. Dlaczego komentarz `x = x + 1; // dodaj 1 do x` jest złym komentarzem?

**Odpowiedzi:** 1. Nazwę funkcji, opis działania, parametry (z opisem), zwracany typ i jego opis, autora (np. numer zdającego). 2. Trzema ukośnikami `///`; krótki opis — `<summary>`. 3. `/// <param name="wiek">Wiek osoby; wartość nieujemna.</param>`. 4. Javadoc zaczyna się od `/**` i zawiera znaczniki (`@param`, `@return`), z których narzędzie `javadoc` generuje dokumentację; zwykły `/* */` jest ignorowany przez narzędzia. 5. Powtarza to, co widać w kodzie, nie wyjaśnia celu ani powodu.$t0$),
  ($t0$inf04-dokumentacja-wdrozenia$t0$, $t0$**W skrócie:** dokumentacja wdrożenia opisuje, **w jakim środowisku** aplikacja powstała i działa oraz **jak ją uruchomić**. Na egzaminie INF.04 trzecia część zadania praktycznego to właśnie dokumentacja: **zrzuty ekranu** działania aplikacji (zapisane w wymaganym formacie i z wymaganymi nazwami) oraz **plik tekstowy/dokument** z opisem: system operacyjny, nazwa i wersja **IDE**, **język programowania** i jego wersja, **framework/biblioteki**, ewentualnie emulator, a także informacje o testach. W praktyce zawodowej dochodzi **instrukcja instalacji**, konfiguracja, wymagania sprzętowe i procedura aktualizacji.

## Dokumentacja na egzaminie — typowe elementy

Arkusz zwykle wymaga:

1. **Zrzutów ekranu**:
   - aplikacji konsolowej po uruchomieniu z przykładowymi danymi (z widocznym wynikiem),
   - aplikacji mobilnej/desktopowej/webowej — np. widok początkowy i widok po wykonaniu akcji (po kliknięciu, wpisaniu danych),
   - w formacie i z nazwami podanymi w arkuszu (np. `konsola.png`, `aplikacja1.jpg`, `aplikacja2.jpg`), w folderze z numerem PESEL/numerem zdającego.
2. **Dokumentu z opisem środowiska** — np. plik `egzamin.txt`/`egzamin.docx` z informacjami:
   - nazwa i wersja **systemu operacyjnego**,
   - nazwa i wersja **środowiska programistycznego** (IDE),
   - **język** programowania (wersja) i **framework** (wersja),
   - emulator / przeglądarka użyta do testów,
   - nazwy plików z kodem i zrzutami (jeśli wymagane).
3. **Kodu źródłowego** w odpowiednich folderach i komentarzy nagłówkowych w kodzie.

Przykład opisu:

```text
System operacyjny: Windows 11 Pro 23H2 (64-bit)
Środowisko programistyczne: Microsoft Visual Studio Community 2022, wersja 17.10
Język programowania: C# 12
Platforma/framework: .NET 8.0, .NET MAUI 8.0
Emulator: Android Emulator – Pixel 5, Android 13 (API 33)
Aplikacja webowa: React 18.3, Node.js 20.12 LTS, przeglądarka Google Chrome 125
Pliki: Program.cs, MainPage.xaml, MainPage.xaml.cs, konsola.png, aplikacja1.png, aplikacja2.png
```

### Skąd wziąć wersje

| Informacja | Gdzie sprawdzić |
|---|---|
| system Windows | `Win+R` → `winver`; Ustawienia → System → Informacje |
| Visual Studio | Pomoc → Informacje o programie Microsoft Visual Studio |
| VS Code | Pomoc → Informacje |
| .NET | `dotnet --version`, `dotnet --list-sdks` |
| Node.js / npm | `node -v`, `npm -v` |
| React / Angular | `package.json` (sekcja dependencies), `ng version` |
| Java | `java -version`, `javac -version` |
| kompilator C++ | `g++ --version` |
| Python | `python --version` |
| Android (emulator) | Android Device Manager (nazwa urządzenia i API) |

### Zrzuty ekranu — technika

- `Win+Shift+S` — wycinek ekranu (Narzędzie Wycinanie), `Alt+PrtScn` — aktywne okno, `PrtScn` — cały ekran,
- emulator Androida: przycisk **aparatu** na pasku bocznym emulatora,
- zapis w **Paint** lub Wycinanie → Zapisz jako → wymagany format (PNG/JPG) i nazwa,
- na zrzucie musi być widać **dane i wynik** (np. wpisane wartości i komunikat), czasem także pasek tytułu lub adres `localhost:3000`.

Sprawdź po zapisaniu: czy plik się otwiera, czy ma właściwą nazwę i rozszerzenie (włącz wyświetlanie rozszerzeń w Eksploratorze), czy jest w odpowiednim folderze.

## Dokumentacja wdrożenia w praktyce zawodowej

| Sekcja | Zawartość |
|---|---|
| **Opis systemu** | cel, główne funkcje, architektura (frontend, API, baza) |
| **Wymagania sprzętowe** | procesor, RAM, miejsce na dysku, rozdzielczość, urządzenia mobilne |
| **Wymagania programowe** | system operacyjny, środowisko uruchomieniowe (.NET Runtime, Node.js, JRE), serwer WWW, baza danych, przeglądarki |
| **Instalacja** | kroki krok po kroku: pobranie, rozpakowanie, instalator, polecenia (`npm install`, `dotnet publish`), utworzenie bazy, migracje |
| **Konfiguracja** | pliki konfiguracyjne (`appsettings.json`, `.env`), zmienne środowiskowe, porty, łańcuchy połączeń — **bez prawdziwych haseł** |
| **Uruchomienie** | polecenia startowe, usługi, adres aplikacji |
| **Weryfikacja** | jak sprawdzić, że działa (strona startowa, test zdrowia `/health`) |
| **Aktualizacja i wycofanie** | jak wdrożyć nową wersję, jak wrócić do poprzedniej |
| **Kopie zapasowe** | co, jak często, gdzie, jak odtworzyć |
| **Rozwiązywanie problemów** | typowe błędy i ich przyczyny |
| **Kontakt / wsparcie** | |

Przykład fragmentu instrukcji:

```text
1. Zainstaluj Node.js 20 LTS (https://nodejs.org).
2. Pobierz kod: git clone <adres repozytorium>
3. W katalogu projektu wykonaj: npm install
4. Skopiuj plik .env.example do .env i uzupełnij adres API (VITE_API_URL).
5. Tryb deweloperski: npm run dev  → http://localhost:5173
6. Wersja produkcyjna: npm run build — zawartość katalogu dist/ umieść na serwerze WWW.
```

## Środowiska

| Środowisko | Do czego |
|---|---|
| **deweloperskie** (dev) | komputer programisty |
| **testowe** (test/QA) | testy zespołu, dane testowe |
| **przedprodukcyjne** (staging) | kopia produkcji — ostatnie sprawdzenie przed wdrożeniem |
| **produkcyjne** (prod) | działający system dla użytkowników |

Dokumentacja wdrożenia powinna wskazywać różnice w konfiguracji między środowiskami.

## Dobre praktyki

- dokumentację pisze się **na bieżąco**, nie na końcu projektu,
- instrukcja **sprawdzona w praktyce** — ktoś inny powinien móc zainstalować system tylko na jej podstawie,
- **konkretne wersje** zamiast „najnowsza”,
- **zrzuty ekranu** kluczowych kroków,
- sekrety (hasła, klucze) **nigdy** w dokumentacji ani repozytorium — tylko opis, gdzie je ustawić,
- dokumentacja w repozytorium (README, katalog `docs/`) — wersjonowana razem z kodem.

## Na egzaminie

- Zrzuty ekranu: wymagane nazwy, format, zawartość (dane wejściowe i wynik), właściwy folder.
- Opis środowiska: **system, IDE, język, framework — z wersjami**, emulator/przeglądarka.
- Wersje sprawdzisz: `winver`, „Informacje o programie” w IDE, `dotnet --version`, `node -v`, `package.json`.
- Sprawdź, czy pliki mają poprawne rozszerzenia i otwierają się.

## Sprawdź się

1. Jakie informacje o środowisku zwykle trzeba podać w dokumentacji egzaminacyjnej?
2. Jak sprawdzić wersję zainstalowanego .NET SDK i Node.js?
3. Arkusz wymaga pliku `aplikacja1.jpg`, a zapisałeś `aplikacja1.png`. Czy to problem?
4. Wymień cztery sekcje dokumentacji wdrożenia w projekcie zawodowym.
5. Dlaczego w dokumentacji wdrożenia nie umieszcza się prawdziwych haseł do bazy?

**Odpowiedzi:** 1. Nazwę i wersję systemu operacyjnego, nazwę i wersję IDE, język programowania (wersję), framework/biblioteki (wersje), ewentualnie emulator lub przeglądarkę. 2. `dotnet --version` (lub `dotnet --list-sdks`) i `node -v`. 3. Tak — format i nazwa muszą być zgodne z arkuszem, inaczej kryterium może nie zostać zaliczone. 4. Np. wymagania sprzętowe i programowe, instalacja, konfiguracja, uruchomienie (także aktualizacja, kopie zapasowe, rozwiązywanie problemów). 5. Dokumentacja trafia do wielu osób i repozytorium — hasła wyciekłyby; podaje się tylko, gdzie je skonfigurować (zmienne środowiskowe, menedżer sekretów).$t0$),
  ($t0$inf04-test-automat$t0$, $t0$**W skrócie:** **automatyzacja testów** polega na zapisaniu testów jako kodu, który uruchamia się bez udziału człowieka — szybko, powtarzalnie i przy każdej zmianie. Najwięcej korzyści daje przy **testach regresyjnych** (sprawdzanie, czy zmiana niczego nie zepsuła), testach jednostkowych i integracyjnych. Testy uruchamia **ciągła integracja (CI)** — np. GitHub Actions, GitLab CI, Azure DevOps — automatycznie po każdym `git push` i przed scaleniem zmian. Nie wszystko warto automatyzować: testy eksploracyjne, ocena wyglądu i użyteczności zostają ręczne.

## Testy ręczne a automatyczne

| | Ręczne | Automatyczne |
|---|---|---|
| Koszt przygotowania | niski | wyższy (pisanie i utrzymanie kodu testów) |
| Koszt powtórzenia | wysoki (czas testera) | prawie zerowy |
| Szybkość | wolne | sekundy–minuty |
| Powtarzalność | zależna od człowieka | identyczna za każdym razem |
| Dobre do | testów eksploracyjnych, użyteczności, oceny wyglądu, jednorazowych sprawdzeń | regresji, testów jednostkowych, API, obciążeniowych, ścieżek krytycznych |
| Wykrywa | nieoczekiwane problemy, „coś tu dziwnie wygląda” | tylko to, co zostało zapisane w asercjach |

**Kiedy automatyzować:** test będzie uruchamiany **wiele razy**, sprawdza stabilną funkcję, ma jednoznaczny wynik, ręcznie byłby żmudny (wiele kombinacji danych).

## Co można zautomatyzować

| Poziom | Narzędzia | Przykład |
|---|---|---|
| **jednostkowe** | xUnit/NUnit/MSTest (C#), JUnit (Java), Jest/Vitest (JS), Google Test (C++), pytest (Python) | funkcja licząca rabat |
| **integracyjne** | te same + baza testowa, `WebApplicationFactory` (ASP.NET Core), Testcontainers | API zapisuje zamówienie w bazie |
| **API** | Postman/Newman, REST Assured, testy HTTP w kodzie | `POST /api/produkty` zwraca 201 |
| **E2E / UI** | Playwright, Cypress, Selenium, Appium | rejestracja i zakup w przeglądarce |
| **wydajnościowe** | k6, JMeter, Gatling | 500 użytkowników na stronie produktu |
| **statyczna analiza** | lintery (ESLint), analizatory (Roslyn, SonarQube), sprawdzanie typów (TypeScript) | nieużywane zmienne, potencjalne błędy |
| **bezpieczeństwa** | `npm audit`, Dependabot, CodeQL, OWASP ZAP | podatne biblioteki |

## Ciągła integracja (CI) i dostarczanie (CD)

**CI (Continuous Integration)** — każda zmiana wysłana do repozytorium jest automatycznie **budowana i testowana**. Zespół szybko dowiaduje się, że coś się zepsuło.

**CD (Continuous Delivery / Deployment)** — po przejściu testów aplikacja jest automatycznie przygotowana do wdrożenia (delivery) albo od razu wdrażana (deployment).

```text
git push → [CI] pobranie kodu → instalacja zależności → kompilacja → lint
         → testy jednostkowe → testy integracyjne → raport → (CD) wdrożenie na środowisko testowe
```

Przykład — GitHub Actions dla projektu .NET:

```yaml
# .github/workflows/testy.yml
name: Testy
on: [push, pull_request]
jobs:
  testy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-dotnet@v4
        with:
          dotnet-version: "8.0.x"
      - run: dotnet restore
      - run: dotnet build --no-restore
      - run: dotnet test --no-build --verbosity normal
```

Dla projektu React:

```yaml
      - uses: actions/setup-node@v4
        with:
          node-version: 20
      - run: npm ci                 # czysta instalacja z package-lock.json
      - run: npm run lint
      - run: npm test -- --watchAll=false
      - run: npm run build
```

Repozytorium może **blokować scalenie** pull requesta, dopóki testy nie przejdą (ochrona gałęzi `main`).

## Dobre praktyki automatyzacji

- **Piramida testów**: najwięcej szybkich testów jednostkowych, mniej integracyjnych, najmniej E2E.
- Testy **niezależne** od siebie i od kolejności uruchamiania; każdy przygotowuje i sprząta własne dane.
- **Deterministyczne** — bez losowości i zależności od aktualnej daty (czas i generatory losowe się podstawia).
- Bez zależności od zewnętrznych usług — **atrapy (mock, stub)** zamiast prawdziwego API płatności czy poczty.
- **Szybkie** — wolny zestaw testów zniechęca do uruchamiania.
- **Czytelne nazwy** i komunikaty — z wyniku od razu wiadomo, co nie działa.
- **Niestabilne testy** (*flaky* — raz przechodzą, raz nie) naprawia się od razu albo wyłącza z opisem; ignorowane podważają zaufanie do całego zestawu.
- Testy są **kodem** — w repozytorium, przeglądane i utrzymywane jak kod aplikacji.

## Atrapy (test doubles)

| Rodzaj | Rola |
|---|---|
| **dummy** | obiekt tylko do wypełnienia parametru |
| **stub** | zwraca z góry ustalone dane („serwer zwraca listę 3 produktów”) |
| **mock** | dodatkowo sprawdza, **czy i jak** został wywołany |
| **fake** | uproszczona działająca implementacja (baza w pamięci) |
| **spy** | prawdziwy obiekt, który rejestruje wywołania |

Biblioteki: Moq/NSubstitute (C#), Mockito (Java), `jest.fn()` / `vi.fn()` (JS).

## Pokrycie kodu (code coverage)

Procent kodu wykonanego przez testy: **instrukcji, gałęzi, funkcji, linii**. Narzędzia: `jest --coverage`, Coverlet + ReportGenerator (.NET). Wysokie pokrycie **nie gwarantuje** poprawności (test może wykonać kod bez sensownej asercji), ale niskie wskazuje nieprzetestowane obszary. Rozsądny cel zależy od projektu — ważniejsze jest pokrycie logiki krytycznej.

## TDD i BDD

- **TDD** (Test-Driven Development) — najpierw test, potem kod: czerwony → zielony → refaktoryzacja.
- **BDD** (Behavior-Driven Development) — scenariusze w języku zbliżonym do naturalnego (**Gherkin**), zrozumiałe dla klienta, automatyzowane narzędziami (SpecFlow/Reqnroll, Cucumber):

```gherkin
Funkcja: Koszyk
  Scenariusz: Darmowa dostawa od 200 zł
    Zakładając, że w koszyku są produkty za 210 zł
    Gdy przechodzę do podsumowania
    Wtedy koszt dostawy wynosi 0 zł
```

## Korzyści i koszty

| Korzyści | Koszty i ryzyka |
|---|---|
| szybkie wykrywanie regresji | czas pisania testów |
| odwaga do refaktoryzacji | utrzymanie testów przy zmianach interfejsu |
| testy jako żywa dokumentacja zachowania | fałszywe poczucie bezpieczeństwa przy słabych asercjach |
| krótszy cykl wydań | niestabilne testy E2E |

## Na egzaminie

- Automatyzuje się testy powtarzalne: **regresyjne**, jednostkowe, integracyjne, API, obciążeniowe.
- Ręcznie zostają: eksploracyjne, użyteczności, ocena wyglądu.
- **CI** — automatyczne budowanie i testowanie po każdym `push` (GitHub Actions, GitLab CI, Azure DevOps).
- Atrapy (mock/stub) zastępują zależności zewnętrzne.
- Piramida testów; testy niezależne, szybkie, deterministyczne.

## Sprawdź się

1. Które testy warto zautomatyzować w pierwszej kolejności?
2. Czym jest ciągła integracja (CI)?
3. Test raz przechodzi, raz nie, bez zmian w kodzie. Jak nazywa się taki test i co z nim zrobić?
4. Czym różni się stub od mocka?
5. Czy 100% pokrycia kodu oznacza brak błędów? Uzasadnij.

**Odpowiedzi:** 1. Testy uruchamiane najczęściej i sprawdzające krytyczne funkcje — zwłaszcza regresyjne i jednostkowe dla logiki biznesowej. 2. Praktyka, w której każda zmiana wysłana do repozytorium jest automatycznie budowana i testowana. 3. Test niestabilny (flaky) — trzeba ustalić przyczynę (zależność od czasu, kolejności, sieci) i naprawić go albo tymczasowo wyłączyć z opisem. 4. Stub tylko zwraca ustalone dane, mock dodatkowo pozwala sprawdzić, czy i z jakimi argumentami został wywołany. 5. Nie — kod może być wykonany przez testy bez sprawdzenia poprawności wyniku, a testy mogą nie obejmować wszystkich kombinacji danych i błędów w wymaganiach.$t0$),
  ($t0$inf04-test-instrukcja$t0$, $t0$**W skrócie:** **instrukcja użytkownika** wyjaśnia osobie **bez wiedzy technicznej**, jak korzystać z programu: jak go zainstalować i uruchomić, jak wykonać typowe zadania krok po kroku, co oznaczają komunikaty i co zrobić, gdy coś nie działa. **Pomoc programu** to ta sama wiedza dostępna **wewnątrz aplikacji**: podpowiedzi przy polach, ikony „?”, okno pomocy (`F1`), samouczek przy pierwszym uruchomieniu, FAQ. Dobra dokumentacja użytkownika jest zorientowana na **zadania** („Jak dodać zamówienie”), pisana prostym językiem i ilustrowana **zrzutami ekranu**.

## Dokumentacja użytkownika a techniczna

| | Dla użytkownika | Techniczna |
|---|---|---|
| Odbiorca | klient, pracownik, uczeń | programiści, administratorzy |
| Język | prosty, bez żargonu | techniczny |
| Treść | jak **używać** | jak **działa**, jak zainstalować na serwerze, API, architektura |
| Forma | instrukcja, pomoc w programie, filmy, FAQ | dokumentacja kodu, wdrożenia, diagramy |

## Struktura instrukcji użytkownika

1. **Strona tytułowa** — nazwa programu, wersja, data, producent.
2. **Spis treści**.
3. **Wprowadzenie** — do czego służy program, dla kogo, najważniejsze funkcje.
4. **Wymagania** — system, przeglądarka, połączenie z internetem, uprawnienia.
5. **Instalacja i pierwsze uruchomienie** — krok po kroku, zrzuty.
6. **Opis interfejsu** — główne okno/ekran z oznaczonymi elementami (menu, pasek narzędzi, panele).
7. **Wykonywanie zadań** — rozdziały według czynności użytkownika:
   - „Zakładanie konta”,
   - „Dodawanie produktu do koszyka”,
   - „Zmiana hasła”…
8. **Komunikaty i błędy** — co oznaczają, jak postąpić.
9. **Rozwiązywanie problemów / FAQ**.
10. **Słowniczek pojęć**.
11. **Kontakt z pomocą techniczną**.
12. Indeks (w dłuższych instrukcjach).

## Jak pisać kroki

```text
Jak dodać nowe zadanie

1. Na ekranie głównym naciśnij przycisk „+” w prawym dolnym rogu.
   Otworzy się okno „Nowe zadanie”.
2. W polu „Tytuł” wpisz nazwę zadania, np. „Kupić bilety”.
3. (Opcjonalnie) Wybierz termin z kalendarza w polu „Termin”.
4. Naciśnij „Zapisz”.
   Zadanie pojawi się na górze listy.

Uwaga: pole „Tytuł” jest wymagane. Jeśli je pominiesz, zobaczysz komunikat
„Podaj tytuł zadania”.
```

Zasady:
- **jedna czynność w jednym kroku**, kroki ponumerowane,
- **tryb rozkazujący** lub bezosobowy („Kliknij”, „Wpisz”, „Wybierz”), spójnie w całym dokumencie,
- **dokładne nazwy** elementów interfejsu, wyróżnione (pogrubienie lub cudzysłów) — identyczne jak w programie,
- po ważnym kroku **efekt**, który użytkownik powinien zobaczyć,
- **zrzut ekranu** z zaznaczonym elementem (strzałka, ramka, numer),
- **uwagi i ostrzeżenia** wyróżnione (Uwaga / Wskazówka / Ostrzeżenie przed utratą danych),
- prosty język, krótkie zdania, bez żargonu („zapisz” zamiast „zcommituj”, „serwer nie odpowiada” zamiast „HTTP 504”),
- aktualność — instrukcja zgodna z bieżącą wersją programu.

## Opis komunikatów

| Komunikat | Znaczenie | Co zrobić |
|---|---|---|
| „Nieprawidłowy e-mail lub hasło” | dane logowania nie pasują | sprawdź Caps Lock; użyj „Nie pamiętam hasła” |
| „Brak połączenia z internetem” | aplikacja nie może pobrać danych | sprawdź Wi-Fi/dane komórkowe i spróbuj ponownie |
| „Termin jest już zajęty” | ktoś zarezerwował go wcześniej | wybierz inny termin |

## Pomoc w programie

| Forma | Opis | Przykład |
|---|---|---|
| **etykiety i teksty zastępcze** | pole mówi, co wpisać | `Placeholder="np. jan@poczta.pl"` |
| **podpowiedzi (tooltip)** | po najechaniu / przytrzymaniu | WinForms `ToolTip`, HTML `title`, MAUI `ToolTipProperties.Text` |
| **ikona „?” / „i”** | krótkie wyjaśnienie przy złożonej funkcji | |
| **komunikaty walidacji** | mówią, jak poprawić błąd | „Hasło musi mieć min. 8 znaków” |
| **okno pomocy / F1** | pełna pomoc kontekstowa — dotyczy bieżącego ekranu | WinForms `HelpProvider`, `HelpRequested` |
| **samouczek (onboarding)** | przewodnik przy pierwszym uruchomieniu | kilka ekranów z opisem funkcji |
| **stan pusty** | wskazówka, gdy lista jest pusta | „Nie masz jeszcze zadań. Naciśnij +, aby dodać pierwsze.” |
| **FAQ, baza wiedzy, czat** | odpowiedzi na częste pytania | strona pomocy online |
| **filmy instruktażowe** | | |

```csharp
// WinForms — podpowiedzi i pomoc kontekstowa
var tip = new ToolTip();
tip.SetToolTip(btnEksport, "Zapisz listę uczniów do pliku CSV");

helpProvider1.SetHelpString(txtPesel, "Wpisz 11 cyfr numeru PESEL.");   // pokazuje się po F1
```

```xml
<!-- .NET MAUI -->
<Button Text="Eksport" ToolTipProperties.Text="Zapisz listę do pliku CSV"
        SemanticProperties.Hint="Zapisuje listę uczniów do pliku CSV"/>
```

```html
<!-- HTML / React -->
<button title="Zapisz listę do pliku CSV" aria-describedby="pomoc-eksport">Eksport</button>
<p id="pomoc-eksport" class="pomoc">Plik otworzysz w Excelu lub LibreOffice.</p>
```

`SemanticProperties` / `aria-*` pomagają też użytkownikom **czytników ekranu** — pomoc musi być dostępna dla wszystkich.

## Formy publikacji

- **PDF** — do wydruku i wysłania (generowany np. z Worda, Markdown, LaTeX),
- **pomoc online** (strona WWW, wiki, baza wiedzy) — łatwa aktualizacja, wyszukiwanie,
- **pomoc wbudowana** w aplikację,
- **README** — dla projektów otwartoźródłowych,
- **filmy** i **interaktywne przewodniki**.

Narzędzia: Word/LibreOffice, Markdown + generator (MkDocs, Docusaurus), Help & Manual, dokumentacja w Confluence.

## Sprawdzenie instrukcji

Najlepszy test: **osoba spoza projektu** wykonuje zadania wyłącznie na podstawie instrukcji. Każde miejsce, w którym się zatrzymała lub dopytała, trzeba poprawić. Instrukcję aktualizuje się przy każdej zmianie interfejsu.

## Na egzaminie

- Instrukcja: wprowadzenie, wymagania, instalacja/uruchomienie, opis interfejsu, **zadania krok po kroku**, komunikaty, FAQ, kontakt.
- Kroki numerowane, jedna czynność na krok, nazwy elementów jak w programie, zrzuty ekranu.
- Prosty język bez żargonu, ukierunkowanie na zadania użytkownika.
- Pomoc w programie: etykiety, podpowiedzi (tooltip), komunikaty walidacji, F1, samouczek, stany puste.
- Komunikat błędu mówi, **co się stało i jak to naprawić**.

## Sprawdź się

1. Czym różni się instrukcja użytkownika od dokumentacji technicznej?
2. Popraw krok instrukcji: „Teraz trzeba zrobić submit formularza i wtedy zrobi się request do API”.
3. Wymień cztery formy pomocy dostępnej wewnątrz aplikacji.
4. Jak w WinForms dodać podpowiedź wyświetlaną po najechaniu na przycisk?
5. Jak sprawdzić, czy instrukcja użytkownika jest zrozumiała?

**Odpowiedzi:** 1. Instrukcja jest dla użytkownika końcowego — prostym językiem opisuje, jak korzystać z programu; dokumentacja techniczna jest dla programistów i administratorów i opisuje budowę, instalację serwerową, API. 2. Np. „Kliknij przycisk »Wyślij«. Po chwili pojawi się komunikat »Dziękujemy, wiadomość została wysłana«”. 3. Np. podpowiedzi (tooltip), teksty zastępcze w polach, komunikaty walidacji, okno pomocy pod F1, samouczek przy pierwszym uruchomieniu. 4. Kontrolką `ToolTip`: `tip.SetToolTip(przycisk, "Opis");`. 5. Dać ją osobie spoza projektu i poprosić o wykonanie zadań tylko na jej podstawie, notując miejsca, w których miała trudności.$t0$),
  ($t0$inf04-test-interfejs$t0$, $t0$**W skrócie:** testy interfejsu (GUI/UI) sprawdzają, czy elementy ekranu **wyglądają i działają** zgodnie z projektem: rozmieszczenie, teksty, kolory, reakcje na kliknięcia i wpisywanie, walidacja formularzy, komunikaty, nawigacja, działanie na różnych rozdzielczościach i urządzeniach. **Testy prototypu** odbywają się **wcześniej** — na makiecie lub klikalnym prototypie (Figma), zanim powstanie kod, żeby tanio wykryć problemy z układem i ścieżkami użytkownika. Testy UI wykonuje się **ręcznie** (lista kontrolna) i **automatycznie** (Selenium, Playwright, Cypress).

## Testowanie prototypu

**Prototyp** — od szkicu na papierze, przez wireframe, po klikalną makietę. Testy prototypu:
- weryfikują **wymagania** z klientem („czy o to chodziło?”),
- sprawdzają **przepływ** (ile kroków do celu, czy użytkownik wie, gdzie kliknąć),
- wykrywają problemy, zanim naprawa będzie kosztowna (zmiana makiety: minuty; zmiana gotowej aplikacji: dni).

| Metoda | Opis |
|---|---|
| **test papierowy** | użytkownik „klika” palcem w wydrukowane ekrany, moderator podmienia kartki |
| **klikalny prototyp** | Figma/Adobe XD — przejścia między ekranami bez kodu |
| **test pięciu sekund** | użytkownik patrzy 5 s na ekran i mówi, co zapamiętał — czy przekaz jest jasny |
| **test pierwszego kliknięcia** | gdzie użytkownik kliknie, by wykonać zadanie? |
| **sortowanie kart** | użytkownicy grupują funkcje — pomaga zaprojektować menu |
| **przegląd z klientem** | omówienie każdego ekranu z zamawiającym |

## Lista kontrolna testu interfejsu (ręczny)

### Wygląd i układ
- [ ] zgodność z makietą: kolejność elementów, rozmiary, odstępy, kolory, czcionki,
- [ ] teksty bez literówek, spójna terminologia, poprawne polskie znaki,
- [ ] wyrównanie elementów, brak nachodzenia i uciętych tekstów,
- [ ] ikony i obrazy wyświetlają się (brak „pustych” prostokątów),
- [ ] spójność stylu między ekranami (te same przyciski wyglądają tak samo).

### Działanie
- [ ] każdy przycisk i link wykonuje właściwą akcję,
- [ ] przyciski nieaktywne, gdy akcja niedozwolona (np. „Zapisz” bez wymaganych danych),
- [ ] **walidacja formularzy**: komunikaty przy błędnych danych, przy właściwym polu, zrozumiałe,
- [ ] pola mają właściwy typ klawiatury (numeryczna, e-mail) i maksymalną długość,
- [ ] potwierdzenie przed operacjami nieodwracalnymi (usunięcie),
- [ ] informacja o postępie przy dłuższych operacjach (wskaźnik ładowania),
- [ ] komunikaty sukcesu i błędu, w tym przy braku sieci.

### Nawigacja
- [ ] menu prowadzi do właściwych ekranów, przycisk „Wstecz” działa przewidywalnie,
- [ ] kolejność przechodzenia **klawiszem Tab** jest logiczna, widoczny fokus,
- [ ] Enter zatwierdza formularz, Esc zamyka okno dialogowe.

### Responsywność i urządzenia
- [ ] różne rozdzielczości: telefon (360–414 px), tablet, laptop, monitor szerokoekranowy,
- [ ] orientacja pionowa i pozioma,
- [ ] różne przeglądarki (Chrome, Firefox, Edge, Safari) / wersje systemu,
- [ ] powiększenie tekstu systemowe i w przeglądarce,
- [ ] tryb jasny i ciemny.

### Dostępność
- [ ] etykiety pól, teksty alternatywne obrazów,
- [ ] kontrast tekstu,
- [ ] obsługa czytnikiem ekranu.

## Testy dla poszczególnych typów aplikacji

| Aplikacja | Na co zwrócić uwagę |
|---|---|
| **desktopowa** (WinForms/WPF) | zmiana rozmiaru okna (Anchor/Dock), skalowanie DPI, skróty klawiszowe, `AcceptButton`, okna modalne |
| **mobilna** (MAUI) | różne rozmiary ekranów, orientacja, klawiatura zasłaniająca pola, przycisk wstecz Androida, gesty, obszary dotyku min. ~48 dp, tryb offline |
| **webowa** (React) | RWD, różne przeglądarki, odświeżenie strony (stan), linki bezpośrednie do podstron, przycisk „Wstecz” przeglądarki |

## Automatyzacja testów interfejsu

### Narzędzia

| Narzędzie | Platforma | Cechy |
|---|---|---|
| **Selenium WebDriver** | web | klasyczne, wiele języków (C#, Java, Python, JS) |
| **Playwright** | web | nowoczesne, szybkie, Chrome/Firefox/WebKit, automatyczne czekanie, nagrywanie testów |
| **Cypress** | web | testy w przeglądarce, wygodny podgląd |
| **React Testing Library** | komponenty React | testy z perspektywy użytkownika (w Jest) |
| **Appium** | mobile | Android i iOS |
| **WinAppDriver / FlaUI** | desktop Windows | |

```javascript
// Playwright — test logowania
import { test, expect } from "@playwright/test";

test("pokazuje błąd przy złym haśle", async ({ page }) => {
  await page.goto("http://localhost:3000/logowanie");
  await page.getByLabel("E-mail").fill("ola@test.pl");
  await page.getByLabel("Hasło").fill("zle");
  await page.getByRole("button", { name: "Zaloguj" }).click();
  await expect(page.getByText("Nieprawidłowy e-mail lub hasło")).toBeVisible();
  await expect(page).toHaveURL(/logowanie/);
});
```

Dobre praktyki automatyzacji UI:
- wybieraj elementy **tak, jak użytkownik** (rola, etykieta, tekst) lub stabilnymi atrybutami testowymi (`data-testid`), a nie kruchymi ścieżkami CSS/XPath,
- nie używaj sztywnych opóźnień (`sleep(3000)`) — czekaj na warunek,
- testy E2E są **wolne i kruche** — automatyzuj najważniejsze ścieżki, resztę sprawdzaj testami jednostkowymi (piramida testów).

### Testy regresji wizualnej

Narzędzie robi zrzut ekranu i porównuje z wzorcem piksel po pikselu (Playwright `toHaveScreenshot()`, Percy, Chromatic). Wykrywa niezamierzone zmiany wyglądu.

## Piramida testów

```text
        /\        E2E / UI — mało, wolne, drogie
       /  \
      /----\      integracyjne — średnio
     /      \
    /--------\    jednostkowe — dużo, szybkie, tanie
```

Większość logiki sprawdza się testami jednostkowymi; testy interfejsu pokrywają kluczowe ścieżki użytkownika (logowanie, zakup, rezerwacja).

## Na egzaminie

- Testy UI: wygląd zgodny z projektem, działanie kontrolek, walidacja, komunikaty, nawigacja, responsywność.
- Testy prototypu — na makiecie/klikalnym prototypie, **przed** implementacją, tanio wykrywają problemy.
- Sprawdź różne rozdzielczości, orientacje, przeglądarki, klawiaturę (Tab).
- Automatyzacja: Selenium, Playwright, Cypress (web), Appium (mobile).
- Piramida testów: dużo jednostkowych, mniej integracyjnych, najmniej UI.

## Sprawdź się

1. Dlaczego warto testować prototyp przed napisaniem kodu?
2. Wymień pięć elementów, które sprawdzisz w ręcznym teście formularza rejestracji.
3. Jakie problemy specyficzne dla aplikacji mobilnej sprawdzisz w teście interfejsu?
4. Dlaczego w automatycznych testach UI unika się sztywnych opóźnień typu `sleep(3000)`?
5. Co oznacza piramida testów?

**Odpowiedzi:** 1. Zmiana makiety jest szybka i tania, a pozwala wcześnie wykryć niezrozumiałe ścieżki, brakujące funkcje i nieporozumienia z klientem. 2. Np. komunikaty walidacji przy błędnych danych, przycisk nieaktywny bez wymaganych pól, kolejność Tab, poprawne etykiety i teksty, wygląd na telefonie, komunikat po udanej rejestracji. 3. Np. różne rozmiary ekranu i orientacja, klawiatura zasłaniająca pola, przycisk „wstecz” Androida, rozmiar obszarów dotyku, brak sieci. 4. Spowalniają testy i są zawodne (czasem za krótkie, czasem zbędnie długie) — lepiej czekać na konkretny warunek. 5. Zasadę, że testów jednostkowych powinno być najwięcej, integracyjnych mniej, a testów interfejsu/E2E najmniej, bo są wolne i kosztowne.$t0$),
  ($t0$inf04-test-niefunkcjonalne$t0$, $t0$**W skrócie:** testy **funkcjonalne** sprawdzają, *co* system robi; **niefunkcjonalne** — *jak dobrze* to robi. Najważniejsze rodzaje: **wydajnościowe** (czas odpowiedzi przy typowym ruchu), **obciążeniowe** (zachowanie przy spodziewanym maksymalnym obciążeniu), **przeciążeniowe / stresowe** (powyżej limitów — gdzie i jak system się psuje), **użyteczności** (czy użytkownik sprawnie osiąga cel), **bezpieczeństwa** (podatności, uprawnienia), a także **dostępności**, **kompatybilności** i **niezawodności**. Każdy taki test wymaga **mierzalnego kryterium**, np. „95% żądań poniżej 500 ms przy 200 użytkownikach”.

## Przegląd

| Rodzaj | Pytanie | Przykładowe kryterium | Narzędzia |
|---|---|---|---|
| **wydajnościowe** | jak szybko działa przy normalnym ruchu? | strona ładuje się w mniej niż 2 s | Lighthouse, DevTools, JMeter |
| **obciążeniowe (load)** | czy wytrzyma spodziewany szczyt? | 500 jednoczesnych użytkowników, błędy poniżej 1% | JMeter, k6, Gatling, Locust |
| **przeciążeniowe (stress)** | co się stanie powyżej limitu, czy wróci do normy? | system nie traci danych, zwraca 503 zamiast się zawieszać | JMeter, k6 |
| **wytrzymałościowe (soak)** | czy działa stabilnie przez wiele godzin? | brak wycieków pamięci po 12 h | k6, monitoring |
| **skokowe (spike)** | nagły wzrost ruchu (np. start promocji) | | k6 |
| **skalowalności** | czy dodanie serwerów zwiększa przepustowość? | | |
| **użyteczności** | czy użytkownicy łatwo osiągają cel? | 9 na 10 osób kończy zakup bez pomocy w czasie poniżej 3 min | testy z użytkownikami, nagrania, ankiety SUS |
| **bezpieczeństwa** | czy da się obejść zabezpieczenia? | brak podatności z OWASP Top 10 | OWASP ZAP, Burp Suite, skanery zależności |
| **dostępności** | czy korzystają osoby z niepełnosprawnościami? | zgodność z WCAG 2.1 AA | Lighthouse, axe, WAVE, czytnik ekranu |
| **kompatybilności** | czy działa w różnych przeglądarkach/urządzeniach? | Chrome, Firefox, Edge, Safari; Android 10+, iOS 15+ | BrowserStack, emulatory |
| **niezawodności / odtwarzania** | czy przetrwa awarię i odtworzy dane? | odtworzenie z kopii w mniej niż 1 h | testy odtwarzania kopii |
| **instalacyjne** | czy instalacja/aktualizacja/deinstalacja działa? | | |

## Testy wydajnościowe i obciążeniowe

### Metryki

| Metryka | Znaczenie |
|---|---|
| **czas odpowiedzi** | od wysłania żądania do otrzymania odpowiedzi; podaje się percentyle **p50, p95, p99** (średnia ukrywa skrajne przypadki) |
| **przepustowość** | liczba żądań/transakcji na sekundę (RPS, TPS) |
| **współczynnik błędów** | % żądań zakończonych błędem (5xx, timeout) |
| **liczba jednoczesnych użytkowników** | |
| **zużycie zasobów** | CPU, pamięć, dysk, sieć, połączenia z bazą |

**p95 = 800 ms** oznacza, że 95% żądań obsłużono w czasie do 800 ms, a 5% trwało dłużej.

### Przebieg

1. Ustal **cel i kryteria** (wymagania niefunkcjonalne).
2. Przygotuj **środowisko** możliwie podobne do produkcyjnego i realistyczne dane.
3. Zaprojektuj **scenariusze** odzwierciedlające zachowanie użytkowników (przeglądanie, wyszukiwanie, zakup w proporcjach).
4. Zwiększaj obciążenie **stopniowo** (rampa), obserwuj metryki.
5. Znajdź **wąskie gardło** (baza, CPU, brak indeksu, zapytania N+1, brak cache).
6. Popraw i **powtórz** test.

```javascript
// k6 — prosty test obciążeniowy
import http from "k6/http";
import { check, sleep } from "k6";

export const options = {
  stages: [
    { duration: "1m", target: 100 },   // rampa do 100 wirtualnych użytkowników
    { duration: "3m", target: 100 },   // utrzymanie
    { duration: "1m", target: 0 },
  ],
  thresholds: { http_req_duration: ["p(95)<500"], http_req_failed: ["rate<0.01"] },
};

export default function () {
  const r = http.get("https://test.example.com/api/produkty");
  check(r, { "status 200": (res) => res.status === 200 });
  sleep(1);
}
```

### Wydajność frontendu

**Lighthouse** (DevTools → Lighthouse) ocenia stronę w kategoriach: Wydajność, Dostępność, Sprawdzone metody, SEO. Kluczowe wskaźniki (**Core Web Vitals**): **LCP** (wczytanie największego elementu), **INP** (reakcja na interakcję), **CLS** (przesunięcia układu). Zakładka **Sieć** pokazuje czas i rozmiar każdego zasobu, **Wydajność** — nagranie działania strony.

## Testy użyteczności

- **Testy z użytkownikami**: 5–8 osób z grupy docelowej wykonuje zadania („Zarezerwuj wizytę na piątek”), moderator obserwuje, nie podpowiada; użytkownik myśli na głos.
- **Metryki**: odsetek ukończonych zadań, czas wykonania, liczba błędów, subiektywna ocena (kwestionariusz **SUS**).
- **Ocena heurystyczna**: ekspert sprawdza interfejs według heurystyk Nielsena (widoczność stanu, spójność, zapobieganie błędom…).
- **Testy A/B**: dwie wersje interfejsu dla różnych grup, porównanie wyników (np. konwersji).
- Narzędzia: nagrania sesji, mapy cieplne kliknięć, ankiety.

Już **5 użytkowników** wykrywa większość istotnych problemów użyteczności.

## Testy bezpieczeństwa

| Rodzaj | Opis |
|---|---|
| **skanowanie podatności** | automatyczne narzędzia (OWASP ZAP, Nessus) |
| **analiza statyczna kodu** (SAST) | szukanie niebezpiecznych konstrukcji w kodzie (SonarQube, CodeQL) |
| **analiza dynamiczna** (DAST) | atakowanie działającej aplikacji |
| **skanowanie zależności** | znane luki w bibliotekach (`npm audit`, `dotnet list package --vulnerable`, Dependabot) |
| **testy penetracyjne** | etyczny haker próbuje włamać się do systemu — **tylko za pisemną zgodą właściciela** |
| **przegląd konfiguracji** | nagłówki bezpieczeństwa, HTTPS, uprawnienia, domyślne hasła |

Typowe przypadki: SQL injection w polach formularzy, XSS w komentarzach, dostęp do cudzych danych przez zmianę id w adresie (IDOR), brak limitu prób logowania, ujawnianie szczegółów błędów, przesyłanie haseł bez HTTPS.

## Testy dostępności

- obsługa wyłącznie **klawiaturą** (Tab, Enter, Esc, widoczny fokus),
- **czytnik ekranu** (NVDA, VoiceOver, TalkBack) — etykiety pól, teksty alternatywne obrazów, nagłówki,
- **kontrast** (min. 4,5 : 1 dla zwykłego tekstu),
- powiększenie do 200% bez utraty treści,
- informacja nie tylko kolorem.

## Na egzaminie

- Niefunkcjonalne = **jak** działa: wydajność, obciążenie, użyteczność, bezpieczeństwo, dostępność, kompatybilność.
- Obciążeniowe — przy spodziewanym maksimum; przeciążeniowe — **powyżej** limitu.
- Metryki: czas odpowiedzi (p95), przepustowość, błędy, zużycie zasobów.
- Narzędzia: JMeter/k6 (obciążenie), Lighthouse (wydajność strony, dostępność), OWASP ZAP (bezpieczeństwo).
- Kryterium musi być mierzalne.

## Sprawdź się

1. Czym różni się test obciążeniowy od przeciążeniowego?
2. Podaj mierzalne kryterium dla testu wydajnościowego wyszukiwarki produktów.
3. Ilu użytkowników zwykle wystarcza, by wykryć większość problemów w teście użyteczności?
4. Wymień trzy przypadki, które sprawdzisz w teście bezpieczeństwa formularza logowania.
5. Dlaczego w testach wydajności podaje się percentyl p95, a nie tylko średni czas odpowiedzi?

**Odpowiedzi:** 1. Obciążeniowy sprawdza działanie przy spodziewanym maksymalnym ruchu, przeciążeniowy — powyżej limitu, by zobaczyć, kiedy i jak system zawodzi oraz czy wraca do normy. 2. Np. „95% wyszukiwań zwraca wynik w czasie poniżej 500 ms przy 200 jednoczesnych użytkownikach, a odsetek błędów jest mniejszy niż 1%”. 3. Ok. 5 osób. 4. Np. SQL injection w polu loginu, brak limitu prób (zgadywanie haseł), transmisja bez HTTPS, komunikat zdradzający istnienie konta. 5. Średnia ukrywa wolne odpowiedzi; p95 pokazuje, ile czekają użytkownicy w najgorszych typowych przypadkach.$t0$),
  ($t0$inf04-test-optymalizacja$t0$, $t0$**W skrócie:** **optymalizacja** to poprawa kodu pod względem **szybkości**, **zużycia pamięci**, **rozmiaru** lub **czytelności** bez zmiany jego działania. Kolejność jest zawsze ta sama: **najpierw poprawność, potem pomiar, potem optymalizacja** — „przedwczesna optymalizacja jest źródłem wszelkiego zła” (D. Knuth). Największe zyski daje zwykle **lepszy algorytm i struktura danych** (np. `HashSet` zamiast przeszukiwania listy, O(n log n) zamiast O(n²)), potem ograniczenie pracy w pętlach, operacji wejścia/wyjścia i zapytań do bazy. **Refaktoryzacja** poprawia strukturę kodu, a **testy** pilnują, by nic się przy tym nie zepsuło.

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

**Odpowiedzi:** 1. Bo intuicja często myli się co do miejsca problemu; pomiar pokazuje rzeczywiste wąskie gardło i pozwala potwierdzić efekt zmiany. 2. Zamienić listę B na `HashSet` — sprawdzanie zawierania spadnie z O(n) do O(1), całość z O(n·m) do O(n + m). 3. `string` jest niezmienny — każde `+=` tworzy nowy napis i kopiuje dotychczasowy (O(n²)); należy użyć `StringBuilder`. 4. Najpierw pobiera się listę, a potem dla każdego elementu wysyła osobne zapytanie (N dodatkowych zapytań); rozwiązaniem jest jedno zapytanie z `JOIN`/`Include`. 5. Zmiana struktury kodu bez zmiany jego zachowania, dla czytelności i łatwiejszego utrzymania; zabezpieczają ją testy automatyczne uruchamiane przed i po zmianie.$t0$),
  ($t0$inf04-test-raporty$t0$, $t0$**W skrócie:** wykryty błąd (defekt) zgłasza się w **systemie śledzenia błędów** — np. **Jira**, **Bugzilla**, GitHub Issues, Azure DevOps, Redmine, Mantis. Dobre zgłoszenie pozwala programiście **odtworzyć** błąd bez dopytywania: ma zwięzły **tytuł**, **kroki reprodukcji**, **oczekiwany i rzeczywisty wynik**, **środowisko** (wersja aplikacji, system, przeglądarka), **ważność (severity)** i **priorytet**, a także zrzuty ekranu lub logi. Błąd przechodzi przez **cykl życia**: nowy → przypisany → w trakcie → naprawiony → zweryfikowany → zamknięty (lub odrzucony / ponownie otwarty).

## Elementy zgłoszenia błędu

| Pole | Opis | Przykład |
|---|---|---|
| **ID** | nadawany automatycznie | SKLEP-142, Bug 1873 |
| **Tytuł** | krótko: *co*, *gdzie*, *kiedy* | „Koszyk: suma nie uwzględnia kodu rabatowego po zmianie ilości” |
| **Opis** | kontekst, jeśli potrzebny | |
| **Kroki reprodukcji** | ponumerowane, od czystego stanu | 1. Zaloguj się jako klient. 2. Dodaj produkt A (100 zł). 3. Wpisz kod RABAT10. 4. Zmień ilość na 2. |
| **Oczekiwany wynik** | co powinno się stać (zgodnie z wymaganiami) | Suma: 180 zł |
| **Rzeczywisty wynik** | co się stało | Suma: 200 zł, rabat znika |
| **Środowisko** | wersja aplikacji, system, przeglądarka/urządzenie, środowisko (test/staging) | v1.4.2, Windows 11, Chrome 125, staging |
| **Ważność (severity)** | wpływ na system | poważny |
| **Priorytet (priority)** | pilność naprawy | wysoki |
| **Załączniki** | zrzut ekranu, nagranie, logi, plik z danymi | `koszyk.png`, log z konsoli |
| **Powtarzalność** | zawsze / czasami / raz | zawsze |
| **Komponent, wersja** | moduł, w którym wystąpił; wersja, w której wykryto | Koszyk |
| **Zgłaszający, przypisany** | kto znalazł, kto naprawia | |

### Dobre i złe zgłoszenie

| Źle | Dobrze |
|---|---|
| „Nie działa logowanie!!!” | „Logowanie: błąd 500 przy haśle zawierającym znak `&`” |
| „coś się psuje w koszyku” | kroki 1–4, oczekiwane 180 zł, rzeczywiste 200 zł |
| brak informacji o przeglądarce | Chrome 125, Windows 11, wersja 1.4.2 |
| kilka błędów w jednym zgłoszeniu | **jeden błąd = jedno zgłoszenie** |
| opinia („brzydki przycisk”) | odwołanie do wymagania lub makiety |

Przed zgłoszeniem: sprawdź, czy błąd **nie został już zgłoszony** (duplikaty), i czy da się go **odtworzyć**.

## Ważność a priorytet

| Ważność (severity) — *jak poważny skutek* | Przykład |
|---|---|
| **krytyczna (blocker/critical)** | awaria systemu, utrata danych, brak możliwości zalogowania, luka bezpieczeństwa |
| **poważna (major)** | ważna funkcja nie działa, brak obejścia |
| **średnia (minor)** | funkcja działa częściowo, jest obejście |
| **niska (trivial)** | literówka, drobny problem wyglądu |

**Priorytet** — *jak szybko naprawić* — ustala zwykle kierownik projektu/Product Owner. Nie zawsze zgadza się z ważnością:
- literówka w **nazwie firmy na stronie głównej** — niska ważność, **wysoki priorytet**,
- awaria rzadko używanego raportu dla jednego użytkownika — wysoka ważność, niższy priorytet.

## Cykl życia błędu

```text
Nowy → Przypisany → W trakcie naprawy → Naprawiony → Do weryfikacji → Zamknięty
  │                                                        │
  ├─→ Odrzucony (nie jest błędem / zgodne z wymaganiami)   └─→ Ponownie otwarty (poprawka nie działa)
  ├─→ Duplikat
  ├─→ Nie da się odtworzyć
  └─→ Odroczony (naprawa w późniejszej wersji)
```

Po naprawie **tester weryfikuje** poprawkę (test potwierdzający) i wykonuje **testy regresyjne** w okolicy zmiany.

## Jira

- typ zgłoszenia **Bug** (obok Story, Task, Epic),
- pola: Summary (tytuł), Description (z szablonem kroków), Priority, Severity (pole własne), Environment, Affects Version, Fix Version, Component, Assignee, Labels, załączniki,
- **workflow** — konfigurowalne statusy (To Do → In Progress → In Review → Done),
- tablice Scrum/Kanban, **filtry JQL** (`project = SKLEP AND type = Bug AND status != Done ORDER BY priority DESC`),
- powiązanie z commitami i pull requestami (klucz `SKLEP-142` w opisie commita),
- **dashboardy**: liczba otwartych błędów, czas naprawy.

## Bugzilla

Darmowy, otwartoźródłowy system (Mozilla). Zgłoszenie (*bug*) ma: Product, Component, Version, Platform, OS, **Severity**, **Priority** (P1–P5), Status (UNCONFIRMED → CONFIRMED → IN_PROGRESS → RESOLVED → VERIFIED), **Resolution** (FIXED, INVALID, WONTFIX, DUPLICATE, WORKSFORME), komentarze i załączniki, zaawansowane wyszukiwanie i raporty.

## Inne narzędzia

| Narzędzie | Cechy |
|---|---|
| **GitHub Issues** | zintegrowane z repozytorium, etykiety, szablony zgłoszeń, zamykanie przez commit `Fixes #12` |
| **GitLab Issues** | podobnie, z tablicami |
| **Azure DevOps Boards** | środowisko Microsoft, powiązanie z Azure Pipelines |
| **Redmine, MantisBT, YouTrack** | samodzielnie hostowane lub chmurowe |
| **TestRail, Xray, Zephyr** | zarządzanie przypadkami i wynikami testów, powiązanie z błędami |
| **Sentry, Crashlytics** | automatyczne raporty awarii z działającej aplikacji |

## Raport z testów

Po cyklu testów przygotowuje się **raport podsumowujący**:

| Sekcja | Zawartość |
|---|---|
| zakres | co testowano, wersja, środowisko, okres |
| statystyki | liczba przypadków: wykonane / zaliczone / niezaliczone / zablokowane |
| błędy | liczba znalezionych, według ważności; otwarte krytyczne |
| pokrycie | wymagania pokryte testami |
| ryzyka | co nie zostało przetestowane i dlaczego |
| rekomendacja | czy wersja nadaje się do wydania (spełnione kryteria zakończenia) |

Przykład: „Wykonano 120 z 125 przypadków (96%), zaliczono 112. Znaleziono 14 błędów (1 krytyczny — naprawiony i zweryfikowany, 3 poważne — 2 naprawione). Rekomendacja: wydanie po naprawie SKLEP-151.”

## Na egzaminie

- Zgłoszenie: **tytuł, kroki reprodukcji, oczekiwany i rzeczywisty wynik, środowisko, ważność, priorytet, załączniki**.
- Jeden błąd = jedno zgłoszenie; najpierw szukaj duplikatów.
- Ważność = skutek, priorytet = pilność — mogą się różnić.
- Cykl życia: nowy → przypisany → naprawiony → zweryfikowany → zamknięty (lub odrzucony, ponownie otwarty).
- Narzędzia: **Jira**, **Bugzilla**, GitHub Issues, Azure DevOps.

## Sprawdź się

1. Wymień pięć elementów dobrego zgłoszenia błędu.
2. Podaj przykład błędu o niskiej ważności, ale wysokim priorytecie.
3. Co oznacza status „ponownie otwarty”?
4. Popraw zgłoszenie „Formularz kontaktowy nie działa”.
5. Czym różni się zgłoszenie błędu od raportu z testów?

**Odpowiedzi:** 1. Np. tytuł, kroki reprodukcji, oczekiwany wynik, rzeczywisty wynik, środowisko (oraz ważność, priorytet, zrzut ekranu). 2. Np. literówka w nazwie firmy lub cenie na stronie głównej. 3. Że poprawka nie usunęła błędu (lub błąd wrócił) i zgłoszenie wraca do naprawy. 4. Np. „Kontakt: po kliknięciu »Wyślij« z poprawnymi danymi pojawia się błąd 500” + kroki (otwórz /kontakt, wpisz dane, kliknij Wyślij), oczekiwany wynik (komunikat „Wysłano”), rzeczywisty (błąd 500), środowisko (wersja, przeglądarka), zrzut ekranu. 5. Zgłoszenie opisuje jeden konkretny defekt; raport podsumowuje cały cykl testów (statystyki, błędy, ryzyka, rekomendację).$t0$),
  ($t0$inf04-test-scenariusze$t0$, $t0$**W skrócie:** **scenariusz testowy** opisuje, *co* sprawdzamy (np. „logowanie użytkownika”), a **przypadek testowy (test case)** — *jak dokładnie*: warunki wstępne, kroki, dane wejściowe i **oczekiwany wynik**. Przypadki projektuje się technikami: **klasy równoważności**, **wartości brzegowe**, **tablice decyzyjne**, **przejścia stanów**. Testy planuje się w **planie testów** (zakres, podejście, środowisko, kryteria zakończenia), a wyniki zapisuje — każdy przypadek dostaje status: zaliczony, niezaliczony, zablokowany, nieuruchomiony.

## Pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **plan testów** | dokument: co, jak, kiedy, kto i w jakim środowisku testuje; kryteria wejścia i zakończenia |
| **scenariusz testowy** | ogólna funkcja lub ścieżka do sprawdzenia („złożenie zamówienia”) |
| **przypadek testowy** | konkretny test z krokami, danymi i oczekiwanym wynikiem |
| **zestaw testów (test suite)** | grupa przypadków (np. wszystkie testy logowania) |
| **dane testowe** | wartości używane w testach |
| **oczekiwany / rzeczywisty wynik** | co powinno się stać / co się stało |
| **defekt (błąd)** | różnica między oczekiwanym a rzeczywistym wynikiem |

## Szablon przypadku testowego

| Pole | Przykład |
|---|---|
| **ID** | TC-LOG-03 |
| **Tytuł** | Logowanie z błędnym hasłem |
| **Priorytet** | wysoki |
| **Warunki wstępne** | istnieje konto ola@test.pl z hasłem `Tajne123!`; użytkownik niezalogowany |
| **Kroki** | 1. Otwórz stronę logowania. 2. Wpisz e-mail ola@test.pl. 3. Wpisz hasło `zle`. 4. Kliknij „Zaloguj”. |
| **Dane testowe** | e-mail: ola@test.pl, hasło: zle |
| **Oczekiwany wynik** | komunikat „Nieprawidłowy e-mail lub hasło”, użytkownik pozostaje na stronie logowania, pole hasła wyczyszczone |
| **Rzeczywisty wynik** | (wypełnia tester) |
| **Status** | zaliczony / niezaliczony / zablokowany |
| **Środowisko** | Chrome 125, Windows 11, wersja aplikacji 1.3.0 |

Kroki muszą być **jednoznaczne i powtarzalne** — inna osoba wykonująca test ma uzyskać ten sam wynik. Oczekiwany wynik musi być **sprawdzalny** („pojawia się komunikat X”, a nie „działa poprawnie”).

## Techniki projektowania przypadków testowych

### Klasy równoważności

Dzielimy dane wejściowe na grupy, które program powinien traktować **tak samo**, i testujemy po jednym przedstawicielu z każdej.

Pole „wiek” (dozwolone 18–65):

| Klasa | Przykład | Oczekiwany wynik |
|---|---|---|
| poprawna 18–65 | 30 | akceptacja |
| za mała (poniżej 18) | 10 | błąd „Wiek 18–65” |
| za duża (powyżej 65) | 80 | błąd |
| niebędąca liczbą | „abc” | błąd „Podaj liczbę” |
| pusta | (puste) | błąd „Pole wymagane” |

### Wartości brzegowe

Błędy najczęściej kryją się **na granicach** przedziałów (`<` zamiast `<=`). Testujemy wartość graniczną i jej sąsiadów:

| Wartości | Oczekiwanie |
|---|---|
| 17 | odrzucona |
| **18** | **przyjęta** |
| 19 | przyjęta |
| 64 | przyjęta |
| **65** | **przyjęta** |
| 66 | odrzucona |

Inne granice: pusta lista, jeden element, maksymalna długość napisu (np. 50 i 51 znaków), 0, liczby ujemne, data 29 lutego.

### Tablica decyzyjna

Gdy wynik zależy od **kombinacji warunków**:

| Warunek / reguła | R1 | R2 | R3 | R4 |
|---|---|---|---|---|
| klient ma kartę stałego klienta | T | T | N | N |
| zamówienie powyżej 200 zł | T | N | T | N |
| **rabat** | **15%** | **10%** | **5%** | **0%** |

Każda kolumna = jeden przypadek testowy.

### Przejścia stanów

Dla obiektów zmieniających stan (zamówienie: nowe → opłacone → wysłane → dostarczone; anulowanie możliwe tylko przed wysłaniem). Testujemy **dozwolone** przejścia i próby **niedozwolonych** (np. anulowanie wysłanego zamówienia — oczekiwany błąd).

### Inne

- **zgadywanie błędów** — oparte na doświadczeniu (puste pola, spacje na początku, polskie znaki, bardzo długi tekst, podwójne kliknięcie, brak sieci),
- **testy eksploracyjne** — swobodne badanie aplikacji z celem i ograniczonym czasem, z notowaniem obserwacji,
- **przypadki użycia** — testowanie ścieżki głównej i ścieżek alternatywnych z opisu wymagań.

## Ścieżki pozytywne i negatywne

| Ścieżka pozytywna (happy path) | Ścieżki negatywne |
|---|---|
| poprawne dane, oczekiwany przebieg | błędne dane, brak danych, przekroczone limity, brak uprawnień, brak sieci |
| sprawdza, że funkcja **działa** | sprawdza, że system **poprawnie odmawia** i wyświetla zrozumiały komunikat |

Dobry zestaw zawiera obie — wiele błędów ujawnia się dopiero przy danych niepoprawnych.

## Przykład — scenariusz „Dodanie produktu do koszyka”

| ID | Przypadek | Dane | Oczekiwany wynik |
|---|---|---|---|
| TC-K-01 | dodanie dostępnego produktu | ilość 1 | licznik koszyka 1, suma = cena |
| TC-K-02 | ponowne dodanie tego samego | ilość 1 | jedna pozycja, ilość 2 |
| TC-K-03 | ilość 0 | 0 | komunikat o błędzie, koszyk bez zmian |
| TC-K-04 | ilość większa niż stan magazynu (5) | 6 | komunikat „Dostępnych 5 szt.” |
| TC-K-05 | ilość równa stanowi | 5 | dodano 5 szt. |
| TC-K-06 | produkt niedostępny | — | przycisk „Dodaj” nieaktywny |
| TC-K-07 | odświeżenie strony | — | zawartość koszyka zachowana |

## Poziomy i rodzaje testów

| Poziom | Co sprawdza | Kto |
|---|---|---|
| **jednostkowe** | pojedyncze funkcje i klasy | programista (xUnit, Jest) |
| **integracyjne** | współpracę modułów (API + baza) | programista / tester |
| **systemowe** | cały system względem wymagań | tester |
| **akceptacyjne** (UAT) | czy system spełnia oczekiwania klienta | klient / użytkownicy |

| Rodzaj | Opis |
|---|---|
| **funkcjonalne** | *co* system robi — zgodność z wymaganiami |
| **niefunkcjonalne** | *jak* działa — wydajność, bezpieczeństwo, użyteczność |
| **regresyjne** | czy zmiana nie zepsuła tego, co działało |
| **dymne (smoke)** | szybkie sprawdzenie najważniejszych funkcji po wdrożeniu |
| **czarnej skrzynki** | bez znajomości kodu — wejście i wyjście |
| **białej skrzynki** | na podstawie kodu — pokrycie instrukcji i gałęzi |

## Na egzaminie

- Przypadek testowy: **ID, warunki wstępne, kroki, dane, oczekiwany wynik**, status.
- Klasy równoważności — po jednym przedstawicielu z grupy; wartości brzegowe — granica i sąsiedzi.
- Testuj ścieżki **pozytywne i negatywne**.
- Poziomy: jednostkowe → integracyjne → systemowe → akceptacyjne.
- Oczekiwany wynik musi być konkretny i sprawdzalny.

## Sprawdź się

1. Pole przyjmuje liczby od 1 do 100. Podaj wartości brzegowe do przetestowania.
2. Wymień klasy równoważności dla pola „kod pocztowy” w formacie `00-000`.
3. Co jest nie tak z oczekiwanym wynikiem „aplikacja działa poprawnie”?
4. Czym różni się scenariusz testowy od przypadku testowego?
5. Jaki rodzaj testów wykonasz po poprawce błędu, by upewnić się, że nic innego się nie zepsuło?

**Odpowiedzi:** 1. 0, 1, 2 oraz 99, 100, 101. 2. Np. poprawny kod (31-042), zły format (31042, 3-1042), litery (ab-cde), za krótki/za długi, puste pole. 3. Jest niesprawdzalny — trzeba opisać konkretny efekt (komunikat, zmiana na ekranie, zapis w bazie). 4. Scenariusz opisuje ogólnie, co sprawdzamy (funkcję, ścieżkę), przypadek testowy — konkretne kroki, dane i oczekiwany wynik. 5. Testy regresyjne.$t0$),
  ($t0$inf04-test-srodowisko$t0$, $t0$**W skrócie:** **środowisko testowe** to sprzęt, system operacyjny, oprogramowanie, konfiguracja, sieć i **dane testowe**, w których wykonuje się testy. Powinno być **odizolowane od produkcji** (testy nie mogą psuć prawdziwych danych ani wysyłać e-maili do klientów), **powtarzalne** (każdy tester i serwer CI ma to samo) i **możliwie podobne do produkcji**. Typowe środowiska: **deweloperskie → testowe (QA) → przedprodukcyjne (staging) → produkcyjne**. Narzędzia: maszyny wirtualne, **kontenery Docker**, emulatory urządzeń, bazy z danymi testowymi, zmienne środowiskowe i osobne pliki konfiguracji.

## Elementy środowiska testowego

| Element | Przykład |
|---|---|
| **sprzęt** | komputer, serwer, telefon testowy, tablet |
| **system operacyjny** | Windows 11, Ubuntu 24.04, Android 13 (API 33), iOS 17 |
| **środowisko uruchomieniowe** | .NET 8 Runtime, Node.js 20, JRE 21 |
| **serwer aplikacji / WWW** | Kestrel, IIS, nginx, Apache |
| **baza danych** | MySQL/SQL Server w wersji zgodnej z produkcją, z danymi testowymi |
| **przeglądarki** | Chrome, Firefox, Edge, Safari — konkretne wersje |
| **emulatory / symulatory** | Android Emulator, symulator iOS |
| **usługi zewnętrzne** | **piaskownice** (sandbox) bramek płatności, testowy serwer pocztowy, atrapy API |
| **narzędzia testowe** | frameworki testów, Postman, JMeter/k6, Playwright |
| **konfiguracja** | adresy, porty, łańcuchy połączeń, flagi funkcji |
| **dane testowe** | konta użytkowników z różnymi rolami, produkty, przypadki brzegowe |

## Środowiska w cyklu wytwarzania

| Środowisko | Kto i po co | Dane |
|---|---|---|
| **deweloperskie** (dev, lokalne) | programista — pisanie i testy jednostkowe | dowolne, lokalne |
| **testowe** (test, QA) | testerzy — testy funkcjonalne, integracyjne, regresyjne | testowe, często resetowane |
| **przedprodukcyjne** (staging, pre-prod) | ostatnia weryfikacja przed wdrożeniem, testy akceptacyjne, wydajnościowe | zbliżone do produkcyjnych (zanonimizowane) |
| **produkcyjne** (prod) | prawdziwi użytkownicy | prawdziwe |

Zasada: **nie testuje się na produkcji** (poza ostrożnymi testami dymnymi po wdrożeniu i monitorowaniem).

## Przygotowanie środowiska — krok po kroku

1. **Ustal wymagania** na podstawie planu testów: systemy, wersje, urządzenia, przeglądarki, dane.
2. **Zainstaluj i skonfiguruj** oprogramowanie w wersjach zgodnych z produkcją (lub zapisanych w dokumentacji).
3. **Przygotuj bazę danych**: schemat (migracje), **dane testowe** (skrypt *seed*), konta testowe dla każdej roli.
4. **Odizoluj usługi zewnętrzne**: tryb sandbox płatności, przechwytywanie poczty (np. MailHog/Mailpit), atrapy API.
5. **Skonfiguruj aplikację** dla środowiska testowego (osobny `appsettings.Testing.json`, `.env.test`).
6. **Zweryfikuj** środowisko testem dymnym (aplikacja startuje, logowanie działa, połączenie z bazą jest).
7. **Udokumentuj** konfigurację, żeby dało się ją odtworzyć.
8. Zapewnij możliwość **resetu** do stanu początkowego przed kolejnym cyklem testów.

## Konfiguracja zależna od środowiska

### .NET

```text
appsettings.json                 — wspólne ustawienia
appsettings.Development.json     — nadpisania dla Development
appsettings.Testing.json         — dla środowiska testowego
appsettings.Production.json      — dla produkcji
```

Wybór przez zmienną środowiskową **`ASPNETCORE_ENVIRONMENT`** (lub `DOTNET_ENVIRONMENT`): `Development`, `Testing`, `Staging`, `Production`.

```csharp
if (app.Environment.IsDevelopment())
    app.UseDeveloperExceptionPage();          // szczegóły błędów tylko poza produkcją
```

### JavaScript / React

```text
.env                 — domyślne
.env.development     — npm run dev / npm start
.env.test            — npm test
.env.production      — npm run build
```

```text
VITE_API_URL=http://localhost:5080        # Vite: zmienne z prefiksem VITE_
REACT_APP_API_URL=http://localhost:5080   # Create React App: prefiks REACT_APP_
```

Pliki `.env` z prawdziwymi sekretami **nie trafiają do repozytorium** (`.gitignore`); w repozytorium jest `.env.example` z opisem zmiennych.

## Dane testowe

- **syntetyczne** — wygenerowane (np. biblioteka Bogus w C#, Faker w JS): „Jan Testowy”, `test1@example.com`,
- **zanonimizowane kopie produkcji** — realistyczne, ale bez danych osobowych (**RODO** — nie wolno używać prawdziwych danych klientów bez podstawy prawnej),
- muszą obejmować przypadki **brzegowe**: puste wartości, bardzo długie teksty, polskie znaki, daty graniczne, duże ilości (stronicowanie),
- konta testowe dla każdej **roli** (gość, użytkownik, administrator),
- **odtwarzalne** — skrypt tworzący dane od zera.

```sql
-- seed.sql — dane testowe
INSERT INTO uzytkownicy (email, haslo_hash, rola) VALUES
  ('admin@test.local', '<hash>', 'admin'),
  ('uczen@test.local', '<hash>', 'uczen');
INSERT INTO produkty (nazwa, cena, stan) VALUES
  ('Produkt zwykły', 49.99, 10),
  ('Produkt niedostępny', 19.99, 0),
  ('Produkt z bardzo długą nazwą, która sprawdza zawijanie tekstu w interfejsie', 5.00, 3);
```

## Wirtualizacja i kontenery

| Rozwiązanie | Opis | Zastosowanie |
|---|---|---|
| **maszyna wirtualna** (Hyper-V, VirtualBox, VMware) | pełny system operacyjny w wirtualnym sprzęcie | testy na innych systemach, izolowane środowiska |
| **kontener Docker** | lekka izolacja aplikacji z zależnościami, współdzielone jądro systemu | baza danych, API, całe środowisko jednym poleceniem |
| **emulator / symulator** | wirtualne urządzenie mobilne | testy MAUI/Android/iOS |
| **chmura** | środowiska tworzone na żądanie | staging, testy obciążeniowe |

```yaml
# docker-compose.yml — baza i API do testów
services:
  db:
    image: mysql:8.0
    environment:
      MYSQL_DATABASE: sklep_test
      MYSQL_ROOT_PASSWORD: test_haslo_tylko_lokalnie
    ports: ["3307:3306"]
  api:
    build: ./api
    environment:
      ASPNETCORE_ENVIRONMENT: Testing
      ConnectionStrings__Sklep: "Server=db;Database=sklep_test;User=root;Password=test_haslo_tylko_lokalnie"
    depends_on: [db]
    ports: ["5080:8080"]
```

`docker compose up -d` — całe środowisko gotowe; `docker compose down -v` — usunięcie razem z danymi. Każdy członek zespołu i serwer CI ma identyczne środowisko („u mnie działa” przestaje być problemem).

## Urządzenia i przeglądarki — macierz testów

| | Chrome | Firefox | Edge | Safari |
|---|---|---|---|---|
| Windows 11 | ✔ | ✔ | ✔ | — |
| macOS | ✔ | | | ✔ |
| Android 13 | ✔ | | | — |
| iOS 17 | | | | ✔ |

Nie trzeba testować wszystkich kombinacji — wybiera się te używane przez grupę docelową (statystyki odwiedzin) i najbardziej ryzykowne. Usługi chmurowe (BrowserStack, LambdaTest) udostępniają wiele prawdziwych urządzeń.

## Na egzaminie

- Środowisko testowe = sprzęt, system, oprogramowanie, konfiguracja, sieć i **dane testowe**.
- Odizolowane od produkcji, powtarzalne, zbliżone do produkcji.
- Środowiska: dev → test/QA → staging → produkcja.
- Konfiguracja przez zmienne środowiskowe i osobne pliki (`appsettings.Testing.json`, `.env.test`).
- Dane testowe syntetyczne lub zanonimizowane (RODO), z przypadkami brzegowymi; Docker/VM/emulatory.

## Sprawdź się

1. Dlaczego środowisko testowe powinno być odizolowane od produkcyjnego?
2. Jak w ASP.NET Core aplikacja rozpoznaje, w jakim środowisku działa?
3. Czy do testów można skopiować bazę produkcyjną z danymi klientów? Uzasadnij.
4. Do czego w testach przydaje się Docker?
5. Jak przetestować płatności, nie obciążając prawdziwych kart?

**Odpowiedzi:** 1. Żeby testy nie zmieniały ani nie niszczyły prawdziwych danych, nie wysyłały wiadomości do klientów i nie wpływały na działanie systemu dla użytkowników. 2. Po zmiennej środowiskowej `ASPNETCORE_ENVIRONMENT` (np. Development, Testing, Production) i odpowiadającym jej pliku `appsettings.{Środowisko}.json`. 3. Nie bez anonimizacji — dane osobowe chroni RODO; używa się danych syntetycznych lub zanonimizowanych. 4. Do szybkiego, powtarzalnego uruchomienia identycznego środowiska (baza, API, usługi) na każdym komputerze i w CI. 5. Użyć trybu testowego (sandbox) bramki płatniczej z testowymi danymi kart.$t0$),
  ($t0$inf04-testy-jest$t0$, $t0$**W skrócie:** **test jednostkowy** sprawdza automatycznie najmniejszy fragment kodu — zwykle jedną funkcję — dla wybranych danych wejściowych: czy wynik jest równy oczekiwanemu. **Jest** to najpopularniejszy framework testów JavaScriptu (wbudowany w Create React App). Testy grupuje się w **`describe`**, pojedynczy przypadek opisuje **`it`** (lub `test`), a oczekiwanie wyraża **`expect(wynik).toBe(oczekiwane)`** z odpowiednim **matcherem**. Testy uruchamia **`npm test`** (lub `npx jest`), a pliki nazywa się `*.test.js`.

## Instalacja i uruchomienie

```bash
npm install --save-dev jest          # w projektach bez CRA
npx jest                             # uruchomienie wszystkich testów
npx jest --watch                     # tryb obserwacji — ponowne uruchamianie po zmianach
npx jest --coverage                  # raport pokrycia kodu testami
npm test                             # w CRA (Jest skonfigurowany); w Vite — zwykle Vitest (ta sama składnia)
```

```json
// package.json
{ "scripts": { "test": "jest" } }
```

Jest wyszukuje pliki `*.test.js`, `*.spec.js` i pliki w katalogu `__tests__`.

## Pierwszy test

```javascript
// matematyka.js
function dodaj(a, b) {
  return a + b;
}
function silnia(n) {
  if (n < 0) throw new Error("Silnia liczby ujemnej");
  return n <= 1 ? 1 : n * silnia(n - 1);
}
module.exports = { dodaj, silnia };      // lub: export { dodaj, silnia };
```

```javascript
// matematyka.test.js
const { dodaj, silnia } = require("./matematyka");

describe("dodaj", () => {
  it("dodaje dwie liczby dodatnie", () => {
    expect(dodaj(2, 3)).toBe(5);
  });

  it("radzi sobie z liczbami ujemnymi", () => {
    expect(dodaj(-4, 1)).toBe(-3);
  });
});

describe("silnia", () => {
  test("0! = 1", () => {
    expect(silnia(0)).toBe(1);
  });

  test("5! = 120", () => {
    expect(silnia(5)).toBe(120);
  });

  test("rzuca błąd dla liczby ujemnej", () => {
    expect(() => silnia(-1)).toThrow("Silnia liczby ujemnej");
  });
});
```

Wynik w konsoli:

```text
PASS  ./matematyka.test.js
  dodaj
    ✓ dodaje dwie liczby dodatnie (2 ms)
    ✓ radzi sobie z liczbami ujemnymi
  silnia
    ✓ 0! = 1
    ✓ 5! = 120
    ✓ rzuca błąd dla liczby ujemnej (1 ms)

Tests: 5 passed, 5 total
```

| Element | Rola |
|---|---|
| `describe(nazwa, fn)` | **grupa** testów (np. dla jednej funkcji lub modułu), można zagnieżdżać |
| `it(nazwa, fn)` / `test(nazwa, fn)` | **jeden przypadek testowy** (to synonimy) |
| `expect(wartosc)` | rozpoczyna asercję |
| matcher (`toBe`, `toEqual`…) | określa oczekiwanie |

Nazwy testów piszemy tak, by czytane razem tworzyły zdanie opisujące zachowanie: „dodaj — dodaje dwie liczby dodatnie”.

## Najważniejsze matchery

| Matcher | Sprawdza | Przykład |
|---|---|---|
| `toBe(x)` | równość ścisła (`Object.is`) — liczby, napisy, logiczne | `expect(2 + 2).toBe(4)` |
| `toEqual(obj)` | **głęboka** równość obiektów i tablic | `expect([1, 2]).toEqual([1, 2])` |
| `toStrictEqual` | jak `toEqual`, ale ściślej (pola `undefined`, typy) | |
| `toBeCloseTo(x, cyfry)` | liczby zmiennoprzecinkowe | `expect(0.1 + 0.2).toBeCloseTo(0.3)` |
| `toBeTruthy()` / `toBeFalsy()` | prawdziwość | |
| `toBeNull()`, `toBeUndefined()`, `toBeDefined()` | | |
| `toBeGreaterThan(x)`, `toBeLessThanOrEqual(x)` | porównania | |
| `toContain(el)` | element w tablicy / fragment w napisie | `expect(["a", "b"]).toContain("a")` |
| `toHaveLength(n)` | długość | `expect("abc").toHaveLength(3)` |
| `toMatch(/regex/)` | napis pasuje do wyrażenia | `expect(email).toMatch(/@/)` |
| `toHaveProperty("klucz", wartosc)` | właściwość obiektu | |
| `toThrow(komunikat?)` | funkcja rzuca wyjątek — **przekaż funkcję**, nie wynik | `expect(() => f()).toThrow()` |
| `.not` | zaprzeczenie | `expect(x).not.toBe(0)` |

Pułapka: `expect([1, 2]).toBe([1, 2])` **nie przejdzie** — to dwa różne obiekty; dla tablic i obiektów `toEqual`.

## Wzorzec AAA

```javascript
it("dodaje produkt do pustego koszyka", () => {
  // Arrange — przygotowanie
  const koszyk = new Koszyk();
  // Act — działanie
  koszyk.dodaj({ id: 1, cena: 10 }, 2);
  // Assert — sprawdzenie
  expect(koszyk.suma()).toBe(20);
  expect(koszyk.liczbaPozycji()).toBe(1);
});
```

Dobry test: **szybki**, **niezależny** od innych, **powtarzalny**, sprawdza **jedną rzecz**, ma czytelną nazwę (zasady **FIRST**: Fast, Independent, Repeatable, Self-validating, Timely).

## Przygotowanie i sprzątanie

```javascript
let koszyk;
beforeEach(() => { koszyk = new Koszyk(); });   // przed KAŻDYM testem — świeży obiekt
afterEach(() => { /* sprzątanie */ });
beforeAll(() => { /* raz przed wszystkimi, np. połączenie */ });
afterAll(() => { /* raz po wszystkich */ });
```

## Testy parametryzowane

```javascript
test.each([
  [0, 1],
  [1, 1],
  [5, 120],
  [10, 3628800],
])("silnia(%i) = %i", (n, oczekiwane) => {
  expect(silnia(n)).toBe(oczekiwane);
});
```

## Kod asynchroniczny

```javascript
test("pobiera użytkownika", async () => {
  const u = await pobierzUzytkownika(1);
  expect(u).toHaveProperty("name");
});

test("odrzuca dla złego id", async () => {
  await expect(pobierzUzytkownika(-1)).rejects.toThrow();
});
```

## Atrapy (mock)

Testy jednostkowe nie powinny łączyć się z prawdziwym serwerem — zależności zastępuje się **atrapami**:

```javascript
const zapisz = jest.fn();                       // funkcja-atrapa
przetworz([1, 2], zapisz);
expect(zapisz).toHaveBeenCalledTimes(2);
expect(zapisz).toHaveBeenCalledWith(1);

global.fetch = jest.fn(() =>
  Promise.resolve({ ok: true, json: () => Promise.resolve({ id: 1, name: "Ola" }) })
);
```

## Testowanie komponentów React

Z biblioteką **React Testing Library** (w CRA dołączona):

```javascript
import { render, screen, fireEvent } from "@testing-library/react";
import Licznik from "./Licznik";

test("zwiększa licznik po kliknięciu", () => {
  render(<Licznik />);
  fireEvent.click(screen.getByText("+1"));
  expect(screen.getByText("Kliknięto 1 razy")).toBeInTheDocument();
});
```

Testuje się to, co **widzi i robi użytkownik** (tekst, przyciski), a nie szczegóły implementacji.

## Pokrycie kodu (coverage)

`npx jest --coverage` pokazuje, jaki procent **instrukcji, gałęzi, funkcji i linii** wykonał się w testach. Wysokie pokrycie nie gwarantuje braku błędów, ale niskie pokazuje nieprzetestowane miejsca.

## TDD — Test-Driven Development

1. **Czerwony** — napisz test dla nowej funkcji (nie przechodzi).
2. **Zielony** — napisz najprostszy kod, żeby test przeszedł.
3. **Refaktoryzacja** — popraw kod, testy nadal przechodzą.

## Na egzaminie

- `describe` — grupa, `it`/`test` — przypadek, `expect(...).toBe(...)` — asercja.
- `toBe` dla wartości prostych, `toEqual` dla obiektów i tablic, `toBeCloseTo` dla ułamków.
- Wyjątek: `expect(() => f()).toThrow()`.
- Pliki `nazwa.test.js`, uruchomienie `npm test` / `npx jest`.
- Testy obejmują przypadki typowe, **brzegowe** (0, pusta tablica) i błędne dane.

## Sprawdź się

1. Czym różni się `describe` od `it`?
2. Dlaczego `expect({a: 1}).toBe({a: 1})` nie przechodzi i jakiego matchera użyć?
3. Napisz test sprawdzający, że `czyParzysta(4)` zwraca `true`.
4. Jak sprawdzić, że funkcja `dziel(1, 0)` rzuca wyjątek?
5. Po co w testach `beforeEach`?

**Odpowiedzi:** 1. `describe` grupuje powiązane testy, `it` definiuje jeden przypadek testowy. 2. `toBe` porównuje referencje, a to dwa różne obiekty — trzeba użyć `toEqual`. 3. `it("4 jest parzysta", () => { expect(czyParzysta(4)).toBe(true); });`. 4. `expect(() => dziel(1, 0)).toThrow();` — przekazujemy funkcję, a nie wynik wywołania. 5. Do przygotowania świeżego stanu przed każdym testem, żeby testy były od siebie niezależne.$t0$),
  ($t0$inf04-testy-xunit$t0$, $t0$**W skrócie:** w .NET testy jednostkowe pisze się najczęściej we frameworku **xUnit** (alternatywy: NUnit, MSTest). Testy umieszcza się w **osobnym projekcie testowym**, który ma referencję do testowanego projektu. Metoda testowa bez parametrów ma atrybut **`[Fact]`**, a test parametryzowany — **`[Theory]`** z danymi w **`[InlineData(...)]`**. Sprawdzenia wykonuje klasa **`Assert`** (`Assert.Equal(oczekiwane, faktyczne)`, `Assert.True`, `Assert.Throws`). Uruchomienie: **`dotnet test`** albo okno **Eksplorator testów** w Visual Studio.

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

**Odpowiedzi:** 1. `[Fact]` to test bez parametrów, zawsze z tymi samymi danymi; `[Theory]` to test parametryzowany uruchamiany dla każdego zestawu danych (np. `[InlineData]`). 2. `[Fact] public void Dodaj_LiczbyPrzeciwne_ZwracaZero() { Assert.Equal(0, Matematyka.Dodaj(-2, 2)); }`. 3. `Assert.Throws<DivideByZeroException>(() => Metoda(...));`. 4. W konstruktorze klasy testowej (xUnit tworzy nową instancję dla każdego testu). 5. `dotnet test`.$t0$),
  ($t0$inf04-angielski-algorytmy$t0$, $t0$**W skrócie:** algorytmy mają ustalone **angielskie nazwy**, pod którymi występują w dokumentacji, bibliotekach, na rozmowach rekrutacyjnych i w zadaniach egzaminacyjnych. Wśród algorytmów wyszukiwania podstawa wymienia: **linear search** (liniowe), **binary search** (binarne/połówkowe), **jump search** (skokowe), **ternary search** (trójkowe) i **exponential search** (wykładnicze). Warto też znać angielskie nazwy algorytmów sortowania (**bubble sort, insertion sort, selection sort, quicksort, merge sort**), struktur danych i pojęć złożoności („**time complexity**”, „**Big O notation**”, „**worst case**”).

## Algorytmy wyszukiwania

| Angielska nazwa | Polska nazwa | Idea | Złożoność | Wymaganie |
|---|---|---|---|---|
| **linear search** (sequential search) | wyszukiwanie liniowe (sekwencyjne) | sprawdzaj elementy po kolei | O(n) | brak |
| **sentinel search** | z wartownikiem | szukana wartość dopisana na koniec — mniej porównań | O(n) | brak |
| **binary search** | wyszukiwanie binarne (połówkowe) | porównaj ze środkiem, odrzuć połowę | O(log n) | **sorted** (posortowane) |
| **jump search** (block search) | wyszukiwanie skokowe | skacz co √n, potem liniowo w bloku | O(√n) | posortowane |
| **ternary search** | wyszukiwanie trójkowe | dwa punkty podziału — trzy części | O(log₃ n) | posortowane (lub funkcja unimodalna przy szukaniu maksimum) |
| **exponential search** (doubling, galloping) | wyszukiwanie wykładnicze | sprawdzaj indeksy 1, 2, 4, 8… aż przekroczysz wartość, potem binarne | O(log n) | posortowane; dobre dla bardzo dużych / nieograniczonych danych |
| **interpolation search** | wyszukiwanie interpolacyjne | szacuj pozycję proporcjonalnie do wartości | średnio O(log log n) | posortowane, równomierny rozkład |
| **hashing / hash table lookup** | haszowanie | pozycja wyliczana z klucza | średnio O(1) | tablica haszująca |

### Jump search — przykład

```csharp
static int JumpSearch(int[] t, int x)
{
    int n = t.Length;
    int krok = (int)Math.Sqrt(n);
    int poprz = 0;
    while (poprz < n && t[Math.Min(poprz + krok, n) - 1] < x)   // skacz blokami
        poprz += krok;
    for (int i = poprz; i < Math.Min(poprz + krok, n); i++)      // liniowo w bloku
        if (t[i] == x) return i;
    return -1;
}
```

### Ternary search — przykład

```csharp
static int TernarySearch(int[] t, int x)
{
    int l = 0, r = t.Length - 1;
    while (l <= r)
    {
        int m1 = l + (r - l) / 3;
        int m2 = r - (r - l) / 3;
        if (t[m1] == x) return m1;
        if (t[m2] == x) return m2;
        if (x < t[m1]) r = m1 - 1;            // pierwsza trzecia
        else if (x > t[m2]) l = m2 + 1;       // ostatnia trzecia
        else { l = m1 + 1; r = m2 - 1; }      // środkowa trzecia
    }
    return -1;
}
```

Choć dzieli na trzy części, w praktyce wykonuje **więcej porównań** niż binary search — dlatego do zwykłego wyszukiwania w tablicy wybiera się binarne, a trójkowe stosuje się głównie do szukania ekstremum funkcji.

### Exponential search — przykład

```csharp
static int ExponentialSearch(int[] t, int x)
{
    if (t.Length == 0) return -1;
    if (t[0] == x) return 0;
    int i = 1;
    while (i < t.Length && t[i] <= x) i *= 2;            // 1, 2, 4, 8, ...
    int idx = Array.BinarySearch(t, i / 2, Math.Min(i, t.Length - 1) - i / 2 + 1, x);
    return idx >= 0 ? idx : -1;
}
```

## Algorytmy sortowania

| Angielski | Polski | Złożoność (średnio) |
|---|---|---|
| **bubble sort** | sortowanie bąbelkowe | O(n²) |
| **selection sort** | przez wybieranie | O(n²) |
| **insertion sort** | przez wstawianie | O(n²) |
| **merge sort** | przez scalanie | O(n log n) |
| **quicksort** (partition-exchange sort) | szybkie | O(n log n) |
| **heap sort** | przez kopcowanie | O(n log n) |
| **counting sort** | przez zliczanie | O(n + k) |
| **radix sort** | pozycyjne | O(d·(n + k)) |
| **bucket sort** | kubełkowe | O(n + k) średnio |
| **shell sort** | Shella | zależnie od ciągu odstępów |

Pojęcia: **pivot** (element osiowy), **partition** (podział), **swap** (zamiana), **in-place** (w miejscu, bez dodatkowej tablicy), **stable** (stabilne), **comparison sort** (sortowanie przez porównania), **divide and conquer** (dziel i zwyciężaj).

## Inne algorytmy i techniki

| Angielski | Polski |
|---|---|
| **recursion**, base case, recursive case | rekurencja, przypadek bazowy, krok rekurencyjny |
| **iteration** | iteracja |
| **divide and conquer** | dziel i zwyciężaj |
| **greedy algorithm** | algorytm zachłanny |
| **dynamic programming**, memoization | programowanie dynamiczne, zapamiętywanie wyników |
| **backtracking** | algorytm z nawrotami |
| **brute force** | przegląd zupełny (siłowy) |
| **heuristic** | heurystyka |
| **Euclidean algorithm** (GCD) | algorytm Euklidesa (NWD) |
| **Sieve of Eratosthenes** | sito Eratostenesa |
| **Fibonacci sequence**, factorial, prime number | ciąg Fibonacciego, silnia, liczba pierwsza |
| **palindrome**, anagram | palindrom, anagram |
| **Caesar cipher**, transposition cipher | szyfr Cezara, szyfr przestawieniowy |
| **Travelling Salesman Problem (TSP)**, nearest neighbour | problem komiwojażera, najbliższy sąsiad |
| **breadth-first search (BFS)**, **depth-first search (DFS)** | przeszukiwanie wszerz, w głąb |
| **Dijkstra's algorithm**, shortest path | algorytm Dijkstry, najkrótsza ścieżka |

## Struktury danych

| Angielski | Polski |
|---|---|
| array, dynamic array | tablica, tablica dynamiczna |
| linked list (singly / doubly) | lista wiązana (jedno-/dwukierunkowa) |
| stack (push, pop, peek), LIFO | stos |
| queue (enqueue, dequeue), FIFO | kolejka |
| deque, priority queue, heap | kolejka dwustronna, priorytetowa, kopiec |
| tree, binary tree, binary search tree (BST), node, root, leaf, parent, child | drzewo, drzewo binarne, BST, węzeł, korzeń, liść, rodzic, dziecko |
| graph, vertex, edge, weighted, directed | graf, wierzchołek, krawędź, ważony, skierowany |
| hash table, hash function, collision | tablica haszująca, funkcja skrótu, kolizja |
| traversal: in-order, pre-order, post-order | przejście drzewa: poprzeczne, wzdłużne, wsteczne |

## Złożoność — słownictwo

| Angielski | Polski |
|---|---|
| **time complexity** / **space complexity** | złożoność czasowa / pamięciowa |
| **Big O notation** | notacja dużego O |
| best case / average case / **worst case** | przypadek optymistyczny / średni / pesymistyczny |
| constant, logarithmic, linear, linearithmic, quadratic, exponential, factorial | stała, logarytmiczna, liniowa, liniowo-logarytmiczna, kwadratowa, wykładnicza, silniowa |
| **trade-off** | kompromis (np. czas kontra pamięć) |
| scalable / efficient | skalowalny / wydajny |

Typowe zdanie z dokumentacji: *„This method performs a binary search; therefore, this method is an O(log n) operation, where n is the Length of array. The array must be sorted before calling this method.”* — metoda wykonuje wyszukiwanie binarne, ma złożoność O(log n), a tablica musi być wcześniej posortowana.

## Na egzaminie

- **binary search** — posortowane dane, O(log n); **linear search** — dowolne, O(n).
- **jump search** — skoki co √n; **ternary search** — podział na trzy; **exponential search** — zakres 1, 2, 4, 8…, potem binarne.
- Nazwy sortowań: bubble, insertion, selection, merge, quick, heap sort.
- Pojęcia: time complexity, worst case, divide and conquer, greedy, recursion, pivot, stable, in-place.

## Sprawdź się

1. Jak po polsku nazywa się *exponential search* i na czym polega?
2. Jaka jest długość skoku w *jump search* dla tablicy 100-elementowej?
3. Które z algorytmów: linear, binary, jump, ternary — wymagają posortowanych danych?
4. Przetłumacz: *Quicksort is not a stable sorting algorithm and its worst-case time complexity is O(n²).*
5. Jak po angielsku nazywa się „przypadek bazowy” w rekurencji i „element osiowy” w quicksorcie?

**Odpowiedzi:** 1. Wyszukiwanie wykładnicze — sprawdza indeksy 1, 2, 4, 8… aż znajdzie przedział zawierający szukaną wartość, potem wykonuje w nim wyszukiwanie binarne. 2. √100 = 10. 3. Binary, jump i ternary (linear nie wymaga). 4. „Quicksort nie jest stabilnym algorytmem sortowania, a jego pesymistyczna złożoność czasowa wynosi O(n²).” 5. *Base case* i *pivot*.$t0$),
  ($t0$inf04-angielski-dokumentacja$t0$, $t0$**W skrócie:** dokumentacja języków, bibliotek i narzędzi (Microsoft Learn, MDN, React, Node.js, Stack Overflow, GitHub) jest przede wszystkim **po angielsku**, a komunikaty błędów kompilatorów i środowisk często również. Programista musi umieć **szybko znaleźć** potrzebną informację (sygnatura metody, parametry, wartość zwracana, wyjątki, przykład), **zrozumieć komunikat błędu** i **zadać pytanie** lub zgłosić problem po angielsku. Na egzaminie INF.04 sprawdzana jest m.in. znajomość angielskiej terminologii i rozumienie fragmentów dokumentacji.

## Budowa typowej strony dokumentacji

Przykład — opis metody na Microsoft Learn (`String.Substring`):

| Sekcja | Co zawiera |
|---|---|
| **Namespace / Assembly** | przestrzeń nazw i biblioteka (`System`, `System.Runtime.dll`) |
| **Definition / Summary** | jednozdaniowy opis: *Retrieves a substring from this instance.* |
| **Overloads** | wersje przeciążone (różne zestawy parametrów) |
| **Parameters** | `startIndex Int32` — *The zero-based starting character position of a substring in this instance.* |
| **Returns** | wartość zwracana: *A string that is equivalent to the substring of length `length` that begins at `startIndex`…* |
| **Exceptions** | `ArgumentOutOfRangeException` — *startIndex plus length indicates a position not within this instance.* |
| **Examples** | przykładowy kod |
| **Remarks** | szczegóły działania, uwagi, wydajność |
| **Applies to** | wersje platformy |
| **See also** | powiązane tematy |

Kluczowe słowa w opisach: **zero-based** (indeks od 0), **inclusive / exclusive** (włącznie / wyłącznie), **optional** (opcjonalny), **default** (domyślny), **deprecated / obsolete** (przestarzałe — nie używać), **nullable**, **thread-safe**, **overload**, **returns**, **throws**.

## Słownictwo — podstawy programowania

| Angielski | Polski |
|---|---|
| variable / constant | zmienna / stała |
| data type, integer, floating-point, boolean, string, character | typ danych, liczba całkowita, zmiennoprzecinkowa, logiczny, napis, znak |
| array, list, dictionary (map), set, queue, stack | tablica, lista, słownik, zbiór, kolejka, stos |
| loop, iteration, condition, statement, expression | pętla, iteracja, warunek, instrukcja, wyrażenie |
| function, method, parameter, argument, return value | funkcja, metoda, parametr, argument, wartość zwracana |
| class, object, instance, field, property, constructor | klasa, obiekt, instancja, pole, właściwość, konstruktor |
| inheritance, encapsulation, polymorphism, abstraction | dziedziczenie, hermetyzacja, polimorfizm, abstrakcja |
| interface, abstract class, override, overload | interfejs, klasa abstrakcyjna, nadpisanie, przeciążenie |
| access modifier: public, private, protected | modyfikator dostępu |
| exception, throw, catch, stack trace | wyjątek, zgłoś, przechwyć, ślad stosu |
| compile, build, run, debug, deploy, release | kompilować, budować, uruchamiać, debugować, wdrażać, wydanie |
| breakpoint, step over, step into, watch | punkt przerwania, krok nad, krok do wnętrza, obserwacja |
| unit test, assertion, test case, coverage | test jednostkowy, asercja, przypadek testowy, pokrycie |
| repository, commit, branch, merge, pull request | repozytorium, zatwierdzenie zmian, gałąź, scalenie, prośba o scalenie |
| dependency, package, library, framework | zależność, pakiet, biblioteka, framework |
| request, response, endpoint, header, payload | żądanie, odpowiedź, punkt końcowy, nagłówek, treść |
| bug, issue, fix, workaround, regression | błąd, zgłoszenie, poprawka, obejście, regresja |
| requirement, specification, user story, deadline | wymaganie, specyfikacja, historyjka, termin |

## Typowe komunikaty błędów

| Komunikat | Znaczenie | Typowa przyczyna |
|---|---|---|
| `NullReferenceException: Object reference not set to an instance of an object` | odwołanie do `null` | brak `new`, nieustawiona zmienna |
| `IndexOutOfRangeException: Index was outside the bounds of the array` | indeks poza tablicą | pętla `<=` zamiast `<` |
| `FormatException: Input string was not in a correct format` | zły format tekstu przy konwersji | `int.Parse("abc")` |
| `CS0103: The name 'x' does not exist in the current context` | nieznana nazwa | literówka, zmienna spoza zakresu, brak `using` |
| `CS1002: ; expected` | brak średnika | |
| `CS0029: Cannot implicitly convert type 'double' to 'int'` | niejawna konwersja niemożliwa | potrzebne rzutowanie |
| `undefined reference to 'f()'` (C++) | błąd linkera | brak definicji funkcji |
| `Uncaught TypeError: Cannot read properties of undefined (reading 'map')` (JS) | odczyt z `undefined` | dane jeszcze nie pobrane |
| `Module not found: Can't resolve './Komponent'` | brak pliku/modułu | zła ścieżka, wielkość liter |
| `Access to fetch ... has been blocked by CORS policy` | blokada CORS | brak nagłówka na serwerze |
| `npm ERR! code ENOENT` | nie znaleziono pliku | uruchomienie w złym katalogu |
| `Unhandled exception`, `Segmentation fault`, `Stack overflow` | nieobsłużony wyjątek, błąd pamięci, przepełnienie stosu | |

Strategia: przeczytaj **typ błędu**, **komunikat**, **plik i numer linii**, a w śladzie stosu znajdź **pierwszą linię z własnego kodu**.

## Jak czytać dokumentację skutecznie

1. Zacznij od **Summary/Overview** — czy to właściwa metoda?
2. Sprawdź **Parameters** i **Returns** — typy, jednostki, wartości specjalne (`null`, `-1`).
3. Przeczytaj **Exceptions** — jakie błędy trzeba obsłużyć.
4. Skopiuj i uruchom **Example** — najszybszy sposób na zrozumienie.
5. Zwróć uwagę na **wersję** (np. „Available since .NET 6”, „React 18”) i oznaczenia **Deprecated**.
6. Szukaj fraz: „How to …”, „Getting started”, „Quickstart”, „Tutorial”, „API reference”, „FAQ”, „Troubleshooting”.

Rodzaje dokumentacji: **tutorial** (nauka krok po kroku), **how-to guide** (rozwiązanie konkretnego zadania), **reference** (pełny opis API), **explanation/concepts** (wyjaśnienie zasad).

## Pisanie po angielsku w pracy programisty

**Nazwy w kodzie** — w projektach międzynarodowych po angielsku, czytelne, bez skrótów: `calculateTotalPrice`, `isLoggedIn`, `UserRepository`.

**Commit** — tryb rozkazujący, krótko: `Add email validation to registration form`, `Fix null reference in OrderService`.

**Zgłoszenie błędu (issue)**:

```text
Title: Cart total ignores discount code after quantity change

Steps to reproduce:
1. Log in as a customer.
2. Add product A (100 PLN) to the cart.
3. Apply code DISCOUNT10.
4. Change quantity to 2.

Expected result: Total = 180 PLN
Actual result: Total = 200 PLN, discount is removed
Environment: v1.4.2, Chrome 125, Windows 11
```

**Pytanie na forum** (np. Stack Overflow): tytuł opisujący problem, minimalny przykład kodu, pełny komunikat błędu, co już sprawdzono, wersje narzędzi. Uprzejme zwroty: *Could you please…*, *I'm trying to…*, *I expected … but got …*, *Thanks in advance*.

## Narzędzia pomocnicze

- słowniki techniczne (Cambridge, Merriam-Webster), tłumacze (DeepL) — z rozwagą przy terminach technicznych,
- przełączenie języka dokumentacji Microsoft Learn na angielski (często pełniejszy i aktualniejszy),
- wyszukiwanie komunikatu błędu w cudzysłowie,
- **README** i **CHANGELOG** w repozytoriach bibliotek.

## Na egzaminie

- Struktura dokumentacji: Summary, Parameters, Returns, Exceptions, Examples, Remarks.
- Znaczenie: zero-based, inclusive/exclusive, optional, default, deprecated, overload.
- Rozumienie komunikatów: `NullReferenceException`, `IndexOutOfRangeException`, `FormatException`, CORS, `undefined`.
- Słownictwo OOP, testów, Gita i HTTP po angielsku.

## Sprawdź się

1. Co oznacza w dokumentacji *zero-based index*?
2. Przetłumacz: *This method is deprecated and will be removed in a future version.*
3. Co oznacza komunikat *Object reference not set to an instance of an object* i jaka jest typowa przyczyna?
4. W której sekcji dokumentacji metody sprawdzisz, jakie błędy może zgłosić?
5. Zapisz po angielsku tytuł zgłoszenia błędu: przycisk „Zapisz” nie działa po odświeżeniu strony.

**Odpowiedzi:** 1. Indeks liczony od zera — pierwszy element ma indeks 0. 2. „Ta metoda jest przestarzała i zostanie usunięta w przyszłej wersji.” 3. Próbujemy użyć obiektu, który jest `null` (np. zmienna nie została zainicjowana przez `new` albo dane nie zostały wczytane). 4. W sekcji Exceptions. 5. Np. „Save button does not work after page refresh”.$t0$),
  ($t0$inf04-komunikacja-klient$t0$, $t0$**W skrócie:** programista nie tylko pisze kod — rozmawia z klientem, użytkownikami i zespołem. Kluczowe umiejętności to **aktywne słuchanie** (pełna uwaga, pytania, okazywanie zrozumienia, brak przerywania) i **parafraza** — powtórzenie własnymi słowami tego, co powiedział rozmówca („Czyli dobrze rozumiem, że…”), żeby **sprawdzić zrozumienie** i uniknąć kosztownych nieporozumień. Do tego dochodzą: dostosowanie języka do odbiorcy (bez żargonu), komunikacja niewerbalna, asertywność, spokojna reakcja na krytykę i **potwierdzanie ustaleń na piśmie**.

## Model komunikacji

```text
NADAWCA → [kodowanie] → KOMUNIKAT (kanał) → [dekodowanie] → ODBIORCA
               ↑                                                   │
               └──────────────── INFORMACJA ZWROTNA ───────────────┘
                      (zakłócenia: hałas, żargon, emocje, założenia)
```

Nieporozumienie powstaje, gdy odbiorca **odczyta** komunikat inaczej, niż nadawca **zamierzał**. Informacja zwrotna (pytania, parafraza) wyłapuje to wcześnie.

## Aktywne słuchanie

| Technika | Opis | Przykład |
|---|---|---|
| **pełna uwaga** | odłożony telefon, kontakt wzrokowy, notatki | |
| **niewerbalne sygnały** | skinienie głową, otwarta postawa, pochylenie w stronę rozmówcy | |
| **zachęcanie** | krótkie potwierdzenia | „Rozumiem”, „Tak”, „Proszę mówić dalej” |
| **parafraza** | powtórzenie treści własnymi słowami | „Czyli chodzi o to, żeby…” |
| **odzwierciedlanie uczuć** | nazwanie emocji rozmówcy | „Widzę, że te opóźnienia są dla pana frustrujące.” |
| **pytania otwarte** | rozwijają temat | „Jak teraz wygląda przyjmowanie zamówień?” |
| **pytania doprecyzowujące** | konkretyzują | „Co ma się stać, gdy produktu zabraknie w magazynie?” |
| **podsumowanie** | zebranie najważniejszych ustaleń | „Podsumowując: trzy rzeczy na pierwszą wersję…” |
| **cisza** | danie czasu na przemyślenie i dokończenie | |

**Bariery** aktywnego słuchania: przerywanie, przygotowywanie odpowiedzi zamiast słuchania, ocenianie i krytykowanie, rozpraszacze, zakładanie, że „wiem, o co chodzi”, zbyt wczesne proponowanie rozwiązań technicznych.

## Parafraza

**Parafraza** = powtórzenie **sensu** wypowiedzi rozmówcy **własnymi słowami**, zakończone prośbą o potwierdzenie. Nie jest dosłownym powtórzeniem ani interpretacją.

| Klient mówi | Parafraza |
|---|---|
| „Chcemy, żeby klienci mogli sami zapisywać się na wizyty, bo telefon dzwoni bez przerwy.” | „Rozumiem, że chodzi o internetowy system rezerwacji wizyt, który odciąży recepcję od telefonów — czy tak?” |
| „Raport musi być na koniec miesiąca, szef go czyta w Excelu.” | „Czyli potrzebny jest miesięczny raport, który da się otworzyć w Excelu — na przykład eksport do pliku XLSX lub CSV?” |
| „Aplikacja jest za wolna.” | „Mówi pan, że aplikacja działa wolno — w którym miejscu najbardziej to przeszkadza? Przy logowaniu czy przy wyszukiwaniu?” (parafraza + pytanie doprecyzowujące) |

Zwroty rozpoczynające parafrazę:
- „Jeśli dobrze rozumiem…”
- „Czyli chodzi o to, że…”
- „Innymi słowy…”
- „Upewnię się, że dobrze zrozumiałem: …”
- „Podsumowując, najważniejsze dla pana jest…”

Korzyści: rozmówca czuje się **wysłuchany**, nieporozumienia wychodzą **od razu**, a obie strony mają **wspólne rozumienie** wymagań.

## Język dopasowany do odbiorcy

| Żargon programisty | Dla klienta |
|---|---|
| „Backend zwraca 500, bo jest NullReference w serwisie.” | „Wystąpił błąd po stronie serwera — już go naprawiamy.” |
| „Zrobimy SPA w React z REST API.” | „Strona będzie działać płynnie, bez przeładowań, i będzie współpracować z aplikacją mobilną.” |
| „Trzeba dodać indeks na kolumnie.” | „Przyspieszymy wyszukiwanie w bazie.” |
| „To wymaga refaktoryzacji.” | „Musimy uporządkować część kodu, żeby kolejne zmiany były szybsze i bezpieczniejsze.” |

Mów o **korzyściach i efektach** dla użytkownika, nie o technologii. Pokazuj **przykłady, makiety, prototypy** — obraz zastępuje wiele zdań.

## Komunikacja niewerbalna

- **postawa** otwarta (nieskrzyżowane ręce), zwrócenie się w stronę rozmówcy,
- **kontakt wzrokowy** (naturalny, nie natarczywy),
- **ton i tempo głosu** spokojne, zrozumiałe,
- **mimika** zgodna z treścią (komunikat spójny),
- w rozmowie online: włączona kamera, brak rozpraszaczy, punktualność.

## Trudne sytuacje

| Sytuacja | Jak reagować |
|---|---|
| **zdenerwowany klient** | wysłuchaj bez przerywania, nazwij emocje, przeproś za niedogodność (nie zawsze za winę), skup się na rozwiązaniu, podaj termin |
| **krytyka pracy** | nie bierz osobiście, dopytaj o konkrety, podziękuj za uwagi, oddziel fakty od emocji |
| **zmiana wymagań w trakcie** | przyjmij, oceń wpływ na termin i koszt, przedstaw opcje, potwierdź na piśmie |
| **nierealne oczekiwania** | asertywnie wyjaśnij ograniczenia, zaproponuj alternatywy (etapy, uproszczenia) |
| **coś poszło nie tak po twojej stronie** | przyznaj się szybko, poinformuj o skutkach i planie naprawy |

**Asertywność** — wyrażanie własnego zdania z szacunkiem dla rozmówcy. Komunikat „ja”: „Martwię się, że przy tym terminie nie zdążymy przetestować płatności” zamiast „Pan wymaga niemożliwego”.

Technika **FUO** przy informacji zwrotnej: **F**akty („Wersja testowa była dostępna od poniedziałku”), **U**czucia/skutki („przez brak uwag nie mogliśmy jej poprawić”), **O**czekiwania („proszę o uwagi do środy”).

## Potwierdzanie ustaleń

Po każdym spotkaniu — **notatka podsumowująca** (e-mail):

```text
Temat: Podsumowanie spotkania 12.11 – system rezerwacji

Ustalenia:
1. Klient rezerwuje wizytę bez zakładania konta (imię, telefon, e-mail).
2. Przypomnienie SMS dzień przed wizytą.
3. Anulowanie możliwe do 24 h przed terminem.

Do wyjaśnienia: czy recepcja może ręcznie blokować terminy (urlopy)?
Następne kroki: makieta ekranów do 19.11.

Proszę o potwierdzenie lub uwagi.
```

Ustalenia ustne łatwo różnie zapamiętać — pisemne potwierdzenie chroni obie strony.

## Kanały komunikacji

| Kanał | Kiedy |
|---|---|
| rozmowa na żywo / wideo | złożone tematy, pierwsze spotkanie, trudne sytuacje |
| telefon | szybkie wyjaśnienia |
| e-mail | ustalenia, dokumenty, potwierdzenia — ślad na piśmie |
| komunikator (Teams, Slack) | szybka wymiana w zespole |
| system zgłoszeń (Jira) | błędy i zadania — śledzenie stanu |

## Na egzaminie

- Aktywne słuchanie: uwaga, sygnały niewerbalne, pytania, **parafraza**, podsumowanie, brak przerywania.
- Parafraza = powtórzenie sensu **własnymi słowami** + prośba o potwierdzenie („Czy dobrze rozumiem, że…?”).
- Język dopasowany do odbiorcy — bez żargonu, mówimy o korzyściach.
- Ustalenia potwierdzamy na piśmie.
- Asertywność i komunikat „ja” w trudnych sytuacjach.

## Sprawdź się

1. Czym jest parafraza i czemu służy w rozmowie z klientem?
2. Klient mówi: „Chcę, żeby sklep był nowoczesny i szybki”. Zaproponuj parafrazę z pytaniem doprecyzowującym.
3. Wymień trzy bariery aktywnego słuchania.
4. Przetłumacz na język klienta: „Mamy timeout na API, bo zapytanie robi full scan tabeli”.
5. Dlaczego po spotkaniu warto wysłać notatkę z ustaleniami?

**Odpowiedzi:** 1. Powtórzenie własnymi słowami sensu wypowiedzi rozmówcy z prośbą o potwierdzenie — służy sprawdzeniu zrozumienia i uniknięciu nieporozumień, a klient czuje się wysłuchany. 2. Np. „Rozumiem, że zależy panu na nowoczesnym wyglądzie i szybkim działaniu sklepu. Co znaczy dla pana »szybki« — szybkie ładowanie stron czy krótki proces zamawiania?”. 3. Np. przerywanie, myślenie o własnej odpowiedzi zamiast słuchania, rozpraszacze (telefon), ocenianie, zbyt szybkie proponowanie rozwiązań. 4. Np. „Wyszukiwanie trwa za długo, bo baza przeszukuje wszystkie dane; przyspieszymy to”. 5. Żeby obie strony miały to samo rozumienie ustaleń, zapisane na piśmie — chroni przed sporami i zapomnieniem.$t0$),
  ($t0$inf04-pytania-wymagania$t0$, $t0$**W skrócie:** klient rzadko potrafi od razu opisać, czego potrzebuje — mówi o **rozwiązaniach** („chcę aplikację”), a nie o **problemach** i **celach**. Zadaniem programisty jest zadawać **trafne pytania**: najpierw **otwarte** (o cel, użytkowników, obecny proces), potem **doprecyzowujące** (liczby, wyjątki, warunki brzegowe), a na końcu **zamknięte** (potwierdzenie decyzji). Pomocne techniki: **5× dlaczego**, pytania „**co się stanie, gdy…**”, **przykłady i scenariusze**, makiety. Wynikiem jest lista wymagań — mierzalnych, z priorytetami — potwierdzona przez klienta.

## Rodzaje pytań

| Rodzaj | Cel | Przykłady |
|---|---|---|
| **otwarte** | poznanie kontekstu, zachęcenie do opowiadania | „Jak dziś wygląda przyjmowanie zamówień?”, „Co jest największym problemem?”, „Kto będzie korzystał z systemu?” |
| **doprecyzowujące (szczegółowe)** | konkretyzacja | „Ile zamówień dziennie przyjmujecie?”, „Co dokładnie znaczy »szybko«?” |
| **zamknięte** | potwierdzenie, decyzja | „Czy klient musi zakładać konto?”, „Czy wystarczy wersja na Androida?” |
| **hipotetyczne** | wyjątki i przypadki brzegowe | „Co ma się stać, gdy klient anuluje zamówienie po wysyłce?” |
| **alternatywne** | wybór między opcjami | „Wolą państwo płatność z góry czy przy odbiorze — czy obie?” |
| **priorytetyzujące** | ustalenie, co najważniejsze | „Gdyby na start dało się zrobić tylko trzy funkcje — które?” |
| **pytania o miarę sukcesu** | jak ocenić efekt | „Po czym poznamy, że system się sprawdził?” |

**Unikaj pytań sugerujących** („Na pewno chcecie logowanie przez Facebooka, prawda?”) i **podwójnych** („Czy raport ma być tygodniowy i w PDF?” — dwa pytania w jednym).

Kolejność: **lejek pytań** — od ogólnych (otwartych) do szczegółowych (zamkniętych).

## Obszary, o które trzeba zapytać

| Obszar | Przykładowe pytania |
|---|---|
| **cel i problem** | Jaki problem rozwiązujemy? Dlaczego teraz? Co się stanie, jeśli systemu nie będzie? |
| **użytkownicy** | Kto będzie korzystał (klienci, pracownicy, administrator)? Ilu ich jest? Jakie mają umiejętności i urządzenia? |
| **obecny proces** | Jak to wygląda dziś (Excel, papier, telefon)? Co działa dobrze, a co źle? |
| **funkcje** | Co użytkownik ma móc zrobić? Jakie dane wprowadza, a jakie otrzymuje? |
| **dane** | Jakie dane przechowujemy? Skąd pochodzą (import z istniejącego systemu)? Jak długo je trzymamy? Dane osobowe (RODO)? |
| **reguły biznesowe** | Jak liczona jest cena, rabat, termin? Kto zatwierdza? Jakie są wyjątki? |
| **integracje** | Z jakimi systemami współpracujemy (płatności, księgowość, poczta, SMS)? |
| **wymagania niefunkcjonalne** | Ilu użytkowników naraz? Jak szybko ma działać? Dostępność 24/7? Bezpieczeństwo? Języki? Dostępność dla osób z niepełnosprawnościami? |
| **platformy** | Web, Android, iOS, Windows? Jakie przeglądarki? Praca offline? |
| **ograniczenia** | Budżet, termin, technologie narzucone przez firmę, przepisy |
| **odbiór** | Kto zatwierdza wersje? Jak będziemy testować? Kto szkoli użytkowników i utrzymuje system? |
| **priorytety** | Co musi być w pierwszej wersji (MVP), a co może poczekać? |

## Techniki wydobywania wymagań

### 5× dlaczego

Dopytywanie o przyczynę prowadzi od rozwiązania podanego przez klienta do prawdziwej potrzeby.

```text
Klient: Potrzebujemy eksportu wszystkich zamówień do Excela.
— Dlaczego?             — Bo co tydzień robimy zestawienie.
— Do czego służy?       — Kierownik sprawdza, które produkty się kończą.
— Dlaczego to ważne?    — Bo zamawiamy towar za późno i tracimy klientów.
Prawdziwa potrzeba: informacja o niskich stanach magazynowych.
Lepsze rozwiązanie: automatyczne powiadomienie o produktach poniżej progu (+ ewentualnie eksport).
```

### Scenariusze i przykłady

„Proszę opisać krok po kroku, co robi recepcjonistka, gdy klient dzwoni, żeby przełożyć wizytę.” Konkretny przykład ujawnia szczegóły, których nikt nie wymieniłby przy pytaniu ogólnym.

### Pytania o wyjątki („co jeśli…”)

- „Co jeśli dwie osoby zarezerwują ten sam termin jednocześnie?”
- „Co jeśli klient poda błędny adres e-mail?”
- „Co jeśli produkt zmieni cenę, gdy jest w koszyku?”
- „Co jeśli nie ma internetu?”

### Prototyp i makieta

Pokazanie szkicu ekranu wywołuje konkretne uwagi („tu brakuje numeru telefonu”, „ta lista jest za długa”) — ludzie łatwiej oceniają coś, co widzą.

### Obserwacja i analiza dokumentów

Obejrzenie, jak pracownicy faktycznie wykonują zadanie, i analiza formularzy, raportów, regulaminów.

## Precyzowanie niejasnych sformułowań

| Klient mówi | Dopytaj |
|---|---|
| „szybko” | „W ile sekund ma się wczytać lista? Przy ilu użytkownikach?” |
| „prosto” / „intuicyjnie” | „Kto będzie korzystał? Czy ktoś ma to zrobić bez szkolenia?” |
| „wszystkie dane” | „Które dokładnie pola? Za jaki okres?” |
| „jak w aplikacji X” | „Co konkretnie podoba się panu w X — wygląd, sposób zamawiania?” |
| „bezpiecznie” | „Jakie dane są wrażliwe? Kto może je oglądać? Czy potrzebne jest logowanie dwuetapowe?” |
| „raport” | „Jakie kolumny, sumy, filtry? Jak często? W jakim formacie? Kto go czyta?” |

Wymaganie po doprecyzowaniu musi być **mierzalne i testowalne**.

## Przebieg spotkania z klientem

1. **Przygotowanie**: poznaj branżę i firmę, przygotuj listę pytań, ustal cel spotkania.
2. **Otwarcie**: przedstawienie, cel i czas spotkania, zgoda na notatki/nagranie.
3. **Pytania otwarte** o cele, użytkowników, obecny proces.
4. **Pytania szczegółowe**, przykłady, wyjątki.
5. **Parafraza i podsumowanie** ustaleń.
6. **Ustalenie priorytetów** (MoSCoW: must / should / could / won't).
7. **Następne kroki**: kto, co, do kiedy (makieta, wycena, kolejne spotkanie).
8. **Notatka** z ustaleniami wysłana klientowi do potwierdzenia.

## Postawa programisty

- **ciekawość** i założenie, że klient zna swoją dziedzinę lepiej niż my,
- nie proponuj technologii, zanim zrozumiesz problem,
- mów otwarcie o **kosztach i kompromisach** („to możliwe, ale wydłuży projekt o dwa tygodnie”),
- **nie obiecuj** od razu — „sprawdzę i odpowiem do jutra”,
- zapisuj **pytania otwarte** (do wyjaśnienia) i wracaj do nich.

## Na egzaminie

- Lejek pytań: **otwarte → doprecyzowujące → zamknięte**.
- Pytaj o cel, użytkowników, obecny proces, dane, wyjątki, wymagania niefunkcjonalne, priorytety.
- **5× dlaczego** — od podanego rozwiązania do prawdziwej potrzeby.
- Pytania „co jeśli…” ujawniają przypadki brzegowe.
- Niejasne słowa („szybko”, „prosto”) zamieniaj na mierzalne kryteria; ustalenia potwierdzaj na piśmie.

## Sprawdź się

1. Czym różni się pytanie otwarte od zamkniętego? Podaj po jednym przykładzie.
2. Klient chce „żeby aplikacja wysyłała SMS-y”. Zadaj dwa pytania, które pomogą zrozumieć potrzebę.
3. Co jest nie tak z pytaniem „Chcecie chyba wersję mobilną, prawda?”
4. Zamień wymaganie „system ma być szybki” na mierzalne, zadając odpowiednie pytanie.
5. Na czym polega technika 5× dlaczego?

**Odpowiedzi:** 1. Otwarte zachęca do swobodnej odpowiedzi („Jak dziś obsługujecie reklamacje?”), zamknięte wymaga krótkiej odpowiedzi tak/nie lub wyboru („Czy reklamację można złożyć bez konta?”). 2. Np. „Komu i w jakich sytuacjach mają być wysyłane SMS-y?” oraz „Co ma się stać, gdy SMS nie dotrze?” (lub „Jaki problem mają rozwiązać — przypomnienia, potwierdzenia?”). 3. To pytanie sugerujące — narzuca odpowiedź; lepiej zapytać otwarcie, z jakich urządzeń korzystają użytkownicy. 4. Np. zapytać „W jakim czasie powinna wczytać się lista zamówień i przy ilu jednoczesnych użytkownikach?” → „Lista zamówień wczytuje się w czasie poniżej 2 s przy 50 użytkownikach”. 5. Na wielokrotnym dopytywaniu „dlaczego?”, aby od rozwiązania zaproponowanego przez klienta dojść do rzeczywistej przyczyny i potrzeby.$t0$),
  ($t0$inf04-git$t0$, $t0$**W skrócie:** **Git** to rozproszony **system kontroli wersji**: zapisuje historię zmian w projekcie jako ciąg **commitów** (migawek kodu z opisem), pozwala wrócić do dowolnej wersji, pracować równolegle na **gałęziach** (branch) i **scalać** (merge) zmiany wielu osób. Zdalne repozytorium (GitHub, GitLab, Azure DevOps, Bitbucket) służy do wymiany kodu w zespole: `git push` wysyła zmiany, `git pull` pobiera cudze. W zespole pracuje się zwykle na **gałęziach funkcji** i łączy zmiany przez **pull request** z przeglądem kodu.

## Podstawowe pojęcia

| Pojęcie | Znaczenie |
|---|---|
| **repozytorium** (repo) | katalog projektu z pełną historią (ukryty folder `.git`) |
| **commit** | zapisana migawka zmian z autorem, datą, opisem i identyfikatorem (hash SHA) |
| **katalog roboczy** (working directory) | pliki, nad którymi pracujesz |
| **poczekalnia** (staging area, index) | zmiany wybrane do następnego commita (`git add`) |
| **gałąź** (branch) | niezależna linia rozwoju; domyślnie `main` (dawniej `master`) |
| **HEAD** | wskaźnik na bieżący commit/gałąź |
| **merge** | scalenie zmian z jednej gałęzi do drugiej |
| **konflikt** | ta sama część pliku zmieniona różnie w dwóch gałęziach — trzeba rozstrzygnąć ręcznie |
| **remote** (`origin`) | zdalne repozytorium |
| **clone** | pobranie kopii zdalnego repozytorium |
| **push / pull / fetch** | wysłanie / pobranie i scalenie / samo pobranie zmian |
| **pull request** (merge request) | prośba o scalenie gałęzi, miejsce na przegląd kodu |
| **tag** | etykieta wersji, np. `v1.0.0` |

## Trzy stany pliku

```text
katalog roboczy  --git add-->  poczekalnia  --git commit-->  repozytorium (historia)
   (zmieniony)                 (przygotowany)                 (zatwierdzony)
```

## Najważniejsze polecenia

```bash
# konfiguracja (raz)
git config --global user.name "Jan Kowalski"
git config --global user.email "jan@example.com"

# początek
git init                          # nowe repozytorium w bieżącym katalogu
git clone https://github.com/firma/projekt.git

# codzienna praca
git status                        # co się zmieniło
git diff                          # szczegóły zmian (niedodanych)
git add Program.cs                # dodaj plik do poczekalni
git add .                         # dodaj wszystkie zmiany
git commit -m "Dodaj walidację formularza rejestracji"
git log --oneline --graph         # historia

# zdalne repozytorium
git remote add origin https://github.com/jan/projekt.git
git push -u origin main           # pierwsze wysłanie gałęzi
git push                          # kolejne wysyłki
git pull                          # pobierz i scal zmiany innych

# gałęzie
git branch                        # lista gałęzi
git switch -c feature/koszyk      # utwórz i przełącz (starsze: git checkout -b)
git switch main                   # przełącz
git merge feature/koszyk          # scal do bieżącej gałęzi
git branch -d feature/koszyk      # usuń scaloną gałąź

# cofanie
git restore plik.cs               # odrzuć niezatwierdzone zmiany w pliku
git restore --staged plik.cs      # wycofaj z poczekalni
git revert a1b2c3d                # nowy commit odwracający wskazany (bezpieczne)
git reset --hard HEAD~1           # usuń ostatni commit i zmiany (NIEBEZPIECZNE)
git stash / git stash pop         # odłóż zmiany na bok / przywróć
```

## Plik .gitignore

Lista plików, których **nie** śledzi się w repozytorium:

```text
# .NET
bin/
obj/
*.user
.vs/

# Node / React
node_modules/
dist/
build/

# sekrety i lokalne ustawienia
.env
appsettings.Development.json

# system
.DS_Store
Thumbs.db
```

Do repozytorium **nie** trafiają: pliki wynikowe kompilacji, pobrane zależności (odtwarza się je `npm install` / `dotnet restore`), **hasła i klucze**, pliki prywatnych ustawień IDE.

## Dobre commity

- **małe i spójne** — jedna logiczna zmiana na commit,
- **opisowy komunikat** w trybie rozkazującym: „Dodaj eksport do CSV”, „Napraw błąd sumy w koszyku”,
- pierwsza linia krótka (do ~50 znaków), w razie potrzeby pusta linia i dłuższy opis *dlaczego*,
- commit zawiera **działający** kod (kompiluje się, testy przechodzą),
- odwołanie do zadania: „SKLEP-42: Dodaj filtr ceny”.

Źle: `poprawki`, `asdf`, `wszystko`, `działa!!!`.

**Conventional Commits** (popularna konwencja): `feat: dodaj logowanie przez Google`, `fix: popraw zaokrąglanie ceny`, `docs: uzupełnij README`, `refactor:`, `test:`.

## Praca zespołowa — gałęzie

### Gałąź funkcji (feature branch) + pull request

```text
main     ──●──────────●───────────●──  (zawsze stabilna)
             \       / \         /
feature/      ●──●──●   \       /
logowanie                ●──●──●  feature/koszyk
```

1. Pobierz aktualny `main`: `git switch main && git pull`.
2. Utwórz gałąź: `git switch -c feature/koszyk`.
3. Pracuj, commituj, wysyłaj: `git push -u origin feature/koszyk`.
4. Otwórz **pull request** do `main` w GitHubie/GitLabie.
5. **Przegląd kodu (code review)** przez członka zespołu + automatyczne testy (CI).
6. Poprawki po uwagach, zatwierdzenie, **scalenie** (merge / squash / rebase).
7. Usunięcie gałęzi.

Popularne strategie: **GitHub Flow** (main + krótkie gałęzie funkcji), **Git Flow** (main, develop, feature, release, hotfix), **trunk-based development** (bardzo krótkie gałęzie, częste scalanie).

![Animacja: gałąź feature/koszyk odchodzi od main, rośnie o kolejne commity i wraca do main przez pull request](#wizualizacja-galezie-git)

### Ochrona gałęzi main

Zablokowanie bezpośredniego `push` do `main`, wymagany pull request z co najmniej jednym zatwierdzeniem i przechodzącymi testami.

## Konflikty

Gdy dwie osoby zmienią **te same linie** pliku, Git nie wie, którą wersję wybrać:

```text
<<<<<<< HEAD
decimal vat = 0.23m;
=======
decimal vat = Stawki.Podstawowa;
>>>>>>> feature/stawki
```

Rozwiązanie:
1. Otwórz plik (VS Code / Visual Studio pokazują przyciski „Accept Current / Incoming / Both”).
2. Zostaw właściwą wersję (lub połączenie obu), **usuń znaczniki** `<<<<<<<`, `=======`, `>>>>>>>`.
3. Skompiluj i przetestuj.
4. `git add plik` → `git commit`.

Jak ograniczać konflikty: częsty `pull`, małe gałęzie i krótkie życie gałęzi, podział pracy na różne pliki/moduły, rozmowa w zespole.

## Narzędzia graficzne

- **Visual Studio**: okno *Zmiany Git* (commit, push, pull), *Repozytorium Git* (historia, gałęzie), rozwiązywanie konfliktów,
- **VS Code**: panel *Source Control* (`Ctrl+Shift+G`), rozszerzenie GitLens,
- **GitHub Desktop**, GitKraken, Sourcetree,
- przeglądarka: GitHub/GitLab — pull requesty, przegląd kodu, Issues, Actions (CI).

## GitHub — elementy współpracy

| Element | Rola |
|---|---|
| **Issues** | zgłoszenia błędów i zadań |
| **Pull requests** | przegląd i scalanie zmian |
| **Actions** | automatyczne budowanie i testy (CI/CD) |
| **Projects** | tablica Kanban z zadaniami |
| **Fork** | własna kopia cudzego repozytorium (wkład w open source) |
| **README, LICENSE** | opis projektu i licencja |
| **Releases** | wydania z tagami i plikami do pobrania |

## Na egzaminie

- `git init` / `clone` → `add` → `commit -m` → `push`; `pull` pobiera cudze zmiany.
- Gałęzie: `git switch -c nazwa`, `git merge`; praca zespołowa przez **pull request** i code review.
- Konflikt: ręczne rozstrzygnięcie, usunięcie znaczników, `add` + `commit`.
- `.gitignore`: `bin/`, `obj/`, `node_modules/`, `.env` — bez plików wynikowych i sekretów.
- Commity małe, z opisowym komunikatem.

## Sprawdź się

1. Jaka jest kolejność poleceń, by zapisać zmienione pliki w historii i wysłać je na GitHuba?
2. Czym różni się `git pull` od `git fetch`?
3. Dlaczego katalogu `node_modules` nie dodaje się do repozytorium?
4. Dwie osoby zmieniły tę samą linię pliku i Git zgłosił konflikt. Co robisz?
5. Do czego służy pull request?

**Odpowiedzi:** 1. `git add .` → `git commit -m "opis"` → `git push`. 2. `fetch` tylko pobiera zmiany ze zdalnego repozytorium, `pull` pobiera i od razu scala je z bieżącą gałęzią. 3. Zawiera pobrane zależności (ogromną liczbę plików), które odtwarza się poleceniem `npm install` na podstawie `package.json`. 4. Otwieram plik, wybieram właściwą wersję lub łączę obie, usuwam znaczniki konfliktu, sprawdzam, czy kod działa, potem `git add` i `git commit`. 5. Do zaproponowania scalenia gałęzi z inną (np. `main`), przeglądu kodu przez zespół i uruchomienia testów przed scaleniem.$t0$),
  ($t0$inf04-podzial-zadan$t0$, $t0$**W skrócie:** planowanie pracy zespołu zaczyna się od **podziału projektu na mniejsze części** (WBS — struktura podziału pracy, historyjki → zadania), **oszacowania** ich pracochłonności i **ustalenia zależności**. Zadania przydziela się, biorąc pod uwagę **umiejętności, dostępność i rozwój** członków zespołu, z jasną **odpowiedzialnością** (jedna osoba odpowiada za zadanie — macierz **RACI**). Postęp śledzi się na tablicy zadań i harmonogramie, a współpracę ułatwiają wspólne zasady: przegląd kodu, standardy, komunikacja i reagowanie na blokady.

## Etapy planowania

1. **Cel i zakres** — co ma powstać (wymagania, priorytety, MVP).
2. **Dekompozycja** — podział na moduły, funkcje, zadania.
3. **Szacowanie** — ile pracy wymaga każde zadanie.
4. **Zależności** — co musi być gotowe wcześniej.
5. **Przydział** — kto co robi.
6. **Harmonogram** — kiedy (sprinty, kamienie milowe, diagram Gantta).
7. **Śledzenie i korekta** — tablica zadań, codzienna synchronizacja, aktualizacja planu.

## Dekompozycja pracy

**WBS (Work Breakdown Structure)** — hierarchiczny podział projektu:

```text
Sklep internetowy
├── 1. Katalog produktów
│   ├── 1.1 Model danych i API produktów
│   ├── 1.2 Lista produktów z filtrami (frontend)
│   └── 1.3 Karta produktu
├── 2. Koszyk i zamówienia
│   ├── 2.1 API koszyka
│   ├── 2.2 Widok koszyka
│   └── 2.3 Formularz zamówienia i walidacja
├── 3. Konta użytkowników
│   ├── 3.1 Rejestracja i logowanie (API)
│   └── 3.2 Formularze logowania i rejestracji
└── 4. Testy i wdrożenie
    ├── 4.1 Testy jednostkowe i integracyjne
    ├── 4.2 Testy akceptacyjne z klientem
    └── 4.3 Dokumentacja i wdrożenie
```

W podejściu zwinnym: **epik** (duży obszar) → **historyjki użytkownika** → **zadania** techniczne.

Dobre zadanie:
- ma **jasny wynik** („endpoint `POST /api/zamowienia` z walidacją i testami”), a nie „praca nad zamówieniami”,
- jest **małe** — do 1–2 dni pracy (duże dzieli się dalej),
- ma **kryteria ukończenia**,
- jest **niezależne** na tyle, na ile to możliwe.

Podział **pionowy** (cała funkcja: baza + API + interfejs — szybko daje działający efekt) jest zwykle lepszy niż **poziomy** (najpierw cała baza, potem całe API, potem cały interfejs — długo nic nie działa).

## Szacowanie

| Metoda | Opis |
|---|---|
| **story points + planning poker** | względna wielkość zadań, głosowanie zespołu |
| **rozmiary koszulek** (T-shirt sizing) | XS, S, M, L, XL — szybkie szacowanie dużych elementów |
| **godziny / dni** | dla małych, dobrze znanych zadań |
| **szacowanie trzypunktowe (PERT)** | optymistyczne O, najbardziej prawdopodobne M, pesymistyczne P: (O + 4M + P) / 6 |
| **na podstawie historii** | ile podobne zadania zajęły wcześniej (velocity) |

Pamiętaj o **buforze** na niespodzianki, testy, przegląd kodu, spotkania i poprawki — programiści systematycznie **niedoszacowują**. Szacuje osoba lub zespół, który wykona pracę.

## Przydział zadań

Kryteria:
- **kompetencje** — kto ma potrzebną wiedzę (frontend, backend, bazy, testy),
- **dostępność** i obciążenie — równomierny podział, bez przeciążania jednej osoby,
- **rozwój** — możliwość nauki nowych rzeczy (z mentorem),
- **zależności** — kto czeka na czyje wyniki,
- **ograniczenie „wąskich gardeł”** — wiedza nie powinna być tylko u jednej osoby (*bus factor*).

W Scrumie zespół **sam** wybiera zadania ze Sprint Backlogu (samoorganizacja), zamiast otrzymywać je od kierownika.

### Macierz RACI

Określa role przy każdym zadaniu:

| Litera | Rola |
|---|---|
| **R** — Responsible | **wykonuje** zadanie |
| **A** — Accountable | **odpowiada** za wynik i zatwierdza (dokładnie **jedna** osoba) |
| **C** — Consulted | jest **konsultowany** (opinia przed decyzją) |
| **I** — Informed | jest **informowany** o postępie/wyniku |

| Zadanie | Ania (backend) | Bartek (frontend) | Celina (tester) | Kierownik / PO |
|---|---|---|---|---|
| API zamówień | R, A | C | C | I |
| Widok koszyka | C | R, A | C | I |
| Plan testów | I | I | R | A |
| Wybór bramki płatności | C | C | I | A, R |

## Zależności i harmonogram

- zależności zapisuje się w narzędziu (Jira: „blokuje / jest blokowane przez”) lub na **diagramie Gantta**,
- **ścieżka krytyczna** — najdłuższy ciąg zależnych zadań; jej opóźnienie opóźnia cały projekt,
- prace niezależne wykonuje się **równolegle**,
- **umowa interfejsu** (np. ustalony format JSON API) pozwala frontendowi i backendowi pracować jednocześnie — frontend korzysta z atrapy, zanim API będzie gotowe.

## Śledzenie postępu

| Narzędzie | Do czego |
|---|---|
| **tablica Kanban/Scrum** (Jira, Trello, GitHub Projects, Azure Boards) | stan zadań: Do zrobienia → W toku → Przegląd → Gotowe |
| **daily stand-up** | codzienna synchronizacja, zgłaszanie blokad |
| **burndown chart** | czy zdążymy w sprincie |
| **diagram Gantta** | harmonogram i terminy dla klienta |
| **repozytorium i pull requesty** | faktyczny postęp kodu |

Sygnały ostrzegawcze: zadanie długo „w toku”, wiele zadań rozpoczętych naraz przez jedną osobę, rosnąca liczba błędów, ciche osoby na daily, praca w nadgodzinach.

## Zasady współpracy w zespole

- **wspólne standardy**: styl kodu, konwencje nazw, struktura projektu, komunikaty commitów, Definition of Done,
- **przegląd kodu** — każda zmiana oglądana przez drugą osobę (jakość + dzielenie się wiedzą),
- **programowanie w parach** przy trudnych zadaniach i wdrażaniu nowych osób,
- **dokumentacja** decyzji (README, wiki),
- **kanały komunikacji**: komunikator do szybkich pytań, zgłoszenia w Jirze, spotkania tylko z celem i notatką,
- **zgłaszanie problemów wcześnie** — blokada zgłoszona po godzinie, a nie po tygodniu,
- **szacunek i konstruktywna krytyka** (krytykujemy kod, nie ludzi),
- rozwiązywanie konfliktów rozmową, z mediacją lidera w razie potrzeby.

## Role w zespole programistycznym (przykład)

| Rola | Zadania |
|---|---|
| kierownik projektu / Product Owner | priorytety, kontakt z klientem, harmonogram, budżet |
| analityk biznesowy | wymagania, przypadki użycia |
| projektant UX/UI | makiety, prototypy, testy użyteczności |
| programista frontend / backend / mobile | implementacja |
| tester (QA) | plan testów, testy ręczne i automatyczne, zgłoszenia błędów |
| DevOps | CI/CD, środowiska, wdrożenia, monitoring |
| architekt / lider techniczny | decyzje techniczne, przegląd kodu, standardy |

W małym zespole jedna osoba pełni kilka ról.

## Na egzaminie

- Planowanie: zakres → **dekompozycja (WBS)** → szacowanie → zależności → przydział → harmonogram → śledzenie.
- Zadania małe, z jasnym wynikiem i kryteriami ukończenia; podział pionowy funkcji.
- Przydział według kompetencji, obciążenia i rozwoju; w Scrumie zespół sam wybiera zadania.
- **RACI**: Responsible, Accountable (jedna osoba), Consulted, Informed.
- Postęp: tablica zadań, daily, burndown, diagram Gantta.

## Sprawdź się

1. Co oznacza skrót WBS i do czego służy?
2. Dlaczego zadanie „Zrobić backend sklepu” jest źle zdefiniowane?
3. Co oznaczają litery R i A w macierzy RACI i ile osób może mieć rolę A przy jednym zadaniu?
4. Oblicz szacunek PERT dla zadania: optymistycznie 2 dni, najbardziej prawdopodobnie 4 dni, pesymistycznie 12 dni.
5. Jak frontend może pracować równolegle z backendem, zanim API będzie gotowe?

**Odpowiedzi:** 1. Work Breakdown Structure — hierarchiczny podział projektu na coraz mniejsze części, ułatwiający szacowanie, przydział i śledzenie pracy. 2. Jest zbyt duże i niekonkretne — brak jasnego wyniku i kryteriów ukończenia; trzeba je podzielić na małe zadania (np. „API produktów z filtrowaniem i testami”). 3. R (Responsible) — wykonuje zadanie, A (Accountable) — odpowiada za wynik i zatwierdza; rolę A ma dokładnie jedna osoba. 4. (2 + 4·4 + 12) / 6 = 30 / 6 = 5 dni. 5. Zespół ustala kontrakt API (adresy, format JSON), a frontend korzysta z atrapy (mock) zwracającej dane w tym formacie.$t0$),
  ($t0$inf04-scrum$t0$, $t0$**W skrócie:** **Scrum** to najpopularniejsze ramy pracy zwinnej (Agile). Zespół dostarcza produkt w krótkich, stałych iteracjach — **sprintach** (zwykle 1–4 tygodnie), a po każdym sprincie powstaje **działający przyrost** produktu. Są trzy **role** (Product Owner, Scrum Master, Developerzy), pięć **wydarzeń** (Sprint, Sprint Planning, **Daily Scrum** czyli daily stand-up, Sprint Review, Sprint Retrospective) i trzy **artefakty** (**Product Backlog**, Sprint Backlog, Increment). Scrum opiera się na przejrzystości, inspekcji i adaptacji.

## Role

| Rola | Odpowiedzialność |
|---|---|
| **Product Owner** (właściciel produktu) | maksymalizuje wartość produktu; zarządza **Product Backlogiem** — tworzy i porządkuje elementy według priorytetu; reprezentuje klienta i interesariuszy; decyduje, **co** robimy |
| **Scrum Master** | dba o przestrzeganie Scruma, usuwa **przeszkody** (impediments), prowadzi wydarzenia, wspiera zespół i organizację — nie jest szefem, tylko „liderem służebnym” |
| **Developerzy** (zespół deweloperski) | programiści, testerzy, projektanci — decydują, **jak** zrealizować pracę; samoorganizujący się, interdyscyplinarni, zwykle do ~10 osób |

Zespół Scrum nie ma podzespołów ani hierarchii — odpowiada wspólnie za wynik sprintu.

## Wydarzenia

| Wydarzenie | Kiedy / ile trwa (dla sprintu 1-miesięcznego, krótsze dla krótszych) | Cel |
|---|---|---|
| **Sprint** | 1–4 tygodnie, stała długość | kontener na wszystkie pozostałe wydarzenia; powstaje przyrost |
| **Sprint Planning** | na początku sprintu, do 8 h | ustalenie **celu sprintu** i wybór elementów z Product Backlogu → **Sprint Backlog** |
| **Daily Scrum** (daily stand-up) | **codziennie**, **do 15 minut**, ta sama pora i miejsce | synchronizacja zespołu, plan na najbliższy dzień, zgłoszenie przeszkód |
| **Sprint Review** | na koniec sprintu, do 4 h | **pokaz** przyrostu interesariuszom, zebranie opinii, aktualizacja backlogu |
| **Sprint Retrospective** | po Review, do 3 h | **jak** pracowaliśmy — co poprawić w procesie w następnym sprincie |

![Animacja: od Product Backlogu przez planowanie i sprint z codziennym Daily do przyrostu, przeglądu i retrospektywy](#wizualizacja-cykl-scruma)

### Daily Scrum — trzy klasyczne pytania

1. Co zrobiłem wczoraj, by przybliżyć zespół do celu sprintu?
2. Co zrobię dziś?
3. Czy coś mi **przeszkadza** (blokery)?

Zasady: krótko (stojąc — stąd „stand-up”), bez rozwiązywania problemów na spotkaniu (szczegóły po daily w mniejszym gronie), skupienie na **celu sprintu**, a nie raportowaniu szefowi.

### Retrospektywa — przykładowa forma

- **Co poszło dobrze?** (kontynuujemy)
- **Co poszło źle?** (zmieniamy)
- **Co spróbujemy w następnym sprincie?** (1–2 konkretne działania z osobą odpowiedzialną)

## Artefakty

### Product Backlog

Uporządkowana lista **wszystkiego, co może trafić do produktu**: funkcje (historyjki użytkownika), poprawki błędów, zadania techniczne, ulepszenia. Zarządza nim **Product Owner**. Elementy na górze są małe i dobrze opisane, na dole — ogólne. Lista żyje — ciągle się zmienia (**refinement** / pielęgnacja backlogu: doprecyzowanie, szacowanie, dzielenie dużych elementów).

Element backlogu to często **historyjka użytkownika**:

> Jako **klient** chcę **zapisać koszyk na później**, aby **dokończyć zakupy na innym urządzeniu**.
>
> Kryteria akceptacji: koszyk zalogowanego użytkownika jest zapisywany na serwerze; po zalogowaniu na innym urządzeniu widać te same produkty i ilości.

### Sprint Backlog

**Cel sprintu** + elementy wybrane z Product Backlogu na dany sprint + **plan** ich wykonania (zadania). Należy do Developerów, aktualizowany codziennie.

### Increment (przyrost)

Działająca, przetestowana wersja produktu po sprincie, spełniająca **Definition of Done** — mogłaby zostać wydana.

### Definition of Done (DoD)

Wspólna lista warunków, kiedy element uznaje się za **ukończony**, np.:
- kod przejrzany przez drugą osobę (code review),
- testy jednostkowe napisane i przechodzą,
- scalony z gałęzią główną, CI na zielono,
- przetestowany na środowisku testowym,
- dokumentacja zaktualizowana.

## Szacowanie i planowanie

- **Story points** — względna miara pracochłonności i złożoności (często ciąg Fibonacciego: 1, 2, 3, 5, 8, 13, 21), a nie godziny.
- **Planning poker** — każdy członek zespołu wybiera kartę z oszacowaniem jednocześnie; przy dużych różnicach dyskusja i ponowne głosowanie.
- **Velocity (prędkość)** — ile punktów zespół realizuje średnio w sprincie; pomaga planować kolejne sprinty.
- **Burndown chart** — wykres pozostałej pracy w sprincie; pokazuje, czy zespół zdąży.

```text
punkty
 40 |●
 30 |   ●  ●
 20 |         ●
 10 |            ●  ●
  0 |__________________●___ dni sprintu
      linia idealna ↘
```

## Tablica zadań (Scrum board)

```text
| Sprint Backlog | Do zrobienia | W toku | Do przeglądu | Gotowe |
|----------------|--------------|--------|--------------|--------|
```

Prowadzona w Jirze, Azure DevOps, GitHub Projects, Trello lub na fizycznej tablicy z karteczkami.

## Wartości i filary

**Filary empiryzmu**: **przejrzystość** (wszyscy widzą stan pracy), **inspekcja** (regularne sprawdzanie postępu), **adaptacja** (zmiana planu na podstawie wniosków).

**Wartości Scruma**: zaangażowanie, skupienie, otwartość, szacunek, odwaga.

## Scrum a inne podejścia

| | Scrum | Kanban | Kaskadowy |
|---|---|---|---|
| Iteracje | stałe sprinty | ciągły przepływ | brak (etapy po kolei) |
| Role | PO, SM, Developerzy | brak wymaganych ról | kierownik projektu, analitycy, programiści, testerzy |
| Zmiany | między sprintami (cel sprintu stały) | w dowolnym momencie | trudne |
| Metryka | velocity, burndown | czas przepływu, limity WIP | harmonogram, kamienie milowe |
| Działająca wersja | po każdym sprincie | ciągle | na końcu projektu |

## Typowe błędy

- daily jako długie spotkanie sprawozdawcze dla szefa,
- dokładanie nowych zadań w trakcie sprintu z pominięciem PO i zespołu,
- brak retrospektywy („nie mamy czasu”),
- Scrum Master jako kierownik wydający polecenia,
- „gotowe”, ale nieprzetestowane — brak Definition of Done.

## Na egzaminie

- Role: **Product Owner** (co i priorytety, backlog), **Scrum Master** (proces, przeszkody), **Developerzy** (jak).
- Sprint 1–4 tygodnie; po sprincie działający **przyrost**.
- **Daily** — codziennie, do 15 min: co zrobiłem, co zrobię, co mi przeszkadza.
- **Product Backlog** — uporządkowana lista wymagań (PO); **Sprint Backlog** — cel i zadania sprintu.
- Review (produkt, z interesariuszami) a Retrospektywa (proces, zespół).

## Sprawdź się

1. Kto w Scrumie ustala kolejność elementów w Product Backlogu?
2. Ile trwa Daily Scrum i jakie trzy pytania się na nim omawia?
3. Czym różni się Sprint Review od Sprint Retrospective?
4. Co to jest Definition of Done?
5. Zespół w trzech ostatnich sprintach zrealizował 21, 24 i 27 punktów. Ile punktów warto zaplanować na kolejny sprint?

**Odpowiedzi:** 1. Product Owner. 2. Do 15 minut; co zrobiłem wczoraj, co zrobię dziś, co mi przeszkadza. 3. Review dotyczy **produktu** — pokaz przyrostu interesariuszom i zebranie opinii; Retrospektywa dotyczy **sposobu pracy** zespołu i jego usprawnień. 4. Wspólnie ustalona lista warunków, które musi spełnić element, by uznać go za ukończony (np. przegląd kodu, testy, wdrożenie na środowisko testowe). 5. Ok. 24 punktów (średnia prędkość zespołu).$t0$),
  ($t0$inf04-egzamin-aplikacja$t0$, $t0$**W skrócie:** druga część zadania praktycznego to aplikacja z **interfejsem graficznym**: **mobilna** (.NET MAUI, Android Studio, React Native…), **desktopowa** (WinForms, WPF, JavaFX…) albo **webowa** (React lub Angular). Często arkusz pozwala **wybrać** technologię z listy. Aplikacja jest zwykle niewielka: formularz z kilkoma kontrolkami, obsługą zdarzeń, prostą logiką i walidacją (np. kalkulator, formularz zgłoszenia, licznik, galeria, lista zadań, dobór koloru). Ocenia się **zgodność wyglądu z opisem/makietą** (układ, kolory, czcionki, nazwy), **działanie** (zdarzenia, obliczenia, komunikaty) i **zrzuty ekranu**.

## Jak czytać wymagania

Arkusz opisuje (często z obrazem poglądowym):
- **układ**: kolejność i ułożenie elementów (pionowo, w rzędzie, w siatce),
- **kontrolki**: typy (pole tekstowe, przełącznik, suwak, lista, przycisk), **teksty**, **placeholdery**,
- **wygląd**: kolory (często w HEX, np. `#1565C0`), rozmiar czcionki, marginesy, wyrównanie, obrazy (pliki z arkusza),
- **zachowanie**: co ma się stać po kliknięciu/zmianie (obliczenie, komunikat, zmiana koloru, dodanie do listy),
- **walidację**: co sprawdzić i jaki komunikat pokazać,
- **zrzuty**: ile, w jakim stanie aplikacji, jakie nazwy plików.

Kryteria oceny zwykle są **binarne** (spełnione / niespełnione), np.: „przycisk ma tło `#1565C0`”, „po kliknięciu wyświetla się komunikat z imieniem”, „suwak ma zakres 0–255”.

## Wybór technologii

| Technologia | Kiedy dobra | Na co uważać |
|---|---|---|
| **.NET MAUI** (mobilna) | znasz C# i XAML | czas pierwszego uruchomienia emulatora — uruchom go **na początku egzaminu** |
| **WinForms** (desktop) | szybkie przeciąganie kontrolek, proste zdarzenia | dokładne kolory i nazwy w oknie Właściwości |
| **WPF** (desktop) | wolisz XAML i układy Grid/StackPanel | `Content` zamiast `Text` przy przycisku |
| **React** (web) | znasz JS/JSX, `useState` | `npm install`/`npm start` wymaga czasu; port 3000 (CRA) lub 5173 (Vite) |
| **Angular** (web) | znasz TypeScript i szablony | `ng serve` (port 4200), `FormsModule` dla `ngModel` |

Wybierz technologię, w której jesteś **najszybszy i najpewniejszy** — nie eksperymentuj na egzaminie.

## Przykład — .NET MAUI: dobór koloru suwakami

```xml
<VerticalStackLayout Padding="20" Spacing="12">
    <Label Text="Dobór koloru" FontSize="24" HorizontalOptions="Center"/>
    <Label x:Name="lblR" Text="R: 0"/>
    <Slider x:Name="sldR" Maximum="255" ValueChanged="OnZmiana"/>
    <Label x:Name="lblG" Text="G: 0"/>
    <Slider x:Name="sldG" Maximum="255" ValueChanged="OnZmiana"/>
    <Label x:Name="lblB" Text="B: 0"/>
    <Slider x:Name="sldB" Maximum="255" ValueChanged="OnZmiana"/>
    <BoxView x:Name="podglad" HeightRequest="100" Color="Black"/>
    <Button Text="Pobierz kolor" Clicked="OnPobierz" BackgroundColor="#1565C0" TextColor="White"/>
    <Label x:Name="lblWynik"/>
</VerticalStackLayout>
```

```csharp
private void OnZmiana(object? s, ValueChangedEventArgs e)
{
    int r = (int)sldR.Value, g = (int)sldG.Value, b = (int)sldB.Value;
    lblR.Text = $"R: {r}";
    lblG.Text = $"G: {g}";
    lblB.Text = $"B: {b}";
    podglad.Color = Color.FromRgb(r, g, b);
}

private void OnPobierz(object? s, EventArgs e)
{
    lblWynik.Text = $"rgb({(int)sldR.Value}, {(int)sldG.Value}, {(int)sldB.Value})";
}
```

## Przykład — React: formularz z walidacją

```javascript
import { useState } from "react";

function App() {
  const [imie, setImie] = useState("");
  const [kurs, setKurs] = useState("");
  const [wynik, setWynik] = useState("");

  const zapisz = (e) => {
    e.preventDefault();
    if (imie.trim() === "" || kurs === "") {
      setWynik("Uzupełnij wszystkie pola");
      return;
    }
    setWynik(`Zapisano: ${imie}, kurs: ${kurs}`);
    console.log(imie, kurs);              // arkusz czasem wymaga wypisania w konsoli
  };

  return (
    <form onSubmit={zapisz} className="container">
      <h2>Zapisy na kurs</h2>
      <label htmlFor="imie">Imię i nazwisko</label>
      <input id="imie" className="form-control" value={imie} onChange={(e) => setImie(e.target.value)} />
      <label htmlFor="kurs">Kurs</label>
      <select id="kurs" className="form-select" value={kurs} onChange={(e) => setKurs(e.target.value)}>
        <option value="">-- wybierz --</option>
        <option>Programowanie w C#</option>
        <option>Angular dla początkujących</option>
      </select>
      <button type="submit" className="btn btn-primary">Zapisz</button>
      <p>{wynik}</p>
    </form>
  );
}
export default App;
```

Jeśli arkusz wymaga **Bootstrapa**: `npm install bootstrap` i `import "bootstrap/dist/css/bootstrap.min.css";` w `index.js`/`main.jsx`.

## Przykład — WinForms: licznik z walidacją

```csharp
private int licznik = 0;

private void btnDodaj_Click(object sender, EventArgs e)
{
    if (!int.TryParse(txtIle.Text, out int ile) || ile <= 0)
    {
        MessageBox.Show("Podaj liczbę dodatnią", "Błąd", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        return;
    }
    licznik += ile;
    lblLicznik.Text = $"Stan: {licznik}";
    lblLicznik.ForeColor = licznik > 100 ? Color.Red : Color.Black;
}
```

## Wygląd — szczegóły, które są punktowane

- **kolory** dokładnie jak w arkuszu (HEX → w WinForms `ColorTranslator.FromHtml("#1565C0")`, w XAML `#1565C0`, w CSS/JSX `#1565C0`),
- **teksty** etykiet i przycisków **co do znaku** (wielkość liter, dwukropki),
- **kolejność** elementów i ich **ułożenie** (pionowo/poziomo/siatka),
- **czcionka** — rozmiar, pogrubienie,
- **obrazy** z plików dostarczonych w arkuszu (dodane do projektu: `Resources/Images` w MAUI — nazwy małymi literami; `public/` lub `src/` w React; właściwość `Image` w WinForms),
- **tytuł okna/strony**, ikona — jeśli wymagane,
- marginesy i wyrównanie, zgodnie z obrazem poglądowym.

## Zdarzenia i logika — typowe wymagania

| Wymaganie | Realizacja |
|---|---|
| po kliknięciu wyświetl komunikat | `DisplayAlert` (MAUI), `MessageBox.Show` (WinForms/WPF), `alert` lub tekst w stanie (React) |
| zmiana wartości suwaka aktualizuje etykietę | `ValueChanged` (MAUI), `Scroll`/`ValueChanged` (WinForms), `onChange` (React) |
| przełącznik zmienia widoczność/kolor | `Toggled` + `IsVisible` / `BackgroundColor` |
| dodanie elementu do listy | `ObservableCollection` + `CollectionView`, `ListBox.Items.Add`, `setLista([...lista, x])` |
| walidacja pól | sprawdzenie pustych pól, zakresów, formatu; komunikat |
| licznik kliknięć / polubień | zmienna w klasie lub `useState` |
| obliczenie (np. cena, BMI) | `TryParse` → obliczenie → wynik z formatowaniem `:F2` |

## Zrzuty ekranu

- uruchom aplikację w wymaganym środowisku (emulator, okno, przeglądarka),
- **stan aplikacji** zgodny z wymaganiem (np. „po wpisaniu danych i kliknięciu przycisku”),
- widoczne dane wejściowe **i** wynik,
- nazwa i format pliku dokładnie jak w arkuszu, zapis w folderze egzaminacyjnym.

## Plan pracy

1. Przeczytaj całe zadanie, obejrzyj obraz poglądowy, zanotuj kolory i teksty.
2. **Utwórz projekt** (w MAUI od razu uruchom emulator; w React — `npm install` w tle).
3. Zbuduj **układ** z kontrolkami i nazwami.
4. Ustaw **wygląd** (kolory, czcionki, obrazy).
5. Dodaj **zdarzenia i logikę**, potem walidację.
6. **Przetestuj** wszystkie wymagane zachowania.
7. Zrób **zrzuty**, dodaj **komentarze** wymagane w kodzie.
8. Sprawdź lokalizację plików i nazwy projektu.

## Na egzaminie

- Aplikacja mobilna / desktopowa / webowa — wybierz technologię, którą znasz najlepiej.
- Punktowane szczegóły: **układ, kolory HEX, teksty co do znaku, obrazy, zdarzenia, walidacja, zrzuty**.
- MAUI: uruchom emulator na początku; React: `npm start` → `localhost:3000`; Angular: `ng serve` → 4200.
- Działająca część rozwiązania też daje punkty — nie zostawiaj pustego projektu.

## Sprawdź się

1. Arkusz wymaga przycisku z tłem `#2E7D32`. Jak ustawisz to w WinForms, XAML i JSX?
2. Dlaczego przy wyborze .NET MAUI warto uruchomić emulator na samym początku egzaminu?
3. Jak w React wyświetlić komunikat pod formularzem zamiast okna `alert`?
4. Jakie dwa stany aplikacji zwykle pokazuje się na zrzutach ekranu?
5. Etykieta w arkuszu ma tekst „Imię:”, a w twojej aplikacji „imię”. Czy to ma znaczenie?

**Odpowiedzi:** 1. WinForms: `btn.BackColor = ColorTranslator.FromHtml("#2E7D32");`; XAML: `BackgroundColor="#2E7D32"` (MAUI) lub `Background="#2E7D32"` (WPF); JSX: `style={{ backgroundColor: "#2E7D32" }}`. 2. Bo pierwsze uruchomienie emulatora i wdrożenie aplikacji trwa długo — można w tym czasie pisać kod. 3. Zapisać komunikat w stanie (`useState`) i wyświetlić go w JSX, np. `<p>{wynik}</p>`. 4. Zwykle widok początkowy i widok po wykonaniu akcji (np. po wpisaniu danych i kliknięciu przycisku). 5. Tak — teksty ocenia się dokładnie; różnica wielkości liter lub brak dwukropka może oznaczać niezaliczenie kryterium.$t0$),
  ($t0$inf04-egzamin-arkusze$t0$, $t0$**W skrócie:** najskuteczniejsze przygotowanie do egzaminu INF.04 to **rozwiązywanie prawdziwych arkuszy** z poprzednich sesji: testów do części pisemnej (na czas, 40 pytań w 60 minut) i arkuszy praktycznych (pełne 180 minut, w docelowym środowisku). Źródłem oficjalnym jest **CKE** (Centralna Komisja Egzaminacyjna) i okręgowe komisje — publikują **informator**, przykładowe zadania, arkusze i **zasady oceniania** (kryteria). Dobre przygotowanie łączy: regularne testy, analizę własnych błędów, ćwiczenie szybkiego tworzenia projektów i powtórkę teorii z tej mapy.

## Źródła materiałów

| Źródło | Co zawiera |
|---|---|
| **CKE — strona egzaminu zawodowego** | informator o egzaminie, podstawa programowa, przykładowe arkusze, komunikaty (m.in. o dozwolonych materiałach i środowiskach) |
| **okręgowe komisje egzaminacyjne (OKE)** | arkusze z poprzednich sesji, czasem zasady oceniania |
| **serwisy z testami online** | bank pytań do części pisemnej z wyjaśnieniami, tryb „egzamin” na czas |
| **materiały szkolne** | arkusze próbne, zadania nauczyciela, ta mapa nauki z działami i teorią |
| **dokumentacja technologii** | Microsoft Learn (C#, .NET MAUI, WinForms), react.dev, angular.dev, MDN |
| **kursy i kanały edukacyjne** | omówienia arkuszy krok po kroku |

Ważne: sprawdzaj **aktualny komunikat CKE** o środowiskach i wersjach oprogramowania dostępnych na egzaminie oraz o tym, które technologie są dopuszczone w danej sesji.

## Oznaczenia arkuszy

Arkusz praktyczny ma oznaczenie typu `INF.04-01-23.06-SG`:
- `INF.04` — kwalifikacja,
- `01` — numer wariantu zadania,
- `23.06` — rok i miesiąc sesji (czerwiec 2023),
- `SG` / `SZ` / `SG-K`… — rodzaj arkusza/formuła (np. dla szkoły lub kursu).

Sesje: **zimowa** (styczeń–luty) i **letnia** (czerwiec–lipiec). Każda sesja ma kilka wariantów zadania praktycznego — warto przerobić wiele z nich, bo powtarzają się **typy** zadań.

## Plan przygotowań

### Część pisemna

1. **Test diagnostyczny** — rozwiąż jeden pełny test, sprawdź, z których działów tracisz punkty.
2. **Powtórka działów** z najsłabszymi wynikami (notatki „Teoria”, sekcje „Na egzaminie”).
3. **Regularne testy** — np. 2–3 razy w tygodniu po 40 pytań na czas.
4. **Zeszyt błędów** — zapisuj pytania, na które odpowiedziałeś źle, z wyjaśnieniem; powtarzaj je.
5. **Fragmenty kodu** — przepisz i uruchom kod z pytań „co wypisze”, żeby zrozumieć mechanizm.
6. Cel: stabilnie **powyżej 75–80%** w testach próbnych (zapas bezpieczeństwa nad progiem 50%).

### Część praktyczna

1. **Przygotuj warsztat**: zainstalowane i sprawdzone środowiska (Visual Studio z obciążeniami .NET desktop i MAUI, emulator, Node.js, VS Code), znajomość skrótów.
2. **Ćwicz szablony**: utworzenie projektu konsolowego i aplikacji graficznej w kilka minut, bez zaglądania do instrukcji.
3. **Typowe algorytmy na pamięć**: sortowanie bąbelkowe, przez wstawianie, wyszukiwanie liniowe i binarne, liczby pierwsze, NWD, palindrom, Cezar — w wybranym języku.
4. **Pełne arkusze na czas** — 180 minut, bez przerw, w warunkach jak na egzaminie (bez internetu, chyba że arkusz pozwala na dokumentację).
5. **Samoocena według zasad oceniania** — przejdź kryterium po kryterium; zobaczysz, gdzie tracisz punkty (nazwy, kolory, komentarze, zrzuty).
6. **Powtarzaj warianty** — kilka arkuszy z różnymi technologiami (mobile/desktop/web), aby wybrać tę, w której jesteś najszybszy.

## Przykładowy harmonogram (8 tygodni przed egzaminem)

| Tydzień | Część pisemna | Część praktyczna |
|---|---|---|
| 1 | test diagnostyczny, BHP, podstawy informatyki | konfiguracja środowisk, szablony projektów |
| 2 | projektowanie: struktury danych, algorytmy, złożoność | algorytmy konsolowe: sortowanie, wyszukiwanie |
| 3 | programowanie obiektowe | klasy w konsoli, rekurencja |
| 4 | aplikacje desktopowe i mobilne | 1–2 arkusze z aplikacją mobilną/desktopową |
| 5 | aplikacje webowe, asynchroniczność | 1–2 arkusze z aplikacją webową |
| 6 | testowanie, dokumentacja, angielski, Scrum, Git | dokumentacja: komentarze, zrzuty, opis środowiska |
| 7 | testy na czas — całość | 2 pełne arkusze na czas + samoocena |
| 8 | powtórka zeszytu błędów | 1 arkusz, powtórka najczęstszych błędów, odpoczynek przed egzaminem |

## Samoocena arkusza praktycznego — jak to robić

1. Po 180 minutach przerwij pracę (jak na egzaminie).
2. Otwórz **zasady oceniania** (lub przygotuj listę kryteriów na podstawie treści zadania).
3. Dla każdego kryterium zaznacz: spełnione / niespełnione — **bez naciągania**.
4. Policz procent; zapisz, które kryteria straciłeś i **dlaczego** (brak czasu, nieuwaga, brak wiedzy).
5. Dla przyczyn „brak wiedzy” — wróć do teorii; „nieuwaga” — dopisz punkt do własnej listy kontrolnej; „brak czasu” — ćwicz szybkość i kolejność pracy.

Przykładowe kryteria (w stylu zasad oceniania):
- „Funkcja sortująca ma nazwę zgodną z treścią i przyjmuje tablicę jako parametr”,
- „Sortowanie zrealizowane samodzielnie, bez funkcji bibliotecznych”,
- „Wynik wyświetlony w formacie: liczby oddzielone spacjami”,
- „Przycisk ma kolor tła `#1565C0` i biały tekst”,
- „Po kliknięciu przycisku wyświetla się komunikat zawierający dane z formularza”,
- „Zrzut ekranu aplikacji konsolowej zapisany jako konsola.png”,
- „Opis środowiska zawiera nazwę i wersję IDE”.

## Dzień egzaminu

- **dokument tożsamości**, czarny długopis, wypoczęcie; przyjdź wcześniej,
- zapoznaj się z **instrukcją** i stanowiskiem; sprawdź, czy działa środowisko (zgłoś problemy przed startem),
- w części praktycznej: przeczytaj cały arkusz, zaplanuj czas, **zapisuj często**,
- zachowaj spokój przy błędzie — oddziel problem, przejdź dalej, wróć później,
- na koniec — lista kontrolna: nazwy, foldery, zrzuty, komentarze, opis środowiska.

## Najczęstsze przyczyny niezdania części praktycznej

1. **Niedokładne czytanie arkusza** — inne nazwy, kolory, teksty, formaty.
2. **Brak dokumentacji** lub zrzutów zostawionych „na koniec”.
3. **Utknięcie** na jednym problemie przez godzinę.
4. **Nieznajomość środowiska** — długie szukanie opcji, problemy z emulatorem.
5. **Kod, który się nie kompiluje** w momencie oddania.

Każdy z nich eliminuje się **ćwiczeniem pełnych arkuszy** i własną listą kontrolną.

## Na egzaminie

- Oficjalne źródło: **CKE/OKE** — informator, arkusze, zasady oceniania, komunikaty o środowiskach.
- Pisemny: regularne testy na czas, zeszyt błędów, cel ≥ 75% w próbach.
- Praktyczny: pełne arkusze w 180 minut + samoocena według kryteriów.
- Typowe algorytmy i szablony projektów opanowane na pamięć.
- Najczęstsze straty: nieuwaga przy nazwach/kolorach, brak zrzutów i opisu środowiska.

## Sprawdź się

1. Co oznacza oznaczenie arkusza `INF.04-02-24.01-SG` (część z datą)?
2. Gdzie szukać oficjalnych informacji o dopuszczonych środowiskach programistycznych na egzaminie?
3. Po co przy rozwiązywaniu arkuszy próbnych korzystać z zasad oceniania?
4. Wynik testów próbnych z części pisemnej to 55%. Czy to bezpieczny poziom? Co zrobić?
5. Wymień trzy najczęstsze przyczyny utraty punktów w części praktycznej.

**Odpowiedzi:** 1. Kwalifikacja INF.04, wariant zadania 02, sesja styczeń 2024 (24.01), oznaczenie rodzaju arkusza SG. 2. W komunikatach i informatorze CKE (oraz OKE) dla danej sesji. 3. Żeby ocenić pracę tak jak egzaminator, kryterium po kryterium, i dokładnie zobaczyć, gdzie traci się punkty. 4. Nie — to niewielki zapas nad progiem 50%; trzeba przeanalizować błędy, powtórzyć słabe działy i ćwiczyć do stabilnego wyniku ok. 75–80%. 5. Np. niedokładne odwzorowanie wymagań (nazwy, kolory, teksty), brak zrzutów/dokumentacji, kod niekompilujący się lub nieukończony z powodu złego zarządzania czasem.$t0$),
  ($t0$inf04-egzamin-dokumentacja$t0$, $t0$**W skrócie:** trzecia część zadania praktycznego to **dokumentacja obu aplikacji** — konsolowej i graficznej. Składa się z **komentarzy w kodzie** (nagłówki funkcji/klas według wzoru z arkusza), **zrzutów ekranu** pokazujących działanie (wymagane nazwy i formaty plików) oraz **opisu środowiska** (system operacyjny, IDE, język, framework — z wersjami) w pliku tekstowym lub dokumencie. Czasem dochodzi krótki opis testów lub instrukcja. To zwykle **najłatwiejsze punkty** egzaminu — tracone wyłącznie przez pośpiech i nieuwagę.

## Elementy dokumentacji na egzaminie

| Element | Co sprawdza egzaminator |
|---|---|
| **komentarz nagłówkowy funkcji** (aplikacja konsolowa) | obecność przy wymaganej funkcji, zgodność z wzorem: nazwa, opis, parametry, typ zwracany, autor |
| **komentarz klasy / komponentu** (jeśli wymagany) | opis klasy, pól, metod |
| **zrzut(y) ekranu aplikacji konsolowej** | widoczny wynik działania programu na danych z zadania |
| **zrzut(y) ekranu aplikacji graficznej** | wymagane stany aplikacji (np. przed i po kliknięciu), czytelność |
| **nazwy i formaty plików** | np. `konsola.png`, `aplikacja1.jpg` — dokładnie jak w arkuszu |
| **opis środowiska** | system, IDE, język, framework/biblioteka — **z wersjami**; emulator, przeglądarka |
| **lokalizacja plików** | folder egzaminacyjny (np. nazwany numerem PESEL), podfoldery wskazane w arkuszu |

## Komentarz nagłówkowy — wzór

Arkusz podaje wzór, który trzeba odtworzyć, np.:

```text
/*****************************************************
 nazwa funkcji: <nazwa>
 opis funkcji: <co robi funkcja>
 parametry: <nazwa parametru - opis>
 zwracany typ i opis: <typ - opis zwracanej wartości>
 autor: <numer PESEL / numer zdającego>
*****************************************************/
```

Wypełniony:

```csharp
/*****************************************************
 nazwa funkcji: ZnajdzMaksimum
 opis funkcji: wyszukuje największą wartość w tablicy liczb całkowitych
 parametry: tablica - tablica liczb całkowitych, niepusta
 zwracany typ i opis: int - największa wartość w tablicy
 autor: 00000000000
*****************************************************/
static int ZnajdzMaksimum(int[] tablica) { ... }
```

Zasady:
- komentarz **bezpośrednio nad** funkcją, której dotyczy,
- **wszystkie** parametry wymienione z nazwami jak w kodzie,
- typ zwracany zgodny z kodem (dla `void` — „brak”),
- opis **konkretny** („sortuje tablicę rosnąco metodą bąbelkową”), a nie „funkcja”.

W JavaScripcie/React — analogicznie w `/* ... */` lub JSDoc nad funkcją/komponentem; w Pythonie — `"""docstring"""` lub `#`.

## Zrzuty ekranu — technika i kontrola

| Czynność | Jak |
|---|---|
| zrzut aktywnego okna | `Alt+PrtScn` → wklej do Painta (`Ctrl+V`) → Zapisz jako |
| zrzut fragmentu | `Win+Shift+S` → zaznacz → kliknij powiadomienie → Zapisz |
| emulator Androida | ikona aparatu na pasku emulatora (zapis do wskazanego folderu) |
| przeglądarka | `Win+Shift+S` lub narzędzia deweloperskie: `Ctrl+Shift+P` → „Capture screenshot” |

Przed zapisaniem sprawdź:
- [ ] widać **dane wejściowe i wynik** (w konsoli — cały wynik, bez obcięcia),
- [ ] aplikacja jest w **wymaganym stanie** (np. po kliknięciu „Zapisz”),
- [ ] **format** (PNG/JPG) i **nazwa** zgodne z arkuszem — włącz w Eksploratorze widoczność rozszerzeń (Widok → Rozszerzenia nazw plików), żeby nie powstało `konsola.png.png`,
- [ ] plik jest w **folderze egzaminacyjnym**,
- [ ] obraz jest **czytelny** (nie za mały, nie rozmazany).

## Opis środowiska

Najczęściej plik tekstowy (np. `egzamin.txt`) z treścią w stylu:

```text
Zadanie 1 – aplikacja konsolowa
System operacyjny: Windows 11 Pro 64-bit, wersja 23H2
Środowisko programistyczne: Microsoft Visual Studio Community 2022 (17.10)
Język programowania: C# 12, platforma .NET 8.0

Zadanie 2 – aplikacja mobilna
Środowisko programistyczne: Microsoft Visual Studio Community 2022 (17.10)
Framework: .NET MAUI (.NET 8.0)
Emulator: Pixel 5, Android 13.0 (API 33)

Testy: aplikację konsolową uruchomiono dla tablicy 10 losowych liczb;
aplikację mobilną sprawdzono dla poprawnych i pustych danych (komunikat o błędzie).
```

Gdzie sprawdzić wersje — szybka ściąga:

| Co | Gdzie |
|---|---|
| Windows | `Win+R` → `winver` |
| Visual Studio | Pomoc → Informacje o programie |
| VS Code | Pomoc → Informacje |
| .NET | terminal: `dotnet --version` |
| Node.js / npm | `node -v`, `npm -v` |
| React / Angular | `package.json` → dependencies; `ng version` |
| Java / JDK | `java -version` |
| C++ (MinGW) | `g++ --version` |
| Python | `python --version` |
| IntelliJ / Android Studio | Help → About |
| emulator Androida | Device Manager: nazwa urządzenia i poziom API |

Jeśli arkusz każe napisać opis w **edytorze tekstu** (dokument), zachowaj wymagane elementy formatowania (np. nagłówek, lista) i zapisz w żądanym formacie (DOCX, ODT, PDF).

## Dokumentacja testów (jeśli wymagana)

Krótki opis: **co** testowano, **jakie dane** podano, **jaki był wynik**, czy zgodny z oczekiwanym.

| Test | Dane | Oczekiwany wynik | Wynik |
|---|---|---|---|
| sortowanie tablicy | 5, 2, 9, 1 | 1, 2, 5, 9 | zgodny |
| puste pole imienia | „” | komunikat „Uzupełnij pola” | zgodny |

## Lista kontrolna na koniec egzaminu

- [ ] każda wymagana funkcja/klasa ma komentarz zgodny ze wzorem,
- [ ] wszystkie wymagane zrzuty istnieją, mają właściwe nazwy i formaty,
- [ ] plik z opisem środowiska zawiera **nazwy i wersje** wszystkich wymaganych elementów,
- [ ] kod źródłowy obu aplikacji jest w folderze egzaminacyjnym (cały projekt lub wskazane pliki),
- [ ] projekty się kompilują, pliki są zapisane (brak gwiazdki „niezapisane” w IDE),
- [ ] brak zbędnych dużych katalogów, jeśli arkusz każe ich nie kopiować (np. `node_modules`, `bin`, `obj`).

## Typowe błędy

| Błąd | Skutek |
|---|---|
| komentarz tylko przy jednej z wymaganych funkcji | część punktów |
| w komentarzu inne parametry niż w kodzie (po zmianie kodu) | kryterium niezaliczone |
| „Visual Studio” bez wersji | kryterium niezaliczone |
| zrzut sprzed kliknięcia zamiast po | kryterium niezaliczone |
| `aplikacja.jpg` zamiast `aplikacja1.jpg` | kryterium niezaliczone |
| pliki zapisane na pulpicie, nie w folderze egzaminacyjnym | praca może nie zostać oceniona |

## Na egzaminie

- Dokumentacja = **komentarze w kodzie + zrzuty ekranu + opis środowiska (z wersjami)**.
- Komentarz nagłówkowy dokładnie według wzoru z arkusza, zgodny z kodem.
- Zrzuty: wymagany stan aplikacji, nazwa, format, folder.
- Wersje: `winver`, „Informacje o programie” w IDE, `dotnet --version`, `node -v`, `package.json`.
- Zostaw 10–15 minut na sprawdzenie wszystkiego z listy kontrolnej.

## Sprawdź się

1. Z jakich trzech elementów składa się zwykle dokumentacja w części praktycznej INF.04?
2. Jakie informacje zawiera komentarz nagłówkowy funkcji?
3. Jak szybko sprawdzić wersję systemu Windows i wersję zainstalowanego .NET?
4. Zapisałeś zrzut jako `konsola.png`, a w folderze widać plik `konsola.png.png`. Co się stało i jak tego uniknąć?
5. Zmieniłeś funkcję, dodając drugi parametr. O czym musisz pamiętać w dokumentacji?

**Odpowiedzi:** 1. Komentarze w kodzie, zrzuty ekranu działania aplikacji, opis środowiska (system, IDE, język, framework z wersjami). 2. Nazwę funkcji, opis działania, parametry z opisem, zwracany typ z opisem, autora (np. numer zdającego). 3. `winver` (Win+R) oraz `dotnet --version` w terminalu. 4. Rozszerzenia plików były ukryte i dopisano „.png” do nazwy, a program dodał je drugi raz; trzeba włączyć widoczność rozszerzeń w Eksploratorze i wpisywać samą nazwę. 5. Zaktualizować komentarz nagłówkowy — dopisać nowy parametr z opisem, żeby komentarz był zgodny z kodem.$t0$),
  ($t0$inf04-egzamin-konsola$t0$, $t0$**W skrócie:** część praktyczna INF.04 to jeden arkusz (zwykle **180 minut**, próg **75%**) z kilkoma zadaniami; pierwsze to najczęściej **aplikacja konsolowa** realizująca **algorytm**: sortowanie, wyszukiwanie, liczby pierwsze, NWD, szyfr, operacje na tablicach, napisach lub prostej klasie. Arkusz precyzyjnie określa **język** (zwykle do wyboru: C#, C++, Java, Python), **nazwy funkcji i klas**, **parametry**, **sposób wczytywania i wypisywania** danych, wymagane **komentarze** i często **zakaz** używania gotowych funkcji bibliotecznych. Punkty zdobywa się za każde spełnione kryterium — liczy się dokładność.

## Typowe zadania konsolowe

| Kategoria | Przykłady |
|---|---|
| **tablice** | wypełnienie liczbami losowymi, wyświetlenie, suma, średnia, min/max, zliczanie, odwrócenie |
| **sortowanie** | bąbelkowe, przez wybieranie, przez wstawianie, quicksort — **samodzielnie zaimplementowane** |
| **wyszukiwanie** | liniowe (z wartownikiem), binarne, wszystkie wystąpienia |
| **liczby** | pierwsze, sito Eratostenesa, NWD/NWW, silnia, Fibonacci, liczby doskonałe, systemy liczbowe |
| **napisy** | palindrom, odwracanie, zliczanie samogłosek, szyfr Cezara, zamiana wielkości liter |
| **klasy** | klasa z polami, konstruktorem i metodami (np. `Osoba`, `Prostokat`, `Kalkulator`), licznik obiektów, dziedziczenie |
| **rekurencja** | silnia, Fibonacci, NWD, potęga, suma cyfr |

## Jak czytać arkusz — lista kontrolna

Przed pisaniem kodu podkreśl w treści:
- [ ] **język** i środowisko (np. „w języku C#, C++ lub Java”),
- [ ] **nazwy**: funkcji/metod, klas, zmiennych, plików (np. `Program.cs`, folder `konsola`),
- [ ] **parametry i typ zwracany** każdej funkcji,
- [ ] **dane wejściowe**: losowane (z jakiego zakresu, ile), wczytywane z klawiatury (jaki komunikat), stałe w kodzie,
- [ ] **format wyjścia** — dokładne komunikaty, separatory, kolejność,
- [ ] **ograniczenia**: „bez użycia funkcji sortujących z biblioteki”, „funkcja ma być rekurencyjna”,
- [ ] **komentarze**: przy której funkcji, według jakiego wzoru,
- [ ] **zrzut ekranu** — nazwa pliku, co ma być widoczne,
- [ ] **zasady dobrej praktyki** — czytelne nazwy, wcięcia.

## Szablon rozwiązania (C#)

```csharp
using System;

namespace Konsola
{
    internal class Program
    {
        /*************************************************
         nazwa funkcji: SortujBabelkowo
         opis funkcji: sortuje tablicę rosnąco metodą bąbelkową
         parametry: tab - tablica liczb całkowitych
         zwracany typ i opis: brak, tablica sortowana w miejscu
         autor: 00000000000
        *************************************************/
        static void SortujBabelkowo(int[] tab)
        {
            for (int i = 0; i < tab.Length - 1; i++)
                for (int j = 0; j < tab.Length - 1 - i; j++)
                    if (tab[j] > tab[j + 1])
                    {
                        int tmp = tab[j];
                        tab[j] = tab[j + 1];
                        tab[j + 1] = tmp;
                    }
        }

        static void Wypisz(int[] tab)
        {
            Console.WriteLine(string.Join(" ", tab));
        }

        static void Main(string[] args)
        {
            Random rnd = new Random();
            int[] liczby = new int[10];
            for (int i = 0; i < liczby.Length; i++)
                liczby[i] = rnd.Next(1, 101);          // zakres 1–100 (górna granica wyłączna!)

            Console.WriteLine("Przed sortowaniem:");
            Wypisz(liczby);
            SortujBabelkowo(liczby);
            Console.WriteLine("Po sortowaniu:");
            Wypisz(liczby);
        }
    }
}
```

## Wczytywanie danych — bezpiecznie

```csharp
static int WczytajLiczbe(string komunikat, int min, int max)
{
    int n;
    Console.Write(komunikat);
    while (!int.TryParse(Console.ReadLine(), out n) || n < min || n > max)
        Console.Write($"Podaj liczbę całkowitą z zakresu {min}–{max}: ");
    return n;
}
```

```cpp
// C++
int n;
cout << "Podaj liczbe: ";
while (!(cin >> n)) {
    cin.clear();
    cin.ignore(10000, '\n');
    cout << "To nie liczba, sprobuj ponownie: ";
}
```

Jeśli arkusz nie wymaga walidacji, nie komplikuj — ale też nie pozwól, by program się wysypał na przykładowych danych z arkusza.

## Zadanie z klasą

```csharp
/*************************************************
 klasa: Osoba
 opis: przechowuje dane osoby i zlicza utworzone obiekty
 pola: id, imie, licznik (statyczne)
 metody: Przedstaw, Powitaj
 autor: 00000000000
*************************************************/
class Osoba
{
    private static int licznik = 0;
    private readonly int id;
    private readonly string imie;

    public Osoba(string imie)
    {
        licznik++;
        id = licznik;
        this.imie = imie;
    }

    public Osoba(Osoba inna) : this(inna.imie) { }     // konstruktor kopiujący

    public void Przedstaw() => Console.WriteLine($"Osoba nr {id}: {imie}");
    public static int Licznik => licznik;
}
```

Czytaj dokładnie, czy pole ma być **prywatne/chronione**, czy metoda ma **zwracać** wartość czy **wypisywać** — to osobne kryteria.

## Najczęstsze błędy kosztujące punkty

| Błąd | Skutek |
|---|---|
| inne nazwy funkcji/klas niż w arkuszu | kryterium niezaliczone |
| użycie `Array.Sort`, `Reverse`, `Math.Pow` mimo zakazu | algorytm niezaliczony |
| `rnd.Next(1, 100)` zamiast `Next(1, 101)` dla zakresu 1–100 | zły zakres losowania |
| brak komentarza nagłówkowego lub niezgodny z kodem | utrata punktów za dokumentację |
| inny format wyjścia (brak spacji, inna kolejność) | kryterium niezaliczone |
| dzielenie całkowite przy średniej | zły wynik |
| pętla `<=` przy indeksach | wyjątek / wynik ze śmieciami |
| program nie kompiluje się | utrata większości punktów za zadanie |
| brak zrzutu ekranu lub zła nazwa pliku | utrata punktów w dokumentacji |
| zapis projektu w złym folderze | sprawdzający może nie znaleźć pracy |

## Organizacja czasu w części praktycznej

Przykładowy podział 180 minut:

| Czas | Zadanie |
|---|---|
| 10 min | czytanie całego arkusza, plan |
| 40–50 min | aplikacja konsolowa + testy + zrzut |
| 80–90 min | aplikacja mobilna/desktopowa/webowa + zrzuty |
| 15–20 min | dokumentacja (opis środowiska, komentarze, sprawdzenie plików) |
| 10 min | rezerwa — kontrola nazw, folderów, kompilacji |

Zasady:
- **zapisuj często** (`Ctrl+S`, `Ctrl+Shift+S`) i sprawdzaj, czy projekt się kompiluje,
- nie zostawiaj dokumentacji na ostatnią chwilę — punkty za zrzuty i opis są „łatwe”,
- jeśli coś nie działa — zrób to, co da się zrobić dobrze, i przejdź dalej; częściowe rozwiązanie też jest punktowane.

## Testowanie przed oddaniem

- uruchom program **na danych z arkusza** i na kilku własnych (w tym brzegowych: 0, 1, wartości maksymalne),
- porównaj **dokładny** format wyjścia z przykładem,
- sprawdź, czy program **nie kończy się wyjątkiem** przy typowych danych,
- `Ctrl+F5` — konsola nie zamyka się od razu, łatwiej zrobić zrzut.

## Na egzaminie

- Zadanie 1: **aplikacja konsolowa z algorytmem**, w wybranym języku z listy w arkuszu.
- **Nazwy, parametry, format wyjścia i komentarze — dokładnie jak w arkuszu.**
- Algorytm napisany samodzielnie, gdy arkusz zabrania funkcji bibliotecznych.
- `Random.Next(a, b)` — górna granica wyłączna.
- Kompilacja, test na danych z arkusza, zrzut ekranu o wymaganej nazwie.

## Sprawdź się

1. Arkusz wymaga liczb losowych z zakresu 10–50. Jak je wylosować w C#?
2. Wymień pięć rzeczy, które trzeba wyczytać z arkusza przed rozpoczęciem pisania kodu.
3. Dlaczego nie warto zostawiać zrzutów ekranu i dokumentacji na sam koniec egzaminu?
4. Arkusz każe napisać funkcję `CzyPierwsza(int n)` zwracającą `bool`. Czy wystarczy, że funkcja wypisze „TAK”/„NIE”?
5. Program liczy średnią z tablicy `int[]` i wypisuje 4 zamiast 4,5. Co jest przyczyną?

**Odpowiedzi:** 1. `rnd.Next(10, 51)`. 2. Np. język, nazwy funkcji/klas, parametry i typ zwracany, sposób uzyskania danych (losowanie/wczytanie), format wyjścia, ograniczenia (zakaz funkcji bibliotecznych, rekurencja), wymagania co do komentarzy i zrzutów. 3. Bo to pewne punkty, a pod koniec może zabraknąć czasu — brak zrzutu lub opisu oznacza utratę punktów mimo działającego kodu. 4. Nie — funkcja ma zwracać wartość logiczną (`return true/false`), wypisywanie to inna czynność i kryterium może nie zostać zaliczone. 5. Dzielenie całkowite (`int / int`) — trzeba rzutować sumę na `double`.$t0$),
  ($t0$inf04-egzamin-pisemny$t0$, $t0$**W skrócie:** część pisemna egzaminu zawodowego z kwalifikacji INF.04 to **test komputerowy**: **40 zadań zamkniętych** (jednokrotnego wyboru — cztery odpowiedzi, jedna poprawna), **60 minut**. Aby ją zdać, trzeba uzyskać **co najmniej 50% punktów**, czyli minimum **20 poprawnych odpowiedzi**. Pytania obejmują efekty kształcenia ze wszystkich jednostek kwalifikacji — od BHP, przez projektowanie i programowanie obiektowe, aplikacje desktopowe, mobilne i webowe, po testowanie, język angielski zawodowy i pracę zespołową. Najwięcej pytań dotyczy jednostek związanych z programowaniem i projektowaniem.

## Organizacja

| Element | Część pisemna |
|---|---|
| forma | test **elektroniczny** na komputerze (w systemie egzaminacyjnym), zadania losowane z banku |
| liczba zadań | **40** |
| rodzaj zadań | zamknięte, **jednokrotnego wyboru** (A, B, C, D) |
| czas | **60 minut** |
| próg zaliczenia | **50%** — co najmniej 20 punktów |
| punktacja | 1 pkt za poprawną odpowiedź, brak punktów ujemnych |

Wynik części pisemnej podaje się w procentach; razem z częścią praktyczną (próg **75%**) decyduje o uzyskaniu **certyfikatu kwalifikacji**. Każdą część można powtarzać niezależnie.

**Brak punktów ujemnych** → **zawsze zaznacz odpowiedź**, nawet zgadując.

## Zakres — jednostki efektów INF.04

| Jednostka | Zakres | Przykładowe tematy pytań |
|---|---|---|
| **INF.04.1** BHP | ergonomia, przepisy, pierwsza pomoc | odległość od monitora, przerwy, gaśnica do urządzeń elektrycznych, RKO |
| **INF.04.2** Podstawy informatyki | systemy liczbowe, kodowanie, sieci | zamiana BIN/HEX, kolor `#RRGGBB`, ASCII/UTF-8, porty, HTTP |
| **INF.04.3** Projektowanie oprogramowania | struktury danych, algorytmy, złożoność, cykl życia, wzorce, prawo | stos/kolejka, sortowania, Big O, model kaskadowy/spiralny, licencje |
| **INF.04.4** Programowanie obiektowe | klasy, dostęp, dziedziczenie, polimorfizm, wyjątki | wynik fragmentu kodu, modyfikatory, konstruktory, metody wirtualne |
| **INF.04.5** Aplikacje desktopowe | kontrolki, zdarzenia, okna | okno modalne, zdarzenie klawiatury, właściwości kontrolek |
| **INF.04.6** Aplikacje mobilne | XAML, layouty, binding, platformy | Entry/Switch/Slider, Grid/StackLayout, OnPlatform |
| **INF.04.7** Aplikacje webowe | React/Angular, asynchroniczność, JSON | useState, props, port 3000/4200, Promise, `fetch` |
| **INF.04.8** Testowanie i dokumentowanie | debugowanie, testy jednostkowe, dokumentacja | F9/F10/F11, `expect(...).toBe`, `[Fact]`, rodzaje testów |
| **INF.04.9** Język obcy zawodowy | dokumentacja, nazwy algorytmów | znaczenie fragmentu dokumentacji, *binary search* |
| **INF.04.10** Kompetencje personalne i społeczne | komunikacja, klient | parafraza, aktywne słuchanie |
| **INF.04.11** Organizacja pracy zespołu | Git, Scrum, planowanie | daily, backlog, commit, gałęzie |

Dokładny rozkład pytań między jednostki i przykładowe testy publikuje **CKE** (informator o egzaminie, arkusze z poprzednich sesji) — warto sprawdzić aktualną wersję przed egzaminem.

## Typy pytań, na które trzeba być gotowym

1. **„Co wypisze kod?”** — fragment w C#, C++, Javie lub JavaScripcie; trzeba prześledzić pętlę, rekurencję, przekazywanie parametrów, dzielenie całkowite, indeksy od 0.
2. **Uzupełnij kod** — która instrukcja da oczekiwany wynik.
3. **Znajdź błąd** — dlaczego kod nie działa (brak `break`, `=` zamiast `==`, wyjście poza tablicę).
4. **Definicje i pojęcia** — hermetyzacja, polimorfizm, iterator, LIFO, wzorzec fasady.
5. **Obliczenia** — zamiana systemów liczbowych, złożoność, kolory HEX.
6. **Narzędzia** — skróty debuggera, polecenia npm/dotnet/git, porty serwerów deweloperskich.
7. **Angielski** — tłumaczenie fragmentu dokumentacji lub komunikatu błędu.
8. **Sytuacje zawodowe** — rozmowa z klientem, rola w Scrumie, BHP.

### Przykład — śledzenie kodu

```csharp
int s = 0;
for (int i = 1; i <= 10; i += 3)
    s += i;
Console.Write(s);
```

`i` = 1, 4, 7, 10 → suma **22**. Pułapki: krok pętli, warunek `<=`, wartość końcowa.

### Przykład — rekurencja

```csharp
int F(int n) => n <= 1 ? 1 : n + F(n - 2);
Console.Write(F(7));
```

F(7) = 7 + F(5) = 7 + 5 + F(3) = 7 + 5 + 3 + F(1) = 7 + 5 + 3 + 1 = **16**.

## Strategia rozwiązywania

1. **Najpierw pytania łatwe** — szybko zbierz pewne punkty; trudne oznacz i wróć do nich.
2. Czas: 60 minut na 40 pytań = **1,5 minuty na pytanie** — nie utknij na jednym.
3. **Czytaj dokładnie** — słowa „NIE”, „błędnie”, „najlepiej”, „wyłącznie”, „wszystkie”.
4. Przy kodzie **zapisz na kartce** wartości zmiennych w kolejnych krokach.
5. **Eliminuj** odpowiedzi na pewno błędne — przy dwóch pozostałych szansa trafienia rośnie do 50%.
6. Pierwsza intuicja zwykle jest dobra — zmieniaj odpowiedź tylko z konkretnego powodu.
7. Na końcu **sprawdź, czy wszystkie pytania mają odpowiedź**.

## Jak się przygotować

- **Arkusze i testy z poprzednich lat** (strona CKE, serwisy z testami online) — rozwiązuj na czas, analizuj błędy.
- **Notatki z działów** tej mapy — sekcje „Na egzaminie” i „Sprawdź się”.
- Pisz i uruchamiaj krótkie programy — „co wypisze kod” najłatwiej zrozumieć, sprawdzając w praktyce.
- Powtarzaj **pojęcia teoretyczne** (filary OOP, modele cyklu życia, rodzaje testów, Scrum) i **liczby** (porty, progi BHP, złożoności).
- Ucz się w krótkich sesjach regularnie zamiast jednej długiej przed egzaminem; wysypiaj się.

## Na egzaminie

- **40 pytań, 60 minut, próg 50% (20 pkt)**; brak punktów ujemnych — zaznacz każdą odpowiedź.
- Zakres: wszystkie jednostki INF.04.1–INF.04.11, z przewagą programowania i projektowania.
- Do zdania kwalifikacji potrzebna też część praktyczna (próg 75%).
- Śledź kod na kartce; czytaj uważnie zaprzeczenia w treści.

## Sprawdź się

1. Ile pytań i ile czasu ma część pisemna INF.04 i ile trzeba odpowiedzieć poprawnie, by zdać?
2. Czy w teście są punkty ujemne za błędne odpowiedzi i co z tego wynika?
3. Co wypisze `int x = 17; Console.Write(x / 5 + x % 5);`?
4. Ile średnio czasu masz na jedno pytanie?
5. Jaki próg trzeba osiągnąć w części praktycznej, by uzyskać certyfikat kwalifikacji?

**Odpowiedzi:** 1. 40 pytań, 60 minut, co najmniej 20 poprawnych odpowiedzi (50%). 2. Nie — dlatego warto zaznaczyć odpowiedź w każdym pytaniu, nawet zgadując. 3. 5 (17 / 5 = 3, 17 % 5 = 2). 4. Ok. 1,5 minuty. 5. Co najmniej 75%.$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;

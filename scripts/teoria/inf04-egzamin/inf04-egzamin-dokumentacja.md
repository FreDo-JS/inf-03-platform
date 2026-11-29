**W skrócie:** trzecia część zadania praktycznego to **dokumentacja obu aplikacji** — konsolowej i graficznej. Składa się z **komentarzy w kodzie** (nagłówki funkcji/klas według wzoru z arkusza), **zrzutów ekranu** pokazujących działanie (wymagane nazwy i formaty plików) oraz **opisu środowiska** (system operacyjny, IDE, język, framework — z wersjami) w pliku tekstowym lub dokumencie. Czasem dochodzi krótki opis testów lub instrukcja. To zwykle **najłatwiejsze punkty** egzaminu — tracone wyłącznie przez pośpiech i nieuwagę.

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

**Odpowiedzi:** 1. Komentarze w kodzie, zrzuty ekranu działania aplikacji, opis środowiska (system, IDE, język, framework z wersjami). 2. Nazwę funkcji, opis działania, parametry z opisem, zwracany typ z opisem, autora (np. numer zdającego). 3. `winver` (Win+R) oraz `dotnet --version` w terminalu. 4. Rozszerzenia plików były ukryte i dopisano „.png” do nazwy, a program dodał je drugi raz; trzeba włączyć widoczność rozszerzeń w Eksploratorze i wpisywać samą nazwę. 5. Zaktualizować komentarz nagłówkowy — dopisać nowy parametr z opisem, żeby komentarz był zgodny z kodem.

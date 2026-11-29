**W skrócie:** dokumentacja wdrożenia opisuje, **w jakim środowisku** aplikacja powstała i działa oraz **jak ją uruchomić**. Na egzaminie INF.04 trzecia część zadania praktycznego to właśnie dokumentacja: **zrzuty ekranu** działania aplikacji (zapisane w wymaganym formacie i z wymaganymi nazwami) oraz **plik tekstowy/dokument** z opisem: system operacyjny, nazwa i wersja **IDE**, **język programowania** i jego wersja, **framework/biblioteki**, ewentualnie emulator, a także informacje o testach. W praktyce zawodowej dochodzi **instrukcja instalacji**, konfiguracja, wymagania sprzętowe i procedura aktualizacji.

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

**Odpowiedzi:** 1. Nazwę i wersję systemu operacyjnego, nazwę i wersję IDE, język programowania (wersję), framework/biblioteki (wersje), ewentualnie emulator lub przeglądarkę. 2. `dotnet --version` (lub `dotnet --list-sdks`) i `node -v`. 3. Tak — format i nazwa muszą być zgodne z arkuszem, inaczej kryterium może nie zostać zaliczone. 4. Np. wymagania sprzętowe i programowe, instalacja, konfiguracja, uruchomienie (także aktualizacja, kopie zapasowe, rozwiązywanie problemów). 5. Dokumentacja trafia do wielu osób i repozytorium — hasła wyciekłyby; podaje się tylko, gdzie je skonfigurować (zmienne środowiskowe, menedżer sekretów).

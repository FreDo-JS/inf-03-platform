**W skrócie:** **kompilator** tłumaczy cały kod źródłowy na inny język (maszynowy lub pośredni) **przed** uruchomieniem i zgłasza błędy składni od razu. **Interpreter** wykonuje kod **instrukcja po instrukcji** w czasie działania. Wiele współczesnych języków łączy oba podejścia: C# i Java kompilują się do **kodu pośredniego** (IL, bytecode), który maszyna wirtualna (CLR, JVM) kompiluje „w locie” (**JIT**). Budowanie programu w C/C++ to: **preprocesor → kompilacja → asemblacja → linkowanie**.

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

**Odpowiedzi:** 1. Wkleja zawartość pliku nagłówkowego w miejsce dyrektywy przed właściwą kompilacją. 2. Funkcja została zadeklarowana, ale nie ma jej definicji (albo plik z definicją nie został dołączony do linkowania). 3. Zawiera kod pośredni IL, który na każdym systemie kompiluje do kodu maszynowego środowisko .NET (CLR, JIT). 4. Do błędów wykonania/logicznych — kompilator go nie wykryje; skutkiem będzie wyjście poza tablicę. 5. Debug — bez optymalizacji, z symbolami dla debugera; Release — zoptymalizowany kod do wdrożenia.

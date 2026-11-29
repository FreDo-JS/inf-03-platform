**W skrócie:** C++ to język **kompilowany** do kodu maszynowego — szybki, z bezpośrednim dostępem do pamięci, wieloparadygmatowy (strukturalny i obiektowy). Program zaczyna się od funkcji **`main`**, biblioteki dołącza się dyrektywą **`#include`**, a wejście/wyjście konsoli obsługują strumienie **`std::cin`** i **`std::cout`**. Kod kompiluje się kompilatorem (g++/MinGW, clang, MSVC) w IDE (Visual Studio, Code::Blocks, CLion, VS Code) lub z linii poleceń, a wynikiem jest plik wykonywalny `.exe`.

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

**Odpowiedzi:** 1. Dołącza bibliotekę strumieni wejścia/wyjścia (`cin`, `cout`). 2. Poprawne zakończenie programu (kod zwracany do systemu). 3. Tylko „Jan” — `cin >>` czyta do pierwszej spacji; całą linię wczyta `getline`. 4. `g++ -std=c++17 zadanie.cpp -o zadanie`. 5. `cout << fixed << setprecision(3) << 2.0 / 3;` (z `#include <iomanip>`) → 0.667.

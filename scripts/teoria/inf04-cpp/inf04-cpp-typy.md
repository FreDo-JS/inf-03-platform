**W skrócie:** C++ jest językiem **statycznie typowanym** — każda zmienna ma typ ustalony w kodzie. Typy wbudowane to całkowite (`int`, `short`, `long long`, wersje `unsigned`), zmiennoprzecinkowe (`float`, `double`), znakowy `char` i logiczny `bool`. Rozmiary zależą od platformy (`int` ma zwykle 4 bajty). **Stałe** deklaruje się słowem `const` (lub `constexpr` — znane w czasie kompilacji). **Konwersje** mogą być niejawne (z ryzykiem utraty danych) lub jawne — w nowoczesnym C++ przez `static_cast`.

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

**Odpowiedzi:** 1. `long long` (lub `unsigned long long`). 2. 8 (9 / 4 = 2, potem 2 · 4). 3. `c`. 4. Inicjalizacja klamrowa zgłosi błąd kompilacji (konwersja zawężająca), zwykła — po cichu obetnie do 3. 5. `stoi("45")`.

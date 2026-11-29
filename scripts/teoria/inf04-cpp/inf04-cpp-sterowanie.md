**W skrócie:** instrukcje sterujące w C++ wyglądają prawie tak samo jak w C#, Javie i JavaScripcie: **`if` / `else if` / `else`**, **`switch`**, operator warunkowy **`?:`** oraz pętle **`for`**, **`while`**, **`do-while`** i **zakresowa `for (auto x : kolekcja)`**. Różnice, które łatwo przeoczyć: w warunku może stać dowolna liczba (0 = fałsz, reszta = prawda), więc pomyłka `=` zamiast `==` **kompiluje się**; w `switch` bez `break` wykonanie **przechodzi do kolejnego** `case` (*fall-through*).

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

**Odpowiedzi:** 1. `B` — `x = 0` przypisuje zero, warunek jest fałszywy. 2. 5 razy (i = 1, 3, 9, 27, 81). 3. Nie — tylko typy całkowite, `char` i wyliczenia; dla napisów używa się `if-else`. 4. Wykona się kod z `case 1`, a potem kolejnych `case` aż do najbliższego `break` (fall-through). 5. `int n; do { cin >> n; } while (n <= 0);`.

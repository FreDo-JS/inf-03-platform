**W skrócie:** w C++ są trzy główne sposoby przechowywania wielu wartości: **tablica wbudowana** `int t[10]` (stały rozmiar, brak kontroli indeksów, nie zna własnej długości), **`std::array`** (stały rozmiar, ale zachowuje się jak obiekt) i **`std::vector`** (dynamiczna tablica, która rośnie przy `push_back` — domyślny wybór). Tekst przechowuje się w **`std::string`**; stare **C-napisy** to tablice `char` zakończone znakiem `'\0'`. Indeksy zawsze od **0** do **rozmiar − 1**.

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

**Odpowiedzi:** 1. 4 elementy o wartości 2. 2. `"forma"`. 3. 4 bajty (trzy litery + `'\0'`). 4. `v[10]` to zachowanie niezdefiniowane (brak kontroli), `v.at(10)` zgłosi wyjątek `out_of_range`. 5. Porównać wynik z `string::npos`.

**W skrócie:** **STL** (Standard Template Library) to część biblioteki standardowej C++ złożona z trzech elementów: **kontenerów** (`vector`, `list`, `deque`, `set`, `map`, `unordered_map`, `stack`, `queue`), **iteratorów** (uogólnionych wskaźników do przechodzenia po kontenerach) i **algorytmów** z nagłówka `<algorithm>` (`sort`, `find`, `count`, `reverse`, `binary_search`, `min_element`…). Algorytmy działają na **zakresie** `[begin, end)` — dzięki temu ten sam `sort` posortuje wektor, tablicę i fragment kontenera.

## Kontenery

| Kontener | Nagłówek | Opis | Dostęp / wyszukiwanie |
|---|---|---|---|
| `vector<T>` | `<vector>` | dynamiczna tablica | `[i]` O(1), szukanie O(n) |
| `deque<T>` | `<deque>` | kolejka dwustronna | dodawanie na obu końcach O(1) |
| `list<T>` | `<list>` | lista dwukierunkowa | wstawianie O(1), brak `[i]` |
| `array<T,N>` | `<array>` | tablica o stałym rozmiarze | `[i]` O(1) |
| `set<T>` | `<set>` | posortowany zbiór **unikalnych** | O(log n) |
| `multiset<T>` | `<set>` | posortowany, z powtórzeniami | O(log n) |
| `map<K,V>` | `<map>` | słownik z kluczami **posortowanymi** | O(log n) |
| `unordered_set<T>` | `<unordered_set>` | zbiór z haszowaniem | średnio O(1) |
| `unordered_map<K,V>` | `<unordered_map>` | słownik z haszowaniem | średnio O(1) |
| `stack<T>` | `<stack>` | stos (LIFO) | `push`, `pop`, `top` |
| `queue<T>` | `<queue>` | kolejka (FIFO) | `push`, `pop`, `front` |
| `priority_queue<T>` | `<queue>` | kolejka priorytetowa (kopiec, domyślnie maks.) | `top` O(1), `push`/`pop` O(log n) |

`map` i `set` są zbudowane na drzewie czerwono-czarnym (posortowane), `unordered_*` — na tablicy haszującej (szybsze, bez kolejności).

## map — słownik

```cpp
#include <map>
map<string, int> wiek;
wiek["Ola"] = 17;
wiek["Jan"] = 18;
wiek.insert({"Ala", 16});

cout << wiek["Ola"];           // 17
// uwaga: wiek["Nikt"] DODAJE klucz z wartością 0!

if (wiek.count("Jan")) { }     // czy istnieje (0 lub 1)
if (wiek.find("Ala") != wiek.end()) { }
if (wiek.contains("Ala")) { }  // C++20

for (const auto& [imie, lata] : wiek)      // przejście w kolejności kluczy (C++17)
    cout << imie << ": " << lata << '\n';  // Ala, Jan, Ola — alfabetycznie

wiek.erase("Jan");
```

Zliczanie wystąpień słów:

```cpp
map<string, int> licznik;
string slowo;
while (cin >> slowo) licznik[slowo]++;
```

## set — zbiór

```cpp
#include <set>
set<int> s = {5, 1, 3, 1, 5};    // {1, 3, 5} — bez duplikatów, posortowany
s.insert(2);
s.erase(3);
bool jest = s.count(5);
for (int x : s) cout << x << ' ';  // 1 2 5
```

Usunięcie duplikatów z wektora: `set<int> u(v.begin(), v.end());`.

## stack i queue

```cpp
stack<int> st;
st.push(1); st.push(2);
st.top();    // 2
st.pop();    // usuwa, NIC nie zwraca
st.empty();

queue<string> q;
q.push("A"); q.push("B");
q.front();   // "A"
q.pop();

priority_queue<int> pq;                               // największy na wierzchu
priority_queue<int, vector<int>, greater<int>> minpq; // najmniejszy na wierzchu
```

## Iteratory

Iterator wskazuje element kontenera: `begin()` — pierwszy, `end()` — **za ostatnim** (nie wolno go dereferencjonować).

```cpp
vector<int> v = {4, 2, 7};
for (auto it = v.begin(); it != v.end(); ++it)
    cout << *it << ' ';

auto it = v.begin() + 1;   // iterator na drugi element (tylko dla iteratorów dostępu swobodnego)
v.erase(it);
v.rbegin(); v.rend();      // iteratory odwrotne
```

## Algorytmy (nagłówek algorithm)

```cpp
#include <algorithm>
#include <numeric>
vector<int> v = {5, 2, 9, 1, 5, 6};

sort(v.begin(), v.end());                          // 1 2 5 5 6 9
sort(v.begin(), v.end(), greater<int>());          // malejąco
sort(v.begin(), v.end(), [](int a, int b) { return a % 10 < b % 10; });  // własne kryterium
stable_sort(...);                                  // stabilne

reverse(v.begin(), v.end());
auto it = find(v.begin(), v.end(), 9);             // iterator lub end()
if (it != v.end()) cout << "indeks: " << (it - v.begin());

int ile = count(v.begin(), v.end(), 5);
int parzyste = count_if(v.begin(), v.end(), [](int x) { return x % 2 == 0; });

auto mn = *min_element(v.begin(), v.end());
auto mx = *max_element(v.begin(), v.end());
int suma = accumulate(v.begin(), v.end(), 0);      // <numeric>

sort(v.begin(), v.end());
bool jest = binary_search(v.begin(), v.end(), 6);  // wymaga posortowania!
auto pos = lower_bound(v.begin(), v.end(), 5);     // pierwszy element >= 5

v.erase(unique(v.begin(), v.end()), v.end());      // usuń sąsiednie duplikaty (po sortowaniu)
fill(v.begin(), v.end(), 0);
swap(a, b);
int m = max(3, 7);
```

Algorytmy działają też na zwykłych tablicach:

```cpp
int t[] = {3, 1, 2};
sort(t, t + 3);            // wskaźniki jako iteratory
```

## string jako kontener

`std::string` ma iteratory, więc działają na nim algorytmy:

```cpp
string s = "kajak";
string r(s.rbegin(), s.rend());             // odwrócony
bool palindrom = (s == r);
sort(s.begin(), s.end());                   // litery posortowane — test anagramu
transform(s.begin(), s.end(), s.begin(), ::toupper);
int a = count(s.begin(), s.end(), 'a');
```

## pair i tuple

```cpp
pair<string, int> p = {"Ola", 17};
p.first; p.second;
auto [imie, wiek] = p;                      // rozpakowanie (C++17)

vector<pair<int, string>> wyniki = {{90, "Jan"}, {75, "Ola"}};
sort(wyniki.rbegin(), wyniki.rend());       // malejąco po punktach
```

## Jak wybrać kontener

| Potrzeba | Wybór |
|---|---|
| lista elementów, dostęp po indeksie | `vector` |
| unikalne elementy, sprawdzanie „czy jest” | `unordered_set` (lub `set`, gdy potrzebna kolejność) |
| klucz → wartość | `unordered_map` (lub `map` — posortowane klucze) |
| LIFO | `stack` |
| FIFO | `queue` |
| zawsze najmniejszy/największy element | `priority_queue` |
| częste wstawianie na początku i końcu | `deque` |

## Na egzaminie

- `sort(v.begin(), v.end())` — sortowanie rosnąco; `greater<int>()` — malejąco.
- `find` zwraca iterator; brak elementu = `end()`.
- `binary_search` tylko na posortowanym zakresie.
- `map` — klucze posortowane, `operator[]` dodaje brakujący klucz.
- `stack::pop()` nie zwraca wartości — najpierw `top()`.

## Sprawdź się

1. Jaki kontener wybierzesz, by policzyć wystąpienia każdego słowa i wypisać je alfabetycznie?
2. Co zawiera `set<int> s = {4, 1, 4, 2};` i w jakiej kolejności?
3. Jak posortować `vector<int> v` malejąco?
4. Co zwróci `find(v.begin(), v.end(), 100)`, jeśli w wektorze nie ma 100?
5. Dlaczego `cout << m["X"];` dla mapy bez klucza `"X"` zmienia jej zawartość?

**Odpowiedzi:** 1. `map<string, int>`. 2. `{1, 2, 4}` — posortowane, bez duplikatów. 3. `sort(v.begin(), v.end(), greater<int>());` (lub `sort(v.rbegin(), v.rend());`). 4. `v.end()`. 5. Bo `operator[]` przy braku klucza wstawia go z wartością domyślną (0); do samego sprawdzenia służy `count`, `find` lub `contains`.

**W skrócie:** klasa w C++ łączy **pola** (dane) i **metody** (funkcje składowe) i dzieli je na sekcje **`public:`**, **`protected:`** i **`private:`** (domyślnie w `class` wszystko jest prywatne, w `struct` — publiczne). **Konstruktor** ma nazwę klasy i inicjalizuje obiekt — najlepiej przez **listę inicjalizacyjną**; **destruktor** `~Klasa()` sprząta. Obiekty mogą żyć na **stosie** (`Punkt p(1, 2);` — usuwane automatycznie) albo na **stercie** (`new` / `delete`, lepiej `make_unique`). Definicję klasy kończy **średnik** po klamrze.

## Definicja klasy

```cpp
#include <iostream>
#include <string>
using namespace std;

class Prostokat
{
private:                          // dostęp tylko z wnętrza klasy
    double a;
    double b;

public:                           // interfejs publiczny
    Prostokat();                              // konstruktor domyślny
    Prostokat(double a, double b);            // konstruktor z parametrami

    double pole() const;                      // const — metoda nie zmienia obiektu
    double obwod() const;
    void skaluj(double k);

    double getA() const { return a; }         // getter zdefiniowany w klasie
    void setA(double wartosc)                 // setter z walidacją
    {
        if (wartosc > 0) a = wartosc;
    }
};                                            // <-- średnik!

// definicje metod poza klasą — operator zakresu ::
Prostokat::Prostokat() : a(1), b(1) {}

Prostokat::Prostokat(double a, double b) : a(a), b(b)   // lista inicjalizacyjna
{
    if (a <= 0 || b <= 0) throw invalid_argument("Boki musza byc dodatnie");
}

double Prostokat::pole() const { return a * b; }
double Prostokat::obwod() const { return 2 * (a + b); }
void Prostokat::skaluj(double k) { a *= k; b *= k; }

int main()
{
    Prostokat p1;                 // konstruktor domyślny — BEZ nawiasów!
    Prostokat p2(3, 4);
    Prostokat p3{2.5, 2};         // inicjalizacja klamrowa
    cout << p2.pole() << '\n';    // 12
    p2.skaluj(2);
    cout << p2.obwod() << '\n';   // 28
    // p2.a = 5;                  // BŁĄD — pole prywatne
}
```

Pułapka: `Prostokat p1();` to **deklaracja funkcji** zwracającej `Prostokat`, a nie obiekt (*most vexing parse*). Obiekt z konstruktorem domyślnym: `Prostokat p1;` lub `Prostokat p1{};`.

Zwykle klasę dzieli się na **plik nagłówkowy** `Prostokat.h` (definicja klasy) i **plik źródłowy** `Prostokat.cpp` (definicje metod).

## Modyfikatory dostępu

| Sekcja | Dostęp |
|---|---|
| `public:` | z każdego miejsca |
| `protected:` | z tej klasy i klas pochodnych |
| `private:` | tylko z tej klasy (i jej „przyjaciół” — `friend`) |

`class` — domyślnie `private`, `struct` — domyślnie `public`. Poza tym są identyczne; zwyczajowo `struct` stosuje się do prostych zbiorów danych bez logiki.

**Hermetyzacja**: pola prywatne, dostęp przez metody publiczne (gettery/settery) z walidacją.

## Konstruktory

```cpp
class Uczen
{
    string imie;
    int rocznik;
    vector<int> oceny;
public:
    Uczen() = default;                                     // domyślny wygenerowany przez kompilator
    Uczen(string imie, int rocznik)
        : imie(move(imie)), rocznik(rocznik) {}            // lista inicjalizacyjna
    explicit Uczen(string imie) : Uczen(imie, 2008) {}     // delegowanie do innego konstruktora
};
```

- **Lista inicjalizacyjna** (`: pole(wartosc)`) inicjalizuje pola **przed** wejściem do ciała konstruktora — jest wydajniejsza i konieczna dla pól `const`, referencji i obiektów bez konstruktora domyślnego.
- Jeśli zdefiniujemy jakikolwiek konstruktor, kompilator **nie wygeneruje** domyślnego (chyba że `= default`).
- `explicit` blokuje niejawne konwersje (`Uczen u = "Ola";` — błąd).
- Kompilator generuje też automatycznie **konstruktor kopiujący**, **operator przypisania** i **destruktor**.

## Destruktor

```cpp
class Plik
{
    FILE* f;
public:
    Plik(const char* nazwa) { f = fopen(nazwa, "w"); }
    ~Plik() { if (f) fclose(f); }     // wywoływany automatycznie
};

void zapis()
{
    Plik p("log.txt");
    // ...
}   // tu p wychodzi z zakresu — destruktor zamyka plik
```

Destruktor: nazwa `~Klasa`, brak parametrów i typu zwracanego, jeden na klasę. Obiekty na stosie niszczone są w **odwrotnej kolejności** do tworzenia.

## Obiekty na stosie i na stercie

```cpp
Prostokat a(2, 3);                 // stos — automatyczne zniszczenie
a.pole();

Prostokat* p = new Prostokat(2, 3);// sterta
p->pole();                          // -> dla wskaźnika
(*p).pole();                        // to samo
delete p;                           // obowiązkowo! inaczej wyciek

#include <memory>
auto u = make_unique<Prostokat>(2, 3);   // inteligentny wskaźnik — delete automatycznie
u->pole();
```

## Wskaźnik this

`this` to wskaźnik na bieżący obiekt: `this->a = a;` (gdy parametr przesłania pole), zwracanie `*this` w metodach łańcuchowych.

## Metody const, składniki statyczne

```cpp
class Licznik
{
    static int ile;                // jedno dla całej klasy
public:
    Licznik() { ile++; }
    static int ileObiektow() { return ile; }
};
int Licznik::ile = 0;              // definicja pola statycznego poza klasą

cout << Licznik::ileObiektow();
```

Metoda oznaczona `const` nie może zmieniać pól obiektu — tylko takie metody można wywołać na obiekcie `const` i przez `const&`.

## Przeciążanie operatorów

```cpp
class Wektor
{
public:
    double x, y;
    Wektor(double x = 0, double y = 0) : x(x), y(y) {}
    Wektor operator+(const Wektor& o) const { return Wektor(x + o.x, y + o.y); }
    bool operator==(const Wektor& o) const { return x == o.x && y == o.y; }
};

ostream& operator<<(ostream& os, const Wektor& w)     // wypisywanie przez cout
{
    return os << "(" << w.x << ", " << w.y << ")";
}

Wektor a(1, 2), b(3, 4);
cout << a + b;          // (4, 6)
```

## Funkcje i klasy zaprzyjaźnione

`friend` daje funkcji lub klasie dostęp do prywatnych składników. Używa się oszczędnie (np. dla `operator<<`), bo osłabia hermetyzację.

## Na egzaminie

- `class Nazwa { private: ... public: ... };` — średnik po klamrze.
- Domyślny dostęp: `class` — private, `struct` — public.
- Konstruktor: nazwa klasy; lista inicjalizacyjna `: pole(wart)`.
- Destruktor `~Nazwa()` — sprzątanie, wywoływany automatycznie.
- Metody poza klasą: `Typ Klasa::metoda()`; wskaźnik na obiekt — `->`.

## Sprawdź się

1. Jaki jest domyślny poziom dostępu do pól w `class`, a jaki w `struct`?
2. Dlaczego `Prostokat p();` nie tworzy obiektu?
3. Zapisz konstruktor klasy `Punkt` z polami `x`, `y`, używając listy inicjalizacyjnej.
4. Kiedy zostanie wywołany destruktor obiektu utworzonego na stosie w funkcji?
5. Jak wywołać metodę `pole()` na obiekcie wskazywanym przez `Prostokat* p`?

**Odpowiedzi:** 1. `class` — private, `struct` — public. 2. Kompilator traktuje to jako deklarację funkcji `p` zwracającej `Prostokat` (most vexing parse); obiekt to `Prostokat p;` lub `Prostokat p{};`. 3. `Punkt(double x, double y) : x(x), y(y) {}`. 4. Przy wyjściu z zakresu (bloku), w którym go utworzono — automatycznie. 5. `p->pole()` (lub `(*p).pole()`).

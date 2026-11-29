**W skrócie:** dziedziczenie w C++ zapisuje się `class Pochodna : public Bazowa`. Klasa pochodna przejmuje pola i metody bazowej i może dodawać własne. **Polimorfizm** działa tylko dla metod oznaczonych **`virtual`** i tylko przy dostępie przez **wskaźnik lub referencję** do klasy bazowej. Metoda **czysto wirtualna** (`virtual void f() = 0;`) czyni klasę **abstrakcyjną**. Klasa bazowa używana polimorficznie musi mieć **wirtualny destruktor**. C++ — w odróżnieniu od C# i Javy — pozwala na **wielodziedziczenie** klas.

## Dziedziczenie

```cpp
class Zwierze
{
protected:                       // dostępne w klasach pochodnych
    string imie;
public:
    Zwierze(string imie) : imie(move(imie)) {}
    virtual ~Zwierze() = default;               // wirtualny destruktor!
    virtual string dzwiek() const { return "..."; }
    void przedstaw() const { cout << imie << " mowi: " << dzwiek() << '\n'; }
};

class Pies : public Zwierze
{
public:
    Pies(string imie) : Zwierze(move(imie)) {}  // wywołanie konstruktora bazowego
    string dzwiek() const override { return "Hau!"; }
    void aportuj() const { cout << imie << " przynosi patyk\n"; }
};

class Kot : public Zwierze
{
public:
    using Zwierze::Zwierze;                       // dziedziczenie konstruktorów (C++11)
    string dzwiek() const override { return "Miau!"; }
};
```

Kolejność: konstruktor **bazowej** → konstruktor **pochodnej**; destruktory odwrotnie: **pochodna** → **bazowa**.

### Tryby dziedziczenia

| Składnik w bazowej | `: public` | `: protected` | `: private` |
|---|---|---|---|
| `public` | public | protected | private |
| `protected` | protected | protected | private |
| `private` | niedostępny | niedostępny | niedostępny |

Prawie zawsze używa się **`public`** — wyraża relację „jest”. Uwaga: dla `class` domyślny tryb dziedziczenia to `private` — trzeba pisać `public` jawnie.

## Metody wirtualne i polimorfizm

```cpp
int main()
{
    vector<unique_ptr<Zwierze>> zoo;
    zoo.push_back(make_unique<Pies>("Burek"));
    zoo.push_back(make_unique<Kot>("Filemon"));

    for (const auto& z : zoo)
        z->przedstaw();          // Burek mowi: Hau!   Filemon mowi: Miau!
}
```

Dzięki `virtual` wywołanie `dzwiek()` w `przedstaw()` trafia do wersji z **rzeczywistego** typu obiektu — **późne wiązanie** przez tablicę metod wirtualnych (**vtable**).

Bez `virtual`:

```cpp
class A { public: string kto() const { return "A"; } };
class B : public A { public: string kto() const { return "B"; } };

A* p = new B();
p->kto();          // "A" — decyduje typ WSKAŹNIKA (wiązanie wczesne)
```

### Wycinanie obiektu (object slicing)

```cpp
Pies p("Reksio");
Zwierze z = p;      // KOPIA tylko części bazowej
z.dzwiek();         // "..." — polimorfizm nie działa na kopii
Zwierze& r = p;     // referencja — działa
r.dzwiek();         // "Hau!"
```

Polimorfizm w C++ wymaga **wskaźnika lub referencji**.

### override i final (C++11)

- `override` — kompilator sprawdza, czy metoda faktycznie nadpisuje wirtualną (literówka w nazwie lub brak `const` = błąd zamiast cichego błędu logicznego),
- `final` — zakaz dalszego nadpisywania metody albo dziedziczenia po klasie.

## Klasy abstrakcyjne

```cpp
class Figura
{
public:
    virtual ~Figura() = default;
    virtual double pole() const = 0;        // czysto wirtualna
    virtual double obwod() const = 0;
    virtual string nazwa() const { return "figura"; }
};

class Kolo : public Figura
{
    double r;
public:
    explicit Kolo(double r) : r(r) {}
    double pole() const override { return 3.14159 * r * r; }
    double obwod() const override { return 2 * 3.14159 * r; }
    string nazwa() const override { return "kolo"; }
};

// Figura f;          // BŁĄD — nie można utworzyć obiektu klasy abstrakcyjnej
Figura* f = new Kolo(2);
cout << f->pole();
delete f;             // dzięki wirtualnemu destruktorowi wywoła się ~Kolo i ~Figura
```

Klasa z samymi metodami czysto wirtualnymi pełni w C++ rolę **interfejsu** (w C++ nie ma słowa `interface`).

## Wirtualny destruktor

```cpp
Zwierze* z = new Pies("Azor");
delete z;
```

Jeśli destruktor `Zwierze` **nie** jest wirtualny, wywoła się tylko `~Zwierze` — część `Pies` nie zostanie posprzątana (zachowanie niezdefiniowane, wyciek). Zasada: **klasa z jakąkolwiek metodą wirtualną ma wirtualny destruktor**.

## Rzutowanie w hierarchii

```cpp
Zwierze* z = zoo[0].get();
if (Pies* p = dynamic_cast<Pies*>(z))   // nullptr, gdy z nie wskazuje na Psa
    p->aportuj();
```

`dynamic_cast` działa tylko dla klas polimorficznych (z metodą wirtualną). `static_cast` nie sprawdza typu — szybszy, ale niebezpieczny przy pomyłce.

## Wielodziedziczenie

```cpp
class Drukowalny { public: virtual void drukuj() const = 0; virtual ~Drukowalny() = default; };
class Zapisywalny { public: virtual void zapisz() const = 0; virtual ~Zapisywalny() = default; };

class Raport : public Drukowalny, public Zapisywalny
{
public:
    void drukuj() const override { cout << "drukuje\n"; }
    void zapisz() const override { cout << "zapisuje\n"; }
};
```

**Problem diamentu**: `B` i `C` dziedziczą po `A`, a `D` po `B` i `C` — `D` ma dwie kopie `A`. Rozwiązanie: **dziedziczenie wirtualne** (`class B : virtual public A`). W praktyce wielodziedziczenie stosuje się głównie z klasami-interfejsami (bez pól).

## Porównanie z C# i Javą

| | C++ | C# | Java |
|---|---|---|---|
| Składnia | `class B : public A` | `class B : A` | `class B extends A` |
| Wywołanie bazowego konstruktora | lista inicjalizacyjna `: A(x)` | `: base(x)` | `super(x)` |
| Metoda wirtualna | `virtual` (opt-in) | `virtual` (opt-in) | domyślnie wszystkie |
| Nadpisanie | `override` (opcjonalne, zalecane) | `override` (wymagane) | `@Override` (adnotacja) |
| Klasa abstrakcyjna | metoda `= 0` | `abstract` | `abstract` |
| Wielodziedziczenie klas | **tak** | nie (interfejsy) | nie (interfejsy) |

## Na egzaminie

- `class Pies : public Zwierze`; konstruktor bazowy przez listę inicjalizacyjną.
- Polimorfizm: `virtual` + wskaźnik/referencja do klasy bazowej.
- `virtual f() = 0;` → klasa abstrakcyjna, nie da się utworzyć obiektu.
- Wirtualny destruktor w klasie bazowej z metodami wirtualnymi.
- C++ ma wielodziedziczenie.

## Sprawdź się

1. Co wypisze `Zwierze* z = new Kot("Mruczek"); z->przedstaw();`?
2. Jak zmieni się wynik, jeśli usuniemy `virtual` przy `dzwiek()` w klasie `Zwierze`?
3. Dlaczego destruktor klasy `Zwierze` powinien być wirtualny?
4. Jak zapisać metodę czysto wirtualną `obwod` zwracającą `double`?
5. Do czego służy słowo `override`?

**Odpowiedzi:** 1. `Mruczek mowi: Miau!`. 2. Wypisze `Mruczek mowi: ...` — wywoła się wersja z klasy bazowej. 3. Żeby `delete` przez wskaźnik na klasę bazową wywołał też destruktor klasy pochodnej (inaczej wyciek / zachowanie niezdefiniowane). 4. `virtual double obwod() const = 0;`. 5. Do oznaczenia, że metoda nadpisuje metodę wirtualną — kompilator zgłosi błąd, jeśli w klasie bazowej nie ma pasującej metody wirtualnej.

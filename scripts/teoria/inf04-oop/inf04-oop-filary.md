**W skrócie:** programowanie obiektowe opiera się na czterech filarach. **Abstrakcja** — model obejmuje tylko istotne cechy. **Hermetyzacja** — obiekt ukrywa swój stan i udostępnia kontrolowany interfejs. **Dziedziczenie** — klasa pochodna przejmuje pola i metody klasy bazowej i może je rozszerzać. **Polimorfizm** — to samo wywołanie działa różnie zależnie od rzeczywistego typu obiektu. Do tego dochodzi **przeciążanie** (ta sama nazwa metody, różne parametry), które bywa nazywane polimorfizmem statycznym.

## Abstrakcja

Modelujemy tylko to, co ważne w danym systemie. Klasa `Samochod` w systemie wypożyczalni ma numer rejestracyjny, stawkę dzienną i dostępność — nie potrzebuje liczby zębów na kole zębatym skrzyni biegów. Abstrakcję wyrażają też **klasy abstrakcyjne** i **interfejsy**: opisują, *co* obiekt potrafi, bez *jak*.

## Hermetyzacja

Pola prywatne, dostęp przez właściwości i metody, walidacja w jednym miejscu (szczegóły w temacie o kwalifikatorach dostępu).

```csharp
public class Termometr
{
    private double stopnie;
    public double Stopnie
    {
        get => stopnie;
        set => stopnie = value >= -273.15 ? value
            : throw new ArgumentOutOfRangeException(nameof(value), "Poniżej zera absolutnego");
    }
}
```

## Dziedziczenie

Klasa **pochodna** (potomna, podklasa) dziedziczy po klasie **bazowej** (nadrzędnej) — przejmuje jej składniki (poza konstruktorami i składnikami prywatnymi, do których nie ma dostępu) i może dodać własne. Relacja „**jest**” (*is-a*): `Pies` **jest** `Zwierze`.

```csharp
public class Pojazd
{
    public string Marka { get; }
    public int RokProdukcji { get; }

    public Pojazd(string marka, int rok)
    {
        Marka = marka;
        RokProdukcji = rok;
    }

    public virtual string Opis() => $"{Marka} ({RokProdukcji})";
    public int Wiek() => DateTime.Now.Year - RokProdukcji;
}

public class Samochod : Pojazd               // dwukropek = dziedziczenie
{
    public int LiczbaDrzwi { get; }

    public Samochod(string marka, int rok, int drzwi) : base(marka, rok)   // konstruktor bazowy
    {
        LiczbaDrzwi = drzwi;
    }

    public override string Opis() => base.Opis() + $", drzwi: {LiczbaDrzwi}";
}

public class Rower : Pojazd
{
    public Rower(string marka, int rok) : base(marka, rok) { }
    public override string Opis() => "Rower " + base.Opis();
}
```

Zasady w C#:
- **jednokrotne dziedziczenie klas** — klasa ma dokładnie jedną klasę bazową (wiele interfejsów można implementować),
- wszystkie klasy dziedziczą pośrednio po `object` (`ToString`, `Equals`, `GetHashCode`),
- **`base`** — odwołanie do klasy bazowej: `base(...)` w konstruktorze, `base.Metoda()` w metodzie,
- konstruktor klasy bazowej wykonuje się **przed** konstruktorem pochodnej,
- `sealed class` — zakaz dalszego dziedziczenia.

**Dziedziczenie czy kompozycja?** Dziedziczenie wybieramy dla relacji „jest” (`Samochod` jest `Pojazdem`). Dla relacji „**ma**” (*has-a*) — kompozycja: `Samochod` **ma** `Silnik`, więc pole typu `Silnik`, nie dziedziczenie po `Silnik`.

## Polimorfizm (dynamiczny)

Zmienna typu bazowego może wskazywać obiekt klasy pochodnej. Wywołanie metody **wirtualnej** wykona wersję z **rzeczywistego** typu obiektu, ustalaną w czasie działania programu (**późne wiązanie**).

```csharp
List<Pojazd> flota = new()
{
    new Samochod("Toyota", 2019, 5),
    new Rower("Kross", 2022),
    new Pojazd("Ursus", 1975)
};

foreach (Pojazd p in flota)
    Console.WriteLine(p.Opis());   // każdy obiekt wywoła SWOJĄ wersję Opis()

// Toyota (2019), drzwi: 5
// Rower Kross (2022)
// Ursus (1975)
```

Warunki działania polimorfizmu w C#:
- metoda w klasie bazowej oznaczona **`virtual`** (lub `abstract`),
- w klasie pochodnej oznaczona **`override`**.

### override a new (ukrywanie)

```csharp
class A { public virtual string Kto() => "A"; public string Imie() => "A"; }
class B : A { public override string Kto() => "B"; public new string Imie() => "B"; }

A obj = new B();
obj.Kto();    // "B" — override, polimorfizm działa
obj.Imie();   // "A" — new tylko UKRYWA metodę, decyduje typ zmiennej
```

### Sprawdzanie i rzutowanie typów

```csharp
if (p is Samochod s)              // sprawdzenie + rzutowanie w jednym
    Console.WriteLine(s.LiczbaDrzwi);

Samochod? s2 = p as Samochod;     // null, gdy nie da się zrzutować
Samochod s3 = (Samochod)p;        // InvalidCastException, gdy się nie da
```

## Przeciążanie (polimorfizm statyczny)

Wiele metod o **tej samej nazwie** w jednej klasie, różniących się **listą parametrów** (liczbą, typami lub kolejnością typów). Kompilator wybiera wersję **w czasie kompilacji**. Sam typ zwracany **nie wystarcza** do przeciążenia.

```csharp
public static class Geometria
{
    public static double Pole(double bok) => bok * bok;                 // kwadrat
    public static double Pole(double a, double b) => a * b;             // prostokąt
    public static double Pole(double a, double b, double h) => (a + b) * h / 2;  // trapez
    public static int Pole(int bok) => bok * bok;                       // inny typ parametru
}
```

Przeciążać można też konstruktory oraz **operatory**:

```csharp
public record Wektor(double X, double Y)
{
    public static Wektor operator +(Wektor a, Wektor b) => new(a.X + b.X, a.Y + b.Y);
}
```

### Przeciążanie a nadpisywanie

| | Przeciążanie (overloading) | Nadpisywanie (overriding) |
|---|---|---|
| Gdzie | ta sama klasa (lub hierarchia) | klasa pochodna |
| Sygnatura | **różne** parametry | **identyczna** sygnatura |
| Słowa kluczowe | brak | `virtual` + `override` |
| Wybór wersji | w czasie **kompilacji** | w czasie **działania** |
| Rodzaj polimorfizmu | statyczny | dynamiczny |

## Na egzaminie

- Cztery filary: **abstrakcja, hermetyzacja, dziedziczenie, polimorfizm**.
- Dziedziczenie: `class B : A`, konstruktor bazowy przez `: base(...)`; w C# jedna klasa bazowa.
- Polimorfizm: `virtual` w bazowej + `override` w pochodnej; zmienna typu bazowego, obiekt pochodny.
- Przeciążanie: ta sama nazwa, różne parametry; sam typ zwracany nie wystarcza.

## Sprawdź się

1. Co wypisze `Pojazd p = new Rower("Kross", 2022); Console.WriteLine(p.Opis());`?
2. Jakie dwa słowa kluczowe są potrzebne, by metoda była polimorficzna w C#?
3. Czy można przeciążyć metodę, zmieniając tylko typ zwracany?
4. Jak wywołać konstruktor klasy bazowej z konstruktora klasy pochodnej?
5. `Samochod` i `Silnik`: dziedziczenie czy kompozycja? Uzasadnij.

**Odpowiedzi:** 1. `Rower Kross (2022)` — wywołana jest wersja z rzeczywistego typu obiektu. 2. `virtual` (w klasie bazowej) i `override` (w pochodnej). 3. Nie — przeciążenie wymaga różnej listy parametrów. 4. Przez `: base(argumenty)` po nagłówku konstruktora. 5. Kompozycja — samochód „ma” silnik, a nie „jest” silnikiem.

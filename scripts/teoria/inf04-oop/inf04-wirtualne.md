**W skrócie:** **metoda wirtualna** (`virtual`) ma implementację w klasie bazowej, ale klasa pochodna **może** ją nadpisać (`override`) — wywołanie trafia do wersji z rzeczywistego typu obiektu. **Klasa abstrakcyjna** (`abstract class`) nie pozwala tworzyć własnych obiektów i może zawierać **metody abstrakcyjne** — bez ciała, które klasy pochodne **muszą** zaimplementować. **Interfejs** (`interface`) to czysty kontrakt: lista metod i właściwości, które klasa obiecuje udostępnić; klasa może implementować **wiele** interfejsów, ale dziedziczyć tylko po **jednej** klasie.

## Metody wirtualne

```csharp
public class Pracownik
{
    public string Imie { get; }
    public decimal Podstawa { get; }

    public Pracownik(string imie, decimal podstawa) { Imie = imie; Podstawa = podstawa; }

    public virtual decimal Wyplata() => Podstawa;          // domyślna implementacja
}

public class Kierownik : Pracownik
{
    public decimal Dodatek { get; }
    public Kierownik(string imie, decimal podstawa, decimal dodatek) : base(imie, podstawa)
        => Dodatek = dodatek;

    public override decimal Wyplata() => base.Wyplata() + Dodatek;   // rozszerza bazową
}

Pracownik p = new Kierownik("Anna", 6000, 1500);
Console.WriteLine(p.Wyplata());   // 7500 — wersja z Kierownika
```

- `virtual` — „można nadpisać”, `override` — „nadpisuję”,
- `base.Metoda()` — wywołanie wersji z klasy bazowej,
- `sealed override` — nadpisuję, ale dalsze klasy już nie mogą,
- bez `virtual` metody **nie da się** nadpisać (można ją tylko ukryć słowem `new`, co nie daje polimorfizmu).

W C++ działa to tak samo (`virtual` w bazowej, opcjonalnie `override` w pochodnej). W **Javie wszystkie metody** (poza `final`, `static`, `private`) są domyślnie wirtualne.

## Klasy abstrakcyjne

```csharp
public abstract class Figura
{
    public string Nazwa { get; }
    protected Figura(string nazwa) => Nazwa = nazwa;

    public abstract double Pole();          // bez ciała — MUSI być zaimplementowana
    public abstract double Obwod();

    public virtual string Opis() =>         // może mieć zwykłe i wirtualne metody
        $"{Nazwa}: pole {Pole():F2}, obwód {Obwod():F2}";
}

public class Kolo : Figura
{
    public double R { get; }
    public Kolo(double r) : base("Koło") => R = r;
    public override double Pole() => Math.PI * R * R;
    public override double Obwod() => 2 * Math.PI * R;
}

public class Prostokat : Figura
{
    public double A { get; }
    public double B { get; }
    public Prostokat(double a, double b) : base("Prostokąt") { A = a; B = b; }
    public override double Pole() => A * B;
    public override double Obwod() => 2 * (A + B);
}

// Figura f = new Figura("x");   // BŁĄD — nie można utworzyć instancji klasy abstrakcyjnej
List<Figura> figury = new() { new Kolo(1), new Prostokat(2, 3) };
foreach (var f in figury) Console.WriteLine(f.Opis());
```

Cechy klasy abstrakcyjnej:
- **nie można** utworzyć jej obiektu (`new`),
- może mieć **pola, konstruktory**, zwykłe metody, metody wirtualne i abstrakcyjne,
- klasa pochodna musi zaimplementować **wszystkie** metody abstrakcyjne — albo sama być abstrakcyjna,
- metoda abstrakcyjna jest automatycznie wirtualna.

W C++ odpowiednikiem jest klasa z **metodą czysto wirtualną**: `virtual double pole() = 0;`.

## Interfejsy

```csharp
public interface IDrukowalny
{
    void Drukuj();
}

public interface IPorownywalnyCena
{
    decimal Cena { get; }
    bool TanszyNiz(IPorownywalnyCena inny) => Cena < inny.Cena;   // implementacja domyślna (C# 8+)
}

public class Faktura : IDrukowalny, IPorownywalnyCena          // wiele interfejsów
{
    public decimal Cena { get; init; }
    public void Drukuj() => Console.WriteLine($"Faktura na {Cena:C}");
}

IDrukowalny d = new Faktura { Cena = 120 };
d.Drukuj();
```

Cechy interfejsu:
- nazwa zwyczajowo zaczyna się od **`I`** (`IEnumerable`, `IComparable`, `IDisposable`),
- składniki są domyślnie **publiczne**,
- **nie ma pól** instancji ani konstruktorów,
- klasa może implementować **dowolnie wiele** interfejsów,
- struktury (`struct`) też mogą implementować interfejsy.

### Interfejsy z biblioteki .NET, które warto znać

| Interfejs | Znaczenie |
|---|---|
| `IComparable<T>` | obiekt umie porównać się z innym (`CompareTo`) — wtedy działa `Sort()` |
| `IEquatable<T>` | porównanie równości |
| `IEnumerable<T>` | można przejść `foreach` |
| `IDisposable` | ma metodę `Dispose()` — używany z `using` |
| `INotifyPropertyChanged` | powiadamia o zmianie właściwości — **data binding** w WPF i .NET MAUI |

```csharp
public class Uczen : IComparable<Uczen>
{
    public string Nazwisko { get; init; } = "";
    public int CompareTo(Uczen? inny) => string.Compare(Nazwisko, inny?.Nazwisko);
}
// lista.Sort() posortuje uczniów alfabetycznie
```

## Klasa abstrakcyjna czy interfejs?

| | Klasa abstrakcyjna | Interfejs |
|---|---|---|
| Relacja | „**jest**” — wspólna natura (Figura → Koło) | „**potrafi**” — zdolność (IDrukowalny) |
| Dziedziczenie | tylko **jedna** klasa bazowa | **wiele** interfejsów |
| Pola i konstruktory | **tak** | nie |
| Implementacja metod | tak | tylko domyślna (C# 8+) |
| Modyfikatory dostępu składników | dowolne | domyślnie public |
| Kiedy | wspólny kod i stan dla spokrewnionych klas | wspólne zachowanie niespokrewnionych klas, luźne powiązanie, testowanie (atrapy) |

Często łączy się oba: interfejs opisuje kontrakt, klasa abstrakcyjna daje częściową implementację, a konkretne klasy ją uzupełniają.

## Polimorfizm przez interfejs

```csharp
public interface IPlatnosc { bool Zaplac(decimal kwota); }
public class Karta : IPlatnosc { public bool Zaplac(decimal k) { /* ... */ return true; } }
public class Blik : IPlatnosc { public bool Zaplac(decimal k) { /* ... */ return true; } }

public class Kasa
{
    private readonly IPlatnosc platnosc;           // zależność od interfejsu, nie od klasy
    public Kasa(IPlatnosc p) => platnosc = p;
    public void Finalizuj(decimal suma) => platnosc.Zaplac(suma);
}

new Kasa(new Blik()).Finalizuj(99m);
```

Dzięki temu dodanie nowej metody płatności nie wymaga zmian w klasie `Kasa` (zasada otwarte/zamknięte), a w testach można podstawić atrapę `IPlatnosc`.

## Na egzaminie

- `virtual` — można nadpisać; `override` — nadpisanie; `abstract` — trzeba zaimplementować.
- Nie można utworzyć obiektu klasy abstrakcyjnej ani interfejsu.
- C#: jedna klasa bazowa, wiele interfejsów.
- Interfejs: nazwa z `I`, składniki publiczne, brak pól.
- C++: metoda czysto wirtualna `= 0` czyni klasę abstrakcyjną.

## Sprawdź się

1. Czym różni się metoda wirtualna od abstrakcyjnej?
2. Klasa `Zwierze` jest abstrakcyjna i ma metodę `abstract string Dzwiek();`. Co musi zrobić klasa `Kot : Zwierze`?
3. Czy klasa w C# może jednocześnie dziedziczyć po `Pojazd` i implementować `IDisposable` oraz `IComparable<Pojazd>`?
4. Jakiego interfejsu użyjesz, żeby `List.Sort()` umiała sortować twoje obiekty?
5. Kiedy wybrać interfejs zamiast klasy abstrakcyjnej?

**Odpowiedzi:** 1. Wirtualna ma implementację i może być nadpisana; abstrakcyjna nie ma ciała i musi zostać zaimplementowana w klasie pochodnej. 2. Zaimplementować `public override string Dzwiek()` (albo sama zostać klasą abstrakcyjną). 3. Tak — jedna klasa bazowa i dowolna liczba interfejsów. 4. `IComparable<T>` (metoda `CompareTo`). 5. Gdy chcemy opisać zdolność wspólną dla niespokrewnionych klas, potrzebujemy wielu „typów bazowych” albo luźnego powiązania (np. do testów).

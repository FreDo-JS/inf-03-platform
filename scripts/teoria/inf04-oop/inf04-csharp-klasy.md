**W skrócie:** **klasa** to szablon opisujący, jakie **dane** (pola, właściwości) i jakie **zachowania** (metody) mają mieć obiekty danego rodzaju. **Obiekt** (instancja) to konkretny egzemplarz klasy utworzony operatorem `new`, z własnymi wartościami pól. **Konstruktor** to specjalna metoda o nazwie klasy, wywoływana przy tworzeniu obiektu — ustawia jego stan początkowy. Na egzaminie praktycznym prawie zawsze trzeba napisać klasę z polami, konstruktorem i metodami według opisu z arkusza.

## Składniki klasy

| Składnik | Opis | Przykład |
|---|---|---|
| **Pole** | zmienna należąca do obiektu | `private string imie;` |
| **Właściwość** | kontrolowany dostęp do danych (get/set) | `public int Wiek { get; set; }` |
| **Metoda** | funkcja należąca do klasy | `public void Przedstaw() { }` |
| **Konstruktor** | inicjalizacja obiektu | `public Osoba(string imie) { }` |
| **Stała / pole tylko do odczytu** | wartość niezmienna | `public const int MaxWiek = 150;` |
| **Zdarzenie** | powiadomienie innych obiektów | `public event EventHandler? Zmieniono;` |

## Przykład kompletnej klasy

```csharp
public class Uczen
{
    // pola prywatne
    private string imie;
    private string nazwisko;
    private readonly List<int> oceny = new();

    // właściwość automatyczna
    public string Klasa { get; set; }

    // właściwość tylko do odczytu, wyliczana
    public string PelneImie => $"{imie} {nazwisko}";

    // konstruktor
    public Uczen(string imie, string nazwisko, string klasa)
    {
        this.imie = imie;           // this odróżnia pole od parametru o tej samej nazwie
        this.nazwisko = nazwisko;
        Klasa = klasa;
    }

    // metody
    public void DodajOcene(int ocena)
    {
        if (ocena < 1 || ocena > 6)
            throw new ArgumentOutOfRangeException(nameof(ocena), "Ocena musi być w zakresie 1–6");
        oceny.Add(ocena);
    }

    public double Srednia()
    {
        if (oceny.Count == 0) return 0;
        return oceny.Average();
    }

    public override string ToString() => $"{PelneImie} ({Klasa}), średnia {Srednia():F2}";
}
```

Użycie:

```csharp
Uczen u1 = new Uczen("Jan", "Kowalski", "3a");
var u2 = new Uczen("Ola", "Nowak", "3a");   // var — typ z prawej strony
u1.DodajOcene(5);
u1.DodajOcene(4);
Console.WriteLine(u1.Srednia());   // 4,5
Console.WriteLine(u1);             // wywołuje ToString()
```

Każdy obiekt ma **własną kopię pól** — oceny `u1` nie mieszają się z ocenami `u2`.

## Pole a właściwość

```csharp
// pole publiczne — każdy może wpisać cokolwiek (źle)
public int wiek;

// właściwość z walidacją (dobrze)
private int wiek;
public int Wiek
{
    get { return wiek; }
    set
    {
        if (value < 0) throw new ArgumentException("Wiek nie może być ujemny");
        wiek = value;               // value — przypisywana wartość
    }
}

// warianty skrócone
public string Nazwa { get; set; } = "";           // automatyczna z wartością domyślną
public decimal Cena { get; private set; }         // odczyt publiczny, zapis tylko w klasie
public DateTime Utworzono { get; } = DateTime.Now; // tylko do odczytu
public string Kod { get; init; } = "";            // ustawiana tylko przy tworzeniu obiektu
```

Konwencja C#: dane udostępnia się przez **właściwości** (PascalCase), a pola zostają **prywatne** (camelCase, czasem z podkreśleniem `_wiek`).

## Konstruktory

- Nazwa = nazwa klasy, **brak typu zwracanego** (nawet `void`).
- Jeśli nie napiszemy żadnego, kompilator tworzy **konstruktor domyślny** (bezparametrowy). Gdy dopiszemy konstruktor z parametrami — domyślny **znika**.
- Można mieć wiele konstruktorów (**przeciążanie**) różniących się parametrami.
- Jeden konstruktor może wywołać drugi przez `: this(...)`.

```csharp
public class Prostokat
{
    public double A { get; }
    public double B { get; }

    public Prostokat(double a, double b) { A = a; B = b; }
    public Prostokat(double bok) : this(bok, bok) { }   // kwadrat
    public Prostokat() : this(1) { }                     // domyślnie 1x1

    public double Pole() => A * B;
    public double Obwod() => 2 * (A + B);
}

var p = new Prostokat(3, 4);
var k = new Prostokat(5);
```

**Inicjalizator obiektu** — ustawianie właściwości przy tworzeniu bez konstruktora z parametrami:

```csharp
var produkt = new Produkt { Nazwa = "Mysz", Cena = 49.99m };
```

**Konstruktor główny** (C# 12): `public class Punkt(int x, int y) { public int X => x; }`.

## Metody

```csharp
public double Oblicz(double a, double b, char op = '+')   // parametr domyślny
{
    return op switch
    {
        '+' => a + b,
        '-' => a - b,
        '*' => a * b,
        '/' => b != 0 ? a / b : throw new DivideByZeroException(),
        _ => throw new ArgumentException("Nieznany operator")
    };
}
```

- **Typ zwracany** (`void`, gdy nic nie zwraca) + nazwa + lista parametrów.
- **Przeciążanie**: ta sama nazwa, różne parametry (liczba lub typy).
- **Parametry nazwane**: `Oblicz(b: 2, a: 10)`.
- **`ref`** — przekazanie zmiennej przez referencję (metoda może ją zmienić), **`out`** — parametr wyjściowy, który metoda musi ustawić (`int.TryParse(s, out int n)`).
- Typy referencyjne (obiekty) przekazywane są przez wartość **odwołania** — metoda może zmienić stan obiektu.

## this

`this` oznacza **bieżący obiekt**. Używa się go, gdy parametr ma tę samą nazwę co pole, przy przekazywaniu obiektu do innej metody (`rejestr.Dodaj(this)`) i przy wywołaniu innego konstruktora (`: this(...)`).

## Obiekty a referencje

```csharp
var a = new Uczen("Jan", "K", "3a");
var b = a;              // b wskazuje TEN SAM obiekt
b.Klasa = "3b";
Console.WriteLine(a.Klasa);   // 3b

Uczen? c = null;        // brak obiektu
c.Srednia();            // NullReferenceException!
c?.Srednia();           // bezpiecznie: wynik null, brak wyjątku
```

Porównanie `a == b` dla klas sprawdza, czy to **ten sam obiekt**, a nie czy mają te same dane (chyba że to `record` albo klasa nadpisuje `Equals`).

Obiektów nie usuwa się ręcznie — **garbage collector** zwalnia pamięć, gdy nie ma do nich odwołań.

## Klasy w osobnych plikach

Zwyczajowo każda klasa w osobnym pliku o tej samej nazwie (`Uczen.cs`). W Visual Studio: prawy klik na projekt → Dodaj → Klasa. Ta sama przestrzeń nazw (`namespace`) w każdym pliku projektu.

## Na egzaminie

- Klasa = szablon, obiekt = egzemplarz utworzony przez `new`.
- Konstruktor: nazwa klasy, bez typu zwracanego; ustawia stan początkowy.
- Pola prywatne, dostęp przez właściwości lub metody (hermetyzacja).
- `this` — bieżący obiekt; `ToString()` nadpisany = czytelne wypisywanie obiektu.
- Napisanie konstruktora z parametrami usuwa konstruktor domyślny.

## Sprawdź się

1. Czym różni się klasa od obiektu?
2. Co się stanie przy `new Prostokat()`, jeśli klasa ma tylko konstruktor `Prostokat(double a, double b)`?
3. Po co w konstruktorze piszemy `this.imie = imie;`?
4. Zapisz właściwość `Cena`, którą każdy może odczytać, ale zmienić tylko metody klasy.
5. Co wypisze `Console.WriteLine(u1)`, jeśli klasa nie nadpisuje `ToString()`?

**Odpowiedzi:** 1. Klasa jest szablonem (typem), obiekt to konkretny egzemplarz tej klasy z własnymi wartościami pól. 2. Błąd kompilacji — konstruktor domyślny nie istnieje, bo zdefiniowano inny. 3. `this.imie` to pole obiektu, `imie` — parametr; bez `this` przypisalibyśmy parametr do samego siebie. 4. `public decimal Cena { get; private set; }`. 5. Pełną nazwę typu, np. `Szkola.Uczen`.

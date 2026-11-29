**W skrócie:** składnik oznaczony **`static`** należy do **klasy**, a nie do pojedynczego obiektu — istnieje w **jednej kopii** wspólnej dla wszystkich obiektów i wywołuje się go przez nazwę klasy (`Math.Sqrt(9)`, `Uczen.Licznik`). Statyczne bywają pola (wspólny licznik), metody (funkcje pomocnicze niezależne od stanu obiektu), właściwości, konstruktory i całe klasy (`static class`). **Metody dostępowe** (gettery i settery, w C# właściwości) to kontrolowany sposób odczytu i zmiany prywatnych pól obiektu.

## Pola statyczne a pola instancji

```csharp
public class Uczen
{
    private static int licznik = 0;          // jedna wartość dla całej klasy
    public static int Licznik => licznik;    // właściwość statyczna

    public int Numer { get; }                // każdy obiekt ma własny
    public string Imie { get; }

    public Uczen(string imie)
    {
        Imie = imie;
        licznik++;                           // wspólny licznik rośnie
        Numer = licznik;                     // każdy dostaje kolejny numer
    }
}

var a = new Uczen("Ala");
var b = new Uczen("Ola");
Console.WriteLine(Uczen.Licznik);   // 2 — przez nazwę KLASY
Console.WriteLine(a.Numer);         // 1
Console.WriteLine(b.Numer);         // 2
// a.Licznik                        // BŁĄD w C# — do statycznych nie odwołujemy się przez obiekt
```

| | Składnik instancji | Składnik statyczny |
|---|---|---|
| Należy do | konkretnego obiektu | klasy |
| Liczba kopii | tyle, ile obiektów | jedna |
| Wywołanie | `obiekt.Skladnik` | `Klasa.Skladnik` |
| Dostęp do `this` | tak | **nie** |
| Może używać składników instancji | tak | **nie** (bezpośrednio) — nie wie, o który obiekt chodzi |
| Czas życia | od `new` do usunięcia przez GC | od pierwszego użycia klasy do końca programu |

## Metody statyczne

Używa się ich, gdy metoda **nie potrzebuje stanu obiektu** — dostaje wszystko przez parametry.

```csharp
public class Kalkulator
{
    public static double Pole(double r) => Math.PI * r * r;
    public static bool CzyParzysta(int n) => n % 2 == 0;
}

double p = Kalkulator.Pole(2);   // bez tworzenia obiektu
```

Metoda `Main` jest statyczna, bo program startuje, zanim powstanie jakikolwiek obiekt. Dlatego metody pomocnicze wywoływane wprost z `Main` w aplikacji konsolowej też oznacza się `static`:

```csharp
class Program
{
    static void Main()
    {
        Console.WriteLine(Kwadrat(5));     // OK
    }
    static int Kwadrat(int x) => x * x;   // bez static: błąd CS0120
}
```

Błąd **CS0120** „Dla niestatycznego pola, metody lub właściwości wymagane jest odwołanie do obiektu” — najczęstszy błąd początkujących.

## Klasy statyczne

`static class` może zawierać **tylko składniki statyczne**, nie można utworzyć jej obiektu ani po niej dziedziczyć. Służy do grupowania funkcji pomocniczych.

```csharp
public static class Konwersje
{
    public static double CelsjuszNaFahrenheit(double c) => c * 9 / 5 + 32;
    public static string NaBinarny(int n) => Convert.ToString(n, 2);
}
```

Przykłady z .NET: `Math`, `Console`, `Convert`, `File`, `Path`, `Environment`.

### Metody rozszerzające

Metoda statyczna w klasie statycznej z `this` przed pierwszym parametrem „dokleja się” do istniejącego typu:

```csharp
public static class RozszerzeniaNapisow
{
    public static bool CzyPalindrom(this string s)
    {
        var t = s.ToLower();
        return t.SequenceEqual(t.Reverse());
    }
}

"kajak".CzyPalindrom();   // true — wygląda jak metoda klasy string
```

Na tej zasadzie działa cały LINQ (`Where`, `Select`, `OrderBy`).

## Konstruktor statyczny

Wykonuje się **raz**, automatycznie, przed pierwszym użyciem klasy. Nie ma modyfikatora dostępu ani parametrów.

```csharp
public class Konfiguracja
{
    public static readonly string Wersja;
    static Konfiguracja()
    {
        Wersja = "1.0." + DateTime.Now.Year;
    }
}
```

## Stałe i pola tylko do odczytu

| | `const` | `static readonly` | `readonly` (instancji) |
|---|---|---|---|
| Kiedy ustalana | w czasie kompilacji | przy inicjalizacji klasy | w konstruktorze obiektu |
| Typy | proste i `string` | dowolne | dowolne |
| Statyczna | zawsze (niejawnie) | tak | nie |
| Przykład | `const int MaxGraczy = 4;` | `static readonly DateTime Start = DateTime.Now;` | `readonly Guid id = Guid.NewGuid();` |

## Metody dostępowe — gettery i settery

**Getter** zwraca wartość prywatnego pola, **setter** ją ustawia — z walidacją. W C# realizują to **właściwości** (akcesory `get` i `set`):

```csharp
public class Produkt
{
    private string nazwa = "";
    private decimal cena;

    public string Nazwa
    {
        get => nazwa;
        set
        {
            if (string.IsNullOrWhiteSpace(value))
                throw new ArgumentException("Nazwa nie może być pusta");
            nazwa = value.Trim();
        }
    }

    public decimal Cena
    {
        get => cena;
        set => cena = value >= 0 ? value : throw new ArgumentException("Cena ujemna");
    }

    public decimal CenaBrutto => cena * 1.23m;     // tylko getter, wartość wyliczana

    public int Ilosc { get; private set; }         // publiczny odczyt, prywatny zapis
    public void Przyjmij(int n) => Ilosc += n;
}
```

Odpowiednik w Javie i C++:

```java
private double cena;
public double getCena() { return cena; }
public void setCena(double cena) {
    if (cena < 0) throw new IllegalArgumentException("Cena ujemna");
    this.cena = cena;
}
```

Właściwość może być też **statyczna** (`public static int Licznik { get; private set; }`).

## Kiedy static, a kiedy nie

**static** — gdy: funkcja jest czysta (wynik zależy tylko od parametrów), potrzebny jest wspólny licznik lub konfiguracja, klasa narzędziowa.

**nie static** — gdy: metoda korzysta ze stanu obiektu, chcemy wielu niezależnych egzemplarzy, potrzebny jest polimorfizm (metody statyczne **nie mogą być wirtualne**) lub podmiana w testach.

Nadużywanie pól statycznych to w praktyce **zmienne globalne** — trudne do testowania i źródło błędów przy wielu wątkach.

## Na egzaminie

- `static` = jeden egzemplarz dla klasy, wywołanie przez nazwę klasy.
- Metoda statyczna nie ma `this` i nie odwoła się wprost do pól instancji.
- Metody wywoływane z `Main` muszą być `static` (albo wywołane na obiekcie) — błąd CS0120.
- `static class` — tylko składniki statyczne, bez obiektów (np. `Math`).
- Gettery/settery = właściwości `get` / `set`, setter z walidacją.

## Sprawdź się

1. Utworzono trzy obiekty klasy `Uczen` z przykładu. Ile wynosi `Uczen.Licznik` i jaki numer ma trzeci uczeń?
2. Dlaczego metoda statyczna nie może odwołać się do pola `Imie`?
3. Skąd się bierze błąd CS0120 w aplikacji konsolowej i jak go naprawić?
4. Podaj trzy przykłady klas statycznych z biblioteki .NET.
5. Zapisz właściwość `Wiek` z setterem odrzucającym wartości ujemne.

**Odpowiedzi:** 1. 3 i numer 3. 2. Bo metoda statyczna nie jest wywoływana na żadnym obiekcie — nie wiadomo, czyje `Imie` miałoby zostać użyte. 3. Z wywołania metody niestatycznej z poziomu statycznego `Main`; trzeba oznaczyć metodę `static` albo utworzyć obiekt i wywołać ją na nim. 4. Np. `Math`, `Console`, `Convert` (także `File`, `Path`). 5. `private int wiek; public int Wiek { get => wiek; set => wiek = value >= 0 ? value : throw new ArgumentException("Wiek ujemny"); }`.

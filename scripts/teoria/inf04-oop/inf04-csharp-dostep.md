**W skrócie:** **kwalifikatory (modyfikatory) dostępu** określają, **skąd** wolno odwołać się do klasy lub jej składnika. `public` — zewsząd, `private` — tylko z wnętrza tej samej klasy, `protected` — z tej klasy i z **klas pochodnych**, `internal` — z całego projektu (zestawu). Służą **hermetyzacji**: obiekt ukrywa szczegóły i pilnuje poprawności swoich danych, a na zewnątrz udostępnia tylko przemyślany interfejs. Domyślnie składniki klasy w C# są **prywatne**.

## Modyfikatory w C#

| Modyfikator | Ta sama klasa | Klasa pochodna (ten sam projekt) | Inna klasa w projekcie | Klasa pochodna w innym projekcie | Inny projekt |
|---|---|---|---|---|---|
| `public` | ✔ | ✔ | ✔ | ✔ | ✔ |
| `protected internal` | ✔ | ✔ | ✔ | ✔ | ✘ |
| `internal` | ✔ | ✔ | ✔ | ✘ | ✘ |
| `protected` | ✔ | ✔ | ✘ | ✔ | ✘ |
| `private protected` | ✔ | ✔ | ✘ | ✘ | ✘ |
| `private` | ✔ | ✘ | ✘ | ✘ | ✘ |

Na egzaminie liczą się przede wszystkim trzy: **public**, **protected**, **private**.

### Wartości domyślne

| Element | Domyślny dostęp |
|---|---|
| składnik klasy lub struktury (pole, metoda, właściwość) | `private` |
| klasa najwyższego poziomu (nie zagnieżdżona) | `internal` |
| składnik interfejsu | `public` |
| element wyliczenia `enum` | `public` |

Dobra praktyka: **zawsze pisz modyfikator jawnie** — kod jest czytelniejszy.

## Przykład

```csharp
public class Konto
{
    private decimal saldo;                 // tylko ta klasa
    protected string numer;                // ta klasa i pochodne
    public string Wlasciciel { get; }      // wszyscy

    public Konto(string wlasciciel, string numer)
    {
        Wlasciciel = wlasciciel;
        this.numer = numer;
    }

    public decimal Saldo => saldo;         // odczyt dla wszystkich

    public void Wplac(decimal kwota)
    {
        if (kwota <= 0) throw new ArgumentException("Kwota musi być dodatnia");
        saldo += kwota;
        Zapisz("wpłata", kwota);
    }

    protected void ZmienSaldo(decimal o) => saldo += o;   // dla klas pochodnych

    private void Zapisz(string typ, decimal kwota)        // szczegół wewnętrzny
        => Console.WriteLine($"[{numer}] {typ}: {kwota}");
}

public class KontoOszczednosciowe : Konto
{
    public decimal Oprocentowanie { get; set; } = 0.05m;

    public KontoOszczednosciowe(string w, string n) : base(w, n) { }

    public void DopiszOdsetki()
    {
        ZmienSaldo(Saldo * Oprocentowanie);   // OK — protected
        Console.WriteLine(numer);             // OK — protected
        // saldo += 1;                        // BŁĄD — private w klasie bazowej
        // Zapisz("x", 1);                    // BŁĄD — private
    }
}

// w innej klasie, np. Program
var k = new Konto("Ola", "PL01");
k.Wplac(100);              // OK — public
Console.WriteLine(k.Saldo);// OK
// k.saldo = 1000000;      // BŁĄD CS0122: niedostępny z powodu poziomu ochrony
// k.numer = "X";          // BŁĄD — protected
```

## Hermetyzacja (enkapsulacja)

**Hermetyzacja** to ukrywanie wewnętrznego stanu obiektu i udostępnianie go tylko przez kontrolowane metody i właściwości.

Korzyści:
- **ochrona poprawności danych** — saldo nie stanie się ujemne, wiek nie będzie −5,
- **swoboda zmian implementacji** — można zmienić sposób przechowywania danych bez psucia kodu, który używa klasy,
- **prostszy interfejs** — użytkownik klasy widzi tylko to, czego potrzebuje,
- łatwiejsze **testowanie i debugowanie** — dane zmieniają się w znanych miejscach.

### Metody dostępowe (getter i setter)

W innych językach (Java, C++) zamiast właściwości pisze się metody `getX()` / `setX()`. W C# ich rolę pełnią **właściwości**:

```csharp
// styl Java / C++
private int wiek;
public int GetWiek() { return wiek; }
public void SetWiek(int w) { if (w >= 0) wiek = w; }

// styl C# — właściwość
private int wiek;
public int Wiek
{
    get => wiek;
    set => wiek = value >= 0 ? value : throw new ArgumentException("Wiek ujemny");
}
```

Różne poziomy dostępu dla get i set:

```csharp
public int Punkty { get; private set; }      // każdy czyta, zmienia tylko klasa
public string Haslo { private get; set; }    // rzadko: tylko zapis z zewnątrz
```

## Inne modyfikatory (nie dotyczą dostępu, ale często idą w parze)

| Słowo | Znaczenie |
|---|---|
| `static` | składnik należy do klasy, nie do obiektu |
| `readonly` | pole ustawiane tylko w deklaracji lub konstruktorze |
| `const` | stała czasu kompilacji |
| `sealed` | klasy nie można dziedziczyć / metody nie można dalej nadpisywać |
| `abstract` | klasa niepełna / metoda bez implementacji |
| `virtual` / `override` | metoda może / jest nadpisywana w klasie pochodnej |

## Porównanie z innymi językami

| Język | Domyślny dostęp składnika klasy | Uwagi |
|---|---|---|
| **C#** | `private` | `internal` = w obrębie zestawu |
| **Java** | pakietowy (bez słowa kluczowego) | `protected` daje też dostęp w całym pakiecie |
| **C++** | `private` w `class`, `public` w `struct` | sekcje `public:`, `protected:`, `private:`; dziedziczenie też ma modyfikator |
| **JavaScript** | publiczny | pola prywatne z `#`: `#saldo` |
| **Python** | publiczny | konwencja `_nazwa`, „ukrywanie” przez `__nazwa` |

## Typowe błędy

- Wszystkie pola `public` — brak kontroli nad danymi.
- Getter zwracający **prywatną listę** — ktoś z zewnątrz może ją zmodyfikować. Lepiej udostępnić `IReadOnlyList` lub kopię:
  ```csharp
  private readonly List<int> oceny = new();
  public IReadOnlyList<int> Oceny => oceny;
  ```
- `protected` na polach „na wszelki wypadek” — klasy pochodne zaczynają zależeć od szczegółów implementacji; lepiej `protected` metody.

## Na egzaminie

- `public` — wszędzie, `protected` — klasa i pochodne, `private` — tylko klasa.
- Domyślnie składnik klasy w C# jest **prywatny**.
- Hermetyzacja: pola prywatne + publiczne właściwości/metody z walidacją.
- Błąd CS0122 = odwołanie do składnika niedostępnego z powodu poziomu ochrony.

## Sprawdź się

1. Pole w klasie zadeklarowano jako `int licznik;`. Jaki ma poziom dostępu?
2. Klasa `Pies` dziedziczy po `Zwierze`. Do których składników `Zwierze` ma dostęp: `public`, `protected`, `private`?
3. Zapisz właściwość `Punkty` typu `int`, którą można odczytać spoza klasy, a zmienić tylko w jej wnętrzu.
4. Podaj dwie korzyści z hermetyzacji.
5. Dlaczego zwrócenie z właściwości prywatnej `List` może łamać hermetyzację?

**Odpowiedzi:** 1. `private`. 2. Do `public` i `protected`, nie do `private`. 3. `public int Punkty { get; private set; }`. 4. Np. ochrona poprawności danych przez walidację; możliwość zmiany implementacji bez zmian w kodzie korzystającym z klasy. 5. Bo kod zewnętrzny dostaje odwołanie do tej samej listy i może dodawać lub usuwać elementy z pominięciem walidacji klasy.

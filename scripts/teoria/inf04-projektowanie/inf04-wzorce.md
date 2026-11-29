**W skrócie:** **wzorzec projektowy** to sprawdzone, nazwane rozwiązanie często powtarzającego się problemu w projektowaniu obiektowym — nie gotowy kod, tylko schemat układu klas. Klasyczny katalog „Gang of Four” (GoF) dzieli wzorce na **kreacyjne** (jak tworzyć obiekty), **strukturalne** (jak łączyć klasy w większe struktury) i **behawioralne** (jak obiekty współpracują). Podstawa programowa INF.04 wymienia z nazwy **metodę szablonową**, **fasadę** i **kompozyt** — te trzeba znać dokładnie, a kilka innych warto rozpoznawać.

## Podział wzorców

| Grupa | Rozwiązuje problem | Przykłady |
|---|---|---|
| **Kreacyjne** | tworzenie obiektów | Singleton, Metoda wytwórcza (Factory Method), Budowniczy (Builder), Prototyp |
| **Strukturalne** | składanie klas i obiektów | **Fasada**, **Kompozyt**, Adapter, Dekorator, Pełnomocnik (Proxy) |
| **Behawioralne** | podział odpowiedzialności i komunikacja | **Metoda szablonowa**, Strategia, Obserwator, Iterator, Polecenie (Command) |

## Metoda szablonowa (Template Method) — behawioralny

**Problem:** kilka klas wykonuje algorytm o tym samym przebiegu, różniąc się tylko niektórymi krokami.

**Rozwiązanie:** klasa bazowa definiuje **szkielet algorytmu** w jednej metodzie (szablonowej), która wywołuje kolejne kroki. Kroki zmienne są **abstrakcyjne** lub **wirtualne** i nadpisują je klasy pochodne. Kolejności kroków podklasy nie zmieniają.

```csharp
abstract class Raport
{
    // metoda szablonowa — ustalony przebieg
    public void Generuj()
    {
        PobierzDane();
        Naglowek();
        Tresc();          // krok zmienny
        Stopka();
    }

    private void PobierzDane() => Console.WriteLine("Pobieram dane z bazy...");
    protected virtual void Naglowek() => Console.WriteLine("== RAPORT ==");
    protected abstract void Tresc();
    protected virtual void Stopka() => Console.WriteLine("-- koniec --");
}

class RaportSprzedazy : Raport
{
    protected override void Tresc() => Console.WriteLine("Sprzedaż: 12 400 zł");
}

class RaportMagazynu : Raport
{
    protected override void Tresc() => Console.WriteLine("Stan: 320 sztuk");
    protected override void Naglowek() => Console.WriteLine("== MAGAZYN ==");
}

// użycie
Raport r = new RaportSprzedazy();
r.Generuj();
```

Zalety: brak powielania kodu, wspólny przebieg w jednym miejscu, zasada „**nie dzwoń do nas, my zadzwonimy do ciebie**” (klasa bazowa wywołuje metody podklas). Przykłady z życia: cykl życia strony/okna (`OnLoad`, `OnPaint`), testy jednostkowe (przygotowanie → test → sprzątanie).

## Fasada (Facade) — strukturalny

**Problem:** podsystem składa się z wielu klas o skomplikowanym użyciu; kod kliencki musiałby znać je wszystkie.

**Rozwiązanie:** jedna klasa **fasady** udostępnia **prosty interfejs** do złożonego podsystemu i sama koordynuje wywołania. Klient rozmawia tylko z fasadą.

```csharp
class Magazyn { public bool Dostepny(int id) => true; public void Zarezerwuj(int id) { } }
class Platnosci { public bool Obciaz(string karta, decimal kwota) => true; }
class Wysylka { public string Nadaj(string adres) => "PL123456"; }
class Powiadomienia { public void Email(string adres, string tresc) { } }

class SklepFasada
{
    private readonly Magazyn magazyn = new();
    private readonly Platnosci platnosci = new();
    private readonly Wysylka wysylka = new();
    private readonly Powiadomienia powiadomienia = new();

    public bool ZlozZamowienie(int produktId, string karta, decimal kwota, string adres, string email)
    {
        if (!magazyn.Dostepny(produktId)) return false;
        if (!platnosci.Obciaz(karta, kwota)) return false;
        magazyn.Zarezerwuj(produktId);
        string numer = wysylka.Nadaj(adres);
        powiadomienia.Email(email, $"Zamówienie wysłane, numer przesyłki {numer}");
        return true;
    }
}

// klient: jedna linia zamiast czterech podsystemów
new SklepFasada().ZlozZamowienie(7, "4111...", 199m, "Kraków", "a@b.pl");
```

Zalety: prostszy kod klienta, **luźne powiązanie** (zmiany w podsystemie nie dotykają klientów), czytelny punkt wejścia. Fasada nie zabrania korzystania z podsystemu bezpośrednio, gdy ktoś potrzebuje pełnych możliwości. Przykłady: klasa serwisu w aplikacji (np. `ZamowieniaService`), `File.ReadAllText` ukrywający strumienie i bufory.

## Kompozyt (Composite) — strukturalny

**Problem:** mamy strukturę drzewiastą (część–całość), a chcemy traktować **pojedynczy element i grupę elementów tak samo**.

**Rozwiązanie:** wspólny interfejs (komponent) dla **liścia** i **kompozytu**; kompozyt przechowuje listę dzieci (komponentów) i deleguje do nich operacje.

```csharp
interface IElement
{
    string Nazwa { get; }
    long Rozmiar();
    void Wypisz(string wciecie = "");
}

class Plik : IElement                      // liść
{
    public string Nazwa { get; }
    private readonly long bajty;
    public Plik(string nazwa, long bajty) { Nazwa = nazwa; this.bajty = bajty; }
    public long Rozmiar() => bajty;
    public void Wypisz(string w = "") => Console.WriteLine($"{w}{Nazwa} ({bajty} B)");
}

class Katalog : IElement                   // kompozyt
{
    public string Nazwa { get; }
    private readonly List<IElement> dzieci = new();
    public Katalog(string nazwa) => Nazwa = nazwa;
    public void Dodaj(IElement e) => dzieci.Add(e);
    public long Rozmiar() => dzieci.Sum(d => d.Rozmiar());   // rekurencja przez drzewo
    public void Wypisz(string w = "")
    {
        Console.WriteLine($"{w}[{Nazwa}]");
        foreach (var d in dzieci) d.Wypisz(w + "  ");
    }
}

var projekt = new Katalog("projekt");
var src = new Katalog("src");
src.Dodaj(new Plik("Program.cs", 1200));
projekt.Dodaj(src);
projekt.Dodaj(new Plik("README.md", 300));
Console.WriteLine(projekt.Rozmiar());   // 1500 — ta sama metoda dla pliku i katalogu
```

Przykłady: system plików, drzewo kontrolek w oknie (panel zawiera przyciski i inne panele), menu z podmenu, drzewo DOM, elementy rysunku zgrupowane w grafice wektorowej.

## Inne wzorce, które warto rozpoznać

| Wzorzec | Idea w jednym zdaniu | Gdzie go spotkasz |
|---|---|---|
| **Singleton** | klasa ma dokładnie jedną instancję z globalnym dostępem | konfiguracja, logger, połączenie z bazą |
| **Metoda wytwórcza** | podklasa decyduje, jaki obiekt utworzyć | tworzenie dokumentów różnych typów |
| **Budowniczy** | składanie złożonego obiektu krok po kroku | `StringBuilder`, budowanie zapytań |
| **Adapter** | dopasowuje niezgodny interfejs do oczekiwanego | integracja ze starą biblioteką |
| **Dekorator** | dokłada zachowanie, opakowując obiekt | strumienie: `BufferedStream` wokół `FileStream` |
| **Strategia** | wymienny algorytm za wspólnym interfejsem | różne sposoby liczenia rabatu lub sortowania |
| **Obserwator** | obiekty subskrybują powiadomienia o zmianie | **zdarzenia** w C# (`event`), `INotifyPropertyChanged` w MAUI/WPF |
| **Iterator** | sekwencyjny dostęp do elementów kolekcji | `foreach`, `IEnumerable` |
| **MVC / MVVM** | (wzorce architektoniczne) rozdział danych, widoku i logiki | ASP.NET MVC, WPF, .NET MAUI |

### Singleton — przykład

```csharp
sealed class Konfiguracja
{
    private static readonly Konfiguracja instancja = new();
    public static Konfiguracja Instancja => instancja;
    private Konfiguracja() { }          // prywatny konstruktor — nikt nie zrobi new
    public string Jezyk { get; set; } = "pl";
}
// Konfiguracja.Instancja.Jezyk
```

## Zasady stojące za wzorcami

- **Programuj do interfejsu, nie do implementacji.**
- **Kompozycja ponad dziedziczenie** (gdy się da).
- **SOLID**: pojedyncza odpowiedzialność, otwarte/zamknięte, podstawienie Liskov, segregacja interfejsów, odwrócenie zależności.
- **DRY** (Don't Repeat Yourself) i **KISS** (Keep It Simple).

## Na egzaminie

- Metoda szablonowa: **szkielet algorytmu w klasie bazowej**, kroki nadpisywane w podklasach.
- Fasada: **uproszczony interfejs** do złożonego podsystemu.
- Kompozyt: **drzewo część–całość**, liść i grupa mają wspólny interfejs.
- Grupy: kreacyjne, strukturalne, behawioralne.

## Sprawdź się

1. Który wzorzec zastosujesz, by kod okna nie musiał znać pięciu klas obsługujących zamówienie?
2. Menu ma pozycje i podmenu, które zawierają kolejne pozycje. Jaki wzorzec opisuje tę strukturę?
3. Jaką rolę pełni metoda `Generuj()` w przykładzie metody szablonowej i czy podklasa powinna ją nadpisywać?
4. Do której grupy należy wzorzec Singleton?
5. Jaki wzorzec realizują zdarzenia (`event`) w C#?

**Odpowiedzi:** 1. Fasadę. 2. Kompozyt. 3. To metoda szablonowa — ustala kolejność kroków; podklasy nadpisują tylko pojedyncze kroki, nie samą metodę szablonową. 4. Do kreacyjnych. 5. Obserwatora.

**W skrócie:** **paradygmat programowania** to sposób myślenia o programie i budowania go. W **programowaniu strukturalnym (proceduralnym)** program to ciąg instrukcji podzielony na **funkcje**, które operują na danych przekazywanych jako parametry; sterowanie opiera się na trzech konstrukcjach: sekwencji, wyborze i iteracji (bez `goto`). W **programowaniu obiektowym** program składa się z **obiektów**, które łączą **dane (pola) i zachowanie (metody)** i komunikują się ze sobą. Inne ważne paradygmaty to **funkcyjny**, **deklaratywny** i **zdarzeniowy**.

## Programowanie strukturalne

Zasady:
- program budowany z **trzech struktur sterujących**: **sekwencja** (instrukcje po kolei), **selekcja** (`if`, `switch`), **iteracja** (`for`, `while`),
- podział na **procedury i funkcje** (dekompozycja zstępująca — duży problem dzielony na mniejsze),
- unikanie instrukcji skoku `goto` (twierdzenie Böhma–Jacopiniego: każdy algorytm da się zapisać trzema strukturami),
- dane i funkcje są **oddzielone**.

```c
// C — strukturalnie: dane w strukturze, funkcje osobno
struct Konto { char wlasciciel[50]; double saldo; };

void wplac(struct Konto *k, double kwota) { k->saldo += kwota; }
int wyplac(struct Konto *k, double kwota) {
    if (kwota > k->saldo) return 0;
    k->saldo -= kwota;
    return 1;
}
```

Języki: C, Pascal, wczesny BASIC; w każdym nowoczesnym języku też można pisać strukturalnie.

## Programowanie obiektowe (OOP)

Zasady:
- **klasa** — szablon (typ) opisujący dane i zachowanie,
- **obiekt** — konkretny egzemplarz klasy, ma własny stan,
- **cztery filary**: **abstrakcja**, **hermetyzacja**, **dziedziczenie**, **polimorfizm**,
- obiekty współpracują, wywołując swoje metody („wysyłając komunikaty”).

```csharp
class Konto
{
    public string Wlasciciel { get; }
    public decimal Saldo { get; private set; }      // nikt z zewnątrz nie ustawi salda wprost

    public Konto(string wlasciciel) => Wlasciciel = wlasciciel;

    public void Wplac(decimal kwota)
    {
        if (kwota <= 0) throw new ArgumentException("Kwota musi być dodatnia");
        Saldo += kwota;
    }

    public bool Wyplac(decimal kwota)
    {
        if (kwota > Saldo) return false;
        Saldo -= kwota;
        return true;
    }
}
```

Różnica w praktyce: w wersji strukturalnej każdy może napisać `k.saldo = -1000;`, w obiektowej klasa **pilnuje swoich danych** (hermetyzacja) — saldo zmienia się tylko przez metody z walidacją.

Języki: C#, Java, C++ (wieloparadygmatowy), Python, Kotlin, Swift; JavaScript — obiektowy oparty na prototypach (z klasami jako „cukrem składniowym”).

## Porównanie

| Cecha | Strukturalne | Obiektowe |
|---|---|---|
| Jednostka programu | funkcja / procedura | klasa i obiekt |
| Dane a operacje | oddzielone | połączone w obiekcie |
| Ochrona danych | słaba (dane często globalne lub przekazywane wszędzie) | hermetyzacja, modyfikatory dostępu |
| Ponowne użycie | funkcje, biblioteki | dziedziczenie, kompozycja, polimorfizm |
| Modelowanie | kroki algorytmu | obiekty świata rzeczywistego (Klient, Zamówienie) |
| Dobre do | małych programów, algorytmów, systemów wbudowanych | dużych systemów, aplikacji okienkowych i webowych, pracy zespołowej |
| Wady | trudne w utrzymaniu przy dużym kodzie | większy narzut projektowy, łatwo „przeprojektować” |

## Inne paradygmaty

| Paradygmat | Idea | Przykłady |
|---|---|---|
| **Funkcyjny** | program to złożenie **funkcji czystych** (bez efektów ubocznych), dane **niezmienne**, funkcje jako wartości | Haskell, F#, elementy w C# (LINQ, lambdy), JavaScript (`map`, `filter`, `reduce`) |
| **Deklaratywny** | opisujesz **co** chcesz uzyskać, nie **jak** | SQL, HTML, CSS, XAML |
| **Imperatywny** | opisujesz **jak** — kolejne kroki zmieniające stan | strukturalny i obiektowy to odmiany imperatywnego |
| **Zdarzeniowy** | kod reaguje na **zdarzenia** (kliknięcie, nadejście danych) | aplikacje okienkowe (WinForms, WPF, MAUI), JavaScript w przeglądarce |
| **Logiczny** | fakty i reguły, a system sam wyprowadza wnioski | Prolog |

Przykład tego samego zadania imperatywnie i funkcyjnie:

```csharp
// imperatywnie: suma kwadratów liczb parzystych
int suma = 0;
foreach (int x in liczby)
    if (x % 2 == 0) suma += x * x;

// funkcyjnie (LINQ)
int suma2 = liczby.Where(x => x % 2 == 0).Select(x => x * x).Sum();
```

```sql
-- deklaratywnie: co chcę dostać, a nie jak to znaleźć
SELECT nazwisko FROM uczniowie WHERE klasa = '3a' ORDER BY nazwisko;
```

## Języki wieloparadygmatowe

Większość współczesnych języków łączy paradygmaty: **C#** jest obiektowy, ma elementy funkcyjne (LINQ, lambdy, rekordy) i zdarzeniowe (`event`); **C++** pozwala pisać strukturalnie i obiektowo; **JavaScript** — obiektowo, funkcyjnie i zdarzeniowo. Na egzaminie INF.04 część konsolowa często jest **strukturalna** (algorytm w funkcji), a część z aplikacją — **obiektowa i zdarzeniowa**.

## Na egzaminie

- Strukturalne: funkcje + trzy struktury sterujące (sekwencja, wybór, iteracja); dane oddzielone od funkcji.
- Obiektowe: klasy i obiekty, dane + metody razem; filary: abstrakcja, hermetyzacja, dziedziczenie, polimorfizm.
- Deklaratywne: SQL, HTML — opis wyniku, nie kroków.
- Zdarzeniowe: aplikacje okienkowe i mobilne.

## Sprawdź się

1. Jakie trzy struktury sterujące wystarczą do zapisania każdego algorytmu w programowaniu strukturalnym?
2. Czym w programowaniu obiektowym różni się klasa od obiektu?
3. Do którego paradygmatu należy SQL?
4. Wskaż zaletę obiektowej wersji klasy `Konto` względem strukturalnej `struct Konto`.
5. Jaki paradygmat dominuje w aplikacji okienkowej, w której kod uruchamia się po kliknięciu przycisku?

**Odpowiedzi:** 1. Sekwencja, selekcja (wybór), iteracja (pętla). 2. Klasa to szablon/typ, obiekt to konkretny egzemplarz klasy z własnym stanem. 3. Do deklaratywnego. 4. Hermetyzacja — saldo można zmienić tylko metodami z walidacją, nie da się ustawić np. ujemnej wartości z zewnątrz. 5. Programowanie zdarzeniowe (w połączeniu z obiektowym).

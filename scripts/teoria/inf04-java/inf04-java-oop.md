**W skrócie:** w Javie klasa dziedziczy po **jednej** klasie słowem **`extends`** i może implementować **wiele interfejsów** słowem **`implements`**. Wszystkie metody instancji (poza `private`, `static`, `final`) są **domyślnie wirtualne** — nadpisanie w podklasie od razu daje polimorfizm; adnotacja **`@Override`** każe kompilatorowi to sprawdzić. **Klasa abstrakcyjna** (`abstract class`) nie może mieć obiektów i może zawierać metody bez ciała; **interfejs** to kontrakt, który od Javy 8 może mieć też metody **`default`** i **`static`**.

## Dziedziczenie

```java
public class Pracownik {
    protected String imie;
    protected double pensja;

    public Pracownik(String imie, double pensja) {
        this.imie = imie;
        this.pensja = pensja;
    }

    public double wyplata() { return pensja; }

    @Override
    public String toString() { return imie + ": " + wyplata() + " zl"; }
}

public class Kierownik extends Pracownik {
    private double premia;

    public Kierownik(String imie, double pensja, double premia) {
        super(imie, pensja);           // konstruktor bazowy — PIERWSZA instrukcja
        this.premia = premia;
    }

    @Override
    public double wyplata() {
        return super.wyplata() + premia;   // wywołanie wersji z klasy bazowej
    }
}
```

- `extends` — dziedziczenie, **tylko jedna** klasa bazowa.
- `super(...)` — konstruktor bazowy; jeśli go nie napiszemy, kompilator wstawi `super()` (wymaga konstruktora bezparametrowego w bazowej).
- `super.metoda()` — wersja z klasy bazowej.
- Każda klasa pośrednio dziedziczy po `java.lang.Object`.
- `final class` — nie można po niej dziedziczyć, `final` metoda — nie można jej nadpisać.

## Polimorfizm

```java
List<Pracownik> zespol = List.of(
    new Pracownik("Ola", 5000),
    new Kierownik("Jan", 7000, 1500)
);
for (Pracownik p : zespol) {
    System.out.println(p);     // Ola: 5000.0 zl   Jan: 8500.0 zl
}
```

W Javie nie trzeba oznaczać metod jako `virtual` — wybór wersji następuje w czasie działania według rzeczywistego typu obiektu. **`@Override`** nie jest obowiązkowe, ale chroni przed literówką (bez niego `wyplta()` byłaby nową metodą, a nie nadpisaniem).

Sprawdzanie typu:

```java
if (p instanceof Kierownik k) {      // Java 16+: sprawdzenie + rzutowanie
    System.out.println("Kierownik " + k.imie);
}
Kierownik k2 = (Kierownik) p;        // ClassCastException, gdy p nie jest Kierownikiem
```

## Klasy abstrakcyjne

```java
public abstract class Figura {
    private final String nazwa;

    protected Figura(String nazwa) { this.nazwa = nazwa; }

    public abstract double pole();          // bez ciała
    public abstract double obwod();

    public String opis() {                  // zwykła metoda
        return String.format("%s: pole=%.2f, obwod=%.2f", nazwa, pole(), obwod());
    }
}

public class Kolo extends Figura {
    private final double r;
    public Kolo(double r) { super("Kolo"); this.r = r; }
    @Override public double pole() { return Math.PI * r * r; }
    @Override public double obwod() { return 2 * Math.PI * r; }
}

// Figura f = new Figura("x");   // BŁĄD — klasa abstrakcyjna
Figura f = new Kolo(2);
System.out.println(f.opis());
```

Klasa z choć jedną metodą abstrakcyjną **musi** być abstrakcyjna. Podklasa musi zaimplementować wszystkie metody abstrakcyjne albo sama być abstrakcyjna.

## Interfejsy

```java
public interface Platnosc {
    double PROWIZJA = 0.01;                     // stała: domyślnie public static final

    boolean zaplac(double kwota);               // domyślnie public abstract

    default String potwierdzenie(double kwota) {// metoda domyślna (Java 8+)
        return "Zaplacono " + kwota + " zl";
    }

    static boolean poprawnaKwota(double k) {    // metoda statyczna interfejsu
        return k > 0;
    }
}

public interface Zwrot {
    void zwroc(double kwota);
}

public class Karta implements Platnosc, Zwrot {  // wiele interfejsów
    @Override public boolean zaplac(double kwota) { /* ... */ return true; }
    @Override public void zwroc(double kwota) { /* ... */ }
}

// klasa może naraz dziedziczyć i implementować
public class KartaFirmowa extends Karta implements Comparable<KartaFirmowa> { /* ... */ }
```

Cechy interfejsu:
- metody abstrakcyjne domyślnie `public abstract`, pola — `public static final` (stałe),
- **brak konstruktorów** i pól instancji,
- metody `default` (z implementacją), `static`, a od Javy 9 także `private`,
- interfejs może dziedziczyć po innych interfejsach (`interface A extends B, C`).

**Interfejs funkcyjny** — dokładnie jedna metoda abstrakcyjna; można go implementować **lambdą**:

```java
@FunctionalInterface
interface Operacja { int wykonaj(int a, int b); }

Operacja dodaj = (a, b) -> a + b;
dodaj.wykonaj(2, 3);   // 5
```

Gotowe interfejsy funkcyjne (`java.util.function`): `Function`, `Predicate`, `Consumer`, `Supplier`, `Comparator`.

## Ważne interfejsy biblioteki standardowej

| Interfejs | Metoda | Zastosowanie |
|---|---|---|
| `Comparable<T>` | `compareTo(T o)` | naturalny porządek — `Collections.sort(lista)` |
| `Comparator<T>` | `compare(T a, T b)` | porządek zewnętrzny — `lista.sort(Comparator.comparing(Uczen::getNazwisko))` |
| `Iterable<T>` | `iterator()` | pętla for-each |
| `Runnable` | `run()` | zadanie do wykonania w wątku |
| `AutoCloseable` | `close()` | `try-with-resources` |

```java
public class Uczen implements Comparable<Uczen> {
    private String nazwisko;
    @Override
    public int compareTo(Uczen o) { return nazwisko.compareTo(o.nazwisko); }
}
```

## Klasa abstrakcyjna czy interfejs

| | Klasa abstrakcyjna | Interfejs |
|---|---|---|
| Słowo przy klasie potomnej | `extends` (jedna) | `implements` (wiele) |
| Pola instancji | tak | nie (tylko stałe) |
| Konstruktory | tak | nie |
| Metody z ciałem | tak | `default`, `static`, `private` |
| Relacja | „jest” — wspólna natura | „potrafi” — zdolność |

## Kompozycja zamiast dziedziczenia

Dziedziczenie tylko dla relacji „jest”. Dla relacji „ma” — pole innej klasy:

```java
public class Samochod {
    private final Silnik silnik;          // samochód MA silnik
    public Samochod(Silnik s) { this.silnik = s; }
}
```

## Porównanie z C#

| | Java | C# |
|---|---|---|
| Dziedziczenie | `extends` | `:` |
| Implementacja interfejsu | `implements` | `:` |
| Konstruktor bazowy | `super(...)` w ciele | `: base(...)` w nagłówku |
| Metody wirtualne | domyślnie wszystkie | tylko `virtual` |
| Nadpisanie | `@Override` (adnotacja, zalecana) | `override` (wymagane) |
| Zakaz dziedziczenia | `final` | `sealed` |

## Na egzaminie

- `class B extends A` — jedna klasa bazowa; `implements X, Y` — wiele interfejsów.
- `super(...)` jako pierwsza instrukcja konstruktora.
- Metody w Javie są domyślnie wirtualne; `@Override` sprawdza nadpisanie.
- `abstract class` — bez obiektów; `interface` — kontrakt, pola to stałe.
- `Comparable` (`compareTo`) do sortowania własnych obiektów.

## Sprawdź się

1. Jak w Javie zapisać klasę `Kot`, która dziedziczy po `Zwierze` i implementuje `Comparable<Kot>`?
2. Co się stanie, jeśli w konstruktorze klasy pochodnej nie wywołamy `super(...)`, a klasa bazowa ma tylko konstruktor z parametrami?
3. Do czego służy adnotacja `@Override`?
4. Jakie modyfikatory mają niejawnie pola zadeklarowane w interfejsie?
5. Czym różni się `Comparable` od `Comparator`?

**Odpowiedzi:** 1. `public class Kot extends Zwierze implements Comparable<Kot>`. 2. Błąd kompilacji — kompilator wstawi `super()`, a takiego konstruktora nie ma. 3. Kompilator sprawdza, czy metoda rzeczywiście nadpisuje metodę z klasy bazowej lub interfejsu. 4. `public static final` (są stałymi). 5. `Comparable` implementuje sama klasa (naturalny porządek, `compareTo`), `Comparator` to osobny obiekt porównujący (`compare`) — można mieć wiele różnych porządków.

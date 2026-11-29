**W skrócie:** w Javie cały kod jest w **klasach**. Klasa ma **pola**, **konstruktory** i **metody**; obiekt tworzy się operatorem `new`. Dostęp regulują modyfikatory **`public`**, **`protected`**, **`private`** i **domyślny (pakietowy)** — bez słowa kluczowego, widoczny w obrębie pakietu. Java **nie ma właściwości** jak C#, więc do pól prywatnych dostęp dają metody **`getX()`** i **`setX()`**. Każda klasa dziedziczy po `Object`, więc warto nadpisywać `toString()`, `equals()` i `hashCode()`.

## Klasa i obiekt

```java
public class Uczen {
    // pola prywatne
    private String imie;
    private String nazwisko;
    private int rokUrodzenia;
    private final List<Integer> oceny = new ArrayList<>();

    // pole statyczne — wspólne dla wszystkich obiektów
    private static int licznik = 0;

    // konstruktor
    public Uczen(String imie, String nazwisko, int rokUrodzenia) {
        this.imie = imie;                 // this — pole obiektu
        this.nazwisko = nazwisko;
        setRokUrodzenia(rokUrodzenia);    // walidacja przez setter
        licznik++;
    }

    // przeciążony konstruktor wywołujący inny przez this(...)
    public Uczen(String imie, String nazwisko) {
        this(imie, nazwisko, 2008);
    }

    // gettery i settery
    public String getImie() { return imie; }
    public int getRokUrodzenia() { return rokUrodzenia; }

    public void setRokUrodzenia(int rok) {
        if (rok < 1900 || rok > java.time.Year.now().getValue())
            throw new IllegalArgumentException("Nieprawidlowy rok: " + rok);
        this.rokUrodzenia = rok;
    }

    // metody
    public void dodajOcene(int ocena) {
        if (ocena < 1 || ocena > 6) throw new IllegalArgumentException("Ocena 1-6");
        oceny.add(ocena);
    }

    public double srednia() {
        if (oceny.isEmpty()) return 0;
        int suma = 0;
        for (int o : oceny) suma += o;
        return (double) suma / oceny.size();
    }

    public static int getLicznik() { return licznik; }

    @Override
    public String toString() {
        return imie + " " + nazwisko + " (sr. " + String.format("%.2f", srednia()) + ")";
    }
}
```

Użycie:

```java
Uczen u = new Uczen("Jan", "Kowalski", 2008);
u.dodajOcene(5);
u.dodajOcene(4);
System.out.println(u);                 // wywołuje toString()
System.out.println(u.srednia());       // 4.5
System.out.println(Uczen.getLicznik());// przez nazwę klasy
```

Konwencja JavaBeans: getter `getNazwa()`, dla `boolean` — `isAktywny()`, setter `setNazwa(...)`. IDE generuje je automatycznie (IntelliJ: `Alt+Insert` → Getter and Setter).

## Konstruktory

- Nazwa = nazwa klasy, **brak typu zwracanego**.
- Bez żadnego konstruktora kompilator dodaje **domyślny bezparametrowy**; po napisaniu własnego — domyślny znika.
- `this(...)` — wywołanie innego konstruktora tej klasy, musi być **pierwszą instrukcją**.
- `super(...)` — wywołanie konstruktora klasy bazowej, też jako pierwsza instrukcja.
- Pola niezainicjowane dostają wartości domyślne (0, `false`, `null`).

## Modyfikatory dostępu

| Modyfikator | Ta sama klasa | Ten sam pakiet | Podklasa w innym pakiecie | Wszędzie |
|---|---|---|---|---|
| `public` | ✔ | ✔ | ✔ | ✔ |
| `protected` | ✔ | ✔ | ✔ | ✘ |
| *(brak — pakietowy)* | ✔ | ✔ | ✘ | ✘ |
| `private` | ✔ | ✘ | ✘ | ✘ |

Różnice względem C#:
- brak modyfikatora w Javie = **dostęp pakietowy**, w C# = `private`,
- `protected` w Javie daje dostęp także **wszystkim klasom w tym samym pakiecie**.

Klasa najwyższego poziomu może być tylko `public` albo pakietowa; w jednym pliku najwyżej jedna klasa `public`.

## Inne modyfikatory

| Słowo | Znaczenie |
|---|---|
| `static` | składnik klasy, nie obiektu |
| `final` (pole) | wartość ustawiona raz (w deklaracji lub konstruktorze) |
| `final` (metoda) | nie można nadpisać |
| `final` (klasa) | nie można dziedziczyć (np. `String`) |
| `abstract` | klasa/metoda abstrakcyjna |

## Metody klasy Object

| Metoda | Do czego | Domyślnie |
|---|---|---|
| `toString()` | tekstowy opis obiektu | `Uczen@1b6d3586` |
| `equals(Object o)` | porównanie zawartości | porównuje referencje (jak `==`) |
| `hashCode()` | skrót do `HashMap`/`HashSet` | oparty na adresie |
| `getClass()` | informacja o typie | |

Kontrakt: jeśli nadpisujesz `equals`, **musisz** nadpisać `hashCode` (równe obiekty → równe skróty), inaczej `HashSet` i `HashMap` działają błędnie.

```java
@Override
public boolean equals(Object o) {
    if (this == o) return true;
    if (!(o instanceof Uczen inny)) return false;     // pattern matching (Java 16+)
    return imie.equals(inny.imie) && nazwisko.equals(inny.nazwisko);
}

@Override
public int hashCode() {
    return java.util.Objects.hash(imie, nazwisko);
}
```

## Rekordy (Java 16+)

Do klas przechowujących dane — kompilator generuje konstruktor, gettery (`nazwa()`), `equals`, `hashCode`, `toString`:

```java
public record Produkt(String nazwa, double cena) {
    public Produkt {                         // konstruktor kompaktowy — walidacja
        if (cena < 0) throw new IllegalArgumentException("Cena ujemna");
    }
}
Produkt p = new Produkt("Mysz", 49.99);
p.nazwa();    // "Mysz"
```

## Przekazywanie argumentów

Java przekazuje **zawsze przez wartość** — ale dla obiektów wartością jest **referencja**. Metoda może więc zmienić **stan** obiektu, ale nie podmieni obiektu na zewnątrz:

```java
void zmien(Uczen u) {
    u.dodajOcene(6);          // zmiana widoczna na zewnątrz
    u = new Uczen("X", "Y");  // NIE wpływa na zmienną wywołującego
}
```

## Wyliczenia (enum)

```java
public enum Dzien { PON, WT, SR, CZW, PT, SOB, ND;
    public boolean weekend() { return this == SOB || this == ND; }
}
Dzien d = Dzien.SOB;
d.weekend();          // true
Dzien.valueOf("PT");  // z napisu
```

## Na egzaminie

- Pola `private` + publiczne gettery/settery (`getImie`, `setImie`, `isAktywny`).
- `this(...)` / `super(...)` — pierwsza instrukcja konstruktora.
- Brak modyfikatora = dostęp **pakietowy**.
- Nadpisuj `toString()`; `equals()` zawsze razem z `hashCode()`.
- `final` — stała / brak nadpisywania / brak dziedziczenia.

## Sprawdź się

1. Jaki dostęp ma pole zadeklarowane jako `int wiek;` w klasie Javy?
2. Jak nazwiesz getter dla pola `boolean aktywny`?
3. Co wypisze `System.out.println(u)`, jeśli klasa nie nadpisuje `toString()`?
4. Dlaczego przy nadpisaniu `equals()` trzeba też nadpisać `hashCode()`?
5. Czy metoda może przez parametr podmienić obiekt w zmiennej wywołującego? Uzasadnij.

**Odpowiedzi:** 1. Pakietowy (widoczne w klasach tego samego pakietu). 2. `isAktywny()`. 3. Nazwę klasy i skrót, np. `Uczen@1b6d3586`. 4. Bo kolekcje haszujące (`HashMap`, `HashSet`) najpierw porównują `hashCode` — równe obiekty o różnych skrótach nie zostałyby uznane za równe. 5. Nie — Java przekazuje kopię referencji; metoda może zmienić stan obiektu, ale przypisanie nowego obiektu do parametru nie zmienia zmiennej na zewnątrz.

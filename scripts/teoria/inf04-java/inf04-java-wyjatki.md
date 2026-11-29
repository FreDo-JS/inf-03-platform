**W skrócie:** wyjątki w Javie obsługuje się konstrukcją **`try` / `catch` / `finally`**, a zgłasza słowem **`throw`**. Wyróżnikiem Javy są wyjątki **kontrolowane (checked)** — np. `IOException` — które kompilator **zmusza** obsłużyć w `catch` albo zadeklarować w nagłówku metody słowem **`throws`**. Wyjątki **niekontrolowane (unchecked)** dziedziczą po `RuntimeException` (np. `NullPointerException`, `ArithmeticException`) i obsługa nie jest wymagana. Zasoby (pliki, połączenia) zamyka się automatycznie w **`try-with-resources`**.

## Składnia

```java
Scanner sc = new Scanner(System.in);
try {
    System.out.print("Podaj dzielna: ");
    int a = Integer.parseInt(sc.nextLine());
    System.out.print("Podaj dzielnik: ");
    int b = Integer.parseInt(sc.nextLine());
    System.out.println("Wynik: " + a / b);
} catch (NumberFormatException e) {
    System.out.println("To nie jest liczba calkowita.");
} catch (ArithmeticException e) {
    System.out.println("Nie mozna dzielic przez zero.");
} catch (Exception e) {
    System.out.println("Nieoczekiwany blad: " + e.getMessage());
} finally {
    System.out.println("Koniec.");      // wykona się zawsze
}
```

- `catch` sprawdzane są **od góry** — bardziej szczegółowe najpierw (odwrotna kolejność to błąd kompilacji „exception has already been caught”).
- **Multi-catch** (Java 7+): `catch (NumberFormatException | ArithmeticException e)`.
- `finally` wykonuje się po `try`/`catch` zawsze, także po `return`.

## Hierarchia

```text
Throwable
├── Error                      — poważne błędy JVM, nie obsługujemy (OutOfMemoryError, StackOverflowError)
└── Exception                  — CHECKED (poza RuntimeException)
    ├── IOException
    │   ├── FileNotFoundException
    │   └── ...
    ├── SQLException
    ├── InterruptedException
    └── RuntimeException       — UNCHECKED
        ├── NullPointerException
        ├── ArithmeticException
        ├── ArrayIndexOutOfBoundsException
        ├── IndexOutOfBoundsException
        ├── ClassCastException
        ├── IllegalArgumentException
        │   └── NumberFormatException
        ├── IllegalStateException
        ├── UnsupportedOperationException
        └── ConcurrentModificationException
```

## Wyjątki kontrolowane a niekontrolowane

| | Checked | Unchecked |
|---|---|---|
| Dziedziczy po | `Exception` (nie `RuntimeException`) | `RuntimeException` (lub `Error`) |
| Kompilator wymaga obsługi | **tak** — `catch` lub `throws` | nie |
| Typowa przyczyna | zewnętrzne okoliczności: brak pliku, błąd sieci, bazy | błąd programisty: `null`, zły indeks, zły argument |
| Przykłady | `IOException`, `SQLException`, `FileNotFoundException` | `NullPointerException`, `ArithmeticException`, `NumberFormatException` |

```java
// metoda deklaruje, że może zgłosić wyjątek kontrolowany
public static String wczytaj(String sciezka) throws IOException {
    return java.nio.file.Files.readString(java.nio.file.Path.of(sciezka));
}

public static void main(String[] args) {
    try {
        System.out.println(wczytaj("dane.txt"));
    } catch (IOException e) {          // bez tego — błąd kompilacji
        System.out.println("Nie udalo sie odczytac pliku: " + e.getMessage());
    }
}
```

`throws` — w **nagłówku** metody, deklaracja; `throw` — w **ciele**, zgłoszenie konkretnego wyjątku.

## Zgłaszanie wyjątków

```java
public void wyplac(double kwota) {
    if (kwota <= 0)
        throw new IllegalArgumentException("Kwota musi byc dodatnia");
    if (kwota > saldo)
        throw new IllegalStateException("Brak srodkow");
    saldo -= kwota;
}
```

## Własne wyjątki

```java
// kontrolowany
public class BrakSrodkowException extends Exception {
    private final double brakuje;
    public BrakSrodkowException(double brakuje) {
        super("Brakuje " + brakuje + " zl");
        this.brakuje = brakuje;
    }
    public double getBrakuje() { return brakuje; }
}

// niekontrolowany
public class NieprawidlowyPeselException extends RuntimeException {
    public NieprawidlowyPeselException(String pesel) {
        super("Nieprawidlowy PESEL: " + pesel);
    }
}

public void wyplac(double kwota) throws BrakSrodkowException {
    if (kwota > saldo) throw new BrakSrodkowException(kwota - saldo);
    saldo -= kwota;
}
```

## try-with-resources (Java 7+)

Zasób implementujący `AutoCloseable` zostanie **automatycznie zamknięty** po bloku — także przy wyjątku.

```java
try (BufferedReader br = new BufferedReader(new FileReader("dane.txt"));
     PrintWriter pw = new PrintWriter("wynik.txt")) {
    String linia;
    while ((linia = br.readLine()) != null) {
        pw.println(linia.toUpperCase());
    }
} catch (FileNotFoundException e) {
    System.out.println("Brak pliku");
} catch (IOException e) {
    System.out.println("Blad odczytu");
}
```

Odpowiednik `using` w C#.

## Informacje o wyjątku

```java
catch (Exception e) {
    e.getMessage();          // komunikat
    e.getClass().getName();  // typ
    e.printStackTrace();     // pełny ślad stosu na standardowe wyjście błędów
    e.getCause();            // przyczyna (wyjątek opakowany)
}
```

**Opakowywanie** — zamiana wyjątku niskiego poziomu na wyjątek aplikacji z zachowaniem przyczyny:

```java
catch (SQLException e) {
    throw new RuntimeException("Nie udalo sie zapisac ucznia", e);
}
```

## Dobre praktyki

- Nie łap ogólnego `Exception`, gdy umiesz obsłużyć konkretny typ.
- **Nigdy pusty `catch {}`** — przynajmniej zaloguj błąd.
- Nie łap `Error` (np. `OutOfMemoryError`) — program i tak jest w złym stanie.
- Waliduj dane warunkiem, zanim pozwolisz na wyjątek (np. sprawdź `b != 0`, użyj `hasNextInt()` w `Scanner`).
- Komunikat dla użytkownika — prosty; `printStackTrace` — tylko w logach/podczas debugowania.
- `Objects.requireNonNull(x, "x nie moze byc null")` — szybka walidacja argumentów.

## Porównanie z C#

| | Java | C# |
|---|---|---|
| Wyjątki kontrolowane | **tak** (`throws` w nagłówku) | nie |
| Zwalnianie zasobów | try-with-resources | `using` |
| Kilka typów w jednym catch | `catch (A \| B e)` | `catch (Exception e) when (...)` lub osobne bloki |
| Błąd parsowania liczby | `NumberFormatException` | `FormatException` |
| Dereferencja null | `NullPointerException` | `NullReferenceException` |

## Na egzaminie

- `try` / `catch` / `finally`; `throw` zgłasza, `throws` deklaruje.
- Checked (`IOException`) — trzeba obsłużyć lub zadeklarować; unchecked (`RuntimeException`) — nie trzeba.
- `Integer.parseInt("abc")` → `NumberFormatException`; `5 / 0` → `ArithmeticException`.
- try-with-resources zamyka zasoby automatycznie.
- Kolejność `catch`: od szczegółowego do ogólnego.

## Sprawdź się

1. Czym różni się `throw` od `throws`?
2. Czy `NullPointerException` trzeba deklarować w nagłówku metody?
3. Metoda czyta plik i może zgłosić `IOException`. Jakie są dwie możliwości, by kod się skompilował?
4. Jaki wyjątek zgłosi `int[] t = new int[2]; t[2] = 5;`?
5. Jaką zaletę ma try-with-resources nad zamykaniem pliku w `finally`?

**Odpowiedzi:** 1. `throw` zgłasza wyjątek w ciele metody, `throws` w nagłówku deklaruje, jakie wyjątki kontrolowane metoda może zgłosić. 2. Nie — to wyjątek niekontrolowany (dziedziczy po `RuntimeException`). 3. Obsłużyć go w `try-catch` albo dodać `throws IOException` do nagłówka metody. 4. `ArrayIndexOutOfBoundsException`. 5. Zasób zamyka się automatycznie (nawet przy wyjątku), kod jest krótszy i nie ma ryzyka zapomnienia `close()` lub błędu w samym zamykaniu.

**W skrócie:** Java to obiektowy język kompilowany do **kodu bajtowego (bytecode)**, który wykonuje **maszyna wirtualna Javy (JVM)** — stąd hasło „napisz raz, uruchamiaj wszędzie”. Do pisania programów potrzebny jest **JDK** (Java Development Kit: kompilator `javac`, narzędzia i biblioteki), do samego uruchamiania wystarczy środowisko uruchomieniowe (**JRE**, dziś zwykle część JDK). Każdy kod jest w **klasie**, program startuje od metody `public static void main(String[] args)`, a nazwa pliku musi być taka jak nazwa klasy publicznej.

## JDK, JRE, JVM

| Skrót | Pełna nazwa | Zawartość | Kto potrzebuje |
|---|---|---|---|
| **JVM** | Java Virtual Machine | wykonuje bytecode, zarządza pamięcią (garbage collector), kompiluje JIT | każdy komputer uruchamiający program |
| **JRE** | Java Runtime Environment | JVM + biblioteki standardowe | użytkownik programu |
| **JDK** | Java Development Kit | JRE + `javac`, `jar`, `javadoc`, `jshell`, debugger | programista |

Dystrybucje JDK: Oracle JDK, **OpenJDK** (Eclipse Temurin, Microsoft Build of OpenJDK, Amazon Corretto). Wersje **LTS** (wsparcie długoterminowe): 8, 11, 17, 21, 25.

```text
Program.java --[javac]--> Program.class (bytecode) --[JVM: interpretacja + JIT]--> kod maszynowy
```

Ten sam plik `.class` działa na Windows, Linuksie i macOS — wystarczy JVM dla danego systemu.

## Pierwszy program

```java
// plik: Witaj.java — nazwa pliku = nazwa klasy publicznej
import java.util.Scanner;

public class Witaj {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.print("Podaj imie: ");
        String imie = sc.nextLine();

        System.out.print("Podaj wiek: ");
        int wiek = sc.nextInt();

        System.out.println("Czesc, " + imie + "! Masz " + wiek + " lat.");
        System.out.printf("Za 10 lat bedziesz miec %d lat%n", wiek + 10);

        sc.close();
    }
}
```

| Element | Znaczenie |
|---|---|
| `public class Witaj` | klasa publiczna — plik musi nazywać się `Witaj.java` |
| `public static void main(String[] args)` | punkt wejścia; `static` — bez tworzenia obiektu |
| `System.out.println` | wypisanie z nową linią (`print` — bez, `printf` — formatowanie) |
| `Scanner` | wczytywanie danych z klawiatury (`nextInt`, `nextDouble`, `nextLine`, `next`) |
| `import` | dołączenie klasy z pakietu (`java.lang` jest dołączony automatycznie) |

Pułapka `Scanner`: po `nextInt()` w buforze zostaje znak nowej linii, więc następne `nextLine()` zwróci pusty napis. Rozwiązanie: dodatkowe `sc.nextLine();` albo wczytywanie wszystkiego przez `nextLine()` i `Integer.parseInt(...)`.

## Kompilacja i uruchomienie z linii poleceń

```bash
javac Witaj.java          # kompilacja → Witaj.class
java Witaj                # uruchomienie (nazwa klasy, BEZ .class)
java Witaj.java           # Java 11+: kompilacja i uruchomienie jednego pliku naraz
javac -d out src/*.java   # pliki wynikowe do katalogu out
jar cfe app.jar Witaj Witaj.class   # spakowanie do archiwum JAR z klasą startową
java -jar app.jar         # uruchomienie JAR-a
java -version             # sprawdzenie wersji
```

`jshell` — interaktywna konsola do testowania fragmentów kodu.

## Środowiska programistyczne

| IDE | Uwagi |
|---|---|
| **IntelliJ IDEA** (Community — darmowa) | najpopularniejsze; New Project → Java, wybór JDK; uruchamianie zieloną strzałką przy `main` |
| **Eclipse** | darmowe; File → New → Java Project, potem klasa z `main` |
| **NetBeans** | darmowe, wbudowany kreator GUI Swing |
| **VS Code** | z pakietem Extension Pack for Java |

## Pakiety i struktura projektu

```java
package pl.szkola.oceny;           // pierwsza linia pliku — pakiet

import java.util.ArrayList;        // pojedyncza klasa
import java.util.*;                // wszystkie z pakietu (bez podpakietów)
```

Pakiet odpowiada katalogom: `pl/szkola/oceny/Uczen.java`. Konwencja nazw: odwrócona domena, małe litery.

Narzędzia budowania i zależności: **Maven** (`pom.xml`) i **Gradle** (`build.gradle`) — pobierają biblioteki z repozytorium Maven Central, kompilują, uruchamiają testy, budują JAR.

## Konwencje nazewnicze Javy

| Element | Konwencja | Przykład |
|---|---|---|
| klasa, interfejs | PascalCase | `KontoBankowe` |
| metoda, zmienna | camelCase | `obliczSrednia`, `liczbaUczniow` |
| stała | WIELKIE_LITERY | `MAX_ROZMIAR` |
| pakiet | małe litery | `pl.szkola.app` |

Różnica względem C#: w Javie **metody** piszemy camelCase (`toString()`, `getImie()`), w C# — PascalCase (`ToString()`).

## Java a C#

| | Java | C# |
|---|---|---|
| Kod pośredni | bytecode `.class` / `.jar` | IL w `.dll` / `.exe` |
| Maszyna wirtualna | JVM | CLR |
| Wypisanie | `System.out.println` | `Console.WriteLine` |
| Wczytanie | `Scanner` | `Console.ReadLine` |
| Napis | `String` (wielka litera) | `string` |
| Logiczny | `boolean` | `bool` |
| Dziedziczenie | `extends`, `implements` | `:` |
| Właściwości | brak — gettery/settery | `get; set;` |
| Porównanie napisów | **`equals()`** (`==` porównuje referencje!) | `==` porównuje treść |

## Na egzaminie

- JDK = narzędzia programisty (`javac`), JVM wykonuje bytecode.
- `javac Plik.java` → `Plik.class`; `java Plik` uruchamia.
- Nazwa pliku = nazwa klasy publicznej.
- `public static void main(String[] args)`.
- Wczytywanie: `Scanner sc = new Scanner(System.in);`.

## Sprawdź się

1. Czym różni się JDK od JVM?
2. Plik nazywa się `Kalkulator.java`, a w środku jest `public class Main`. Co się stanie przy kompilacji?
3. Do jakiej postaci kompiluje się program w Javie i dlaczego jest przenośny?
4. Dlaczego po `sc.nextInt()` kolejne `sc.nextLine()` zwraca pusty tekst?
5. Jakim poleceniem uruchomisz skompilowaną klasę `Gra`?

**Odpowiedzi:** 1. JDK to zestaw narzędzi programisty (kompilator, biblioteki, JRE), JVM to maszyna wirtualna wykonująca bytecode. 2. Błąd kompilacji — klasa publiczna musi być w pliku o tej samej nazwie (`Main.java`). 3. Do kodu bajtowego (bytecode), który wykonuje JVM dostępna na wielu systemach. 4. `nextInt()` nie wczytuje znaku nowej linii, który zostaje w buforze i jest odczytywany przez `nextLine()`. 5. `java Gra`.

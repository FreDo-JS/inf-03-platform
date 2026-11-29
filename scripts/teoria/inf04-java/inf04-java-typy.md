**W skrócie:** Java ma **8 typów prostych** (prymitywnych): `byte`, `short`, `int`, `long`, `float`, `double`, `char`, `boolean` — przechowują wartość bezpośrednio i mają **stały rozmiar na każdej platformie**. Wszystko inne to **typy obiektowe (referencyjne)**: `String`, tablice, klasy, a także **klasy opakowujące** (`Integer`, `Double`, `Boolean`…), dzięki którym liczby można wkładać do kolekcji. Java automatycznie zamienia `int` ↔ `Integer` (**autoboxing / unboxing**). Najważniejsza pułapka: obiekty (w tym `String`) porównuje się metodą **`equals()`**, a nie `==`.

## Typy proste

| Typ | Rozmiar | Zakres | Wartość domyślna (pole) | Klasa opakowująca |
|---|---|---|---|---|
| `byte` | 1 B | −128…127 | 0 | `Byte` |
| `short` | 2 B | −32 768…32 767 | 0 | `Short` |
| `int` | 4 B | ok. ±2,1·10⁹ | 0 | `Integer` |
| `long` | 8 B | ok. ±9,2·10¹⁸ | 0L | `Long` |
| `float` | 4 B | ~7 cyfr | 0.0f | `Float` |
| `double` | 8 B | ~15 cyfr | 0.0 | `Double` |
| `char` | 2 B | znak UTF-16 (0…65535) | `'\u0000'` | `Character` |
| `boolean` | — | `true` / `false` | `false` | `Boolean` |

- W Javie **nie ma typów bez znaku** (`unsigned`).
- Literały: `long` z `L` (`10000000000L`), `float` z `f` (`1.5f`), separator cyfr `1_000_000`, `0x1F`, `0b1010`.
- `boolean` **nie jest** liczbą — `if (1)` to błąd kompilacji.
- Do pieniędzy: klasa **`BigDecimal`** (dokładna arytmetyka dziesiętna); do bardzo dużych liczb całkowitych — `BigInteger`.

## Zmienne i stałe

```java
int wiek = 17;
double srednia = 4.5;
char klasa = 'B';
boolean zdal = true;
String imie = "Ola";
var liczba = 10;                  // Java 10+: typ wywnioskowany (int), tylko zmienne lokalne
final double VAT = 0.23;          // stała — nie można ponownie przypisać
static final int MAX_GRACZY = 4;  // stała klasy (pole)
```

Zmienne **lokalne** muszą być zainicjowane przed użyciem (kompilator pilnuje). **Pola** klasy dostają wartości domyślne (0, `false`, `null`).

## Typy obiektowe i null

```java
String s = null;          // referencja bez obiektu
s.length();               // NullPointerException!

int[] t = new int[3];     // tablica to obiekt
Integer x = null;         // klasa opakowująca może być null
int y = x;                // unboxing null → NullPointerException
```

Zmienna typu obiektowego przechowuje **referencję** — przypisanie `b = a` kopiuje referencję, nie obiekt.

## Autoboxing i klasy opakowujące

```java
List<Integer> lista = new ArrayList<>();
lista.add(5);                  // autoboxing: int → Integer
int pierwszy = lista.get(0);   // unboxing: Integer → int

Integer.parseInt("123");       // String → int
Double.parseDouble("3.14");
Integer.valueOf(42);           // int → Integer
String.valueOf(42);            // liczba → String
Integer.MAX_VALUE;             // 2147483647
Character.isDigit('7');        // true
Character.toUpperCase('a');    // 'A'
```

Pułapka: `Integer a = 1000, b = 1000; a == b` → **false** (dwa różne obiekty), ale dla wartości −128…127 bywa `true` (pamięć podręczna). Obiekty porównuj `a.equals(b)`.

## String

`String` jest **niezmienny** (immutable) — każda „modyfikacja” tworzy nowy obiekt.

```java
String s = "Programowanie";
s.length();                 // 13
s.charAt(0);                // 'P'
s.substring(0, 7);          // "Program" — indeks końca WYŁĄCZNIE
s.indexOf("gram");          // 3; -1 gdy brak
s.contains("ram");
s.toUpperCase(); s.toLowerCase(); s.trim();
s.replace("a", "o");
s.split(" ");               // tablica String[]
s.startsWith("Pro");
s.isEmpty(); s.isBlank();   // isBlank — Java 11
String.join(", ", "a", "b");
"abc".compareTo("abd");     // < 0 — porównanie leksykograficzne
new StringBuilder(s).reverse().toString();   // odwrócenie
```

### Porównywanie napisów

```java
String a = "kot";
String b = new String("kot");
a == b;                     // false — różne obiekty!
a.equals(b);                // true — ta sama treść
a.equalsIgnoreCase("KOT");  // true
```

To najczęstszy błąd osób przechodzących z C#: w Javie `==` dla obiektów porównuje **referencje**.

### StringBuilder

Do sklejania w pętli: `StringBuilder sb = new StringBuilder(); sb.append(x); sb.toString();`.

## Konwersje między typami prostymi

```java
int i = 100;
long l = i;              // niejawna (poszerzająca) — bezpieczna
double d = i;            // 100.0

double x = 9.99;
int y = (int) x;         // jawne rzutowanie — 9 (obcięcie)
long duza = 3_000_000_000L;
int z = (int) duza;      // przepełnienie — wynik bez sensu

char c = 'A';
int kod = c;             // 65
char n = (char) (c + 1); // 'B'

int wynik = 7 / 2;       // 3
double w2 = 7 / 2.0;     // 3.5
double w3 = (double) 7 / 2;   // 3.5
```

Kolejność poszerzania: `byte → short → int → long → float → double` (oraz `char → int`). W wyrażeniu `byte + byte` wynik ma typ `int`.

Formatowanie liczb:

```java
String.format("%.2f", 3.14159);       // "3,14" lub "3.14" — zależnie od Locale
System.out.printf("%5d|%-8s|%.1f%n", 42, "Ala", 4.567);
```

## Operatory — na co uważać

- `%` działa też na `double`.
- `==` na typach prostych porównuje wartości, na obiektach — referencje.
- `&&`, `||` skrócone; `&`, `|` na `boolean` — bez skracania.
- Operator potrójny: `String s = x > 0 ? "dodatnia" : "niedodatnia";`.
- `Math`: `Math.sqrt`, `Math.pow`, `Math.abs`, `Math.round` (zwraca `long`), `Math.max`, `Math.random()` (0 ≤ x < 1).

## Na egzaminie

- 8 typów prostych; `String` to klasa (wielka litera).
- `int` ↔ `Integer` — autoboxing; kolekcje przechowują tylko obiekty.
- Napisy porównujemy **`equals()`**, nie `==`.
- `Integer.parseInt` — tekst na liczbę; `(int) x` — rzutowanie z obcięciem.
- Zmienna lokalna musi być zainicjowana przed użyciem.

## Sprawdź się

1. Ile typów prostych ma Java? Wymień typy całkowite.
2. Co zwróci `"java".substring(1, 3)`?
3. Dlaczego `if (imie == "Ola")` może dać `false`, choć użytkownik wpisał „Ola”?
4. Jak zamienić napis `"2026"` na liczbę `int`?
5. Ile wynosi `(int) 7.9 + 7 / 2`?

**Odpowiedzi:** 1. Osiem; całkowite: `byte`, `short`, `int`, `long` (oraz `char` jako typ znakowy). 2. `"av"` (indeksy 1 i 2, koniec wyłącznie). 3. `==` porównuje referencje obiektów — napis wczytany z klawiatury to inny obiekt niż literał; trzeba użyć `imie.equals("Ola")`. 4. `Integer.parseInt("2026")`. 5. 10 (7 + 3).

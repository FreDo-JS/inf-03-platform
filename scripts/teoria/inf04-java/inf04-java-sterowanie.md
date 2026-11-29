**W skrócie:** instrukcje sterujące w Javie mają składnię jak w C# i C++: `if` / `else if` / `else`, `switch` (także na napisach i w nowej postaci **wyrażenia `switch` ze strzałkami**), operator `?:`, pętle `for`, `while`, `do-while` i **`for-each`** (`for (int x : tablica)`). Warunek musi być typu **`boolean`** — `if (x = 5)` się nie skompiluje. **Tablice** są obiektami o stałym rozmiarze, mają pole `length`, a wyjście poza zakres zgłasza `ArrayIndexOutOfBoundsException`.

## if i operator warunkowy

```java
Scanner sc = new Scanner(System.in);
int punkty = sc.nextInt();

if (punkty >= 90) {
    System.out.println("celujacy");
} else if (punkty >= 75) {
    System.out.println("bardzo dobry");
} else if (punkty >= 50) {
    System.out.println("dostateczny");
} else {
    System.out.println("niedostateczny");
}

String status = punkty >= 50 ? "zdal" : "nie zdal";
```

W Javie warunek **musi** być typu `boolean`, więc pomyłka `if (x = 5)` daje błąd kompilacji (inaczej niż w C++).

## switch

Klasyczny — z `break` (bez niego wykonanie przechodzi do kolejnego `case`):

```java
switch (dzien) {
    case 1:
        System.out.println("Poniedzialek");
        break;
    case 6:
    case 7:
        System.out.println("Weekend");
        break;
    default:
        System.out.println("Dzien roboczy");
}
```

`switch` działa na: `int`, `char`, `byte`, `short`, ich klasach opakowujących, **`String`** (od Java 7) i `enum`. Nie działa na `long`, `double`, `boolean`.

Nowoczesny — **wyrażenie switch** (Java 14+), bez `break` i bez przechodzenia:

```java
String pora = switch (miesiac) {
    case 12, 1, 2 -> "zima";
    case 3, 4, 5 -> "wiosna";
    case 6, 7, 8 -> "lato";
    case 9, 10, 11 -> "jesien";
    default -> throw new IllegalArgumentException("Zly miesiac: " + miesiac);
};

double wynik = switch (op) {
    case "+" -> a + b;
    case "-" -> a - b;
    case "/" -> {
        if (b == 0) throw new ArithmeticException("Dzielenie przez zero");
        yield a / b;          // yield zwraca wartość z bloku
    }
    default -> 0;
};
```

## Pętle

```java
// for
for (int i = 1; i <= 10; i++) {
    System.out.print(i + " ");
}

// while — liczba cyfr
int n = 90210, cyfry = 0;
while (n > 0) {
    n /= 10;
    cyfry++;
}

// do-while — walidacja wejścia
int liczba;
do {
    System.out.print("Podaj liczbe 1-10: ");
    liczba = sc.nextInt();
} while (liczba < 1 || liczba > 10);

// for-each (pętla rozszerzona)
int[] oceny = {5, 4, 3, 6};
for (int o : oceny) {
    System.out.print(o + " ");
}
```

`break` i `continue` jak w innych językach. Java ma też **etykiety** do wyjścia z zagnieżdżonych pętli:

```java
zewnetrzna:
for (int i = 0; i < 5; i++) {
    for (int j = 0; j < 5; j++) {
        if (i * j == 6) break zewnetrzna;   // kończy obie pętle
    }
}
```

## Tablice

```java
int[] t = new int[5];               // 5 zer (tablice są zawsze inicjalizowane)
int[] p = {2, 3, 5, 7, 11};
String[] imiona = new String[3];    // 3 x null
double[] d = new double[]{1.5, 2.5};

p.length;                           // 5 — POLE, bez nawiasów
p[0];                               // 2
p[p.length - 1];                    // 11
p[5];                               // ArrayIndexOutOfBoundsException
```

Różnice w nazewnictwie długości:
- tablica — `t.length` (pole),
- `String` — `s.length()` (metoda),
- kolekcja — `lista.size()` (metoda).

### Tablica dwuwymiarowa

```java
int[][] m = new int[3][4];          // 3 wiersze, 4 kolumny
int[][] z = { {1, 2}, {3, 4}, {5, 6} };
for (int w = 0; w < z.length; w++) {
    for (int k = 0; k < z[w].length; k++) {
        System.out.print(z[w][k] + "\t");
    }
    System.out.println();
}
int[][] postrzepiona = new int[3][];   // wiersze różnej długości
postrzepiona[0] = new int[5];
```

### Klasa Arrays

```java
import java.util.Arrays;

int[] a = {5, 2, 9, 1};
Arrays.sort(a);                          // [1, 2, 5, 9]
System.out.println(Arrays.toString(a));  // wypisanie tablicy
int idx = Arrays.binarySearch(a, 5);     // 2 — tablica musi być posortowana
int[] kopia = Arrays.copyOf(a, a.length);
Arrays.fill(a, 0);
Arrays.equals(a, kopia);                 // porównanie zawartości
int suma = Arrays.stream(a).sum();       // strumienie (Java 8+)
```

`System.out.println(a)` wypisze coś w rodzaju `[I@1b6d3586` (typ i hash), a nie zawartość — do tego służy `Arrays.toString`.

Tablice to obiekty — przypisanie `b = a` kopiuje referencję; przekazana do metody tablica może zostać przez nią zmieniona.

## Losowanie

```java
import java.util.Random;
Random rnd = new Random();
int kostka = rnd.nextInt(6) + 1;          // 1..6 (nextInt(n) daje 0..n-1)
int zakres = rnd.nextInt(10, 21);         // Java 17+: 10..20
double u = Math.random();                 // [0, 1)
```

## Typowe programy egzaminacyjne

```java
// suma, średnia, maksimum
int[] dane = {4, 8, 15, 16, 23, 42};
int suma = 0, max = dane[0];
for (int x : dane) {
    suma += x;
    if (x > max) max = x;
}
double sr = (double) suma / dane.length;
System.out.printf("Suma: %d, srednia: %.2f, max: %d%n", suma, sr, max);

// sortowanie bąbelkowe
for (int i = 0; i < dane.length - 1; i++)
    for (int j = 0; j < dane.length - 1 - i; j++)
        if (dane[j] > dane[j + 1]) {
            int tmp = dane[j];
            dane[j] = dane[j + 1];
            dane[j + 1] = tmp;
        }
```

## Na egzaminie

- Warunek musi być `boolean`; napisy porównuj `equals`.
- `switch` działa na `String`; nowa postać `case X ->` bez `break`.
- `for (typ x : tablica)` — pętla po wszystkich elementach.
- Tablica: `length` bez nawiasów; indeksy 0…length−1; wyjście poza zakres → wyjątek.
- `Arrays.sort`, `Arrays.toString`.

## Sprawdź się

1. Czy w Javie skompiluje się `int x = 5; if (x) { }`?
2. Co wypisze `System.out.println(new int[]{1, 2})`? Jak poprawnie wypisać zawartość?
3. Jak wylosować liczbę całkowitą od 1 do 100 klasą `Random`?
4. Czym różni się `case 1 -> ...` od `case 1: ...` w instrukcji `switch`?
5. Jak sprawdzić liczbę elementów tablicy `t`, napisu `s` i listy `l`?

**Odpowiedzi:** 1. Nie — warunek musi być typu `boolean` (trzeba napisać np. `x != 0`). 2. Typ i skrót adresu (np. `[I@...`); poprawnie: `Arrays.toString(t)`. 3. `new Random().nextInt(100) + 1`. 4. Postać ze strzałką nie przechodzi do kolejnych przypadków (nie potrzebuje `break`) i może zwracać wartość. 5. `t.length`, `s.length()`, `l.size()`.

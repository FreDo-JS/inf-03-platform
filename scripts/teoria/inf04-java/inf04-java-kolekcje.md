**W skrócie:** **Java Collections Framework** to zestaw interfejsów i klas do przechowywania grup obiektów. Główne interfejsy: **`List`** (uporządkowana, z duplikatami, dostęp po indeksie), **`Set`** (bez duplikatów), **`Map`** (pary klucz → wartość), **`Queue`/`Deque`** (kolejki). Najczęściej używane implementacje to **`ArrayList`** (lista na tablicy dynamicznej) i **`HashMap`** (słownik z haszowaniem). Kolekcje przechowują tylko **obiekty** — dla liczb używa się klas opakowujących (`List<Integer>`).

## Hierarchia (uproszczona)

```text
Collection
├── List   → ArrayList, LinkedList
├── Set    → HashSet, LinkedHashSet, TreeSet
└── Queue  → LinkedList, ArrayDeque, PriorityQueue

Map        → HashMap, LinkedHashMap, TreeMap
```

Dobra praktyka: zmienną deklaruje się typem **interfejsu**, a tworzy konkretną klasą — łatwo potem zmienić implementację.

```java
List<String> imiona = new ArrayList<>();    // <> — operator diamentowy, typ wywnioskowany
Map<String, Integer> wiek = new HashMap<>();
```

## ArrayList

```java
import java.util.*;

List<String> lista = new ArrayList<>();
lista.add("Ala");                 // na koniec
lista.add("Ola");
lista.add(0, "Ela");              // na pozycję 0
lista.get(1);                     // "Ala"
lista.set(1, "Iza");              // podmiana
lista.size();                     // 3
lista.contains("Ola");            // true
lista.indexOf("Ola");             // 2; -1 gdy brak
lista.remove("Ola");              // usuń wartość
lista.remove(0);                  // usuń indeks
lista.isEmpty();
lista.clear();
```

Pułapka z `List<Integer>`: `lista.remove(1)` usuwa element o **indeksie** 1, a `lista.remove(Integer.valueOf(1))` — element o **wartości** 1.

Przechodzenie:

```java
for (int i = 0; i < lista.size(); i++) System.out.println(lista.get(i));
for (String s : lista) System.out.println(s);
lista.forEach(s -> System.out.println(s));
lista.forEach(System.out::println);       // referencja do metody
```

Usuwanie w trakcie przechodzenia — **nie** w pętli for-each (`ConcurrentModificationException`), tylko:

```java
lista.removeIf(s -> s.startsWith("A"));
// lub przez Iterator
Iterator<String> it = lista.iterator();
while (it.hasNext()) if (it.next().isEmpty()) it.remove();
```

Listy niemodyfikowalne: `List.of("a", "b")` (Java 9+) — `add` rzuci `UnsupportedOperationException`.

### ArrayList a LinkedList

| Operacja | `ArrayList` | `LinkedList` |
|---|---|---|
| `get(i)` | **O(1)** | O(n) |
| dodanie na koniec | O(1) zamortyzowane | O(1) |
| wstawienie/usunięcie na początku | O(n) | **O(1)** |
| pamięć | mniejsza | większa (węzły) |

W praktyce prawie zawsze `ArrayList`.

## HashMap

```java
Map<String, Integer> punkty = new HashMap<>();
punkty.put("Ola", 85);
punkty.put("Jan", 72);
punkty.put("Ola", 90);              // nadpisuje wartość dla istniejącego klucza

punkty.get("Ola");                  // 90
punkty.get("Nikt");                 // null!
punkty.getOrDefault("Nikt", 0);     // 0
punkty.containsKey("Jan");          // true
punkty.containsValue(72);
punkty.remove("Jan");
punkty.size();
punkty.putIfAbsent("Ela", 60);

for (Map.Entry<String, Integer> e : punkty.entrySet())
    System.out.println(e.getKey() + " -> " + e.getValue());

for (String klucz : punkty.keySet()) { }
for (int w : punkty.values()) { }
punkty.forEach((k, v) -> System.out.println(k + "=" + v));
```

Zliczanie wystąpień:

```java
Map<String, Integer> licznik = new HashMap<>();
for (String slowo : tekst.split("\\s+"))
    licznik.merge(slowo.toLowerCase(), 1, Integer::sum);
    // to samo: licznik.put(s, licznik.getOrDefault(s, 0) + 1);
```

**Kolejność**: `HashMap` nie gwarantuje kolejności elementów. `LinkedHashMap` zachowuje kolejność wstawiania, **`TreeMap`** sortuje klucze.

Klucze w `HashMap` muszą mieć poprawne `equals()` i `hashCode()` — dla `String` i klas opakowujących to działa od razu, dla własnych klas trzeba je nadpisać.

## Set

```java
Set<String> unikalne = new HashSet<>(List.of("a", "b", "a"));   // [a, b]
unikalne.add("c");          // true
unikalne.add("a");          // false — już jest
Set<Integer> posort = new TreeSet<>(List.of(5, 1, 3));          // [1, 3, 5]
```

## Kolejki

```java
Deque<Integer> stos = new ArrayDeque<>();
stos.push(1); stos.push(2);
stos.pop();        // 2 (LIFO)
stos.peek();

Queue<String> kolejka = new ArrayDeque<>();
kolejka.offer("A"); kolejka.offer("B");
kolejka.poll();    // "A" (FIFO), null gdy pusta
kolejka.peek();

PriorityQueue<Integer> pq = new PriorityQueue<>();   // najmniejszy pierwszy
```

Klasa `Stack` i `Vector` są przestarzałe — zamiast nich `ArrayDeque` i `ArrayList`.

## Sortowanie i klasa Collections

```java
List<Integer> liczby = new ArrayList<>(List.of(5, 2, 9, 1));
Collections.sort(liczby);                         // rosnąco
liczby.sort(Comparator.reverseOrder());           // malejąco
Collections.max(liczby); Collections.min(liczby);
Collections.shuffle(liczby);
Collections.reverse(liczby);
Collections.frequency(liczby, 5);

List<Uczen> uczniowie = new ArrayList<>();
uczniowie.sort(Comparator.comparing(Uczen::getNazwisko)
                         .thenComparing(Uczen::getImie));
uczniowie.sort(Comparator.comparingDouble(Uczen::srednia).reversed());
```

## Strumienie (Stream API, Java 8+)

```java
List<Integer> oceny = List.of(5, 3, 4, 6, 2, 5);

List<Integer> dobre = oceny.stream()
        .filter(o -> o >= 4)
        .sorted()
        .toList();                    // Java 16+; wcześniej collect(Collectors.toList())

double srednia = oceny.stream().mapToInt(Integer::intValue).average().orElse(0);
long ilePiatek = oceny.stream().filter(o -> o == 5).count();

Map<String, List<Uczen>> wgKlas = uczniowie.stream()
        .collect(Collectors.groupingBy(Uczen::getKlasa));
```

Odpowiednik LINQ z C#: `filter` = `Where`, `map` = `Select`, `sorted` = `OrderBy`.

## Porównanie z C#

| Java | C# |
|---|---|
| `ArrayList` / `List` | `List` |
| `HashMap` / `Map` | `Dictionary` |
| `HashSet` | `HashSet` |
| `ArrayDeque` (stos/kolejka) | `Stack`, `Queue` |
| `list.size()` | `list.Count` |
| `map.get(k)` zwraca `null` przy braku | `dict[k]` rzuca wyjątek, `TryGetValue` |
| Stream API | LINQ |

## Na egzaminie

- `List<String> l = new ArrayList<>();` — `add`, `get`, `set`, `remove`, `size`.
- `Map<K, V> m = new HashMap<>();` — `put`, `get`, `containsKey`, `getOrDefault`, `entrySet`.
- Kolekcje przechowują obiekty: `List<Integer>`, nie `List<int>`.
- `HashMap` bez kolejności, `TreeMap` posortowana, `LinkedHashMap` — kolejność wstawiania.
- Nie usuwaj elementów w for-each — `removeIf` lub iterator.

## Sprawdź się

1. Jaką kolekcję wybierzesz, by zapisać numer telefonu dla każdego imienia?
2. Co zwróci `map.get("X")`, jeśli klucza nie ma w `HashMap`?
3. Lista `List<Integer> l = new ArrayList<>(List.of(10, 20, 30));`. Co zawiera po `l.remove(1)`?
4. Jak posortować listę napisów alfabetycznie malejąco?
5. Dlaczego nie można napisać `ArrayList<double>`?

**Odpowiedzi:** 1. `HashMap<String, String>` (imię → numer). 2. `null`. 3. `[10, 30]` — usunięto element o indeksie 1. 4. `lista.sort(Comparator.reverseOrder());`. 5. Typy generyczne w Javie przyjmują tylko typy obiektowe — trzeba użyć `ArrayList<Double>`.

**W skrócie:** **stos** (stack) działa w kolejności **LIFO** — *Last In, First Out*: ostatni włożony element wychodzi pierwszy, jak stos talerzy. **Kolejka** (queue) działa w kolejności **FIFO** — *First In, First Out*: kto pierwszy przyszedł, ten pierwszy obsłużony, jak kolejka do kasy. Obie struktury mają bardzo małą liczbę operacji, a każda działa w czasie stałym **O(1)**. Na egzaminie bywa zadanie „zaimplementuj stos na tablicy” z metodami `push`, `pop`, `peek`, `isEmpty`.

## Operacje

| Stos | Opis | Kolejka | Opis |
|---|---|---|---|
| `push(x)` | odłóż na wierzch | `enqueue(x)` | dodaj na koniec |
| `pop()` | zdejmij i zwróć wierzchni | `dequeue()` | zdejmij i zwróć pierwszy |
| `peek()` / `top()` | podejrzyj wierzchni bez zdejmowania | `peek()` / `front()` | podejrzyj pierwszy |
| `isEmpty()` | czy pusty | `isEmpty()` | czy pusta |
| `size()` | liczba elementów | `size()` | liczba elementów |

Błędy graniczne:
- **przepełnienie** (overflow) — `push` do pełnego stosu o stałym rozmiarze,
- **niedomiar** (underflow) — `pop` / `peek` z pustego stosu. Zawsze sprawdza się `isEmpty()` przed zdjęciem.

## Przykład działania

```text
push(3) push(7) push(1)      stos: [3, 7, 1]  ← wierzch
pop()  → 1                   stos: [3, 7]
peek() → 7                   stos: [3, 7]

enqueue(3) enqueue(7) enqueue(1)  kolejka: przód → [3, 7, 1]
dequeue() → 3                     kolejka: [7, 1]
```

![Animacja: liczby 3, 7 i 1 trafiają na stos i do kolejki, ze stosu pierwsza wychodzi 1, a z kolejki 3](#wizualizacja-stos-kolejka)

## Implementacja stosu na tablicy (C#)

```csharp
class Stos
{
    private readonly int[] dane;
    private int szczyt = -1;            // indeks wierzchołka, -1 = pusty

    public Stos(int pojemnosc) => dane = new int[pojemnosc];

    public bool IsEmpty() => szczyt == -1;
    public bool IsFull() => szczyt == dane.Length - 1;
    public int Size() => szczyt + 1;

    public void Push(int x)
    {
        if (IsFull()) throw new InvalidOperationException("Stos pełny");
        dane[++szczyt] = x;
    }

    public int Pop()
    {
        if (IsEmpty()) throw new InvalidOperationException("Stos pusty");
        return dane[szczyt--];
    }

    public int Peek()
    {
        if (IsEmpty()) throw new InvalidOperationException("Stos pusty");
        return dane[szczyt];
    }
}
```

## Implementacja kolejki — bufor cykliczny

Zwykła tablica jako kolejka marnowałaby miejsce (po `dequeue` początek „ucieka” w prawo). Rozwiązaniem jest **bufor cykliczny**: indeksy zawijają się operacją modulo.

```csharp
class Kolejka
{
    private readonly int[] dane;
    private int przod = 0, ile = 0;

    public Kolejka(int pojemnosc) => dane = new int[pojemnosc];
    public bool IsEmpty() => ile == 0;

    public void Enqueue(int x)
    {
        if (ile == dane.Length) throw new InvalidOperationException("Kolejka pełna");
        dane[(przod + ile) % dane.Length] = x;
        ile++;
    }

    public int Dequeue()
    {
        if (IsEmpty()) throw new InvalidOperationException("Kolejka pusta");
        int x = dane[przod];
        przod = (przod + 1) % dane.Length;
        ile--;
        return x;
    }
}
```

## Gotowe klasy w bibliotekach

| Język | Stos | Kolejka |
|---|---|---|
| C# | `Stack<T>`: `Push`, `Pop`, `Peek`, `Count` | `Queue<T>`: `Enqueue`, `Dequeue`, `Peek`, `Count` |
| C++ | `std::stack`: `push`, `pop` (nic nie zwraca!), `top`, `empty` | `std::queue`: `push`, `pop`, `front`, `back` |
| Java | `ArrayDeque`: `push`, `pop`, `peek` | `ArrayDeque`/`LinkedList` jako `Queue`: `offer`, `poll`, `peek` |
| JavaScript | tablica: `push`, `pop`, `at(-1)` | tablica: `push`, `shift` (O(n) — przy dużych danych lepiej własna kolejka) |

W C++ `pop()` tylko usuwa — wartość odczytuje się wcześniej przez `top()`.

## Odmiany

- **Kolejka dwustronna (deque)** — dodawanie i usuwanie z obu końców.
- **Kolejka priorytetowa** — wychodzi element o najwyższym priorytecie, nie najstarszy (C#: `PriorityQueue`, C++: `priority_queue`). Zwykle zbudowana na **kopcu**.

## Zastosowania

| Stos | Kolejka |
|---|---|
| **stos wywołań** funkcji (dlatego zbyt głęboka rekurencja daje `StackOverflow`) | kolejka zadań do drukarki |
| cofanie operacji (**Ctrl+Z**) | obsługa żądań na serwerze |
| przycisk „Wstecz” w przeglądarce | kolejka zdarzeń w aplikacji okienkowej |
| sprawdzanie poprawności nawiasów | przeszukiwanie grafu **wszerz (BFS)** |
| obliczanie wyrażeń w **ONP** (odwrotna notacja polska) | buforowanie danych (strumienie, klawiatura) |
| przeszukiwanie **w głąb (DFS)** | symulacje (kolejka klientów) |

### Klasyczne zadanie: poprawność nawiasów

```csharp
static bool NawiasyOk(string s)
{
    var stos = new Stack<char>();
    foreach (char c in s)
    {
        if ("([{".Contains(c)) stos.Push(c);
        else if (")]}".Contains(c))
        {
            if (stos.Count == 0) return false;
            char o = stos.Pop();
            if ((c == ')' && o != '(') || (c == ']' && o != '[') || (c == '}' && o != '{'))
                return false;
        }
    }
    return stos.Count == 0;   // zostały niezamknięte nawiasy?
}
```

### ONP

Wyrażenie `(2 + 3) * 4` w ONP to `2 3 + 4 *`. Algorytm: liczby odkładamy na stos; po napotkaniu operatora zdejmujemy dwie liczby, liczymy i odkładamy wynik. Na końcu na stosie zostaje wynik (20).

## Na egzaminie

- Stos = **LIFO**, kolejka = **FIFO**.
- Operacje stosu: `push`, `pop`, `peek`, `isEmpty` — wszystkie O(1).
- `pop` z pustego stosu to błąd (underflow) — sprawdzaj `isEmpty`.
- Stos wywołań funkcji, Ctrl+Z, nawiasy → stos; drukarka, BFS, obsługa żądań → kolejka.

## Sprawdź się

1. Na pusty stos wykonano: push(5), push(8), pop(), push(2), push(9), pop(), peek(). Co zwróci `peek()`?
2. Do kolejki dodano kolejno A, B, C, potem wykonano dwa razy `dequeue`. Jaki element jest teraz na początku?
3. Dlaczego zbyt głęboka rekurencja kończy się błędem StackOverflow?
4. Jakiej struktury użyjesz do realizacji przycisku „Cofnij”?
5. Co zwraca metoda `pop()` w `std::stack` w C++?

**Odpowiedzi:** 1. 2 (stos po kolejnych krokach: [5], [5,8], [5], [5,2], [5,2,9], [5,2]). 2. C. 3. Każde wywołanie odkłada ramkę na stos wywołań o ograniczonym rozmiarze — przy zbyt wielu wywołaniach brakuje miejsca. 4. Stosu. 5. Nic (`void`) — tylko usuwa element; odczyt przez `top()`.

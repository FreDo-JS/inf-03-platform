**W skrócie:** część praktyczna INF.04 to jeden arkusz (zwykle **180 minut**, próg **75%**) z kilkoma zadaniami; pierwsze to najczęściej **aplikacja konsolowa** realizująca **algorytm**: sortowanie, wyszukiwanie, liczby pierwsze, NWD, szyfr, operacje na tablicach, napisach lub prostej klasie. Arkusz precyzyjnie określa **język** (zwykle do wyboru: C#, C++, Java, Python), **nazwy funkcji i klas**, **parametry**, **sposób wczytywania i wypisywania** danych, wymagane **komentarze** i często **zakaz** używania gotowych funkcji bibliotecznych. Punkty zdobywa się za każde spełnione kryterium — liczy się dokładność.

## Typowe zadania konsolowe

| Kategoria | Przykłady |
|---|---|
| **tablice** | wypełnienie liczbami losowymi, wyświetlenie, suma, średnia, min/max, zliczanie, odwrócenie |
| **sortowanie** | bąbelkowe, przez wybieranie, przez wstawianie, quicksort — **samodzielnie zaimplementowane** |
| **wyszukiwanie** | liniowe (z wartownikiem), binarne, wszystkie wystąpienia |
| **liczby** | pierwsze, sito Eratostenesa, NWD/NWW, silnia, Fibonacci, liczby doskonałe, systemy liczbowe |
| **napisy** | palindrom, odwracanie, zliczanie samogłosek, szyfr Cezara, zamiana wielkości liter |
| **klasy** | klasa z polami, konstruktorem i metodami (np. `Osoba`, `Prostokat`, `Kalkulator`), licznik obiektów, dziedziczenie |
| **rekurencja** | silnia, Fibonacci, NWD, potęga, suma cyfr |

## Jak czytać arkusz — lista kontrolna

Przed pisaniem kodu podkreśl w treści:
- [ ] **język** i środowisko (np. „w języku C#, C++ lub Java”),
- [ ] **nazwy**: funkcji/metod, klas, zmiennych, plików (np. `Program.cs`, folder `konsola`),
- [ ] **parametry i typ zwracany** każdej funkcji,
- [ ] **dane wejściowe**: losowane (z jakiego zakresu, ile), wczytywane z klawiatury (jaki komunikat), stałe w kodzie,
- [ ] **format wyjścia** — dokładne komunikaty, separatory, kolejność,
- [ ] **ograniczenia**: „bez użycia funkcji sortujących z biblioteki”, „funkcja ma być rekurencyjna”,
- [ ] **komentarze**: przy której funkcji, według jakiego wzoru,
- [ ] **zrzut ekranu** — nazwa pliku, co ma być widoczne,
- [ ] **zasady dobrej praktyki** — czytelne nazwy, wcięcia.

## Szablon rozwiązania (C#)

```csharp
using System;

namespace Konsola
{
    internal class Program
    {
        /*************************************************
         nazwa funkcji: SortujBabelkowo
         opis funkcji: sortuje tablicę rosnąco metodą bąbelkową
         parametry: tab - tablica liczb całkowitych
         zwracany typ i opis: brak, tablica sortowana w miejscu
         autor: 00000000000
        *************************************************/
        static void SortujBabelkowo(int[] tab)
        {
            for (int i = 0; i < tab.Length - 1; i++)
                for (int j = 0; j < tab.Length - 1 - i; j++)
                    if (tab[j] > tab[j + 1])
                    {
                        int tmp = tab[j];
                        tab[j] = tab[j + 1];
                        tab[j + 1] = tmp;
                    }
        }

        static void Wypisz(int[] tab)
        {
            Console.WriteLine(string.Join(" ", tab));
        }

        static void Main(string[] args)
        {
            Random rnd = new Random();
            int[] liczby = new int[10];
            for (int i = 0; i < liczby.Length; i++)
                liczby[i] = rnd.Next(1, 101);          // zakres 1–100 (górna granica wyłączna!)

            Console.WriteLine("Przed sortowaniem:");
            Wypisz(liczby);
            SortujBabelkowo(liczby);
            Console.WriteLine("Po sortowaniu:");
            Wypisz(liczby);
        }
    }
}
```

## Wczytywanie danych — bezpiecznie

```csharp
static int WczytajLiczbe(string komunikat, int min, int max)
{
    int n;
    Console.Write(komunikat);
    while (!int.TryParse(Console.ReadLine(), out n) || n < min || n > max)
        Console.Write($"Podaj liczbę całkowitą z zakresu {min}–{max}: ");
    return n;
}
```

```cpp
// C++
int n;
cout << "Podaj liczbe: ";
while (!(cin >> n)) {
    cin.clear();
    cin.ignore(10000, '\n');
    cout << "To nie liczba, sprobuj ponownie: ";
}
```

Jeśli arkusz nie wymaga walidacji, nie komplikuj — ale też nie pozwól, by program się wysypał na przykładowych danych z arkusza.

## Zadanie z klasą

```csharp
/*************************************************
 klasa: Osoba
 opis: przechowuje dane osoby i zlicza utworzone obiekty
 pola: id, imie, licznik (statyczne)
 metody: Przedstaw, Powitaj
 autor: 00000000000
*************************************************/
class Osoba
{
    private static int licznik = 0;
    private readonly int id;
    private readonly string imie;

    public Osoba(string imie)
    {
        licznik++;
        id = licznik;
        this.imie = imie;
    }

    public Osoba(Osoba inna) : this(inna.imie) { }     // konstruktor kopiujący

    public void Przedstaw() => Console.WriteLine($"Osoba nr {id}: {imie}");
    public static int Licznik => licznik;
}
```

Czytaj dokładnie, czy pole ma być **prywatne/chronione**, czy metoda ma **zwracać** wartość czy **wypisywać** — to osobne kryteria.

## Najczęstsze błędy kosztujące punkty

| Błąd | Skutek |
|---|---|
| inne nazwy funkcji/klas niż w arkuszu | kryterium niezaliczone |
| użycie `Array.Sort`, `Reverse`, `Math.Pow` mimo zakazu | algorytm niezaliczony |
| `rnd.Next(1, 100)` zamiast `Next(1, 101)` dla zakresu 1–100 | zły zakres losowania |
| brak komentarza nagłówkowego lub niezgodny z kodem | utrata punktów za dokumentację |
| inny format wyjścia (brak spacji, inna kolejność) | kryterium niezaliczone |
| dzielenie całkowite przy średniej | zły wynik |
| pętla `<=` przy indeksach | wyjątek / wynik ze śmieciami |
| program nie kompiluje się | utrata większości punktów za zadanie |
| brak zrzutu ekranu lub zła nazwa pliku | utrata punktów w dokumentacji |
| zapis projektu w złym folderze | sprawdzający może nie znaleźć pracy |

## Organizacja czasu w części praktycznej

Przykładowy podział 180 minut:

| Czas | Zadanie |
|---|---|
| 10 min | czytanie całego arkusza, plan |
| 40–50 min | aplikacja konsolowa + testy + zrzut |
| 80–90 min | aplikacja mobilna/desktopowa/webowa + zrzuty |
| 15–20 min | dokumentacja (opis środowiska, komentarze, sprawdzenie plików) |
| 10 min | rezerwa — kontrola nazw, folderów, kompilacji |

Zasady:
- **zapisuj często** (`Ctrl+S`, `Ctrl+Shift+S`) i sprawdzaj, czy projekt się kompiluje,
- nie zostawiaj dokumentacji na ostatnią chwilę — punkty za zrzuty i opis są „łatwe”,
- jeśli coś nie działa — zrób to, co da się zrobić dobrze, i przejdź dalej; częściowe rozwiązanie też jest punktowane.

## Testowanie przed oddaniem

- uruchom program **na danych z arkusza** i na kilku własnych (w tym brzegowych: 0, 1, wartości maksymalne),
- porównaj **dokładny** format wyjścia z przykładem,
- sprawdź, czy program **nie kończy się wyjątkiem** przy typowych danych,
- `Ctrl+F5` — konsola nie zamyka się od razu, łatwiej zrobić zrzut.

## Na egzaminie

- Zadanie 1: **aplikacja konsolowa z algorytmem**, w wybranym języku z listy w arkuszu.
- **Nazwy, parametry, format wyjścia i komentarze — dokładnie jak w arkuszu.**
- Algorytm napisany samodzielnie, gdy arkusz zabrania funkcji bibliotecznych.
- `Random.Next(a, b)` — górna granica wyłączna.
- Kompilacja, test na danych z arkusza, zrzut ekranu o wymaganej nazwie.

## Sprawdź się

1. Arkusz wymaga liczb losowych z zakresu 10–50. Jak je wylosować w C#?
2. Wymień pięć rzeczy, które trzeba wyczytać z arkusza przed rozpoczęciem pisania kodu.
3. Dlaczego nie warto zostawiać zrzutów ekranu i dokumentacji na sam koniec egzaminu?
4. Arkusz każe napisać funkcję `CzyPierwsza(int n)` zwracającą `bool`. Czy wystarczy, że funkcja wypisze „TAK”/„NIE”?
5. Program liczy średnią z tablicy `int[]` i wypisuje 4 zamiast 4,5. Co jest przyczyną?

**Odpowiedzi:** 1. `rnd.Next(10, 51)`. 2. Np. język, nazwy funkcji/klas, parametry i typ zwracany, sposób uzyskania danych (losowanie/wczytanie), format wyjścia, ograniczenia (zakaz funkcji bibliotecznych, rekurencja), wymagania co do komentarzy i zrzutów. 3. Bo to pewne punkty, a pod koniec może zabraknąć czasu — brak zrzutu lub opisu oznacza utratę punktów mimo działającego kodu. 4. Nie — funkcja ma zwracać wartość logiczną (`return true/false`), wypisywanie to inna czynność i kryterium może nie zostać zaliczone. 5. Dzielenie całkowite (`int / int`) — trzeba rzutować sumę na `double`.

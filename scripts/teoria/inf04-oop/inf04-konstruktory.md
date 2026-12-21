**W skrócie:** **konstruktor kopiujący** tworzy nowy obiekt jako kopię istniejącego obiektu tej samej klasy. Problem polega na tym, **jak głęboko** kopiować: **kopia płytka** przepisuje wartości pól, więc pola referencyjne (listy, inne obiekty) nadal wskazują **te same** dane; **kopia głęboka** tworzy też kopie tych danych. **Sprzątanie po obiekcie** w C++ wykonuje **destruktor** (`~Klasa()`), wywoływany deterministycznie; w C# pamięć zwalnia **garbage collector**, a zasoby zewnętrzne (pliki, połączenia) zwalnia się przez interfejs **`IDisposable`** i instrukcję **`using`**.

## Kopia płytka a głęboka

```csharp
public class Klasa
{
    public string Nazwa;
    public List<string> Uczniowie = new();
}

var a = new Klasa { Nazwa = "3a" };
a.Uczniowie.Add("Ala");

var b = a;                    // to NIE jest kopia — to samo odwołanie
b.Nazwa = "3b";
Console.WriteLine(a.Nazwa);   // 3b
```

| | Przypisanie `b = a` | Kopia płytka | Kopia głęboka |
|---|---|---|---|
| Nowy obiekt | nie | tak | tak |
| Pola wartościowe (`int`, `double`) | wspólne | skopiowane | skopiowane |
| `string` | wspólny | wspólny (ale niezmienny — bezpieczne) | wspólny lub skopiowany |
| Pola referencyjne (lista, obiekt) | wspólne | **wspólne** — zmiana listy w kopii widoczna w oryginale | **skopiowane** — niezależne |

![Animacja: przypisanie daje drugą nazwę tego samego obiektu, kopia płytka dzieli z oryginałem listę, a kopia głęboka jest całkiem niezależna](#wizualizacja-kopia-obiektu)

## Konstruktor kopiujący w C#

C# nie tworzy go automatycznie — pisze się go samodzielnie jako konstruktor przyjmujący obiekt tej samej klasy.

```csharp
public class Adres
{
    public string Miasto { get; set; } = "";
    public Adres() { }
    public Adres(Adres inny) => Miasto = inny.Miasto;     // kopiujący
}

public class Osoba
{
    public string Imie { get; set; }
    public Adres Adres { get; set; }
    public List<string> Hobby { get; }

    public Osoba(string imie, Adres adres)
    {
        Imie = imie;
        Adres = adres;
        Hobby = new List<string>();
    }

    // konstruktor kopiujący — kopia GŁĘBOKA
    public Osoba(Osoba inna)
    {
        Imie = inna.Imie;
        Adres = new Adres(inna.Adres);              // nowy obiekt adresu
        Hobby = new List<string>(inna.Hobby);       // nowa lista z tymi samymi elementami
    }
}

var o1 = new Osoba("Ala", new Adres { Miasto = "Kraków" });
o1.Hobby.Add("szachy");

var o2 = new Osoba(o1);       // kopia
o2.Adres.Miasto = "Gdańsk";
o2.Hobby.Add("rower");

Console.WriteLine(o1.Adres.Miasto);   // Kraków — oryginał nietknięty
Console.WriteLine(o1.Hobby.Count);    // 1
```

Inne sposoby kopiowania w C#:
- `MemberwiseClone()` — chroniona metoda `object`, robi **kopię płytką**,
- interfejs `ICloneable` z metodą `Clone()` — niezalecany, bo nie mówi, czy kopia jest płytka czy głęboka,
- **rekordy**: `var r2 = r1 with { Cena = 10 };` — kopia płytka ze zmienionymi właściwościami,
- serializacja do JSON i z powrotem — prosta kopia głęboka (wolniejsza).

## Konstruktor kopiujący w C++

W C++ kompilator **sam generuje** konstruktor kopiujący (kopię składnik po składniku). Przy **wskaźnikach** to kopia płytka — dwa obiekty wskazują tę samą pamięć, a oba destruktory zwolnią ją dwukrotnie (**double free** → awaria).

```cpp
class Tablica {
    int* dane;
    size_t n;
public:
    Tablica(size_t n) : dane(new int[n]{}), n(n) {}

    // konstruktor kopiujący — kopia głęboka
    Tablica(const Tablica& inna) : dane(new int[inna.n]), n(inna.n) {
        for (size_t i = 0; i < n; i++) dane[i] = inna.dane[i];
    }

    // operator przypisania kopiującego
    Tablica& operator=(const Tablica& inna) {
        if (this != &inna) {
            delete[] dane;
            n = inna.n;
            dane = new int[n];
            for (size_t i = 0; i < n; i++) dane[i] = inna.dane[i];
        }
        return *this;
    }

    // destruktor — sprzątanie
    ~Tablica() { delete[] dane; }
};

Tablica a(5);
Tablica b = a;     // konstruktor kopiujący
Tablica c(3);
c = a;             // operator przypisania
```

**Reguła trzech**: jeśli klasa potrzebuje własnego destruktora, konstruktora kopiującego **lub** operatora przypisania — zwykle potrzebuje **wszystkich trzech**. W nowoczesnym C++ (**reguła pięciu**) dochodzą konstruktor przenoszący i przenoszący operator przypisania. Najlepiej zaś (**reguła zera**) używać `std::vector`, `std::string` i inteligentnych wskaźników (`std::unique_ptr`, `std::shared_ptr`), które same zarządzają pamięcią.

## Sprzątanie po obiekcie

### C++ — destruktor i RAII

- Destruktor `~Klasa()` wywołuje się **automatycznie**, gdy obiekt wychodzi z zakresu (`}`) albo przy `delete`.
- **RAII** (Resource Acquisition Is Initialization): zasób zdobywa konstruktor, zwalnia destruktor — dzięki temu nie ma wycieków nawet przy wyjątkach.
- Każde `new` wymaga `delete`, każde `new[]` — `delete[]`. Brak = **wyciek pamięci**.

### C# — garbage collector

- Obiekty na stercie usuwa **GC**, gdy nic już na nie nie wskazuje. Moment jest **niedeterministyczny**.
- **Pamięci** nie zwalnia się ręcznie (`delete` nie istnieje).
- **Zasoby niezarządzane** (pliki, połączenia z bazą, gniazda sieciowe, uchwyty okien) trzeba zwolnić jawnie: interfejs **`IDisposable`** z metodą `Dispose()`.

```csharp
public class Dziennik : IDisposable
{
    private readonly StreamWriter plik;
    public Dziennik(string sciezka) => plik = new StreamWriter(sciezka, append: true);
    public void Zapisz(string tekst) => plik.WriteLine($"{DateTime.Now:T} {tekst}");
    public void Dispose() => plik.Dispose();     // zamknięcie pliku
}

using (var d = new Dziennik("log.txt"))
{
    d.Zapisz("start");
}                                   // tu automatycznie Dispose(), także przy wyjątku

using var d2 = new Dziennik("log.txt");   // deklaracja using — Dispose na końcu bloku
```

- **Finalizator** (`~Klasa()` w C#) — wywoływany przez GC przed usunięciem obiektu, w nieznanym momencie; stosuje się go rzadko, tylko jako zabezpieczenie dla zasobów niezarządzanych.
- **Java**: GC jak w C#, zasoby zwalnia `try-with-resources` i interfejs `AutoCloseable`.

### Wycieki w językach z GC

GC nie usunie obiektu, do którego wciąż jest odwołanie: obiekty trzymane w statycznej liście „na zawsze”, niewypisane subskrypcje zdarzeń (`przycisk.Click += ...` bez `-=`), rosnący bufor. To też są wycieki pamięci.

## Na egzaminie

- Konstruktor kopiujący: tworzy obiekt na podstawie innego obiektu tej samej klasy.
- Kopia płytka dzieli obiekty wewnętrzne, głęboka tworzy ich kopie.
- C++: destruktor `~Klasa()`, `delete` dla `new`, reguła trzech/pięciu.
- C#: pamięć sprząta GC, zasoby — `IDisposable` + `using`.

## Sprawdź się

1. Czym różni się kopia płytka od głębokiej?
2. Co się stanie w C++, jeśli klasa z polem `int*` przydzielanym przez `new` nie ma własnego konstruktora kopiującego, a destruktor wywołuje `delete`?
3. Jak w C# zagwarantować zamknięcie pliku nawet wtedy, gdy wystąpi wyjątek?
4. Czy w C# trzeba ręcznie zwalniać pamięć obiektów utworzonych przez `new`?
5. Zapisz nagłówek konstruktora kopiującego dla klasy `Punkt` w C# i w C++.

**Odpowiedzi:** 1. Płytka kopiuje wartości pól, więc obiekty wewnętrzne (listy, inne obiekty) są wspólne; głęboka tworzy też ich kopie, więc oryginał i kopia są niezależne. 2. Oba obiekty będą wskazywać tę samą pamięć; drugi destruktor zwolni ją ponownie (double free) — błąd/awaria programu. 3. Instrukcją `using` (obiekt implementujący `IDisposable`). 4. Nie — robi to garbage collector. 5. C#: `public Punkt(Punkt inny)`; C++: `Punkt(const Punkt& inny)`.

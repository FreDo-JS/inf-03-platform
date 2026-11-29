**W skrócie:** dokumentacja kodu wyjaśnia **co robi** funkcja lub klasa, **jakie przyjmuje parametry** i **co zwraca** — tak, by ktoś inny (albo ty za pół roku) mógł z niej korzystać bez czytania całej implementacji. Na egzaminie INF.04 wymagany jest **komentarz nagłówkowy** funkcji w formacie podanym w arkuszu (nazwa, opis, parametry, zwracany typ, autor). W C# standardem są **komentarze dokumentacyjne XML** (`///` z `<summary>`, `<param>`, `<returns>`), w Javie **Javadoc**, w JavaScripcie **JSDoc**, w C++ **Doxygen** — narzędzia generują z nich dokumentację HTML i podpowiedzi w edytorze.

## Komentarz nagłówkowy na egzaminie

Arkusz egzaminacyjny podaje zwykle wzór, który trzeba odtworzyć **dokładnie** — np.:

```csharp
/**********************************************
 nazwa funkcji: SortujBabelkowo
 opis funkcji: sortuje rosnąco tablicę liczb całkowitych metodą bąbelkową
 parametry: tablica - tablica liczb całkowitych do posortowania
 zwracany typ i opis: brak (void) - sortowanie odbywa się w miejscu
 autor: 01234567890
***********************************************/
static void SortujBabelkowo(int[] tablica)
{
    // ...
}
```

Sprawdzający ocenia obecność komentarza **przy każdej wymaganej funkcji/metodzie/klasie** i zgodność z kodem (parametry i typ zwracany muszą się zgadzać). Zamiast nazwiska wpisuje się zwykle **numer PESEL lub numer zdającego** — zgodnie z instrukcją.

Analogicznie dokumentuje się **klasę** (nazwa, opis, pola, metody) i komponenty aplikacji, jeśli arkusz tego wymaga.

## Komentarze dokumentacyjne XML w C#

Rozpoczyna się je **trzema ukośnikami** `///` bezpośrednio nad elementem. Visual Studio po wpisaniu `///` samo wstawia szablon.

```csharp
/// <summary>
/// Reprezentuje konto bankowe z możliwością wpłat i wypłat.
/// </summary>
public class Konto
{
    /// <summary>Aktualne saldo konta w złotych.</summary>
    public decimal Saldo { get; private set; }

    /// <summary>
    /// Wypłaca podaną kwotę z konta.
    /// </summary>
    /// <param name="kwota">Kwota do wypłaty; musi być większa od zera.</param>
    /// <returns><c>true</c>, jeśli wypłata się powiodła; <c>false</c>, gdy brakuje środków.</returns>
    /// <exception cref="ArgumentOutOfRangeException">Gdy <paramref name="kwota"/> nie jest dodatnia.</exception>
    /// <example>
    /// <code>
    /// var k = new Konto();
    /// k.Wplac(100);
    /// bool ok = k.Wyplac(30);   // true, saldo 70
    /// </code>
    /// </example>
    /// <remarks>Operacja nie jest bezpieczna wielowątkowo.</remarks>
    public bool Wyplac(decimal kwota)
    {
        if (kwota <= 0) throw new ArgumentOutOfRangeException(nameof(kwota));
        if (kwota > Saldo) return false;
        Saldo -= kwota;
        return true;
    }
}
```

| Znacznik | Znaczenie |
|---|---|
| `summary` | krótki opis elementu — pokazywany w podpowiedziach IntelliSense |
| `param name="..."` | opis parametru |
| `returns` | opis zwracanej wartości |
| `exception cref="..."` | wyjątek, który może zostać zgłoszony |
| `remarks` | dodatkowe uwagi |
| `example`, `code` | przykład użycia |
| `see cref="..."`, `seealso` | odwołanie do innego elementu |
| `paramref`, `c` | odwołanie do parametru, kod w tekście |
| `value` | opis wartości właściwości |
| `typeparam` | opis parametru typu ogólnego |

Generowanie pliku XML z dokumentacją: właściwości projektu → Kompilacja → Dane wyjściowe → **Plik dokumentacji** (w `.csproj`: `<GenerateDocumentationFile>true</GenerateDocumentationFile>`). Kompilator ostrzega wtedy o publicznych elementach bez dokumentacji. Z pliku XML narzędzia takie jak **DocFX** lub **Doxygen** tworzą stronę HTML.

## Javadoc (Java)

```java
/**
 * Oblicza silnię liczby nieujemnej.
 *
 * @param n liczba, dla której liczona jest silnia (0 ≤ n ≤ 20)
 * @return wartość n!
 * @throws IllegalArgumentException gdy n jest ujemne
 * @author 01234567890
 * @since 1.0
 * @see Math
 */
public static long silnia(int n) { ... }
```

Generowanie: `javadoc -d docs *.java`.

## JSDoc (JavaScript)

```javascript
/**
 * Zwraca sumę cen produktów w koszyku.
 * @param {Array<{cena: number, ilosc: number}>} koszyk - pozycje koszyka
 * @param {number} [rabat=0] - rabat procentowy (opcjonalny)
 * @returns {number} kwota do zapłaty
 * @example
 * suma([{ cena: 10, ilosc: 2 }]); // 20
 */
function suma(koszyk, rabat = 0) {
  const s = koszyk.reduce((acc, p) => acc + p.cena * p.ilosc, 0);
  return s * (1 - rabat / 100);
}
```

Komponent React dokumentuje się podobnie — opis i props (`@param {Object} props`, `@param {string} props.tytul`). Edytory (VS Code) pokazują JSDoc w podpowiedziach i sprawdzają typy.

## Doxygen (C++)

```cpp
/**
 * @brief Sprawdza, czy liczba jest pierwsza.
 * @param n badana liczba całkowita
 * @return true, jeśli n jest liczbą pierwszą
 */
bool czyPierwsza(int n);
```

## Zwykłe komentarze w kodzie

| Dobre komentarze | Złe komentarze |
|---|---|
| wyjaśniają **dlaczego** (decyzja, ograniczenie, obejście błędu) | powtarzają **co** robi oczywisty kod (`i++; // zwiększ i`) |
| opisują złożony algorytm lub wzór | są nieaktualne po zmianie kodu |
| `// TODO:`, `// FIXME:` z opisem | zakomentowane fragmenty starego kodu („na wszelki wypadek”) |
| ostrzegają (`// nie zmieniać kolejności — zależy od tego X`) | zastępują dobre nazwy (`int d; // liczba dni`) |

**Samodokumentujący się kod** — czytelne nazwy zmiennych, metod i klas zmniejszają potrzebę komentarzy:

```csharp
// słabo
int d = (k - p).Days; // dni między datami

// lepiej
int dniDoEgzaminu = (dataEgzaminu - dzisiaj).Days;
```

## Inne formy dokumentacji kodu

- **README.md** w repozytorium: cel projektu, wymagania, instalacja, uruchomienie, przykłady, licencja,
- **dokumentacja API**: OpenAPI/Swagger (generowana z kontrolerów ASP.NET Core),
- **diagramy UML**: klas, sekwencji, przypadków użycia,
- **CHANGELOG** — historia zmian w wersjach,
- **komentarze w commitach** — opisowe, w trybie rozkazującym („Dodaj walidację e-maila”).

## Na egzaminie

- Komentarz nagłówkowy przy **każdej** wymaganej funkcji — według wzoru z arkusza (nazwa, opis, parametry, typ zwracany, autor).
- C#: `///` + `<summary>`, `<param name="">`, `<returns>`.
- Java: `/** ... */` z `@param`, `@return`, `@throws`; JS: JSDoc z typami w klamrach.
- Komentarz ma się zgadzać z kodem (liczba i nazwy parametrów, typ wyniku).
- Komentuj „dlaczego”, nie „co”; używaj czytelnych nazw.

## Sprawdź się

1. Jakie elementy zawiera typowy komentarz nagłówkowy funkcji na egzaminie INF.04?
2. Jak rozpocząć komentarz dokumentacyjny XML w C# i który znacznik zawiera krótki opis?
3. Zapisz komentarz XML parametru `wiek` metody, opisujący, że musi być nieujemny.
4. Czym różni się komentarz Javadoc od zwykłego komentarza wielowierszowego w Javie?
5. Dlaczego komentarz `x = x + 1; // dodaj 1 do x` jest złym komentarzem?

**Odpowiedzi:** 1. Nazwę funkcji, opis działania, parametry (z opisem), zwracany typ i jego opis, autora (np. numer zdającego). 2. Trzema ukośnikami `///`; krótki opis — `<summary>`. 3. `/// <param name="wiek">Wiek osoby; wartość nieujemna.</param>`. 4. Javadoc zaczyna się od `/**` i zawiera znaczniki (`@param`, `@return`), z których narzędzie `javadoc` generuje dokumentację; zwykły `/* */` jest ignorowany przez narzędzia. 5. Powtarza to, co widać w kodzie, nie wyjaśnia celu ani powodu.

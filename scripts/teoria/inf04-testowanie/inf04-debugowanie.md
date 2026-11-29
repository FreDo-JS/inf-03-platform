**W skrócie:** **debugowanie** to wyszukiwanie i usuwanie przyczyn błędów. Najskuteczniejszym narzędziem jest **debugger**: program zatrzymuje się w **punkcie przerwania (breakpoint)**, a programista **wykonuje kod krokowo** i **śledzi wartości zmiennych** (okna Zmienne lokalne, Kontrolka/Watch, podpowiedzi po najechaniu). W Visual Studio: **F9** — punkt przerwania, **F5** — uruchom/kontynuuj, **F10** — krok nad (Step Over), **F11** — krok do wnętrza (Step Into), **Shift+F11** — wyjście z funkcji (Step Out).

## Rodzaje błędów

| Rodzaj | Kiedy wychodzi | Przykład | Jak szukać |
|---|---|---|---|
| **składniowy** | kompilacja | brak `;`, literówka w nazwie | lista błędów kompilatora |
| **wykonania (runtime)** | działanie programu | `NullReferenceException`, dzielenie przez 0, indeks poza tablicą | komunikat wyjątku, stos wywołań, debugger |
| **logiczny** | wynik jest zły | `<` zamiast `<=`, zła kolejność działań | debugger, testy, wypisywanie wartości |

## Debugger w Visual Studio

### Punkty przerwania

- **F9** lub klik na lewym marginesie — czerwona kropka; wykonanie zatrzyma się **przed** tą linią.
- **Warunkowy** punkt przerwania (prawy klik → Warunki): zatrzymaj tylko, gdy `i == 50` albo gdy wartość się zmieni.
- **Licznik trafień** — zatrzymaj przy n-tym przejściu.
- **Punkt śledzenia (tracepoint)** — zamiast zatrzymywać, wypisuje komunikat do okna Dane wyjściowe.
- Okno **Punkty przerwania** (`Ctrl+Alt+B`) — lista, wyłączanie, usuwanie wszystkich.
- Zatrzymanie przy **wyjątku**: okno Ustawienia wyjątków (`Ctrl+Alt+E`) — zatrzymuj się w miejscu zgłoszenia, nawet jeśli wyjątek jest obsłużony.

### Wykonywanie krokowe

| Klawisz | Polecenie | Działanie |
|---|---|---|
| **F5** | Rozpocznij / Kontynuuj | uruchomienie z debugerem, przejście do następnego punktu przerwania |
| **F10** | Przekrocz (Step Over) | wykonaj bieżącą linię; wywołanie funkcji wykona się w całości |
| **F11** | Wkrocz (Step Into) | wejdź do wnętrza wywoływanej funkcji |
| **Shift+F11** | Wyjdź (Step Out) | dokończ bieżącą funkcję i wróć do miejsca wywołania |
| **Ctrl+F10** | Uruchom do kursora | wykonaj do linii z kursorem |
| **Shift+F5** | Zatrzymaj debugowanie | |
| **Ctrl+Shift+F5** | Uruchom ponownie | |
| przeciągnięcie żółtej strzałki | Ustaw następną instrukcję | cofnięcie lub pominięcie fragmentu (ostrożnie) |

Żółta strzałka na marginesie pokazuje **następną** instrukcję do wykonania.

### Śledzenie zmiennych

| Okno | Zawartość |
|---|---|
| **Zmienne lokalne (Locals)** | wszystkie zmienne bieżącej funkcji |
| **Automatyczne (Autos)** | zmienne z bieżącej i poprzedniej linii |
| **Kontrolka (Watch)** | wybrane zmienne i **wyrażenia** (`suma / n`, `lista.Count`) |
| **Stos wywołań (Call Stack)** | łańcuch wywołań funkcji prowadzący do bieżącego miejsca |
| **Okno bezpośrednie (Immediate)** | obliczanie wyrażeń i wywoływanie metod w czasie przerwy |
| **DataTip** | podgląd wartości po najechaniu myszą na zmienną (można ją przypiąć i edytować) |

Wartości zmiennych można **zmieniać** w czasie przerwy (dwuklik w oknie Zmienne lokalne) — przydatne do sprawdzenia „co by było, gdyby”.

**Hot Reload / Edit and Continue** — poprawka kodu w czasie przerwy bez ponownego uruchamiania (w pewnych granicach).

## Przykład — szukanie błędu logicznego

```csharp
static double Srednia(int[] oceny)
{
    int suma = 0;
    for (int i = 1; i < oceny.Length; i++)   // błąd: pomija oceny[0]
        suma += oceny[i];
    return suma / oceny.Length;             // błąd: dzielenie całkowite
}
// Srednia(new[] { 5, 4, 4 }) zwraca 2 zamiast 4,33
```

Postępowanie:
1. Punkt przerwania na `for`, uruchomienie **F5**.
2. **F10** krok po kroku, obserwacja `i` i `suma` w oknie Zmienne lokalne → widać, że `i` zaczyna od 1, a `suma` po pętli = 8 zamiast 13.
3. W oknie Kontrolka wyrażenie `suma / oceny.Length` → 2 (typ `int`) → drugi błąd.
4. Poprawki: `i = 0` i `return (double)suma / oceny.Length;`.

## Inne techniki

- **Wypisywanie diagnostyczne**: `Console.WriteLine`, `Debug.WriteLine` (tylko w Debug, do okna Dane wyjściowe), `console.log` w JS — szybkie, ale trzeba je potem usunąć.
- **Logowanie** (Serilog, NLog, `ILogger`) — trwałe zapisy z poziomami: Trace, Debug, Information, Warning, Error, Critical.
- **Asercje**: `Debug.Assert(n > 0, "n musi być dodatnie");` — zatrzymanie, gdy założenie nie jest spełnione.
- **Metoda „gumowej kaczki”** — tłumaczenie kodu linijka po linijce (komuś lub przedmiotowi) często ujawnia błąd.
- **Bisekcja** — zawężanie miejsca błędu przez dzielenie kodu (lub historii commitów: `git bisect`) na pół.
- **Minimalny przykład** — odtworzenie błędu w jak najmniejszym kodzie.
- Czytanie **śladu stosu** (stack trace) wyjątku: pierwsza linia z własnego kodu wskazuje miejsce.

## Debugowanie w innych środowiskach

| Środowisko | Narzędzia |
|---|---|
| **przeglądarka** (`F12`) | zakładka **Źródła/Sources**: punkty przerwania w JS, instrukcja `debugger;` w kodzie, Watch, Call Stack, krokowanie (F10, F11); zakładka **Sieć** — żądania HTTP; **Konsola** |
| **React** | React Developer Tools — props i stan komponentów |
| **VS Code** | Uruchom i debuguj (`F5`), konfiguracja `launch.json`, te same skróty F9/F10/F11 |
| **C++** | Visual Studio, gdb (`break`, `next`, `step`, `print`), debugger w Code::Blocks/CLion |
| **Java** | IntelliJ IDEA / Eclipse — Debug, Step Over (F8 w IntelliJ), Step Into (F7) |
| **.NET MAUI** | debugowanie na emulatorze lub telefonie, okno Dane wyjściowe, logi `adb logcat` |

```javascript
function oblicz(koszyk) {
  debugger;              // przeglądarka zatrzyma się tutaj przy otwartych narzędziach F12
  return koszyk.reduce((s, p) => s + p.cena * p.ilosc, 0);
}
```

## Debug a Release

Debugowanie wykonuje się w konfiguracji **Debug** (bez optymalizacji, z plikami symboli `.pdb`). W **Release** kompilator optymalizuje kod — zmienne mogą „znikać”, kolejność wykonania się zmienia, punkty przerwania bywają nieprecyzyjne.

## Dobre praktyki

- najpierw **odtwórz błąd** w powtarzalny sposób,
- formułuj **hipotezę** i sprawdzaj ją debuggerem, zamiast zmieniać kod na ślepo,
- po znalezieniu błędu napisz **test**, który go wykrywa — błąd nie wróci (test regresyjny),
- usuń tymczasowe `Console.WriteLine` i `debugger;` przed oddaniem kodu.

## Na egzaminie

- **F9** — punkt przerwania, **F5** — start/kontynuuj, **F10** — krok nad, **F11** — krok do wnętrza, **Shift+F11** — wyjście.
- Okna: Zmienne lokalne, Kontrolka (Watch), Stos wywołań.
- Punkt przerwania warunkowy — zatrzymanie przy określonej wartości.
- Błąd logiczny nie daje komunikatu — szuka się go debuggerem lub testami.
- W JS: instrukcja `debugger;` i zakładka Źródła w narzędziach F12.

## Sprawdź się

1. Czym różni się F10 od F11 podczas debugowania?
2. Pętla wykonuje się 1000 razy, a błąd pojawia się dla `i == 734`. Jak zatrzymać program dokładnie w tym momencie?
3. Które okno pokaże, jaka sekwencja wywołań funkcji doprowadziła do bieżącego miejsca?
4. Program się kompiluje i nie zgłasza wyjątków, ale wynik jest zły. Jaki to rodzaj błędu?
5. Jak zatrzymać wykonywanie kodu JavaScript w konkretnym miejscu bez klikania w narzędziach przeglądarki?

**Odpowiedzi:** 1. F10 wykonuje bieżącą linię w całości (wywołana funkcja nie jest otwierana), F11 wchodzi do wnętrza wywoływanej funkcji. 2. Ustawić warunkowy punkt przerwania z warunkiem `i == 734`. 3. Stos wywołań (Call Stack). 4. Błąd logiczny. 5. Wstawić instrukcję `debugger;` (przy otwartych narzędziach deweloperskich).

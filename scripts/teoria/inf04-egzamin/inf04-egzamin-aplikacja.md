**W skrócie:** druga część zadania praktycznego to aplikacja z **interfejsem graficznym**: **mobilna** (.NET MAUI, Android Studio, React Native…), **desktopowa** (WinForms, WPF, JavaFX…) albo **webowa** (React lub Angular). Często arkusz pozwala **wybrać** technologię z listy. Aplikacja jest zwykle niewielka: formularz z kilkoma kontrolkami, obsługą zdarzeń, prostą logiką i walidacją (np. kalkulator, formularz zgłoszenia, licznik, galeria, lista zadań, dobór koloru). Ocenia się **zgodność wyglądu z opisem/makietą** (układ, kolory, czcionki, nazwy), **działanie** (zdarzenia, obliczenia, komunikaty) i **zrzuty ekranu**.

## Jak czytać wymagania

Arkusz opisuje (często z obrazem poglądowym):
- **układ**: kolejność i ułożenie elementów (pionowo, w rzędzie, w siatce),
- **kontrolki**: typy (pole tekstowe, przełącznik, suwak, lista, przycisk), **teksty**, **placeholdery**,
- **wygląd**: kolory (często w HEX, np. `#1565C0`), rozmiar czcionki, marginesy, wyrównanie, obrazy (pliki z arkusza),
- **zachowanie**: co ma się stać po kliknięciu/zmianie (obliczenie, komunikat, zmiana koloru, dodanie do listy),
- **walidację**: co sprawdzić i jaki komunikat pokazać,
- **zrzuty**: ile, w jakim stanie aplikacji, jakie nazwy plików.

Kryteria oceny zwykle są **binarne** (spełnione / niespełnione), np.: „przycisk ma tło `#1565C0`”, „po kliknięciu wyświetla się komunikat z imieniem”, „suwak ma zakres 0–255”.

## Wybór technologii

| Technologia | Kiedy dobra | Na co uważać |
|---|---|---|
| **.NET MAUI** (mobilna) | znasz C# i XAML | czas pierwszego uruchomienia emulatora — uruchom go **na początku egzaminu** |
| **WinForms** (desktop) | szybkie przeciąganie kontrolek, proste zdarzenia | dokładne kolory i nazwy w oknie Właściwości |
| **WPF** (desktop) | wolisz XAML i układy Grid/StackPanel | `Content` zamiast `Text` przy przycisku |
| **React** (web) | znasz JS/JSX, `useState` | `npm install`/`npm start` wymaga czasu; port 3000 (CRA) lub 5173 (Vite) |
| **Angular** (web) | znasz TypeScript i szablony | `ng serve` (port 4200), `FormsModule` dla `ngModel` |

Wybierz technologię, w której jesteś **najszybszy i najpewniejszy** — nie eksperymentuj na egzaminie.

## Przykład — .NET MAUI: dobór koloru suwakami

```xml
<VerticalStackLayout Padding="20" Spacing="12">
    <Label Text="Dobór koloru" FontSize="24" HorizontalOptions="Center"/>
    <Label x:Name="lblR" Text="R: 0"/>
    <Slider x:Name="sldR" Maximum="255" ValueChanged="OnZmiana"/>
    <Label x:Name="lblG" Text="G: 0"/>
    <Slider x:Name="sldG" Maximum="255" ValueChanged="OnZmiana"/>
    <Label x:Name="lblB" Text="B: 0"/>
    <Slider x:Name="sldB" Maximum="255" ValueChanged="OnZmiana"/>
    <BoxView x:Name="podglad" HeightRequest="100" Color="Black"/>
    <Button Text="Pobierz kolor" Clicked="OnPobierz" BackgroundColor="#1565C0" TextColor="White"/>
    <Label x:Name="lblWynik"/>
</VerticalStackLayout>
```

```csharp
private void OnZmiana(object? s, ValueChangedEventArgs e)
{
    int r = (int)sldR.Value, g = (int)sldG.Value, b = (int)sldB.Value;
    lblR.Text = $"R: {r}";
    lblG.Text = $"G: {g}";
    lblB.Text = $"B: {b}";
    podglad.Color = Color.FromRgb(r, g, b);
}

private void OnPobierz(object? s, EventArgs e)
{
    lblWynik.Text = $"rgb({(int)sldR.Value}, {(int)sldG.Value}, {(int)sldB.Value})";
}
```

## Przykład — React: formularz z walidacją

```javascript
import { useState } from "react";

function App() {
  const [imie, setImie] = useState("");
  const [kurs, setKurs] = useState("");
  const [wynik, setWynik] = useState("");

  const zapisz = (e) => {
    e.preventDefault();
    if (imie.trim() === "" || kurs === "") {
      setWynik("Uzupełnij wszystkie pola");
      return;
    }
    setWynik(`Zapisano: ${imie}, kurs: ${kurs}`);
    console.log(imie, kurs);              // arkusz czasem wymaga wypisania w konsoli
  };

  return (
    <form onSubmit={zapisz} className="container">
      <h2>Zapisy na kurs</h2>
      <label htmlFor="imie">Imię i nazwisko</label>
      <input id="imie" className="form-control" value={imie} onChange={(e) => setImie(e.target.value)} />
      <label htmlFor="kurs">Kurs</label>
      <select id="kurs" className="form-select" value={kurs} onChange={(e) => setKurs(e.target.value)}>
        <option value="">-- wybierz --</option>
        <option>Programowanie w C#</option>
        <option>Angular dla początkujących</option>
      </select>
      <button type="submit" className="btn btn-primary">Zapisz</button>
      <p>{wynik}</p>
    </form>
  );
}
export default App;
```

Jeśli arkusz wymaga **Bootstrapa**: `npm install bootstrap` i `import "bootstrap/dist/css/bootstrap.min.css";` w `index.js`/`main.jsx`.

## Przykład — WinForms: licznik z walidacją

```csharp
private int licznik = 0;

private void btnDodaj_Click(object sender, EventArgs e)
{
    if (!int.TryParse(txtIle.Text, out int ile) || ile <= 0)
    {
        MessageBox.Show("Podaj liczbę dodatnią", "Błąd", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        return;
    }
    licznik += ile;
    lblLicznik.Text = $"Stan: {licznik}";
    lblLicznik.ForeColor = licznik > 100 ? Color.Red : Color.Black;
}
```

## Wygląd — szczegóły, które są punktowane

- **kolory** dokładnie jak w arkuszu (HEX → w WinForms `ColorTranslator.FromHtml("#1565C0")`, w XAML `#1565C0`, w CSS/JSX `#1565C0`),
- **teksty** etykiet i przycisków **co do znaku** (wielkość liter, dwukropki),
- **kolejność** elementów i ich **ułożenie** (pionowo/poziomo/siatka),
- **czcionka** — rozmiar, pogrubienie,
- **obrazy** z plików dostarczonych w arkuszu (dodane do projektu: `Resources/Images` w MAUI — nazwy małymi literami; `public/` lub `src/` w React; właściwość `Image` w WinForms),
- **tytuł okna/strony**, ikona — jeśli wymagane,
- marginesy i wyrównanie, zgodnie z obrazem poglądowym.

## Zdarzenia i logika — typowe wymagania

| Wymaganie | Realizacja |
|---|---|
| po kliknięciu wyświetl komunikat | `DisplayAlert` (MAUI), `MessageBox.Show` (WinForms/WPF), `alert` lub tekst w stanie (React) |
| zmiana wartości suwaka aktualizuje etykietę | `ValueChanged` (MAUI), `Scroll`/`ValueChanged` (WinForms), `onChange` (React) |
| przełącznik zmienia widoczność/kolor | `Toggled` + `IsVisible` / `BackgroundColor` |
| dodanie elementu do listy | `ObservableCollection` + `CollectionView`, `ListBox.Items.Add`, `setLista([...lista, x])` |
| walidacja pól | sprawdzenie pustych pól, zakresów, formatu; komunikat |
| licznik kliknięć / polubień | zmienna w klasie lub `useState` |
| obliczenie (np. cena, BMI) | `TryParse` → obliczenie → wynik z formatowaniem `:F2` |

## Zrzuty ekranu

- uruchom aplikację w wymaganym środowisku (emulator, okno, przeglądarka),
- **stan aplikacji** zgodny z wymaganiem (np. „po wpisaniu danych i kliknięciu przycisku”),
- widoczne dane wejściowe **i** wynik,
- nazwa i format pliku dokładnie jak w arkuszu, zapis w folderze egzaminacyjnym.

## Plan pracy

1. Przeczytaj całe zadanie, obejrzyj obraz poglądowy, zanotuj kolory i teksty.
2. **Utwórz projekt** (w MAUI od razu uruchom emulator; w React — `npm install` w tle).
3. Zbuduj **układ** z kontrolkami i nazwami.
4. Ustaw **wygląd** (kolory, czcionki, obrazy).
5. Dodaj **zdarzenia i logikę**, potem walidację.
6. **Przetestuj** wszystkie wymagane zachowania.
7. Zrób **zrzuty**, dodaj **komentarze** wymagane w kodzie.
8. Sprawdź lokalizację plików i nazwy projektu.

## Na egzaminie

- Aplikacja mobilna / desktopowa / webowa — wybierz technologię, którą znasz najlepiej.
- Punktowane szczegóły: **układ, kolory HEX, teksty co do znaku, obrazy, zdarzenia, walidacja, zrzuty**.
- MAUI: uruchom emulator na początku; React: `npm start` → `localhost:3000`; Angular: `ng serve` → 4200.
- Działająca część rozwiązania też daje punkty — nie zostawiaj pustego projektu.

## Sprawdź się

1. Arkusz wymaga przycisku z tłem `#2E7D32`. Jak ustawisz to w WinForms, XAML i JSX?
2. Dlaczego przy wyborze .NET MAUI warto uruchomić emulator na samym początku egzaminu?
3. Jak w React wyświetlić komunikat pod formularzem zamiast okna `alert`?
4. Jakie dwa stany aplikacji zwykle pokazuje się na zrzutach ekranu?
5. Etykieta w arkuszu ma tekst „Imię:”, a w twojej aplikacji „imię”. Czy to ma znaczenie?

**Odpowiedzi:** 1. WinForms: `btn.BackColor = ColorTranslator.FromHtml("#2E7D32");`; XAML: `BackgroundColor="#2E7D32"` (MAUI) lub `Background="#2E7D32"` (WPF); JSX: `style={{ backgroundColor: "#2E7D32" }}`. 2. Bo pierwsze uruchomienie emulatora i wdrożenie aplikacji trwa długo — można w tym czasie pisać kod. 3. Zapisać komunikat w stanie (`useState`) i wyświetlić go w JSX, np. `<p>{wynik}</p>`. 4. Zwykle widok początkowy i widok po wykonaniu akcji (np. po wpisaniu danych i kliknięciu przycisku). 5. Tak — teksty ocenia się dokładnie; różnica wielkości liter lub brak dwukropka może oznaczać niezaliczenie kryterium.

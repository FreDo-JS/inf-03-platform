**W skrócie:** interfejs .NET MAUI buduje się z **kontrolek (widoków)** opisanych w XAML. Najważniejsze do wprowadzania danych: **`Entry`** (jednoliniowe pole tekstowe), **`Editor`** (wieloliniowe), **`Switch`** (przełącznik włącz/wyłącz), **`CheckBox`**, **`Slider`** (suwak z wartością ciągłą), **`Stepper`** (zwiększanie/zmniejszanie o krok), **`Picker`** (lista wyboru), **`DatePicker`**, **`TimePicker`**, **`RadioButton`**. Do wyświetlania: **`Label`**, **`Image`**, **`Button`**, **`CollectionView`**. Każda ma właściwości (wartość, zakres, kolor) i zdarzenia zmiany wartości.

## Przegląd kontrolek

| Kontrolka | Do czego | Najważniejsze właściwości | Zdarzenie zmiany |
|---|---|---|---|
| `Label` | tekst | `Text`, `FontSize`, `FontAttributes`, `TextColor`, `HorizontalTextAlignment` | — |
| `Button` | akcja | `Text`, `BackgroundColor`, `TextColor`, `CornerRadius`, `ImageSource`, `Command` | `Clicked` |
| `ImageButton` | przycisk-obraz | `Source` | `Clicked` |
| **`Entry`** | jedna linia tekstu | `Text`, `Placeholder`, `IsPassword`, `Keyboard`, `MaxLength`, `IsReadOnly` | `TextChanged`, `Completed` |
| `Editor` | wiele linii | `Text`, `AutoSize`, `Placeholder` | `TextChanged` |
| **`Switch`** | włącz/wyłącz | `IsToggled`, `OnColor`, `ThumbColor` | `Toggled` |
| `CheckBox` | zaznaczenie | `IsChecked`, `Color` | `CheckedChanged` |
| `RadioButton` | jeden z grupy | `Content`, `IsChecked`, `GroupName`, `Value` | `CheckedChanged` |
| **`Slider`** | wartość ciągła z zakresu | `Value`, `Minimum`, `Maximum`, `MinimumTrackColor` | `ValueChanged` |
| **`Stepper`** | wartość ze skokiem | `Value`, `Minimum`, `Maximum`, `Increment` | `ValueChanged` |
| **`Picker`** | wybór z listy | `Title`, `ItemsSource` / `Items`, `SelectedIndex`, `SelectedItem` | `SelectedIndexChanged` |
| `DatePicker` | data | `Date`, `MinimumDate`, `MaximumDate`, `Format` | `DateSelected` |
| `TimePicker` | godzina | `Time` | `PropertyChanged` |
| `Image` | obraz | `Source`, `Aspect` (`AspectFit`, `AspectFill`, `Fill`) | — |
| `ActivityIndicator` | „kółko” ładowania | `IsRunning` | — |
| `ProgressBar` | postęp | `Progress` (0–1) | — |
| `CollectionView` | lista danych | `ItemsSource`, `ItemTemplate`, `SelectionMode` | `SelectionChanged` |
| `SearchBar` | wyszukiwanie | `Text`, `Placeholder` | `SearchButtonPressed` |
| `BoxView` | prostokąt (kolor) | `Color`, `CornerRadius` | — |
| `Border` / `Frame` | ramka z zaokrągleniem | `Stroke`, `StrokeShape`, `Padding` | — |

Odpowiedniki z Androida (natywnie): `Entry` ≈ EditText, `Switch` ≈ Switch, `Slider` ≈ SeekBar, `Picker` ≈ Spinner, `Label` ≈ TextView.

## Przykład — formularz zamówienia

```xml
<ScrollView>
    <VerticalStackLayout Padding="20" Spacing="12">
        <Label Text="Zamówienie pizzy" FontSize="24" FontAttributes="Bold"/>

        <Entry x:Name="entImie" Placeholder="Imię i nazwisko"/>
        <Entry x:Name="entTelefon" Placeholder="Telefon" Keyboard="Telephone" MaxLength="9"/>
        <Entry x:Name="entHaslo" Placeholder="Hasło" IsPassword="True"/>

        <Picker x:Name="pckRozmiar" Title="Wybierz rozmiar"
                SelectedIndexChanged="OnZmiana">
            <Picker.ItemsSource>
                <x:Array Type="{x:Type x:String}">
                    <x:String>Mała</x:String>
                    <x:String>Średnia</x:String>
                    <x:String>Duża</x:String>
                </x:Array>
            </Picker.ItemsSource>
        </Picker>

        <HorizontalStackLayout Spacing="10">
            <Label Text="Ilość:" VerticalOptions="Center"/>
            <Stepper x:Name="stpIlosc" Minimum="1" Maximum="10" Increment="1" Value="1"
                     ValueChanged="OnZmiana"/>
            <Label x:Name="lblIlosc" Text="1" VerticalOptions="Center"/>
        </HorizontalStackLayout>

        <Label x:Name="lblOstrosc" Text="Ostrość: 0"/>
        <Slider x:Name="sldOstrosc" Minimum="0" Maximum="5" ValueChanged="OnZmiana"/>

        <HorizontalStackLayout Spacing="10">
            <Label Text="Dostawa" VerticalOptions="Center"/>
            <Switch x:Name="swDostawa" Toggled="OnZmiana"/>
        </HorizontalStackLayout>

        <Label x:Name="lblCena" FontSize="20" FontAttributes="Bold"/>
        <Button Text="Zamów" Clicked="OnZamow"/>
    </VerticalStackLayout>
</ScrollView>
```

```csharp
private void OnZmiana(object? sender, EventArgs e)
{
    int ilosc = (int)stpIlosc.Value;                 // Value to double
    lblIlosc.Text = ilosc.ToString();
    int ostrosc = (int)Math.Round(sldOstrosc.Value);
    lblOstrosc.Text = $"Ostrość: {ostrosc}";

    decimal cenaJedn = pckRozmiar.SelectedIndex switch { 0 => 25, 1 => 32, 2 => 40, _ => 0 };
    decimal suma = cenaJedn * ilosc + (swDostawa.IsToggled ? 8 : 0);
    lblCena.Text = $"Do zapłaty: {suma:C}";
}

private async void OnZamow(object? sender, EventArgs e)
{
    if (string.IsNullOrWhiteSpace(entImie.Text) || pckRozmiar.SelectedIndex < 0)
    {
        await DisplayAlert("Błąd", "Uzupełnij imię i rozmiar.", "OK");
        return;
    }
    await DisplayAlert("Zamówienie", $"Dziękujemy, {entImie.Text}!", "OK");
}
```

## Ważne szczegóły kontrolek

**Entry**
- `Keyboard`: `Default`, `Numeric`, `Telephone`, `Email`, `Url`, `Chat` — rodzaj klawiatury ekranowej,
- `IsPassword="True"` — ukrywa znaki,
- `Completed` — naciśnięcie Enter/„Gotowe” na klawiaturze,
- `ReturnType` — wygląd klawisza Enter (`Next`, `Done`, `Search`).

**Slider**
- `Value` jest typu `double`; do liczb całkowitych zaokrąglaj (`Math.Round`),
- ustawiaj **najpierw `Maximum`, potem `Minimum`** (gdy nowe minimum przekracza domyślne maksimum 1, kolejność ma znaczenie — inaczej wyjątek).

**Stepper**
- `Increment` — krok (np. 0.5), `Value` też `double`.

**Picker**
- elementy przez `ItemsSource` (lista) lub `Items.Add(...)`,
- `SelectedIndex == -1` — nic nie wybrano,
- dla obiektów: `ItemDisplayBinding="{Binding Nazwa}"`.

**Switch** vs **CheckBox** — `Switch` dla ustawień włącz/wyłącz działających natychmiast, `CheckBox` dla zaznaczeń w formularzu (zgody, wybór kilku opcji).

**RadioButton** — w jednej grupie przez `GroupName` albo wspólny kontener.

## Kolory, czcionki, obrazy

```xml
<Label Text="Witaj" TextColor="#512BD4" FontSize="Large" FontFamily="OpenSansSemibold"/>
<Button BackgroundColor="{StaticResource Primary}"/>
<Image Source="logo.png" HeightRequest="120" Aspect="AspectFit"/>
```

- Kolory: nazwy (`Red`), `#RRGGBB`, `#AARRGGBB`, zasoby z `Resources/Styles/Colors.xaml`.
- Rozmiary: `WidthRequest`, `HeightRequest` — „prośba”, układ może je zmienić.
- Obrazy: plik w `Resources/Images` (np. `logo.svg`), w XAML odwołanie jako **`logo.png`** — MAUI konwertuje SVG do PNG.

## Tworzenie kontrolek w C#

```csharp
var btn = new Button { Text = "Dodaj", BackgroundColor = Colors.Green };
btn.Clicked += async (s, e) => await DisplayAlert("Info", "Kliknięto", "OK");
stosGlowny.Children.Add(btn);       // stosGlowny — x:Name kontenera
```

## Na egzaminie

- `Entry` — tekst (`Text`, `Placeholder`, `IsPassword`, `Keyboard`); zdarzenie `TextChanged`.
- `Switch` — `IsToggled`, zdarzenie `Toggled`.
- `Slider` — `Value` (double), `Minimum`, `Maximum`, zdarzenie `ValueChanged`.
- `Stepper` — `Value`, `Increment`, zdarzenie `ValueChanged`.
- `Picker` — `ItemsSource`, `SelectedIndex`/`SelectedItem`, zdarzenie `SelectedIndexChanged`.

## Sprawdź się

1. Jaką kontrolkę wybierzesz do ustawienia liczby biletów od 1 do 8 z krokiem 1?
2. Jak sprawić, by `Entry` pokazywał klawiaturę numeryczną?
3. Którą właściwością odczytasz stan przełącznika `Switch`?
4. Jakiego typu jest `Slider.Value` i jak uzyskać z niego liczbę całkowitą?
5. Co oznacza `SelectedIndex = -1` w `Picker`?

**Odpowiedzi:** 1. `Stepper` (Minimum 1, Maximum 8, Increment 1). 2. Ustawić `Keyboard="Numeric"`. 3. `IsToggled`. 4. `double`; np. `(int)Math.Round(slider.Value)`. 5. Że nic nie zostało wybrane.

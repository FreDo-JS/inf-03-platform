**W skrócie:** w aplikacji mobilnej użytkownik nie ma myszy ani zwykle klawiatury fizycznej — steruje **dotykiem**. W .NET MAUI kontrolki mają własne zdarzenia zmiany (**`Clicked`** przycisku, **`Toggled`** przełącznika, **`ValueChanged`** suwaka i steppera, **`TextChanged`** pola, **`SelectedIndexChanged`** listy), a dowolnemu widokowi (etykiecie, obrazkowi, ramce) można dodać **rozpoznawanie gestów**: **`TapGestureRecognizer`** (stuknięcie, w tym podwójne — zdarzenie **`Tapped`**), **`SwipeGestureRecognizer`** (przesunięcie), **`PanGestureRecognizer`** (przeciąganie), **`PinchGestureRecognizer`** (szczypanie/zoom), **`PointerGestureRecognizer`** (najechanie kursorem na komputerze).

## Zdarzenia kontrolek

| Kontrolka | Zdarzenie | Argumenty | Kiedy |
|---|---|---|---|
| `Button` | **`Clicked`** | `EventArgs` | stuknięcie i puszczenie |
| `Button` | `Pressed` / `Released` | `EventArgs` | dotknięcie / puszczenie (np. przytrzymanie) |
| `Switch` | **`Toggled`** | `ToggledEventArgs` (`Value`) | przełączenie |
| `CheckBox` | `CheckedChanged` | `CheckedChangedEventArgs` (`Value`) | zaznaczenie |
| `RadioButton` | `CheckedChanged` | `CheckedChangedEventArgs` | wybór |
| `Slider` | **`ValueChanged`** | `ValueChangedEventArgs` (`OldValue`, `NewValue`) | przesunięcie |
| `Slider` | `DragStarted` / `DragCompleted` | `EventArgs` | początek / koniec przeciągania |
| `Stepper` | **`ValueChanged`** | `ValueChangedEventArgs` | + / − |
| `Entry`, `Editor` | `TextChanged` | `TextChangedEventArgs` (`OldTextValue`, `NewTextValue`) | każda zmiana tekstu |
| `Entry` | `Completed` | `EventArgs` | Enter / „Gotowe” na klawiaturze |
| `Entry` | `Focused` / `Unfocused` | `FocusEventArgs` | uzyskanie / utrata fokusu |
| `Picker` | `SelectedIndexChanged` | `EventArgs` | wybór pozycji |
| `DatePicker` | `DateSelected` | `DateChangedEventArgs` | wybór daty |
| `CollectionView` | `SelectionChanged` | `SelectionChangedEventArgs` (`CurrentSelection`) | zaznaczenie elementu |
| `SearchBar` | `SearchButtonPressed`, `TextChanged` | | |
| `RefreshView` | `Refreshing` | | pociągnięcie w dół („pull to refresh”) |

```csharp
private void swTryb_Toggled(object? sender, ToggledEventArgs e)
{
    lblTryb.Text = e.Value ? "Tryb ciemny" : "Tryb jasny";
    Application.Current!.UserAppTheme = e.Value ? AppTheme.Dark : AppTheme.Light;
}

private void sldGlosnosc_ValueChanged(object? sender, ValueChangedEventArgs e)
{
    lblGlosnosc.Text = $"{e.NewValue:F0}%";
}

private void entImie_TextChanged(object? sender, TextChangedEventArgs e)
{
    btnZapisz.IsEnabled = !string.IsNullOrWhiteSpace(e.NewTextValue);
}

private async void lista_SelectionChanged(object? sender, SelectionChangedEventArgs e)
{
    if (e.CurrentSelection.FirstOrDefault() is Osoba o)
        await DisplayAlert("Wybrano", o.Imie, "OK");
}
```

Podpięcie w XAML: `<Switch Toggled="swTryb_Toggled"/>`, w kodzie: `swTryb.Toggled += swTryb_Toggled;`.

## Gesty — rozpoznawanie dotyku

`Label`, `Image`, `BoxView`, `Border`, układy nie mają zdarzenia kliknięcia — dodaje się im **GestureRecognizer**.

### Tapped — stuknięcie

```xml
<Image Source="kot.png" WidthRequest="150">
    <Image.GestureRecognizers>
        <TapGestureRecognizer Tapped="OnObrazTapped" NumberOfTapsRequired="1"/>
    </Image.GestureRecognizers>
</Image>

<Label Text="Polub (dwuklik)">
    <Label.GestureRecognizers>
        <TapGestureRecognizer Tapped="OnPolub" NumberOfTapsRequired="2"/>
    </Label.GestureRecognizers>
</Label>
```

```csharp
private int polubienia = 0;

private async void OnObrazTapped(object? sender, TappedEventArgs e)
{
    Point? p = e.GetPosition((View)sender!);          // miejsce stuknięcia
    await ((View)sender!).ScaleTo(1.2, 100);          // prosta animacja
    await ((View)sender!).ScaleTo(1.0, 100);
}

private void OnPolub(object? sender, TappedEventArgs e)
{
    polubienia++;
    lblPolubienia.Text = $"♥ {polubienia}";
}
```

`NumberOfTapsRequired` — liczba stuknięć (1 = zwykłe, 2 = podwójne). Właściwość `Buttons` pozwala na Windows/macOS reagować na prawy przycisk myszy.

### Swipe — przesunięcie palcem

```xml
<Border>
    <Border.GestureRecognizers>
        <SwipeGestureRecognizer Direction="Left" Swiped="OnSwipe"/>
        <SwipeGestureRecognizer Direction="Right" Swiped="OnSwipe"/>
    </Border.GestureRecognizers>
    <Image x:Name="imgGaleria" Source="zdj1.png"/>
</Border>
```

```csharp
private int indeks = 0;
private readonly string[] zdjecia = { "zdj1.png", "zdj2.png", "zdj3.png" };

private void OnSwipe(object? sender, SwipedEventArgs e)
{
    indeks = e.Direction == SwipeDirection.Left
        ? (indeks + 1) % zdjecia.Length
        : (indeks - 1 + zdjecia.Length) % zdjecia.Length;
    imgGaleria.Source = zdjecia[indeks];
}
```

### Pan i Pinch — przeciąganie i powiększanie

```csharp
private void OnPan(object? sender, PanUpdatedEventArgs e)
{
    if (e.StatusType == GestureStatus.Running)
    {
        obraz.TranslationX = e.TotalX;
        obraz.TranslationY = e.TotalY;
    }
}

private void OnPinch(object? sender, PinchGestureUpdatedEventArgs e)
{
    if (e.Status == GestureStatus.Running)
        obraz.Scale = Math.Clamp(obraz.Scale * e.Scale, 0.5, 4);
}
```

### Pointer — kursor (Windows, macOS, tablety z rysikiem)

`PointerEntered`, `PointerExited`, `PointerMoved` — odpowiednik *hover* z aplikacji desktopowych.

## Gest zamiast przycisku — komendy

```xml
<TapGestureRecognizer Command="{Binding UsunCommand}" CommandParameter="{Binding .}"/>
```

W MVVM gest wywołuje komendę z ViewModelu; `CommandParameter` przekazuje np. element listy.

## SwipeView — akcje pod elementem listy

```xml
<SwipeView>
    <SwipeView.RightItems>
        <SwipeItems>
            <SwipeItem Text="Usuń" BackgroundColor="Red" Invoked="OnUsun"/>
        </SwipeItems>
    </SwipeView.RightItems>
    <Label Text="{Binding Imie}" Padding="15"/>
</SwipeView>
```

Przesunięcie elementu w lewo odsłania przycisk „Usuń” — typowy wzorzec w aplikacjach mobilnych.

## Inne „zdarzenia” urządzenia

- przycisk **Wstecz** na Androidzie: nadpisanie `OnBackButtonPressed()`,
- **obrót ekranu**: `OnSizeAllocated` lub `DeviceDisplay.MainDisplayInfoChanged`,
- **wstrząśnięcie**: `Accelerometer.ShakeDetected`,
- zmiana łączności: `Connectivity.ConnectivityChanged`,
- wibracja jako informacja zwrotna: `HapticFeedback.Default.Perform(HapticFeedbackType.Click);`.

## Dobre praktyki dla dotyku

- obszar dotyku min. ok. **44×44** (iOS) / **48×48** (Android) jednostek,
- natychmiastowa **informacja zwrotna** (zmiana koloru, animacja, wibracja),
- nie polegaj na najechaniu kursorem — na telefonie go nie ma,
- przy operacjach trwających dłużej — `ActivityIndicator` i blokada przycisku przed wielokrotnym kliknięciem,
- procedury z `await` oznaczaj `async void` (tylko dla zdarzeń!).

## Na egzaminie

- `Button.Clicked`, `Switch.Toggled` (`e.Value`), `Slider/Stepper.ValueChanged` (`e.NewValue`).
- Stuknięcie w `Label`/`Image`: `TapGestureRecognizer` + zdarzenie `Tapped`; podwójne — `NumberOfTapsRequired="2"`.
- Przesunięcie: `SwipeGestureRecognizer` z `Direction`.
- `Entry.TextChanged` (`e.NewTextValue`), `Completed` po Enter.

## Sprawdź się

1. Jak sprawić, by stuknięcie w obrazek wywoływało metodę `OnTap`?
2. Jakie zdarzenie zgłasza `Switch` i jak odczytać nowy stan w argumentach?
3. Jak odczytać nową wartość suwaka w procedurze `ValueChanged`?
4. Jak zareagować dopiero na **podwójne** stuknięcie?
5. Który rozpoznawacz gestów wybierzesz do przełączania zdjęć w galerii ruchem palca w lewo i w prawo?

**Odpowiedzi:** 1. Dodać do `Image.GestureRecognizers` element `TapGestureRecognizer Tapped="OnTap"`. 2. `Toggled`; nowy stan w `e.Value` (`ToggledEventArgs`). 3. `e.NewValue` (`ValueChangedEventArgs`). 4. Ustawić `NumberOfTapsRequired="2"` w `TapGestureRecognizer`. 5. `SwipeGestureRecognizer` (dwa — z `Direction="Left"` i `"Right"`).

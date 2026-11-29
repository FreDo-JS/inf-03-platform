**W skrócie:** **.NET MAUI** (Multi-platform App UI) to następca Xamarin.Forms — framework do tworzenia **jednej** aplikacji w C# i XAML, która działa na **Androidzie, iOS, Windows i macOS**. Projekt tworzy się w **Visual Studio** z szablonu „Aplikacja .NET MAUI”, a uruchamia na **emulatorze Androida** (Android Device Manager), fizycznym telefonie lub jako aplikację Windows. Interfejs to **strony** (`ContentPage`) zapisane w XAML, z logiką w code-behind (`MainPage.xaml.cs`). Na egzaminie INF.04 aplikacja mobilna jest jedną z możliwych form drugiej części zadania praktycznego.

## Wymagania i instalacja

- **Visual Studio 2022** z obciążeniem (workload) **„Programowanie interfejsu użytkownika dla wielu platform .NET”** (.NET MAUI).
- **Android SDK** i emulator (instalują się z obciążeniem).
- Dla Androida na Windows wystarczy VS; iOS wymaga komputera Mac (zdalnie lub lokalnie).
- Przyspieszenie sprzętowe emulatora: **Hyper-V** / **Windows Hypervisor Platform** (lub HAXM / AEHD) — bez tego emulator działa bardzo wolno.

## Tworzenie projektu

1. **Utwórz nowy projekt** → **Aplikacja .NET MAUI** → nazwa, lokalizacja → wersja .NET.
2. Na pasku narzędzi wybierz cel uruchomienia: **Android Emulators → Pixel…** albo **Windows Machine**.
3. Pierwszy raz: **Android Device Manager** (Narzędzia → Android → Android Device Manager) → **Nowy** → wybór urządzenia (np. Pixel 5) i wersji API → Utwórz → Start.
4. **F5** — kompilacja, wdrożenie na emulator i uruchomienie (pierwsze wdrożenie trwa dłużej).
5. **Hot Reload** — zmiany w XAML (i częściowo w C#) widać bez ponownego uruchamiania.

## Struktura projektu

```text
MauiProgram.cs        — konfiguracja aplikacji (CreateMauiApp): czcionki, usługi, rejestracja stron
App.xaml(.cs)         — aplikacja, zasoby globalne (kolory, style), strona startowa
AppShell.xaml(.cs)    — Shell: nawigacja, menu (flyout), zakładki (tab bar), trasy
MainPage.xaml         — wygląd strony głównej
MainPage.xaml.cs      — logika strony (code-behind)
Platforms/            — kod specyficzny dla platform
  ├── Android/        — AndroidManifest.xml (uprawnienia), MainActivity.cs
  ├── iOS/            — Info.plist
  ├── MacCatalyst/
  └── Windows/
Resources/
  ├── AppIcon/        — ikona aplikacji (SVG → generowane rozmiary)
  ├── Splash/         — ekran powitalny
  ├── Images/         — obrazy (SVG/PNG, nazwy małymi literami!)
  ├── Fonts/          — czcionki
  ├── Raw/            — pliki dołączane bez przetwarzania (np. JSON)
  └── Styles/         — Colors.xaml, Styles.xaml
```

To **jeden projekt** dla wszystkich platform (w Xamarin.Forms był osobny projekt na każdą platformę).

## Pierwsza strona

```xml
<?xml version="1.0" encoding="utf-8" ?>
<ContentPage xmlns="http://schemas.microsoft.com/dotnet/2021/maui"
             xmlns:x="http://schemas.microsoft.com/winfx/2009/xaml"
             x:Class="Licznik.MainPage"
             Title="Licznik">
    <VerticalStackLayout Padding="30" Spacing="20" VerticalOptions="Center">
        <Label x:Name="lblWynik" Text="Kliknięto 0 razy"
               FontSize="24" HorizontalOptions="Center"/>
        <Button x:Name="btnKlik" Text="Kliknij mnie"
                Clicked="OnKlik" BackgroundColor="#512BD4" TextColor="White"/>
    </VerticalStackLayout>
</ContentPage>
```

```csharp
namespace Licznik;

public partial class MainPage : ContentPage
{
    private int licznik = 0;

    public MainPage()
    {
        InitializeComponent();
    }

    private void OnKlik(object sender, EventArgs e)
    {
        licznik++;
        lblWynik.Text = $"Kliknięto {licznik} razy";
        SemanticScreenReader.Announce(lblWynik.Text);   // dostępność — czytnik ekranu
    }
}
```

Różnice względem WinForms/WPF: zdarzenie przycisku to **`Clicked`** (nie `Click`), pole tekstowe to **`Entry`**, kolor tła — **`BackgroundColor`**.

## Strony i nawigacja

| Typ strony | Zastosowanie |
|---|---|
| `ContentPage` | zwykła strona z jedną zawartością |
| `TabbedPage` / zakładki Shell | przełączanie zakładkami |
| `FlyoutPage` / flyout Shell | wysuwane menu boczne |
| `NavigationPage` | stos stron z przyciskiem „wstecz” |

Nawigacja w **Shell** (domyślny szablon):

```csharp
// rejestracja trasy (np. w AppShell.xaml.cs)
Routing.RegisterRoute(nameof(SzczegolyPage), typeof(SzczegolyPage));

// przejście z parametrem
await Shell.Current.GoToAsync($"{nameof(SzczegolyPage)}?id=5");
await Shell.Current.GoToAsync("..");       // powrót
```

Nawigacja stosowa: `await Navigation.PushAsync(new SzczegolyPage());`, `PopAsync()`, modalnie `PushModalAsync`.

## Cykl życia strony i aplikacji

| Metoda / zdarzenie | Kiedy |
|---|---|
| konstruktor strony | utworzenie (`InitializeComponent`) |
| `OnAppearing()` | strona staje się widoczna — dobre miejsce na odświeżenie danych |
| `OnDisappearing()` | strona przestaje być widoczna |
| `Window.Stopped` / `Resumed` | aplikacja schodzi do tła / wraca — zapis stanu |
| `OnBackButtonPressed()` | przycisk „wstecz” na Androidzie |

```csharp
protected override async void OnAppearing()
{
    base.OnAppearing();
    await ZaladujDane();
}
```

## Komunikaty

```csharp
await DisplayAlert("Uwaga", "Zapisano dane.", "OK");
bool tak = await DisplayAlert("Pytanie", "Usunąć?", "Tak", "Nie");
string? imie = await DisplayPromptAsync("Imię", "Podaj swoje imię:");
string wybor = await DisplayActionSheet("Sortuj", "Anuluj", null, "A–Z", "Z–A", "Data");
```

Metody są **asynchroniczne** — wymagają `await`, a procedura zdarzenia `async void`.

## Typowe problemy przy uruchamianiu

| Problem | Rozwiązanie |
|---|---|
| emulator bardzo wolny | włączyć wirtualizację w BIOS i Hyper-V / Windows Hypervisor Platform |
| brak urządzenia na liście | uruchomić emulator w Android Device Manager |
| błąd po zmianie nazwy pliku obrazu | nazwy w `Resources/Images` muszą być **małymi literami**, bez spacji i myślników (litery, cyfry, `_`) |
| zmiany nie widać | Wyczyść rozwiązanie → Kompiluj ponownie; odinstalować aplikację z emulatora |
| brak dostępu do internetu | uprawnienie `INTERNET` w `AndroidManifest.xml` (w szablonie zwykle jest) |

## Na egzaminie

- Szablon **Aplikacja .NET MAUI**, uruchomienie na **emulatorze Androida** (Android Device Manager) lub Windows.
- Strona = `ContentPage`: wygląd w `.xaml`, logika w `.xaml.cs`.
- Przycisk: zdarzenie `Clicked`; pole tekstowe: `Entry`.
- `DisplayAlert` — okno komunikatu (z `await`).
- Zrzut ekranu emulatora — przycisk aparatu na pasku emulatora lub `Alt+PrtScn`.

## Sprawdź się

1. Na jakich platformach działa aplikacja .NET MAUI?
2. Jak nazywa się zdarzenie kliknięcia przycisku w MAUI?
3. W którym pliku zapisuje się uprawnienia aplikacji na Androida?
4. Gdzie najlepiej odświeżać dane, gdy użytkownik wraca na stronę?
5. Jak wyświetlić okno z pytaniem Tak/Nie i odczytać odpowiedź?

**Odpowiedzi:** 1. Android, iOS, Windows, macOS (Mac Catalyst). 2. `Clicked`. 3. `Platforms/Android/AndroidManifest.xml`. 4. W `OnAppearing()`. 5. `bool odp = await DisplayAlert("Tytuł", "Pytanie?", "Tak", "Nie");`.

**W skrócie:** **data binding (wiązanie danych)** łączy właściwość kontrolki (**cel**, np. `Label.Text`) z właściwością obiektu (**źródło**, np. `Osoba.Imie`), dzięki czemu zmiana jednej automatycznie aktualizuje drugą — bez ręcznego `lbl.Text = ...` w kodzie. Źródłem jest zwykle obiekt ustawiony jako **`BindingContext`** strony. Żeby interfejs odświeżał się po zmianie danych, klasa źródła implementuje **`INotifyPropertyChanged`**, a listy używają **`ObservableCollection`**. Na wiązaniu opiera się wzorzec **MVVM** (Model–View–ViewModel).

## Najprostsze wiązanie — kontrolka z kontrolką

```xml
<VerticalStackLayout Padding="20">
    <Slider x:Name="suwak" Minimum="0" Maximum="100"/>
    <Label Text="{Binding Source={x:Reference suwak}, Path=Value, StringFormat='Wartość: {0:F0}'}"/>
    <!-- krócej: BindingContext etykiety = suwak -->
    <Label BindingContext="{x:Reference suwak}" Text="{Binding Value, StringFormat='{0:F0}%'}"
           FontSize="{Binding Value}"/>
</VerticalStackLayout>
```

Przesuwanie suwaka zmienia tekst i rozmiar czcionki etykiety — bez jednej linii C#.

## Wiązanie z obiektem — BindingContext

```csharp
public class Osoba : INotifyPropertyChanged
{
    private string imie = "";
    private int wiek;

    public string Imie
    {
        get => imie;
        set
        {
            if (imie == value) return;
            imie = value;
            OnPropertyChanged();                    // powiadom widok o zmianie
            OnPropertyChanged(nameof(Opis));        // Opis zależy od Imie
        }
    }

    public int Wiek
    {
        get => wiek;
        set { if (wiek != value) { wiek = value; OnPropertyChanged(); OnPropertyChanged(nameof(Opis)); } }
    }

    public string Opis => $"{Imie}, {Wiek} lat";

    public event PropertyChangedEventHandler? PropertyChanged;
    protected void OnPropertyChanged([CallerMemberName] string? nazwa = null)
        => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(nazwa));
}
```

```csharp
public partial class MainPage : ContentPage
{
    private readonly Osoba osoba = new() { Imie = "Ola", Wiek = 17 };

    public MainPage()
    {
        InitializeComponent();
        BindingContext = osoba;          // źródło danych dla całej strony
    }

    private void OnUrodziny(object? s, EventArgs e) => osoba.Wiek++;   // UI odświeży się sam
}
```

```xml
<VerticalStackLayout Padding="20" Spacing="10">
    <Entry Text="{Binding Imie}" Placeholder="Imię"/>          <!-- TwoWay: wpisywanie zmienia obiekt -->
    <Stepper Value="{Binding Wiek}" Minimum="0" Maximum="120"/>
    <Label Text="{Binding Opis}" FontSize="20"/>               <!-- OneWay: tylko wyświetla -->
    <Button Text="Urodziny!" Clicked="OnUrodziny"/>
</VerticalStackLayout>
```

`BindingContext` jest **dziedziczony** przez elementy potomne — ustawiony na stronie działa we wszystkich kontrolkach.

## Tryby wiązania

| Tryb | Kierunek | Domyślny dla |
|---|---|---|
| `OneWay` | źródło → widok | większości właściwości (`Label.Text`) |
| `TwoWay` | źródło ↔ widok | `Entry.Text`, `Editor.Text`, `Switch.IsToggled`, `Slider.Value`, `Stepper.Value`, `Picker.SelectedItem`, `CheckBox.IsChecked` |
| `OneWayToSource` | widok → źródło | |
| `OneTime` | raz, przy ustawieniu kontekstu | dane, które się nie zmieniają (szybsze) |

```xml
<Entry Text="{Binding Imie, Mode=OneWay}"/>
```

## Formatowanie i konwertery

```xml
<Label Text="{Binding Cena, StringFormat='{0:C}'}"/>
<Label Text="{Binding Data, StringFormat='{0:dd.MM.yyyy}'}"/>
<Label Text="{Binding Imie, TargetNullValue='(brak)', FallbackValue='błąd'}"/>
```

**Konwerter** przekształca wartość w obie strony (`IValueConverter`):

```csharp
public class BoolNaKolorConverter : IValueConverter
{
    public object? Convert(object? value, Type t, object? p, CultureInfo c)
        => value is true ? Colors.Green : Colors.Red;
    public object? ConvertBack(object? value, Type t, object? p, CultureInfo c)
        => throw new NotImplementedException();
}
```

```xml
<ContentPage.Resources>
    <local:BoolNaKolorConverter x:Key="kolor"/>
</ContentPage.Resources>
<Label Text="Status" TextColor="{Binding Aktywny, Converter={StaticResource kolor}}"/>
```

## Listy — ObservableCollection i CollectionView

```csharp
public ObservableCollection<Osoba> Uczniowie { get; } = new();
// dodanie/usunięcie elementu automatycznie odświeża listę na ekranie
Uczniowie.Add(new Osoba { Imie = "Jan", Wiek = 18 });
```

Zwykła `List` **nie** powiadamia o dodaniu elementu — lista na ekranie się nie zaktualizuje.

```xml
<CollectionView ItemsSource="{Binding Uczniowie}" SelectionMode="Single"
                SelectionChanged="OnWybor">
    <CollectionView.ItemTemplate>
        <DataTemplate x:DataType="local:Osoba">
            <Grid Padding="10" ColumnDefinitions="*,Auto">
                <Label Text="{Binding Imie}" FontSize="18"/>
                <Label Grid.Column="1" Text="{Binding Wiek}"/>
            </Grid>
        </DataTemplate>
    </CollectionView.ItemTemplate>
    <CollectionView.EmptyView>
        <Label Text="Brak uczniów" HorizontalOptions="Center"/>
    </CollectionView.EmptyView>
</CollectionView>
```

Wewnątrz `DataTemplate` kontekstem wiązania jest **pojedynczy element** listy. `x:DataType` włącza **wiązania kompilowane** — szybsze i sprawdzane przez kompilator.

## MVVM

| Warstwa | Rola | Przykład |
|---|---|---|
| **Model** | dane i logika biznesowa | `Osoba`, `RepozytoriumOsob` |
| **View** | wygląd (XAML), bez logiki | `MainPage.xaml` |
| **ViewModel** | właściwości i komendy dla widoku, powiadamia o zmianach | `MainViewModel` |

**Komendy** zastępują zdarzenia `Clicked` — przycisk wiąże się z akcją w ViewModelu:

```csharp
public class MainViewModel : INotifyPropertyChanged
{
    public ObservableCollection<string> Zadania { get; } = new();
    private string nowe = "";
    public string Nowe { get => nowe; set { nowe = value; OnPropertyChanged(); } }

    public ICommand DodajCommand { get; }

    public MainViewModel()
    {
        DodajCommand = new Command(() =>
        {
            if (string.IsNullOrWhiteSpace(Nowe)) return;
            Zadania.Add(Nowe);
            Nowe = "";
        });
    }
    // ... INotifyPropertyChanged jak wyżej
}
```

```xml
<Entry Text="{Binding Nowe}"/>
<Button Text="Dodaj" Command="{Binding DodajCommand}"/>
<CollectionView ItemsSource="{Binding Zadania}"/>
```

Biblioteka **CommunityToolkit.Mvvm** skraca kod generatorami: `[ObservableProperty] string nowe;` i `[RelayCommand] void Dodaj()`.

## Typowe błędy

| Objaw | Przyczyna |
|---|---|
| nic się nie wyświetla | nie ustawiono `BindingContext` lub literówka w nazwie właściwości (wiązania nie zgłaszają wyjątków — komunikat w oknie Dane wyjściowe) |
| wartość wyświetla się, ale nie odświeża | klasa nie implementuje `INotifyPropertyChanged` lub setter nie wywołuje `OnPropertyChanged` |
| lista nie pokazuje nowych elementów | `List` zamiast `ObservableCollection` |
| wiązanie do pola nie działa | wiązać można tylko **publiczne właściwości**, nie pola |

## Na egzaminie

- `{Binding NazwaWlasciwosci}` + `BindingContext = obiekt;`.
- `{Binding Source={x:Reference nazwa}, Path=Value}` — wiązanie z inną kontrolką.
- `INotifyPropertyChanged` → odświeżanie widoku; `ObservableCollection` → odświeżanie list.
- Tryby: `OneWay`, `TwoWay` (domyślny dla Entry, Slider, Switch), `OneTime`.
- MVVM: Model, View, ViewModel; komendy (`ICommand`) zamiast zdarzeń.

## Sprawdź się

1. Co trzeba zrobić, by `{Binding Imie}` w etykiecie pokazało imię z obiektu `osoba`?
2. Etykieta pokazuje początkową wartość, ale po zmianie właściwości w kodzie się nie odświeża. Dlaczego?
3. Jaki tryb wiązania ma domyślnie `Entry.Text` i co to oznacza?
4. Dlaczego do listy wyświetlanej w `CollectionView` używa się `ObservableCollection` zamiast `List`?
5. Jak powiązać tekst etykiety z wartością suwaka o nazwie `sld` w samym XAML?

**Odpowiedzi:** 1. Ustawić `BindingContext = osoba;` (na stronie lub etykiecie) — `Imie` musi być publiczną właściwością. 2. Klasa nie implementuje `INotifyPropertyChanged` albo setter nie zgłasza `PropertyChanged`. 3. `TwoWay` — wpisany tekst trafia do właściwości źródła, a zmiana źródła aktualizuje pole. 4. Bo `ObservableCollection` powiadamia widok o dodaniu i usunięciu elementów, a `List` nie. 5. `Text="{Binding Source={x:Reference sld}, Path=Value}"`.

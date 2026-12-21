**W skrócie:** **WPF** (Windows Presentation Foundation) to nowsza od WinForms technologia aplikacji okienkowych dla Windows. Wygląd okna opisuje się **deklaratywnie** w języku **XAML** (odmiana XML), a logikę — w C# w pliku **code-behind** (`MainWindow.xaml.cs`). WPF rysuje interfejs wektorowo (skaluje się bez rozmycia), ma rozbudowane **układy (Grid, StackPanel, DockPanel)**, **style**, **szablony**, **wiązanie danych (data binding)** i naturalnie wspiera wzorzec **MVVM**. Ten sam XAML (z innym zestawem kontrolek) stosuje **.NET MAUI** — znajomość WPF ułatwia aplikacje mobilne.

## Tworzenie projektu

Visual Studio → **Aplikacja WPF** (C#, .NET). Powstają pliki:

```text
App.xaml / App.xaml.cs                 — aplikacja: zasoby globalne, StartupUri okna startowego
MainWindow.xaml                        — WYGLĄD okna (XAML)
MainWindow.xaml.cs                     — code-behind: obsługa zdarzeń (partial class)
```

Projektant pokazuje podgląd i kod XAML jednocześnie; kontrolki można przeciągać z Przybornika albo pisać XAML ręcznie (zwykle szybciej i dokładniej).

## XAML — podstawy

```xml
<Window x:Class="Kalkulator.MainWindow"
        xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Kalkulator BMI" Height="300" Width="400"
        WindowStartupLocation="CenterScreen">
    <StackPanel Margin="20">
        <Label Content="Waga (kg):"/>
        <TextBox x:Name="txtWaga" Margin="0,0,0,10"/>
        <Label Content="Wzrost (cm):"/>
        <TextBox x:Name="txtWzrost"/>
        <Button x:Name="btnOblicz" Content="Oblicz" Margin="0,15,0,0"
                Background="#2ECC71" Foreground="White" Click="BtnOblicz_Click"/>
        <TextBlock x:Name="tbWynik" FontSize="18" Margin="0,10,0,0"/>
    </StackPanel>
</Window>
```

| Pojęcie XAML | Znaczenie |
|---|---|
| element (`Button`) | tworzy obiekt klasy |
| atrybut (`Content="Oblicz"`) | ustawia właściwość |
| `x:Name` | nazwa obiektu dostępna w code-behind |
| `Click="BtnOblicz_Click"` | podpięcie procedury zdarzenia |
| `Margin="lewo,góra,prawo,dół"` | margines zewnętrzny (lub jedna wartość dla wszystkich) |
| `Padding` | odstęp wewnętrzny |
| element właściwości (`Button.Background`) | złożona wartość właściwości |
| `{Binding ...}`, `{StaticResource ...}` | **rozszerzenia znaczników** — wartość z wiązania lub zasobu |

Code-behind:

```csharp
public partial class MainWindow : Window
{
    public MainWindow()
    {
        InitializeComponent();
    }

    private void BtnOblicz_Click(object sender, RoutedEventArgs e)
    {
        if (double.TryParse(txtWaga.Text, out double w) &&
            double.TryParse(txtWzrost.Text, out double h) && h > 0)
        {
            double bmi = w / Math.Pow(h / 100, 2);
            tbWynik.Text = $"BMI: {bmi:F1}";
        }
        else
        {
            MessageBox.Show("Podaj poprawne dane", "Błąd", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }
}
```

Różnica nazw względem WinForms: tekst przycisku i etykiety to **`Content`**, a nie `Text` (`TextBox` i `TextBlock` mają `Text`); typ argumentu zdarzenia to `RoutedEventArgs`.

## Układy (panele)

| Panel | Rozmieszczenie |
|---|---|
| **`Grid`** | siatka wierszy i kolumn — najczęściej używany |
| **`StackPanel`** | jeden pod drugim (`Orientation="Vertical"`) lub obok siebie (`Horizontal`) |
| `WrapPanel` | w rzędzie z zawijaniem |
| `DockPanel` | przyklejenie do krawędzi (`DockPanel.Dock="Top"`), ostatni wypełnia resztę |
| `Canvas` | pozycje bezwzględne (`Canvas.Left`, `Canvas.Top`) — do rysowania |
| `UniformGrid` | równe komórki (np. klawiatura kalkulatora) |

```xml
<Grid Margin="10">
    <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>     <!-- dopasowanie do zawartości -->
        <RowDefinition Height="*"/>        <!-- reszta miejsca -->
        <RowDefinition Height="40"/>       <!-- stała wysokość -->
    </Grid.RowDefinitions>
    <Grid.ColumnDefinitions>
        <ColumnDefinition Width="2*"/>     <!-- 2/3 szerokości -->
        <ColumnDefinition Width="*"/>      <!-- 1/3 -->
    </Grid.ColumnDefinitions>

    <TextBlock Text="Lista uczniów" Grid.Row="0" Grid.ColumnSpan="2" FontWeight="Bold"/>
    <ListBox x:Name="lstUczniowie" Grid.Row="1" Grid.Column="0"/>
    <StackPanel Grid.Row="1" Grid.Column="1" Margin="10,0,0,0">
        <Button Content="Dodaj" Margin="0,0,0,5"/>
        <Button Content="Usuń"/>
    </StackPanel>
</Grid>
```

Rozmiary: liczba (jednostki niezależne od rozdzielczości, 1/96 cala), `Auto`, `*` (proporcjonalnie). Wyrównanie: `HorizontalAlignment`, `VerticalAlignment` (`Left`, `Center`, `Right`, `Stretch`).

![Rysunek: rozmieszczenie elementów w panelach Grid, StackPanel, WrapPanel, DockPanel, Canvas i UniformGrid przy różnej szerokości okna](#wizualizacja-uklady-wpf)

## Kontrolki WPF a WinForms

| WinForms | WPF | Uwagi |
|---|---|---|
| `Label` | `Label` / **`TextBlock`** | `TextBlock` — lżejszy, do zwykłego tekstu |
| `TextBox` | `TextBox` | `Text` |
| `Button` | `Button` | `Content` — może zawierać dowolny element (np. obraz + tekst) |
| `CheckBox` | `CheckBox` | `IsChecked` (typ `bool?`) |
| `RadioButton` | `RadioButton` | grupowanie przez `GroupName` |
| `ComboBox` | `ComboBox` | `SelectedItem`, `ItemsSource` |
| `ListBox` | `ListBox` / `ListView` | `ItemsSource` + `ItemTemplate` |
| `PictureBox` | `Image` | `Source="obraz.png"` |
| `NumericUpDown` | brak — `Slider` lub `TextBox` | |
| `DataGridView` | `DataGrid` | |
| `DateTimePicker` | `DatePicker` | `SelectedDate` |
| `MenuStrip` | `Menu` + `MenuItem` | |
| `PasswordChar` | `PasswordBox` | `Password` (bez wiązania — bezpieczeństwo) |

## Style i zasoby

```xml
<Window.Resources>
    <SolidColorBrush x:Key="Akcent" Color="#2ECC71"/>
    <Style TargetType="Button">                          <!-- styl dla wszystkich przycisków -->
        <Setter Property="Background" Value="{StaticResource Akcent}"/>
        <Setter Property="Foreground" Value="White"/>
        <Setter Property="Padding" Value="10,5"/>
        <Style.Triggers>
            <Trigger Property="IsMouseOver" Value="True">
                <Setter Property="Cursor" Value="Hand"/>
            </Trigger>
        </Style.Triggers>
    </Style>
</Window.Resources>
```

Zasoby globalne umieszcza się w `App.xaml`. Kolory: nazwy (`Red`), `#RRGGBB`, `#AARRGGBB` (alfa **na początku**).

## Wiązanie danych (data binding) i MVVM

```xml
<TextBox Text="{Binding Imie, UpdateSourceTrigger=PropertyChanged}"/>
<TextBlock Text="{Binding Powitanie}"/>
<Slider x:Name="suwak" Minimum="0" Maximum="100"/>
<TextBlock Text="{Binding Value, ElementName=suwak, StringFormat={}{0:F0}%}"/>
<ListBox ItemsSource="{Binding Uczniowie}" DisplayMemberPath="Imie"/>
```

```csharp
public class OsobaVM : INotifyPropertyChanged
{
    private string imie = "";
    public string Imie
    {
        get => imie;
        set { imie = value; OnPropertyChanged(); OnPropertyChanged(nameof(Powitanie)); }
    }
    public string Powitanie => $"Cześć, {Imie}!";
    public ObservableCollection<string> Uczniowie { get; } = new();

    public event PropertyChangedEventHandler? PropertyChanged;
    private void OnPropertyChanged([CallerMemberName] string? n = null)
        => PropertyChanged?.Invoke(this, new PropertyChangedEventArgs(n));
}

// w konstruktorze okna
DataContext = new OsobaVM();
```

**MVVM**: **Model** (dane i logika), **View** (XAML), **ViewModel** (właściwości i komendy dla widoku). Widok wiąże się z ViewModelem, code-behind jest prawie pusty, a logikę da się testować bez interfejsu. `INotifyPropertyChanged` powiadamia widok o zmianie właściwości, `ObservableCollection` — o zmianie listy, `ICommand` zastępuje obsługę `Click`.

## WinForms czy WPF

| | WinForms | WPF |
|---|---|---|
| Opis wyglądu | projektant + kod C# (`Designer.cs`) | **XAML** |
| Grafika | rastrowa (GDI+), słabe skalowanie | **wektorowa** (DirectX), skalowalna |
| Układ | pozycje bezwzględne, Anchor/Dock | panele (Grid, StackPanel) |
| Wiązanie danych | podstawowe | rozbudowane, MVVM |
| Style, animacje | ograniczone | style, szablony, wyzwalacze, animacje |
| Próg wejścia | niski | wyższy |
| Platformy | Windows | Windows |

## Na egzaminie

- Wygląd w **XAML**, logika w code-behind `.xaml.cs`.
- `x:Name` — nazwa kontrolki w kodzie; `Click="Metoda"` — zdarzenie.
- Przycisk i Label mają `Content`, TextBox i TextBlock — `Text`.
- `Grid` (wiersze/kolumny, `*`, `Auto`), `StackPanel` (pionowo/poziomo).
- `{Binding Właściwość}` + `INotifyPropertyChanged` + `DataContext`.

## Sprawdź się

1. W jakim pliku opisuje się wygląd okna WPF, a w jakim jego logikę?
2. Jaką właściwością ustawisz napis na przycisku WPF?
3. Zapisz `Grid` z dwiema kolumnami, gdzie pierwsza zajmuje stałe 150 jednostek, a druga resztę miejsca.
4. Do czego służy interfejs `INotifyPropertyChanged`?
5. Jak w XAML wyświetlić w `TextBlock` aktualną wartość suwaka `suwak` bez pisania kodu C#?

**Odpowiedzi:** 1. Wygląd — `MainWindow.xaml`, logika — `MainWindow.xaml.cs` (code-behind). 2. `Content`. 3. `<Grid><Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions></Grid>`. 4. Do powiadamiania widoku o zmianie wartości właściwości — dzięki temu wiązanie danych odświeża interfejs. 5. `Text="{Binding Value, ElementName=suwak}"`.

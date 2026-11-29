**W skrócie:** aplikację okienkową **Windows Forms (WinForms)** tworzy się w **Visual Studio** z szablonu „Aplikacja Windows Forms”. Okno (formularz) projektuje się w **Projektancie** (Designer), przeciągając kontrolki z **Przybornika** (Toolbox), a ich wygląd i nazwy ustawia w oknie **Właściwości** (Properties, `F4`). Każda kontrolka ma **nazwę** (`Name`, używaną w kodzie) i **tekst** (`Text`, widoczny dla użytkownika) — to dwie różne rzeczy. Kod obsługi zdarzeń trafia do pliku `Form1.cs`, a kod wygenerowany przez projektanta — do `Form1.Designer.cs`, którego nie edytuje się ręcznie.

## Tworzenie projektu

1. Visual Studio → **Utwórz nowy projekt** → **Aplikacja Windows Forms** (C#, .NET). (Wersja „.NET Framework” — tylko jeśli arkusz tego wymaga.)
2. Nazwa projektu i lokalizacja — zgodnie z arkuszem egzaminacyjnym.
3. Otwiera się **Projektant formularza** `Form1.cs [Projekt]`.
4. Uruchomienie: **F5** (z debugowaniem) lub **Ctrl+F5**.

## Okna Visual Studio

| Okno | Skrót | Do czego |
|---|---|---|
| **Przybornik (Toolbox)** | `Ctrl+Alt+X` | lista kontrolek do przeciągnięcia na formularz |
| **Właściwości (Properties)** | `F4` | właściwości i **zdarzenia** (ikona błyskawicy) zaznaczonej kontrolki |
| **Eksplorator rozwiązań** | `Ctrl+Alt+L` | pliki projektu |
| **Lista błędów** | `Ctrl+\, E` | błędy i ostrzeżenia kompilacji |
| Przełączenie projekt / kod | `F7` / `Shift+F7` | |

W oknie Właściwości: przycisk **kategorie / alfabetycznie**, pole wyszukiwania, **błyskawica** — lista zdarzeń, **kartka** — powrót do właściwości.

## Struktura plików

```text
Program.cs            — punkt wejścia: Application.Run(new Form1());
Form1.cs              — TWÓJ kod: obsługa zdarzeń, logika (partial class)
Form1.Designer.cs     — kod generowany przez projektanta (InitializeComponent) — nie edytuj ręcznie
Form1.resx            — zasoby formularza (obrazy, teksty)
```

```csharp
// Program.cs
internal static class Program
{
    [STAThread]
    static void Main()
    {
        ApplicationConfiguration.Initialize();
        Application.Run(new Form1());       // uruchomienie głównego okna
    }
}

// Form1.cs
public partial class Form1 : Form
{
    public Form1()
    {
        InitializeComponent();              // tworzy kontrolki z projektanta — NIE usuwać
    }
}
```

`partial class` — klasa formularza jest podzielona na dwa pliki: twój kod i kod projektanta.

## Najważniejsze właściwości kontrolek

| Właściwość | Znaczenie | Przykład w kodzie |
|---|---|---|
| **`(Name)`** | nazwa obiektu w kodzie | `btnOblicz`, `txtImie`, `lblWynik` |
| **`Text`** | tekst widoczny na kontrolce / pasku tytułu formularza | `btnOblicz.Text = "Oblicz";` |
| **`BackColor`** | kolor tła | `btnOblicz.BackColor = Color.SteelBlue;` |
| **`ForeColor`** | kolor tekstu | `lblWynik.ForeColor = Color.White;` |
| `Font` | czcionka, rozmiar, styl | `lblWynik.Font = new Font("Segoe UI", 14, FontStyle.Bold);` |
| `Size`, `Width`, `Height` | rozmiar | `txtImie.Width = 200;` |
| `Location` | położenie (x, y) | |
| `Enabled` | czy aktywna (klikalna) | `btnZapisz.Enabled = false;` |
| `Visible` | czy widoczna | `panelSzczegoly.Visible = true;` |
| `TabIndex` | kolejność przechodzenia klawiszem Tab | |
| `Anchor`, `Dock` | zakotwiczenie przy zmianie rozmiaru okna | `Dock = DockStyle.Fill` |
| `TextAlign` | wyrównanie tekstu | |
| `ReadOnly` | pole tylko do odczytu (TextBox) | |

Właściwości **formularza**: `Text` (tytuł okna), `StartPosition` (`CenterScreen`), `FormBorderStyle` (`FixedSingle` — bez zmiany rozmiaru), `MaximizeBox`, `AcceptButton` (przycisk uruchamiany Enterem), `CancelButton` (Esc), `BackgroundImage`, `Icon`.

### Konwencja nazw — prefiksy

| Kontrolka | Prefiks | Przykład |
|---|---|---|
| Button | `btn` | `btnZatwierdz` |
| TextBox | `txt` / `tb` | `txtNazwisko` |
| Label | `lbl` | `lblKomunikat` |
| CheckBox | `chk` / `cb` | `chkRegulamin` |
| RadioButton | `rb` / `rdb` | `rbKobieta` |
| ComboBox | `cmb` / `cbo` | `cmbKlasa` |
| ListBox | `lst` / `lb` | `lstUczniowie` |
| PictureBox | `pic` / `pb` | `picLogo` |

Na egzaminie arkusz często **podaje nazwy kontrolek** i oczekuje dokładnie takich — sprawdzający patrzy w kod.

## Zmiana nazwy i koloru — w projektancie i w kodzie

W projektancie: zaznacz kontrolkę → `F4` → `(Name)` = `btnOblicz`, `Text` = `Oblicz`, `BackColor` = wybór z palety (zakładki Niestandardowe / Sieć Web / System).

W kodzie:

```csharp
private void Form1_Load(object sender, EventArgs e)
{
    this.Text = "Kalkulator BMI";                    // tytuł okna
    btnOblicz.BackColor = Color.FromArgb(46, 204, 113);
    btnOblicz.ForeColor = Color.White;
    lblWynik.Text = "";
    txtWaga.Focus();
}
```

Kolory: `Color.Red`, `Color.FromArgb(r, g, b)`, `ColorTranslator.FromHtml("#2ECC71")`, `SystemColors.Control` (domyślny szary).

**Zmiana nazwy kontrolki po napisaniu kodu**: najlepiej przez `(Name)` w projektancie albo **Zmień nazwę** (`Ctrl+R, R`) w kodzie — VS poprawi wszystkie odwołania. Ręczna zmiana tylko w `Designer.cs` psuje formularz.

## Dodanie obsługi zdarzenia

- **Dwuklik** na kontrolce w projektancie — tworzy obsługę zdarzenia **domyślnego** (`Click` dla przycisku, `TextChanged` dla pola tekstowego, `Load` dla formularza).
- Inne zdarzenia: Właściwości → **błyskawica** → dwuklik przy nazwie zdarzenia.

```csharp
private void btnOblicz_Click(object sender, EventArgs e)
{
    if (!double.TryParse(txtWaga.Text, out double waga) ||
        !double.TryParse(txtWzrost.Text, out double wzrost) || wzrost <= 0)
    {
        MessageBox.Show("Podaj poprawne liczby.", "Błąd",
                        MessageBoxButtons.OK, MessageBoxIcon.Error);
        return;
    }
    double bmi = waga / Math.Pow(wzrost / 100, 2);
    lblWynik.Text = $"BMI: {bmi:F2}";
}
```

Pułapka: usunięcie metody obsługi z `Form1.cs` przy pozostawionym podpięciu w `Designer.cs` daje błąd kompilacji — trzeba usunąć zdarzenie w oknie Właściwości (lub linię w Designerze).

## Zrzuty ekranu na egzamin

Zrzut okna: `Alt+PrtScn` (aktywne okno) lub `Win+Shift+S` (wycinek). Zapisuje się je w formacie i pod nazwą podaną w arkuszu (np. `aplikacja1.png`) — to część dokumentacji.

## Na egzaminie

- Szablon **Aplikacja Windows Forms**; kontrolki z Przybornika, właściwości pod `F4`.
- `(Name)` — nazwa w kodzie, `Text` — napis widoczny dla użytkownika.
- `BackColor` / `ForeColor` — kolory; `Color.FromArgb(r, g, b)`.
- Dwuklik na kontrolce = obsługa zdarzenia domyślnego.
- Nie edytuj ręcznie `Form1.Designer.cs`; nie usuwaj `InitializeComponent()`.

## Sprawdź się

1. Czym różni się właściwość `Name` od `Text` przycisku?
2. Jak w kodzie ustawić tło przycisku `btnStart` na kolor `#3498DB`?
3. Do czego służy właściwość formularza `AcceptButton`?
4. Gdzie w oknie Właściwości znajdziesz listę zdarzeń kontrolki?
5. Co się stanie, jeśli usuniesz wywołanie `InitializeComponent()` z konstruktora formularza?

**Odpowiedzi:** 1. `Name` to nazwa obiektu w kodzie (np. `btnOblicz`), `Text` — napis widoczny na przycisku. 2. `btnStart.BackColor = ColorTranslator.FromHtml("#3498DB");` (lub `Color.FromArgb(52, 152, 219)`). 3. Wskazuje przycisk, który zostanie „kliknięty” po naciśnięciu Enter. 4. Pod ikoną błyskawicy. 5. Kontrolki nie zostaną utworzone — okno będzie puste, a odwołania do kontrolek dadzą `NullReferenceException`.

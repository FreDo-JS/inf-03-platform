-- generuj: inf04-desktop,inf04-mobile,inf04-web 041
-- =============================================================================
-- 041_teoria_inf04_desktop_inf04_mobile_inf04_web.sql — teoria do podtematów: inf04-desktop, inf04-mobile, inf04-web
--
-- Uruchom po 033_subtopic_notes.sql.
--
-- PLIK GENEROWANY: źródła w scripts/teoria/<dział>/*.md, generator
-- scripts/teoria/generuj.mjs. Poprawiasz treść w pliku .md i generujesz od nowa.
-- Istniejących notatek nie nadpisuje (on conflict do nothing).
--
--   inf04-desktop: inf04-desktop-ide, inf04-desktop-kontrolki, inf04-desktop-okna, inf04-desktop-wpf, inf04-desktop-zdarzenia
--   inf04-mobile: inf04-maui-binding, inf04-maui-layouty, inf04-maui-platformy, inf04-maui-start, inf04-maui-xaml, inf04-maui-zdarzenia, inf04-mob-baza, inf04-mob-dane, inf04-mob-publikacja, inf04-mob-siec
--   inf04-web: inf04-angular-na-egzamin, inf04-async-json, inf04-backend-aspnet, inf04-funkcje-serwisu, inf04-jquery, inf04-logowanie, inf04-react-komponenty, inf04-react-routing, inf04-react-start, inf04-react-zdarzenia, inf04-sesje
-- =============================================================================

do $$
begin
  if to_regclass('public.subtopic_notes') is null then
    raise exception 'Brakuje migracji 033_subtopic_notes.sql — uruchom ją przed 041.';
  end if;
end $$;

insert into subtopic_notes (subtopic_id, content_md)
select n.id, n.tresc
from (values
  ($t0$inf04-desktop-ide$t0$, $t0$**W skrócie:** aplikację okienkową **Windows Forms (WinForms)** tworzy się w **Visual Studio** z szablonu „Aplikacja Windows Forms”. Okno (formularz) projektuje się w **Projektancie** (Designer), przeciągając kontrolki z **Przybornika** (Toolbox), a ich wygląd i nazwy ustawia w oknie **Właściwości** (Properties, `F4`). Każda kontrolka ma **nazwę** (`Name`, używaną w kodzie) i **tekst** (`Text`, widoczny dla użytkownika) — to dwie różne rzeczy. Kod obsługi zdarzeń trafia do pliku `Form1.cs`, a kod wygenerowany przez projektanta — do `Form1.Designer.cs`, którego nie edytuje się ręcznie.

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

**Odpowiedzi:** 1. `Name` to nazwa obiektu w kodzie (np. `btnOblicz`), `Text` — napis widoczny na przycisku. 2. `btnStart.BackColor = ColorTranslator.FromHtml("#3498DB");` (lub `Color.FromArgb(52, 152, 219)`). 3. Wskazuje przycisk, który zostanie „kliknięty” po naciśnięciu Enter. 4. Pod ikoną błyskawicy. 5. Kontrolki nie zostaną utworzone — okno będzie puste, a odwołania do kontrolek dadzą `NullReferenceException`.$t0$),
  ($t0$inf04-desktop-kontrolki$t0$, $t0$**W skrócie:** kontrolki to elementy interfejsu, z których składa się okno: **Label** (tekst), **TextBox** (pole do wpisania), **Button** (przycisk), **CheckBox** (zaznaczenie tak/nie, wiele naraz), **RadioButton** (jeden wybór z grupy), **ComboBox** (lista rozwijana), **ListBox** (lista), **NumericUpDown**, **DateTimePicker**, **PictureBox**, **MenuStrip** (menu), kontenery **GroupBox** i **Panel**. Na egzaminie trzeba umieć je rozmieścić według makiety, nazwać, odczytać wartości w kodzie i zareagować na zdarzenia.

## Przegląd kontrolek WinForms

| Kontrolka | Do czego | Kluczowe właściwości | Domyślne zdarzenie |
|---|---|---|---|
| `Label` | napis, wynik | `Text`, `AutoSize`, `Font` | `Click` |
| `TextBox` | wpisywanie tekstu | `Text`, `Multiline`, `PasswordChar` / `UseSystemPasswordChar`, `MaxLength`, `ReadOnly`, `PlaceholderText` | `TextChanged` |
| `Button` | akcja | `Text`, `Enabled`, `Image` | `Click` |
| `CheckBox` | opcja tak/nie (niezależne) | `Checked`, `CheckState` | `CheckedChanged` |
| `RadioButton` | jedna opcja z grupy | `Checked` | `CheckedChanged` |
| `ComboBox` | wybór z listy | `Items`, `SelectedItem`, `SelectedIndex`, `DropDownStyle` | `SelectedIndexChanged` |
| `ListBox` | lista elementów | `Items`, `SelectedItem(s)`, `SelectionMode` | `SelectedIndexChanged` |
| `CheckedListBox` | lista z polami wyboru | `CheckedItems` | `ItemCheck` |
| `NumericUpDown` | liczba ze strzałkami | `Value`, `Minimum`, `Maximum`, `Increment`, `DecimalPlaces` | `ValueChanged` |
| `TrackBar` | suwak | `Value`, `Minimum`, `Maximum`, `TickFrequency` | `Scroll` / `ValueChanged` |
| `DateTimePicker` | data | `Value`, `Format`, `MinDate` | `ValueChanged` |
| `PictureBox` | obraz | `Image`, `ImageLocation`, `SizeMode` | `Click` |
| `ProgressBar` | postęp | `Value`, `Maximum` | — |
| `DataGridView` | tabela danych | `DataSource`, `Rows`, `Columns` | `CellClick` |
| `GroupBox` / `Panel` | grupowanie kontrolek | `Text` (GroupBox) | — |
| `MenuStrip` | menu główne | elementy `ToolStripMenuItem` | `Click` elementu |
| `StatusStrip` | pasek stanu | `ToolStripStatusLabel` | — |
| `Timer` | zdarzenie co określony czas | `Interval` (ms), `Enabled` | `Tick` |
| `ToolTip` | podpowiedź po najechaniu | — | — |

## TextBox — odczyt i walidacja

```csharp
string imie = txtImie.Text.Trim();
if (string.IsNullOrWhiteSpace(imie))
{
    MessageBox.Show("Podaj imię");
    txtImie.Focus();
    return;
}

if (!int.TryParse(txtWiek.Text, out int wiek) || wiek < 0 || wiek > 120)
{
    MessageBox.Show("Wiek musi być liczbą 0–120");
    return;
}

txtHaslo.UseSystemPasswordChar = true;   // kropki zamiast znaków
txtOpis.Multiline = true;
txtOpis.ScrollBars = ScrollBars.Vertical;
txtWynik.ReadOnly = true;
txtLog.AppendText("Nowa linia" + Environment.NewLine);
```

Zdarzenie `KeyPress` pozwala blokować znaki:

```csharp
private void txtWiek_KeyPress(object sender, KeyPressEventArgs e)
{
    if (!char.IsDigit(e.KeyChar) && !char.IsControl(e.KeyChar))
        e.Handled = true;          // odrzuć znak niebędący cyfrą
}
```

## CheckBox i RadioButton

```csharp
if (chkRegulamin.Checked) { /* zaakceptowano */ }
btnWyslij.Enabled = chkRegulamin.Checked;   // np. w CheckedChanged

string plec = rbKobieta.Checked ? "K" : rbMezczyzna.Checked ? "M" : "nie podano";
```

**RadioButtony** w jednym kontenerze (formularz, `GroupBox`, `Panel`) tworzą **jedną grupę** — zaznaczenie jednego odznacza pozostałe. Dwie niezależne grupy wymagają dwóch kontenerów.

## ComboBox i ListBox

```csharp
// wypełnienie
cmbKlasa.Items.AddRange(new object[] { "1a", "2a", "3a", "4a" });
cmbKlasa.SelectedIndex = 0;                         // zaznacz pierwszy
cmbKlasa.DropDownStyle = ComboBoxStyle.DropDownList;// tylko wybór, bez wpisywania

// odczyt
string? klasa = cmbKlasa.SelectedItem?.ToString();
int indeks = cmbKlasa.SelectedIndex;                // -1 gdy nic nie wybrano

// ListBox
lstZakupy.Items.Add(txtProdukt.Text);
lstZakupy.Items.Remove(lstZakupy.SelectedItem);
lstZakupy.Items.RemoveAt(0);
lstZakupy.Items.Clear();
int ile = lstZakupy.Items.Count;
foreach (var el in lstZakupy.Items) { }

// wiązanie z listą obiektów
lstUczniowie.DataSource = uczniowie;                // List<Uczen>
lstUczniowie.DisplayMember = "PelneImie";           // co wyświetlać
var wybrany = (Uczen?)lstUczniowie.SelectedItem;
```

## NumericUpDown, TrackBar, DateTimePicker

```csharp
numIlosc.Minimum = 1; numIlosc.Maximum = 10;
int ilosc = (int)numIlosc.Value;          // Value jest typu decimal

trkGlosnosc.Minimum = 0; trkGlosnosc.Maximum = 100;
lblGlosnosc.Text = trkGlosnosc.Value + "%";

DateTime data = dtpUrodziny.Value.Date;
dtpUrodziny.MaxDate = DateTime.Today;
```

## PictureBox

```csharp
picZdjecie.Image = Image.FromFile("obrazy/kot.jpg");
picZdjecie.SizeMode = PictureBoxSizeMode.Zoom;   // dopasowanie z zachowaniem proporcji
picZdjecie.Image = Properties.Resources.Logo;     // z zasobów projektu
```

Tryby `SizeMode`: `Normal`, `StretchImage` (rozciąga), `Zoom` (proporcjonalnie), `CenterImage`, `AutoSize`.

## Menu (MenuStrip) i menu kontekstowe

W projektancie: przeciągnij `MenuStrip`, wpisz pozycje („Plik”, pod nią „Nowy”, „Zapisz”, „Zakończ”). `&` przed literą tworzy skrót z Alt (`&Plik`). Właściwość `ShortcutKeys` — skrót klawiszowy (`Ctrl+S`). `ContextMenuStrip` przypisany do kontrolki — menu pod prawym przyciskiem myszy.

```csharp
private void zakonczToolStripMenuItem_Click(object sender, EventArgs e) => Close();
```

## Timer

```csharp
private int sekundy = 0;
private void Form1_Load(object sender, EventArgs e)
{
    timer1.Interval = 1000;    // ms
    timer1.Start();
}
private void timer1_Tick(object sender, EventArgs e)
{
    sekundy++;
    lblCzas.Text = TimeSpan.FromSeconds(sekundy).ToString(@"mm\:ss");
}
```

## Tworzenie kontrolek w kodzie

```csharp
for (int i = 1; i <= 5; i++)
{
    var b = new Button
    {
        Text = i.ToString(),
        Location = new Point(10 + (i - 1) * 50, 10),
        Size = new Size(45, 30)
    };
    b.Click += (s, e) => MessageBox.Show("Kliknięto " + ((Button)s!).Text);
    Controls.Add(b);           // dodanie do formularza
}
```

## Układ okna

- `Anchor` — kontrolka trzyma się wskazanych krawędzi przy zmianie rozmiaru okna,
- `Dock` — dosuwa kontrolkę do krawędzi lub wypełnia (`Fill`),
- `TableLayoutPanel` / `FlowLayoutPanel` — automatyczne rozmieszczenie w siatce / w rzędzie,
- Format → Wyrównaj / Ujednolić rozmiar — narzędzia projektanta,
- `TabIndex` — sensowna kolejność Tab (Widok → Kolejność tabulacji).

## Na egzaminie

- CheckBox — wiele niezależnych opcji, RadioButton — jedna z grupy (grupa = kontener).
- `Checked`, `SelectedItem`/`SelectedIndex`, `Value`, `Text` — główne właściwości do odczytu.
- `NumericUpDown.Value` jest `decimal` — rzutuj na `int`.
- `ListBox.Items.Add / Remove / Clear`, `ComboBox.SelectedIndex = -1` gdy brak wyboru.
- Dane z pól zawsze waliduj (`TryParse`, `IsNullOrWhiteSpace`) przed użyciem.

## Sprawdź się

1. Jaką kontrolkę wybierzesz do wyboru płci (jedna z kilku opcji), a jaką do akceptacji regulaminu?
2. Jak sprawić, by w ComboBox nie dało się wpisać własnego tekstu?
3. Jak odczytać liczbę całkowitą z `NumericUpDown` o nazwie `numSztuki`?
4. Dwie grupy RadioButtonów (płeć i klasa) na jednym formularzu wzajemnie się odznaczają. Jak to naprawić?
5. Co zwraca `cmbKlasa.SelectedIndex`, gdy użytkownik nic nie wybrał?

**Odpowiedzi:** 1. RadioButton (w grupie) dla płci, CheckBox dla regulaminu. 2. Ustawić `DropDownStyle = ComboBoxStyle.DropDownList`. 3. `int n = (int)numSztuki.Value;`. 4. Umieścić każdą grupę w osobnym kontenerze (`GroupBox` lub `Panel`). 5. `-1`.$t0$),
  ($t0$inf04-desktop-okna$t0$, $t0$**W skrócie:** okno **modalne** blokuje okno nadrzędne, dopóki użytkownik go nie zamknie — kod czeka na wynik (`ShowDialog()` zwraca `DialogResult`). Okno **niemodalne** działa równolegle z resztą aplikacji (`Show()` wraca od razu). Modalne stosuje się do pytań, potwierdzeń, formularzy, które trzeba wypełnić przed dalszą pracą; niemodalne — do okien pomocniczych (podgląd, narzędzia, wyszukiwanie). Najprostsze okno modalne to **`MessageBox.Show`**, a gotowe dialogi systemowe to m.in. `OpenFileDialog`, `SaveFileDialog`, `ColorDialog`, `FontDialog`.

## Modalne a niemodalne

| | Modalne — `ShowDialog()` | Niemodalne — `Show()` |
|---|---|---|
| Okno nadrzędne | **zablokowane** | aktywne |
| Kod po wywołaniu | **czeka** na zamknięcie okna | wykonuje się od razu |
| Wynik | `DialogResult` (OK, Cancel, Yes, No…) | brak — komunikacja przez zdarzenia/właściwości |
| Przykłady | potwierdzenie usunięcia, logowanie, okno „Dodaj ucznia”, „Zapisz jako” | „Znajdź i zamień”, paleta narzędzi, podgląd wydruku, drugi dokument |
| WPF | `ShowDialog()` (zwraca `bool?`) | `Show()` |

## MessageBox

```csharp
MessageBox.Show("Zapisano dane.");                         // samo OK

MessageBox.Show("Nie podano nazwiska.", "Błąd",
                MessageBoxButtons.OK, MessageBoxIcon.Error);

DialogResult odp = MessageBox.Show("Czy na pewno usunąć rekord?", "Potwierdzenie",
                                   MessageBoxButtons.YesNo, MessageBoxIcon.Question);
if (odp == DialogResult.Yes)
{
    // usuwanie
}
```

| `MessageBoxButtons` | Przyciski |
|---|---|
| `OK` | OK |
| `OKCancel` | OK, Anuluj |
| `YesNo` | Tak, Nie |
| `YesNoCancel` | Tak, Nie, Anuluj |
| `RetryCancel` | Ponów, Anuluj |
| `AbortRetryIgnore` | Przerwij, Ponów, Ignoruj |

Ikony `MessageBoxIcon`: `Information`, `Warning`, `Error`, `Question`, `None`.

Potwierdzenie zamknięcia aplikacji:

```csharp
private void Form1_FormClosing(object sender, FormClosingEventArgs e)
{
    if (MessageBox.Show("Zamknąć program?", "Wyjście",
        MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.No)
    {
        e.Cancel = true;          // anuluje zamknięcie
    }
}
```

## Własne okno modalne — przekazywanie danych

Dodaj nowy formularz: Projekt → **Dodaj formularz (Windows Forms)** → `FormUczen`.

```csharp
// FormUczen.cs — okno dialogowe
public partial class FormUczen : Form
{
    public string Imie => txtImie.Text.Trim();       // dane na zewnątrz
    public string Klasa => cmbKlasa.Text;

    public FormUczen(string? imie = null)            // dane do środka
    {
        InitializeComponent();
        if (imie != null) txtImie.Text = imie;
        AcceptButton = btnOk;                        // Enter = OK
        CancelButton = btnAnuluj;                    // Esc = Anuluj
        btnAnuluj.DialogResult = DialogResult.Cancel;
        StartPosition = FormStartPosition.CenterParent;
        FormBorderStyle = FormBorderStyle.FixedDialog;
        MaximizeBox = MinimizeBox = false;
    }

    private void btnOk_Click(object sender, EventArgs e)
    {
        if (Imie.Length == 0)
        {
            MessageBox.Show("Podaj imię.");
            return;                                  // okno zostaje otwarte
        }
        DialogResult = DialogResult.OK;              // ustawienie wyniku ZAMYKA okno modalne
    }
}

// Form1.cs — okno główne
private void btnDodaj_Click(object sender, EventArgs e)
{
    using var okno = new FormUczen();                // using — zwolnienie zasobów okna
    if (okno.ShowDialog(this) == DialogResult.OK)    // kod czeka tutaj
    {
        lstUczniowie.Items.Add($"{okno.Imie} ({okno.Klasa})");
    }
}
```

Zasady:
- przypisanie `DialogResult` w oknie wywołanym przez `ShowDialog` **zamyka** je i zwraca tę wartość,
- właściwość przycisku `DialogResult` (np. `Cancel`) zamyka okno bez pisania kodu,
- okno modalne po zamknięciu **nie jest niszczone** automatycznie — stąd `using` (lub `Dispose()`),
- dane przekazuje się **konstruktorem lub właściwościami**, a odbiera właściwościami publicznymi.

## Okno niemodalne

```csharp
private FormPodglad? podglad;

private void btnPodglad_Click(object sender, EventArgs e)
{
    if (podglad == null || podglad.IsDisposed)
    {
        podglad = new FormPodglad();
        podglad.Owner = this;                 // zawsze nad oknem głównym, zamknie się razem z nim
        podglad.FormClosed += (s, a) => podglad = null;
        podglad.Show();                       // nie blokuje — kod idzie dalej
    }
    else
    {
        podglad.Activate();                   // już otwarte — przenieś na wierzch
    }
}

// aktualizacja niemodalnego okna z głównego
private void txtTresc_TextChanged(object sender, EventArgs e)
{
    podglad?.UstawTekst(txtTresc.Text);
}
```

Okno niemodalne zamknięte przyciskiem X jest **niszczone** (`IsDisposed == true`) — ponowne `Show()` na nim zgłosi wyjątek, stąd sprawdzanie.

Komunikacja z okna niemodalnego do głównego — **zdarzenie**:

```csharp
public partial class FormSzukaj : Form
{
    public event Action<string>? Szukaj;
    private void btnZnajdz_Click(object sender, EventArgs e) => Szukaj?.Invoke(txtFraza.Text);
}

var s = new FormSzukaj();
s.Szukaj += fraza => ZaznaczWTekscie(fraza);
s.Show(this);
```

## Gotowe okna dialogowe

| Klasa | Do czego | Wynik |
|---|---|---|
| `OpenFileDialog` | wybór pliku do otwarcia | `FileName`, `FileNames` |
| `SaveFileDialog` | ścieżka do zapisu | `FileName` |
| `FolderBrowserDialog` | wybór katalogu | `SelectedPath` |
| `ColorDialog` | wybór koloru | `Color` |
| `FontDialog` | wybór czcionki | `Font` |
| `PrintDialog` | ustawienia drukowania | |

```csharp
using var ofd = new OpenFileDialog
{
    Title = "Wybierz plik z danymi",
    Filter = "Pliki tekstowe (*.txt)|*.txt|Pliki CSV (*.csv)|*.csv|Wszystkie pliki (*.*)|*.*",
    InitialDirectory = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments)
};
if (ofd.ShowDialog() == DialogResult.OK)
{
    txtTresc.Text = File.ReadAllText(ofd.FileName);
}

using var cd = new ColorDialog();
if (cd.ShowDialog() == DialogResult.OK)
    BackColor = cd.Color;
```

Filtr ma postać par `opis|wzorzec`, oddzielonych znakiem `|`.

## Okna w WPF

```csharp
var okno = new OknoUcznia { Owner = this };
bool? wynik = okno.ShowDialog();          // modalne: true / false / null
if (wynik == true) { /* ... */ }

// w oknie dialogowym
private void Ok_Click(object sender, RoutedEventArgs e) => DialogResult = true;

new OknoPomocy().Show();                  // niemodalne
MessageBox.Show("Treść", "Tytuł", MessageBoxButton.YesNo, MessageBoxImage.Question);
```

W .NET MAUI odpowiednikami są `DisplayAlert`, `DisplayActionSheet`, `DisplayPromptAsync` i strony modalne (`Navigation.PushModalAsync`).

## Na egzaminie

- `ShowDialog()` — modalne, blokuje rodzica, zwraca `DialogResult`.
- `Show()` — niemodalne, nie blokuje.
- `MessageBox.Show(tekst, tytuł, przyciski, ikona)`; porównanie z `DialogResult.Yes`.
- Ustawienie `DialogResult` w oknie modalnym zamyka je.
- `OpenFileDialog` / `SaveFileDialog` + `Filter`.

## Sprawdź się

1. Czym różni się okno modalne od niemodalnego? Podaj przykład zastosowania każdego.
2. Napisz kod pytający użytkownika „Usunąć plik?” z przyciskami Tak/Nie i ikoną pytajnika.
3. Jak w oknie dialogowym `FormLogin` sprawić, by po poprawnym zalogowaniu okno się zamknęło, a okno główne dostało informację o sukcesie?
4. Dlaczego przed ponownym `Show()` okna niemodalnego warto sprawdzić `IsDisposed`?
5. Jak ograniczyć `OpenFileDialog` do plików `.csv`?

**Odpowiedzi:** 1. Modalne blokuje okno nadrzędne do czasu zamknięcia (np. potwierdzenie usunięcia, logowanie); niemodalne działa równolegle (np. okno wyszukiwania, podgląd). 2. `if (MessageBox.Show("Usunąć plik?", "Pytanie", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes) { ... }`. 3. Ustawić `DialogResult = DialogResult.OK;` w obsłudze przycisku, a w oknie głównym sprawdzić `if (login.ShowDialog() == DialogResult.OK)`. 4. Bo zamknięte okno niemodalne zostaje zniszczone i ponowne wywołanie `Show()` zgłosi wyjątek — trzeba utworzyć nowy obiekt. 5. `Filter = "Pliki CSV (*.csv)|*.csv"`.$t0$),
  ($t0$inf04-desktop-wpf$t0$, $t0$**W skrócie:** **WPF** (Windows Presentation Foundation) to nowsza od WinForms technologia aplikacji okienkowych dla Windows. Wygląd okna opisuje się **deklaratywnie** w języku **XAML** (odmiana XML), a logikę — w C# w pliku **code-behind** (`MainWindow.xaml.cs`). WPF rysuje interfejs wektorowo (skaluje się bez rozmycia), ma rozbudowane **układy (Grid, StackPanel, DockPanel)**, **style**, **szablony**, **wiązanie danych (data binding)** i naturalnie wspiera wzorzec **MVVM**. Ten sam XAML (z innym zestawem kontrolek) stosuje **.NET MAUI** — znajomość WPF ułatwia aplikacje mobilne.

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

**Odpowiedzi:** 1. Wygląd — `MainWindow.xaml`, logika — `MainWindow.xaml.cs` (code-behind). 2. `Content`. 3. `<Grid><Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions></Grid>`. 4. Do powiadamiania widoku o zmianie wartości właściwości — dzięki temu wiązanie danych odświeża interfejs. 5. `Text="{Binding Value, ElementName=suwak}"`.$t0$),
  ($t0$inf04-desktop-zdarzenia$t0$, $t0$**W skrócie:** aplikacja okienkowa jest **sterowana zdarzeniami**: system zgłasza zdarzenie (kliknięcie, naciśnięcie klawisza, zmiana tekstu, uzyskanie fokusu), a program wykonuje podpiętą **procedurę obsługi (event handler)**. W WinForms procedura ma postać `void nazwa(object sender, EventArgs e)` — `sender` to kontrolka, która zgłosiła zdarzenie, `e` niesie szczegóły (np. który klawisz, gdzie kliknięto). Najważniejsze zdarzenia: **Click**, **DoubleClick**, **MouseEnter/MouseLeave**, **MouseMove**, **KeyDown/KeyUp/KeyPress**, **Enter/Leave** (fokus — odpowiedniki *focus* i *blur*), **TextChanged**, **Load**, **FormClosing**.

## Mechanizm zdarzeń w C#

```csharp
// podpięcie w Designer.cs (robi to projektant)
this.btnOblicz.Click += new System.EventHandler(this.btnOblicz_Click);

// procedura w Form1.cs
private void btnOblicz_Click(object sender, EventArgs e)
{
    // ...
}

// ręczne podpięcie w kodzie, także lambdą
btnReset.Click += (s, e) => txtWynik.Clear();
btnReset.Click -= BtnReset_Click;     // odpięcie
```

Zdarzenie to realizacja wzorca **Obserwator**: wiele procedur może subskrybować to samo zdarzenie, a jedna procedura może obsługiwać zdarzenia wielu kontrolek.

### Jedna procedura dla wielu kontrolek — parametr sender

```csharp
// przyciski cyfr kalkulatora: wszystkie mają podpiętą tę samą metodę
private void Cyfra_Click(object sender, EventArgs e)
{
    var przycisk = (Button)sender;            // która kontrolka zgłosiła zdarzenie
    txtWyswietlacz.Text += przycisk.Text;
}
```

## Zdarzenia myszy

| Zdarzenie | Kiedy | Dane w `e` |
|---|---|---|
| `Click` | kliknięcie (także Enter/spacja na przycisku) | `EventArgs` |
| `DoubleClick` | dwuklik | `EventArgs` |
| `MouseClick` | kliknięcie myszą | `MouseEventArgs`: `Button`, `X`, `Y`, `Location` |
| `MouseDown` / `MouseUp` | naciśnięcie / zwolnienie przycisku myszy | `MouseEventArgs` |
| `MouseMove` | ruch kursora nad kontrolką | `MouseEventArgs` |
| `MouseEnter` | kursor wjechał na kontrolkę (najechanie, *hover*) | `EventArgs` |
| `MouseLeave` | kursor opuścił kontrolkę | `EventArgs` |
| `MouseWheel` | kółko myszy | `Delta` |

```csharp
private void btnStart_MouseEnter(object sender, EventArgs e)
{
    btnStart.BackColor = Color.Orange;        // efekt najechania
}
private void btnStart_MouseLeave(object sender, EventArgs e)
{
    btnStart.BackColor = SystemColors.Control;
}

private void panelRysunek_MouseClick(object sender, MouseEventArgs e)
{
    if (e.Button == MouseButtons.Right)
        lblPozycja.Text = $"Prawy przycisk: {e.X}, {e.Y}";
}

private void Form1_MouseMove(object sender, MouseEventArgs e)
{
    Text = $"x = {e.X}, y = {e.Y}";
}
```

Kolejność przy kliknięciu: `MouseDown` → `Click` → `MouseClick` → `MouseUp`.

## Zdarzenia klawiatury

| Zdarzenie | Kiedy | Dane |
|---|---|---|
| `KeyDown` | naciśnięcie dowolnego klawisza (także strzałek, F1, Shift) | `KeyEventArgs`: `KeyCode`, `Control`, `Shift`, `Alt`, `Handled`, `SuppressKeyPress` |
| `KeyPress` | wpisanie **znaku** (litery, cyfry, spacji, Enter, Backspace) | `KeyPressEventArgs`: `KeyChar`, `Handled` |
| `KeyUp` | zwolnienie klawisza | `KeyEventArgs` |

Kolejność: **KeyDown → KeyPress → KeyUp**.

```csharp
// tylko cyfry i Backspace w polu
private void txtPesel_KeyPress(object sender, KeyPressEventArgs e)
{
    if (!char.IsDigit(e.KeyChar) && e.KeyChar != (char)Keys.Back)
        e.Handled = true;             // znak nie trafi do pola
}

// Enter w polu uruchamia wyszukiwanie
private void txtSzukaj_KeyDown(object sender, KeyEventArgs e)
{
    if (e.KeyCode == Keys.Enter)
    {
        Szukaj();
        e.SuppressKeyPress = true;    // bez systemowego „dźwięku”
    }
}

// skrót Ctrl+S na całym formularzu
private void Form1_KeyDown(object sender, KeyEventArgs e)
{
    if (e.Control && e.KeyCode == Keys.S) Zapisz();
}
// w konstruktorze: KeyPreview = true;  — formularz dostaje klawisze przed kontrolkami

// licznik znaków po każdym zwolnieniu klawisza
private void txtOpis_KeyUp(object sender, KeyEventArgs e)
{
    lblLicznik.Text = $"{txtOpis.Text.Length}/200";
}
```

## Fokus — Enter i Leave (focus i blur)

Fokus ma kontrolka, która przyjmuje dane z klawiatury. W WinForms:

| Ogólna nazwa | WinForms | WPF / MAUI | JavaScript |
|---|---|---|---|
| uzyskanie fokusu (**focus**) | `Enter` (lub `GotFocus`) | `GotFocus` / `Focused` | `focus` |
| utrata fokusu (**blur**) | `Leave` (lub `LostFocus`) | `LostFocus` / `Unfocused` | `blur` |
| walidacja przy opuszczaniu | `Validating` / `Validated` | — | `change` |

```csharp
private void txtEmail_Enter(object sender, EventArgs e)
{
    txtEmail.BackColor = Color.LightYellow;     // podświetl aktywne pole
}

private void txtEmail_Leave(object sender, EventArgs e)
{
    txtEmail.BackColor = SystemColors.Window;
    lblBladEmail.Text = txtEmail.Text.Contains('@') ? "" : "Niepoprawny e-mail";
}

private void txtWiek_Validating(object sender, System.ComponentModel.CancelEventArgs e)
{
    if (!int.TryParse(txtWiek.Text, out _))
    {
        errorProvider1.SetError(txtWiek, "Podaj liczbę");
        e.Cancel = true;            // nie pozwól opuścić pola
    }
    else errorProvider1.SetError(txtWiek, "");
}
```

Programowe ustawienie fokusu: `txtImie.Focus();` (np. w `Form1_Shown` lub po błędzie walidacji).

## Inne ważne zdarzenia

| Zdarzenie | Kontrolka | Kiedy |
|---|---|---|
| `Load` | Form | przed pierwszym wyświetleniem — inicjalizacja |
| `Shown` | Form | po pierwszym wyświetleniu |
| `FormClosing` | Form | przed zamknięciem — można anulować (`e.Cancel`) |
| `Resize` | Form | zmiana rozmiaru |
| `TextChanged` | TextBox, Label | każda zmiana tekstu |
| `CheckedChanged` | CheckBox, RadioButton | zmiana zaznaczenia |
| `SelectedIndexChanged` | ComboBox, ListBox | zmiana wyboru |
| `ValueChanged` | NumericUpDown, TrackBar, DateTimePicker | zmiana wartości |
| `Tick` | Timer | co `Interval` ms |

Przy `RadioButton.CheckedChanged` zdarzenie zgłaszają **oba** przyciski — ten zaznaczany i odznaczany; sprawdzaj `if (rb.Checked)`.

## Zdarzenia w innych technologiach

```xml
<!-- WPF -->
<Button Content="OK" Click="Ok_Click" MouseEnter="Ok_MouseEnter"/>
<TextBox KeyUp="Pole_KeyUp" LostFocus="Pole_LostFocus"/>
```

```javascript
// JavaScript / React
input.addEventListener("keyup", e => licznik.textContent = e.target.value.length);
input.addEventListener("blur", () => waliduj());
// React: onClick, onKeyUp, onFocus, onBlur, onChange
```

## Dobre praktyki

- Procedury zdarzeń krótkie — logikę wydziel do metod.
- Nie wykonuj długich operacji w wątku interfejsu (okno „zamarza”) — użyj `async`/`await`.
- Odpinaj zdarzenia (`-=`) od obiektów żyjących dłużej niż okno — inaczej wyciek pamięci.
- Unikaj pętli zdarzeń: zmiana `Text` w `TextChanged` tego samego pola wywoła zdarzenie ponownie.

## Na egzaminie

- Procedura: `private void kontrolka_Zdarzenie(object sender, EventArgs e)`.
- `sender` — kontrolka, która zgłosiła zdarzenie; rzutuj: `(Button)sender`.
- Klawiatura: `KeyDown` → `KeyPress` → `KeyUp`; `e.Handled = true` blokuje znak.
- Fokus: `Enter` / `Leave` w WinForms (focus / blur).
- Mysz: `Click`, `MouseEnter`, `MouseLeave`, `MouseMove` (`e.X`, `e.Y`).

## Sprawdź się

1. W jakiej kolejności zgłaszane są zdarzenia `KeyUp`, `KeyDown`, `KeyPress`?
2. Jak jedną metodą obsłużyć kliknięcie dziesięciu przycisków z cyframi?
3. Które zdarzenie WinForms odpowiada zdarzeniu `blur` z JavaScriptu?
4. Jak zablokować wpisywanie liter w polu tekstowym?
5. Jak sprawić, by przycisk zmieniał kolor po najechaniu kursorem i wracał do poprzedniego po zjechaniu?

**Odpowiedzi:** 1. `KeyDown`, `KeyPress`, `KeyUp`. 2. Podpiąć tę samą metodę do zdarzenia `Click` każdego przycisku i odczytać `((Button)sender).Text`. 3. `Leave` (lub `LostFocus`). 4. W `KeyPress` ustawić `e.Handled = true`, gdy `!char.IsDigit(e.KeyChar)` i znak nie jest sterujący. 5. Ustawić `BackColor` w zdarzeniu `MouseEnter` i przywrócić go w `MouseLeave`.$t0$),
  ($t0$inf04-maui-binding$t0$, $t0$**W skrócie:** **data binding (wiązanie danych)** łączy właściwość kontrolki (**cel**, np. `Label.Text`) z właściwością obiektu (**źródło**, np. `Osoba.Imie`), dzięki czemu zmiana jednej automatycznie aktualizuje drugą — bez ręcznego `lbl.Text = ...` w kodzie. Źródłem jest zwykle obiekt ustawiony jako **`BindingContext`** strony. Żeby interfejs odświeżał się po zmianie danych, klasa źródła implementuje **`INotifyPropertyChanged`**, a listy używają **`ObservableCollection`**. Na wiązaniu opiera się wzorzec **MVVM** (Model–View–ViewModel).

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

**Odpowiedzi:** 1. Ustawić `BindingContext = osoba;` (na stronie lub etykiecie) — `Imie` musi być publiczną właściwością. 2. Klasa nie implementuje `INotifyPropertyChanged` albo setter nie zgłasza `PropertyChanged`. 3. `TwoWay` — wpisany tekst trafia do właściwości źródła, a zmiana źródła aktualizuje pole. 4. Bo `ObservableCollection` powiadamia widok o dodaniu i usunięciu elementów, a `List` nie. 5. `Text="{Binding Source={x:Reference sld}, Path=Value}"`.$t0$),
  ($t0$inf04-maui-layouty$t0$, $t0$**W skrócie:** **layout (układ)** to kontener, który rozmieszcza widoki dzieci. W .NET MAUI układy **liniowe** to **`StackLayout`** oraz szybsze **`VerticalStackLayout`** i **`HorizontalStackLayout`** — elementy jeden pod drugim lub obok siebie (odpowiednik `LinearLayout` z Androida). Układy **względne / siatkowe** to **`Grid`** (wiersze i kolumny, najbardziej uniwersalny), **`AbsoluteLayout`** (pozycje i proporcje względem rodzica) oraz **`FlexLayout`** (zawijanie jak CSS Flexbox). `RelativeLayout` z Xamarin.Forms w MAUI jest przestarzały — zastępuje go `Grid`. Dobry układ działa na ekranach różnej wielkości i w obu orientacjach.

## Układy liniowe

```xml
<VerticalStackLayout Padding="20" Spacing="10">
    <Label Text="Logowanie" FontSize="24"/>
    <Entry Placeholder="Login"/>
    <Entry Placeholder="Hasło" IsPassword="True"/>
    <HorizontalStackLayout Spacing="10" HorizontalOptions="End">
        <Button Text="Anuluj"/>
        <Button Text="Zaloguj"/>
    </HorizontalStackLayout>
</VerticalStackLayout>
```

| Układ | Kierunek | Uwagi |
|---|---|---|
| `VerticalStackLayout` | pionowo | zalecany, wydajny |
| `HorizontalStackLayout` | poziomo | zalecany |
| `StackLayout` | `Orientation="Vertical"` / `"Horizontal"` | ogólny, wolniejszy, zgodność z Xamarin |

- `Spacing` — odstęp między dziećmi,
- `Padding` — odstęp wewnętrzny kontenera, `Margin` — zewnętrzny odstęp elementu (`"10"`, `"10,5"`, `"lewo,góra,prawo,dół"`),
- stos **nie przewija** zawartości — długi formularz opakowuje się w `ScrollView`,
- w stosie pionowym elementy dostają tyle wysokości, ile potrzebują; „rozciągnięcie” na resztę ekranu wymaga `Grid`.

## Grid — siatka

```xml
<Grid RowDefinitions="Auto, *, 60"
      ColumnDefinitions="*, 2*"
      RowSpacing="10" ColumnSpacing="10" Padding="15">

    <Label Text="Nagłówek" Grid.Row="0" Grid.ColumnSpan="2"
           FontSize="22" HorizontalOptions="Center"/>

    <CollectionView Grid.Row="1" Grid.Column="0" x:Name="lista"/>
    <Image Grid.Row="1" Grid.Column="1" Source="podglad.png" Aspect="AspectFit"/>

    <Button Grid.Row="2" Grid.Column="0" Grid.ColumnSpan="2" Text="Zapisz"/>
</Grid>
```

| Rozmiar wiersza/kolumny | Znaczenie |
|---|---|
| `Auto` | dopasowanie do zawartości |
| `*` | proporcjonalny udział w pozostałym miejscu |
| `2*` | dwa razy więcej niż `*` |
| liczba (np. `60`) | stały rozmiar w jednostkach niezależnych od urządzenia |

Umieszczenie elementu: `Grid.Row`, `Grid.Column` (domyślnie 0), rozciągnięcie: `Grid.RowSpan`, `Grid.ColumnSpan`. Kilka elementów w tej samej komórce nakłada się (ostatni na wierzchu) — tak robi się np. napis na obrazku.

Klasyczny przykład — kalkulator 4×5:

```xml
<Grid RowDefinitions="2*,*,*,*,*" ColumnDefinitions="*,*,*,*" Padding="10" RowSpacing="5" ColumnSpacing="5">
    <Label x:Name="lblEkran" Grid.ColumnSpan="4" FontSize="40"
           HorizontalTextAlignment="End" VerticalTextAlignment="End"/>
    <Button Text="7" Grid.Row="1" Grid.Column="0" Clicked="Cyfra"/>
    <Button Text="8" Grid.Row="1" Grid.Column="1" Clicked="Cyfra"/>
    <!-- ... -->
</Grid>
```

## AbsoluteLayout — pozycje i proporcje

```xml
<AbsoluteLayout>
    <!-- LayoutBounds = x, y, szerokość, wysokość; LayoutFlags określa, które są proporcjonalne (0–1) -->
    <BoxView Color="LightBlue"
             AbsoluteLayout.LayoutBounds="0,0,1,0.3"
             AbsoluteLayout.LayoutFlags="All"/>                 <!-- górne 30% ekranu -->
    <Button Text="+"
            AbsoluteLayout.LayoutBounds="0.95,0.95,60,60"
            AbsoluteLayout.LayoutFlags="PositionProportional"/> <!-- pływający przycisk w rogu -->
</AbsoluteLayout>
```

Wartości proporcjonalne pozwalają układać elementy **względem rozmiaru rodzica** — to w MAUI zastępuje dawny `RelativeLayout`.

## FlexLayout — zawijanie

```xml
<FlexLayout Wrap="Wrap" JustifyContent="SpaceAround" AlignItems="Center" Direction="Row">
    <Border WidthRequest="150" HeightRequest="150"><Label Text="Kafelek 1"/></Border>
    <Border WidthRequest="150" HeightRequest="150"><Label Text="Kafelek 2"/></Border>
    <Border WidthRequest="150" HeightRequest="150"><Label Text="Kafelek 3"/></Border>
</FlexLayout>
```

Właściwości jak w CSS Flexbox: `Direction` (`Row`, `Column`), `Wrap`, `JustifyContent` (`Start`, `Center`, `SpaceBetween`, `SpaceAround`, `SpaceEvenly`), `AlignItems`. Dobry do galerii i kafelków, które mają się przelewać przy obrocie ekranu.

![Rysunek: układy VerticalStackLayout, Grid, AbsoluteLayout i FlexLayout na telefonie ustawionym pionowo i poziomo](#wizualizacja-uklady-maui)

## Inne kontenery

| Kontener | Rola |
|---|---|
| `ScrollView` | przewijanie zawartości (jedno dziecko, zwykle stos) |
| `Border` | ramka, zaokrąglenie (`StrokeShape="RoundRectangle 10"`), cień |
| `Frame` | starsza ramka z cieniem (zastępowana przez `Border`) |
| `ContentView` | własny komponent wielokrotnego użytku |
| `CollectionView` | przewijana lista danych z szablonem elementu (`ItemsLayout` — lista lub siatka) |

## Wyrównanie

- `HorizontalOptions` / `VerticalOptions`: `Start`, `Center`, `End`, `Fill` — położenie elementu w przydzielonym miejscu,
- `HorizontalTextAlignment` / `VerticalTextAlignment` — wyrównanie **tekstu** wewnątrz `Label`/`Entry`.

## Układ responsywny i orientacja

```xml
<Grid ColumnDefinitions="{OnIdiom Phone='*', Tablet='*,*', Desktop='*,*,*'}"/>
<Label FontSize="{OnIdiom Phone=16, Tablet=22}"/>
```

```csharp
protected override void OnSizeAllocated(double width, double height)
{
    base.OnSizeAllocated(width, height);
    bool poziomo = width > height;
    // np. przełączenie Grid z jednej kolumny na dwie
}
```

Zasady na urządzenia mobilne:
- **unikaj stałych rozmiarów** w pikselach dla całych ekranów — `*` i `Auto`,
- elementy dotykowe min. ok. **44–48** jednostek wysokości,
- uwzględnij **bezpieczny obszar** (wycięcia ekranu) — `ios:Page.UseSafeArea`,
- formularze w `ScrollView`, by klawiatura nie zasłaniała pól.

## Wydajność

- Nie zagnieżdżaj wielu `StackLayout` — jedna `Grid` jest szybsza niż kilka zagnieżdżonych stosów.
- `VerticalStackLayout` / `HorizontalStackLayout` są wydajniejsze niż `StackLayout`.
- Do długich list — `CollectionView` (wirtualizacja), nie stos z setkami elementów.

## Na egzaminie

- Liniowy: `VerticalStackLayout`, `HorizontalStackLayout`, `StackLayout` z `Orientation`.
- Siatka: `Grid` z `RowDefinitions`/`ColumnDefinitions` (`Auto`, `*`, liczba), `Grid.Row`, `Grid.Column`, `Grid.ColumnSpan`.
- Względny/proporcjonalny: `AbsoluteLayout` z `LayoutFlags`; `RelativeLayout` — przestarzały.
- `Padding` — wewnątrz, `Margin` — na zewnątrz, `Spacing` — między dziećmi.
- Długa zawartość — `ScrollView`.

## Sprawdź się

1. Jaki układ wybierzesz do ułożenia etykiety, pola i przycisku jeden pod drugim?
2. Zapisz `Grid` z trzema wierszami: nagłówek dopasowany do treści, środek wypełniający resztę, stopka o wysokości 50.
3. Jak przycisk umieszczony w `Grid` rozciągnąć na dwie kolumny?
4. Czym różni się `Margin` od `Padding`?
5. Formularz jest dłuższy niż ekran telefonu i dolnych pól nie widać. Co trzeba zrobić?

**Odpowiedzi:** 1. `VerticalStackLayout` (lub `StackLayout`). 2. `<Grid RowDefinitions="Auto,*,50">`. 3. `Grid.ColumnSpan="2"`. 4. `Margin` to odstęp elementu od otoczenia (na zewnątrz), `Padding` — odstęp zawartości od krawędzi kontenera (wewnątrz). 5. Opakować układ w `ScrollView`.$t0$),
  ($t0$inf04-maui-platformy$t0$, $t0$**W skrócie:** jedna aplikacja .NET MAUI działa na wielu platformach, ale każda ma swoje zwyczaje: inne marginesy, wysokość paska stanu, czcionki, wygląd przycisków, zasady nawigacji. Wygląd dopasowuje się w XAML rozszerzeniem **`OnPlatform`** (wartość zależna od systemu: Android, iOS, WinUI, MacCatalyst) i **`OnIdiom`** (zależna od typu urządzenia: telefon, tablet, komputer). W kodzie C# platformę sprawdza się przez **`DeviceInfo.Platform`**, a kod natywny umieszcza w folderze **`Platforms/`** lub w blokach kompilacji warunkowej **`#if ANDROID`**.

## OnPlatform w XAML

```xml
<Label Text="Witaj"
       FontSize="{OnPlatform Android=18, iOS=20, WinUI=16, Default=18}"
       Margin="{OnPlatform iOS='0,40,0,0', Android='0,10,0,0'}"/>

<Button Text="Zapisz"
        BackgroundColor="{OnPlatform Android='#3DDC84', iOS='#007AFF', Default='#512BD4'}"/>
```

Pełna składnia (gdy wartość jest złożona):

```xml
<ContentPage.Padding>
    <OnPlatform x:TypeArguments="Thickness">
        <On Platform="iOS" Value="0,20,0,0"/>
        <On Platform="Android" Value="0"/>
        <On Platform="WinUI" Value="10"/>
    </OnPlatform>
</ContentPage.Padding>
```

Nazwy platform: **`Android`**, **`iOS`**, **`MacCatalyst`**, **`WinUI`** (Windows), **`Tizen`**. `Default` — wartość dla pozostałych.

## OnIdiom — typ urządzenia

```xml
<Grid ColumnDefinitions="{OnIdiom Phone='*', Tablet='*,*', Desktop='*,*,*'}"/>
<Label FontSize="{OnIdiom Phone=16, Tablet=22, Desktop=18}"/>
<Image HeightRequest="{OnIdiom Phone=120, Default=240}"/>
```

Idiomy: `Phone`, `Tablet`, `Desktop`, `TV`, `Watch`.

## Sprawdzanie platformy w C#

```csharp
if (DeviceInfo.Platform == DevicePlatform.Android)
    lblInfo.Text = "Android";
else if (DeviceInfo.Platform == DevicePlatform.iOS)
    lblInfo.Text = "iOS";
else if (DeviceInfo.Platform == DevicePlatform.WinUI)
    lblInfo.Text = "Windows";

bool telefon = DeviceInfo.Idiom == DeviceIdiom.Phone;
string model = DeviceInfo.Model;              // np. "Pixel 5"
string wersja = DeviceInfo.VersionString;     // wersja systemu
string producent = DeviceInfo.Manufacturer;
bool emulator = DeviceInfo.DeviceType == DeviceType.Virtual;

var ekran = DeviceDisplay.MainDisplayInfo;
double szer = ekran.Width / ekran.Density;    // szerokość w jednostkach niezależnych
DisplayOrientation orientacja = ekran.Orientation;
```

## Kompilacja warunkowa

Kod kompilowany tylko dla jednej platformy:

```csharp
#if ANDROID
    // kod używający API Androida
    var kontekst = Android.App.Application.Context;
#elif IOS
    // kod iOS
#elif WINDOWS
    // kod Windows
#endif
```

Symbole: `ANDROID`, `IOS`, `MACCATALYST`, `WINDOWS`.

## Folder Platforms

```text
Platforms/
├── Android/
│   ├── AndroidManifest.xml     — uprawnienia, nazwa pakietu, minimalna wersja API
│   ├── MainActivity.cs         — główna aktywność
│   └── MainApplication.cs
├── iOS/
│   ├── Info.plist              — uprawnienia (opisy użycia aparatu, lokalizacji)
│   └── AppDelegate.cs
├── MacCatalyst/
└── Windows/
    └── Package.appxmanifest
```

Pliki z tego folderu kompilują się **tylko** dla danej platformy. Można też tworzyć **klasy częściowe** (`partial`) z implementacją dla każdej platformy w osobnym pliku.

## Uprawnienia (permissions)

| Funkcja | Android (`AndroidManifest.xml`) | iOS (`Info.plist`) |
|---|---|---|
| internet | `android.permission.INTERNET` | domyślnie dozwolony (HTTPS) |
| aparat | `CAMERA` | `NSCameraUsageDescription` |
| lokalizacja | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` | `NSLocationWhenInUseUsageDescription` |
| mikrofon | `RECORD_AUDIO` | `NSMicrophoneUsageDescription` |
| kontakty | `READ_CONTACTS` | `NSContactsUsageDescription` |
| wibracje | `VIBRATE` | — |

```xml
<!-- AndroidManifest.xml -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
```

Uprawnienia „niebezpieczne” (aparat, lokalizacja) trzeba dodatkowo **poprosić w czasie działania**:

```csharp
var status = await Permissions.CheckStatusAsync<Permissions.Camera>();
if (status != PermissionStatus.Granted)
    status = await Permissions.RequestAsync<Permissions.Camera>();
if (status != PermissionStatus.Granted)
{
    await DisplayAlert("Brak zgody", "Aplikacja potrzebuje dostępu do aparatu.", "OK");
    return;
}
```

## Funkcje urządzenia — wspólne API

MAUI udostępnia jednolite API do sprzętu (dawniej Xamarin.Essentials):

| API | Zastosowanie |
|---|---|
| `Geolocation` | lokalizacja GPS |
| `MediaPicker` | zdjęcie z aparatu lub galerii |
| `Accelerometer`, `Gyroscope`, `Compass` | czujniki |
| `Battery` | poziom naładowania, oszczędzanie energii |
| `Connectivity` | stan sieci (Wi-Fi, komórkowa, brak) |
| `Vibration`, `HapticFeedback` | wibracje |
| `Flashlight` | latarka |
| `Clipboard` | schowek |
| `Share` | udostępnianie treści do innych aplikacji |
| `Launcher`, `Browser` | otwarcie adresu / innej aplikacji |
| `PhoneDialer`, `Sms`, `Email` | połączenie, SMS, e-mail |
| `TextToSpeech` | czytanie tekstu na głos |
| `Preferences`, `SecureStorage` | przechowywanie ustawień i sekretów |

```csharp
var lokalizacja = await Geolocation.GetLocationAsync();
if (lokalizacja != null)
    lblGps.Text = $"{lokalizacja.Latitude:F5}, {lokalizacja.Longitude:F5}";

FileResult? zdjecie = await MediaPicker.Default.CapturePhotoAsync();
if (zdjecie != null) imgPodglad.Source = ImageSource.FromFile(zdjecie.FullPath);

await Share.Default.RequestAsync(new ShareTextRequest { Text = "Mój wynik: 95 pkt" });
```

## Różnice w projektowaniu między platformami

| | Android (Material Design) | iOS (Human Interface Guidelines) |
|---|---|---|
| Przycisk „wstecz” | systemowy (gest / przycisk) | w pasku nawigacji, gest przesunięcia od lewej krawędzi |
| Nawigacja główna | szuflada (flyout), dolny pasek | dolny pasek zakładek |
| Tytuł strony | zwykle do lewej | wyśrodkowany lub duży tytuł |
| Czcionka systemowa | Roboto | San Francisco |
| Akcent | pływający przycisk akcji (FAB) | przyciski w pasku nawigacji |
| Wycięcia ekranu | marginesy systemowe | **bezpieczny obszar (safe area)** |

```xml
<!-- iOS: treść poza wycięciem i paskiem stanu -->
<ContentPage xmlns:ios="clr-namespace:Microsoft.Maui.Controls.PlatformConfiguration.iOSSpecific;assembly=Microsoft.Maui.Controls"
             ios:Page.UseSafeArea="True">
```

**Motyw jasny/ciemny**: `{AppThemeBinding Light=White, Dark=Black}` — kolor zależny od ustawień systemu.

## Na egzaminie

- `OnPlatform` — wartość zależna od systemu (`Android`, `iOS`, `WinUI`, `MacCatalyst`, `Default`).
- `OnIdiom` — zależna od urządzenia (`Phone`, `Tablet`, `Desktop`).
- C#: `DeviceInfo.Platform == DevicePlatform.Android`; kompilacja warunkowa `#if ANDROID`.
- Uprawnienia: `AndroidManifest.xml` / `Info.plist` + `Permissions.RequestAsync` w czasie działania.
- Kod natywny w folderze `Platforms/`.

## Sprawdź się

1. Zapisz w XAML margines etykiety: 30 na górze dla iOS, 10 dla Androida, 0 dla pozostałych.
2. Jak w C# sprawdzić, czy aplikacja działa na tablecie?
3. Gdzie dodasz uprawnienie do aparatu dla Androida i co jeszcze trzeba zrobić w kodzie?
4. Czym różni się `OnPlatform` od `OnIdiom`?
5. Jak sprawić, by kolor tła zmieniał się zależnie od trybu jasnego i ciemnego systemu?

**Odpowiedzi:** 1. `Margin="{OnPlatform iOS='0,30,0,0', Android='0,10,0,0', Default='0'}"`. 2. `DeviceInfo.Idiom == DeviceIdiom.Tablet`. 3. W `Platforms/Android/AndroidManifest.xml` (`android.permission.CAMERA`); w kodzie poprosić o zgodę przez `Permissions.RequestAsync<Permissions.Camera>()`. 4. `OnPlatform` rozróżnia system operacyjny, `OnIdiom` — rodzaj urządzenia (telefon, tablet, komputer). 5. `BackgroundColor="{AppThemeBinding Light=White, Dark=Black}"`.$t0$),
  ($t0$inf04-maui-start$t0$, $t0$**W skrócie:** **.NET MAUI** (Multi-platform App UI) to następca Xamarin.Forms — framework do tworzenia **jednej** aplikacji w C# i XAML, która działa na **Androidzie, iOS, Windows i macOS**. Projekt tworzy się w **Visual Studio** z szablonu „Aplikacja .NET MAUI”, a uruchamia na **emulatorze Androida** (Android Device Manager), fizycznym telefonie lub jako aplikację Windows. Interfejs to **strony** (`ContentPage`) zapisane w XAML, z logiką w code-behind (`MainPage.xaml.cs`). Na egzaminie INF.04 aplikacja mobilna jest jedną z możliwych form drugiej części zadania praktycznego.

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

**Odpowiedzi:** 1. Android, iOS, Windows, macOS (Mac Catalyst). 2. `Clicked`. 3. `Platforms/Android/AndroidManifest.xml`. 4. W `OnAppearing()`. 5. `bool odp = await DisplayAlert("Tytuł", "Pytanie?", "Tak", "Nie");`.$t0$),
  ($t0$inf04-maui-xaml$t0$, $t0$**W skrócie:** interfejs .NET MAUI buduje się z **kontrolek (widoków)** opisanych w XAML. Najważniejsze do wprowadzania danych: **`Entry`** (jednoliniowe pole tekstowe), **`Editor`** (wieloliniowe), **`Switch`** (przełącznik włącz/wyłącz), **`CheckBox`**, **`Slider`** (suwak z wartością ciągłą), **`Stepper`** (zwiększanie/zmniejszanie o krok), **`Picker`** (lista wyboru), **`DatePicker`**, **`TimePicker`**, **`RadioButton`**. Do wyświetlania: **`Label`**, **`Image`**, **`Button`**, **`CollectionView`**. Każda ma właściwości (wartość, zakres, kolor) i zdarzenia zmiany wartości.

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

**Odpowiedzi:** 1. `Stepper` (Minimum 1, Maximum 8, Increment 1). 2. Ustawić `Keyboard="Numeric"`. 3. `IsToggled`. 4. `double`; np. `(int)Math.Round(slider.Value)`. 5. Że nic nie zostało wybrane.$t0$),
  ($t0$inf04-maui-zdarzenia$t0$, $t0$**W skrócie:** w aplikacji mobilnej użytkownik nie ma myszy ani zwykle klawiatury fizycznej — steruje **dotykiem**. W .NET MAUI kontrolki mają własne zdarzenia zmiany (**`Clicked`** przycisku, **`Toggled`** przełącznika, **`ValueChanged`** suwaka i steppera, **`TextChanged`** pola, **`SelectedIndexChanged`** listy), a dowolnemu widokowi (etykiecie, obrazkowi, ramce) można dodać **rozpoznawanie gestów**: **`TapGestureRecognizer`** (stuknięcie, w tym podwójne — zdarzenie **`Tapped`**), **`SwipeGestureRecognizer`** (przesunięcie), **`PanGestureRecognizer`** (przeciąganie), **`PinchGestureRecognizer`** (szczypanie/zoom), **`PointerGestureRecognizer`** (najechanie kursorem na komputerze).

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

**Odpowiedzi:** 1. Dodać do `Image.GestureRecognizers` element `TapGestureRecognizer Tapped="OnTap"`. 2. `Toggled`; nowy stan w `e.Value` (`ToggledEventArgs`). 3. `e.NewValue` (`ValueChangedEventArgs`). 4. Ustawić `NumberOfTapsRequired="2"` w `TapGestureRecognizer`. 5. `SwipeGestureRecognizer` (dwa — z `Direction="Left"` i `"Right"`).$t0$),
  ($t0$inf04-mob-baza$t0$, $t0$**W skrócie:** aplikacja mobilna może korzystać z bazy danych na dwa sposoby: **lokalnie** — wbudowana baza **SQLite** w jednym pliku na urządzeniu (działa bez internetu), albo **zdalnie** — przez **API na serwerze**, który łączy się z MySQL/SQL Server/PostgreSQL. Aplikacja **nigdy nie łączy się bezpośrednio** ze zdalną bazą serwerową — dane logowania do bazy w aplikacji to luka bezpieczeństwa. W .NET MAUI lokalną bazę obsługuje się najczęściej pakietem **sqlite-net-pcl** (prosty ORM: klasa = tabela) albo **Entity Framework Core** z dostawcą SQLite.

## SQLite — cechy

| Cecha | Opis |
|---|---|
| bezserwerowa | biblioteka w aplikacji, baza to **jeden plik** (`.db3`, `.sqlite`) |
| lekka | kilkaset KB, wbudowana w Androida i iOS |
| SQL | standardowy język zapytań (`SELECT`, `INSERT`, `JOIN`…) |
| transakcje | ACID — dane spójne nawet po awarii |
| typy | dynamiczne: INTEGER, REAL, TEXT, BLOB, NULL |
| ograniczenia | jeden zapisujący naraz, brak użytkowników i uprawnień — to baza jednej aplikacji |

## Konfiguracja (sqlite-net-pcl)

1. Pakiety NuGet: **`sqlite-net-pcl`** i **`SQLitePCLRaw.bundle_green`**.
2. Model danych z atrybutami:

```csharp
using SQLite;

[Table("produkty")]
public class Produkt
{
    [PrimaryKey, AutoIncrement]
    public int Id { get; set; }

    [MaxLength(100), NotNull]
    public string Nazwa { get; set; } = "";

    public decimal Cena { get; set; }
    public int Ilosc { get; set; }

    [Indexed]
    public string Kategoria { get; set; } = "";

    public bool Kupione { get; set; }
    public DateTime Dodano { get; set; } = DateTime.Now;

    [Ignore]                                  // nie zapisywane w bazie
    public decimal Wartosc => Cena * Ilosc;
}
```

| Atrybut | Znaczenie |
|---|---|
| `[PrimaryKey]` | klucz główny |
| `[AutoIncrement]` | automatyczne numerowanie |
| `[Table("nazwa")]`, `[Column("nazwa")]` | własne nazwy tabeli i kolumny |
| `[MaxLength(n)]`, `[NotNull]`, `[Unique]` | ograniczenia |
| `[Indexed]` | indeks — szybsze wyszukiwanie |
| `[Ignore]` | właściwość pomijana |

## Warstwa dostępu do danych

```csharp
public class BazaProduktow
{
    private SQLiteAsyncConnection? db;

    private async Task Init()
    {
        if (db != null) return;                                  // inicjalizacja tylko raz
        string sciezka = Path.Combine(FileSystem.AppDataDirectory, "sklep.db3");
        db = new SQLiteAsyncConnection(sciezka,
            SQLiteOpenFlags.ReadWrite | SQLiteOpenFlags.Create | SQLiteOpenFlags.SharedCache);
        await db.CreateTableAsync<Produkt>();                    // tworzy tabelę, jeśli jej nie ma
    }

    public async Task<List<Produkt>> WszystkieAsync()
    {
        await Init();
        return await db!.Table<Produkt>().OrderBy(p => p.Nazwa).ToListAsync();
    }

    public async Task<List<Produkt>> DoKupieniaAsync()
    {
        await Init();
        return await db!.Table<Produkt>().Where(p => !p.Kupione).ToListAsync();
    }

    public async Task<Produkt?> PobierzAsync(int id)
    {
        await Init();
        return await db!.Table<Produkt>().FirstOrDefaultAsync(p => p.Id == id);
    }

    public async Task<int> ZapiszAsync(Produkt p)
    {
        await Init();
        return p.Id != 0 ? await db!.UpdateAsync(p)              // istniejący — UPDATE
                         : await db!.InsertAsync(p);             // nowy — INSERT (Id uzupełni się)
    }

    public async Task<int> UsunAsync(Produkt p)
    {
        await Init();
        return await db!.DeleteAsync(p);
    }

    // surowy SQL z parametrami (nigdy nie sklejaj zapytań z danymi użytkownika!)
    public async Task<List<Produkt>> SzukajAsync(string fraza)
    {
        await Init();
        return await db!.QueryAsync<Produkt>(
            "SELECT * FROM produkty WHERE Nazwa LIKE ? ORDER BY Cena", $"%{fraza}%");
    }
}
```

Rejestracja w `MauiProgram.cs` (wstrzykiwanie zależności):

```csharp
builder.Services.AddSingleton<BazaProduktow>();
builder.Services.AddTransient<MainPage>();
```

```csharp
public partial class MainPage : ContentPage
{
    private readonly BazaProduktow baza;
    public MainPage(BazaProduktow baza)          // MAUI przekaże obiekt automatycznie
    {
        InitializeComponent();
        this.baza = baza;
    }

    protected override async void OnAppearing()
    {
        base.OnAppearing();
        lista.ItemsSource = await baza.WszystkieAsync();
    }

    private async void OnDodaj(object? s, EventArgs e)
    {
        if (string.IsNullOrWhiteSpace(entNazwa.Text)) return;
        await baza.ZapiszAsync(new Produkt { Nazwa = entNazwa.Text.Trim(), Ilosc = 1 });
        entNazwa.Text = "";
        lista.ItemsSource = await baza.WszystkieAsync();
    }
}
```

## CRUD a SQL

| Operacja | sqlite-net | SQL |
|---|---|---|
| **C**reate | `InsertAsync(obiekt)` | `INSERT INTO produkty (Nazwa, Cena) VALUES (?, ?)` |
| **R**ead | `Table<T>().Where(...).ToListAsync()` | `SELECT * FROM produkty WHERE ...` |
| **U**pdate | `UpdateAsync(obiekt)` | `UPDATE produkty SET Cena = ? WHERE Id = ?` |
| **D**elete | `DeleteAsync(obiekt)` | `DELETE FROM produkty WHERE Id = ?` |

## Relacje

sqlite-net nie ma automatycznych relacji — klucz obcy zapisuje się jako zwykłą kolumnę i łączy zapytaniem:

```csharp
public class Kategoria { [PrimaryKey, AutoIncrement] public int Id { get; set; } public string Nazwa { get; set; } = ""; }
public class Produkt { /* ... */ [Indexed] public int KategoriaId { get; set; } }

var wynik = await db.QueryAsync<ProduktZKategoria>(
    @"SELECT p.Nazwa, k.Nazwa AS Kategoria
      FROM Produkt p JOIN Kategoria k ON p.KategoriaId = k.Id");
```

Przy bardziej złożonym modelu wygodniejszy jest **Entity Framework Core** (`Microsoft.EntityFrameworkCore.Sqlite`) z nawigacją między encjami i migracjami.

## Zmiana struktury bazy (migracje)

Po aktualizacji aplikacji użytkownik ma **starą** bazę na telefonie. `CreateTableAsync` dodaje brakujące kolumny, ale nie usuwa i nie zmienia istniejących. Większe zmiany wymagają numeru wersji schematu (np. w `Preferences`) i skryptów migracji przy starcie aplikacji.

## Baza zdalna — przez API

```text
[Aplikacja MAUI] --HTTPS + JSON--> [API: ASP.NET Core / PHP / Node] --SQL--> [MySQL / SQL Server]
```

Dlaczego nie bezpośrednio:
- dane logowania do bazy w aplikacji można wydobyć (dekompilacja APK),
- każdy użytkownik miałby pełny dostęp do bazy — brak kontroli uprawnień,
- serwer bazy musiałby być wystawiony do internetu,
- zmiana schematu wymagałaby aktualizacji wszystkich aplikacji.

API sprawdza tożsamość (token), uprawnienia i poprawność danych, a dopiero potem wykonuje zapytanie.

### Synchronizacja offline–online

Częsty wzorzec: dane w lokalnym SQLite (szybko, offline), zmiany oznaczane flagą „do wysłania”, a po odzyskaniu sieci wysyłane do API. Konflikty (ta sama pozycja zmieniona na dwóch urządzeniach) rozstrzyga reguła, np. „wygrywa nowsza zmiana”.

## Podgląd bazy podczas testów

- plik bazy na emulatorze Androida: **Device File Explorer** (Android Studio) lub `adb`,
- otwarcie pliku `.db3` w **DB Browser for SQLite**,
- ścieżkę wypisz w kodzie: `Debug.WriteLine(FileSystem.AppDataDirectory);`.

## Na egzaminie

- Lokalnie: **SQLite** (plik w `FileSystem.AppDataDirectory`), pakiet **sqlite-net-pcl**.
- `[PrimaryKey, AutoIncrement]`, `CreateTableAsync<T>()`, `InsertAsync`, `UpdateAsync`, `DeleteAsync`, `Table<T>().ToListAsync()`.
- Zapytania z parametrami `?` — nigdy sklejanie tekstu.
- Zdalna baza tylko **przez API**, nie bezpośrednio z aplikacji.
- Operacje asynchroniczne (`await`), żeby nie blokować interfejsu.

## Sprawdź się

1. Gdzie na urządzeniu powinien znajdować się plik bazy SQLite aplikacji?
2. Jakie atrybuty nadasz właściwości `Id`, by była automatycznie numerowanym kluczem głównym?
3. Dlaczego aplikacja mobilna nie powinna łączyć się bezpośrednio z serwerową bazą MySQL?
4. Jak pobrać z bazy wszystkie produkty z kategorii podanej przez użytkownika, bezpiecznie?
5. Którą metodą zapiszesz obiekt, który już istnieje w bazie, po zmianie jego ceny?

**Odpowiedzi:** 1. W prywatnym katalogu aplikacji — `FileSystem.AppDataDirectory`. 2. `[PrimaryKey, AutoIncrement]`. 3. Dane logowania do bazy można wydobyć z aplikacji, nie ma kontroli uprawnień, a serwer bazy musiałby być dostępny z internetu — komunikacja powinna iść przez API. 4. `db.Table<Produkt>().Where(p => p.Kategoria == kategoria).ToListAsync()` albo `QueryAsync<Produkt>("SELECT * FROM produkty WHERE Kategoria = ?", kategoria)`. 5. `UpdateAsync(obiekt)`.$t0$),
  ($t0$inf04-mob-dane$t0$, $t0$**W skrócie:** aplikacja mobilna przechowuje dane lokalnie na kilka sposobów, zależnie od rodzaju danych: **Preferences** — małe ustawienia klucz–wartość (motyw, ostatni login, wynik rekordu); **SecureStorage** — sekrety (tokeny, hasła) w szyfrowanym magazynie systemu (Keystore na Androidzie, Keychain na iOS); **pliki** w katalogu aplikacji (JSON, tekst, zdjęcia); **baza danych SQLite** — większe, uporządkowane zbiory rekordów. Dane w katalogu aplikacji są prywatne dla niej i znikają po odinstalowaniu.

## Którą metodę wybrać

| Rodzaj danych | Mechanizm | Przykład |
|---|---|---|
| proste ustawienia (bool, liczba, tekst) | **`Preferences`** | ciemny motyw, język, rekord w grze, „nie pokazuj ponownie” |
| dane wrażliwe | **`SecureStorage`** | token logowania, klucz API, PIN |
| dokument, lista obiektów, zdjęcie | **plik** (`FileSystem.AppDataDirectory`) | notatki w JSON, cache obrazów |
| wiele rekordów, wyszukiwanie, sortowanie | **SQLite** | lista zakupów, dziennik treningów, kontakty |
| dane współdzielone między urządzeniami | **serwer / chmura** (REST API) | konto użytkownika, synchronizacja |
| dane tymczasowe | `FileSystem.CacheDirectory` | pobrane miniatury (system może je usunąć) |

## Preferences

```csharp
// zapis
Preferences.Default.Set("ciemny_motyw", true);
Preferences.Default.Set("rekord", 1250);
Preferences.Default.Set("ostatni_login", "ola123");
Preferences.Default.Set("ostatnia_wizyta", DateTime.Now);

// odczyt z wartością domyślną (gdy klucza nie ma)
bool ciemny = Preferences.Default.Get("ciemny_motyw", false);
int rekord = Preferences.Default.Get("rekord", 0);
string login = Preferences.Default.Get("ostatni_login", "");

// sprawdzenie i usuwanie
bool jest = Preferences.Default.ContainsKey("rekord");
Preferences.Default.Remove("rekord");
Preferences.Default.Clear();             // wszystko
```

- Typy: `bool`, `int`, `long`, `double`, `float`, `string`, `DateTime`.
- Na Androidzie zapisywane w **SharedPreferences**, na iOS w **NSUserDefaults**, na Windows w ustawieniach aplikacji.
- **Nie** do haseł (nie są szyfrowane) ani dużych danych.

Przykład — zapamiętanie ustawienia przełącznika:

```csharp
public MainPage()
{
    InitializeComponent();
    swPowiadomienia.IsToggled = Preferences.Default.Get("powiadomienia", true);
}

private void swPowiadomienia_Toggled(object? s, ToggledEventArgs e)
    => Preferences.Default.Set("powiadomienia", e.Value);
```

## SecureStorage

```csharp
await SecureStorage.Default.SetAsync("token", tokenZSerwera);
string? token = await SecureStorage.Default.GetAsync("token");   // null, gdy brak
SecureStorage.Default.Remove("token");                           // wylogowanie
SecureStorage.Default.RemoveAll();
```

- Tylko napisy (`string`), operacje **asynchroniczne**.
- Android: szyfrowanie kluczem z **Android Keystore**; iOS: **Keychain**; Windows: DPAPI.
- Na Androidzie przy przywracaniu kopii zapasowej dane mogą stać się nieczytelne — obsłuż wyjątek i poproś o ponowne logowanie.

## Pliki

```csharp
string katalog = FileSystem.Current.AppDataDirectory;     // prywatny katalog aplikacji
string sciezka = Path.Combine(katalog, "notatki.json");

// zapis listy obiektów jako JSON
var notatki = new List<Notatka> { new("Zakupy", "mleko, chleb") };
string json = JsonSerializer.Serialize(notatki);
await File.WriteAllTextAsync(sciezka, json);

// odczyt
List<Notatka> wczytane = new();
if (File.Exists(sciezka))
{
    string tresc = await File.ReadAllTextAsync(sciezka);
    wczytane = JsonSerializer.Deserialize<List<Notatka>>(tresc) ?? new();
}

record Notatka(string Tytul, string Tresc);
```

Pliki dołączone do aplikacji (tylko do odczytu) umieszcza się w `Resources/Raw` (akcja kompilacji **MauiAsset**) i otwiera:

```csharp
using Stream s = await FileSystem.Current.OpenAppPackageFileAsync("pytania.json");
using var reader = new StreamReader(s);
string json = await reader.ReadToEndAsync();
```

| Katalog | Właściwość | Cechy |
|---|---|---|
| dane aplikacji | `FileSystem.AppDataDirectory` | trwały, prywatny, w kopii zapasowej |
| pamięć podręczna | `FileSystem.CacheDirectory` | system może wyczyścić przy braku miejsca |
| pliki pakietu | `OpenAppPackageFileAsync` | tylko odczyt, dołączone przy kompilacji |

Zapis do wspólnej galerii lub katalogu „Pobrane” wymaga dodatkowych uprawnień i API specyficznych dla platformy.

## SQLite (w skrócie)

Lekka baza danych w jednym pliku, dostępna na wszystkich platformach. W MAUI zwykle przez pakiet **sqlite-net-pcl**:

```csharp
public class Zakup
{
    [PrimaryKey, AutoIncrement] public int Id { get; set; }
    public string Nazwa { get; set; } = "";
    public bool Kupione { get; set; }
}

var db = new SQLiteAsyncConnection(Path.Combine(FileSystem.AppDataDirectory, "zakupy.db3"));
await db.CreateTableAsync<Zakup>();
await db.InsertAsync(new Zakup { Nazwa = "Mleko" });
List<Zakup> lista = await db.Table<Zakup>().Where(z => !z.Kupione).ToListAsync();
```

(Szczegóły w temacie o aplikacji mobilnej z bazą danych.)

## Cykl życia a zapis danych

System mobilny może **zamknąć aplikację w tle** bez ostrzeżenia, by zwolnić pamięć. Dlatego:
- zapisuj dane **od razu** po zmianie albo przy przejściu w tło (`Window.Stopped` / `OnSleep`),
- nie trzymaj ważnych danych tylko w pamięci,
- odtwarzaj stan w `OnAppearing` / przy starcie.

```csharp
protected override Window CreateWindow(IActivationState? state)
{
    var okno = new Window(new AppShell());
    okno.Stopped += (s, e) => ZapiszStan();      // aplikacja schodzi do tła
    okno.Resumed += (s, e) => OdswiezDane();
    return okno;
}
```

## Prywatność i bezpieczeństwo

- dane osobowe przechowuj tylko te potrzebne (**RODO** — minimalizacja),
- sekrety wyłącznie w `SecureStorage`, nigdy w `Preferences` ani w kodzie,
- dane w `AppDataDirectory` są niedostępne dla innych aplikacji, ale na zrootowanym urządzeniu — już tak; wrażliwe dane szyfruj,
- daj użytkownikowi możliwość wyczyszczenia danych / wylogowania.

## Na egzaminie

- `Preferences.Default.Set(klucz, wartosc)` / `Get(klucz, domyslna)` — proste ustawienia.
- `SecureStorage` — tokeny i hasła (szyfrowane, asynchroniczne).
- Pliki: `FileSystem.Current.AppDataDirectory` + `File.WriteAllTextAsync`, JSON przez `JsonSerializer`.
- Wiele rekordów → SQLite.
- Zapisuj dane od razu — system może zamknąć aplikację w tle.

## Sprawdź się

1. Gdzie zapiszesz informację, czy użytkownik włączył tryb ciemny?
2. Gdzie przechowasz token sesji otrzymany z serwera i dlaczego nie w `Preferences`?
3. Co zwróci `Preferences.Default.Get("wiek", 18)`, jeśli klucza `wiek` nigdy nie zapisano?
4. Jak zapisać listę obiektów do pliku w katalogu aplikacji?
5. Dlaczego nie warto czekać z zapisem danych do momentu zamknięcia aplikacji przez użytkownika?

**Odpowiedzi:** 1. W `Preferences`. 2. W `SecureStorage` — jest szyfrowany przez system (Keystore/Keychain); `Preferences` nie są szyfrowane. 3. 18 (wartość domyślną). 4. Zserializować do JSON (`JsonSerializer.Serialize`) i zapisać `File.WriteAllTextAsync(Path.Combine(FileSystem.Current.AppDataDirectory, "plik.json"), json)`. 5. Bo system może zakończyć aplikację w tle bez żadnego ostrzeżenia — niezapisane dane przepadną.$t0$),
  ($t0$inf04-mob-publikacja$t0$, $t0$**W skrócie:** przed publikacją aplikację testuje się na **fizycznym urządzeniu** (na Androidzie: włączone **opcje programisty** i **debugowanie USB**). Do sklepu wysyła się wersję **Release**, **podpisaną** kluczem dewelopera: na Androidzie jako pakiet **AAB** (Android App Bundle) do **Google Play Console**, na iOS przez **App Store Connect** (wymaga konta Apple Developer i komputera Mac). Potrzebne są: unikalny **identyfikator aplikacji** (np. `pl.szkola.zakupy`), **numer wersji**, ikona, zrzuty ekranu, opis, **polityka prywatności** i deklaracja danych zbieranych przez aplikację.

## Uruchomienie na telefonie z Androidem

1. Telefon: **Ustawienia → Informacje o telefonie → Numer kompilacji** — stuknij **7 razy**, aż pojawi się „Jesteś programistą”.
2. **Ustawienia → System → Opcje programisty → Debugowanie USB** — włącz.
3. Podłącz telefon kablem USB, zaakceptuj na ekranie telefonu klucz RSA komputera.
4. W Visual Studio telefon pojawi się na liście urządzeń (**Android Local Devices**) — wybierz go i naciśnij **F5**.
5. Alternatywa: **debugowanie bezprzewodowe** (Android 11+) przez parowanie kodem w tej samej sieci Wi-Fi.

Sprawdzenie połączenia z linii poleceń: `adb devices`.

**iOS**: wymaga Maca z Xcode (lokalnie lub przez **Pair to Mac** z Visual Studio) i profilu aprowizacji; na fizycznym iPhonie — konto Apple (darmowe pozwala na krótkoterminowe testy).

## Debug a Release

| | Debug | Release |
|---|---|---|
| Cel | praca programisty | publikacja |
| Optymalizacje | wyłączone | włączone (AOT, przycinanie kodu — *trimming*) |
| Rozmiar | duży | mały |
| Debugger, Hot Reload | tak | nie |
| Podpis | kluczem testowym (debug keystore) | **kluczem produkcyjnym** |

Przed publikacją zawsze **przetestuj wersję Release** — przycinanie kodu może usunąć klasy używane np. przez refleksję albo serializację JSON.

## Identyfikator i wersja

W pliku projektu `.csproj`:

```xml
<PropertyGroup>
    <ApplicationTitle>Lista zakupów</ApplicationTitle>
    <ApplicationId>pl.szkola.zakupy</ApplicationId>          <!-- unikalny, niezmienny po publikacji -->
    <ApplicationDisplayVersion>1.2.0</ApplicationDisplayVersion>  <!-- wersja widoczna dla użytkownika -->
    <ApplicationVersion>5</ApplicationVersion>              <!-- numer kompilacji — rośnie z każdym wydaniem -->
</PropertyGroup>
```

| Pojęcie | Android | iOS |
|---|---|---|
| identyfikator | `applicationId` / package name | Bundle Identifier |
| wersja dla użytkownika | `versionName` (1.2.0) | `CFBundleShortVersionString` |
| numer kompilacji | `versionCode` (liczba całkowita, **musi rosnąć**) | `CFBundleVersion` |

Wersjonowanie semantyczne: **MAJOR.MINOR.PATCH**.

## Podpisywanie

Każda aplikacja na Androida musi być **podpisana cyfrowo**. Podpis potwierdza autora i gwarantuje, że aktualizacja pochodzi od tego samego dewelopera.

- **Keystore** — plik z kluczem prywatnym (`.keystore` / `.jks`), chroniony hasłem.
- **Utrata klucza = brak możliwości aktualizacji aplikacji** (chyba że korzystamy z **Play App Signing**, gdzie Google przechowuje klucz wydania, a my podpisujemy kluczem przesyłania).
- Klucza i haseł **nie** umieszcza się w repozytorium.

Visual Studio: prawy klik na projekt → **Publikuj** → **Dystrybucja ad hoc** lub **Google Play** → utworzenie/wybór tożsamości podpisywania → zapis pakietu.

Linia poleceń:

```bash
dotnet publish -f net8.0-android -c Release -p:AndroidKeyStore=true -p:AndroidSigningKeyStore=moj.keystore -p:AndroidSigningKeyAlias=klucz -p:AndroidSigningKeyPass=env:HASLO -p:AndroidSigningStorePass=env:HASLO
```

| Format | Do czego |
|---|---|
| **APK** | instalacja bezpośrednia (testy, dystrybucja poza sklepem — „sideloading”) |
| **AAB** (Android App Bundle) | **wymagany w Google Play**; sklep generuje z niego APK dopasowane do urządzenia (mniejsze) |
| **IPA** | pakiet iOS |

## Publikacja w Google Play

1. Konto **Google Play Console** (jednorazowa opłata rejestracyjna, weryfikacja tożsamości).
2. **Utwórz aplikację**: nazwa, język, darmowa/płatna.
3. **Karta sklepu**: krótki i pełny opis, **ikona 512×512**, grafika promocyjna 1024×500, **zrzuty ekranu** (telefon, tablet).
4. **Zawartość aplikacji**: polityka prywatności (link), **sekcja bezpieczeństwa danych** (jakie dane zbierasz i po co), klasyfikacja treści (ankieta wiekowa), grupa docelowa, reklamy, uprawnienia.
5. **Testy**: wewnętrzne (do 100 testerów), zamknięte, otwarte — nowe konta deweloperów muszą przejść zamknięte testy z grupą testerów przez określony czas przed publikacją produkcyjną.
6. **Wydanie produkcyjne**: przesłanie AAB, informacje o wersji, kraje, ewentualnie wdrażanie etapowe (np. 10% użytkowników).
7. **Weryfikacja** przez Google (od godzin do kilku dni), potem publikacja.

Wymagania techniczne: aktualny **docelowy poziom API** (target SDK) zgodny z wymaganiami Google, poprawne uprawnienia (tylko potrzebne), 64-bitowe biblioteki.

## Publikacja w App Store (w skrócie)

Konto **Apple Developer Program** (opłata roczna), certyfikat dystrybucyjny i profil aprowizacji, rekord aplikacji w **App Store Connect**, przesłanie kompilacji (Xcode / Transporter), testy w **TestFlight**, przegląd przez Apple (ręczny, zgodność z wytycznymi), publikacja.

## Lista kontrolna przed publikacją

- [ ] testy na kilku urządzeniach i rozmiarach ekranu, obie orientacje, tryb jasny i ciemny,
- [ ] testy wersji **Release**, bez sieci i przy wolnej sieci,
- [ ] brak komunikatów debugowania, testowych adresów API, kluczy w kodzie,
- [ ] tylko niezbędne **uprawnienia** z sensownym uzasadnieniem dla użytkownika,
- [ ] ikona, ekran powitalny, nazwa wyświetlana,
- [ ] **polityka prywatności** i zgodność z **RODO** (zgody, usuwanie konta i danych),
- [ ] dostępność: kontrast, rozmiar czcionek, opisy dla czytnika ekranu (`SemanticProperties.Description`),
- [ ] obsługa błędów — aplikacja nie zamyka się przy braku sieci,
- [ ] zwiększony `versionCode` / numer kompilacji.

## Po publikacji

- **Raporty awarii** (Android vitals, Firebase Crashlytics, App Center) i oceny użytkowników.
- **Aktualizacje** — każda z wyższym numerem kompilacji, podpisana tym samym kluczem.
- Analityka (zgodnie ze zgodą użytkownika).
- Wycofanie wadliwej wersji — wstrzymanie wdrażania etapowego.

## Na egzaminie

- Telefon z Androidem: 7× „Numer kompilacji” → Opcje programisty → **Debugowanie USB**.
- Do sklepu: wersja **Release**, **podpisana**; Google Play wymaga **AAB**, APK — do instalacji bezpośredniej.
- `ApplicationId` — unikalny identyfikator (odwrócona domena), `versionCode` musi rosnąć.
- Utrata klucza podpisującego uniemożliwia aktualizacje (chyba że Play App Signing).
- Sklep wymaga ikony, zrzutów, opisu, polityki prywatności i deklaracji danych.

## Sprawdź się

1. Jak włączyć na telefonie z Androidem możliwość uruchamiania aplikacji z Visual Studio?
2. Czym różni się plik APK od AAB i który wysyła się do Google Play?
3. Dlaczego przed publikacją trzeba przetestować wersję Release, a nie tylko Debug?
4. Co się stanie, jeśli zgubisz plik keystore z kluczem, którym podpisano opublikowaną aplikację (bez Play App Signing)?
5. Wymień trzy elementy wymagane na karcie aplikacji w sklepie.

**Odpowiedzi:** 1. Stuknąć 7 razy w „Numer kompilacji”, w Opcjach programisty włączyć Debugowanie USB, podłączyć telefon i zaakceptować klucz komputera. 2. APK to instalowalny pakiet aplikacji; AAB to format publikacyjny, z którego Google Play generuje APK dla konkretnych urządzeń — do Google Play wysyła się AAB. 3. Release jest optymalizowany i przycinany (trimming, AOT), co może ujawnić błędy niewidoczne w Debug. 4. Nie będzie można wydać aktualizacji — nowa wersja musi być podpisana tym samym kluczem. 5. Np. ikona, zrzuty ekranu, opis aplikacji (oraz polityka prywatności, klasyfikacja treści).$t0$),
  ($t0$inf04-mob-siec$t0$, $t0$**W skrócie:** aplikacja mobilna komunikuje się z serwerem przez **REST API**: wysyła żądania HTTP (**GET** — pobierz, **POST** — utwórz, **PUT/PATCH** — zmień, **DELETE** — usuń), a dane przesyła w formacie **JSON**. W .NET MAUI służy do tego **`HttpClient`** z metodami asynchronicznymi (`await`), a zamianę JSON ↔ obiekt C# wykonuje **`System.Text.Json`**. Trzeba obsłużyć **brak sieci**, **błędy serwera** (kody 4xx/5xx) i **opóźnienia** — interfejs nie może się zawiesić, a użytkownik powinien widzieć, że coś się ładuje.

## REST w pigułce

| Metoda | Adres | Działanie | Kod sukcesu |
|---|---|---|---|
| GET | `/api/zadania` | lista zadań | 200 OK |
| GET | `/api/zadania/7` | zadanie o id 7 | 200 / 404 |
| POST | `/api/zadania` | dodanie (JSON w treści) | 201 Created |
| PUT | `/api/zadania/7` | zastąpienie całego zadania | 200 / 204 |
| PATCH | `/api/zadania/7` | zmiana części pól | 200 / 204 |
| DELETE | `/api/zadania/7` | usunięcie | 204 No Content |

## JSON

```json
{
  "id": 7,
  "tytul": "Kupić mleko",
  "wykonane": false,
  "tagi": ["zakupy", "dom"],
  "termin": "2026-12-01T18:00:00"
}
```

Typy JSON: obiekt `{}`, tablica `[]`, napis, liczba, `true`/`false`, `null`. Klucze zawsze w cudzysłowach.

Klasa w C#, do której wczytamy dane:

```csharp
public class Zadanie
{
    public int Id { get; set; }
    public string Tytul { get; set; } = "";
    public bool Wykonane { get; set; }
    public List<string> Tagi { get; set; } = new();
    public DateTime? Termin { get; set; }
}
```

## HttpClient — pobieranie danych

```csharp
using System.Net.Http.Json;
using System.Text.Json;

public class ZadaniaApi
{
    private static readonly HttpClient http = new()          // jeden obiekt na całą aplikację
    {
        BaseAddress = new Uri("https://api.example.com/"),
        Timeout = TimeSpan.FromSeconds(15)
    };

    private static readonly JsonSerializerOptions opcje = new()
    {
        PropertyNameCaseInsensitive = true                    // "tytul" pasuje do Tytul
    };

    public async Task<List<Zadanie>> PobierzWszystkieAsync()
    {
        var odp = await http.GetAsync("api/zadania");
        odp.EnsureSuccessStatusCode();                        // wyjątek przy 4xx/5xx
        string json = await odp.Content.ReadAsStringAsync();
        return JsonSerializer.Deserialize<List<Zadanie>>(json, opcje) ?? new();
    }

    // krócej — rozszerzenia System.Net.Http.Json
    public Task<Zadanie?> PobierzAsync(int id)
        => http.GetFromJsonAsync<Zadanie>($"api/zadania/{id}", opcje);
}
```

**Nie twórz nowego `HttpClient` przy każdym żądaniu** — wyczerpuje to gniazda sieciowe. Jeden statyczny obiekt albo `IHttpClientFactory` z wstrzykiwaniem zależności.

## Wysyłanie danych

```csharp
public async Task<Zadanie?> DodajAsync(Zadanie z)
{
    var odp = await http.PostAsJsonAsync("api/zadania", z);   // serializacja + Content-Type: application/json
    if (!odp.IsSuccessStatusCode) return null;
    return await odp.Content.ReadFromJsonAsync<Zadanie>(opcje);
}

public async Task<bool> ZmienAsync(Zadanie z)
    => (await http.PutAsJsonAsync($"api/zadania/{z.Id}", z)).IsSuccessStatusCode;

public async Task<bool> UsunAsync(int id)
    => (await http.DeleteAsync($"api/zadania/{id}")).IsSuccessStatusCode;
```

Ręcznie (gdy potrzebne są dodatkowe nagłówki):

```csharp
var tresc = new StringContent(JsonSerializer.Serialize(z), System.Text.Encoding.UTF8, "application/json");
var zadanie = new HttpRequestMessage(HttpMethod.Post, "api/zadania") { Content = tresc };
zadanie.Headers.Authorization = new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", token);
var odp = await http.SendAsync(zadanie);
```

## Użycie na stronie — z obsługą błędów

```csharp
public partial class ZadaniaPage : ContentPage
{
    private readonly ZadaniaApi api = new();
    public ObservableCollection<Zadanie> Zadania { get; } = new();

    public ZadaniaPage()
    {
        InitializeComponent();
        BindingContext = this;
    }

    protected override async void OnAppearing()
    {
        base.OnAppearing();
        await Zaladuj();
    }

    private async Task Zaladuj()
    {
        if (Connectivity.Current.NetworkAccess != NetworkAccess.Internet)
        {
            await DisplayAlert("Brak sieci", "Sprawdź połączenie z internetem.", "OK");
            return;
        }

        ladowanie.IsRunning = ladowanie.IsVisible = true;     // ActivityIndicator
        try
        {
            var lista = await api.PobierzWszystkieAsync();
            Zadania.Clear();
            foreach (var z in lista) Zadania.Add(z);
        }
        catch (HttpRequestException ex)
        {
            await DisplayAlert("Błąd", $"Serwer zwrócił błąd: {ex.StatusCode}", "OK");
        }
        catch (TaskCanceledException)
        {
            await DisplayAlert("Błąd", "Serwer nie odpowiada (przekroczony czas).", "OK");
        }
        catch (JsonException)
        {
            await DisplayAlert("Błąd", "Nieprawidłowe dane z serwera.", "OK");
        }
        finally
        {
            ladowanie.IsRunning = ladowanie.IsVisible = false;
        }
    }
}
```

## Asynchroniczność — dlaczego await

Żądanie sieciowe może trwać sekundy. Wywołanie **synchroniczne** zablokowałoby wątek interfejsu — aplikacja „zamarza”, a Android po kilku sekundach pokazuje komunikat **ANR** („Aplikacja nie odpowiada”). `async`/`await` zwalnia wątek interfejsu na czas oczekiwania.

- metody sieciowe zwracają `Task` / `Task<T>`, nazwy kończą się na `Async`,
- **nie** używaj `.Result` ani `.Wait()` — ryzyko zakleszczenia,
- `async void` tylko w procedurach zdarzeń.

## Lokalny serwer podczas testów

| Sytuacja | Adres |
|---|---|
| emulator Androida → API na tym samym komputerze | **`http://10.0.2.2:port`** (nie `localhost` — to sam emulator!) |
| symulator iOS → komputer | `http://localhost:port` |
| fizyczny telefon → komputer | adres IP komputera w sieci lokalnej, np. `http://192.168.1.20:5000` |

Android od wersji 9 domyślnie **blokuje HTTP bez szyfrowania** (cleartext). Na produkcji — tylko HTTPS; do testów lokalnych można dopuścić HTTP w konfiguracji zabezpieczeń sieci (`network_security_config.xml`) lub `android:usesCleartextTraffic="true"` w manifeście **wersji deweloperskiej**.

## Stan sieci

```csharp
bool online = Connectivity.Current.NetworkAccess == NetworkAccess.Internet;
var typy = Connectivity.Current.ConnectionProfiles;       // WiFi, Cellular...
Connectivity.Current.ConnectivityChanged += (s, e) =>
{
    // np. wznowienie synchronizacji po odzyskaniu sieci
};
```

Uprawnienie Androida: `ACCESS_NETWORK_STATE` (do sprawdzania stanu), `INTERNET` (do połączeń).

## Dobre praktyki

- **Tryb offline**: pokaż dane z lokalnej pamięci (SQLite, plik), zsynchronizuj po odzyskaniu sieci.
- Pokazuj **wskaźnik ładowania** i blokuj przycisk na czas wysyłki (brak podwójnego wysłania).
- Ustal rozsądny **Timeout**.
- Oszczędzaj transfer: stronicowanie (`?strona=2&ile=20`), kompresja, cache obrazów.
- Token w nagłówku `Authorization`, przechowywany w `SecureStorage`.
- Nie umieszczaj tajnych kluczy API w aplikacji — da się je wydobyć; pośredniczy własny serwer.

## Na egzaminie

- `HttpClient` + `GetAsync` / `PostAsJsonAsync` / `PutAsJsonAsync` / `DeleteAsync`, zawsze z `await`.
- JSON ↔ obiekt: `JsonSerializer.Serialize` / `Deserialize<T>`.
- Sprawdzanie wyniku: `IsSuccessStatusCode` lub `EnsureSuccessStatusCode()`.
- Obsługa błędów `try-catch` (`HttpRequestException`, `TaskCanceledException`).
- Emulator Androida → komputer: `10.0.2.2`.

## Sprawdź się

1. Którą metodą HTTP i na jaki adres wyślesz nowe zadanie do API `/api/zadania`?
2. Dlaczego żądania sieciowe wykonuje się asynchronicznie?
3. API działa na komputerze pod `http://localhost:5000`, ale aplikacja w emulatorze Androida nie może się połączyć. Co zmienić?
4. Jak zamienić tekst JSON na listę obiektów `Produkt`?
5. Dlaczego nie tworzy się nowego `HttpClient` przy każdym żądaniu?

**Odpowiedzi:** 1. POST na `/api/zadania` z danymi w JSON. 2. Żeby nie blokować wątku interfejsu — inaczej aplikacja zamarza (ANR na Androidzie). 3. Użyć adresu `http://10.0.2.2:5000` (i zezwolić na HTTP w wersji testowej lub użyć HTTPS). 4. `JsonSerializer.Deserialize<List<Produkt>>(json)`. 5. Każdy obiekt otwiera własne połączenia; masowe tworzenie wyczerpuje gniazda sieciowe — używa się jednego współdzielonego obiektu lub `IHttpClientFactory`.$t0$),
  ($t0$inf04-angular-na-egzamin$t0$, $t0$**W skrócie:** **Angular** to pełny framework firmy Google do aplikacji webowych, pisany w **TypeScript**. Na egzaminie INF.04 można wybrać React albo Angular — warto rozpoznawać oba. Projekt tworzy się narzędziem **Angular CLI** (`ng new`), a serwer deweloperski uruchamia **`ng serve`** na porcie **4200** (`http://localhost:4200`). Komponent to **klasa TypeScript z dekoratorem `@Component`**, szablonem HTML i stylami; dane łączy się z widokiem **interpolacją** `{{ }}`, **wiązaniem właściwości** `[ ]`, **zdarzeń** `( )` i **dwukierunkowym** `[( )]`.

## Instalacja i projekt

```bash
npm install -g @angular/cli         # globalnie narzędzie ng
ng new sklep                        # nowy projekt (pytania: CSS/SCSS, SSR)
cd sklep
ng serve                            # http://localhost:4200 (ng serve --open — otwiera przeglądarkę)
ng generate component produkt       # skrót: ng g c produkt
ng generate service dane            # ng g s dane
ng build                            # wersja produkcyjna w dist/
ng test                             # testy jednostkowe
```

Struktura:

```text
src/
├── index.html              — znacznik app-root
├── main.ts                 — uruchomienie aplikacji
├── styles.css              — style globalne
└── app/
    ├── app.component.ts    — główny komponent (klasa)
    ├── app.component.html  — szablon
    ├── app.component.css   — style komponentu
    ├── app.config.ts       — konfiguracja (router, HttpClient)
    └── app.routes.ts       — trasy
```

## Komponent

```typescript
// licznik.component.ts
import { Component } from "@angular/core";
import { FormsModule } from "@angular/forms";

@Component({
  selector: "app-licznik",                  // nazwa znacznika w HTML
  standalone: true,                          // komponent samodzielny (nowe wersje — domyślnie)
  imports: [FormsModule],
  templateUrl: "./licznik.component.html",
  styleUrl: "./licznik.component.css",
})
export class LicznikComponent {
  licznik = 0;                               // pole klasy = stan komponentu
  imie = "";

  zwieksz(): void {
    this.licznik++;                          // zwykłe przypisanie — Angular sam odświeży widok
  }
}
```

```html
<!-- licznik.component.html -->
<h2>Witaj, {{ imie || "gościu" }}!</h2>
<input [(ngModel)]="imie" placeholder="Imię" />
<p>Kliknięto {{ licznik }} razy</p>
<button (click)="zwieksz()" [disabled]="licznik >= 10">+1</button>
```

Użycie w innym szablonie: `<app-licznik></app-licznik>` (z dodaniem `LicznikComponent` do `imports` rodzica).

## Wiązanie danych — cztery rodzaje

| Składnia | Kierunek | Przykład |
|---|---|---|
| `{{ wyrażenie }}` | klasa → widok (tekst) | `<p>{{ cena * ilosc }}</p>` |
| `[właściwość]="wyr"` | klasa → widok (atrybut/właściwość) | `<img [src]="adres">`, `[disabled]="!ok"`, `[class.aktywny]="wybrany"`, `[style.color]="kolor"` |
| `(zdarzenie)="metoda()"` | widok → klasa | `(click)="zapisz()"`, `(input)="szukaj($event)"`, `(keyup.enter)="dodaj()"` |
| `[(ngModel)]="pole"` | dwukierunkowe | `<input [(ngModel)]="imie">` (wymaga `FormsModule`) |

`$event` — obiekt zdarzenia, np. `(input)="tekst = $any($event.target).value"`.

## Sterowanie w szablonie

Nowa składnia (Angular 17+):

```html
@if (produkty.length > 0) {
  <ul>
    @for (p of produkty; track p.id) {
      <li [class.promocja]="p.promocja">{{ p.nazwa }} – {{ p.cena | currency:'PLN' }}</li>
    } @empty {
      <li>Brak produktów</li>
    }
  </ul>
} @else {
  <p>Ładowanie...</p>
}
```

Starsza składnia (dyrektywy strukturalne), wciąż bardzo częsta w materiałach:

```html
<ul *ngIf="produkty.length > 0; else pusto">
  <li *ngFor="let p of produkty; let i = index">{{ i + 1 }}. {{ p.nazwa }}</li>
</ul>
<ng-template #pusto><p>Brak produktów</p></ng-template>
```

**Potoki (pipes)** formatują wartości w szablonie: `{{ data | date:'dd.MM.yyyy' }}`, `{{ tekst | uppercase }}`, `{{ cena | currency:'PLN' }}`, `{{ 0.25 | percent }}`, `{{ obiekt | json }}`.

## Komunikacja między komponentami

```typescript
import { Component, EventEmitter, Input, Output } from "@angular/core";

@Component({
  selector: "app-zadanie",
  standalone: true,
  template: `
    <span>{{ tekst }}</span>
    <button (click)="usun.emit(id)">Usuń</button>`,
})
export class ZadanieComponent {
  @Input() tekst = "";                       // dane od rodzica (jak props)
  @Input() id = 0;
  @Output() usun = new EventEmitter<number>(); // zdarzenie do rodzica
}
```

```html
<!-- rodzic -->
<app-zadanie *ngFor="let z of zadania" [id]="z.id" [tekst]="z.tekst" (usun)="usunZadanie($event)"></app-zadanie>
```

Nowsze wersje: funkcje `input()` i `output()` oraz **sygnały** (`signal()`, `computed()`) do stanu reaktywnego.

## Serwisy, wstrzykiwanie zależności, HttpClient

```typescript
import { Injectable, inject } from "@angular/core";
import { HttpClient } from "@angular/common/http";
import { Observable } from "rxjs";

export interface Produkt { id: number; nazwa: string; cena: number; }

@Injectable({ providedIn: "root" })          // jeden obiekt na całą aplikację
export class ProduktyService {
  private http = inject(HttpClient);
  pobierz(): Observable<Produkt[]> {
    return this.http.get<Produkt[]>("/api/produkty");
  }
}

// w komponencie
export class ListaComponent implements OnInit {
  produkty: Produkt[] = [];
  private serwis = inject(ProduktyService);
  ngOnInit(): void {                         // hook cyklu życia — po utworzeniu
    this.serwis.pobierz().subscribe({
      next: (d) => (this.produkty = d),
      error: () => alert("Błąd pobierania"),
    });
  }
}
```

`HttpClient` zwraca **Observable** (biblioteka RxJS) — strumień, na który trzeba się **zasubskrybować** (`subscribe`) albo użyć potoku `| async` w szablonie. W `app.config.ts`: `provideHttpClient()`.

## Routing

```typescript
// app.routes.ts
export const routes: Routes = [
  { path: "", component: StartComponent },
  { path: "produkty/:id", component: ProduktComponent },
  { path: "**", component: NieZnalezionoComponent },
];
```

```html
<a routerLink="/produkty/5" routerLinkActive="aktywny">Produkt</a>
<router-outlet></router-outlet>
```

## Formularze i walidacja

- **szablonowe** (`ngModel`, atrybuty `required`, `minlength`, `#pole="ngModel"`, `pole.invalid && pole.touched`),
- **reaktywne** (`FormGroup`, `FormControl`, `Validators.required`, `Validators.email`) — logika w klasie, łatwiejsze testowanie.

```html
<input name="email" [(ngModel)]="email" required email #e="ngModel" />
@if (e.invalid && e.touched) { <p class="blad">Podaj poprawny e-mail</p> }
```

## Angular a React — najważniejsze różnice

| | Angular | React |
|---|---|---|
| Rodzaj | pełny **framework** (router, HTTP, formularze, testy w zestawie) | **biblioteka** widoku (router, HTTP — osobne pakiety) |
| Język | **TypeScript** (obowiązkowo) | JavaScript lub TypeScript |
| Uruchomienie | `ng serve`, port **4200** | `npm start`, port **3000** (CRA) / `npm run dev` 5173 (Vite) |
| Komponent | klasa + dekorator `@Component` + szablon HTML | funkcja zwracająca JSX |
| Szablon | HTML z dyrektywami (`@if`, `*ngFor`) | JSX (`&&`, `?:`, `map`) |
| Stan | pola klasy / sygnały, zwykłe przypisanie | `useState`, zmiana przez `setX` |
| Dwukierunkowe wiązanie | `[(ngModel)]` | ręcznie: `value` + `onChange` |
| Dane do dziecka | `@Input()` | props |
| Zdarzenie do rodzica | `@Output()` + `EventEmitter` | funkcja w props |
| Klasa CSS | `class`, `[class.x]` | `className` |
| HTTP | `HttpClient` (Observable) | `fetch` / axios (Promise) |
| Wstrzykiwanie zależności | wbudowane | brak (kontekst, biblioteki) |

## Na egzaminie

- `ng new nazwa`, **`ng serve` → port 4200**, `ng g c nazwa` — nowy komponent.
- Komponent: `@Component({ selector, templateUrl, styleUrl })` + klasa.
- Wiązania: `{{ }}`, `[właściwość]`, `(zdarzenie)`, `[(ngModel)]`.
- Pętla i warunek: `@for` / `@if` (lub `*ngFor` / `*ngIf`).
- Rodzic → dziecko `@Input()`, dziecko → rodzic `@Output()`.

## Sprawdź się

1. Na jakim porcie domyślnie działa serwer deweloperski Angulara, a na jakim Reacta (Create React App)?
2. Jak w szablonie Angulara wywołać metodę `zapisz()` po kliknięciu przycisku?
3. Jaki zapis zapewnia dwukierunkowe wiązanie pola tekstowego z polem klasy `nazwisko`?
4. Zapisz pętlę wyświetlającą elementy tablicy `uczniowie` (pole `imie`) jako `li` w starej składni dyrektyw.
5. Czym różni się `[disabled]="x"` od `disabled="x"`?

**Odpowiedzi:** 1. Angular — 4200, React (CRA) — 3000. 2. `<button (click)="zapisz()">`. 3. `<input [(ngModel)]="nazwisko">` (z zaimportowanym `FormsModule`). 4. `<li *ngFor="let u of uczniowie">{{ u.imie }}</li>`. 5. `[disabled]="x"` wiąże właściwość z wartością wyrażenia `x` z klasy; `disabled="x"` to zwykły atrybut z tekstem „x” (zawsze wyłączony).$t0$),
  ($t0$inf04-async-json$t0$, $t0$**W skrócie:** JavaScript działa w **jednym wątku**, więc operacje trwające dłużej (pobieranie danych z serwera, odczyt pliku, timer) są **asynchroniczne** — nie blokują strony, a wynik dostarczają później. Wynik operacji asynchronicznej reprezentuje **Promise** (obietnica) w jednym z trzech stanów: *pending*, *fulfilled*, *rejected*. Obsługuje się go metodami **`.then()` / `.catch()`** albo czytelniej słowami **`async` / `await`** z `try-catch`. Dane z serwera pobiera funkcja **`fetch`**, a przesyła się je w formacie **JSON** (`JSON.parse`, `JSON.stringify`, `response.json()`).

## Pętla zdarzeń — skąd asynchroniczność

```javascript
console.log("1");
setTimeout(() => console.log("2"), 0);
Promise.resolve().then(() => console.log("3"));
console.log("4");
// wynik: 1, 4, 3, 2
```

Kod synchroniczny wykonuje się do końca; potem silnik obsługuje **mikrozadania** (obietnice), a następnie **makrozadania** (timery, zdarzenia). Dlatego `setTimeout(…, 0)` wykona się po obietnicy.

![Animacja: zwykły kod wypisuje 1 i 4, potem mikrozadanie z obietnicy wypisuje 3, a na końcu makrozadanie z timera wypisuje 2](#wizualizacja-petla-zdarzen)

## Callback — styl dawny

```javascript
setTimeout(() => console.log("po sekundzie"), 1000);
przycisk.addEventListener("click", () => { /* ... */ });
```

Zagnieżdżanie wielu callbacków („callback hell”) jest nieczytelne — stąd obietnice.

## Promise

```javascript
const losuj = () =>
  new Promise((resolve, reject) => {
    setTimeout(() => {
      const x = Math.random();
      if (x > 0.2) resolve(x);              // sukces
      else reject(new Error("Pech!"));      // błąd
    }, 500);
  });

losuj()
  .then((wynik) => {
    console.log("Wylosowano", wynik);
    return wynik * 10;                       // przekazanie dalej
  })
  .then((razy10) => console.log(razy10))
  .catch((blad) => console.error(blad.message))
  .finally(() => console.log("koniec"));
```

| Stan | Znaczenie |
|---|---|
| **pending** | w toku |
| **fulfilled** | zakończona sukcesem — wywołuje `then` |
| **rejected** | zakończona błędem — wywołuje `catch` |

Wiele obietnic naraz:

| Metoda | Wynik |
|---|---|
| `Promise.all([p1, p2])` | czeka na **wszystkie**; błąd jednej = błąd całości |
| `Promise.allSettled([...])` | czeka na wszystkie, zwraca status każdej |
| `Promise.race([...])` | pierwsza zakończona (sukces lub błąd) |
| `Promise.any([...])` | pierwsza zakończona **sukcesem** |

## async / await

`async` przed funkcją sprawia, że **zawsze zwraca Promise**. `await` (tylko w funkcji `async` lub na najwyższym poziomie modułu) **czeka** na wynik obietnicy, nie blokując strony.

```javascript
async function pobierzUzytkownika(id) {
  try {
    const odp = await fetch(`https://jsonplaceholder.typicode.com/users/${id}`);
    if (!odp.ok) throw new Error(`Błąd HTTP ${odp.status}`);
    const dane = await odp.json();
    return dane;
  } catch (e) {
    console.error("Nie udało się pobrać:", e.message);
    return null;
  }
}

const u = await pobierzUzytkownika(1);
```

Równolegle zamiast po kolei:

```javascript
// po kolei — czas = suma
const a = await fetch("/api/a");
const b = await fetch("/api/b");

// równolegle — czas = najdłuższe żądanie
const [ra, rb] = await Promise.all([fetch("/api/a"), fetch("/api/b")]);
```

## fetch

```javascript
// GET
const odp = await fetch("/api/produkty");
const produkty = await odp.json();

// POST z danymi JSON
const nowy = await fetch("/api/produkty", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ nazwa: "Mysz", cena: 49.99 }),
});
if (!nowy.ok) throw new Error("Nie zapisano");

// PUT / DELETE
await fetch(`/api/produkty/${id}`, { method: "DELETE" });

// z tokenem
await fetch("/api/zamowienia", { headers: { Authorization: `Bearer ${token}` } });
```

**Ważne:** `fetch` odrzuca obietnicę **tylko przy błędzie sieci**. Odpowiedzi **404 i 500 to „sukces”** obietnicy — trzeba sprawdzić `odp.ok` (true dla 200–299) lub `odp.status`.

Obiekt `Response`: `ok`, `status`, `statusText`, `headers`, metody `json()`, `text()`, `blob()` — każda zwraca Promise.

**axios** — popularna biblioteka zamiast `fetch`: sama zamienia JSON i rzuca błąd przy statusach 4xx/5xx (`const { data } = await axios.get("/api/produkty")`).

## JSON

**JavaScript Object Notation** — tekstowy format wymiany danych.

```json
{
  "id": 1,
  "imie": "Ola",
  "aktywna": true,
  "oceny": [5, 4, 6],
  "adres": { "miasto": "Kraków", "kod": "30-001" },
  "telefon": null
}
```

Reguły: klucze **w podwójnych cudzysłowach**, napisy też w podwójnych, brak przecinka po ostatnim elemencie, brak komentarzy, brak funkcji i `undefined`. Typy: obiekt, tablica, napis, liczba, `true`/`false`, `null`. Daty przesyła się jako napisy (ISO 8601: `"2026-11-29T10:00:00Z"`).

```javascript
const obiekt = JSON.parse('{"imie":"Ola","wiek":17}');   // tekst → obiekt
const tekst = JSON.stringify(obiekt);                     // obiekt → tekst
const ladny = JSON.stringify(obiekt, null, 2);            // z wcięciami

localStorage.setItem("koszyk", JSON.stringify(koszyk));   // localStorage przechowuje tylko tekst
const koszyk2 = JSON.parse(localStorage.getItem("koszyk") ?? "[]");
```

`JSON.parse` niepoprawnego tekstu rzuca `SyntaxError` — przy danych z zewnątrz otaczaj go `try-catch`.

## Pobieranie danych w React

```javascript
import { useEffect, useState } from "react";

function ListaUzytkownikow() {
  const [dane, setDane] = useState([]);
  const [ladowanie, setLadowanie] = useState(true);
  const [blad, setBlad] = useState(null);

  useEffect(() => {
    const kontroler = new AbortController();          // anulowanie przy opuszczeniu komponentu

    async function pobierz() {
      try {
        const odp = await fetch("https://jsonplaceholder.typicode.com/users",
                                { signal: kontroler.signal });
        if (!odp.ok) throw new Error(`HTTP ${odp.status}`);
        setDane(await odp.json());
      } catch (e) {
        if (e.name !== "AbortError") setBlad(e.message);
      } finally {
        setLadowanie(false);
      }
    }
    pobierz();
    return () => kontroler.abort();
  }, []);                                             // raz po zamontowaniu

  if (ladowanie) return <p>Ładowanie...</p>;
  if (blad) return <p className="blad">Błąd: {blad}</p>;
  return (
    <ul>
      {dane.map((u) => <li key={u.id}>{u.name} — {u.email}</li>)}
    </ul>
  );
}
```

Funkcji przekazanej do `useEffect` **nie** oznacza się `async` (musi zwracać funkcję sprzątającą, a nie Promise) — dlatego wewnątrz definiuje się osobną funkcję asynchroniczną.

Trzy stany każdego pobierania: **ładowanie**, **błąd**, **dane** — interfejs powinien pokazać każdy z nich.

## Asynchroniczność w C# — dla porównania

```csharp
async Task<List<Produkt>> PobierzAsync()
{
    using var http = new HttpClient();
    return await http.GetFromJsonAsync<List<Produkt>>("https://api.example.com/produkty") ?? new();
}
```

`Task` w C# odpowiada `Promise` w JS, `async/await` działa analogicznie.

## Na egzaminie

- Promise: pending → fulfilled (`then`) / rejected (`catch`).
- `async` funkcja zwraca Promise; `await` czeka na wynik; błędy — `try-catch`.
- `fetch(url)` → `await odp.json()`; sprawdź `odp.ok` — 404 nie rzuca wyjątku.
- POST: `method`, `headers: {"Content-Type": "application/json"}`, `body: JSON.stringify(obj)`.
- `JSON.parse` (tekst → obiekt), `JSON.stringify` (obiekt → tekst).

## Sprawdź się

1. W jakiej kolejności zostaną wypisane liczby: `console.log(1); setTimeout(() => console.log(2)); console.log(3);`?
2. Serwer zwrócił 404. Czy `fetch` wywoła blok `catch`? Jak wykryć błąd?
3. Zapisz wywołanie `fetch` wysyłające obiekt `{ login: "ola" }` metodą POST jako JSON.
4. Który z zapisów jest poprawnym JSON-em: `{imie: 'Ola'}` czy `{"imie": "Ola"}`?
5. Dlaczego w `useEffect` nie pisze się `useEffect(async () => { ... })`?

**Odpowiedzi:** 1. 1, 3, 2. 2. Nie — obietnica się spełni; trzeba sprawdzić `odp.ok` lub `odp.status` i samemu rzucić błąd. 3. `fetch("/api/login", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ login: "ola" }) })`. 4. `{"imie": "Ola"}` — klucze i napisy muszą być w podwójnych cudzysłowach. 5. Funkcja `async` zwraca Promise, a `useEffect` oczekuje, że funkcja zwróci nic albo funkcję sprzątającą.$t0$),
  ($t0$inf04-backend-aspnet$t0$, $t0$**W skrócie:** **Node.js** to środowisko uruchomieniowe, które wykonuje JavaScript **poza przeglądarką** — na serwerze. **Express** to najpopularniejsza biblioteka do budowy serwera WWW w Node.js: pozwala w kilku linijkach powiedzieć „na żądanie `GET /api/produkty` odpowiedz taką listą w JSON”. Tak powstaje **backend** — **REST API**, z którego korzysta frontend (React, Angular, aplikacja mobilna). Najważniejsze pojęcia: **trasa** (metoda HTTP + ścieżka), obiekty **`req`** (żądanie) i **`res`** (odpowiedź), **middleware** (funkcje, przez które po kolei przechodzi każde żądanie), **kody statusu** HTTP oraz **CORS**, bez którego React z innego portu nie odczyta odpowiedzi.

## Pojęcia

| Pojęcie | Co znaczy |
|---|---|
| **Node.js** | silnik JavaScriptu (V8) poza przeglądarką; ma dostęp do plików, sieci, procesów — nie ma `document` ani `window` |
| **npm** | menedżer pakietów Node; `package.json` opisuje projekt i jego zależności, pakiety lądują w `node_modules` |
| **Express** | biblioteka do serwerów HTTP: trasy, middleware, odpowiedzi JSON |
| **trasa (route)** | metoda HTTP + ścieżka + funkcja obsługi, np. `app.get("/api/produkty", ...)` |
| **`req`** | żądanie: `req.params` (z adresu `/:id`), `req.query` (po `?`), `req.body` (treść, np. JSON), `req.headers` |
| **`res`** | odpowiedź: `res.json(...)`, `res.send(...)`, `res.status(404)`, `res.sendStatus(204)` |
| **middleware** | funkcja `(req, res, next)` wykonywana przed trasą: parsowanie JSON, logowanie, CORS, sprawdzanie logowania |
| **`next()`** | „przekaż żądanie dalej”; `next(blad)` przeskakuje do obsługi błędów |
| **REST** | styl API: zasób w adresie (`/api/produkty/5`), czynność w metodzie (GET, POST, PUT, DELETE) |
| **port** | „numer drzwi” serwera na komputerze; Express zwykle 3000 lub 5000, React (Vite) 5173, CRA 3000 |
| **CORS** | zgoda serwera na odczyt odpowiedzi przez stronę z innego pochodzenia (schemat + domena + port) |

## Przygotowanie projektu

```bash
node -v                      # czy Node jest zainstalowany (wersja LTS)
mkdir sklep-api && cd sklep-api
npm init -y                  # tworzy package.json
npm install express cors     # biblioteki serwera
node --watch server.js       # uruchomienie z restartem po każdej zmianie pliku
```

W `package.json` warto dopisać dwie rzeczy: `"type": "module"` (żeby używać `import` zamiast `require`) i skrypty uruchomieniowe:

```json
{
  "name": "sklep-api",
  "type": "module",
  "scripts": {
    "start": "node server.js",
    "dev": "node --watch server.js"
  },
  "dependencies": { "cors": "^2.8.5", "express": "^5.1.0" }
}
```

Teraz `npm run dev` uruchamia serwer w trybie deweloperskim. Katalogu `node_modules` **nie** wrzuca się do repozytorium (`.gitignore`) — odtworzy go `npm install` na podstawie `package.json`.

## Najprostszy serwer WWW

```javascript
// server.js
import express from "express";

const app = express();          // tworzy aplikację (serwer)
const PORT = 3000;

// trasa: GET http://localhost:3000/
app.get("/", (req, res) => {
  res.send("Witaj na serwerze Express!");
});

// trasa z JSON-em
app.get("/api/czas", (req, res) => {
  res.json({ teraz: new Date().toISOString() });
});

app.listen(PORT, () => {
  console.log(`Serwer działa na http://localhost:${PORT}`);
});
```

Co tu się dzieje, krok po kroku:

1. `express()` tworzy obiekt aplikacji.
2. `app.get(ścieżka, funkcja)` rejestruje **trasę**: gdy przyjdzie żądanie GET na tę ścieżkę, Express wywoła funkcję z `req` i `res`.
3. Funkcja **musi odpowiedzieć** (`res.send`, `res.json`, `res.sendStatus`…) — inaczej przeglądarka czeka w nieskończoność.
4. `app.listen(PORT)` otwiera port i serwer zaczyna nasłuchiwać. Proces Node **nie kończy się** — działa, dopóki go nie zatrzymasz (Ctrl+C).

`res.send("tekst")` wysyła tekst/HTML, `res.json(obiekt)` zamienia obiekt na JSON i ustawia nagłówek `Content-Type: application/json`.

## REST API — pełny przykład CRUD

```javascript
// server.js
import express from "express";
import cors from "cors";

const app = express();
app.use(cors({ origin: ["http://localhost:5173", "http://localhost:3001"] }));
app.use(express.json());                 // bez tego req.body jest undefined

let produkty = [
  { id: 1, nazwa: "Mysz", cena: 49.99 },
  { id: 2, nazwa: "Klawiatura", cena: 129 },
];
let nastepneId = 3;

// GET /api/produkty?max=100 — lista (z opcjonalnym filtrem)
app.get("/api/produkty", (req, res) => {
  const max = Number(req.query.max);
  const wynik = Number.isFinite(max) ? produkty.filter((p) => p.cena <= max) : produkty;
  res.json(wynik);
});

// GET /api/produkty/2 — jeden produkt
app.get("/api/produkty/:id", (req, res) => {
  const p = produkty.find((x) => x.id === Number(req.params.id));
  if (!p) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  res.json(p);
});

// POST /api/produkty — dodanie (dane w treści żądania)
app.post("/api/produkty", (req, res) => {
  const { nazwa, cena } = req.body ?? {};
  if (typeof nazwa !== "string" || nazwa.trim().length < 2 || typeof cena !== "number" || cena < 0) {
    return res.status(400).json({ blad: "Podaj nazwę (min. 2 znaki) i cenę ≥ 0" });
  }
  const nowy = { id: nastepneId++, nazwa: nazwa.trim(), cena };
  produkty.push(nowy);
  res.status(201).json(nowy);            // 201 Created + utworzony obiekt
});

// PUT /api/produkty/2 — zmiana
app.put("/api/produkty/:id", (req, res) => {
  const p = produkty.find((x) => x.id === Number(req.params.id));
  if (!p) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  const { nazwa, cena } = req.body ?? {};
  if (typeof nazwa === "string") p.nazwa = nazwa.trim();
  if (typeof cena === "number" && cena >= 0) p.cena = cena;
  res.json(p);
});

// DELETE /api/produkty/2 — usunięcie
app.delete("/api/produkty/:id", (req, res) => {
  const przed = produkty.length;
  produkty = produkty.filter((x) => x.id !== Number(req.params.id));
  if (produkty.length === przed) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  res.sendStatus(204);                   // 204 No Content — sukces bez treści
});

app.listen(3000, () => console.log("API: http://localhost:3000/api/produkty"));
```

Dane trzymane w tablicy **znikają po restarcie** serwera — w prawdziwej aplikacji zastępuje ją baza danych (niżej).

| Żądanie | Znaczenie | Typowa odpowiedź |
|---|---|---|
| `GET /api/produkty` | pobierz listę | 200 + tablica JSON |
| `GET /api/produkty/5` | pobierz jeden | 200 albo 404 |
| `POST /api/produkty` | utwórz | 201 + nowy obiekt, 400 przy złych danych |
| `PUT /api/produkty/5` | zmień | 200 (lub 204), 404 |
| `DELETE /api/produkty/5` | usuń | 204, 404 |

Pamiętaj: wszystko, co przychodzi w `req.params` i `req.query`, jest **tekstem** — `"5"`, nie `5`. Stąd `Number(req.params.id)` przed porównaniem z `===`.

## Middleware — jak żądanie przechodzi przez serwer

Każde żądanie idzie **po kolei** przez funkcje zarejestrowane `app.use(...)` i trasy — w **kolejności zapisu w pliku**. Middleware może: zmienić `req`/`res`, zakończyć żądanie odpowiedzią albo wywołać `next()` i oddać je dalej.

```javascript
// własny middleware — loguje każde żądanie
app.use((req, res, next) => {
  console.log(new Date().toLocaleTimeString(), req.method, req.url);
  next();                                // bez next() żądanie utknie tutaj
});

app.use(express.json());                 // parsuje JSON z treści do req.body
app.use(express.static("public"));       // pliki z katalogu public: /index.html, /style.css

// middleware tylko dla wybranej trasy — prosta „bramka”
function tylkoAdmin(req, res, next) {
  if (req.headers["x-rola"] !== "admin") return res.status(403).json({ blad: "Brak uprawnień" });
  next();
}
app.delete("/api/produkty/:id", tylkoAdmin, (req, res) => { /* ... */ });

// na końcu: nieznany adres → 404
app.use((req, res) => res.status(404).json({ blad: "Nie znaleziono" }));

// obsługa błędów — rozpoznawana po CZTERECH parametrach
app.use((err, req, res, next) => {
  console.error(err);
  res.status(500).json({ blad: "Błąd serwera" });   // bez szczegółów technicznych dla klienta
});
```

Wniosek z kolejności: `express.json()` musi być **przed** trasami, które czytają `req.body`; obsługa 404 i błędów — **po** wszystkich trasach. W Express 5 błąd rzucony w funkcji `async` (np. odrzucona obietnica z bazy) sam trafia do obsługi błędów.

## Router — porządek w większym projekcie

```javascript
// routes/produkty.js
import { Router } from "express";
const router = Router();

router.get("/", (req, res) => res.json([]));          // GET /api/produkty
router.get("/:id", (req, res) => res.json({ id: req.params.id }));

export default router;

// server.js
import produktyRouter from "./routes/produkty.js";
app.use("/api/produkty", produktyRouter);             // prefiks dla całego routera
```

## Połączenie z bazą danych (MySQL)

```javascript
// npm install mysql2
import mysql from "mysql2/promise";

const db = mysql.createPool({
  host: "localhost", user: "root", password: process.env.DB_HASLO, database: "sklep",
});

app.get("/api/produkty/:id", async (req, res) => {
  const [wiersze] = await db.query("SELECT id, nazwa, cena FROM produkty WHERE id = ?", [req.params.id]);
  if (wiersze.length === 0) return res.status(404).json({ blad: "Nie ma takiego produktu" });
  res.json(wiersze[0]);
});
```

Znak **`?`** to **parametr** — wartość jest przekazywana osobno, a nie doklejana do treści zapytania. To chroni przed **SQL injection**. Nigdy: `db.query("... WHERE id = " + req.params.id)`. Hasła i klucze trzymaj w **zmiennych środowiskowych** (`process.env`), nie w kodzie.

## Komunikacja z frontendem (React)

```javascript
// React — pobranie listy
useEffect(() => {
  fetch("http://localhost:3000/api/produkty")
    .then((odp) => odp.json())
    .then(setProdukty)
    .catch(() => setBlad("Serwer nie odpowiada"));
}, []);

// React — wysłanie formularza
const odp = await fetch("http://localhost:3000/api/produkty", {
  method: "POST",
  headers: { "Content-Type": "application/json" },     // bez tego express.json() nie odczyta treści
  body: JSON.stringify({ nazwa: "Mysz", cena: 49.99 }),
});
if (!odp.ok) {
  const { blad } = await odp.json();
  alert(blad);
}
```

**CORS** (Cross-Origin Resource Sharing): przeglądarka blokuje odczyt odpowiedzi z innego **pochodzenia**. `http://localhost:5173` (React) i `http://localhost:3000` (Express) różnią się portem, więc to **różne pochodzenia**. Rozwiązania:

- w Expressie pakiet `cors`: `app.use(cors({ origin: "http://localhost:5173" }))` — serwer dodaje nagłówek `Access-Control-Allow-Origin`;
- w trakcie developmentu **proxy** w Vite (`server.proxy` w `vite.config.js`: `"/api": "http://localhost:3000"`) — wtedy w React piszesz po prostu `fetch("/api/produkty")`.

Błąd CORS widać **w konsoli przeglądarki**, a nie na serwerze — serwer odpowiedział poprawnie, tylko przeglądarka nie oddała odpowiedzi skryptowi.

## Typowe błędy

| Objaw | Przyczyna |
|---|---|
| `req.body` jest `undefined` | brak `app.use(express.json())` albo brak nagłówka `Content-Type: application/json` w `fetch` |
| przeglądarka „kręci się” bez końca | trasa nie wywołała `res.send/json` ani `next()` |
| `Cannot GET /api/produkt` | literówka w ścieżce albo inna metoda (trasa jest `post`, a wysyłasz GET) |
| `EADDRINUSE: address already in use :::3000` | port zajęty — inny serwer już działa; zatrzymaj go albo zmień port |
| `Cannot use import statement outside a module` | brak `"type": "module"` w `package.json` |
| `Error [ERR_HTTP_HEADERS_SENT]` | dwie odpowiedzi na jedno żądanie — zabrakło `return` przed `res.status(404)...` |
| błąd CORS w konsoli | brak `cors()` w serwerze albo źle wpisany `origin` (inny port) |

## Na egzaminie

- Uruchomienie: `npm init -y`, `npm install express`, `node server.js` (lub `node --watch`); serwer na porcie podanym w `app.listen`.
- Szkielet: `const app = express()` → `app.use(express.json())` → trasy `app.get/post/put/delete` → `app.listen(port)`.
- Parametry: `req.params.id` (z `/:id`), `req.query.x` (z `?x=`), `req.body` (JSON) — z adresu zawsze przychodzi **tekst**.
- Odpowiedzi: `res.json()` 200, `res.status(201).json()` po utworzeniu, `res.sendStatus(204)` po usunięciu, `400` złe dane, `404` brak zasobu, `500` błąd serwera.
- Kolejność middleware ma znaczenie; obsługa błędów ma **4** parametry `(err, req, res, next)`.
- Frontend na innym porcie → **CORS** (`cors()`) albo proxy dewelopera.
- Zapytania SQL tylko z parametrami `?`.

## Sprawdź się

1. Napisz trasę, która dla `GET /api/uczniowie/7` zwróci ucznia o id 7 albo 404.
2. Serwer ma trasę `POST /api/produkty`, ale `req.body` zawsze jest `undefined`. Podaj dwie możliwe przyczyny.
3. Jaki kod statusu i jaką metodą `res` zwrócisz po poprawnym dodaniu nowego zasobu?
4. React na porcie 5173 dostaje w konsoli błąd CORS przy `fetch("http://localhost:3000/api/produkty")`. Co trzeba dodać w serwerze?
5. Czym różni się `req.params` od `req.query`? Podaj przykład adresu dla każdego.
6. Dlaczego middleware obsługujący 404 umieszcza się na samym końcu, po wszystkich trasach?
7. Co jest nie tak z zapytaniem `db.query("SELECT * FROM uczniowie WHERE id = " + req.params.id)`?

**Odpowiedzi:** 1. `app.get("/api/uczniowie/:id", (req, res) => { const u = uczniowie.find((x) => x.id === Number(req.params.id)); if (!u) return res.status(404).json({ blad: "Brak ucznia" }); res.json(u); });` 2. Brak `app.use(express.json())` przed trasą albo `fetch` nie wysyła nagłówka `Content-Type: application/json` (lub treść nie jest przepuszczona przez `JSON.stringify`). 3. 201 Created — `res.status(201).json(nowy)`. 4. Middleware CORS: `npm install cors`, `app.use(cors({ origin: "http://localhost:5173" }))` (przed trasami). 5. `req.params` to fragmenty ścieżki zdefiniowane w trasie (`/api/produkty/:id` → `/api/produkty/5`, `req.params.id === "5"`), `req.query` to parametry po znaku zapytania (`/api/produkty?max=100` → `req.query.max === "100"`). 6. Middleware wykonują się w kolejności zapisu — 404 na początku przechwyciłoby każde żądanie, zanim dotrze do właściwej trasy. 7. Dane użytkownika są doklejane do treści SQL — możliwy SQL injection; trzeba użyć parametru: `db.query("SELECT * FROM uczniowie WHERE id = ?", [req.params.id])`.$t0$),
  ($t0$inf04-funkcje-serwisu$t0$, $t0$**W skrócie:** podstawa programowa wymaga umiejętności tworzenia typowych elementów serwisów: **sklepu internetowego** (katalog produktów, wyszukiwarka i filtry, **koszyk**, zamówienie, płatność), **portalu** (artykuły, kategorie, komentarze, konta użytkowników, panel redakcji) i **serwisu rezerwacyjnego** (kalendarz dostępności, wybór terminu, blokada zajętych slotów, potwierdzenie). Wspólne dla wszystkich: model danych w bazie, API, logowanie z rolami, walidacja, bezpieczeństwo i ochrona danych osobowych (RODO).

## Sklep internetowy

### Funkcje

| Moduł | Funkcje |
|---|---|
| **Katalog** | lista produktów, kategorie, karta produktu (zdjęcia, opis, cena, dostępność), warianty (rozmiar, kolor) |
| **Wyszukiwanie** | po nazwie, filtry (cena od–do, kategoria, marka), sortowanie, **stronicowanie** |
| **Koszyk** | dodawanie, zmiana ilości, usuwanie, suma, kody rabatowe, zapamiętanie koszyka |
| **Zamówienie** | dane dostawy, wybór dostawy i płatności, podsumowanie, potwierdzenie e-mail |
| **Płatności** | bramka płatnicza (np. BLIK, karta, przelew online) — **dane kart obsługuje operator**, nie nasz serwer |
| **Konto klienta** | rejestracja, logowanie, historia zamówień, adresy |
| **Panel administratora** | produkty, stany magazynowe, zamówienia i ich statusy, klienci, raporty |
| **Prawo** | regulamin, polityka prywatności, prawo odstąpienia od umowy, zgody marketingowe |

### Model danych (uproszczony)

```text
Kategoria (Id, Nazwa, RodzicId)
Produkt (Id, Nazwa, Opis, Cena, StanMagazynowy, KategoriaId, Aktywny)
Uzytkownik (Id, Email, HasloHash, Rola)
Zamowienie (Id, UzytkownikId, Data, Status, Suma, AdresDostawy, SposobDostawy)
PozycjaZamowienia (Id, ZamowienieId, ProduktId, Ilosc, CenaJednostkowa)
```

**`CenaJednostkowa` w pozycji zamówienia** zapisuje cenę z chwili zakupu — zmiana ceny produktu później nie zmienia historycznych zamówień.

Statusy zamówienia: nowe → opłacone → w realizacji → wysłane → dostarczone (lub anulowane / zwrócone).

### Koszyk w React

```javascript
function useKoszyk() {
  const [koszyk, setKoszyk] = useState(() => {
    try { return JSON.parse(localStorage.getItem("koszyk")) ?? []; } catch { return []; }
  });

  useEffect(() => {
    localStorage.setItem("koszyk", JSON.stringify(koszyk));   // zapamiętanie między wizytami
  }, [koszyk]);

  const dodaj = (produkt) =>
    setKoszyk((k) => {
      const jest = k.find((p) => p.id === produkt.id);
      return jest
        ? k.map((p) => (p.id === produkt.id ? { ...p, ilosc: p.ilosc + 1 } : p))
        : [...k, { ...produkt, ilosc: 1 }];
    });

  const zmienIlosc = (id, ilosc) =>
    setKoszyk((k) => ilosc <= 0 ? k.filter((p) => p.id !== id)
                                : k.map((p) => (p.id === id ? { ...p, ilosc } : p)));

  const suma = koszyk.reduce((s, p) => s + p.cena * p.ilosc, 0);
  const liczba = koszyk.reduce((s, p) => s + p.ilosc, 0);
  return { koszyk, dodaj, zmienIlosc, suma, liczba };
}
```

**Bezpieczeństwo:** przy składaniu zamówienia klient wysyła tylko **identyfikatory i ilości**. Serwer sam pobiera **ceny z bazy**, sprawdza stany magazynowe, nalicza rabaty i sumę — cenie z przeglądarki nie wolno ufać. Zmniejszenie stanu magazynowego robi się w **transakcji**, by dwóch klientów nie kupiło ostatniej sztuki.

## Portal

| Moduł | Funkcje |
|---|---|
| **Treści** | artykuły z tytułem, zajawką, treścią, zdjęciem, autorem, datą publikacji, kategoriami i tagami |
| **Nawigacja** | menu kategorii, najnowsze, najpopularniejsze, archiwum, wyszukiwarka |
| **Użytkownicy** | rejestracja, profil, role: czytelnik, autor, redaktor, administrator |
| **Komentarze** | dodawanie, **moderacja**, zgłaszanie nadużyć, ochrona przed spamem |
| **Redakcja** | edytor treści, szkice, publikacja z datą, wersje |
| **SEO i udostępnianie** | przyjazne adresy (`/artykuly/nowy-telefon-recenzja`), metatagi, mapa strony, RSS |
| **Inne** | newsletter, powiadomienia, reklamy, statystyki |

Kluczowe kwestie:
- **treść od użytkowników (komentarze) koduje się przy wyświetlaniu** — ochrona przed XSS; edytor HTML z białą listą znaczników,
- **stronicowanie** list (`?strona=3`) zamiast wysyłania tysięcy artykułów naraz,
- pamięć podręczna (cache) dla popularnych stron,
- **przyjazny adres (slug)** generowany z tytułu: małe litery, myślniki, bez polskich znaków.

## Serwis rezerwacyjny

Przykłady: wizyty u lekarza lub fryzjera, sale, boiska, noclegi, bilety.

| Moduł | Funkcje |
|---|---|
| **Zasoby** | co rezerwujemy: pokój, stanowisko, specjalista, sala |
| **Dostępność** | godziny otwarcia, dni wolne, długość slotu, przerwy |
| **Kalendarz** | widok wolnych terminów, wybór daty i godziny |
| **Rezerwacja** | dane klienta, potwierdzenie, numer rezerwacji, e-mail/SMS |
| **Zarządzanie** | zmiana i **anulowanie** (z terminem), przypomnienia, lista oczekujących |
| **Płatność** | zaliczka, przedpłata, polityka zwrotów |
| **Panel** | grafik, blokowanie terminów, raport obłożenia |

### Najważniejszy problem: podwójna rezerwacja

Dwóch użytkowników jednocześnie wybiera ten sam wolny termin. Sprawdzenie „czy wolne” i zapis muszą być **atomowe**:
- ograniczenie **UNIQUE** w bazie (np. na parze zasób + początek slotu) — drugi zapis się nie powiedzie,
- lub **transakcja** z blokadą,
- lub tymczasowa **blokada terminu** na kilka minut podczas wypełniania formularza.

Sprawdzanie **nakładania się przedziałów czasu** (rezerwacje o różnej długości): dwa przedziały [A1, A2) i [B1, B2) nachodzą na siebie, gdy **A1 jest wcześniej niż B2 i B1 jest wcześniej niż A2**.

```sql
SELECT COUNT(*) FROM rezerwacje
WHERE zasob_id = @zasob
  AND poczatek < @nowyKoniec
  AND koniec > @nowyPoczatek;      -- > 0 oznacza kolizję
```

Strefy czasowe: przechowuj daty w **UTC**, wyświetlaj w czasie lokalnym użytkownika.

## Elementy wspólne każdego serwisu

| Obszar | Co zaplanować |
|---|---|
| **Architektura** | frontend (React/Angular) + API (ASP.NET Core / PHP / Node) + baza (MySQL / SQL Server) |
| **Użytkownicy** | rejestracja, logowanie, role, reset hasła |
| **Walidacja** | w formularzu (wygoda) i **na serwerze** (bezpieczeństwo) |
| **Bezpieczeństwo** | HTTPS, haszowanie haseł, zapytania parametryzowane, kodowanie wyjścia, CSRF, limity żądań |
| **RODO** | minimalizacja danych, zgody, polityka prywatności, prawo do usunięcia konta |
| **Dostępność i RWD** | działanie na telefonie, obsługa klawiaturą, kontrast, teksty alternatywne |
| **Wydajność** | stronicowanie, indeksy w bazie, cache, kompresja obrazów |
| **Powiadomienia** | e-mail (potwierdzenia, reset hasła), SMS |
| **Testy** | jednostkowe (logika koszyka, kolizje terminów), funkcjonalne (ścieżka zakupu), obciążeniowe |
| **Utrzymanie** | logi, kopie zapasowe bazy, monitorowanie błędów |

## Na egzaminie

- Sklep: katalog, filtry, **koszyk**, zamówienie, płatność, panel admina; ceny liczy **serwer**.
- Portal: artykuły, kategorie, komentarze z **moderacją**, role redakcyjne, stronicowanie.
- Rezerwacje: dostępne terminy, **zapobieganie podwójnej rezerwacji** (UNIQUE / transakcja).
- Wszędzie: logowanie z rolami, walidacja po obu stronach, HTTPS, RODO.

## Sprawdź się

1. Dlaczego w tabeli pozycji zamówienia zapisuje się cenę jednostkową, skoro cena jest w tabeli produktów?
2. Klient może zmienić w przeglądarce cenę produktu w koszyku na 1 zł. Jak temu zapobiec?
3. Jak zapobiec sytuacji, w której dwie osoby zarezerwują ten sam termin u fryzjera?
4. Podaj warunek nakładania się rezerwacji [10:00, 11:00) i [10:30, 11:30).
5. Wymień trzy role użytkowników typowe dla portalu informacyjnego.

**Odpowiedzi:** 1. Żeby zachować cenę z chwili zakupu — późniejsza zmiana ceny produktu nie może zmienić historycznych zamówień i faktur. 2. Serwer ignoruje cenę z przeglądarki: przyjmuje tylko identyfikatory i ilości, a ceny i sumę wylicza z bazy. 3. Atomowym zapisem: ograniczenie UNIQUE (zasób + termin) w bazie lub transakcja z blokadą, ewentualnie czasowa blokada terminu. 4. Nachodzą, bo 10:00 jest przed 11:30 i 10:30 jest przed 11:00 (A1 wcześniej niż B2 i B1 wcześniej niż A2). 5. Np. czytelnik, autor, redaktor (oraz administrator, moderator).$t0$),
  ($t0$inf04-jquery$t0$, $t0$**W skrócie:** **jQuery** to biblioteka JavaScript (od 2006 r.), która upraszcza **wybieranie elementów strony** selektorami CSS, **obsługę zdarzeń**, **manipulację DOM**, **animacje** i **zapytania AJAX**, a do tego ujednolicała różnice między dawnymi przeglądarkami. Podstawą jest funkcja **`$()`**: `$(".przycisk").on("click", ...)`. Dziś nowe projekty zwykle używają czystego JavaScriptu albo frameworków (React, Angular), ale jQuery wciąż działa na ogromnej liczbie stron (m.in. WordPress) i jest wymieniona w podstawie programowej — trzeba umieć ją czytać i używać.

## Dołączenie

```html
<!-- z CDN, przed własnym skryptem -->
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="skrypt.js"></script>
```

Albo `npm install jquery` i `import $ from "jquery";`.

## Gotowość dokumentu

```javascript
$(document).ready(function () {
  // kod uruchomi się, gdy DOM jest gotowy
});

// skrót
$(function () {
  // ...
});
```

Odpowiednik w czystym JS: `document.addEventListener("DOMContentLoaded", () => { ... })` (lub skrypt z atrybutem `defer`).

## Selektory

| jQuery | Wybiera | Czysty JavaScript |
|---|---|---|
| `$("#menu")` | element o id `menu` | `document.getElementById("menu")` |
| `$(".karta")` | elementy z klasą | `document.querySelectorAll(".karta")` |
| `$("p")` | wszystkie akapity | `document.querySelectorAll("p")` |
| `$("ul li:first")` | pierwszy `li` w liście | `document.querySelector("ul li")` |
| `$("input[type='text']")` | atrybut | `querySelectorAll("input[type='text']")` |
| `$("tr:even")` / `:odd` | wiersze parzyste/nieparzyste (rozszerzenie jQuery) | `:nth-child(odd)` |
| `$(this)` | element, który wywołał zdarzenie | `this` / `e.currentTarget` |

Wynik `$()` to **obiekt jQuery** (kolekcja) — metody działają na **wszystkich** wybranych elementach naraz, bez pętli:

```javascript
$(".karta").addClass("widoczna");          // dla każdej karty
```

## Manipulacja treścią i atrybutami

```javascript
$("#tytul").text("Nowy tytuł");            // ustaw tekst (bezpiecznie — bez interpretacji HTML)
const t = $("#tytul").text();              // odczytaj tekst
$("#box").html("<b>Pogrubione</b>");      // wstaw HTML — UWAGA na XSS przy danych użytkownika!
$("#imie").val();                          // wartość pola formularza
$("#imie").val("Ola");                     // ustaw wartość
$("img").attr("src", "nowy.png");          // atrybut
$("#zgoda").prop("checked");               // właściwość (checked, disabled, selected)
$("#zgoda").prop("checked", true);
$("#przycisk").prop("disabled", true);
```

`.text()` wstawia tekst dosłownie (znaczniki się nie wykonają), `.html()` interpretuje HTML — danych od użytkownika nie wstawia się przez `.html()`.

## Klasy i style

```javascript
$("#menu").addClass("otwarte");
$("#menu").removeClass("otwarte");
$("#menu").toggleClass("otwarte");
$("#menu").hasClass("otwarte");            // true/false
$("p").css("color", "red");
$("p").css({ fontSize: "18px", marginTop: "10px" });
const kolor = $("p").css("color");
```

## Struktura DOM

```javascript
$("ul").append("<li>na końcu</li>");
$("ul").prepend("<li>na początku</li>");
$("#akapit").after("<hr>");
$("#akapit").before("<h3>Nagłówek</h3>");
$(".reklama").remove();                    // usuń element
$("#lista").empty();                       // usuń zawartość

const li = $("<li>").text(nowyTekst).addClass("zadanie");   // bezpieczne tworzenie
$("#lista").append(li);

$(this).parent();  $(this).children();  $(this).closest(".karta");
$(this).siblings();  $(this).next();  $(this).find("span");
```

## Zdarzenia

```javascript
$("#przycisk").on("click", function () {
  $(this).toggleClass("aktywny");
});

$("#imie").on("keyup", function () {
  $("#licznik").text($(this).val().length + " znaków");
});

$("#formularz").on("submit", function (e) {
  e.preventDefault();
  if ($("#email").val().indexOf("@") === -1) {
    $("#blad").text("Niepoprawny e-mail").show();
    return;
  }
  // wysyłka
});

$(".karta").on("mouseenter", function () { $(this).addClass("podswietl"); })
           .on("mouseleave", function () { $(this).removeClass("podswietl"); });

// skróty: .click(fn), .change(fn), .focus(fn), .blur(fn), .hover(fnWejscie, fnWyjscie)
```

**Delegowanie zdarzeń** — dla elementów dodawanych później:

```javascript
$("#lista").on("click", ".usun", function () {
  $(this).closest("li").remove();           // działa także dla nowych pozycji listy
});
```

## Efekty i animacje

```javascript
$("#panel").hide();          $("#panel").show();       $("#panel").toggle();
$("#panel").fadeIn(400);     $("#panel").fadeOut("slow");
$("#panel").slideDown();     $("#panel").slideUp();    $("#panel").slideToggle();
$("#box").animate({ left: "200px", opacity: 0.5 }, 1000);
$("#komunikat").fadeIn().delay(2000).fadeOut();       // łańcuchowanie
```

Dziś animacje częściej robi się w CSS (`transition`, `animation`) — są płynniejsze.

## AJAX

```javascript
// GET z JSON
$.getJSON("/api/produkty", function (dane) {
  dane.forEach(function (p) {
    $("#lista").append($("<li>").text(p.nazwa + " – " + p.cena + " zł"));
  });
});

// pełna forma
$.ajax({
  url: "/api/produkty",
  method: "POST",
  contentType: "application/json",
  data: JSON.stringify({ nazwa: "Mysz", cena: 49.99 }),
  dataType: "json",
})
  .done(function (wynik) { alert("Zapisano, id: " + wynik.id); })
  .fail(function (xhr) { alert("Błąd: " + xhr.status); })
  .always(function () { $("#ladowanie").hide(); });

$("#wynik").load("fragment.html");        // wczytanie HTML do elementu
```

## Łańcuchowanie (chaining)

Większość metod zwraca ten sam obiekt jQuery, więc można je łączyć:

```javascript
$("#komunikat").text("Zapisano!").addClass("sukces").fadeIn().delay(1500).fadeOut();
```

## jQuery a nowoczesny JavaScript

| Zadanie | jQuery | Czysty JS |
|---|---|---|
| wybór | `$(".x")` | `document.querySelectorAll(".x")` |
| klasa | `.addClass("a")` | `el.classList.add("a")` |
| tekst | `.text("t")` | `el.textContent = "t"` |
| zdarzenie | `.on("click", f)` | `el.addEventListener("click", f)` |
| AJAX | `$.ajax`, `$.getJSON` | `fetch` |
| pokaż/ukryj | `.show()`, `.hide()` | `el.hidden = false`, klasy CSS |

| Zalety jQuery | Wady |
|---|---|
| krótki, czytelny zapis | dodatkowe ~30 KB |
| działa na kolekcjach bez pętli | bezpośrednia manipulacja DOM trudna w dużych aplikacjach |
| ogromna liczba wtyczek | nowoczesny JS i frameworki pokrywają te potrzeby |
| zgodność ze starymi przeglądarkami | **nie łączy się dobrze z Reactem/Angularem** (one same zarządzają DOM) |

## Na egzaminie

- `$(selektor)` — wybór elementów jak w CSS; `$(function () { ... })` — gotowość DOM.
- `.text()`, `.html()`, `.val()`, `.attr()`, `.css()`, `.addClass()`, `.toggleClass()`.
- `.on("click", fn)`; `$(this)` — element zdarzenia; delegowanie `.on("click", ".x", fn)`.
- Efekty: `.hide()`, `.show()`, `.fadeIn()`, `.slideToggle()`.
- AJAX: `$.ajax`, `$.getJSON` (dziś zwykle `fetch`).

## Sprawdź się

1. Jak w jQuery ustawić tekst „Witaj” w elemencie o id `powitanie`?
2. Jak odczytać wartość pola tekstowego `#email`?
3. Dlaczego do wstawiania tekstu wpisanego przez użytkownika używa się `.text()`, a nie `.html()`?
4. Przyciski „Usuń” są dodawane dynamicznie do listy `#lista`. Jak podpiąć zdarzenie, żeby działało także dla nowych przycisków?
5. Zapisz odpowiednik `$(".menu").addClass("otwarte")` w czystym JavaScripcie.

**Odpowiedzi:** 1. `$("#powitanie").text("Witaj");`. 2. `$("#email").val()`. 3. `.html()` interpretuje znaczniki, więc złośliwy tekst mógłby wykonać skrypt (XSS); `.text()` wstawia go dosłownie. 4. Delegowanie: `$("#lista").on("click", ".usun", function () { ... });`. 5. `document.querySelectorAll(".menu").forEach((el) => el.classList.add("otwarte"));`.$t0$),
  ($t0$inf04-logowanie$t0$, $t0$**W skrócie:** system logowania składa się z **rejestracji** (zapis użytkownika z **hasłem zahaszowanym** funkcją bcrypt/Argon2), **logowania** (porównanie podanego hasła ze skrótem, utworzenie sesji lub tokenu), **kontroli dostępu** do podstron i operacji (**autoryzacja**: role, uprawnienia, właściciel zasobu) oraz **wylogowania**. Kluczowa zasada: **każde chronione żądanie sprawdza serwer** — ukrycie przycisku czy przekierowanie w React to tylko wygoda, a nie zabezpieczenie.

## Elementy systemu

| Element | Zadanie |
|---|---|
| **Rejestracja** | walidacja danych, sprawdzenie unikalności loginu/e-maila, haszowanie hasła, zapis w bazie, często potwierdzenie e-maila |
| **Logowanie** | weryfikacja hasła, utworzenie sesji / wydanie tokenu, rejestracja zdarzenia |
| **Uwierzytelnianie** (authentication) | rozpoznanie użytkownika przy każdym żądaniu (ciasteczko sesji, token) |
| **Autoryzacja** (authorization) | decyzja, czy wolno wykonać operację (rola, właściciel) |
| **Wylogowanie** | unieważnienie sesji/tokenu, usunięcie ciasteczka |
| **Reset hasła** | jednorazowy, krótkotrwały link wysłany e-mailem |

## Przechowywanie haseł

```text
NIGDY:   haslo = "Kot123!"                       (jawny tekst)
NIGDY:   haslo = md5("Kot123!")                  (szybki skrót — łamany w sekundy)
NIGDY:   haslo = AES("Kot123!", klucz)           (szyfrowanie — da się odwrócić)
DOBRZE:  haslo = bcrypt("Kot123!", sól, koszt)   → $2b$12$Kx...  (wolny skrót z solą)
```

- **Funkcja skrótu** jest jednokierunkowa — z wyniku nie da się odzyskać hasła.
- **Sól** (losowa, inna dla każdego użytkownika, zapisana razem ze skrótem) sprawia, że takie same hasła mają różne skróty — nie działają gotowe tablice (*rainbow tables*).
- **Koszt** (liczba rund) celowo spowalnia obliczenia — utrudnia zgadywanie miliardów haseł.
- Algorytmy: **bcrypt**, **Argon2**, **PBKDF2**, scrypt.

```php
// PHP
$hash = password_hash($haslo, PASSWORD_DEFAULT);       // bcrypt z solą
if (password_verify($podane, $hashZBazy)) { /* OK */ }
```

```csharp
// C# (BCrypt.Net-Next); w ASP.NET Core Identity robi to PasswordHasher
string hash = BCrypt.Net.BCrypt.HashPassword(haslo);
bool ok = BCrypt.Net.BCrypt.Verify(podane, hash);
```

```javascript
// Node.js (bcrypt)
const hash = await bcrypt.hash(haslo, 12);
const ok = await bcrypt.compare(podane, hash);
```

## Przebieg logowania (serwer)

```csharp
[HttpPost("login")]
public async Task<IActionResult> Login(LoginDto dto)
{
    var u = await db.Uzytkownicy.SingleOrDefaultAsync(x => x.Email == dto.Email);

    // ten sam komunikat dla złego e-maila i złego hasła — nie zdradzamy, które konto istnieje
    if (u is null || !BCrypt.Net.BCrypt.Verify(dto.Haslo, u.HasloHash))
        return Unauthorized("Nieprawidłowy e-mail lub hasło");

    if (u.Zablokowany) return Forbid();

    string token = generator.Utworz(u.Id, u.Rola);      // JWT albo sesja/ciasteczko
    return Ok(new { token, u.Imie, u.Rola });
}
```

Dobre praktyki logowania:
- **jednakowy komunikat** dla nieznanego loginu i złego hasła,
- **ograniczenie prób** (blokada czasowa, rosnące opóźnienie, CAPTCHA po kilku błędach),
- tylko **HTTPS**,
- **MFA** (kod z aplikacji, SMS, klucz sprzętowy) dla kont wrażliwych,
- dziennik logowań (udane i nieudane, adres IP, czas) — bez zapisywania haseł,
- nowy identyfikator sesji po zalogowaniu.

## Kontrola dostępu do podstron i operacji

### Modele uprawnień

| Model | Opis | Przykład |
|---|---|---|
| **RBAC** (oparty na rolach) | użytkownik ma rolę, rola ma uprawnienia | uczeń, nauczyciel, administrator |
| oparty na uprawnieniach | konkretne prawa (`produkty.edytuj`) | panel sklepu |
| **właściciel zasobu** | dostęp tylko do własnych danych | „moje zamówienia” |
| ABAC (atrybuty) | reguły z atrybutów (dział, godzina, lokalizacja) | systemy firmowe |

### Po stronie serwera — obowiązkowo

```csharp
[Authorize]                                       // tylko zalogowani
[HttpGet("zamowienia/{id}")]
public async Task<IActionResult> Zamowienie(int id)
{
    int mojeId = int.Parse(User.FindFirst(ClaimTypes.NameIdentifier)!.Value);
    var z = await db.Zamowienia.FindAsync(id);
    if (z is null) return NotFound();
    if (z.UzytkownikId != mojeId && !User.IsInRole("Admin"))
        return Forbid();                          // cudze zamówienie → 403
    return Ok(z);
}

[Authorize(Roles = "Admin")]                      // tylko administrator
[HttpDelete("uzytkownicy/{id}")]
public async Task<IActionResult> UsunUzytkownika(int id) { /* ... */ }
```

```php
// PHP — na początku chronionej podstrony
session_start();
if (!isset($_SESSION['uzytkownik_id'])) {
    header('Location: logowanie.php');
    exit;                                        // bez exit kod strony wykona się dalej!
}
if ($_SESSION['rola'] !== 'admin') {
    http_response_code(403);
    exit('Brak uprawnień');
}
```

Typowa luka: **IDOR** — serwer sprawdza tylko, czy użytkownik jest zalogowany, a nie czy zasób (`/faktury/106`) należy do niego.

### Po stronie klienta — tylko wygoda

```javascript
// React: ukrycie trasy dla niezalogowanych
function Chroniona({ children, rola }) {
  const { uzytkownik } = useAuth();
  if (!uzytkownik) return <Navigate to="/logowanie" replace />;
  if (rola && uzytkownik.rola !== rola) return <p>Brak dostępu</p>;
  return children;
}

// ukrycie przycisku
{uzytkownik?.rola === "admin" && <button onClick={usun}>Usuń</button>}
```

Kod frontendu każdy może podejrzeć i zmienić w przeglądarce, a żądania wysłać ręcznie (Postman, `curl`). Dlatego **dane i operacje** musi chronić API.

## Formularz logowania w React

```javascript
function Logowanie() {
  const [email, setEmail] = useState("");
  const [haslo, setHaslo] = useState("");
  const [blad, setBlad] = useState("");
  const [wysylanie, setWysylanie] = useState(false);
  const navigate = useNavigate();

  const zaloguj = async (e) => {
    e.preventDefault();
    setBlad("");
    setWysylanie(true);
    try {
      const odp = await fetch("/api/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        credentials: "include",                    // wysyłanie/odbiór ciasteczek
        body: JSON.stringify({ email, haslo }),
      });
      if (odp.status === 401) { setBlad("Nieprawidłowy e-mail lub hasło"); return; }
      if (!odp.ok) { setBlad("Błąd serwera, spróbuj później"); return; }
      navigate("/panel");
    } finally {
      setWysylanie(false);
    }
  };

  return (
    <form onSubmit={zaloguj}>
      <input type="email" value={email} onChange={(e) => setEmail(e.target.value)}
             autoComplete="username" required />
      <input type="password" value={haslo} onChange={(e) => setHaslo(e.target.value)}
             autoComplete="current-password" required />
      {blad && <p className="blad">{blad}</p>}
      <button disabled={wysylanie}>{wysylanie ? "Logowanie..." : "Zaloguj"}</button>
    </form>
  );
}
```

`type="password"` ukrywa znaki, `autoComplete` pomaga menedżerom haseł.

## Wymagania wobec haseł (zalecenia współczesne)

- **długość ważniejsza niż złożoność** — min. 8, lepiej 12+ znaków, dopuszczalne długie frazy,
- sprawdzanie haseł z **wycieków** i słowników (np. „123456”, „haslo1”),
- brak wymuszania okresowej zmiany bez powodu,
- wskaźnik siły hasła w formularzu,
- zgoda na wklejanie (menedżery haseł).

## Logowanie przez zewnętrznego dostawcę

**OAuth 2.0 / OpenID Connect** — „Zaloguj przez Google / Microsoft / GitHub”. Aplikacja nie dostaje hasła, tylko potwierdzenie tożsamości od dostawcy. Mniej haseł do przechowywania, MFA po stronie dostawcy.

## Na egzaminie

- Hasła: **bcrypt/Argon2 z solą** (`password_hash` / `password_verify` w PHP), nigdy jawnie ani MD5.
- Uwierzytelnianie (kim jesteś, 401) a autoryzacja (co ci wolno, 403).
- Kontrola dostępu **na serwerze** przy każdym żądaniu; sprawdzanie właściciela zasobu.
- Ten sam komunikat dla złego loginu i hasła; limit prób; HTTPS.
- W PHP po `header('Location: ...')` zawsze `exit`.

## Sprawdź się

1. Dlaczego hasła haszuje się bcryptem, a nie MD5?
2. Do czego służy sól przy haszowaniu haseł?
3. Formularz logowania zwraca „Nie ma takiego użytkownika” albo „Złe hasło”. Co jest nie tak?
4. W aplikacji React przycisk „Usuń użytkownika” jest widoczny tylko dla admina. Czy to wystarczające zabezpieczenie?
5. Co się stanie w PHP, jeśli po `header('Location: login.php');` zabraknie `exit`?

**Odpowiedzi:** 1. MD5 jest bardzo szybki (łatwo sprawdzić miliardy haseł) i bez soli; bcrypt jest celowo wolny, ma regulowany koszt i sól. 2. Sprawia, że takie same hasła mają różne skróty — chroni przed tablicami tęczowymi i jednoczesnym łamaniem wielu kont. 3. Zdradza, które konta istnieją (enumeracja użytkowników) — powinien być jeden wspólny komunikat. 4. Nie — serwer musi sprawdzić rolę przy żądaniu usunięcia, bo żądanie można wysłać z pominięciem interfejsu. 5. Skrypt wykona się dalej i może wysłać chronioną treść, mimo nagłówka przekierowania.$t0$),
  ($t0$inf04-react-komponenty$t0$, $t0$**W skrócie:** **komponent** w React to funkcja JavaScript, która przyjmuje **props** (właściwości przekazane z zewnątrz, tylko do odczytu) i zwraca JSX. Dane, które zmieniają się w czasie (wpisany tekst, licznik, lista zadań), komponent trzyma w **stanie** tworzonym hookiem **`useState`**: `const [wartosc, setWartosc] = useState(poczatkowa)`. Zmiana stanu przez funkcję `set…` powoduje **ponowne wyrenderowanie** komponentu. Dane płyną **z góry na dół** (rodzic → dziecko przez props), a dziecko informuje rodzica o zdarzeniach przez przekazaną mu **funkcję**.

## Komponent funkcyjny

```javascript
// Powitanie.js
function Powitanie(props) {
  return <h2>Cześć, {props.imie}!</h2>;
}
export default Powitanie;

// krócej — destrukturyzacja props i wartość domyślna
function Powitanie({ imie, wiek = 18 }) {
  return <h2>Cześć, {imie}! Masz {wiek} lat.</h2>;
}
```

```javascript
// App.js
import Powitanie from "./Powitanie";

function App() {
  return (
    <div>
      <Powitanie imie="Ola" wiek={17} />
      <Powitanie imie="Jan" />
    </div>
  );
}
```

Zasady:
- nazwa komponentu **wielką literą**,
- komponent to **czysta funkcja** względem props — nie zmienia ich (props są **tylko do odczytu**),
- liczby, wartości logiczne, obiekty i funkcje przekazuje się w klamrach: `wiek={17}`, `aktywny={true}`, `onUsun={usun}`,
- jeden komponent na plik (zwyczajowo), `export default` i `import`.

### props.children

```javascript
function Karta({ tytul, children }) {
  return (
    <div className="karta">
      <h3>{tytul}</h3>
      {children}
    </div>
  );
}

<Karta tytul="Profil">
  <p>Treść karty</p>
  <button>Edytuj</button>
</Karta>
```

## Stan — useState

```javascript
import { useState } from "react";

function Licznik() {
  const [licznik, setLicznik] = useState(0);   // [aktualna wartość, funkcja zmieniająca]

  return (
    <div>
      <p>Kliknięto {licznik} razy</p>
      <button onClick={() => setLicznik(licznik + 1)}>+1</button>
      <button onClick={() => setLicznik(0)}>Zeruj</button>
    </div>
  );
}
```

Najważniejsze zasady:

1. **Nie zmieniaj stanu bezpośrednio** — `licznik++` albo `lista.push(x)` nie odświeży widoku. Zawsze `setLicznik(...)`.
2. Zmiana stanu jest **asynchroniczna** — tuż po `setLicznik(licznik + 1)` zmienna `licznik` ma jeszcze starą wartość.
3. Gdy nowy stan zależy od poprzedniego — **forma funkcyjna**: `setLicznik(prev => prev + 1)`.
4. Hooki wywołuje się **na najwyższym poziomie** komponentu — nie w pętli, warunku ani zagnieżdżonej funkcji.

```javascript
// trzy kliknięcia w jednym zdarzeniu
setLicznik(licznik + 1); setLicznik(licznik + 1);          // +1 (obie widzą tę samą wartość)
setLicznik(p => p + 1); setLicznik(p => p + 1);            // +2
```

### Stan z obiektem i tablicą — zawsze nowa kopia

```javascript
const [osoba, setOsoba] = useState({ imie: "", wiek: 0 });
setOsoba({ ...osoba, imie: "Ola" });                       // spread — kopia z jedną zmianą

const [zadania, setZadania] = useState([]);
setZadania([...zadania, { id: Date.now(), tekst: "Nowe", zrobione: false }]);   // dodanie
setZadania(zadania.filter((z) => z.id !== id));                                 // usunięcie
setZadania(zadania.map((z) => z.id === id ? { ...z, zrobione: !z.zrobione } : z)); // zmiana
```

React porównuje **referencje** — modyfikacja tej samej tablicy (`push`, `splice`, `sort`) nie zostanie zauważona.

## Przepływ danych — rodzic i dziecko

```javascript
function ListaZadan() {
  const [zadania, setZadania] = useState([
    { id: 1, tekst: "Nauczyć się Reacta", zrobione: false },
  ]);

  const przelacz = (id) =>
    setZadania(zadania.map((z) => (z.id === id ? { ...z, zrobione: !z.zrobione } : z)));
  const usun = (id) => setZadania(zadania.filter((z) => z.id !== id));

  return (
    <ul>
      {zadania.map((z) => (
        <Zadanie key={z.id} zadanie={z} onPrzelacz={przelacz} onUsun={usun} />
      ))}
    </ul>
  );
}

function Zadanie({ zadanie, onPrzelacz, onUsun }) {
  return (
    <li style={{ textDecoration: zadanie.zrobione ? "line-through" : "none" }}>
      <input type="checkbox" checked={zadanie.zrobione} onChange={() => onPrzelacz(zadanie.id)} />
      {zadanie.tekst}
      <button onClick={() => onUsun(zadanie.id)}>Usuń</button>
    </li>
  );
}
```

- **Stan trzymaj w najbliższym wspólnym rodzicu** komponentów, które go potrzebują („podnoszenie stanu”, *lifting state up*).
- Dziecko nie zmienia danych rodzica — wywołuje przekazaną funkcję (`onUsun`).

### Klucze (key) w listach

Każdy element listy z `map` potrzebuje unikalnego, **stałego** atrybutu `key` (najlepiej id z danych). Indeks tablicy jako klucz psuje stan przy usuwaniu i sortowaniu elementów. Brak klucza — ostrzeżenie w konsoli.

## Inne podstawowe hooki

| Hook | Do czego |
|---|---|
| `useState` | stan lokalny |
| `useEffect` | efekty uboczne: pobranie danych, timer, nasłuch zdarzeń, zapis do `localStorage` |
| `useRef` | odwołanie do elementu DOM (fokus) lub wartość bez ponownego renderowania |
| `useContext` | dane współdzielone bez przekazywania przez wiele poziomów (motyw, zalogowany użytkownik) |
| `useMemo`, `useCallback` | zapamiętanie kosztownych obliczeń / funkcji |
| `useReducer` | złożony stan zmieniany akcjami |

```javascript
import { useEffect, useRef, useState } from "react";

function Zegar() {
  const [czas, setCzas] = useState(new Date());
  useEffect(() => {
    const id = setInterval(() => setCzas(new Date()), 1000);
    return () => clearInterval(id);          // sprzątanie przy usunięciu komponentu
  }, []);                                    // [] — tylko po pierwszym renderze
  return <p>{czas.toLocaleTimeString()}</p>;
}

function Wyszukiwarka() {
  const pole = useRef(null);
  useEffect(() => pole.current.focus(), []);
  return <input ref={pole} placeholder="Szukaj..." />;
}
```

Tablica zależności `useEffect`: brak — po każdym renderze; `[]` — raz po zamontowaniu; `[x, y]` — gdy zmieni się `x` lub `y`.

## Renderowanie warunkowe

```javascript
{blad && <p className="blad">{blad}</p>}
{ladowanie ? <Spinner /> : <Tabela dane={dane} />}
{lista.length === 0 ? <p>Brak elementów</p> : <Lista elementy={lista} />}
```

Pułapka: `{liczba && <p>…</p>}` przy `liczba = 0` wyświetli **0**. Bezpieczniej `{liczba > 0 && …}`.

## Komponenty klasowe (dla rozpoznania)

Starszy zapis, spotykany w dawnym kodzie:

```javascript
class Licznik extends React.Component {
  state = { licznik: 0 };
  render() {
    return <button onClick={() => this.setState({ licznik: this.state.licznik + 1 })}>
      {this.state.licznik}
    </button>;
  }
}
```

Nowy kod pisze się funkcjami i hookami.

## Na egzaminie

- Komponent = funkcja zwracająca JSX, nazwa wielką literą.
- **props** — dane od rodzica, tylko do odczytu; **state** — dane komponentu, zmienne.
- `const [x, setX] = useState(poczatkowa);` — zmiana tylko przez `setX`.
- Tablice/obiekty w stanie: nowa kopia (`...spread`, `map`, `filter`).
- Listy: `map` + unikalny `key`.

## Sprawdź się

1. Czym różnią się props od stanu?
2. Dlaczego kod `zadania.push(nowe); setZadania(zadania);` może nie odświeżyć widoku? Jak go poprawić?
3. Zapisz komponent `Przycisk`, który wyświetla tekst przekazany w props `etykieta`.
4. Po co przy liście elementów atrybut `key`?
5. Jak przekazać z komponentu rodzica funkcję, którą dziecko wywoła po kliknięciu?

**Odpowiedzi:** 1. Props przekazuje rodzic i komponent ich nie zmienia; stan należy do komponentu i zmienia się przez funkcję `set…`, co powoduje ponowne renderowanie. 2. Bo to ta sama tablica (ta sama referencja) — React nie widzi zmiany; poprawnie `setZadania([...zadania, nowe]);`. 3. `function Przycisk({ etykieta }) { return <button>{etykieta}</button>; }`. 4. Pozwala Reactowi rozpoznać, który element listy się zmienił, dodał lub usunął, i poprawnie zaktualizować DOM. 5. Przez props, np. `<Dziecko onKlik={obsluz} />`, a w dziecku `onClick={onKlik}`.$t0$),
  ($t0$inf04-react-routing$t0$, $t0$**W skrócie:** aplikacja React to **SPA** — jedna strona HTML, której zawartość podmienia JavaScript. Żeby mieć wiele „podstron” z własnymi adresami (`/`, `/produkty`, `/produkty/5`, `/kontakt`), używa się **routera** — najczęściej biblioteki **React Router** (`npm install react-router-dom`). Router dopasowuje adres w pasku przeglądarki do **trasy (`Route`)** i wyświetla przypisany komponent, a linki **`Link`/`NavLink`** zmieniają adres **bez przeładowania** strony. Działają przyciski „Wstecz/Dalej”, zakładki i udostępnianie linków.

## Instalacja i konfiguracja

```bash
npm install react-router-dom
```

```javascript
// main.jsx / index.js
import { BrowserRouter } from "react-router-dom";

root.render(
  <BrowserRouter>
    <App />
  </BrowserRouter>
);
```

```javascript
// App.jsx
import { Routes, Route, Link, NavLink } from "react-router-dom";
import Start from "./strony/Start";
import Produkty from "./strony/Produkty";
import Produkt from "./strony/Produkt";
import Kontakt from "./strony/Kontakt";
import NieZnaleziono from "./strony/NieZnaleziono";

function App() {
  return (
    <>
      <nav>
        <NavLink to="/">Start</NavLink>
        <NavLink to="/produkty">Produkty</NavLink>
        <NavLink to="/kontakt">Kontakt</NavLink>
      </nav>

      <main>
        <Routes>
          <Route path="/" element={<Start />} />
          <Route path="/produkty" element={<Produkty />} />
          <Route path="/produkty/:id" element={<Produkt />} />   {/* parametr w adresie */}
          <Route path="/kontakt" element={<Kontakt />} />
          <Route path="*" element={<NieZnaleziono />} />         {/* każdy inny adres — 404 */}
        </Routes>
      </main>
    </>
  );
}
```

| Element | Rola |
|---|---|
| `BrowserRouter` | obejmuje aplikację, korzysta z historii przeglądarki (History API) |
| `Routes` | wybiera **pierwszą pasującą** trasę |
| `Route path element` | adres → komponent |
| `Link to` | link wewnętrzny bez przeładowania strony |
| `NavLink` | `Link` z klasą `active` dla bieżącej strony (podświetlenie w menu) |
| `Navigate` | przekierowanie w JSX |
| `Outlet` | miejsce na trasę zagnieżdżoną |

**Nie używaj `<a href="/kontakt">`** do nawigacji wewnętrznej — przeładowuje całą aplikację i gubi stan. `<a>` tylko do adresów zewnętrznych.

## Parametry w adresie

```javascript
import { useParams, Link } from "react-router-dom";

function Produkty() {
  const produkty = [{ id: 1, nazwa: "Mysz" }, { id: 2, nazwa: "Klawiatura" }];
  return (
    <ul>
      {produkty.map((p) => (
        <li key={p.id}><Link to={`/produkty/${p.id}`}>{p.nazwa}</Link></li>
      ))}
    </ul>
  );
}

function Produkt() {
  const { id } = useParams();            // z adresu /produkty/:id — zawsze NAPIS
  const [produkt, setProdukt] = useState(null);

  useEffect(() => {
    fetch(`/api/produkty/${id}`)
      .then((r) => r.json())
      .then(setProdukt);
  }, [id]);                              // ponowne pobranie przy zmianie id

  if (!produkt) return <p>Ładowanie...</p>;
  return <h2>{produkt.nazwa}</h2>;
}
```

### Parametry zapytania (query string)

```javascript
import { useSearchParams } from "react-router-dom";

function Szukaj() {
  const [params, setParams] = useSearchParams();
  const fraza = params.get("q") ?? "";             // /szukaj?q=mysz
  return <input value={fraza} onChange={(e) => setParams({ q: e.target.value })} />;
}
```

## Nawigacja z kodu

```javascript
import { useNavigate } from "react-router-dom";

function Logowanie() {
  const navigate = useNavigate();
  const zaloguj = async (e) => {
    e.preventDefault();
    // ... sprawdzenie danych
    navigate("/panel");                 // przejście po udanym logowaniu
    // navigate(-1);                    // wstecz
    // navigate("/", { replace: true }); // bez wpisu w historii
  };
  return <form onSubmit={zaloguj}>{/* ... */}</form>;
}
```

`useLocation()` zwraca bieżący adres (`pathname`, `search`, `state`).

## Układ wspólny i trasy zagnieżdżone

```javascript
function Uklad() {
  return (
    <>
      <header>Mój sklep</header>
      <nav>{/* NavLinki */}</nav>
      <Outlet />                         {/* tu pojawi się podstrona */}
      <footer>© 2026</footer>
    </>
  );
}

<Routes>
  <Route path="/" element={<Uklad />}>
    <Route index element={<Start />} />              {/* "/" */}
    <Route path="produkty" element={<Produkty />} /> {/* "/produkty" */}
    <Route path="panel" element={<Panel />}>
      <Route path="zamowienia" element={<Zamowienia />} />   {/* "/panel/zamowienia" */}
    </Route>
  </Route>
</Routes>
```

## Trasy chronione (wymagające logowania)

```javascript
function Chroniona({ children }) {
  const { uzytkownik } = useAuth();           // np. z kontekstu
  if (!uzytkownik) return <Navigate to="/logowanie" replace />;
  return children;
}

<Route path="/panel" element={<Chroniona><Panel /></Chroniona>} />
```

To tylko **wygoda interfejsu** — dane z panelu i tak musi chronić **serwer** (API sprawdza token przy każdym żądaniu).

## Styl aktywnego linku

```javascript
<NavLink to="/kontakt" className={({ isActive }) => (isActive ? "link aktywny" : "link")}>
  Kontakt
</NavLink>
```

## Odświeżenie strony na serwerze

Przy wdrożeniu SPA wejście bezpośrednio na `/produkty/5` trafia do **serwera**, który nie ma takiego pliku → 404. Serwer trzeba skonfigurować tak, by każdy nieznany adres zwracał `index.html` (*fallback*), a dalej trasę obsłuży router. Alternatywa bez konfiguracji: `HashRouter` (adresy `/#/produkty`).

## Inne rozwiązania

- **Next.js** — framework na Reakcie z routingiem opartym na plikach (`app/produkty/page.jsx`) i renderowaniem po stronie serwera,
- **Angular** — wbudowany `RouterModule`, `routerLink`, `router-outlet`,
- **Vue** — Vue Router.

## Aplikacja wielostronicowa (MPA) a SPA

| | MPA (klasyczna) | SPA (React z routerem) |
|---|---|---|
| Przejście między stronami | serwer zwraca nowy dokument HTML | JavaScript podmienia widok |
| Przeładowanie | tak | nie |
| Pierwsze ładowanie | szybkie | wolniejsze (cały JS) |
| Kolejne przejścia | wolniejsze | bardzo szybkie |
| SEO | łatwe | wymaga dodatkowych zabiegów (SSR, prerendering) |
| Przykład | PHP, ASP.NET MVC | React, Angular, Vue |

## Na egzaminie

- `npm install react-router-dom`; aplikacja w `BrowserRouter`.
- `Routes` + `Route path="/x" element={<X />}`; `path="*"` — strona 404.
- Linki wewnętrzne: `Link to` / `NavLink` (nie `a href`).
- Parametr `:id` w ścieżce → `useParams()`; przejście z kodu → `useNavigate()`.
- Wspólny układ: trasa nadrzędna z `Outlet`.

## Sprawdź się

1. Dlaczego w aplikacji React do nawigacji wewnętrznej używa się `Link`, a nie `a href`?
2. Zapisz trasę wyświetlającą komponent `Uczen` pod adresem `/uczniowie/12` (dla dowolnego numeru).
3. Jak w komponencie `Uczen` odczytać numer z adresu?
4. Jak po poprawnym zapisaniu formularza przenieść użytkownika na stronę `/lista`?
5. Do czego służy trasa `path="*"`?

**Odpowiedzi:** 1. `a href` przeładowuje całą stronę (utrata stanu, wolniej), `Link` zmienia adres i widok bez przeładowania. 2. `<Route path="/uczniowie/:id" element={<Uczen />} />`. 3. `const { id } = useParams();` (wartość jest napisem — w razie potrzeby `Number(id)`). 4. `const navigate = useNavigate();` i `navigate("/lista");`. 5. Dopasowuje każdy adres, który nie pasuje do innych tras — wyświetla stronę „nie znaleziono” (404).$t0$),
  ($t0$inf04-react-start$t0$, $t0$**W skrócie:** **React** to biblioteka JavaScript do budowania interfejsów z **komponentów**. Projekt tworzy się narzędziem (**Vite**: `npm create vite@latest`, starsze **Create React App**: `npx create-react-app`), które przygotowuje strukturę, zależności i **serwer deweloperski** z automatycznym odświeżaniem. W Create React App serwer startuje poleceniem **`npm start`** na porcie **3000** (`http://localhost:3000`), w Vite — **`npm run dev`** na porcie **5173**. Potrzebny jest **Node.js** z menedżerem pakietów **npm**. Kod pisze się w **JSX** — składni łączącej JavaScript ze znacznikami podobnymi do HTML.

## Wymagania

- **Node.js** (wersja LTS) — środowisko uruchamiania JavaScriptu poza przeglądarką; razem z nim instaluje się **npm**.
- Edytor: **Visual Studio Code** (rozszerzenia: ES7+ React snippets, Prettier, ESLint).
- Przeglądarka z narzędziami deweloperskimi (`F12`) i rozszerzeniem **React Developer Tools**.

```bash
node -v      # sprawdzenie wersji Node.js
npm -v       # wersja npm
```

## Tworzenie projektu

**Create React App** (często w materiałach egzaminacyjnych):

```bash
npx create-react-app moja-aplikacja     # nazwa małymi literami, bez spacji
cd moja-aplikacja
npm start                               # serwer deweloperski: http://localhost:3000
```

**Vite** (obecnie zalecany, szybszy):

```bash
npm create vite@latest moja-aplikacja -- --template react
cd moja-aplikacja
npm install                             # pobranie zależności do node_modules
npm run dev                             # http://localhost:5173
```

Zmiana portu: w CRA zmienna środowiskowa `PORT=3001`, w Vite opcja `server.port` w `vite.config.js` albo `npm run dev -- --port 3000`.

## Polecenia npm

| Polecenie | Działanie |
|---|---|
| `npm install` (`npm i`) | instaluje zależności z `package.json` |
| `npm install axios` | dodaje pakiet do projektu |
| `npm install -D eslint` | zależność tylko deweloperska |
| `npm start` | serwer deweloperski (CRA) |
| `npm run dev` | serwer deweloperski (Vite) |
| `npm run build` | **wersja produkcyjna** w katalogu `build/` (CRA) lub `dist/` (Vite) |
| `npm test` | testy (CRA: Jest) |
| `npm run preview` | podgląd wersji produkcyjnej (Vite) |

## Struktura projektu (Create React App)

```text
moja-aplikacja/
├── node_modules/        — pobrane biblioteki (NIE do repozytorium)
├── public/
│   └── index.html       — jedyny plik HTML: zawiera div id="root"
├── src/
│   ├── index.js         — punkt wejścia: montuje komponent App w #root
│   ├── App.js           — główny komponent
│   ├── App.css          — style komponentu
│   └── App.test.js      — przykładowy test
├── package.json         — nazwa, skrypty, zależności
└── package-lock.json    — dokładne wersje zależności
```

W Vite `index.html` leży w katalogu głównym, a punkt wejścia to `src/main.jsx`.

```javascript
// src/index.js
import React from "react";
import ReactDOM from "react-dom/client";
import App from "./App";

const root = ReactDOM.createRoot(document.getElementById("root"));
root.render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
```

```javascript
// src/App.js
import "./App.css";

function App() {
  const imie = "Ola";
  return (
    <div className="App">
      <h1>Witaj, {imie}!</h1>
      <p>2 + 2 = {2 + 2}</p>
    </div>
  );
}

export default App;
```

React to **SPA** (Single Page Application): przeglądarka pobiera jeden plik HTML, a cały interfejs buduje i podmienia JavaScript — bez przeładowania strony.

## JSX — zasady

JSX wygląda jak HTML, ale to JavaScript (kompilowany do wywołań `React.createElement`).

| Zasada | Przykład |
|---|---|
| komponent zwraca **jeden** element nadrzędny (lub fragment) | `<>...</>` |
| `class` → **`className`** | `<div className="karta">` |
| `for` → **`htmlFor`** | `<label htmlFor="imie">` |
| wyrażenia JS w **klamrach** | `{wynik}`, `{a + b}`, `{lista.length}` |
| każdy znacznik **zamknięty** | `<img src={logo} alt="logo" />`, `<br />`, `<input />` |
| atrybuty i zdarzenia w **camelCase** | `onClick`, `onChange`, `tabIndex` |
| styl inline jako **obiekt** | `style={{ color: "red", fontSize: 20 }}` |
| komentarz | `{/* komentarz */}` |
| nazwy komponentów **wielką literą** | `<Licznik />` (małą — traktowane jak znacznik HTML) |

```javascript
function Karta() {
  const zalogowany = true;
  const produkty = ["Mysz", "Klawiatura"];
  return (
    <>
      {zalogowany ? <p>Witaj ponownie</p> : <button>Zaloguj</button>}
      {produkty.length > 0 && <p>Masz {produkty.length} produkty</p>}
      <ul>
        {produkty.map((p) => <li key={p}>{p}</li>)}
      </ul>
    </>
  );
}
```

Instrukcji `if` i `for` nie można wstawić wprost w JSX — używa się operatora `?:`, `&&` i metody `map`.

## Style

- plik CSS importowany w komponencie: `import "./App.css";` (style globalne),
- **CSS Modules**: `import styles from "./Karta.module.css";` → `className={styles.tytul}` (style lokalne),
- styl inline: `style={{ backgroundColor: kolor }}` — właściwości w camelCase, wartości jako napisy lub liczby (px),
- biblioteki: Bootstrap (`npm install bootstrap` + import CSS), Tailwind, MUI.

Obrazy: `import logo from "./logo.png";` i `<img src={logo} alt="Logo" />` albo plik w `public/` i ścieżka `/logo.png`.

## Wersja produkcyjna i wdrożenie

`npm run build` tworzy zoptymalizowane, zminimalizowane pliki statyczne (HTML, JS, CSS). Można je umieścić na dowolnym serwerze WWW lub w usługach typu Netlify, Vercel, GitHub Pages. Serwer deweloperski (`npm start`) **nie** służy do produkcji.

## Narzędzia deweloperskie

- `F12` → **Konsola** (błędy JS, `console.log`), **Sieć** (żądania `fetch`), **Elementy**,
- **React Developer Tools** → zakładki *Components* (drzewo komponentów, props, stan) i *Profiler*,
- błędy kompilacji wyświetlają się w przeglądarce (nakładka) i w terminalu.

## Na egzaminie

- Node.js + npm; projekt: `npx create-react-app nazwa` lub `npm create vite@latest`.
- **`npm start` → port 3000** (CRA); `npm run dev` → 5173 (Vite).
- `npm install` pobiera zależności, `npm run build` — wersja produkcyjna.
- JSX: `className`, `htmlFor`, `{wyrażenie}`, zamknięte znaczniki, jeden element nadrzędny.
- Zrzut ekranu z przeglądarki z adresem `localhost:3000`.

## Sprawdź się

1. Jakim poleceniem uruchomisz serwer deweloperski w projekcie Create React App i pod jakim adresem będzie dostępny?
2. Co zawiera katalog `node_modules` i czy dodaje się go do repozytorium?
3. Jak w JSX nadać elementowi klasę CSS `przycisk`?
4. Popraw błąd: `return (<h1>Tytuł</h1><p>Treść</p>);`.
5. Jak wyświetlić listę napisów z tablicy `imiona` jako elementy `li`?

**Odpowiedzi:** 1. `npm start`, `http://localhost:3000`. 2. Pobrane pakiety (zależności); nie — odtwarza się je poleceniem `npm install` (katalog jest w `.gitignore`). 3. `className="przycisk"`. 4. Opakować w jeden element: `return (<><h1>Tytuł</h1><p>Treść</p></>);`. 5. `{imiona.map((i) => <li key={i}>{i}</li>)}` wewnątrz `ul`.$t0$),
  ($t0$inf04-react-zdarzenia$t0$, $t0$**W skrócie:** zdarzenia w React podpina się atrybutami w **camelCase** z przekazaną **funkcją** (nie jej wywołaniem): `onClick={obsluz}`, `onChange={(e) => setImie(e.target.value)}`. Pola formularza są zwykle **kontrolowane** — ich wartość pochodzi ze stanu (`value={imie}`), a każda zmiana aktualizuje stan. Wysłanie formularza obsługuje się w `onSubmit` z **`e.preventDefault()`** (bez przeładowania strony). **Walidację** robi się w komponencie: sprawdza wartości stanu, zapisuje komunikaty błędów w stanie i wyświetla je przy polach.

## Podpinanie zdarzeń

```javascript
function Przyciski() {
  const powitaj = () => alert("Cześć!");
  const pokaz = (imie) => alert("Cześć, " + imie);

  return (
    <>
      <button onClick={powitaj}>OK</button>                  {/* przekazanie funkcji */}
      <button onClick={() => pokaz("Ola")}>Z parametrem</button> {/* funkcja strzałkowa */}
      {/* BŁĄD: onClick={powitaj()} — wywołałoby funkcję od razu przy renderze */}
    </>
  );
}
```

| Zdarzenie | Kiedy |
|---|---|
| `onClick`, `onDoubleClick` | kliknięcie |
| `onChange` | zmiana wartości pola (w React — **przy każdym znaku**, nie dopiero po opuszczeniu pola) |
| `onInput` | wpisanie znaku |
| `onSubmit` | wysłanie formularza |
| `onFocus`, `onBlur` | uzyskanie / utrata fokusu |
| `onKeyDown`, `onKeyUp` | klawiatura (`e.key === "Enter"`) |
| `onMouseEnter`, `onMouseLeave`, `onMouseMove` | mysz |
| `onScroll` | przewijanie |

Obiekt zdarzenia (`e`) to **SyntheticEvent** — jednolity dla wszystkich przeglądarek: `e.target` (element), `e.target.value`, `e.target.checked`, `e.key`, `e.preventDefault()`, `e.stopPropagation()`.

## Pola kontrolowane

```javascript
import { useState } from "react";

function Formularz() {
  const [imie, setImie] = useState("");
  const [zgoda, setZgoda] = useState(false);
  const [klasa, setKlasa] = useState("3a");
  const [plec, setPlec] = useState("");

  return (
    <form>
      <input value={imie} onChange={(e) => setImie(e.target.value)} />

      <input type="checkbox" checked={zgoda} onChange={(e) => setZgoda(e.target.checked)} />

      <select value={klasa} onChange={(e) => setKlasa(e.target.value)}>
        <option value="3a">3a</option>
        <option value="4a">4a</option>
      </select>

      <label>
        <input type="radio" name="plec" value="K" checked={plec === "K"}
               onChange={(e) => setPlec(e.target.value)} /> K
      </label>
      <label>
        <input type="radio" name="plec" value="M" checked={plec === "M"}
               onChange={(e) => setPlec(e.target.value)} /> M
      </label>

      <textarea value={imie} onChange={(e) => setImie(e.target.value)} />
    </form>
  );
}
```

- tekst, select, textarea — `value` + `e.target.value`,
- checkbox — **`checked`** + `e.target.checked`,
- radio — `checked={stan === wartosc}`,
- liczba z pola: `Number(e.target.value)` lub `parseFloat` (`value` zawsze jest napisem!).

Pole z `value`, ale bez `onChange`, jest **tylko do odczytu** (React wypisze ostrzeżenie).

### Jeden stan dla całego formularza

```javascript
const [dane, setDane] = useState({ imie: "", email: "", wiek: "" });

const zmien = (e) => {
  const { name, value } = e.target;
  setDane((d) => ({ ...d, [name]: value }));      // klucz z atrybutu name
};

<input name="imie" value={dane.imie} onChange={zmien} />
<input name="email" type="email" value={dane.email} onChange={zmien} />
```

## Wysłanie formularza i walidacja

```javascript
function Rejestracja() {
  const [dane, setDane] = useState({ login: "", email: "", haslo: "", haslo2: "", wiek: "" });
  const [bledy, setBledy] = useState({});
  const [wyslano, setWyslano] = useState(false);

  const zmien = (e) => setDane({ ...dane, [e.target.name]: e.target.value });

  const waliduj = (d) => {
    const b = {};
    if (d.login.trim().length < 3) b.login = "Login musi mieć co najmniej 3 znaki";
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(d.email)) b.email = "Niepoprawny adres e-mail";
    if (d.haslo.length < 8) b.haslo = "Hasło musi mieć min. 8 znaków";
    else if (!/\d/.test(d.haslo)) b.haslo = "Hasło musi zawierać cyfrę";
    if (d.haslo2 !== d.haslo) b.haslo2 = "Hasła nie są identyczne";
    const w = Number(d.wiek);
    if (!Number.isInteger(w) || w < 13 || w > 120) b.wiek = "Wiek 13–120";
    return b;
  };

  const wyslij = (e) => {
    e.preventDefault();                       // bez przeładowania strony!
    const b = waliduj(dane);
    setBledy(b);
    if (Object.keys(b).length === 0) {
      setWyslano(true);
      console.log("Wysyłam", dane);          // np. fetch do API
    }
  };

  if (wyslano) return <p>Dziękujemy za rejestrację, {dane.login}!</p>;

  return (
    <form onSubmit={wyslij} noValidate>
      <label htmlFor="login">Login</label>
      <input id="login" name="login" value={dane.login} onChange={zmien}
             onBlur={() => setBledy(waliduj(dane))} />
      {bledy.login && <p className="blad">{bledy.login}</p>}

      <label htmlFor="email">E-mail</label>
      <input id="email" name="email" type="email" value={dane.email} onChange={zmien} />
      {bledy.email && <p className="blad">{bledy.email}</p>}

      <input name="haslo" type="password" value={dane.haslo} onChange={zmien} placeholder="Hasło" />
      {bledy.haslo && <p className="blad">{bledy.haslo}</p>}

      <input name="haslo2" type="password" value={dane.haslo2} onChange={zmien} placeholder="Powtórz hasło" />
      {bledy.haslo2 && <p className="blad">{bledy.haslo2}</p>}

      <input name="wiek" type="number" value={dane.wiek} onChange={zmien} placeholder="Wiek" />
      {bledy.wiek && <p className="blad">{bledy.wiek}</p>}

      <button type="submit" disabled={!dane.login || !dane.email}>Zarejestruj</button>
    </form>
  );
}
```

Kiedy walidować:
- **przy wysłaniu** (`onSubmit`) — zawsze,
- **przy opuszczeniu pola** (`onBlur`) — wygodne dla użytkownika,
- **na bieżąco** (`onChange`) — np. siła hasła, licznik znaków; nie pokazuj błędu, zanim użytkownik skończy pisać.

`noValidate` wyłącza dymki walidacji przeglądarki, gdy obsługujemy ją sami. Atrybuty HTML (`required`, `minLength`, `pattern`, `type="email"`) też działają, ale własna walidacja daje pełną kontrolę nad komunikatami.

**Walidacja w przeglądarce to wygoda, nie bezpieczeństwo** — serwer musi sprawdzić dane ponownie.

## Zdarzenia klawiatury i fokusu

```javascript
<input
  value={tekst}
  onChange={(e) => setTekst(e.target.value)}
  onKeyDown={(e) => { if (e.key === "Enter") dodaj(); }}
  onFocus={() => setAktywne(true)}
  onBlur={() => setAktywne(false)}
/>
<p>{tekst.length}/200 znaków</p>
```

## Pola niekontrolowane (dla porządku)

Wartość odczytuje się z DOM przez `useRef` dopiero przy wysłaniu: `const pole = useRef(); ... pole.current.value`. Prostsze, ale bez walidacji na bieżąco i bez łatwego czyszczenia formularza.

## Przykład egzaminacyjny — suwaki koloru

```javascript
function Kolor() {
  const [r, setR] = useState(0);
  const [g, setG] = useState(0);
  const [b, setB] = useState(0);
  return (
    <div>
      <input type="range" min="0" max="255" value={r} onChange={(e) => setR(Number(e.target.value))} />
      <input type="range" min="0" max="255" value={g} onChange={(e) => setG(Number(e.target.value))} />
      <input type="range" min="0" max="255" value={b} onChange={(e) => setB(Number(e.target.value))} />
      <div style={{ width: 200, height: 100, backgroundColor: `rgb(${r}, ${g}, ${b})` }} />
      <p>rgb({r}, {g}, {b})</p>
    </div>
  );
}
```

## Na egzaminie

- `onClick={funkcja}` — przekaż funkcję, nie wynik wywołania; z parametrem: `onClick={() => f(x)}`.
- Pole kontrolowane: `value={stan}` + `onChange={(e) => setStan(e.target.value)}`; checkbox: `checked`.
- Formularz: `onSubmit` + **`e.preventDefault()`**.
- Błędy walidacji w stanie, wyświetlane warunkowo przy polach.
- Wartość z inputa to napis — `Number(...)` przed obliczeniami.

## Sprawdź się

1. Co jest nie tak w `<button onClick={zapisz()}>Zapisz</button>`?
2. Dlaczego w `onSubmit` wywołuje się `e.preventDefault()`?
3. Jak odczytać stan zaznaczenia checkboxa w `onChange`?
4. Pole `<input type="number">` ma wartość 5, a `wynik = e.target.value + 1` daje `"51"`. Dlaczego i jak poprawić?
5. Zapisz warunek wyświetlający komunikat `bledy.email` tylko wtedy, gdy istnieje.

**Odpowiedzi:** 1. `zapisz()` wywoła się od razu przy renderowaniu, a do `onClick` trafi jej wynik; poprawnie `onClick={zapisz}`. 2. Żeby przeglądarka nie wysłała formularza w tradycyjny sposób i nie przeładowała strony (utrata stanu aplikacji). 3. `e.target.checked`. 4. `value` jest napisem, więc `+` skleja tekst; `Number(e.target.value) + 1`. 5. `{bledy.email && <p className="blad">{bledy.email}</p>}`.$t0$),
  ($t0$inf04-sesje$t0$, $t0$**W skrócie:** HTTP jest **bezstanowy** — serwer nie pamięta poprzednich żądań. Żeby rozpoznać użytkownika między żądaniami (zalogowany, zawartość koszyka), stosuje się **ciasteczka (cookies)** — małe porcje danych, które serwer ustawia nagłówkiem `Set-Cookie`, a przeglądarka odsyła w każdym kolejnym żądaniu. **Sesja** to dane przechowywane **na serwerze**, powiązane z użytkownikiem przez **identyfikator sesji** zapisany w ciasteczku. Alternatywą są **tokeny** (np. JWT) przesyłane w nagłówku. Ciasteczka sesyjne zabezpiecza się flagami **HttpOnly**, **Secure** i **SameSite**.

## Ciasteczka (cookies)

```http
HTTP/1.1 200 OK
Set-Cookie: sesja=a8f3c2...; Path=/; HttpOnly; Secure; SameSite=Lax; Max-Age=3600
Set-Cookie: motyw=ciemny; Path=/; Max-Age=31536000
```

Przeglądarka przy kolejnych żądaniach do tej domeny:

```http
GET /koszyk HTTP/1.1
Cookie: sesja=a8f3c2...; motyw=ciemny
```

| Atrybut | Znaczenie |
|---|---|
| `Expires` / `Max-Age` | czas ważności; bez nich — **ciasteczko sesyjne** (usuwane po zamknięciu przeglądarki) |
| `Domain`, `Path` | do jakich adresów jest wysyłane |
| **`HttpOnly`** | niedostępne dla JavaScriptu (`document.cookie`) — ochrona przed kradzieżą przez **XSS** |
| **`Secure`** | wysyłane tylko przez **HTTPS** |
| **`SameSite`** | `Strict` / `Lax` / `None` — czy wysyłać przy żądaniach z innych stron; ochrona przed **CSRF** |

Ograniczenia: ok. **4 KB** na ciasteczko, limit liczby na domenę, wysyłane z **każdym** żądaniem (zwiększają ruch).

### Ciasteczka w JavaScript

```javascript
document.cookie = "motyw=ciemny; max-age=31536000; path=/; SameSite=Lax";
document.cookie;                                  // "motyw=ciemny; jezyk=pl" — wszystkie naraz
document.cookie = "motyw=; max-age=0; path=/";    // usunięcie
```

Ciasteczek z `HttpOnly` JavaScript nie widzi — i tak ma być dla identyfikatora sesji.

### Rodzaje ciasteczek i prawo

| Rodzaj | Przykład | Zgoda użytkownika |
|---|---|---|
| **niezbędne** | sesja logowania, koszyk, ustawienia bezpieczeństwa | nie wymagana |
| funkcjonalne | język, motyw | zwykle wymagana |
| analityczne | statystyki odwiedzin | **wymagana** |
| marketingowe / śledzące | reklamy, piksele | **wymagana** |
| własne a podmiotów trzecich | ustawione przez naszą domenę / przez cudzą (reklamy) | |

Przepisy (RODO, prawo telekomunikacyjne, dyrektywa ePrivacy) wymagają **świadomej zgody** na ciasteczka inne niż niezbędne — stąd banery zgody, w których odmowa musi być równie łatwa jak akceptacja.

## Sesja po stronie serwera

```text
1. Logowanie: POST /login (login + hasło)
2. Serwer sprawdza dane, tworzy sesję: { id: "a8f3c2...", uzytkownik: 15, rola: "uczen" }
3. Odpowiedź: Set-Cookie: sesja=a8f3c2...; HttpOnly; Secure
4. Kolejne żądania: Cookie: sesja=a8f3c2...
5. Serwer odnajduje sesję po identyfikatorze → wie, kim jest użytkownik
6. Wylogowanie: serwer usuwa sesję, ciasteczko zostaje wyczyszczone
```

- Dane sesji (id użytkownika, rola, koszyk) są **na serwerze** — klient ma tylko losowy identyfikator.
- Identyfikator musi być **długi i losowy** (nie do zgadnięcia).
- Sesja ma **czas wygaśnięcia** (np. 20–30 min bezczynności).
- Po zalogowaniu identyfikator **zmienia się** (ochrona przed *session fixation*).

### Przykłady w różnych technologiach

```php
// PHP
session_start();
$_SESSION['uzytkownik_id'] = 15;
if (!isset($_SESSION['uzytkownik_id'])) { header('Location: login.php'); exit; }
session_destroy();                       // wylogowanie
```

```csharp
// ASP.NET Core
builder.Services.AddSession(o => {
    o.IdleTimeout = TimeSpan.FromMinutes(20);
    o.Cookie.HttpOnly = true;
    o.Cookie.IsEssential = true;
});
app.UseSession();

HttpContext.Session.SetInt32("UzytkownikId", 15);
int? id = HttpContext.Session.GetInt32("UzytkownikId");
HttpContext.Session.Clear();
```

```javascript
// Node.js + Express
app.use(session({
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: { httpOnly: true, secure: true, sameSite: "lax", maxAge: 3600_000 },
}));
req.session.uzytkownikId = 15;
req.session.destroy();
```

## Tokeny (JWT) — alternatywa dla sesji

**JWT** (JSON Web Token) to podpisany token z danymi użytkownika: `naglowek.dane.podpis` (Base64URL).

```json
{ "sub": "15", "rola": "uczen", "exp": 1767225600 }
```

| | Sesja (ciasteczko z identyfikatorem) | Token JWT |
|---|---|---|
| Gdzie stan | **na serwerze** | **w tokenie** (serwer tylko weryfikuje podpis) |
| Unieważnienie | łatwe — usunięcie sesji | trudne do czasu wygaśnięcia (krótki czas życia + token odświeżający) |
| Skalowanie | wspólny magazyn sesji dla wielu serwerów | prostsze — serwer bezstanowy |
| Przesyłanie | automatycznie w ciasteczku | zwykle nagłówek `Authorization: Bearer …` |
| Typowe użycie | klasyczne strony, aplikacje z jednym backendem | API dla aplikacji mobilnych i SPA |

Dane w JWT są **tylko zakodowane, nie zaszyfrowane** — każdy może je odczytać. Nie umieszcza się w nich haseł ani danych wrażliwych.

## Pamięć przeglądarki — porównanie

| Mechanizm | Pojemność | Czas życia | Wysyłany do serwera | Dostęp z JS |
|---|---|---|---|---|
| **Cookie** | ~4 KB | do `Expires` lub zamknięcia przeglądarki | **tak**, automatycznie | tak (chyba że `HttpOnly`) |
| **localStorage** | ~5–10 MB | **bezterminowo** | nie | tak |
| **sessionStorage** | ~5 MB | do zamknięcia **karty** | nie | tak |
| IndexedDB | duża | bezterminowo | nie | tak (asynchronicznie) |

```javascript
localStorage.setItem("koszyk", JSON.stringify(koszyk));
const k = JSON.parse(localStorage.getItem("koszyk") ?? "[]");
sessionStorage.setItem("krok", "2");
localStorage.removeItem("koszyk");
```

**Tokenów logowania nie trzyma się w `localStorage`**, gdy da się tego uniknąć — każdy skrypt na stronie (także wstrzyknięty przez XSS) może je odczytać. Bezpieczniej: ciasteczko `HttpOnly; Secure; SameSite`.

## Zagrożenia

| Atak | Opis | Ochrona |
|---|---|---|
| **przechwycenie sesji** (session hijacking) | kradzież identyfikatora (podsłuch, XSS) | HTTPS + `Secure`, `HttpOnly`, krótki czas życia |
| **XSS** | wstrzyknięty skrypt czyta dane strony | `HttpOnly`, kodowanie wyjścia, CSP |
| **CSRF** | obca strona wysyła żądanie z ciasteczkami ofiary | `SameSite`, tokeny anty-CSRF |
| **session fixation** | narzucenie ofierze znanego identyfikatora | nowy identyfikator po zalogowaniu |

## Na egzaminie

- HTTP jest bezstanowy — stan utrzymują ciasteczka, sesje lub tokeny.
- Sesja: dane na **serwerze**, w ciasteczku tylko **identyfikator**.
- Flagi: `HttpOnly` (brak dostępu JS), `Secure` (tylko HTTPS), `SameSite` (ochrona CSRF).
- localStorage — bezterminowo, sessionStorage — do zamknięcia karty, cookie — wysyłane do serwera.
- Ciasteczka inne niż niezbędne wymagają zgody użytkownika.

## Sprawdź się

1. Dlaczego do śledzenia zalogowanego użytkownika potrzebne są ciasteczka lub tokeny?
2. Co oznacza flaga `HttpOnly` i przed czym chroni?
3. Czym różni się `localStorage` od `sessionStorage`?
4. Gdzie są przechowywane dane sesji, a co trafia do przeglądarki?
5. Czy na zapamiętanie wybranego języka strony potrzebna jest zgoda użytkownika tak samo jak na ciasteczka reklamowe?

**Odpowiedzi:** 1. Bo HTTP jest bezstanowy — bez nich serwer nie wie, że kolejne żądania pochodzą od tego samego użytkownika. 2. Ciasteczko jest niedostępne dla JavaScriptu — chroni identyfikator sesji przed kradzieżą przez XSS. 3. `localStorage` przechowuje dane bezterminowo (między uruchomieniami przeglądarki), `sessionStorage` — tylko do zamknięcia karty. 4. Dane sesji są na serwerze; do przeglądarki trafia tylko identyfikator sesji w ciasteczku. 5. Nie zawsze w tym samym zakresie — reklamowe zawsze wymagają zgody; funkcjonalne (język) zwykle też, ale ciasteczka ściśle niezbędne do działania usługi (np. sesja logowania) nie wymagają zgody.$t0$)
) as n(id, tresc)
join subtopics s on s.id = n.id
on conflict (subtopic_id) do nothing;

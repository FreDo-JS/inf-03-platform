**W skrócie:** kontrolki to elementy interfejsu, z których składa się okno: **Label** (tekst), **TextBox** (pole do wpisania), **Button** (przycisk), **CheckBox** (zaznaczenie tak/nie, wiele naraz), **RadioButton** (jeden wybór z grupy), **ComboBox** (lista rozwijana), **ListBox** (lista), **NumericUpDown**, **DateTimePicker**, **PictureBox**, **MenuStrip** (menu), kontenery **GroupBox** i **Panel**. Na egzaminie trzeba umieć je rozmieścić według makiety, nazwać, odczytać wartości w kodzie i zareagować na zdarzenia.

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

**Odpowiedzi:** 1. RadioButton (w grupie) dla płci, CheckBox dla regulaminu. 2. Ustawić `DropDownStyle = ComboBoxStyle.DropDownList`. 3. `int n = (int)numSztuki.Value;`. 4. Umieścić każdą grupę w osobnym kontenerze (`GroupBox` lub `Panel`). 5. `-1`.

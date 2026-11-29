**W skrócie:** okno **modalne** blokuje okno nadrzędne, dopóki użytkownik go nie zamknie — kod czeka na wynik (`ShowDialog()` zwraca `DialogResult`). Okno **niemodalne** działa równolegle z resztą aplikacji (`Show()` wraca od razu). Modalne stosuje się do pytań, potwierdzeń, formularzy, które trzeba wypełnić przed dalszą pracą; niemodalne — do okien pomocniczych (podgląd, narzędzia, wyszukiwanie). Najprostsze okno modalne to **`MessageBox.Show`**, a gotowe dialogi systemowe to m.in. `OpenFileDialog`, `SaveFileDialog`, `ColorDialog`, `FontDialog`.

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

**Odpowiedzi:** 1. Modalne blokuje okno nadrzędne do czasu zamknięcia (np. potwierdzenie usunięcia, logowanie); niemodalne działa równolegle (np. okno wyszukiwania, podgląd). 2. `if (MessageBox.Show("Usunąć plik?", "Pytanie", MessageBoxButtons.YesNo, MessageBoxIcon.Question) == DialogResult.Yes) { ... }`. 3. Ustawić `DialogResult = DialogResult.OK;` w obsłudze przycisku, a w oknie głównym sprawdzić `if (login.ShowDialog() == DialogResult.OK)`. 4. Bo zamknięte okno niemodalne zostaje zniszczone i ponowne wywołanie `Show()` zgłosi wyjątek — trzeba utworzyć nowy obiekt. 5. `Filter = "Pliki CSV (*.csv)|*.csv"`.

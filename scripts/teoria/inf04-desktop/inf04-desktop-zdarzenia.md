**W skrócie:** aplikacja okienkowa jest **sterowana zdarzeniami**: system zgłasza zdarzenie (kliknięcie, naciśnięcie klawisza, zmiana tekstu, uzyskanie fokusu), a program wykonuje podpiętą **procedurę obsługi (event handler)**. W WinForms procedura ma postać `void nazwa(object sender, EventArgs e)` — `sender` to kontrolka, która zgłosiła zdarzenie, `e` niesie szczegóły (np. który klawisz, gdzie kliknięto). Najważniejsze zdarzenia: **Click**, **DoubleClick**, **MouseEnter/MouseLeave**, **MouseMove**, **KeyDown/KeyUp/KeyPress**, **Enter/Leave** (fokus — odpowiedniki *focus* i *blur*), **TextChanged**, **Load**, **FormClosing**.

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

**Odpowiedzi:** 1. `KeyDown`, `KeyPress`, `KeyUp`. 2. Podpiąć tę samą metodę do zdarzenia `Click` każdego przycisku i odczytać `((Button)sender).Text`. 3. `Leave` (lub `LostFocus`). 4. W `KeyPress` ustawić `e.Handled = true`, gdy `!char.IsDigit(e.KeyChar)` i znak nie jest sterujący. 5. Ustawić `BackColor` w zdarzeniu `MouseEnter` i przywrócić go w `MouseLeave`.

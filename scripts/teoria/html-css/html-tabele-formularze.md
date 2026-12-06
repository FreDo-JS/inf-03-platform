**W skrócie:** tabela to wiersze `tr` z komórkami `td` (dane) lub `th` (nagłówki). Listy: `ul` (punktowana), `ol` (numerowana), `li` (element). Formularz `form` zbiera dane z pól `input`, `select`, `textarea` i wysyła je pod adres z atrybutu `action` metodą z `method`.

## Tabela

```html
<table>
    <tr>
        <th>Imię</th>
        <th>Ocena</th>
    </tr>
    <tr>
        <td>Ala</td>
        <td>5</td>
    </tr>
    <tr>
        <td colspan="2">Średnia: 5</td>
    </tr>
</table>
```

| Element / atrybut | Znaczenie |
|---|---|
| `tr` | wiersz tabeli (table row) |
| `th` | komórka nagłówkowa — domyślnie pogrubiona i wyśrodkowana |
| `td` | zwykła komórka z danymi |
| `colspan="2"` | komórka zajmuje **2 kolumny** (scalenie w poziomie) |
| `rowspan="2"` | komórka zajmuje **2 wiersze** (scalenie w pionie) |
| `thead`, `tbody`, `tfoot` | grupy wierszy: nagłówek, treść, podsumowanie |

Obramowanie i odstępy ustawia się w CSS: `border: 1px solid black; border-collapse: collapse;`.

## Listy

```html
<ol type="A" start="3">     <!-- numeracja literami od C -->
    <li>pierwszy</li>
    <li>drugi
        <ul>                <!-- lista zagnieżdżona — wewnątrz li -->
            <li>podpunkt</li>
        </ul>
    </li>
</ol>
```

Styl punktorów zmienia CSS: `list-style-type: square;` (albo `circle`, `disc`, `none`).

## Formularz

```html
<form action="zapisz.php" method="post">
    <label for="imie">Imię:</label>
    <input type="text" id="imie" name="imie" required>

    <input type="number" name="wiek" min="1" max="120">
    <input type="email" name="email" placeholder="adres@domena.pl">

    <input type="radio" name="plec" value="k"> kobieta
    <input type="radio" name="plec" value="m"> mężczyzna

    <input type="checkbox" name="zgoda" value="tak"> zgoda

    <select name="klasa">
        <option value="1a">1a</option>
        <option value="2a" selected>2a</option>
    </select>

    <textarea name="uwagi" rows="4" cols="40"></textarea>
    <button type="submit">Wyślij</button>
    <input type="reset" value="Wyczyść">
</form>
```

| Atrybut | Rola |
|---|---|
| `name` | nazwa pola — pod nią dane trafiają do serwera (`$_POST['imie']`) |
| `id` + `label for` | łączy etykietę z polem (klik w etykietę ustawia kursor w polu) |
| `method="get"` | dane w adresie URL (widoczne, do wyszukiwania) |
| `method="post"` | dane w treści żądania (formularze, hasła) |
| `required` | pole wymagane |
| `placeholder` | szary tekst podpowiedzi w pustym polu |
| `value` | wartość wysyłana (przy radio/checkbox) lub wpisana na start |

Przyciski `radio` z **tą samą** wartością `name` tworzą grupę — da się zaznaczyć tylko jeden.

## Na egzaminie

- Scalanie komórek: `colspan` — kolumny, `rowspan` — wiersze.
- Pole hasła: `type="password"`, liczbowe: `type="number"`, wyboru jednego z wielu: `radio` ze wspólnym `name`.
- Bez atrybutu `name` pole **nie zostanie wysłane** do skryptu PHP.

## Sprawdź się

1. Jak scalić komórkę na trzy kolumny?
2. Co łączy grupę przycisków radio?
3. Którą metodą wysłać formularz logowania i dlaczego?

**Odpowiedzi:** 1. `colspan="3"` w komórce `td` lub `th`. 2. Ten sam atrybut `name`. 3. `post` — dane nie trafiają do adresu URL ani historii przeglądarki.

**W skrócie:** walidacja po stronie klienta sprawdza dane, zanim formularz trafi na serwer — szybciej informuje użytkownika o błędzie. Masz dwa narzędzia: atrybuty HTML5 (`required`, `min`, `pattern`…) i własny skrypt na zdarzeniu `submit`. **Nie zastępuje walidacji na serwerze** — użytkownik może wyłączyć JavaScript albo wysłać żądanie z pominięciem strony.

## Walidacja atrybutami HTML5

```html
<form>
    <input type="text" name="login" required minlength="3" maxlength="20">
    <input type="email" name="email" required>
    <input type="number" name="wiek" min="13" max="120">
    <input type="text" name="kod" pattern="[0-9]{2}-[0-9]{3}" title="Format: 00-000">
    <button>Wyślij</button>
</form>
```

| Atrybut | Sprawdza |
|---|---|
| `required` | pole nie może być puste |
| `minlength`, `maxlength` | długość tekstu |
| `min`, `max`, `step` | zakres liczby lub daty |
| `type="email"`, `"url"` | format adresu |
| `pattern` | zgodność z wyrażeniem regularnym |

## Walidacja skryptem

```html
<form id="rejestracja">
    <input type="password" id="haslo">
    <input type="password" id="haslo2">
    <p id="blad"></p>
    <button type="submit">Załóż konto</button>
</form>

<script>
    const formularz = document.getElementById("rejestracja");
    formularz.addEventListener("submit", function (e) {
        const h1 = document.getElementById("haslo").value;
        const h2 = document.getElementById("haslo2").value;
        if (h1.length < 8) {
            e.preventDefault();                       // zatrzymaj wysyłkę
            document.getElementById("blad").textContent = "Hasło musi mieć co najmniej 8 znaków";
        } else if (h1 !== h2) {
            e.preventDefault();
            document.getElementById("blad").textContent = "Hasła nie są takie same";
        }
    });
</script>
```

`e.preventDefault()` blokuje domyślne działanie zdarzenia — tu wysłanie formularza.

## Odczyt różnych pól

```javascript
document.getElementById("imie").value          // pole tekstowe — napis
Number(document.getElementById("ile").value)   // liczba z pola
document.getElementById("zgoda").checked       // checkbox — true / false
document.querySelector('input[name="plec"]:checked')?.value   // zaznaczone radio
document.getElementById("klasa").value         // wybrana opcja select
```

Sprawdzenia pustego pola: `if (imie.trim() === "")`. Sprawdzenie liczby: `if (isNaN(wiek) || wiek <= 0)`.

## Wyrażenia regularne — podstawy

```javascript
/^[0-9]{9}$/.test("123456789")    // true — dokładnie 9 cyfr
/^[A-ZĄĆĘŁŃÓŚŹŻ]/.test("Ola")     // true — zaczyna się wielką literą
```

`^` — początek, `$` — koniec, `[0-9]` — cyfra, `{9}` — dokładnie 9 razy, `+` — co najmniej raz.

## Na egzaminie

- Komunikat o błędzie wypisuj w elemencie strony (`innerHTML`/`textContent`), chyba że arkusz każe użyć `alert`.
- Wartości z pól to napisy — porównując liczby, zamień je przez `Number()`.
- Pole wymagane bez skryptu: atrybut `required`.

## Sprawdź się

1. Która metoda zatrzymuje wysłanie formularza?
2. Jak sprawdzić, czy checkbox `zgoda` jest zaznaczony?
3. Dlaczego walidacja w JavaScripcie nie wystarcza?

**Odpowiedzi:** 1. `e.preventDefault()` w obsłudze zdarzenia `submit`. 2. `document.getElementById("zgoda").checked` — zwraca `true` lub `false`. 3. Można ją ominąć (wyłączony JS, ręcznie wysłane żądanie), więc serwer musi sprawdzić dane jeszcze raz.

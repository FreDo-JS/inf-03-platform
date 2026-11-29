**W skrócie:** **jQuery** to biblioteka JavaScript (od 2006 r.), która upraszcza **wybieranie elementów strony** selektorami CSS, **obsługę zdarzeń**, **manipulację DOM**, **animacje** i **zapytania AJAX**, a do tego ujednolicała różnice między dawnymi przeglądarkami. Podstawą jest funkcja **`$()`**: `$(".przycisk").on("click", ...)`. Dziś nowe projekty zwykle używają czystego JavaScriptu albo frameworków (React, Angular), ale jQuery wciąż działa na ogromnej liczbie stron (m.in. WordPress) i jest wymieniona w podstawie programowej — trzeba umieć ją czytać i używać.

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

**Odpowiedzi:** 1. `$("#powitanie").text("Witaj");`. 2. `$("#email").val()`. 3. `.html()` interpretuje znaczniki, więc złośliwy tekst mógłby wykonać skrypt (XSS); `.text()` wstawia go dosłownie. 4. Delegowanie: `$("#lista").on("click", ".usun", function () { ... });`. 5. `document.querySelectorAll(".menu").forEach((el) => el.classList.add("otwarte"));`.

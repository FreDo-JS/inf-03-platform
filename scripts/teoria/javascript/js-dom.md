**W skrócie:** DOM (Document Object Model) to drzewo obiektów, które przeglądarka buduje z HTML-a. Skrypt **pobiera element do zmiennej** (`getElementById`, `querySelector`), czyta lub zmienia jego treść, styl i atrybuty, a **zdarzenia** (`onclick`, `addEventListener`) uruchamiają funkcję, gdy użytkownik coś zrobi.

## Pobieranie elementów

```javascript
const naglowek = document.getElementById("tytul");      // po id — jeden element (bez #!)
const pierwszy = document.querySelector(".produkt");    // pierwszy pasujący selektor CSS
const wszystkie = document.querySelectorAll(".produkt"); // wszystkie pasujące (lista)
const akapity = document.getElementsByTagName("p");      // po nazwie znacznika
const pozycje = document.getElementsByClassName("poz");  // po klasie
```

`getElementById("tytul")` — sama nazwa, a `querySelector("#tytul")` — selektor CSS z `#`. Gdy elementu nie ma, wynik to `null`.

![Rysunek: strona HTML jako drzewo elementów, w którym podświetla się to, co zwraca wybrane polecenie, na przykład querySelector](#wizualizacja-drzewo-dom)

## Zmiana treści, stylu i atrybutów

```javascript
naglowek.innerHTML = "Nowy <em>tytuł</em>";   // treść z interpretacją znaczników
naglowek.textContent = "Zwykły tekst";         // sam tekst (bezpieczniejsze dla danych użytkownika)

naglowek.style.color = "red";
naglowek.style.backgroundColor = "yellow";    // w JS: camelCase zamiast background-color
naglowek.style.display = "none";              // ukrycie elementu

naglowek.classList.add("aktywny");
naglowek.classList.remove("aktywny");
naglowek.classList.toggle("ciemny");          // dodaj, a jeśli jest — usuń

const obraz = document.getElementById("foto");
obraz.src = "kot2.jpg";
obraz.setAttribute("alt", "Drugi kot");
```

## Tworzenie i usuwanie elementów

```javascript
const li = document.createElement("li");
li.textContent = "Nowe zadanie";
document.getElementById("lista").appendChild(li);   // dopisanie na końcu listy
li.remove();                                         // usunięcie
```

## Zdarzenia

Sposób 1 — atrybut w HTML-u (spotykany w arkuszach CKE):

```html
<button onclick="policz()">Oblicz</button>
<p id="wynik"></p>

<script>
    function policz() {
        const a = Number(document.getElementById("a").value);
        const b = Number(document.getElementById("b").value);
        document.getElementById("wynik").innerHTML = "Suma: " + (a + b);
    }
</script>
```

Sposób 2 — w samym skrypcie:

```javascript
const przycisk = document.getElementById("oblicz");
przycisk.addEventListener("click", policz);   // bez nawiasów — przekazujemy funkcję, nie wynik
// albo: przycisk.onclick = policz;
```

| Zdarzenie | Kiedy |
|---|---|
| `click` | kliknięcie |
| `input` | każda zmiana treści pola |
| `change` | zmiana wartości po opuszczeniu pola / wyborze z listy |
| `submit` | wysłanie formularza |
| `mouseover`, `mouseout` | najechanie i zjechanie myszą |
| `keydown` | wciśnięcie klawisza |
| `load` / `DOMContentLoaded` | strona wczytana |

Skrypt na końcu `body` (albo z atrybutem `defer`) — wtedy elementy już istnieją, gdy kod je pobiera.

## Na egzaminie

- Wartość pola: `document.getElementById("id").value` — to **napis**.
- Wynik na stronie: `innerHTML` (lub `textContent`) wybranego elementu.
- Przycisk: `onclick="nazwaFunkcji()"` w HTML-u albo `addEventListener("click", nazwaFunkcji)`.
- Zmiana stylu: `element.style.właściwość` w zapisie camelCase.

## Sprawdź się

1. Jak pobrać do zmiennej element z `id="cena"`?
2. Dlaczego w `addEventListener("click", policz)` nie piszemy `policz()`?
3. Czym różni się `innerHTML` od `textContent`?

**Odpowiedzi:** 1. `const cena = document.getElementById("cena");` (lub `document.querySelector("#cena")`). 2. Z nawiasami funkcja wykonałaby się od razu, a do zdarzenia trafiłby jej wynik zamiast samej funkcji. 3. `innerHTML` interpretuje znaczniki HTML, `textContent` wstawia czysty tekst.

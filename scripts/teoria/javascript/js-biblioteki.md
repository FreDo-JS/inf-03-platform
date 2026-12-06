**W skrócie:** biblioteka to gotowy zestaw funkcji, które wywołujesz we własnym kodzie (np. jQuery). Framework narzuca strukturę całej aplikacji i to on wywołuje twój kod (np. Angular). React to biblioteka do budowania interfejsu z komponentów. Na egzaminie INF.03 piszesz w czystym JavaScripcie, ale trzeba umieć rozpoznać te narzędzia i ich zapis.

## Porównanie

| Narzędzie | Czym jest | Charakterystyczny zapis |
|---|---|---|
| jQuery | biblioteka ułatwiająca DOM, zdarzenia i AJAX | `$("#menu").hide();` |
| React | biblioteka UI od Meta: komponenty + JSX | `function Licznik() { return <p>…</p>; }` |
| Angular | pełny framework od Google, w TypeScripcie | dekorator `@Component`, szablony z `{{ }}` |
| Vue | lekki framework progresywny | `v-if`, `v-for`, `{{ }}` w szablonie |
| Node.js | środowisko uruchomieniowe JS **poza** przeglądarką (serwer) | `require("fs")`, `npm install` |
| Bootstrap | biblioteka **CSS** (z dodatkami JS) — gotowe klasy | `class="btn btn-primary"` |

## jQuery

```html
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script>
    $(document).ready(function () {
        $("#przycisk").click(function () {
            $(".opis").toggle();                 // pokaż / ukryj wszystkie .opis
            $("#tytul").text("Nowy tytuł");
            $("p").css("color", "blue");
        });
    });
</script>
```

`$("selektor")` działa jak `document.querySelectorAll` i od razu pozwala wywołać metodę na wszystkich znalezionych elementach.

## React — idea

```javascript
function Licznik() {
    const [ile, setIle] = useState(0);          // stan komponentu
    return <button onClick={() => setIle(ile + 1)}>Kliknięto {ile} razy</button>;
}
```

Zmiana stanu → React sam odświeża widok (wirtualny DOM). Komponenty składa się jak klocki: `<Naglowek />`, `<Lista />`.

## Jak dołączyć bibliotekę

- **CDN** — znacznik `script` z adresem pliku na zewnętrznym serwerze (szybko, wymaga internetu);
- **plik lokalny** — pobrany do katalogu projektu (działa bez sieci, np. w pracowni egzaminacyjnej);
- **menedżer pakietów npm** — `npm install nazwa` (projekty budowane narzędziami, np. React).

## Wady i zalety

Zalety: mniej kodu, sprawdzone rozwiązania, zgodność z przeglądarkami. Wady: dodatkowy rozmiar strony, zależność od cudzego kodu (aktualizacje, luki), krzywa nauki. Proste zadanie — często wystarczy czysty JavaScript (tzw. vanilla JS).

## Na egzaminie

- Rozpoznaj zapis: `$(...)` to jQuery, JSX i `useState` — React, `@Component` — Angular.
- Node.js nie jest frameworkiem frontendowym — to JavaScript na serwerze.
- Bootstrap dotyczy przede wszystkim wyglądu (CSS), nie logiki.

## Sprawdź się

1. Czym różni się biblioteka od frameworka?
2. Co zrobi `$("#menu").hide();`?
3. Które z narzędzi uruchamia JavaScript poza przeglądarką?

**Odpowiedzi:** 1. Bibliotekę wywołujesz sam, gdy potrzebujesz; framework narzuca strukturę aplikacji i sam wywołuje twój kod. 2. Ukryje element o `id="menu"` (jQuery). 3. Node.js.
